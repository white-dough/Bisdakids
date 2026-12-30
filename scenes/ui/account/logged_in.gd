extends CanvasLayer
## Account screen for a logged-in player: sync, logout, back.

@onready var modal_host: ModalHost = get_parent()
@onready var logged_user_label: Label = $LoggedInPnl/ContentVBox/LabelsVBox/LoggedLbl


func _ready() -> void:
	logged_user_label.text = Game.user_name


func _on_back_btn_pressed() -> void:
	modal_host.open_modal_path(ScenePaths.SETTINGS, Audio.CLOSE_BTN_SFX)


func _on_logout_btn_pressed() -> void:
	Game.reset_data()
	modal_host.open_modal_path(ScenePaths.NOT_LOGGED_IN, Audio.CLOSE_BTN_SFX)


## Pushes local data to the server (or pulls it if the server copy is newer).
func _on_sync_btn_pressed() -> void:
	Audio.play_sfx(Audio.NORMAL_BTN_SFX)
	await Game.sync_data()
