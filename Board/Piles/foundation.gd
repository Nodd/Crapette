extends BasePile
class_name FoundationPile

var suit: C.Suit

func _ready():
	print("_ready")
	pile_type = "foundation"
	name = "foundation%d%d" % [index.x, index.y]
	position = Vector2(
		side*(C.CARD_SIZE.y + C.PILE_MARGIN)*0.5,
		-(C.CARD_SIZE.y + C.PILE_MARGIN)*(index.y-1.5))
	size = Vector2(C.CARD_SIZE.y, C.CARD_SIZE.y)
	suit = index.y as C.Suit

	print(size)
	super._ready()
	print(size)

	set_texture()
	print(size)

func set_texture() -> void:
	var texture_path = "res://Textures/Suits/{suit}.png".format({"suit":C.suit_str(suit)})
	var sprite = Sprite2D.new()
	sprite.texture = load(texture_path)
	add_child(sprite)

func can_take_card(_card: Card) -> bool:
	return false

func can_flip_card(_card: Card) -> bool:
	return false

func can_drop_card(card: Card) -> bool:
	return card.suit == suit and card.rank == len(cards) + 1
