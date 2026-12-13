class_name PCPlayer extends Node


@export var GameNode: PortauGame
@export var WaitTimeRange: Vector2 = Vector2(.5, 1.)
var GameTimer: Timer = Timer.new()


func PlayMove() -> void:
	if not GameNode: return
	
	GameTimer.start(randf_range(WaitTimeRange.x, WaitTimeRange.y))
	await GameTimer.timeout
	
	var sevenPointSlots: Array[DeckButton]
	var fourPointSlots: Array[DeckButton]
	var twoPointSlots: Array[DeckButton]
	var highestAvailable: int = 0
	for deckSlot in GameNode.Deck:
		match deckSlot.CurrentValue:
			7:
				sevenPointSlots.append(deckSlot)
				highestAvailable = 7
			4:
				fourPointSlots.append(deckSlot)
				if highestAvailable < 4: highestAvailable = 4
			2:
				twoPointSlots.append(deckSlot)
				if highestAvailable < 2: highestAvailable = 2
			0:
				if deckSlot.AssignedCard:
					if deckSlot.AssignedCard.CardNum == GameGlobals.CardNumbers.C_Joker:
						if randi_range(0, 2) > 1: twoPointSlots.append(deckSlot)
	
	if sevenPointSlots.is_empty() and\
		fourPointSlots.is_empty() and\
		twoPointSlots.is_empty():
			return
	
	var targetDeckSlot: DeckButton
	var currentCard: CardButton
	for card in GameNode.P2Cards:
		targetDeckSlot = GameGlobals.FindTypeInDeck(card.CardNum, sevenPointSlots)
		if targetDeckSlot != null: currentCard = card
		else:
			targetDeckSlot = GameGlobals.FindTypeInDeck(card.CardNum, fourPointSlots)
			if targetDeckSlot != null: currentCard = card
			else:
				targetDeckSlot = GameGlobals.FindTypeInDeck(card.CardNum, twoPointSlots)
				if targetDeckSlot != null: currentCard = card
	
	if targetDeckSlot == null:
		if randi_range(0, 2 + highestAvailable) <= highestAvailable and GameNode.P2Score > 0:
			var randCard: CardButton = GameNode.P2Cards.pick_random()
			if randCard.CanRemove:
				GameNode.CurrentCard = randCard
				GameNode.RemoveCard()
			PlayMove()
		else:
			GameNode.SkipTurn()
	else:
		GameNode.CurrentCard = currentCard
		GameNode.DeckPressed(targetDeckSlot)

func _ready() -> void:
	add_child(GameTimer)
