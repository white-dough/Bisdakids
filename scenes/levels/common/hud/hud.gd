class_name Hud
extends CanvasLayer
## In-level HUD: objects-to-find list with long-press definitions, the level
## timer, hint and time-freeze power-ups, and the in-game settings button.

signal clue_pressed(object_clue)
signal level_finished(time_finished: float)

const PENALTY_EFFECT_DURATION := 1.5

var current_objects: Array = []
var history_current_objects: Array = []
var _objects_to_find: Array = []
var _definitions: Dictionary = {}

@onready var level: Level = get_parent()
@onready var object_list_container: VBoxContainer = $ColorRect/Panel/ContainerHUD/Objectlist
@onready var description_container: CanvasLayer = $ColorRect/Panel/CanvasLayer
@onready var timer: Timer = $ColorRect/Panel/ContainerHUD/TimerBar/Timer
@onready var timer_lbl: Label = $ColorRect/Panel/ContainerHUD/TimerBar/TimeLbl
@onready var progress_bar: TextureProgressBar = $ColorRect/Panel/ContainerHUD/TimerBar/ProgressBar
@onready var time_froze_sprite: Sprite2D = $ColorRect/Panel/ContainerHUD/TimerBar/TimeFroze
@onready var time_minus_sprite: Sprite2D = $ColorRect/Panel/ContainerHUD/TimerBar/TimeMinus
@onready var hint_button: TextureButton = $ColorRect/Panel/ContainerHUD/Clue
@onready var hint_lbl: Label = $ColorRect/Panel/ContainerHUD/Clue/HintLbl
@onready var time_freeze_lbl: Label = $TimeFreeze/TimeFreezeLbl
@onready var pause_timer: Timer = $TimeFreeze/PauseTimer


func _ready() -> void:
	_definitions = Game.get_word_definitions(level.level_name)


## Connected to the level's `ready` signal in each level scene.
func _on_level_ready() -> void:
	_update_item_labels()
	_connect_label_long_press()
	progress_bar.max_value = level.level_time
	progress_bar.rounded = true
	timer.one_shot = true
	timer.start(level.level_time)
	pause_timer.timeout.connect(_toggle_time_freeze)


func _process(_delta: float) -> void:
	progress_bar.value = timer.time_left
	timer_lbl.text = "%d:%02d" % [floor(timer.time_left / 60), int(timer.time_left) % 60]


## Called by the game scene whenever the list of objects to find changes.
## An empty string marks a slot with nothing left to find.
func object_list_label(current_objects_strings: Array) -> void:
	_objects_to_find = current_objects_strings
	for i in object_list_container.get_child_count():
		var object_name: String = current_objects_strings[i]
		object_list_container.get_child(i).text = object_name
		if _definitions.has(object_name):
			description_container.get_child(i).text = _definitions[object_name]
	if current_objects_strings.all(func(object_name): return object_name == ""):
		level_finished.emit(timer.time_left)


## Wrong-answer penalty used by the boss waves: removes time and flashes "-1:00".
func apply_time_penalty(seconds: float = 60.0) -> void:
	if timer.time_left - seconds < 0:
		timer.start(0.05)
		return
	timer.start(timer.time_left - seconds)
	time_minus_sprite.visible = true
	await get_tree().create_timer(PENALTY_EFFECT_DURATION).timeout
	time_minus_sprite.visible = false


func disable_hints() -> void:
	hint_button.disabled = true
	hint_lbl.visible = false


func _on_clue_pressed() -> void:
	if not Game.use_item("hint"):
		return
	Audio.play_sfx(Audio.HINT_SFX)
	if not history_current_objects.is_empty():
		clue_pressed.emit(history_current_objects.pop_front())
	else:
		clue_pressed.emit(current_objects.pick_random())
	_update_item_labels()


func _on_time_freeze_pressed() -> void:
	if not pause_timer.is_stopped() or not Game.use_item("time_freeze"):
		return
	pause_timer.start()
	_toggle_time_freeze()
	_update_item_labels()


func _on_timer_timeout() -> void:
	if level.level_success.visible:
		return
	level_finished.emit(0)


func _on_settings_pressed() -> void:
	Audio.play_sfx(Audio.WOOD_BTN_SFX)
	add_child(load(ScenePaths.GAMEPLAY_SETTINGS).instantiate())


## Pauses the level timer while the freeze power-up is active.
func _toggle_time_freeze() -> void:
	Audio.play_sfx(Audio.FREEZE_SFX)
	timer.paused = not timer.paused
	time_froze_sprite.visible = timer.paused


func _update_item_labels() -> void:
	hint_lbl.text = str(Game.user_inventory["hint"])
	time_freeze_lbl.text = str(Game.user_inventory["time_freeze"])


# --- Long-press word definitions -------------------------------------------------

func _connect_label_long_press() -> void:
	for i in object_list_container.get_child_count():
		var label: Control = object_list_container.get_child(i)
		label.gui_input.connect(_on_label_gui_input.bind(i))


func _on_label_gui_input(event: InputEvent, index: int) -> void:
	if not event is InputEventMouseButton:
		return
	Audio.play_sfx(Audio.BOOK_FLIP_SFX)
	var description: Label = description_container.get_child(index)
	if event.pressed:
		description.visible = true
		Audio.play_object_voice(_objects_to_find[index])
	elif event.button_index == MOUSE_BUTTON_LEFT:
		description.visible = false
