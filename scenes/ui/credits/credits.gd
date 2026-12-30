extends Node
## Credits screen.


func _on_texture_button_pressed() -> void:
	Audio.play_sfx(Audio.CLOSE_BTN_SFX)
	get_tree().change_scene_to_file(ScenePaths.MAIN_MENU)
