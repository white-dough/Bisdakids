extends Node2D
## Hidden-object playfield. Picks the objects to find, handles taps on them
## and keeps the HUD's object list up to date.
## Expected children: Objects (Area2D objects), HandleTaps.

signal object_found_signal(object_found: Area2D)

const VISIBLE_SLOTS := 5        # objects listed in the HUD at a time
const CLICK_ABUSE_MAX := 5      # wrong taps allowed per reset window
const CLICK_ABUSE_WINDOW := 3.0 # seconds
const MAX_TAP_RESULTS := 10

var current_objects: Array = []
var history_current_objects: Array = []
var _selected_objects: Array = []
var _click_abuse_counter: int = 0

@onready var level: Level = Level.of(self)
@onready var handle_taps: Node2D = $HandleTaps
@onready var tap_penalty_timer: Timer = $HandleTaps/Timer


## Connected to the level's `ready` signal in each level scene.
func _on_level_ready() -> void:
	_selected_objects = _select_random_objects(level.count_of_objects_to_find)
	_populate_current_objects(null)

	var click_abuse_reset_timer := Timer.new()
	click_abuse_reset_timer.wait_time = CLICK_ABUSE_WINDOW
	click_abuse_reset_timer.timeout.connect(func(): _click_abuse_counter = 0)
	add_child(click_abuse_reset_timer)
	click_abuse_reset_timer.start()

	tap_penalty_timer.timeout.connect(handle_taps.hide)
	handle_taps.visibility_changed.connect(_on_handle_taps_visibility_changed)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_released("click_primary"):
		return
	var object_found := _get_topmost_object_at(get_global_mouse_position())
	if object_found and object_found.is_visible_in_tree() and object_found in current_objects:
		object_found_signal.emit(object_found)
		_populate_current_objects(object_found)
		Audio.play_sfx(Audio.CORRECT_SFX)
	else:
		_click_abuse_counter += 1
		if _click_abuse_counter > CLICK_ABUSE_MAX:
			tap_penalty_timer.start()
			handle_taps.show()


func _select_random_objects(count: int) -> Array:
	var objects := $Objects.get_children()
	objects.shuffle()
	return objects.slice(0, mini(count, objects.size()))


## Removes `object_found` from the visible list (if any) and refills the
## empty slot with the next selected object, keeping list order stable.
func _populate_current_objects(object_found) -> void:
	var remove_index := current_objects.find(object_found)
	history_current_objects.erase(object_found)
	if remove_index > -1:
		current_objects.remove_at(remove_index)
	while current_objects.size() < VISIBLE_SLOTS:
		var next_object = null if _selected_objects.is_empty() else _selected_objects.pop_front()
		if next_object:
			history_current_objects.append(next_object)
			if remove_index > -1:
				current_objects.insert(remove_index, next_object)
			else:
				current_objects.append(next_object)
		else:
			current_objects.append("")

	var names: Array = current_objects.map(
		func(object): return String(object.name) if object is Node else "")
	level.hud.object_list_label(names)
	level.hud.current_objects = current_objects
	level.hud.history_current_objects = history_current_objects


## Returns the top-most Area2D under `point`, or null.
func _get_topmost_object_at(point: Vector2) -> Area2D:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hits := get_world_2d().direct_space_state.intersect_point(query, MAX_TAP_RESULTS)
	var topmost: Area2D = null
	for hit in hits:
		var collider = hit["collider"]
		if topmost == null or collider.is_greater_than(topmost):
			topmost = collider
	return topmost


func _on_handle_taps_visibility_changed() -> void:
	if handle_taps.visible:
		Audio.play_sfx(Audio.INCORRECT_SFX)
