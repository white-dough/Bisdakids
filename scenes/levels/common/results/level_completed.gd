extends CanvasLayer
## "Level completed" panel: next level, replay or back to the map.

@onready var level: Level = Level.of(self)
@onready var no_energy_dialog: CanvasLayer = level.get_node("no_energy")


func _on_map_btn_pressed() -> void:
	get_tree().change_scene_to_file(ScenePaths.MAP)


func _on_playagain_btn_pressed() -> void:
	get_tree().reload_current_scene()


func _on_next_btn_pressed() -> void:
	var next_level := LevelCatalog.next_level(level.level_name)
	if next_level.is_empty():
		Audio.play_sfx(Audio.NORMAL_BTN_SFX)
		get_tree().change_scene_to_file(ScenePaths.MAP)
	elif not Game.start_level(next_level):
		no_energy_dialog.show()
