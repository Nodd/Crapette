extends Node2D

var piles = {}

## Initialization

# Called when the node enters the scene tree for the first time.
func _ready():
	# We absolutely want to manage the card on to first
	# There will be other ways to do it when piles are implemented
	get_viewport().set_physics_object_picking_sort(true)

	print("BOARD_SIZE:", C.BOARD_SIZE)
	print("BOARD_RATIO:", C.BOARD_RATIO)

	setup_collision_shape()
	$Camera2D.position = Vector2(0, 0)
	setup_piles()
	add_all_cards_for_test()

func setup_collision_shape():
	var collision_shape = $CollisionShape2D
	var rectangle_shape = RectangleShape2D.new()
	rectangle_shape.extents = C.BOARD_SIZE / 2  # Ajuste la taille de la forme de collision
	collision_shape.shape = rectangle_shape
	collision_shape.position = Vector2(0, 0)

var pile_scene := preload("res://scenes/pile.tscn")
var card_scene := preload("res://scenes/card.tscn")

func setup_piles():
	var pile: Pile

	const signs = [-1, 1]
	for i in range(C.NB_PLAYERS):
		var side = signs[i]  # "sign" is alredy defined
		for j in range(4):
			var pos_y = (C.CARD_SIZE.y + C.PILE_MARGIN)*(j-1.5)

			# Foundation piles
			pile = pile_scene.instantiate()
			pile.pile_type = "foundation"
			pile.index = Vector2i(i, j)
			pile.name = "foundation_%d%d" % [i, j]
			pile.position = Vector2(
				side*(C.CARD_SIZE.y + C.PILE_MARGIN)*0.5,
				pos_y)
			pile.size = Vector2(C.CARD_SIZE.y, C.CARD_SIZE.y)
			add_child(pile)
			piles[pile.name] = pile

			# Tableau piles
			pile = pile_scene.instantiate()
			pile.pile_type = "tableau"
			pile.index = Vector2i(i, j)
			pile.name = "tableau_%d%d" % [i, j]
			pile.position = Vector2(  # Position of the first card
				side*(C.PILE_MARGIN*1.5 + C.CARD_SIZE.y + C.CARD_SIZE.x*0.5),
				pos_y)
			pile.card_offset = side * C.PILE_OFFSET
			add_child(pile)
			piles[pile.name] = pile

		# Player piles
		for j in range(len(C.PLAYER_PILE_TYPES)):
			pile = pile_scene.instantiate()
			pile.pile_type = C.PLAYER_PILE_TYPES[j]
			pile.index = Vector2i(i, j)
			pile.name = "player%d_%s" % [i, C.PLAYER_PILE_TYPES[j]]
			pile.position = Vector2(
				side*(j-1)*(C.PILE_MARGIN + C.CARD_SIZE.x),
				side*2.5*(C.CARD_SIZE.y + C.PILE_MARGIN))
			add_child(pile)
			piles[pile.name] = pile

func add_all_cards_for_test():
	var card: Card
	for player in range(C.NB_PLAYERS):
		for suit in C.Suits.values():
			for rank in range(1, C.NB_RANKS + 1):
				card = card_scene.instantiate()
				card.player = player
				card.suit = suit
				card.rank = rank
				card.face_up = false
				piles["foundation_%d%d" % [player, rank %4]].add_card(card)

				card.drag_start_signal.connect(dragslot)

## Input and card movement

var card_dragging: Card

func dragslot(card: Card, dragging: bool):
	"""Record the card being moved."""
	if not dragging:
		card_dragging = null
	elif not card_dragging:  # Don't register card if another one is already registered
		card_dragging = card

func _input(event) -> void:
	if card_dragging:
		# The card movement and finalization are managed at the board level
		# This is needed because if the cursor moves too fast, it moves out of
		# the card and the card does not receive the event any more.
		if event is InputEventMouseMotion:
			card_dragging.set_dragged_position(event.position)

		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			card_dragging.dragging = false
			card_dragging = null

#	elif event is InputEventMouseMotion:
#		# TODO : check if correct on mobile device
#		if event.pressed and event.get_index() == 0:
#			self.position = event.get_position()
