@tool
extends Node

enum CardNumbers { None, C_A, C_2, C_3, C_4, C_5, C_6, C_7, C_8, C_9, C_10, C_J, C_Q, C_K, C_Joker }
enum CardTypes {
	None,
	Clubs, Diamonds, Hearts, Spades,
	Clubs_Hollow, Diamonds_Hollow, Hearts_Hollow, Spades_Hollow
}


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
	var possibleSlots: Array[DeckButton] = []
	for deckSlot in deck:
		if deckSlot.CardNumber == searchCardNum or searchCardNum == CardNumbers.C_Joker:
			possibleSlots.append(deckSlot)
	
	if possibleSlots.is_empty():
		return null
	else:
		return possibleSlots.pick_random()

func LoadImage(imagePath: String) -> Texture:
	var imageResource: Resource = ResourceLoader.load(imagePath)
	if imageResource == null:
		push_error("Could not load image resource: %s" % imagePath)
		return null
	if not imageResource is Texture:
		push_error("Resource is not a texture: %s" % imagePath)
		return null
	return imageResource as Texture

func LoadAudio(audioPath: String) -> AudioStream:
	var audioResource: Resource = ResourceLoader.load(audioPath)
	if audioResource == null:
		push_error("Could not load audio resource: %s" % audioPath)
		return null
	if not audioResource is AudioStream:
		push_error("Resource is not an audio stream: %s" % audioPath)
		return null
	return audioResource as AudioStream
