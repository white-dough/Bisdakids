extends TextureRect
## A draggable word in the drag-and-drop wave. Words are grouped under nodes
## named "AnswerFldN"; the correct word of each group is named "CorrectAnswer".

const DRAG_PREVIEW := preload("res://scenes/levels/boss_1/waves/drag_preview.tscn")


func _get_drag_data(_at_position: Vector2) -> Variant:
	var group := get_parent()
	var group_number := int(String(group.name).get_slice("AnswerFld", 1))
	var preview: Sprite2D = DRAG_PREVIEW.instantiate()
	preview.texture = texture
	add_child(preview)
	return {
		"name": String(name),
		"texture": texture,
		"node": self,
		"group_node": group,
		"next_group": group.get_parent().get_node_or_null("AnswerFld%d" % (group_number + 1)),
	}
