class_name FloatingSprite
extends Sprite2D
## Gently bobs the sprite up and down around its starting position.

## Peak vertical offset in pixels.
@export var amplitude: float = 20.0
## Controls the bobbing speed; larger values float more slowly.
@export var period: float = 2.5

var _time: float = 0.0
var _origin: Vector2


func _ready() -> void:
	_origin = position


func _process(delta: float) -> void:
	_time += delta
	position.y = _origin.y + sin(_time / period) * amplitude
