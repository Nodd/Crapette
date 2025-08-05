extends BasePlayerPile
class_name CrapePile

func _ready():
	pile_type = "crape"
	card_offset = -side * C.PLAYER_PILE_OFFSET

	super._ready()

func can_take_card(card: Card) -> bool:
	if player != GameState.current_player:
		return false
	return super.can_take_card(card)

func can_flip_card(card: Card) -> bool:
	if player != GameState.current_player:
		return false
	return super.can_flip_card(card)

func can_drop_card(card: Card) -> bool:
	return (
		player != GameState.current_player
		and not is_empty()
		and top_card().face_up
		and card.is_same_suit_above_or_below(top_card())
	)
