extends Node2D
class_name Board

var piles: Dictionary[String, BasePile] = {}

## Initialization

func _ready():
	print("BOARD_SIZE:", C.BOARD_SIZE)
	print("BOARD_RATIO:", C.BOARD_RATIO)
	$Camera2D.position = Vector2(0, 0)
	setup_piles()

	$Area2D.connect("input_event", _on_input_event)
	card_moved_signal.connect(card_moved)
	card_moved_signal.connect(crapette_register_card_move)
	card_flipped_signal.connect(crapette_register_card_flip)
	waste_flipped_signal.connect(crapette_register_waste_flip)

	var decks = Decks.new()
	decks.deal_cards(self)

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
		var pile: StockPile = add_pile(pile_stock_scene, i, 0, side)
		pile.click_empty_stock_signal.connect(on_click_empty_stock)
		add_pile(pile_waste_scene, i, 1, side)
		add_pile(pile_crape_scene, i, 2, side)

func add_pile(pile_type_scene, i, j, side) -> BasePile:
	var pile = pile_type_scene.instantiate()
	pile.index = Vector2i(i, j)
	pile.side = side
	add_child(pile)
	piles[pile.name] = pile
	return pile

## Input and card movement

signal card_moved_signal(card: Card, prev_pile: BasePile, new_pile: BasePile)
signal card_flipped_signal(card: Card)
signal waste_flipped_signal(pile: WastePile)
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

func card_moved(_card:Card, _prev_pile: BasePile, new_pile:BasePile):
	if new_pile is WastePile and new_pile.player == GameState.current_player:
		end_of_turn()
	elif (
			piles["stock%d" % GameState.current_player].is_empty()
			and  piles["waste%d" % GameState.current_player].is_empty()
			and  piles["crape%d" % GameState.current_player].is_empty()
		):
		print("Player %d wins !!!" % GameState.current_player)

func end_of_turn():
	# Check that the crape's top card is visible
	var crape = piles["crape%d" % GameState.current_player]
	if not crape.is_empty():
		var top_card = crape.top_card()
		if not top_card.face_up:
			top_card.flip()

	GameState.switch_player()

## Empty stock

func on_click_empty_stock():
	if not piles["waste%d" % GameState.current_player].is_empty():
		flip_waste()
	else:
		# End of turn in the rare case of crape not empty
		end_of_turn()

func flip_waste():
	var stock = piles["stock%d" % GameState.current_player]
	var cards = piles["waste%d" % GameState.current_player].cards.duplicate()
	cards.reverse()
	for card in cards:
		card.flip()
		stock.add_card(card)
	waste_flipped_signal.emit(GameState.current_player)

## Crapette mode

#There are multiple cases:
#- if a card is flipped from the stock
	#- the crape is not face up
	#- the crape could be placed on the board
	#- a card on the tableau could go be placed on the foundation
#- if a card is flipped/moved from the crape
	#- a card on the tableau could go be placed on the foundation

var crapette_history: Array[CardAction]

func crapette_register_card_move(card:Card, prev_pile: BasePile, new_pile:BasePile):
	var action = CardAction.create_move(card, prev_pile, new_pile)
	if new_pile is FoundationPile:
		# Reset history
		crapette_history.clear()
	elif prev_pile is BasePlayerPile:
		# Restart history
		crapette_history.clear()
		crapette_history.append(action)
	else:
		# Continue history
		crapette_history.append(action)
	print(crapette_history)

func crapette_register_card_flip(card:Card):
	# Restart history
	crapette_history.clear()
	crapette_history.append(CardAction.create_flip(card))
	print(crapette_history)

func crapette_register_waste_flip(player: int):
	# Continue history
	crapette_history.append(CardAction.create_flip_waste(player))
	print(crapette_history)


const texture_background = preload("res://assets/png/pocker-background.png")
const texture_background_crapette = preload("res://assets/png/pocker-background-crapette.png")

func toggle_crapette_mode():
	var crapette_mode = GameState.toggle_crapette_mode()
	if crapette_mode:
		$ImageBackground.texture = texture_background_crapette
	else:
		$ImageBackground.texture = texture_background

func _on_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		toggle_crapette_mode()
