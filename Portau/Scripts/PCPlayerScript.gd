class_name PCPlayer extends Node


@export var GameNode: PortauGame
@export var WaitTimeRange: Vector2 = Vector2(.5, 1.)
@export var Debug: bool = false
var GameTimer: Timer = Timer.new()
var CanPlay: bool = false

func PrintDebug(text: String) -> void:
	if not Debug: return
	print(text)

func PlayMove() -> void:
	if not GameNode: return
	
	CanPlay = true
	GameTimer.start(randf_range(WaitTimeRange.x, WaitTimeRange.y))
	PrintDebug("\nWaiting for " + str(GameTimer.time_left))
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
		if deckSlot.CurrentValue <= 0 and deckSlot.AssignedCard:
			if deckSlot.AssignedCard.CardNum == GameGlobals.CardNumbers.C_Joker:
				twoPointSlots.append(deckSlot)
	
	if sevenPointSlots.is_empty() and\
		fourPointSlots.is_empty() and\
		twoPointSlots.is_empty():
			PrintDebug("No valid slots")
			return
	
	PrintDebug("7 has " + str(sevenPointSlots.size()))
	PrintDebug("4 has " + str(fourPointSlots.size()))
	PrintDebug("2 has " + str(twoPointSlots.size()))
	
	var targetDeckSlot: DeckButton
	var currentCard: CardButton
	for card in GameNode.P2Cards:
		targetDeckSlot = GameGlobals.FindTypeInDeck(card.CardNum, sevenPointSlots)
		if targetDeckSlot != null:
			PrintDebug("Found 7 slot")
			currentCard = card
			break
	if targetDeckSlot == null:
		for card in GameNode.P2Cards:
			targetDeckSlot = GameGlobals.FindTypeInDeck(card.CardNum, fourPointSlots)
			if targetDeckSlot != null:
				PrintDebug("Found 4 slot")
				currentCard = card
				break
	if targetDeckSlot == null:
		for card in GameNode.P2Cards:
			targetDeckSlot = GameGlobals.FindTypeInDeck(card.CardNum, twoPointSlots)
			if targetDeckSlot != null:
				PrintDebug("Found 2 slot")
				currentCard = card
				break
	
	if targetDeckSlot == null:
		if randi_range(0, 2 + highestAvailable) <= highestAvailable and GameNode.P2Score > 0:
			PrintDebug("Attempting Card Remove")
			var randCard: CardButton = GameNode.P2Cards.pick_random()
			if randCard.CanRemove and randCard.CardNum != GameGlobals.CardNumbers.C_Joker:
				PrintDebug("Removing card")
				GameNode.CurrentCard = randCard
				GameNode.RemoveCard()
			PlayMove()
		else:
			PrintDebug("Skipping")
			GameNode.SkipTurn()
	else:
		PrintDebug("Playing card")
		GameNode.CurrentCard = currentCard
		GameNode.DeckPressed(targetDeckSlot)

func _ready() -> void:
	add_child(GameTimer)
