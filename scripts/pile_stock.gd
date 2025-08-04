extends PilePlayer
class_name PileStock

func _ready():
	pile_type = "stock"

	super._ready()

func can_take_card(card: Card) -> bool:
	# TODO: test if correct player
	return super.can_take_card(card)

func can_flip_card(card: Card) -> bool:
	# TODO: test if correct player
	return super.can_flip_card(card)
