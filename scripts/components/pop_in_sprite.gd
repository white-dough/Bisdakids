class_name PopInSprite
extends Sprite2D
## Grows the sprite from nothing to full size once, when it first appears.

## Multiplier on the sine curve; higher values pop in faster.
@export var scale_factor: float = 1.5

var _time: float = 0.0
var _has_popped_up: bool = false


func _process(delta: float) -> void:
	if _has_popped_up:
		return
	_time += delta
	var scale_value := sin(_time) * scale_factor
	scale = Vector2(scale_value, scale_value)
	if scale_value >= 1.0:
		_has_popped_up = true
		scale = Vector2.ONE
