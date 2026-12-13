@tool
class_name DeckButton extends Button

signal DeckPressed(deckButton: DeckButton)

@export var CardNumber: GameGlobals.CardNumbers:
	set(newVal):
		CardNumber = newVal
		text = GameGlobals.GetCardNum(CardNumber)
var CurrentValue: int = 2:
	set(newVal):
		CurrentValue = newVal
		if ScoreLabel:
			if CurrentValue == 0:
				ScoreLabel.text = ""
			else:
				ScoreLabel.text = "+" + str(CurrentValue)
var AssignedCard: CardButton = null
var ScoreLabel: Label


func _ready() -> void:
	text = GameGlobals.GetCardNum(CardNumber)
	pressed.connect(func (): DeckPressed.emit(self))
	ScoreLabel = Label.new()
	add_child(ScoreLabel)
	ScoreLabel.anchor_left = .5
	ScoreLabel.anchor_right = .5
	ScoreLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ScoreLabel.position.y = -ScoreLabel.size.y
	if CurrentValue == 0:
		ScoreLabel.text = ""
	else:
		ScoreLabel.text = "+" + str(CurrentValue)
