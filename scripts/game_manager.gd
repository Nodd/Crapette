# Autoloaded as 'Game'
extends Node

# Declare all signals
signal drag_start_signal(card:Card)
signal card_moved_signal(card: Card, prev_pile: BasePile, new_pile: BasePile)
signal card_flipped_signal(card: Card)
signal click_empty_stock_signal()
signal waste_flipped_signal(pile: WastePile)
signal end_of_turn_signal()
signal player_changed_signal(player: int)
signal crapette_mode_enable_signal()
signal crapette_mode_disable_signal()
signal player_wins_signal(player: int)

var current_player = 0
var crapette_mode = false
var board: Board

func _ready() -> void:
	card_moved_signal.connect(on_card_moved)
	end_of_turn_signal.connect(on_end_of_turn)
	
	crapette_mode_enable_signal.connect(on_start_crapette_mode)
	crapette_mode_disable_signal.connect(on_abort_crapette_mode)
	card_moved_signal.connect(crapette_register_card_move)
	card_flipped_signal.connect(crapette_register_card_flip)
	waste_flipped_signal.connect(crapette_register_waste_flip)

## New game

func new_game(board_: Board) -> void:
	self.board = board_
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

func on_card_moved(_card:Card, _prev_pile: BasePile, new_pile:BasePile):
	if new_pile is WastePile and new_pile.player == Game.current_player:
		end_of_turn_signal.emit()
	elif (
			board.piles["stock%d" % current_player].is_empty()
			and  board.piles["waste%d" % current_player].is_empty()
			and  board.piles["crape%d" % current_player].is_empty()
		):
		player_wins_signal.emit(current_player)
		print("Player %d wins !!!" % current_player)

func on_end_of_turn():
	print("on_end_of_turn")
	pre_crapette_history.clear()
	print(pre_crapette_history)

	# Check that the crape's top card is visible
	var crape = board.piles["crape%d" % current_player]
	if not crape.is_empty():
		var top_card = crape.top_card()
		if not top_card.face_up:
			top_card.flip()

	# Switch player
	current_player = 1 if current_player == 0 else 0
	player_changed_signal.emit(current_player)

## Crapette mode

func toggle_crapette_mode() -> bool:
	if not crapette_mode:
		print(pre_crapette_history)
		if pre_crapette_history:
			crapette_mode = true
			crapette_mode_enable_signal.emit()
	else:
		crapette_mode = false
		crapette_mode_disable_signal.emit()
	return crapette_mode

#There are multiple cases:
#- if a card is flipped/moved from the stock
	#- the crape is not face up
	#- the crape could be placed on the board
	#- a card on the tableau could go be placed on the foundation
#- if a card is flipped/moved from the crape
	#- a card on the tableau could go be placed on the foundation

var pre_crapette_history: Array[CardAction]
var post_crapette_history: Array[CardAction]

func initialize_history() -> void:
	"""Initialize history at the start of the game.
	
	At first it's not possible to raise a Crapette.
	"""
	pre_crapette_history.clear()

func crapette_register_card_move(card:Card, prev_pile: BasePile, new_pile:BasePile) -> void:
	if prev_pile == new_pile:
		return
	var move_action = CardAction.create_move(card, prev_pile, new_pile)
	if not Game.crapette_mode:
		if prev_pile is BasePlayerPile:
			pre_crapette_history.clear()
			if not (  # Check tahat it's not the end of the turn
				prev_pile is StockPile
				and new_pile is WastePile
				and prev_pile.player == new_pile.player
			):
				pre_crapette_history.append(move_action)
		
		# prev_pile is now always a TableauPile
		elif new_pile is FoundationPile:
			pre_crapette_history.clear()

		# From TableauPile to TableauPile or PlayerPile
		else:
			if pre_crapette_history:
				pre_crapette_history.append(move_action)
		print(pre_crapette_history)
	else:
		post_crapette_history.append(move_action)

func crapette_register_card_flip(card:Card) -> void:
	if not crapette_mode:
		pre_crapette_history.clear()
		pre_crapette_history.append(CardAction.create_flip(card))
		print(pre_crapette_history)
	else:
		if card.pile is CrapePile and crapette_origin_is_stock():
			validate_crapette_mode()
		else:
			push_error(
				"Flipping card in pile %s should never happen in crapette mode if crapette origin is not the stock pile"
				% card.pile.id
			)

func crapette_register_waste_flip(player: int) -> void:
	if crapette_mode:
		push_error("Waste flip should never happen in crapette mode")

	if pre_crapette_history:
		pre_crapette_history.append(CardAction.create_flip_waste(player))
	print(pre_crapette_history)

func crapette_origin_is_stock() -> bool:
	if not pre_crapette_history or not crapette_mode:
		return false
	return pre_crapette_history[0].source_pile_id == "stock%d" % current_player

func on_start_crapette_mode() -> void:
	"TODO"
	print("start_crapette_mode")

func on_abort_crapette_mode() -> void:
	"TODO"
	print("abort_crapette_mode")

func validate_crapette_mode() -> void:
	"TODO"
	print("validate_crapette_mode")
