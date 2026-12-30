extends Node
## Global game state (autoload "Game"): save data, inventory, energy,
## daily tasks and synchronisation with the backend.

const PLAYER_DATA_PATH := "user://player_save.dat"
const DAILY_TASK_REPO_PATH := "user://daily_task.json"
const DAILY_TASK_DEFAULTS_PATH := "res://data/daily_tasks.json"
const WORDS_PATH := "res://data/words.json"
const CONNECTIVITY_CHECK_URL := "http://example.com/"

const DAILY_TASK_COUNT := 3
const SECONDS_PER_DAY := 86400
const ENERGY_MAX := 100
const ENERGY_RECHARGE_AMOUNT := 25
const ENERGY_RECHARGE_INTERVAL := 10800  # 3 hours
const ENERGY_LOW_THRESHOLD := 40
const ENERGY_REFILL_FROM_INVENTORY := 25

const PROGRESS_DEFAULT := {
	"level1": 0, "level2": 0, "level3": 0, "level4": 0, "level5": 0,
	"timestamp": 0,
}
const USER_INVENTORY_DEFAULT := {
	"coin": 0, "coin_timestamp": 0,
	"energy": 0, "energy_timestamp": 0,
	"premium": 0, "premium_timestamp": 0,
	"hint": 0, "hint_timestamp": 0,
	"time_freeze": 0, "time_freeze_timestamp": 0,
}
const ENERGY_SYSTEM_DEFAULT := {"energy": ENERGY_MAX, "timestamp": 0}

var user_name = null
var progress: Dictionary = PROGRESS_DEFAULT.duplicate(true)
var user_inventory: Dictionary = USER_INVENTORY_DEFAULT.duplicate(true)
var energy_system: Dictionary = ENERGY_SYSTEM_DEFAULT.duplicate(true)
var daily_task: Dictionary = {}
var loaded_player_data: Dictionary = {}
var premium: bool = false

var http_request := HTTPRequest.new()
var is_connected_to_internet: bool = false

var _logic_checks_timer := Timer.new()  # periodic energy / daily task checks
var _words_cache: Dictionary = {}


func _ready() -> void:
	_logic_checks_timer.wait_time = 1
	_logic_checks_timer.timeout.connect(systems_logic)
	add_child(_logic_checks_timer)
	_logic_checks_timer.start()

	http_request.timeout = 10
	http_request.request_completed.connect(_on_connectivity_checked)
	add_child(http_request)

	load_data()
	daily_task_from_file()
	if await is_online():
		await daily_task_from_db()
	systems_logic()
	premium = bool(user_inventory["premium"])


# --- Connectivity ------------------------------------------------------------

func check_is_connected_internet() -> void:
	http_request.cancel_request()
	is_connected_to_internet = false
	http_request.request(CONNECTIVITY_CHECK_URL)


## Performs a connectivity check and returns whether the device is online.
func is_online() -> bool:
	check_is_connected_internet()
	await http_request.request_completed
	return is_connected_to_internet


func _on_connectivity_checked(_result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	is_connected_to_internet = response_code == 200


# --- Save data ---------------------------------------------------------------

func save_data() -> void:
	var file := FileAccess.open(PLAYER_DATA_PATH, FileAccess.WRITE)
	file.store_var(create_data())
	file.close()


func create_data() -> Dictionary:
	return {
		"user_name": user_name,
		"progress": progress,
		"user_inventory": user_inventory,
		"energy_system": energy_system,
		"daily_task": daily_task,
	}


func load_data() -> void:
	if not FileAccess.file_exists(PLAYER_DATA_PATH):
		save_data()
	var file := FileAccess.open(PLAYER_DATA_PATH, FileAccess.READ)
	loaded_player_data = file.get_var()
	file.close()
	user_name = loaded_player_data["user_name"]
	progress = loaded_player_data["progress"]
	user_inventory = loaded_player_data["user_inventory"]
	energy_system = loaded_player_data["energy_system"]
	daily_task = loaded_player_data["daily_task"]


func update_local_save() -> void:
	daily_task_logic()
	save_data()
	load_data()


## Clears all player data (used on logout / before logging in).
func reset_data() -> void:
	user_name = null
	user_inventory = USER_INVENTORY_DEFAULT.duplicate(true)
	progress = PROGRESS_DEFAULT.duplicate(true)
	daily_task = {}
	energy_system = ENERGY_SYSTEM_DEFAULT.duplicate(true)
	update_local_save()


# --- Inventory -----------------------------------------------------------------

## Inventory without the "<item>_timestamp" bookkeeping entries.
func get_user_inventory_local() -> Dictionary:
	var items := {}
	for key in user_inventory:
		if not key.contains("_timestamp"):
			items[key] = user_inventory[key]
	return items


func get_item_count(item_id: String) -> int:
	return int(user_inventory[item_id])


## Adds (or with a negative amount removes) items and stamps the change time.
## Does not persist; call `update_local_save()` when done.
func add_item(item_id: String, amount: int) -> void:
	user_inventory[item_id] = get_item_count(item_id) + amount
	user_inventory[item_id + "_timestamp"] = Time.get_unix_time_from_system()


## Consumes one consumable (hint, time_freeze). Returns false if none are left.
func use_item(item_id: String) -> bool:
	if get_item_count(item_id) <= 0:
		return false
	add_item(item_id, -1)
	update_local_save()
	return true


func record_purchase(bundle_id: int) -> void:
	PhpRequest.record_purchase(user_name, bundle_id)


# --- Levels ------------------------------------------------------------------

## Starts a level if the player has enough energy. Returns false otherwise so
## the caller can show the "no energy" dialog.
func start_level(level_key: String) -> bool:
	var cost := LevelCatalog.energy_cost(level_key)
	if energy_system["energy"] < cost:
		return false
	deduct_energy(cost)
	Audio.play_sfx(Audio.NORMAL_BTN_SFX)
	get_tree().change_scene_to_file(LevelCatalog.scene_path(level_key))
	return true


## Stores `score` for `level_key` if it beats the saved highscore.
## Returns the (possibly unchanged) highscore.
func submit_score(level_key: String, score: int) -> int:
	if progress[level_key] < score:
		progress[level_key] = score
		progress["timestamp"] = Time.get_unix_time_from_system()
		update_local_save()
	return progress[level_key]


## Word definitions for a level ("level1" ...), loaded once from data/words.json.
func get_word_definitions(level_key: String) -> Dictionary:
	if _words_cache.is_empty():
		var file := FileAccess.open(WORDS_PATH, FileAccess.READ)
		_words_cache = JSON.parse_string(file.get_as_text())
		file.close()
	return _words_cache.get(level_key, {})


# --- Energy --------------------------------------------------------------------

func deduct_energy(energy_quantity: int) -> void:
	energy_system["energy"] -= energy_quantity
	energy_system["timestamp"] = Time.get_unix_time_from_system()
	daily_task_progression("Energy Spend", float(energy_quantity))
	update_local_save()


func energy_recharge() -> void:
	var now := Time.get_unix_time_from_system()
	if now - energy_system["timestamp"] >= ENERGY_RECHARGE_INTERVAL:
		energy_system["energy"] = mini(energy_system["energy"] + ENERGY_RECHARGE_AMOUNT, ENERGY_MAX)
		energy_system["timestamp"] = now
		update_local_save()
		return
	if energy_system["energy"] < ENERGY_LOW_THRESHOLD:
		# Top up from stored energy items, at most ENERGY_REFILL_FROM_INVENTORY at a time.
		var refill := mini(get_item_count("energy"), ENERGY_REFILL_FROM_INVENTORY)
		energy_system["energy"] += refill
		energy_system["timestamp"] = now
		add_item("energy", -refill)
		update_local_save()


func systems_logic() -> void:
	daily_task_logic()
	energy_recharge()
	_logic_checks_timer.start()


# --- Daily tasks -----------------------------------------------------------------

func daily_task_reset() -> void:
	daily_task = {}
	var file := FileAccess.open(DAILY_TASK_REPO_PATH, FileAccess.READ)
	var all_tasks: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	var keys := all_tasks.keys()
	keys.shuffle()
	for key in keys.slice(0, DAILY_TASK_COUNT):
		all_tasks[key]["progress"] = 0
		all_tasks[key]["claimed"] = false
		daily_task[key] = all_tasks[key]
	var midnight := Time.get_datetime_dict_from_system()
	midnight["hour"] = 0
	midnight["minute"] = 0
	midnight["second"] = 0
	daily_task["unix_datestamp"] = Time.get_unix_time_from_datetime_dict(midnight)
	update_local_save()


## Rolls new daily tasks when there are none or the current ones are a day old.
func daily_task_logic() -> void:
	if not daily_task.is_empty():
		var age: float = Time.get_unix_time_from_system() - daily_task["unix_datestamp"]
		if age < SECONDS_PER_DAY:
			return
	daily_task_reset()


func daily_task_progression(task_title: String, add_progression: float) -> void:
	if daily_task.has(task_title):
		daily_task[task_title]["progress"] += add_progression


## Titles of today's tasks (excludes the "unix_datestamp" entry).
func get_daily_task_titles() -> Array:
	return daily_task.keys().filter(func(key): return key != "unix_datestamp")


func daily_task_from_db() -> void:
	PhpRequest.get_daily_tasks()
	await PhpRequest.http_request.request_completed
	if not PhpRequest.api_no_error:
		return
	var formatted := {}
	for row in PhpRequest.clean_response:
		var task := {}
		for key in row:
			if key != "task_title":
				task[key] = row[key]
		formatted[row["task_title"]] = task
	var file := FileAccess.open(DAILY_TASK_REPO_PATH, FileAccess.WRITE)
	file.store_line(JSON.stringify(formatted, "\t"))
	file.close()


func daily_task_from_file() -> void:
	var source := FileAccess.open(DAILY_TASK_DEFAULTS_PATH, FileAccess.READ)
	var target := FileAccess.open(DAILY_TASK_REPO_PATH, FileAccess.WRITE)
	target.store_string(source.get_as_text())
	target.close()
	source.close()


# --- Backend sync ----------------------------------------------------------------

func query_update() -> void:
	if not user_name:
		return
	PhpRequest.get_user_inventory(user_name)
	await PhpRequest.http_request.request_completed
	for item in PhpRequest.clean_response:
		var item_name: String = item["item_name"]
		if float(user_inventory[item_name + "_timestamp"]) <= float(item["timestamp"]):
			user_inventory[item_name] = item["quantity"]
			user_inventory[item_name + "_timestamp"] = item["timestamp"]
			user_inventory.erase("timestamp")
			update_local_save()
		else:
			PhpRequest.update_user_inventory(user_name, user_inventory)
			await PhpRequest.http_request.request_completed


## Sends local data to the server; if the server copy is newer it replaces
## the local data with it.
func sync_data() -> void:
	var inventory_items := get_user_inventory_local()
	var inventory_timestamps: Array = []
	for key in user_inventory:
		if key.contains("_timestamp"):
			inventory_timestamps.append(float(user_inventory[key]))
	var progress_timestamp: float = maxf(float(progress["timestamp"]), float(energy_system["timestamp"]))
	var timestamp: float = maxf(inventory_timestamps.max(), progress_timestamp)
	var progress_scores := progress.duplicate()
	progress_scores.erase("timestamp")

	PhpRequest.sync_data(user_name, timestamp, inventory_items, progress_scores, energy_system["energy"])
	await PhpRequest.http_request.request_completed

	if PhpRequest.clean_response != "db_updated" and PhpRequest.clean_response != "success":
		var result: Dictionary = JSON.parse_string(PhpRequest.clean_response)
		progress = result["account_progress"]
		user_inventory = result["user_inventory"]
		energy_system["energy"] = int(result["energy"])
		energy_system["timestamp"] = Time.get_unix_time_from_system()
		daily_task_reset()
		update_local_save()
