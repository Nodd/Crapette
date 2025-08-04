extends Area2D
class_name Pile

var cards: Array[Card] = []
@export var pile_type: String = "foundation"   # "tableau", "stock", "waste", "crapette"
@export var index: Vector2i
@export var offset: int = 0  # Offset between cards


func add_card(card: Card) -> void:
	cards.append(card)
	add_child(card)
	update_top_card_position()

func remove_card(card: Card) -> void:
	cards.erase(card)
	if card.get_parent() == self:
		remove_child(card)

func top_card() -> Card:
	return cards.back() if cards.size() > 0 else null

func update_cards_position() -> void:
	for i in range(cards.size()):
		cards[i].position = Vector2(0, i * 20)

func update_top_card_position() -> void:
	top_card().position = Vector2(0, 0)


#func highlight(active: bool):
	#$Sprite2D.modulate = Color(1, 1, 1, 0.5) if active else Color(1, 1, 1, 1)
