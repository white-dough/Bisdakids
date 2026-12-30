extends ModalDialog
## Dialog offering to send the player to the store (no energy / not enough coins).


func open_store() -> void:
	Audio.play_sfx(Audio.NORMAL_BTN_SFX)
	MainMenu.open_store_on_load = true
	get_tree().change_scene_to_file(ScenePaths.MAIN_MENU)
