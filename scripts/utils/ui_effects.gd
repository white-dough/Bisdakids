class_name UiEffects
## Small reusable tween effects.

const _SHAKE_STEPS := [
	[Vector2(-3, 5), 0.1],
	[Vector2(2, 7), 0.2],
	[Vector2(-5, -4), 0.2],
	[Vector2(1, 6), 0.2],
	[Vector2(4, -3), 0.2],
	[Vector2(-7, 2), 0.1],
]


## Shakes a CanvasItem around its current position (wrong-answer feedback)
## and restores the original position afterwards. Await the result to wait
## for the shake to finish.
static func shake(target: CanvasItem) -> void:
	var origin: Vector2 = target.position
	var tween := target.create_tween()
	for step in _SHAKE_STEPS:
		tween.tween_property(target, "position", origin + step[0], step[1])
	await tween.finished
	target.position = origin
