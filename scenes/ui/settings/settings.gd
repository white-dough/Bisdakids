extends CanvasLayer
## Main menu settings: volume sliders and the account button, which is only
## enabled while the device is online.

const INTERNET_CHECK_INTERVAL := 1.0

@onready var modal_host: ModalHost = get_parent()
@onready var account_button: TextureButton = $SettingsPnl/SettingsVbox/AccountBtn
@onready var check_internet_timer := Timer.new()


func _ready() -> void:
	account_button.disabled = true
	check_internet_timer.wait_time = INTERNET_CHECK_INTERVAL
	check_internet_timer.one_shot = true
	check_internet_timer.timeout.connect(_check_internet)
	add_child(check_internet_timer)
	check_internet_timer.start()


func _check_internet() -> void:
	account_button.disabled = not await Game.is_online()
	check_internet_timer.start()


func _on_close_btn_pressed() -> void:
	Audio.play_sfx(Audio.CLOSE_BTN_SFX)
	queue_free()


func _on_account_btn_pressed() -> void:
	var scene_path := ScenePaths.NOT_LOGGED_IN if Game.user_name == null else ScenePaths.LOGGED_IN
	modal_host.open_modal_path(scene_path, Audio.NORMAL_BTN_SFX)
