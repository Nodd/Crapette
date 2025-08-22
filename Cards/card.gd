extends Area2D  # We could use KinematicBody2D in the future to have cute animations ?
class_name Card


var suit: C.Suit
var rank: int
var player: int
var face_up := false
var pile: BasePile

var face_down: bool:
	get:
		return not face_up
	set(value):
		face_up = not value

signal drag_started_signal(card: Card)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	name = "card{rank}{suit}{player}".format({
		"rank":C.RANK_SYMBOL[rank],
		"suit":C.SUIT_SYMBOL[suit],
		"player":player
	})
	add_to_group("cards")
	set_texture()
	setup_collision()

func setup_collision() -> void:
	z_index = 2
	$CollisionShape2DMouse.shape.extents = C.CARD_SIZE / 2
	# $Area2DPile/CollisionShape2DPile.shape is already defined in the scene

func set_enable_mouse(enable: bool) -> void:
	set_pickable(enable)

func _to_string() -> String:
	return "<Card({rank}{suit}{player}{up})>".format({
		"rank":C.RANK_SYMBOL[rank],
		"suit":C.SUIT_SYMBOL[suit],
		"player":player,
		"up":"🃟" if face_up else "🂠"
	})

func is_same_suit_above_or_below(other: Card) -> bool:
	return self.suit == other.suit and (self.rank == other.rank-1 or self.rank == other.rank+1)

func is_other_color_below(other: Card) -> bool:
	if rank != other.rank-1:
		return false
	match other.suit:
		C.Suit.diamond, C.Suit.heart:
			return suit == C.Suit.club or suit == C.Suit.spade
		C.Suit.club, C.Suit.spade:
			return suit == C.Suit.diamond or suit == C.Suit.heart
		_:
			push_error("Unknown suit ", other.suit)
			return false

## Card texture

const TEXTURE_RANK : Array[String] = ["", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "jack", "queen", "king"]
func set_texture() -> void:
	var texture_path: String
	if face_up:
		texture_path = "res://Textures/Cards/faces/{rank}_{suit}.png".format(
			{"suit":C.suit_str(suit), "rank":TEXTURE_RANK[self.rank]})
	elif player == 1:
		texture_path = "res://Textures/Cards/backs/back-blue.png"
	else:
		texture_path = "res://Textures/Cards/backs/back-red.png"
	var texture: CompressedTexture2D = load(texture_path)
	if texture.get_size() != C.CARD_SIZE:
		push_warning("Incorrect texture size for {}: ({}, {})".format([
			texture_path, texture.get_width(), texture.get_height()])
		)
	$Image.texture = texture

func flip(animate_vertically:=true) -> void:
	face_up = not face_up
	Game.card_flipped_signal.emit(self)
	animate_flip(animate_vertically)

## Card movement

var dragging := false
var grabbed_offset := Vector2(0, 0)

func _input_event(viewport: Viewport, event:InputEvent, _shape_idx:int) -> void:
	if dragging:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if face_down:
			if pile.can_flip_card(self):
				flip()
				viewport.set_input_as_handled()
		else:
			if pile.can_take_card(self):
				start_dragging(event)
				viewport.set_input_as_handled()

	# TODO: For mobile devices
	#elif event is InputEventScreenTouch:
		#if event.pressed and event.get_index() == 0:
			#self.position = event.get_position()

func start_dragging(event: InputEventMouseButton) -> void:
	grabbed_offset = event.position - position
	dragging = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)

	# Place the card on top visually
	get_parent().move_child(self, -1)

	animate_scale(C.CARD_ZOOM_FACTOR)

	# The card movement and finalization are managed at the board level
	# This is needed because if the cursor moves too fast, it moves out of
	# the card and the card does not receive the event any more.
	drag_started_signal.emit(self)

func stop_dragging() -> void:
	# Finish dragging and drop card
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	dragging = false
	animate_scale(1.0)

	var target_pile: BasePile = null
	for pile_candidate in get_tree().get_nodes_in_group("piles"):
		if pile_candidate.has_point(global_position):
			target_pile = pile_candidate
			break
	if target_pile and target_pile.can_drop_card(self):
		target_pile.add_card(self)
	else:
		pile.update_top_card_position()

func set_dragged_position(new_position: Vector2) -> void:
	# TODO: Keep the card inside the board
	position = new_position - grabbed_offset

## Animations

func animate_position(new_position: Vector2) -> void:
	var tween := create_tween()
	tween.tween_property(self, "position", new_position, C.DEFAULT_MOVE_DURATION)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.play()

func animate_scale(new_scale: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(new_scale, new_scale), C.DEFAULT_MOVE_DURATION)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.play()

func animate_flip(vertical:=true) -> void:
	var tween := create_tween()
	
	var intermediate: Vector2
	if vertical:
		intermediate = Vector2(1, 0)
	else:
		intermediate = Vector2(0, 1)

	tween.tween_property(self, "scale", intermediate, C.DEFAULT_FLIP_DURATION * 2/3)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_callback(self.set_texture)

	tween.chain().tween_property(self, "scale", Vector2(1, 1), C.DEFAULT_FLIP_DURATION * 1/3)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN)

	tween.play()
