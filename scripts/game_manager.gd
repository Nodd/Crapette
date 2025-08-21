# Autoloaded as 'Game'
extends Node

# Declare all signals
@warning_ignore("unused_signal")  # Not emitted in this class
signal card_moved_signal(card: Card, prev_pile: BasePile, new_pile: BasePile)
@warning_ignore("unused_signal")  # Not emitted in this class
signal card_flipped_signal(card: Card)
@warning_ignore("unused_signal")  # Not emitted in this class
signal waste_flipped_signal(pile: WastePile)
@warning_ignore("unused_signal")  # Not emitted in this class
signal crapette_mode_signal(enable: bool)
@warning_ignore("unused_signal")  # Not emitted in this class
signal drag_start_signal(card:Card)
@warning_ignore("unused_signal")  # Not emitted in this class
signal click_empty_stock_signal()
signal player_changed_signal(player: int)

var current_player = 0
var is_crapette_mode = false

func _ready() -> void:
	card_moved_signal.connect(crapette_register_card_move)
	card_flipped_signal.connect(crapette_register_card_flip)
	waste_flipped_signal.connect(crapette_register_waste_flip)

func new_game(board: Board):
	initialize_history()
	compute_first_player(board)

func compute_first_player(board: Board):
	var top_crape_p0 = board.piles["crape0"].top_card()
	var top_crape_p1 = board.piles["crape1"].top_card()

	# Check crape rank first
	if top_crape_p0.rank > top_crape_p1.rank:
		current_player = 0
	elif top_crape_p1.rank > top_crape_p0.rank:
		current_player = 1

	# Check crape suit next
	elif top_crape_p0.suit > top_crape_p1.suit:
		current_player = 0
	elif top_crape_p1.suit > top_crape_p0.suit:
		current_player = 1

	# TODO: Check tableau
	else:
		current_player = 0
	
	Game.player_changed_signal.emit(current_player)

func switch_player():
	current_player = 1 if current_player == 0 else 0
	player_changed_signal.emit(current_player)

func toggle_crapette_mode():
	if crapette_history:
		is_crapette_mode = not is_crapette_mode
	return is_crapette_mode

## Crapette mode

#There are multiple cases:
#- if a card is flipped from the stock
	#- the crape is not face up
	#- the crape could be placed on the board
	#- a card on the tableau could go be placed on the foundation
#- if a card is flipped/moved from the crape
	#- a card on the tableau could go be placed on the foundation

var crapette_history: Array[CardAction]

func initialize_history():
	"""Initialize history at the start of the game.
	
	At first it's not possible to raise a Crapette.
	"""
	crapette_history.clear()

func crapette_register_card_move(card:Card, prev_pile: BasePile, new_pile:BasePile):
	if prev_pile == new_pile:
		return
	var move_action = CardAction.create_move(card, prev_pile, new_pile)
	if prev_pile is BasePlayerPile:
		crapette_history.clear()
		crapette_history.append(move_action)
	
	# prev_pile is now always a TableauPile
	elif new_pile is FoundationPile:
		crapette_history.clear()

	# From TableauPile to TableauPile or PlayerPile
	else:
		if crapette_history:
			crapette_history.append(move_action)
	print(crapette_history)

func crapette_register_card_flip(card:Card):
	crapette_history.clear()
	crapette_history.append(CardAction.create_flip(card))
	print(crapette_history)

func crapette_register_waste_flip(player: int):
	if crapette_history:
		crapette_history.append(CardAction.create_flip_waste(player))
	print(crapette_history)
