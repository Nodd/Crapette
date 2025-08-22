class_name Background
extends Area2D

func _ready() -> void:
	Game.crapette_mode_enabled_signal.connect(set_crapette_background)
	Game.crapette_mode_aborted_signal.connect(set_normal_background)
	Game.crapette_mode_validated_signal.connect(set_normal_background)

## Crapette

const texture_background = preload("res://Textures/Backgrounds/background.png")
const texture_background_crapette = preload("res://Textures/Backgrounds/background-crapette.png")

func set_normal_background() -> void:
	$ImageBackground.texture = texture_background

func set_crapette_background() -> void:
	$ImageBackground.texture = texture_background_crapette

func _input_event(viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		Game.toggle_crapette_mode()
		viewport.set_input_as_handled()
