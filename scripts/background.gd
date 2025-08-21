class_name Background
extends Area2D

func _ready() -> void:
	Game.player_changed_signal.connect(player_changed)

## Crapette

const texture_background = preload("res://assets/png/pocker-background.png")
const texture_background_crapette = preload("res://assets/png/pocker-background-crapette.png")

func toggle_crapette_mode():
	var crapette_mode = Game.toggle_crapette_mode()
	if crapette_mode:
		$ImageBackground.texture = texture_background_crapette
	else:
		$ImageBackground.texture = texture_background

func _input_event(viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		toggle_crapette_mode()
		viewport.set_input_as_handled()

func player_changed(player: int):
	var side = 2 * player - 1
	
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property($PlayerTurnSprite, "position", Vector2(0, -side * C.BOARD_SIZE.y / 2), 0.5)
	tween.play()
