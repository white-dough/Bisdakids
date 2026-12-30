extends CanvasLayer
## Boss wave 2: pick the answer to a riddle ("tigmo") from four choices.

@export var correct_answer: String = "Korona"

@onready var level: BossLevel = Level.of(self)
@onready var choice_labels: Array[Node] = $Choices.get_children()


func _ready() -> void:
	for label in choice_labels:
		label.gui_input.connect(_on_choice_gui_input.bind(label))


func _on_choice_gui_input(event: InputEvent, choice: Label) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	if choice.text == correct_answer:
		Audio.play_sfx(Audio.CORRECT_SFX)
		level.wave_finished()
	else:
		WrongAnswerFeedback.play(level, choice)
