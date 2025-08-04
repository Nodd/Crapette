extends Pile
class_name PileFoundation

func _ready():
	pile_type = "foundation"
	name = "foundation_%d%d" % [index.x, index.y]
	position = Vector2(
		side*(C.CARD_SIZE.y + C.PILE_MARGIN)*0.5,
		(C.CARD_SIZE.y + C.PILE_MARGIN)*(index.y-1.5))
	size = Vector2(C.CARD_SIZE.y, C.CARD_SIZE.y)

	super._ready()

func can_take_card(_card: Card) -> bool:
	return false

func can_flip_card(_card: Card) -> bool:
	return false
