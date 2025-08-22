extends BasePile
class_name TableauPile

func _ready() -> void:
	pile_type = "tableau"
	name = "tableau%d%d" % [index.x, index.y]
	position = Vector2(  # Position of the first card
		side*(C.PILE_MARGIN*1.5 + C.CARD_SIZE.y + C.CARD_SIZE.x*0.5),
		-(C.CARD_SIZE.y + C.PILE_MARGIN)*(index.y-1.5))
	card_offset = side * C.TABLEAU_PILE_OFFSET
	size = Vector2(
		C.CARD_SIZE.x + (C.NB_RANKS-1)*C.TABLEAU_PILE_OFFSET,
		C.CARD_SIZE.y)

	super._ready()

func setup_collision() -> void:
	super.setup_collision()
	$CollisionShape2D.position = Vector2(
		0.5*side*(C.NB_RANKS-1)*C.TABLEAU_PILE_OFFSET,
		0)

func can_drop_card(card: Card) -> bool:
	return is_empty or card.is_other_color_below(top_card())
