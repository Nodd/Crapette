extends BasePlayerPile
class_name StockPile

signal empty_stock_clicked_signal()

func _ready() -> void:
	pile_type = "stock"
	card_offset = side * C.PLAYER_PILE_OFFSET

	super._ready()

func can_flip_card(card: Card) -> bool:
	if Game.crapette_mode:
		return false
	return super.can_flip_card(card)

func can_drop_card(_card: Card) -> bool:
	return false


func _input_event(viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.pressed
		and is_empty
		and player == Game.current_player
	):
		empty_stock_clicked_signal.emit()
		viewport.set_input_as_handled()
	else:
		super._input_event(viewport, event, _shape_idx)

	# TODO: For mobile devices
	#elif event is InputEventScreenTouch:
		#if event.pressed and event.get_index() == 0:
			#self.position = event.get_position()
