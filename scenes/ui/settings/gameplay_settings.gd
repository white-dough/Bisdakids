extends CanvasLayer
## In-level pause/settings panel (child of the HUD). Home / retry / map each
## ask for confirmation through a sibling confirm dialog first.


func _on_home_btn_pressed() -> void:
	_confirm("home_confirm", func(): get_tree().change_scene_to_file(ScenePaths.MAIN_MENU))


func _on_retry_btn_pressed() -> void:
	_confirm("restart_confirm", func(): get_tree().reload_current_scene())


func _on_map_btn_pressed() -> void:
	_confirm("map_confirm", func(): get_tree().change_scene_to_file(ScenePaths.MAP))


func _on_close_btn_pressed() -> void:
	Audio.play_sfx(Audio.CLOSE_BTN_SFX)
	queue_free()


## Shows the HUD's confirm dialog `dialog_name`; its "yes" button runs `action`.
func _confirm(dialog_name: String, action: Callable) -> void:
	var dialog: CanvasLayer = get_parent().get_node(dialog_name)
	var yes_btn: BaseButton = dialog.get_node("ModalPanel2/Content_Container/yes_btn")
	for connection in yes_btn.pressed.get_connections():
		yes_btn.pressed.disconnect(connection["callable"])
	yes_btn.pressed.connect(func():
		dialog.hide()
		Audio.play_sfx(Audio.NORMAL_BTN_SFX)
		action.call())
	dialog.show()
