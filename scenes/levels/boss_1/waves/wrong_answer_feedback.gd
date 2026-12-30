class_name WrongAnswerFeedback
## Shared feedback for a wrong answer in a boss wave: error sound, time
## penalty on the HUD, optional red highlight, and a shake.

const RED_STYLEBOX: StyleBox = preload("res://themes/tigmo_red_lbl_stylebox.tres")


## Plays the full wrong-answer feedback on `target`.
## When `highlight` is true the target gets a red "normal" stylebox while shaking.
static func play(level: Level, target: Control, highlight: bool = false) -> void:
	Audio.play_sfx(Audio.INCORRECT_SFX)
	level.hud.apply_time_penalty()
	if highlight:
		target.add_theme_stylebox_override("normal", RED_STYLEBOX)
	await UiEffects.shake(target)
	if highlight and is_instance_valid(target):
		target.remove_theme_stylebox_override("normal")
