extends BasePlayerPile
class_name StockPile

func _ready():
	pile_type = "stock"
	card_offset = side * C.PLAYER_PILE_OFFSET

	super._ready()

func can_drop_card(_card: Card) -> bool:
	return false
