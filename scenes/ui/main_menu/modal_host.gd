class_name ModalHost
extends Control
## Holds the main menu's popup (settings, store, account screens, ...).
## Only one popup is open at a time; the ErrorModal child is always kept.

@onready var error_modal: ErrorModal = $ErrorModal


func _ready() -> void:
	var buttons := $"../Control/HBoxContainer2"
	_bind_button(buttons.get_node("Settings"), ScenePaths.SETTINGS, Audio.CLOSE_BTN_SFX)
	_bind_button(buttons.get_node("Shop"), ScenePaths.STORE, Audio.WOOD_BTN_SFX)
	_bind_button(buttons.get_node("Inventory"), ScenePaths.INVENTORY, Audio.WOOD_BTN_SFX)
	_bind_button(buttons.get_node("DailyTask"), ScenePaths.DAILY_TASK, Audio.WOOD_BTN_SFX)
	_bind_button($"../Control/VBoxContainer/Quit", ScenePaths.QUIT_DIALOG, Audio.CLOSE_BTN_SFX)


## Replaces the current popup with a new instance of `scene`.
func open_modal(scene: PackedScene) -> Node:
	for child in get_children():
		if child != error_modal:
			child.queue_free()
	var popup := scene.instantiate()
	add_child(popup)
	return popup


## Plays `sfx` and opens the popup at `scene_path`.
func open_modal_path(scene_path: String, sfx: AudioStream) -> void:
	Audio.play_sfx(sfx)
	open_modal(load(scene_path))


func _bind_button(button: BaseButton, scene_path: String, sfx: AudioStream) -> void:
	button.pressed.connect(open_modal_path.bind(scene_path, sfx))
