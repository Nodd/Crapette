extends Node2D

var piles: Dictionary[String, BasePile] = {}

## Initialization

# Called when the node enters the scene tree for the first time.
func _ready():
	print("BOARD_SIZE:", C.BOARD_SIZE)
	print("BOARD_RATIO:", C.BOARD_RATIO)

	setup_collision_shape()
	$Camera2D.position = Vector2(0, 0)
	setup_piles()
	add_all_cards_for_test()

func setup_collision_shape():
	$CollisionShape2D.shape.extents = C.BOARD_SIZE / 2

var pile_crape_scene := preload("res://scenes/piles/crape.tscn")
var pile_foundation_scene := preload("res://scenes/piles/foundation.tscn")
var pile_stock_scene := preload("res://scenes/piles/stock.tscn")
var pile_tableau_scene := preload("res://scenes/piles/tableau.tscn")
var pile_waste_scene := preload("res://scenes/piles/waste.tscn")
var card_scene := preload("res://scenes/card.tscn")

func setup_piles():
	const signs: Array[int] = [-1, 1]
	for i in range(C.NB_PLAYERS):
		var side = signs[i]  # "sign" is alredy defined
		for j in range(C.NB_SUITS):
			add_pile(pile_foundation_scene, i, j, side)
			add_pile(pile_tableau_scene, i, j, side)
		add_pile(pile_stock_scene, i, 0, side)
		add_pile(pile_waste_scene, i, 1, side)
		add_pile(pile_crape_scene, i, 2, side)

func add_pile(pile_type_scene, i, j, side):
	var pile = pile_type_scene.instantiate()
	pile.index = Vector2i(i, j)
	pile.side = side
	add_child(pile)
	piles[pile.name] = pile

func add_all_cards_for_test():
	var card: Card
	for player in range(C.NB_PLAYERS):
		for suit in C.Suit.values():
			for rank in range(C.NB_RANKS, 0, -1):
				card = card_scene.instantiate()
				card.player = player
				card.suit = suit
				card.rank = rank
				card.face_up = false
				piles["player%d_stock" % player].add_card(card)

				card.drag_start_signal.connect(dragslot)

## Input and card movement

var card_dragging: Card

func dragslot(card: Card):
	"""Record the card being moved."""
	if not card_dragging:  # Don't register card if another one is already registered
		card_dragging = card

func _input(event) -> void:
	if card_dragging:
		# The card movement and finalization are managed at the board level
		# This is needed because if the cursor moves too fast, it moves out of
		# the card and the card does not receive the event any more.
		if event is InputEventMouseMotion:
			# Dragging continues
			card_dragging.set_dragged_position(event.position)

		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			# Finish dragging and drop card
			card_dragging.stop_dragging()
			card_dragging = null

#	elif event is InputEventMouseMotion:
#		# TODO : check if correct on mobile device
#		if event.pressed and event.get_index() == 0:
#			self.position = event.get_position()
