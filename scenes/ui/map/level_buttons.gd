extends Control
## Level buttons on the map. Each child button is named after its level key
## ("level1" ...) and has a star progress bar as its first child.

var _selected_level: String = ""

@onready var modal: CanvasLayer = $"../LevelModal"
@onready var modal_close_btn: TextureButton = $"../LevelModal/ModalPanel/CloseBtn"
@onready var modal_title_lbl: Label = $"../LevelModal/ModalPanel/TitleContainer/TitleLbl"
@onready var modal_scoretxt_lbl: Label = $"../LevelModal/ModalPanel/ContentContainer/HBoxContainer/HighscoreTxtLbl"
@onready var modal_score_lbl: Label = $"../LevelModal/ModalPanel/ContentContainer/HBoxContainer/HighscoreLbl"
@onready var modal_play_btn: TextureButton = $"../LevelModal/ModalPanel/BtnContainer/PlayBtn"
@onready var modal_star_bar: TextureProgressBar = $"../LevelModal/ModalPanel/StarBar"
@onready var no_energy_dialog: CanvasLayer = $"../no_energy"


func _ready() -> void:
	for button in get_children():
		button.pressed.connect(_show_level_modal.bind(String(button.name)))
	_unlock_level_buttons()
	modal_close_btn.pressed.connect(_close_modal)
	modal_play_btn.pressed.connect(_on_play_pressed)


## Unlocks every completed level plus the first uncompleted one, and shows
## stars for completed levels.
func _unlock_level_buttons() -> void:
	var buttons := get_children()
	for i in buttons.size():
		var button: TextureButton = buttons[i]
		var highscore: int = Game.progress.get(String(button.name), 0)
		button.disabled = false
		if highscore > 0:
			var stars: TextureProgressBar = button.get_child(0)
			stars.value = highscore
			stars.visible = true
		else:
			break


func _show_level_modal(level_key: String) -> void:
	Audio.play_sfx(Audio.LEVEL_BTN_SFX)
	_selected_level = level_key
	var highscore: int = Game.progress[level_key]
	modal_title_lbl.text = LevelCatalog.title(level_key)
	modal_score_lbl.text = str(highscore)
	modal_star_bar.value = highscore
	modal_score_lbl.visible = highscore > 0
	modal_scoretxt_lbl.visible = highscore > 0
	modal.show()


func _on_play_pressed() -> void:
	if not Game.start_level(_selected_level):
		no_energy_dialog.show()


func _close_modal() -> void:
	Audio.play_sfx(Audio.CLOSE_BTN_SFX)
	modal.hide()
