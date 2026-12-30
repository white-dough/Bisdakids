extends Node2D
## "Too many taps" overlay shown by the game scene; displays the lock-out countdown.

@onready var timer: Timer = $Timer
@onready var time_lbl: Label = $VBoxContainer/TimeLbl


func _process(_delta: float) -> void:
	time_lbl.text = "%d:%02d" % [floor(timer.time_left / 60), int(timer.time_left) % 60]
