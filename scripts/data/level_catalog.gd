class_name LevelCatalog
## Static information about every playable level.
## The dictionary keys ("level1", ...) are the save/database keys used in
## `Game.progress` and `data/words.json`, so they must not be renamed.

const LEVELS := {
	"level1": {
		"title": "Lebel 1: Kalasangan sa Ginatilan",
		"scene": "res://scenes/levels/level_1/level_1.tscn",
		"energy_cost": 30,
	},
	"level2": {
		"title": "Lebel 2: Katubigan sa Oslob",
		"scene": "res://scenes/levels/level_2/level_2.tscn",
		"energy_cost": 30,
	},
	"level3": {
		"title": "Lebel 3: Merkado sa Carbon",
		"scene": "res://scenes/levels/level_3/level_3.tscn",
		"energy_cost": 30,
	},
	"level4": {
		"title": "Lebel 4: Balay sa kamalig",
		"scene": "res://scenes/levels/level_4/level_4.tscn",
		"energy_cost": 30,
	},
	"level5": {
		"title": "Lebel 5: Kastilyo sa Tuburan",
		"scene": "res://scenes/levels/boss_1/boss_1.tscn",
		"energy_cost": 40,
	},
}


static func keys() -> Array:
	return LEVELS.keys()


static func title(level_key: String) -> String:
	return LEVELS[level_key]["title"]


static func scene_path(level_key: String) -> String:
	return LEVELS[level_key]["scene"]


static func energy_cost(level_key: String) -> int:
	return LEVELS[level_key]["energy_cost"]


## Returns the key of the level after `level_key`, or "" for the last level.
static func next_level(level_key: String) -> String:
	var order := keys()
	var index := order.find(level_key)
	if index == -1 or index + 1 >= order.size():
		return ""
	return order[index + 1]
