class_name Level
extends Node2D
## Root of a hidden-object level.
## Wires the HUD to the result popups, computes the score and saves progress.
## Expected children: HUD, GameScene, VictoryTriumph, GameOver,
## LevelCompleted, LevelFailed.

const MAX_SCORE := 5000
const RESULT_DELAY := 3.0  # seconds the victory/game-over banner stays up

## Save key of this level, e.g. "level1" (see LevelCatalog).
@export var level_name: String
## Time limit in seconds.
@export var level_time: float
## Number displayed on the result banners.
@export var level_num: int

var count_of_objects_to_find: int = 10

@onready var hud: Hud = $HUD
@onready var success_prompt: CanvasLayer = $VictoryTriumph
@onready var failed_prompt: CanvasLayer = $GameOver
@onready var level_failed: CanvasLayer = $LevelFailed
@onready var level_success: CanvasLayer = $LevelCompleted
@onready var star_bar: TextureProgressBar = level_success.find_child("StarBar")
@onready var highscore_label: Label = level_success.find_child("HighscoreLbl")
@onready var score_label: Label = level_success.find_child("ScoreLbl")


## Returns the Level that `node` belongs to (walks up the tree).
static func of(node: Node) -> Level:
	var current := node
	while current != null and not current is Level:
		current = current.get_parent()
	return current


func _ready() -> void:
	Audio.play_bgm(_get_bgm())
	hud.level_finished.connect(_on_level_finished)
	success_prompt.visibility_changed.connect(_show_interstitial_ad)
	failed_prompt.visibility_changed.connect(_show_interstitial_ad)
	BannerAds.ad_view.hide()


func _get_bgm() -> AudioStream:
	return Audio.LEVELS_BGM


func _on_level_finished(time_left: float) -> void:
	if time_left > 0:
		show_success(time_left)
	else:
		show_failure()


func show_success(time_left: float) -> void:
	Audio.play_bgm(Audio.SUCCESS_SFX)
	success_prompt.show()
	await _wait(RESULT_DELAY)
	var score := int(MAX_SCORE * (time_left / level_time))
	highscore_label.text = str(Game.submit_score(level_name, score))
	score_label.text = str(score)
	star_bar.value = score
	level_success.show()
	Game.daily_task_progression("Score", float(score))
	Game.daily_task_progression("Level Finish", 1)
	Game.daily_task_progression("Detective", count_of_objects_to_find)


func show_failure() -> void:
	Audio.play_bgm(Audio.FAIL_SFX)
	failed_prompt.show()
	await _wait(RESULT_DELAY)
	level_failed.show()


func _show_interstitial_ad() -> void:
	if not Game.premium:
		InterstitialAds.load_show_interstitial()


## Waits using a child Timer so the wait is cancelled if the level is freed.
func _wait(seconds: float) -> void:
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = seconds
	add_child(timer)
	timer.start()
	await timer.timeout
	timer.queue_free()
