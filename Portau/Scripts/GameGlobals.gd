@tool
extends Node

enum CardNumbers { C_A, C_2, C_3, C_4, C_5, C_6, C_7, C_8, C_9, C_10, C_J, C_Q, C_K }
enum CardTypes {
	Clubs, Diamonds, Hearts, Spades,
	Clubs_Hollow, Diamonds_Hollow, Hearts_Hollow, Spades_Hollow
}

func GetCardNum(inNum: CardNumbers) -> String:
	return str(CardNumbers.keys()[inNum]).trim_prefix("C_")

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
