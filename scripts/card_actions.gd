class_name CardAction
extends Resource

enum ActionType { MOVE, FLIP, WASTE_FLIP }

var type: ActionType
var card_id: String
var source_pile_id: String
var target_pile_id: String

static func create_move(card: Card, source_pile: BasePile, target_pile: BasePile):
	var action = new()
	action.type = ActionType.MOVE
	action.card_id = card.name
	action.source_pile_id = source_pile.name
	action.target_pile_id = target_pile.name
	return action

static func create_flip(card: Card):
	var action = new()
	action.type = ActionType.FLIP
	action.card_id = card.name
	action.source_pile_id = card.pile.name
	action.target_pile_id = card.pile.name
	return action

static func create_flip_waste(player: int):
	var action = new()
	action.type = ActionType.WASTE_FLIP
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
