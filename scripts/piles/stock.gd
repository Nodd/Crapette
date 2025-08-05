extends BasePlayerPile
class_name StockPile

func _ready():
	pile_type = "stock"

	super._ready()

func can_drop_card(_card: Card) -> bool:
	return false
