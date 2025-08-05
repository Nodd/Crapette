extends Node2D  # We could use KinematicBody2D in the future to have cute animations ?
class_name Card

signal drag_start_signal(card:Card)

@export var suit: C.Suit = C.Suit.spade
@export_range(1,13) var rank := 1
@export_range(0,1) var player := 0
@export var face_up := true
var pile: BasePile

const RANK_STR : Array[String] = ["", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "jack", "queen", "king"]

func to_str() -> String:
	return "<Card({rank} {suit} {up} player{player})>".format(
		{"rank":RANK_STR[rank],
		"suit":str(suit),
		"player":player,
		"up":"up" if face_up else "down"}
	)

func is_same_suit_above_or_below(other: Card):
	return self.suit == other.suit and (self.rank == other.rank-1 or self.rank == other.rank+1)

func is_other_color_below(other: Card):
	return self.suit == other.suit and (self.rank == other.rank-1)

## Card texture

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_texture()
	setup_collision_shape()
	$Area2DMouse.connect("input_event", _on_input_event)
	$Area2DPile.connect("area_entered", _on_area_entered)
	$Area2DPile.connect("area_exited", _on_area_exited)

func setup_collision_shape():
	$Area2DMouse/CollisionShape2DMouse.shape.extents = C.CARD_SIZE / 2
	# $Area2DPile/CollisionShape2DPile.shape is already defined in the scene

func set_texture() -> void:
	var texture_path: String
	if face_up:
		texture_path = "res://assets/png/cards/{rank}_{suit}.png".format(
			{"suit":C.suit_str(suit), "rank":RANK_STR[self.rank]})
	elif player == 1:
		texture_path = "res://assets/png/backs/back-blue.png"
	else:
		texture_path = "res://assets/png/backs/back-red.png"
	var texture: CompressedTexture2D = load(texture_path)
	if texture.get_size() != C.CARD_SIZE:
		print("Incorrect texture size for {}: ({}, {})".format([
			texture_path, texture.get_width(), texture.get_height()])
		)
	$sprite.texture = texture

func flip() -> void:
	face_up = not face_up
	set_texture()

## Card movement

var dragging := false
var grabbed_offset := Vector2(0, 0)

func _on_input_event(_viewport, event, _shape_idx) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not face_up:
			if pile.can_flip_card(self):
				flip()
		else:
			if pile.can_take_card(self):
				start_dragging(event)

	# TODO: For mobile devices
	#elif event is InputEventScreenTouch:
		#if event.pressed and event.get_index() == 0:
			#self.position = event.get_position()

func start_dragging(event: InputEventMouseButton) -> void:
	grabbed_offset = event.position - position
	dragging = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CONFINED_HIDDEN)

	# The card movement and finalization are managed at the board level
	# This is needed because if the cursor moves too fast, it moves out of
	# the card and the card does not receive the event any more.
	drag_start_signal.emit(self)

func stop_dragging():
	# Finish dragging and drop card
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	dragging = false

	var target_pile = null
	for pile_candidate in get_tree().get_nodes_in_group("piles"):
		if pile_candidate.has_point(global_position):
			target_pile = pile_candidate
			break
	if target_pile and target_pile.can_drop_card(self):
		pile.remove_card(self)
		target_pile.add_card(self)
	else:
		pile.update_top_card_position()

func set_dragged_position(new_position: Vector2) -> void:
	# TODO: Keep the card inside the board
	position = new_position - grabbed_offset

var pile_entered: BasePile = null

func _on_area_entered(area):
	if not self.dragging or area is not BasePile:
		return
	pile_entered = area

func _on_area_exited(area):
	if not self.dragging or area is not BasePile:
		return
	pile_entered = null
