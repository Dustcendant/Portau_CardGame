@tool
extends Node

enum CardNumbers { None, C_A, C_2, C_3, C_4, C_5, C_6, C_7, C_8, C_9, C_10, C_J, C_Q, C_K, C_Joker }
enum CardTypes {
	None,
	Clubs, Diamonds, Hearts, Spades,
	Clubs_Hollow, Diamonds_Hollow, Hearts_Hollow, Spades_Hollow
}


func GetRootPath() -> String:
	if OS.has_feature("editor"): return "res:/"
	else: return OS.get_executable_path().get_base_dir()

func GetCardNum(inNum: CardNumbers) -> String:
	return str(CardNumbers.keys()[inNum]).trim_prefix("C_")

func GetCardNumFromString(inString: String) -> CardNumbers:
	var keys: Array = CardNumbers.keys()
	for i in range(keys.size()):
		if str(keys[i]).contains(inString):
			return CardNumbers.values()[i]
	return CardNumbers.None

func GetCardType(inType: CardTypes) -> String:
	match inType:
		CardTypes.Clubs:
			return "♣"
		CardTypes.Diamonds:
			return "♦"
		CardTypes.Hearts:
			return "♥"
		CardTypes.Spades:
			return "♠"
		CardTypes.Clubs_Hollow:
			return "♧"
		CardTypes.Diamonds_Hollow:
			return "♢"
		CardTypes.Hearts_Hollow:
			return "♡"
		CardTypes.Spades_Hollow:
			return "♤"
	return ""

func FindTypeInDeck(searchCardNum: CardNumbers, deck: Array[DeckButton]) -> DeckButton:
	if searchCardNum == CardNumbers.C_Joker and not deck.is_empty():
		return deck.pick_random()
	
	var possibleSlots: Array[DeckButton] = []
	for deckSlot in deck:
		if deckSlot.CardNumber == searchCardNum:
			possibleSlots.append(deckSlot)
	
	if possibleSlots.is_empty():
		return null
	else:
		return possibleSlots.pick_random()

# AI GENERATED CODE STARTS HERE (hand adjusted)
func LoadImage(imagePath: String, directLoad: bool = false) -> Texture:
	if directLoad:
		var imageResource: Resource = ResourceLoader.load(imagePath)
		if imageResource == null:
			push_error("Could not load image resource: %s" % imagePath)
			return null
		if not imageResource is Texture:
			push_error("Resource is not a texture: %s" % imagePath)
			return null
		return imageResource as Texture
	else:
		var image := Image.load_from_file(imagePath)
		if image == null or image.is_empty():
			push_error("Could not load image file: %s" % imagePath)
			return null

		return ImageTexture.create_from_image(image)

func LoadAudio(audioPath: String, directLoad: bool = false) -> AudioStream:
	if directLoad:
		var audioResource: Resource = ResourceLoader.load(audioPath)
		if audioResource == null:
			push_error("Could not load audio resource: %s" % audioPath)
			return null
		if not audioResource is AudioStream:
			push_error("Resource is not an audio stream: %s" % audioPath)
			return null
		return audioResource as AudioStream
	else:
		var extension: String = audioPath.get_extension().to_lower()
		match extension:
			"ogg":
				var stream := AudioStreamOggVorbis.load_from_file(audioPath)
				return stream
			"mp3":
				var stream := AudioStreamMP3.new()
				var file := FileAccess.open(audioPath, FileAccess.READ)
				if file == null:
					push_error("Could not open audio file: %s" % audioPath)
					return null
				stream.data = file.get_buffer(file.get_length())
				return stream
			"wav":
				var stream := AudioStreamWAV.load_from_file(audioPath)
				return stream
			_:
				push_error("Unsupported audio format: %s" % extension)
				return null
# AI GENERATED CODE STOPS HERE
