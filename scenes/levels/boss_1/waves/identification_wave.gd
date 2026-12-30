extends CanvasLayer
## Boss wave 3: type the answer to an identification question.

@export var correct_answer: String = "EDAD"

@onready var level: BossLevel = Level.of(self)
@onready var answer_input: LineEdit = $LabelsVbox/AnswerInput


func _ready() -> void:
	answer_input.text_submitted.connect(_on_answer_submitted)


func _on_answer_submitted(answer: String) -> void:
	if answer.to_upper() == correct_answer:
		Audio.play_sfx(Audio.CORRECT_SFX)
		level.wave_finished()
		answer_input.clear()
		return
	await WrongAnswerFeedback.play(level, answer_input, true)
	answer_input.clear()
