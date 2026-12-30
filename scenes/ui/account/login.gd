extends CanvasLayer
## Login form.

@onready var modal_host: ModalHost = get_parent()
@onready var username_input: LineEdit = $LoginPnl/ContentVBox/FirstInputHBox/UsernameInput
@onready var password_input: LineEdit = $LoginPnl/ContentVBox/SecondInputHBox/PasswordInput


func _on_login_btn_pressed() -> void:
	Audio.play_sfx(Audio.NORMAL_BTN_SFX)
	var user_name := username_input.text
	var password := password_input.text
	if user_name.strip_edges().is_empty() or password.strip_edges().is_empty():
		modal_host.error_modal.show_error("BLANGKO NGA DETALYE!",
			"Dili mahimo nga walay ihatag nga detalye.")
		return

	PhpRequest.login(user_name, password)
	await PhpRequest.http_request.request_completed
	if PhpRequest.clean_response == "ErrPHP":
		modal_host.error_modal.show_error("WALA NATARUNG ANG KONEKSIYON SA DATABASE!",
			"Dili mahimo ang koneksiyon sa server sa pagproseso sa kani na akawnt. Susi-a sa ang imong internet ug balik usab.")
	elif PhpRequest.clean_response == "failed":
		modal_host.error_modal.show_error("DILI MAKASULOD SA AKAWNT",
			"Ang mga kredensiyal sa akawnt dili magkapareho. Palihug suwayi pag-usab.")
	else:
		Game.reset_data()
		Game.user_name = PhpRequest.clean_response
		Game.sync_data()  # pulls the account's data and saves it locally
		Game.update_local_save()
		modal_host.open_modal(load(ScenePaths.LOGGED_IN))


func _on_back_btn_pressed() -> void:
	modal_host.open_modal_path(ScenePaths.NOT_LOGGED_IN, Audio.CLOSE_BTN_SFX)
