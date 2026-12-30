extends CanvasLayer
## Account screen for guests: go to login or sign-up.

@onready var modal_host: ModalHost = get_parent()


func _ready() -> void:
	$NotLoggedInPnl/ContentVBox/LoginSignupHbox/LoginBtn.pressed.connect(
		modal_host.open_modal_path.bind(ScenePaths.LOGIN, Audio.NORMAL_BTN_SFX))
	$NotLoggedInPnl/ContentVBox/LoginSignupHbox/SignupBtn.pressed.connect(
		modal_host.open_modal_path.bind(ScenePaths.SIGNUP, Audio.NORMAL_BTN_SFX))
	$NotLoggedInPnl/BackBtn.pressed.connect(
		modal_host.open_modal_path.bind(ScenePaths.SETTINGS, Audio.CLOSE_BTN_SFX))
