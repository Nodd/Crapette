extends Area2D
class_name BasePile

var cards: Array[Card] = []
var pile_type: String  # "foundation", "tableau", "stock", "waste", "crapette"
var index: Vector2i
var card_offset := 0.0  # Offset position between cards
var size: Vector2 = C.CARD_SIZE
var side: int
var rect: Rect2

func _ready() -> void:
	add_to_group("piles")
	setup_collision()

func _to_string() -> String:
	return "<{pile_type}({i0},{i1})>".format({
		"pile_type":pile_type.capitalize(),
		"i0":index.x,
		"i1":index.y,
	})

func setup_collision() -> void:
	z_index = 1
	var new_shape := RectangleShape2D.new()
	new_shape.extents = size / 2
	$CollisionShape2D.shape = new_shape

func get_rect() -> Rect2:
	return Rect2(
		$CollisionShape2D.position + position - $CollisionShape2D.shape.size/2,
		$CollisionShape2D.shape.size
	)

func _input_event(viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	# Ignore inputs by default
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.pressed
	):
		viewport.set_input_as_handled()

func has_point(point: Vector2) -> bool:
	return get_rect().has_point(point)

func board() -> Board:
	return self.get_parent()

func add_card(card: Card, emit:=true) -> void:
	var prev_pile := card.pile
	if prev_pile == self:  # No movement
		update_top_card_position()
		return

	if prev_pile:
		prev_pile.remove_card(card)

	cards.append(card)
	card.pile = self
	update_top_card_position()
	
	# Place the card on top visually
	get_parent().move_child(card, -1)

	# Only the top card is active
	card.set_enable_mouse(true)
	if len(cards) >= 2:
		cards[-2].set_enable_mouse(false)

	if emit and prev_pile:
		Game.card_moved_signal.emit(card, prev_pile, self)

func remove_card(card: Card) -> void:
	cards.erase(card)
	card.pile = null
	if len(cards) >= 1:
		cards[-1].set_enable_mouse(true)

var is_empty: bool:
	get:
		return len(cards) == 0

var has_cards: bool:
	get:
		return len(cards) > 0

func top_card() -> Card:
	return cards.back() if cards.size() > 0 else null

func card_position(i: int) -> Vector2:
	return position + Vector2(i * card_offset, 0)

func update_all_cards_position() -> void:
	for i in range(cards.size()):
		cards[i].position = card_position(i)

func update_top_card_position() -> void:
	top_card().animate_position(card_position(len(cards)-1))

func can_take_card(card: Card) -> bool:
	return has_cards and card.face_up and card == top_card()

func can_flip_card(card: Card) -> bool:
	return has_cards and not card.face_up and card == top_card()

func can_drop_card(_card: Card) -> bool:
	push_error("'can_drop_card' method has to be reimplemented")
	return false

#func highlight(active: bool) -> void:
	#$Sprite2D.modulate = Color(1, 1, 1, 0.5) if active else Color(1, 1, 1, 1)
