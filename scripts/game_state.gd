extends Node

var current_player = 0
var is_crapette_mode = false

func switch_player():
	current_player = 1 if current_player == 0 else 0

func toggle_crapette_mode():
	is_crapette_mode = not is_crapette_mode
	return is_crapette_mode
