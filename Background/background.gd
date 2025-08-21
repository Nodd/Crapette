class_name Background
extends Area2D

func _ready() -> void:
	Game.player_changed_signal.connect(player_changed)
	Game.crapette_mode_enable_signal.connect(set_crapette_background)
	Game.crapette_mode_disable_signal.connect(set_normal_background)

## Crapette

const texture_background = preload("res://Textures/Backgrounds/background.png")
const texture_background_crapette = preload("res://Textures/Backgrounds/background-crapette.png")

func set_normal_background() -> void:
	$ImageBackground.texture = texture_background

func set_crapette_background() -> void:
	$ImageBackground.texture = texture_background_crapette

func _input_event(viewport, event, _shape_idx) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		Game.toggle_crapette_mode()
		viewport.set_input_as_handled()

func player_changed(player: int) -> void:
	var side = 2 * player - 1

	var tween = create_tween()
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property($PlayerTurnSprite, "position", Vector2(0, -side * C.BOARD_SIZE.y / 2), 0.5)
	tween.play()
