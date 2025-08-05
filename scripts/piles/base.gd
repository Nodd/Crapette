extends Area2D
class_name BasePile

var cards: Array[Card] = []
@export var pile_type: String = "foundation"   # "tableau", "stock", "waste", "crapette"
@export var index: Vector2i
@export var card_offset: float = 0  # Offset between cards
@export var size: Vector2 = C.CARD_SIZE
@export var center_position: Vector2 = Vector2(0,0)
var side: int

func _ready() -> void:
	setup_collision_shape()

func setup_collision_shape():
	$CollisionShape2D.shape.extents = size / 2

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

func is_empty() -> bool:
	return len(cards) == 0

func top_card() -> Card:
	return cards.back() if cards.size() > 0 else null

func card_position(i: int) -> Vector2:
	return Vector2(i*card_offset, 0)

func update_all_cards_position() -> void:
	for i in range(cards.size()):
		cards[i].position = card_position(i)

func update_top_card_position() -> void:
	top_card().position = card_position(len(cards)-1)

func can_take_card(card: Card) -> bool:
	return not is_empty() and card.face_up and card == top_card()

func can_flip_card(card: Card) -> bool:
	return not is_empty() and not card.face_up and card == top_card()

func can_drop_card(_card: Card) -> bool:
	push_error("'can_drop_card' method has to be reimplemented")
	return false

#func highlight(active: bool):
	#$Sprite2D.modulate = Color(1, 1, 1, 0.5) if active else Color(1, 1, 1, 1)
