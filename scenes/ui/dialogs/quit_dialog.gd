extends ModalDialog
## Asks the player to confirm quitting the game.


func _on_yes_btn_pressed() -> void:
	Audio.play_sfx(Audio.CLOSE_BTN_SFX)
	await Audio.sfx_node.finished
	get_tree().quit()
