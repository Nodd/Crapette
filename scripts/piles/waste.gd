extends BasePlayerPile
class_name WastePile

func _ready():
	pile_type = "waste"
	card_offset = side * C.PLAYER_PILE_OFFSET

	super._ready()

func can_take_card(_card: Card) -> bool:
	return false

func can_flip_card(_card: Card) -> bool:
	return false

func can_drop_card(card: Card) -> bool:
	if player != GameState.current_player:
		return (not is_empty()
			and top_card().face_up
			and card.is_same_suit_above_or_below(top_card())
		)
	else:
		return card.pile is StockPile
