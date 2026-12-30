class_name ModalDialog
extends CanvasLayer
## Base class for popup dialogs.
## Wire the dialog's "X" button to `close()` and its neutral buttons
## ("No", "Okay", "Dili") to `dismiss()`.

## Free the dialog when it is closed instead of just hiding it.
## Use this for dialogs that are instanced on demand.
@export var free_on_close: bool = false


func close() -> void:
	Audio.play_sfx(Audio.CLOSE_BTN_SFX)
	_finish()


func dismiss() -> void:
	Audio.play_sfx(Audio.NORMAL_BTN_SFX)
	_finish()


func _finish() -> void:
	if free_on_close:
		queue_free()
	else:
		hide()
