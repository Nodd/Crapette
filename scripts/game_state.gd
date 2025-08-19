extends Node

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
