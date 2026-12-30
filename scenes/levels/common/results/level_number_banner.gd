extends CanvasLayer
## Result banner (victory / game over) that shows the current level number.

@export var level_label: Label


func _ready() -> void:
	level_label.text = str(Level.of(self).level_num)
