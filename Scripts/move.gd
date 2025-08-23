class_name Move
extends Resource

enum MoveType { MOVE, FLIP, WASTE_FLIP }

var type: MoveType
var card_id: String
var source_pile_id: String
var target_pile_id: String

static func create_move(card: Card, source_pile: BasePile, target_pile: BasePile) -> Move:
	var action := new()
	action.type = MoveType.MOVE
	action.card_id = card.name
	action.source_pile_id = source_pile.name
	action.target_pile_id = target_pile.name
	return action

static func create_flip(card: Card) -> Move:
	var action := new()
	action.type = MoveType.FLIP
	action.card_id = card.name
	action.source_pile_id = card.pile.name
	action.target_pile_id = card.pile.name
	return action

static func create_flip_waste(player: int) -> Move:
	var action := new()
	action.type = MoveType.WASTE_FLIP
	action.card_id = ""
	action.source_pile_id = "waste%d" % player  # TODO: robustify
	action.target_pile_id = "stock%d" % player  # TODO: robustify
	return action

func _to_string() -> String:
	return "<Action({type}, {card_id}, {source_pile_id}, {target_pile_id})>".format({
		"type":type,
		"card_id":card_id,
		"source_pile_id":source_pile_id,
		"target_pile_id":target_pile_id
	})

func get_card_from_id(board: Board) -> Card:
	for card_candidate in board.get_tree().get_nodes_in_group("cards"):
		if card_candidate.name == card_id:
			return card_candidate
	push_error("Card %s not found" % card_id)
	return null

func get_source_pile(board: Board) -> BasePile:
	return board.piles[source_pile_id]

func get_target_pile(board: Board) -> BasePile:
	return board.piles[target_pile_id]

func source_is_crape() -> bool:
	return source_pile_id.begins_with("crape")

func target_is_foundation() -> bool:
	return target_pile_id.begins_with("foundation")

func apply(board: Board) -> void:
	"""Apply the move to the board.
	
	Useful to reapply a move that has been reverted.
	"""
	match type:
		MoveType.MOVE:
			board.piles[target_pile_id].add_card(get_card_from_id(board))
		MoveType.FLIP:
			push_error("A flip should never be reversed, so never applied either")
		MoveType.WASTE_FLIP:
			board.flip_waste()

func apply_reverse(board: Board) -> void:
	"""Apply the reverse move to the board.
	
	Useful to revert a move.
	"""
	match type:
		MoveType.MOVE:
			board.piles[source_pile_id].add_card(get_card_from_id(board))
		MoveType.FLIP:
			push_error("A flip should never be reversed")
		MoveType.WASTE_FLIP:
			board.unflip_waste()
