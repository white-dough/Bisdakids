extends CanvasLayer
## Daily task popup: shows today's tasks and lets the player claim rewards.

var _task_titles: Array = []

@onready var task_panels: Array[Node] = $DailyTaskPnl/DailyTaskVbox/TaskListVbox.get_children()
@onready var not_done_dialog: CanvasLayer = $Dtask_notyetdone
@onready var claim_dialog: CanvasLayer = $Dtask_claim
@onready var already_claimed_dialog: CanvasLayer = $Dtask_claimed


func _ready() -> void:
	Game.daily_task_logic()
	_task_titles = Game.get_daily_task_titles()
	for i in task_panels.size():
		task_panels[i].get_node("RewardPnlcont/RewardBtn").pressed.connect(_on_claim_pressed.bind(i))
		if i < _task_titles.size():
			_fill_panel(task_panels[i], _task_titles[i])


func _fill_panel(panel: Node, title: String) -> void:
	var task: Dictionary = Game.daily_task[title]
	var bar: ProgressBar = panel.get_node("TaskDetailVbox/ProgressBar")
	bar.max_value = float(task["goal"])
	bar.value = float(task["progress"])
	panel.get_node("TaskDetailVbox/TaskTitleLbl").text = title
	panel.get_node("TaskDetailVbox/TaskDescLbl").text = str(task["task_desc"])
	panel.get_node("TaskDetailVbox/ProgressBar/ProgressLbl").text = "%s out of %s" % [bar.value, task["goal"]]
	panel.get_node("RewardPnlcont/RewardQuantityLbl").text = "x%s" % task["reward_quantity"]
	panel.get_node("RewardPnlcont/RewardLbl").text = str(task["reward"])
	panel.get_node("RewardPnlcont/RewardImg").texture = ItemCatalog.texture(task["reward"])


func _on_claim_pressed(index: int) -> void:
	if index >= _task_titles.size():
		return
	var panel := task_panels[index]
	var task: Dictionary = Game.daily_task[_task_titles[index]]
	var bar: ProgressBar = panel.get_node("TaskDetailVbox/ProgressBar")
	var claim_flag: CheckButton = panel.get_node("TaskDetailVbox/ClaimFlag")
	if bar.value < bar.max_value or claim_flag.button_pressed:
		not_done_dialog.show()
		return
	if task["claimed"]:
		already_claimed_dialog.show()
		return
	task["claimed"] = true
	Audio.play_sfx(Audio.DAILY_TASK_CLAIM_SFX)
	Game.add_item(task["reward"], int(task["reward_quantity"]))
	Game.update_local_save()
	claim_dialog.show()


func _on_close_btn_pressed() -> void:
	Audio.play_sfx(Audio.CLOSE_BTN_SFX)
	queue_free()
