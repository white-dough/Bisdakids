extends CanvasLayer
## Map overlay: currency labels, home and settings buttons.

@onready var energy_label: Label = $HBoxContainer/energy_lbl
@onready var coin_label: Label = $HBoxContainer/Coin_lbl


func _ready() -> void:
	energy_label.text = str(Game.energy_system["energy"])
	coin_label.text = str(Game.user_inventory["coin"])


func _on_home_btn_pressed() -> void:
	Audio.play_sfx(Audio.WOOD_BTN_SFX)
	get_tree().change_scene_to_file(ScenePaths.MAIN_MENU)


func _on_settings_pressed() -> void:
	Audio.play_sfx(Audio.WOOD_BTN_SFX)
	get_parent().add_child(load(ScenePaths.MAP_SETTINGS).instantiate())
