@tool
class_name Card extends Control

@export var CardNum: GameGlobals.CardNumbers:
	set(newNum):
		CardNum = newNum
		UpdateCardState(visible)
@export var CardType: GameGlobals.CardTypes:
	set(newType):
		CardType = newType
		UpdateCardState(visible)


func UpdateCardState(newVisible: bool = true) -> void:
	visible = newVisible
	var newNumber: String = GameGlobals.GetCardNum(CardNum)
	%TopNumber.text = newNumber
	%BotNumber.text = newNumber
	%Type.text = GameGlobals.GetCardType(CardType)

func _ready() -> void:
	UpdateCardState(visible)
