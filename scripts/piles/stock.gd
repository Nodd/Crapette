extends BasePlayerPile
class_name StockPile

signal click_empty_stock_signal()

func _ready():
	pile_type = "stock"
	card_offset = side * C.PLAYER_PILE_OFFSET

	super._ready()

	connect("input_event", _on_input_event)

func can_drop_card(_card: Card) -> bool:
	return false


func _on_input_event(_viewport, event, _shape_idx) -> void:
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.pressed
		and is_empty()
		and player == GameState.current_player
	):
		click_empty_stock_signal.emit()

	# TODO: For mobile devices
	#elif event is InputEventScreenTouch:
		#if event.pressed and event.get_index() == 0:
			#self.position = event.get_position()
