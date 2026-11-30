class_name Opponent
extends Character

@export var player : Player

func handle_input() -> void: 
	if player != null and can_move(): 
		var direction := (player.position - position).normalized()
		if (player.position - position).length() < abs(20):
			velocity = Vector2.ZERO
		else:
			velocity = direction * speed

func set_heading() -> void:
	if player == null:
		return
	if position.x < player.position.x:
		heading = Vector2.RIGHT
	else:
		heading = Vector2.LEFT
