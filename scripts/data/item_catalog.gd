class_name ItemCatalog
## Display data for inventory/store items, keyed by the item id used in
## `Game.user_inventory` and the backend ("coin", "hint", ...).

const ITEMS := {
	"time_freeze": {
		"name": "Yelo",
		"texture": preload("res://assets/textures/ui/store_items/time_freeze_3.png"),
	},
	"hint": {
		"name": "Pasumbingay",
		"texture": preload("res://assets/textures/ui/store_items/hint.png"),
	},
	"energy": {
		"name": "Enerhiya",
		"texture": preload("res://assets/textures/ui/store_items/energy_3.png"),
	},
	"coin": {
		"name": "Bisdacoins",
		"texture": preload("res://assets/textures/ui/icons/coins_icon.png"),
	},
	"premium": {
		"name": "Pagka-miyembro",
		"texture": preload("res://assets/textures/ui/store_items/mystery.png"),
	},
}

const UNKNOWN_NAME := "Misterio"
const UNKNOWN_TEXTURE := preload("res://assets/textures/ui/store_items/mystery.png")


static func display_name(item_id: String) -> String:
	return ITEMS[item_id]["name"] if ITEMS.has(item_id) else UNKNOWN_NAME


static func texture(item_id: String) -> Texture2D:
	return ITEMS[item_id]["texture"] if ITEMS.has(item_id) else UNKNOWN_TEXTURE


## Reverse lookup from a localized display name back to the item id.
static func id_from_display_name(display: String) -> String:
	for item_id in ITEMS:
		if ITEMS[item_id]["name"] == display:
			return item_id
	return ""
