extends CanvasLayer
## Sign-up form.

const ERROR_TITLE := "WALA NA BUHAT ANG AKAWNT!"

@onready var modal_host: ModalHost = get_parent()
@onready var username_input: LineEdit = $SignupPnl/ContentVBox/FirstInputVBox/UsernameInput
@onready var password_input: LineEdit = $SignupPnl/ContentVBox/SecondInputVBox/PasswordInput
@onready var confirm_password_input: LineEdit = $SignupPnl/ContentVBox/ThirdInputVBox/ConfirmPasswordInput


func _on_signup_btn_pressed() -> void:
	Audio.play_sfx(Audio.NORMAL_BTN_SFX)
	var user_name := username_input.text
	var password := password_input.text
	var validation_error := _validate(user_name, password, confirm_password_input.text)
	if not validation_error.is_empty():
		modal_host.error_modal.show_error(ERROR_TITLE, validation_error)
		return

	PhpRequest.register(user_name, password)
	await PhpRequest.http_request.request_completed
	if PhpRequest.clean_response == "success":
		Game.user_name = user_name
		Game.update_local_save()
		await Game.sync_data()
		modal_host.open_modal(load(ScenePaths.LOGGED_IN))
	elif not PhpRequest.api_no_error:
		modal_host.error_modal.show_error("WALAY TUBAG GIKAN SA SERBER!",
			"Palihug pagpailob kanamo samtang amo kinang giayo ang problema sa serber.")
	else:
		modal_host.error_modal.show_error(ERROR_TITLE, "Naa nay naggamit ani na username.")


## Returns an error description, or "" when the form is valid.
func _validate(user_name: String, password: String, confirm_password: String) -> String:
	if user_name.is_empty():
		return "Ang pangalan dili pwede na blangkohan. Palihug suwayi pag-usab."
	if password.is_empty() or confirm_password.is_empty():
		return "Ang password dili pwede na blangkohan. Palihug suwayi pag-usab."
	if password != confirm_password:
		return "Ang mga password sa akawnt dili magkapareho. Palihug suwayi pag-usab."
	return ""


func _on_back_btn_pressed() -> void:
	modal_host.open_modal_path(ScenePaths.NOT_LOGGED_IN, Audio.CLOSE_BTN_SFX)
