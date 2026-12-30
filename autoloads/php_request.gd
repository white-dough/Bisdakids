extends Node
## Client for the Bisdakids PHP API (autoload "PhpRequest").
##
## Requests are queued and sent one at a time. Callers enqueue a request and
## then `await PhpRequest.http_request.request_completed`; the parsed result
## is available in `clean_response` and `api_no_error` afterwards.

const SERVER_URL := "http://192.168.43.178:8080/godot-php-postgresql/api-request.php"
#const SERVER_URL := "http://localhost:8080/godot-php-postgresql/api-request.php"
const SERVER_HEADERS := ["Content-Type: application/x-www-form-urlencoded", "Cache-Control: max-age=0"]
const REQUEST_TIMEOUT := 10.0

## Commands whose response is {"query": "success" | ...}.
const QUERY_STATUS_COMMANDS := [
	"register", "update_user_inventory", "update_user_progress", "record_purchase",
]
## Commands whose response is a list of rows (a single row may arrive as a string).
const LIST_COMMANDS := ["store_query", "get_dailyTasks"]
## Commands whose response is a row set that may be empty.
const ROWS_COMMANDS := ["get_user_inventory", "get_user_progress"]

var http_request := HTTPRequest.new()
var clean_response
var api_no_error: bool = true

var _request_queue: Array[Dictionary] = []
var _is_requesting: bool = false


func _ready() -> void:
	http_request.timeout = REQUEST_TIMEOUT
	add_child(http_request)
	http_request.request_completed.connect(_on_request_completed)


func _process(_delta: float) -> void:
	if _is_requesting or _request_queue.is_empty():
		return
	_is_requesting = true
	_send_request(_request_queue.pop_front())


# --- API commands ------------------------------------------------------------

func login(user_name: String, password: String) -> void:
	_enqueue("login", {"user_name": user_name, "password": password})


func register(user_name: String, password: String) -> void:
	_enqueue("register", {"user_name": user_name, "password": password})


func get_user_inventory(user_name: String) -> void:
	_enqueue("get_user_inventory", {"user_name": user_name})


func update_user_inventory(user_name: String, user_inventory: Dictionary) -> void:
	var data := {"user_name": user_name}
	data.merge(user_inventory)
	_enqueue("update_user_inventory", data)


func store_query() -> void:
	_enqueue("store_query", {})


func record_purchase(user_name: String, bundle_id: int) -> void:
	_enqueue("record_purchase", {"user_name": user_name, "bundle_id": bundle_id})


func get_user_progress(user_name: String) -> void:
	_enqueue("get_user_progress", {"user_name": user_name})


func update_account_progress(user_name: String, level: int, highscore: int) -> void:
	_enqueue("update_account_progress", {"user_name": user_name, "level_id": level, "highscore": highscore})


func get_daily_tasks() -> void:
	_enqueue("get_dailyTasks", {})


func sync_data(user_name: String, timestamp: float, user_inventory: Dictionary,
		account_progress: Dictionary, energy: int) -> void:
	_enqueue("sync_data", {
		"user_name": user_name,
		"timestamp": timestamp,
		"user_inventory": user_inventory,
		"account_progress": account_progress,
		"energy": energy,
	})


# --- Transport -----------------------------------------------------------------

func _enqueue(command: String, data: Dictionary) -> void:
	_request_queue.push_back({"command": command, "data": data})


func _send_request(request: Dictionary) -> void:
	var query := HTTPClient.new().query_string_from_dict({"data": JSON.stringify(request["data"])})
	var body := "command=%s&%s" % [request["command"], query]
	var err := http_request.request(SERVER_URL, SERVER_HEADERS, HTTPClient.METHOD_POST, body)
	if err != OK:
		printerr("HTTPRequest error: " + error_string(err))
		return
	print("Requesting...\n\tCommand: %s\n\tBody: %s" % [request["command"], body])


func _on_request_completed(_result: int, _response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_is_requesting = false
	api_no_error = true
	var response_body := body.get_string_from_utf8()
	if response_body.is_empty():
		printerr("BISDAKIDS API IS DOWN")
		api_no_error = false
		return
	var response = JSON.parse_string(response_body)
	if response == null:
		return
	if response["error"] != "none":
		printerr("BISDAKIDS API ERROR: " + response["error"])
		return
	_parse_response(response)
	print("Request done processing.")


func _parse_response(response: Dictionary) -> void:
	if response.has("api_error"):
		api_no_error = false
	var command: String = response["command"]
	var payload = response["response"]
	if command == "login":
		clean_response = payload["user_name"] if payload["query"] == "success" else "failed"
	elif command in QUERY_STATUS_COMMANDS:
		clean_response = "success" if payload["query"] == "success" else "failed"
	elif command in LIST_COMMANDS:
		clean_response = [payload] if typeof(payload) == TYPE_STRING else payload
	elif command in ROWS_COMMANDS:
		clean_response = payload if payload.size() > 0 else "nodata"
	elif command == "sync_data":
		if payload.has("progress_update") or payload.has("inventory_update"):
			clean_response = "db_updated"
		else:
			clean_response = str(payload)
