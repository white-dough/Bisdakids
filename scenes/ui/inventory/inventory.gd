extends CanvasLayer
## Inventory popup: lists every item the player owns.

const ITEM_SCENE := preload("res://scenes/ui/inventory/inventory_item.tscn")

@onready var item_grid: Container = $ItemList/ItemPnl/ItemGrid


func _ready() -> void:
	var inventory := Game.get_user_inventory_local()
	for item_id in inventory:
		var quantity := int(inventory[item_id])
		if quantity <= 0:
			continue
		var item: Control = ITEM_SCENE.instantiate()
		item_grid.add_child(item)
		item.get_node("MarginContainer/ItemPnl/ItemNameLbl").text = ItemCatalog.display_name(item_id)
		item.get_node("MarginContainer/ItemPnl/DetailVbox/ItemImg").texture = ItemCatalog.texture(item_id)
		item.get_node("MarginContainer/ItemPnl/DetailVbox/ItemImg/QuantityLbl").text = "x%d" % quantity


func _on_close_button_pressed() -> void:
	Audio.play_sfx(Audio.CLOSE_BTN_SFX)
	queue_free()
