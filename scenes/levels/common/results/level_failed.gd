extends CanvasLayer
## "Level failed" panel: retry, back to the map or the main menu.


func _on_map_btn_pressed() -> void:
	get_tree().change_scene_to_file(ScenePaths.MAP)


func _on_home_btn_pressed() -> void:
	get_tree().change_scene_to_file(ScenePaths.MAIN_MENU)


func _on_retry_btn_pressed() -> void:
	get_tree().reload_current_scene()
