class_name ErrorModal
extends ModalDialog
## Generic error popup with a title and a description.

@onready var _title_label: Label = $ErrorModalPnl/ErrorContentVbox/ErrorLbl
@onready var _description_label: Label = $ErrorModalPnl/ErrorContentVbox/ErrorDescLbl


func show_error(title: String, description: String) -> void:
	_title_label.text = title
	_description_label.text = description
	show()
