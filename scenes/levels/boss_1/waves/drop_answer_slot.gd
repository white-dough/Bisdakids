extends TextureRect
## A blank in the drag-and-drop sentence. Accepts words from the group with
## the same name ("AnswerFldN"); the last slot finishes the wave.

const LAST_SLOT := "AnswerFld5"

@onready var level: BossLevel = Level.of(self)
@onready var default_texture: Texture2D = texture


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data["group_node"].name == name


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data["name"] != "CorrectAnswer":
		texture = default_texture
		WrongAnswerFeedback.play(level, data["node"])
		return
	texture = data["texture"]
	Audio.play_sfx(Audio.CORRECT_SFX)
	if name == LAST_SLOT:
		level.wave_finished()
	else:
		data["group_node"].queue_free()
		data["next_group"].show()
