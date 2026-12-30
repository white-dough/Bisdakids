class_name MainMenu
extends Node
## Main menu: currency display, play/credits buttons. Popups are handled by
## the child ModalHost ("Modal").

## Set before switching to the main menu to open the store immediately
## (used by the "buy more" buttons of the no-energy / no-coins dialogs).
static var open_store_on_load: bool = false

@onready var energy_label: Label = $Control/HBoxContainer/energy_lbl
@onready var coin_label: Label = $Control/HBoxContainer/Coin_lbl
@onready var modal_host: ModalHost = $Modal


func _ready() -> void:
	Audio.ensure_bgm(Audio.MAIN_BGM)
	_refresh_currency_labels()
	if not Game.premium:
		BannerAds.ad_view.show()
	if open_store_on_load:
		open_store_on_load = false
		modal_host.open_modal(load(ScenePaths.STORE))


func _refresh_currency_labels() -> void:
	energy_label.text = str(Game.energy_system["energy"])
	coin_label.text = str(Game.user_inventory["coin"])


func _on_modal_child_exiting_tree(_node: Node) -> void:
	_refresh_currency_labels()


func _on_play_pressed() -> void:
	Audio.play_sfx(Audio.NORMAL_BTN_SFX)
	get_tree().change_scene_to_file(ScenePaths.MAP)


func _on_credits_pressed() -> void:
	Audio.play_sfx(Audio.NORMAL_BTN_SFX)
	get_tree().change_scene_to_file(ScenePaths.CREDITS)
