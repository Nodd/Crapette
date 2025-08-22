extends Node2D
class_name Board

var piles: Dictionary[String, BasePile] = {}

## Initialization

func _ready() -> void:
	# Needed to have consistent mouse clicks management
	get_viewport().physics_object_picking_sort = true

	$Camera2D.position = Vector2(0, 0)
	setup_piles()

	move_child($Background, 0)
	
	# TODO: Do it from UI
	new_game()

func new_game() -> void:
	var decks := Decks.new()
	decks.deal_cards(self)
	# decks.add_cards_for_test(self)  # FOR DEBUGGING

	Game.new_game(self)

const pile_base_scene := preload("Piles/base.tscn")

const pile_crape_script := preload("Piles/crape.gd")
const pile_foundation_script := preload("Piles/foundation.gd")
const pile_stock_script := preload("Piles/stock.gd")
const pile_tableau_script := preload("Piles/tableau.gd")
const pile_waste_script := preload("Piles/waste.gd")

func setup_piles() -> void:
	const signs: Array[int] = [-1, 1]
	for i in range(C.NB_PLAYERS):
		var side := signs[i]  # "sign" is alredy defined
		for j in range(C.NB_SUITS):
			add_pile(pile_foundation_script, i, j, side)
			add_pile(pile_tableau_script, i, j, side)
		var pile: StockPile = add_pile(pile_stock_script, i, 0, side)
		pile.empty_stock_clicked_signal.connect(on_click_empty_stock)
		add_pile(pile_waste_script, i, 1, side)
		add_pile(pile_crape_script, i, 2, side)

func add_pile(pile_script: GDScript, i:int, j:int, side:int) -> BasePile:
	var pile: BasePile = pile_base_scene.instantiate()
	pile.set_script(pile_script)
	pile.index = Vector2i(i, j)
	pile.side = side
	add_child(pile)
	piles[pile.name] = pile
	return pile

func add_card(card: Card) -> void:
	add_child(card)
	card.drag_started_signal.connect(dragslot)

## Input and card movement
var card_dragging: Card

func dragslot(card: Card) -> void:
	"""Record the card being moved."""
	if not card_dragging:  # Don't register card if another one is already registered
		card_dragging = card

func _input(event: InputEvent) -> void:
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

## Empty stock

func on_click_empty_stock() -> void:
	if Game.crapette_mode:
		return
	if piles["waste%d" % Game.current_player].has_cards:
		flip_waste()
	else:
		# End of turn in the rare case of crape not empty
		Game.end_of_turn()

func flip_waste() -> void:
	var stock: StockPile = piles["stock%d" % Game.current_player]
	var waste: WastePile = piles["waste%d" % Game.current_player]
	var cards := waste.cards.duplicate()
	cards.reverse()
	for card: Card in cards:
		# TODO: fix animation where the future top card is seen briefly
		card.flip(false)
		stock.add_card(card, false)
	Game.waste_flipped_signal.emit(Game.current_player)

func unflip_waste() -> void:
	var stock: StockPile = piles["stock%d" % Game.current_player]
	var waste: WastePile = piles["waste%d" % Game.current_player]
	var cards := stock.cards.duplicate()
	cards.reverse()
	for card: Card in cards:
		card.flip(false)
		waste.add_card(card, false)
	# Don't emit a signal, il's only for crapette mode use
