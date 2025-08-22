class_name PlayerTurnSprite
extends Sprite2D

func _ready() -> void:
	Game.player_changed_signal.connect(player_changed)

func player_changed(player: int) -> void:
	var side := 2 * player - 1

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_EXPO)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", Vector2(0, -side * C.BOARD_SIZE.y / 2), 0.5)
	tween.play()
