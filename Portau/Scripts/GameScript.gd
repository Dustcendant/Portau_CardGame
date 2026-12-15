class_name PortauGame extends Node


enum PlaybackTypes { RepeatAll, Shuffle, RepeatOne }

@export var PCPlayerNode: PCPlayer
@export var RandomStartSong: bool = true
@export var PlayAudio: bool = true
@export var PlaybackType: PlaybackTypes = PlaybackTypes.RepeatAll
@export var CurrentAudio: int = -1
@export var Songs: Array[AudioStream] = []
var BuiltinNumSongs: int = 0
@export var AddedSongNames: Array[String]
@export var CurrentBackground: int = -1
@export var Backgrounds: Array[Texture] = []


var CardScene: PackedScene = preload("res://Cards/CarButtonNode.tscn")
var CurrentPlayer: int = -1
var P1Score: int = 0:
	set(newVal):
		P1Score = newVal
		%P1Score.text = "Score: " + str(P1Score)
var P1Cards: Array[CardButton]
var P2Score: int = 0:
	set(newVal):
		P2Score = newVal
		%P2Score.text = "Score: " + str(P2Score)
var P2Cards: Array[CardButton]
var CurrentCard: CardButton = null

var Deck: Array[DeckButton]
var RealisticDeck: bool = true
var AvailableCards: Array[GameGlobals.CardNumbers]
var AvailableCardsNum: int = 0


func CardPressed(cardButton: CardButton) -> void:
	var currentCards: Array[CardButton] = P1Cards if CurrentPlayer == 0 else P2Cards
	if cardButton.Selected:
		for card in currentCards:
			if card != cardButton: card.SetPressed(false)
		
		CurrentCard = cardButton if cardButton.Selected else null
	else:
		CurrentCard = null

func DeckPressed(deckButton: DeckButton) -> bool:
	if CurrentCard == null: return false
	
	var deckHasJoker: bool = false
	var cardNotFit: bool = CurrentCard.CardNum != deckButton.CardNumber
	if deckButton.AssignedCard != null:
		deckHasJoker = deckButton.AssignedCard.CardNum == GameGlobals.CardNumbers.C_Joker
		if not deckHasJoker or cardNotFit:
			CurrentCard.PlayFail()
			return false
	elif cardNotFit and CurrentCard.CardNum != GameGlobals.CardNumbers.C_Joker:
		CurrentCard.PlayFail()
		return false
	
	var playerPlays: bool = CurrentPlayer == 0
	if playerPlays:
		P1Score += deckButton.CurrentValue
		P1Cards.erase(CurrentCard)
	else:
		P2Score += deckButton.CurrentValue
		P2Cards.erase(CurrentCard)
	deckButton.CurrentValue = 0
	
	if deckHasJoker:
		deckButton.AssignedCard.DeckSlot = CurrentCard.DeckSlot
		deckButton.AssignedCard.reparent(CurrentCard.get_parent_control())
		deckButton.AssignedCard.PlayMove()
		if playerPlays: P1Cards.append(deckButton.AssignedCard)
		else: P2Cards.append(deckButton.AssignedCard)
	else:
		GiveCard(CurrentPlayer, CurrentCard.DeckSlot)
	deckButton.AssignedCard = CurrentCard
	
	CurrentCard.reparent(deckButton)
	CurrentCard.SetCardEnabled(false)
	CurrentCard.PlayMove()
	CurrentCard.SetPressed(false)
	
	EndTurn()
	return true

func UpdateDeckValues() -> bool:
	var continueGame: bool = false
	var deckSlot: DeckButton
	var deckSize: int = Deck.size()
	for i in range(deckSize):
		deckSlot = Deck[i]
		if deckSlot.AssignedCard != null:
			continue
		else:
			continueGame = true
			
			# AI GENERATED CODE STARTS HERE
			var leftDistance: int = -1
			var rightDistance: int = -1
			for leftIndex in range(i - 1, -1, -1):
				if Deck[leftIndex].AssignedCard != null:
					leftDistance = i - leftIndex
					break
			for rightIndex in range(i + 1, deckSize):
				if Deck[rightIndex].AssignedCard != null:
					rightDistance = rightIndex - i
					break
			
			deckSlot.CurrentValue = 2
			if leftDistance != -1 and rightDistance != -1:
				deckSlot.CurrentValue = 7 if leftDistance == rightDistance else 4
			# AI GENERATED CODE STOPS HERE
	
	return continueGame

func GetPlayerSlot(player: int, slot: int) -> Control:
	match player:
		0:
			match slot:
				0:
					return %P1Slot1
				1:
					return %P1Slot2
				2:
					return %P1Slot3
				3:
					return %P1Slot4
		1:
			match slot:
				0:
					return %P2Slot1
				1:
					return %P2Slot2
				2:
					return %P2Slot3
				3:
					return %P2Slot4
	return null

func GiveCard(receivingPlayer: int, slot: int, cardEnabled: bool = false, canBeRemoved: bool = true) -> void:
	var newCardNum: int
	if RealisticDeck:
		if AvailableCardsNum <= 0: return
		var randID: int = randi_range(0, AvailableCardsNum - 1)
		newCardNum = AvailableCards.pop_at(randID)
		AvailableCardsNum -= 1
	else:
		newCardNum = randi_range(1, GameGlobals.CardNumbers.size() - 1)
	var newCardType: int = randi_range(1, GameGlobals.CardTypes.size() - 1)
	var newCard: CardButton = CardScene.instantiate()
	newCard.CardNum = newCardNum as GameGlobals.CardNumbers
	if newCardNum != GameGlobals.CardNumbers.C_Joker:
		newCard.CardType = newCardType as GameGlobals.CardTypes
	newCard.DeckSlot = slot
	newCard.CanRemove = canBeRemoved
	newCard.Pressed.connect(CardPressed)
	
	var slotToAddTo: Control = GetPlayerSlot(receivingPlayer, slot)
	if not slotToAddTo: return
	
	slotToAddTo.add_child(newCard)
	newCard.position += Vector2(-1000, 500 if receivingPlayer == 0 else -500)
	if receivingPlayer == 0:
		P1Cards.append(newCard)
	elif receivingPlayer == 1:
		P2Cards.append(newCard)
	
	newCard.PlayMove()
	newCard.SetCardEnabled(cardEnabled)

func SetupGame() -> void:
	%RealisticDeckCheckBox.disabled = true
	%ResetButton.disabled = true
	%Scoreboard.visible = false
	
	if RealisticDeck:
		AvailableCards.clear()
		AvailableCardsNum = 0
		for i in range(2):
			for j in range(1, 15):
				AvailableCards.append(j as GameGlobals.CardNumbers)
				AvailableCardsNum += 1
	
	
	P1Score = 0
	P2Score = 0
	for card in P1Cards:
		card.queue_free()
	for card in P2Cards:
		card.queue_free()
	P1Cards.clear()
	P2Cards.clear()
	for i in range(4):
		GiveCard(0, i)
		GiveCard(1, i)
	
	CurrentPlayer = randi_range(0, 1)
	
	PCPlayerNode.GameTimer.stop()
	PCPlayerNode.CurrentSession += 1
	
	for deckButton in Deck:
		deckButton.CurrentValue = 2
		if deckButton.AssignedCard:
			deckButton.AssignedCard.queue_free()
			deckButton.AssignedCard = null
	
	StartTurn(true)

func EndGame() -> void:
	for card in P1Cards:
		card.SetCardEnabled(false)
	%RemoveCardButton.disabled = false
	%SkipTurnButton.disabled = false
	
	%Scoreboard.visible = true
	if P1Score > P2Score:
		%WinMessage.text = "You Won!!"
	elif P1Score == P2Score:
		%WinMessage.text = "A draw, hmm"
	else:
		%WinMessage.text = "You Lost :-("
	%WinMessage.text += "\nYour Score: " + str(P1Score) +\
		"\nEnemy Score: " + str(P2Score)

func StartTurn(wait: bool = false) -> void:
	var pcPlays: bool = CurrentPlayer != 0
	for deckButton in Deck:
		deckButton.disabled = pcPlays
	%RemoveCardButton.disabled = pcPlays
	%SkipTurnButton.disabled = pcPlays
	
	for card in P1Cards:
		card.SetCardEnabled(not pcPlays)
		card.CanRemove = true
	for card in P2Cards:
		card.CanRemove = true
	
	if wait: await get_tree().create_timer(1.).timeout
	
	%ResetButton.disabled = false
	%RealisticDeckCheckBox.disabled = false
	if pcPlays and PCPlayerNode:
		if not await PCPlayerNode.PlayMove(): EndGame()

func EndTurn() -> void:
	if UpdateDeckValues():
		# Game continues
		CurrentPlayer = (CurrentPlayer + 1) % 2
		CurrentCard = null
		
		StartTurn()
	else:
		# Game finished show scoreboard
		EndGame()

func NextBackground() -> void:
	CurrentBackground = (CurrentBackground + 1) % Backgrounds.size()
	%Background.texture = Backgrounds[CurrentBackground]

func UpdateSongName() -> void:
	var newSongName: String = str(%AudioStreamPlayer.stream.resource_path.get_file().get_basename())
	if newSongName == "" and CurrentAudio >= BuiltinNumSongs:
		newSongName = AddedSongNames[CurrentAudio - BuiltinNumSongs]
	
	%SongName.text = "Song: " + newSongName

func ToggleRealisticDeck(newEnabled: bool) -> void:
	RealisticDeck = newEnabled
	SetupGame()

func NextSong() -> void:
	match PlaybackType:
		PlaybackTypes.Shuffle:
			%AudioStreamPlayer.stream = Songs.pick_random()
			CurrentAudio = Songs.find(%AudioStreamPlayer.stream)
			if PlayAudio: %AudioStreamPlayer.play()
		PlaybackTypes.RepeatAll:
			CurrentAudio = (CurrentAudio + 1) % Songs.size()
			%AudioStreamPlayer.stream = Songs[CurrentAudio]
			if PlayAudio: %AudioStreamPlayer.play()
		PlaybackTypes.RepeatOne:
			if PlayAudio: %AudioStreamPlayer.play()
	UpdateSongName()

func PlayPauseSong() -> void:
	if PlayAudio: %AudioStreamPlayer.stop()
	else: %AudioStreamPlayer.play()
	PlayAudio = not PlayAudio
	%PlayPauseAudioButton.text = "Pause Song" if PlayAudio else "Play Song"

func SetSongPlayback(index: int) -> void:
	PlaybackType = index as PlaybackTypes
	CurrentAudio = Songs.find(%AudioStreamPlayer.stream)

func QuitGame() -> void:
	if PlayAudio:
		while %AudioStreamPlayer.pitch_scale >= .1:
			%AudioStreamPlayer.pitch_scale -= get_process_delta_time() * 3.
			await get_tree().process_frame
		%AudioStreamPlayer.stop()
		await get_tree().create_timer(.2).timeout
	get_tree().quit()


func RemoveCard() -> bool:
	if CurrentCard == null: return false
	
	var playerPlays: bool = CurrentPlayer == 0
	if ((P1Score <= 0) if playerPlays else (P2Score <= 0)) or\
		not CurrentCard.CanRemove:
		CurrentCard.PlayFail()
		return false
	
	AvailableCards.append(CurrentCard.CardNum)
	AvailableCardsNum += 1
	if playerPlays:
		P1Score -= 1
		P1Cards.erase(CurrentCard)
	else:
		P2Score -= 1
		P2Cards.erase(CurrentCard)
	var cardSlot: int = CurrentCard.DeckSlot
	CurrentCard.queue_free()
	CurrentCard = null
	
	GiveCard(CurrentPlayer, cardSlot, playerPlays, false)
	return true

func SkipTurn() -> bool:
	CurrentCard = null
	
	var checkCards: Array[CardButton] = P1Cards if CurrentPlayer == 0 else P2Cards
	var deckIsJoker: bool = true
	for card in checkCards:
		if card.CardNum == GameGlobals.CardNumbers.C_Joker:
			card.Flicker()
			return false
		for deckSlot in Deck:
			deckIsJoker = true
			if deckSlot.AssignedCard != null:
				deckIsJoker = deckSlot.AssignedCard.CardNum == GameGlobals.CardNumbers.C_Joker
			if card.CardNum == deckSlot.CardNumber and deckIsJoker:
				card.Flicker()
				return false
	
	match CurrentPlayer:
		0:
			for card in P1Cards:
				AvailableCards.append(card.CardNum)
				card.queue_free()
			P1Cards.clear()
			for i in range(4):
				GiveCard(0, i)
			AvailableCardsNum += 4
		1:
			for card in P2Cards:
				AvailableCards.append(card.CardNum)
				card.queue_free()
			P2Cards.clear()
			for i in range(4):
				GiveCard(1, i)
			AvailableCardsNum += 4
	
	EndTurn()
	return true


func _ready() -> void:
	BuiltinNumSongs = Songs.size()
	
	if OS.get_name() != "Android":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
		var rootPath: String = GameGlobals.GetRootPath()
		
		# AI GENERATED CODE STARTS HERE (hand adjusted)
		var songs_directory: String = rootPath + "/Songs"
		if DirAccess.dir_exists_absolute(songs_directory):
			var song_files := DirAccess.get_files_at(songs_directory)
			for song_file in song_files:
				if not ["mp3", "ogg", "wav", "flac"].has(song_file.get_extension().to_lower()):
					continue
				var song := GameGlobals.LoadAudio("%s/%s" % [songs_directory, song_file])
				if song != null and not Songs.has(song):
					Songs.append(song)
					AddedSongNames.append(song_file.get_basename())
		
		var backgrounds_directory: String = rootPath + "/Backgrounds"
		if DirAccess.dir_exists_absolute(backgrounds_directory):
			var background_files := DirAccess.get_files_at(backgrounds_directory)
			for background_file in background_files:
				if not ["png", "jpg", "jpeg", "webp", "bmp", "svg"].has(background_file.get_extension().to_lower()):
					continue
				var background := GameGlobals.LoadImage("%s/%s" % [backgrounds_directory, background_file])
				if background != null and not Backgrounds.has(background):
					Backgrounds.append(background)
		# AI GENERATED CODE STOPS HERE
	else:
		# AI GENERATED CODE STARTS HERE
		var songs_directory := "res://Songs"
		var song_files := ResourceLoader.list_directory(songs_directory)
		for song_file in song_files:
			if not ["mp3", "ogg", "wav", "flac"].has(song_file.get_extension().to_lower()):
				continue
			var song := GameGlobals.LoadAudio("%s/%s" % [songs_directory, song_file], true)
			if song != null and not Songs.has(song):
				Songs.append(song)
		
		var backgrounds_directory := "res://Backgrounds"
		var background_files := ResourceLoader.list_directory(backgrounds_directory)
		for background_file in background_files:
			if not ["png", "jpg", "jpeg", "webp", "bmp", "svg"].has(background_file.get_extension().to_lower()):
				continue
			var background := GameGlobals.LoadImage("%s/%s" % [backgrounds_directory, background_file], true)
			if background != null and not Backgrounds.has(background):
				Backgrounds.append(background)
		# AI GENERATED CODE STOPS HERE
	
	if RandomStartSong:
		%AudioStreamPlayer.stream = Songs.pick_random()
		CurrentAudio = Songs.find(%AudioStreamPlayer.stream)
		if PlayAudio: %AudioStreamPlayer.play()
		UpdateSongName()
	else:
		NextSong()
	
	NextBackground()
	
	for child in %DeckPanel.get_children():
		if child is DeckButton:
			Deck.append(child)
			child.DeckPressed.connect(DeckPressed)
	
	SetupGame()
