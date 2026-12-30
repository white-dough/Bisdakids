extends CanvasLayer
## Store popup: loads bundles from the server and buys them with coins.

const ITEM_SCENE := preload("res://scenes/ui/store/store_item_panel.tscn")

var _pending_purchase: Dictionary = {}

@onready var modal_host: ModalHost = get_parent()
@onready var item_grid: Container = $Store/ItemList/ItemPnl/ItemGrid
@onready var insufficient_coins_dialog: CanvasLayer = $insufficient_coins
@onready var purchase_confirm_dialog: CanvasLayer = $purchase_confirm


func _ready() -> void:
	$purchase_confirm/ModalPanel2/Content_Container/yes_btn.pressed.connect(_on_purchase_confirmed)
	if not await Game.is_online():
		queue_free()
		modal_host.error_modal.show_error("WALAY KONEKSYON SA INTERNET!",
			"Palihug ayo-a ang imong koneksiyon sa internet ug suwayi pag-usab.")
		return
	PhpRequest.store_query()
	await PhpRequest.http_request.request_completed
	if not PhpRequest.api_no_error:
		queue_free()
		modal_host.error_modal.show_error("WALAY TUBAG GIKAN SA SERBER!",
			"Palihug pagpailob kanamo samtang amo kinang giayo ang problema sa serber.")
		return
	for bundle in PhpRequest.clean_response:
		_add_bundle(bundle)


func _add_bundle(bundle: Dictionary) -> void:
	var item: Control = ITEM_SCENE.instantiate()
	item_grid.add_child(item)
	var item_id: String = bundle["item_name"]
	item.get_node("BundleId").text = str(bundle["bundle_id"])
	item.get_node("MarginContainer/StoreItemPnl/ItemNameLbl").text = ItemCatalog.display_name(item_id)
	item.get_node("MarginContainer/StoreItemPnl/DetailVbox/ItemImg").texture = ItemCatalog.texture(item_id)
	item.get_node("MarginContainer/StoreItemPnl/DetailVbox/ItemImg/QuantityLbl").text = "x%s" % bundle["bundle_quantity"]
	item.get_node("MarginContainer/StoreItemPnl/DetailVbox/PriceLbl").text = "%s coins" % bundle["price_coin"]
	item.get_node("StoreItem").pressed.connect(_on_bundle_pressed.bind({
		"bundle_id": int(bundle["bundle_id"]),
		"item_id": item_id,
		"quantity": int(bundle["bundle_quantity"]),
		"price": int(bundle["price_coin"]),
	}))


func _on_bundle_pressed(purchase: Dictionary) -> void:
	if Game.get_item_count("coin") < purchase["price"]:
		Audio.play_sfx(Audio.CLOSE_BTN_SFX)
		insufficient_coins_dialog.show()
		return
	_pending_purchase = purchase
	purchase_confirm_dialog.show()


func _on_purchase_confirmed() -> void:
	purchase_confirm_dialog.hide()
	Audio.play_sfx(Audio.NORMAL_BTN_SFX)
	var purchase := _pending_purchase
	Game.add_item("coin", -purchase["price"])
	Game.add_item(purchase["item_id"], purchase["quantity"])
	await Game.sync_data()
	Game.record_purchase(purchase["bundle_id"])
	Game.update_local_save()


func _on_close_btn_pressed() -> void:
	Audio.play_sfx(Audio.CLOSE_BTN_SFX)
	queue_free()
