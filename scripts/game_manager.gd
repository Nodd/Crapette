# Autoloaded as 'Game'
extends Node

# Declare all signals
signal card_moved_signal(card: Card, prev_pile: BasePile, new_pile: BasePile)
signal card_flipped_signal(card: Card)
signal waste_flipped_signal(pile: WastePile)
signal player_changed_signal(player: int)
signal crapette_mode_enabled_signal()
signal crapette_mode_aborted_signal()
signal crapette_mode_validated_signal()
signal player_won_signal(player: int)

var current_player = 0
var crapette_mode = false
var board: Board

func _ready() -> void:
	card_moved_signal.connect(on_card_moved)
	
	crapette_mode_enabled_signal.connect(on_start_crapette_mode)
	crapette_mode_aborted_signal.connect(on_abort_crapette_mode)
	card_moved_signal.connect(crapette_register_card_move)
	card_flipped_signal.connect(crapette_register_card_flip)
	waste_flipped_signal.connect(crapette_register_waste_flip)

## New game

func new_game(board_: Board) -> void:
	self.board = board_
	turn_ending = false
	initialize_history()
	compute_first_player()

func compute_first_player() -> void:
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
	
	player_changed_signal.emit(current_player)

## During game

var turn_ending: bool = false

func on_card_moved(_card:Card, _prev_pile: BasePile, new_pile:BasePile):
	if new_pile is WastePile and new_pile.player == current_player:
		if not turn_ending:
			end_of_turn()
	elif (
			board.piles["stock%d" % current_player].is_empty
			and board.piles["waste%d" % current_player].is_empty
			and board.piles["crape%d" % current_player].is_empty
		):
		player_won_signal.emit(current_player)
		print("Player %d wins !!!" % current_player)

func end_of_turn():
	print("on_end_of_turn")
	turn_ending = true

	crapette_origin_move = null
	pre_crapette_history.clear()

	# Check that the crape's top card is visible
	var crape = board.piles["crape%d" % current_player]
	if crape.has_cards:
		var top_card = crape.top_card()
		if top_card.face_down:
			top_card.flip()

	# Put the stock's top card to waste if it is visible
	var stock = board.piles["stock%d" % current_player]
	if stock.has_cards:
		var top_card = stock.top_card()
		if top_card.face_up:
			board.piles["waste%d" % current_player].add_card(top_card)

	# Switch player
	print(current_player)
	current_player = 1 if current_player == 0 else 0
	print(current_player)
	player_changed_signal.emit(current_player)
	turn_ending = false

## Crapette mode

func toggle_crapette_mode() -> bool:
	if not crapette_mode:
		print(crapette_origin_move)
		if crapette_origin_move:
			crapette_mode = true
			crapette_mode_enabled_signal.emit()
	else:
		# We need to emit the signal before resetting crapette_mode
		# so that the revert actions are not recorded as new moves
		crapette_mode_aborted_signal.emit()
		crapette_mode = false
	return crapette_mode

#There are multiple cases:
#- if a card is flipped/moved from the stock
	#- the crape is not face up
	#- the crape could be placed on the board
	#- a card on the tableau could go be placed on the foundation
#- if a card is flipped/moved from the crape
	#- a card on the tableau could go be placed on the foundation

var crapette_origin_move: Move = null
var pre_crapette_history: Array[Move]
var post_crapette_history: Array[Move]
var aborting_crapette_mode: bool = false

func initialize_history() -> void:
	"""Initialize history at the start of the game.
	
	At first it's not possible to raise a Crapette.
	"""
	crapette_origin_move = null
	pre_crapette_history.clear()

func crapette_register_card_move(card:Card, prev_pile:BasePile, new_pile:BasePile) -> void:
	if prev_pile == new_pile:
		return
	var move_action = Move.create_move(card, prev_pile, new_pile)
	if not crapette_mode:
		if prev_pile is BasePlayerPile:
			pre_crapette_history.clear()
			if not (  # Check that it's not the end of the turn
				prev_pile is StockPile
				and new_pile is WastePile
				and prev_pile.player == new_pile.player
			):
				crapette_origin_move = move_action
			else:
				crapette_origin_move = null
		
		# prev_pile is now always a TableauPile
		elif new_pile is FoundationPile:
			crapette_origin_move = null
			pre_crapette_history.clear()

		# From TableauPile to opponent PlayerPile
		elif new_pile is BasePlayerPile:
			if crapette_origin_move:
				pre_crapette_history.append(move_action)
		
		# From TableauPile to TableauPile
		else:
			if pre_crapette_history:
				pre_crapette_history.append(move_action)
			
		print(crapette_origin_move)
		print(pre_crapette_history)
	elif not aborting_crapette_mode:
		post_crapette_history.append(move_action)
		check_crapette_mode_valid(move_action)

func crapette_register_card_flip(card:Card) -> void:
	var flip_action = Move.create_flip(card)
	if not crapette_mode:
		crapette_origin_move = flip_action
		pre_crapette_history.clear()
		print(crapette_origin_move)
		print(pre_crapette_history)
	else:
		check_crapette_mode_valid(flip_action)

func crapette_register_waste_flip(player:int) -> void:
	if crapette_mode:
		push_error("Waste flip should never happen in crapette mode")

	if pre_crapette_history:
		pre_crapette_history.append(Move.create_flip_waste(player))
	print(pre_crapette_history)

func crapette_origin_is_stock() -> bool:
	if not crapette_origin_move or not crapette_mode:
		return false
	return crapette_origin_move.source_pile_id == "stock%d" % current_player

func crapette_origin_is_player_pile() -> bool:
	if not crapette_origin_move or not crapette_mode:
		return false
	return (
		crapette_origin_move.source_pile_id == "stock%d" % current_player
		or crapette_origin_move.source_pile_id == "crape%d" % current_player
	)

func on_start_crapette_mode() -> void:
	print("start_crapette_mode")
	# Revert all recorded moves
	for move in pre_crapette_history.slice(-1, -1, -1):
		move.apply_reverse(board)

	# Revert origin move if it's a MOVE and not a FLIP
	if crapette_origin_move.type == Move.MoveType.MOVE:
		crapette_origin_move.apply_reverse(board)

func on_abort_crapette_mode() -> void:
	print("abort_crapette_mode")
	aborting_crapette_mode = true

	# Revert actions taken during crapette and clear corresponding history
	post_crapette_history.reverse()
	for move in post_crapette_history:
		move.apply_reverse(board)
	post_crapette_history.clear()

	# Redo origin move if it's a MOVE and not a FLIP
	if crapette_origin_move.type == Move.MoveType.MOVE:
		crapette_origin_move.apply(board)

	# Reapply all recorded moves
	for move in pre_crapette_history:
		move.apply(board)

	aborting_crapette_mode = false

func check_crapette_mode_valid(move: Move) -> void:
	print("check_crapette_mode_valid")
	if move.type == Move.MoveType.MOVE:
		print(crapette_origin_move)
		print(move)
		print(crapette_origin_is_stock())
		print(move.source_is_crape())
		print(crapette_origin_is_player_pile())
		print(move.target_is_foundation())
		if crapette_origin_is_stock() and move.source_is_crape():
			validate_crapette_mode()
		elif crapette_origin_is_player_pile() and move.target_is_foundation():
			validate_crapette_mode()
	elif move.type == Move.MoveType.FLIP:
		if move.source_is_crape() and crapette_origin_is_stock():
			validate_crapette_mode()
		else:
			push_error(
				"Flipping card in pile %s should never happen in crapette mode if crapette origin is not the stock pile"
				% move.source_pile_id
			)

func validate_crapette_mode() -> void:
	print("validate_crapette_mode")
	crapette_mode = false
	crapette_mode_validated_signal.emit()
	end_of_turn()
