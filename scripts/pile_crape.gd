extends PilePlayer
class_name PileCrape

func _ready():
	pile_type = "crape"

	super._ready()

func can_take_card(card: Card) -> bool:
	# TODO: test if correct player
	return super.can_take_card(card)

func can_flip_card(card: Card) -> bool:
	# TODO: test if correct player
	return super.can_flip_card(card)
