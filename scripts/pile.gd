extends Area2D
class_name Pile

var cards: Array[Card] = []
@export var pile_type: String = "foundation"   # "tableau", "stock", "waste", "crapette"
@export var index: Vector2i
@export var card_offset: float = 0  # Offset between cards
@export var size: Vector2 = C.CARD_SIZE
@export var center_position: Vector2 = Vector2(0,0)

func _ready() -> void:
	setup_collision_shape()

func setup_collision_shape():
	# We have to recreate a new rectangle instead of reusing the one defined for the class
	# because piles have different shapes
	var rectangle_shape = RectangleShape2D.new()
	rectangle_shape.extents = size / 2
	$CollisionShape2D.shape = rectangle_shape

func add_card(card: Card) -> void:
	cards.append(card)
	add_child(card)
	card.pile = self
	update_top_card_position()

func remove_card(card: Card) -> void:
	cards.erase(card)
	card.pile = null
	if card.get_parent() == self:
		remove_child(card)

func top_card() -> Card:
	return cards.back() if cards.size() > 0 else null

func card_position(i: int) -> Vector2:
	return Vector2(i*card_offset, 0)

func update_all_cards_position() -> void:
	for i in range(cards.size()):
		cards[i].position = card_position(i)

func update_top_card_position() -> void:
	top_card().position = card_position(len(cards)-1)


#func highlight(active: bool):
	#$Sprite2D.modulate = Color(1, 1, 1, 0.5) if active else Color(1, 1, 1, 1)
