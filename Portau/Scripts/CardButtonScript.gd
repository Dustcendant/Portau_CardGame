@tool
class_name CardButton extends Card

signal Pressed(button: CardButton)
signal MoveEnded

enum CardAnimations { None, Fail, Move }

var DeckSlot: int = -1
var Selected: bool = false
var ScaleWhenSelected: Vector2 = Vector2(1.25, 1.25)
var CanRemove: bool = true

var BaseColor: Color
var CurrentAnimation: CardAnimations = CardAnimations.None
var AnimationTime: float = 0.

var FailAnimTime: float = PI / 7.5


func PlayFail() -> void:
	AnimationTime = 0.
	CurrentAnimation = CardAnimations.Fail

func PlayMove() -> void:
	AnimationTime = 0.
	CurrentAnimation = CardAnimations.Move

func Flicker() -> void:
	%CardBackground.color = Color(1.0, 0.0, 0.0, 0.5)
	await get_tree().create_timer(.2).timeout
	%CardBackground.color = BaseColor


func SetCardEnabled(newEnabled: bool) -> void:
	%CardButton.visible = newEnabled
	%CardButton.mouse_filter = MouseFilter.MOUSE_FILTER_STOP if newEnabled else MouseFilter.MOUSE_FILTER_IGNORE

func SetPressed(newPressed: bool) -> void:
	%CardButton.button_pressed = newPressed

func OnPress(newPressed: bool) -> void:
	Selected = newPressed
	Pressed.emit(self)
	z_index = 100 if Selected else 0

func ScaleAnim(newScale, delta) -> void:
	if scale != newScale:
		scale = lerp(scale, newScale, clamp(delta * 5., 0., 1.))
		if abs(newScale.x - scale.x) < .01: scale = newScale

func _ready() -> void:
	%CardButton.toggled.connect(OnPress)
	BaseColor = %CardBackground.color

func _process(delta: float) -> void:
	if Selected:
		ScaleAnim(ScaleWhenSelected, delta)
	else:
		ScaleAnim(Vector2.ONE, delta)
	
	if CurrentAnimation == CardAnimations.None: return
	
	AnimationTime += delta
	match CurrentAnimation:
		CardAnimations.Fail:
			rotation_degrees = sin(AnimationTime * 30.) * 2
			if AnimationTime >= FailAnimTime:
				CurrentAnimation = CardAnimations.None
				AnimationTime = 0.
				rotation_degrees = 0.
		CardAnimations.Move:
			position = lerp(position, Vector2.ZERO, delta * 5)
			if position.distance_squared_to(Vector2.ZERO) < .01:
				CurrentAnimation = CardAnimations.None
				AnimationTime = 0.
				position = Vector2.ZERO
				MoveEnded.emit()
	
