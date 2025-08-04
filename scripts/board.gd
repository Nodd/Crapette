extends Node2D

var piles = {}

## Initialization

# Called when the node enters the scene tree for the first time.
func _ready():
	# We absolutely want to manage the card on to first
	# There will be other ways to do it when piles are implemented
	get_viewport().set_physics_object_picking_sort(true)
	
	add_all_cards_for_test()

var pile_scene := preload("res://scenes/pile.tscn")

func setup_piles():
	var pile: Pile

	# Foundations (8)
	for i in range(8):
		pile = pile_scene.instantiate()
		pile.pile_type = "foundation"
		pile.name = "foundation_%d" % i
		pile.position = Vector2(100 + i * 100, 50)
		add_child(pile)
		piles[pile.name] = pile

	# Tableaux (8)
	for i in range(8):
		pile = pile_scene.instantiate()
		pile.pile_type = "tableau"
		pile.name = "tableau_%d" % i
		pile.position = Vector2(100 + i * 100, 200)
		add_child(pile)
		piles[pile.name] = pile

	# Player 1 Piles
	setup_player_piles(1, Vector2(100, 400))

	# Player 2 Piles
	setup_player_piles(2, Vector2(100, 600))

func setup_player_piles(player_id: int, base_position: Vector2):
	var pile_types = ["stock", "waste", "crapette"]
	var pile
	for i in range(3):
		pile = pile_scene.instantiate()
		pile.pile_type = pile_types[i]
		pile.name = "player%d_%s" % [player_id, pile_types[i]]
		pile.position = base_position + Vector2(i * 150, 0)
		add_child(pile)
		piles[pile.name] = pile

func add_all_cards_for_test():
	var card_scene := preload("res://scenes/card.tscn")
	var card: Card
	var pos := Vector2i(0, 0)

	for player in range(Constants.NB_PLAYERS):
		for suit in Constants.Suits.values():
			pos.x = 0
			for rank in range(1, Constants.NB_RANKS + 1):
				card = card_scene.instantiate()
				card.player = player
				card.suit = suit
				card.rank = rank
				card.face_up = false
				add_child(card)
				
				card.dragsignal.connect(dragslot)
				
				card.position = pos
				pos.x += 50
			pos.y += 100
		pos.y += 100

## Input and card movement

var card_dragging: Card

func dragslot(card: Card, dragging: bool):
	"""Record the card being moved."""
	if not dragging:
		card_dragging = null
	elif not card_dragging:  # Don't register card if another one is already registered
		card_dragging = card

func _input(event) -> void:
	if event is InputEventMouseMotion and card_dragging:
		# The card movement is managed at the board level
		# This is needed because if the cursor moves too fast, it moves out of
		# the card and the card does not receive the event any more.
		card_dragging.set_dragged_position(event.position)

#	elif event is InputEventMouseMotion:
#		# TODO : check if correct on mobile device
#		if event.pressed and event.get_index() == 0:
#			self.position = event.get_position()
