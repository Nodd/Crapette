extends BasePile
class_name BasePlayerPile

var player: int

func _ready():
	player = index.x
	name = "player%d_%s" % [index.x, pile_type]
	position = Vector2(
		-side*(index.y-1)*(C.PILE_MARGIN + C.CARD_SIZE.x + C.NB_CARDS_CRAPE*C.PLAYER_PILE_OFFSET),
		-side*2.5*(C.CARD_SIZE.y + C.PILE_MARGIN))
	super._ready()

func can_take_card(card: Card) -> bool:
	if player != GameState.current_player:
		return false
	return super.can_take_card(card)

func can_flip_card(card: Card) -> bool:
	if player != GameState.current_player:
		return false
	return super.can_flip_card(card)
