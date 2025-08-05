extends BasePile
class_name FoundationPile

var suit: C.Suit

func _ready():
	pile_type = "foundation"
	name = "foundation_%d%d" % [index.x, index.y]
	position = Vector2(
		side*(C.CARD_SIZE.y + C.PILE_MARGIN)*0.5,
		-(C.CARD_SIZE.y + C.PILE_MARGIN)*(index.y-1.5))
	size = Vector2(C.CARD_SIZE.y, C.CARD_SIZE.y)
	suit = index.y as C.Suit

	super._ready()

	set_texture()

func set_texture() -> void:
	var texture_path = "res://assets/png/suits/{suit}.png".format(
		{"suit":C.suit_str(suit)})
	$icon.texture = load(texture_path)


func can_take_card(_card: Card) -> bool:
	return false

func can_flip_card(_card: Card) -> bool:
	return false

func can_drop_card(card: Card) -> bool:
	return card.suit == suit and card.rank == len(cards) + 1
