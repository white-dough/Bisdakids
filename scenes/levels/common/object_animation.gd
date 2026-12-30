extends Node2D
## Plays the "found" and "hint" animations for hidden objects, with a burst
## from the sibling ObjectFoundAnimation particles.

const FOUND_COLOR := Color("#f37cff")
const CLUE_COLOR := Color("#5f7cff")

@onready var particles: CPUParticles2D = $"../ObjectFoundAnimation/CPUParticles2D2"


func _on_game_scene_object_found_signal(object_found: Area2D) -> void:
	Audio.play_object_voice(object_found.name)
	# Animate a copy without collision so it can't be tapped again.
	var copy := object_found.duplicate()
	for child in copy.get_children():
		if child is CollisionPolygon2D:
			child.queue_free()
	add_child(copy)
	object_found.queue_free()
	_animate_object_found(copy)


func _on_hud_clue_pressed(object_clue: Node2D) -> void:
	_emit_particles(object_clue.position, CLUE_COLOR)
	var tween := create_tween()
	tween.tween_property(object_clue, "scale", Vector2(1.25, 1.25), 0.5)
	tween.tween_property(object_clue, "scale", Vector2(0.6, 0.6), 0.5)
	tween.tween_property(object_clue, "scale", Vector2(1.25, 1.25), 0.5)


func _animate_object_found(object_found: Node2D) -> void:
	_emit_particles(object_found.position, FOUND_COLOR)
	var tween := create_tween()
	for target_scale in [1.1, 1.2, 1.3, 0.6, 0.5]:
		tween.tween_property(object_found, "scale", Vector2(target_scale, target_scale), 0.2)
	tween.finished.connect(object_found.queue_free)


func _emit_particles(at: Vector2, color: Color) -> void:
	particles.position = at
	particles.color = color
	particles.emitting = true
