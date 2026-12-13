@tool
class_name CardButton extends Card

signal Pressed


func OnButtonPressed() -> void:
	Pressed.emit()


func _ready() -> void:
	%CardButton.pressed.connect(OnButtonPressed)
