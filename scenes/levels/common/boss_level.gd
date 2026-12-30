class_name BossLevel
extends Level
## A level made of several waves: the hidden-object wave, then a riddle,
## an identification question and a drag-and-drop sentence.
## Each wave calls `wave_finished()` when solved.

const FINAL_WAVE := 5

@onready var wave_bar: TextureProgressBar = $WaveProg/WaveProg
@onready var current_wave: int = int(wave_bar.value)
@onready var wave_background: CanvasLayer = $GameScene/Background2
@onready var riddle_wave: CanvasLayer = $GameScene/BossTigmu12
@onready var identification_wave: CanvasLayer = $GameScene/BossIdentification13
@onready var drag_and_drop_wave: CanvasLayer = $"GameScene/drag&drop"


func _get_bgm() -> AudioStream:
	return Audio.BOSS_BGM


func _on_level_finished(time_left: float) -> void:
	# The HUD reports "finished" when the hidden-object wave is cleared.
	if time_left > 0:
		wave_finished()
	else:
		wave_background.hide()
		riddle_wave.hide()
		identification_wave.hide()
		show_failure()


func wave_finished() -> void:
	current_wave += 1
	wave_bar.value = current_wave
	wave_background.show()
	match current_wave:
		2:
			riddle_wave.show()
			hud.disable_hints()
		3:
			riddle_wave.hide()
			identification_wave.show()
		4:
			identification_wave.hide()
			drag_and_drop_wave.show()
		FINAL_WAVE:
			wave_background.hide()
			drag_and_drop_wave.hide()
			show_success(int(hud.timer.time_left))
