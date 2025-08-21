# Autoloaded as 'Game'
extends Node

# Declare all signals
@warning_ignore("unused_signal")  # NOt emitted in this claso
signal card_moved_signal(card: Card, prev_pile: BasePile, new_pile: BasePile)
@warning_ignore("unused_signal")  # NOt emitted in this claso
signal card_flipped_signal(card: Card)
@warning_ignore("unused_signal")  # NOt emitted in this claso
signal waste_flipped_signal(pile: WastePile)
@warning_ignore("unused_signal")  # NOt emitted in this claso
signal crapette_mode_signal(enable: bool)
@warning_ignore("unused_signal")  # NOt emitted in this claso
signal drag_start_signal(card:Card)
@warning_ignore("unused_signal")  # NOt emitted in this claso
signal click_empty_stock_signal()

var current_player = 0
var is_crapette_mode = false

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

func switch_player():
	current_player = 1 if current_player == 0 else 0

func toggle_crapette_mode():
	is_crapette_mode = not is_crapette_mode
	return is_crapette_mode
