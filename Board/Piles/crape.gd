extends BasePlayerPile
class_name CrapePile

func _ready() -> void:
	pile_type = "crape"
	card_offset = -side * C.PLAYER_PILE_OFFSET

	super._ready()

func can_take_card(card: Card) -> bool:
	if player != Game.current_player:
		return false
	return super.can_take_card(card)

func can_flip_card(card: Card) -> bool:
	if player != Game.current_player:
		return false
	if Game.crapette_mode:
		# crapette mode should happend only if crapette history is not empty
		return Game.crapette_origin_is_stock()
	return super.can_flip_card(card)

func can_drop_card(card: Card) -> bool:
	return (
		player != Game.current_player
		and has_cards
		and top_card().face_up
		and card.is_same_suit_above_or_below(top_card())
	)
