class_name Background
extends Area2D


const texture_background = preload("res://assets/png/pocker-background.png")
const texture_background_crapette = preload("res://assets/png/pocker-background-crapette.png")

func toggle_crapette_mode():
	var crapette_mode = GameState.toggle_crapette_mode()
	if crapette_mode:
		$ImageBackground.texture = texture_background_crapette
	else:
		$ImageBackground.texture = texture_background


func _input_event(viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		toggle_crapette_mode()
		viewport.set_input_as_handled()
