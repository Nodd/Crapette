extends PilePlayer
class_name PileWaste

func _ready():
	pile_type = "waste"

	super._ready()

func can_take_card(_card: Card) -> bool:
	return false

func can_flip_card(_card: Card) -> bool:
	return false
