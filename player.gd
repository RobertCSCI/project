class_name Player
extends Character

@export var opponent : Opponent

func handle_input() -> void:
	var direction := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	velocity = direction * speed
	if can_attack() and Input.is_action_just_pressed("attack"):
		state = State.ATTACK
		if is_last_hit_successful:
			attack_combo_index = (attack_combo_index + 1) % anim_attacks.size()
			is_last_hit_successful = false
		else:
			attack_combo_index = 0
	if can_attack() and Input.is_action_just_pressed("altattack"):
		state = State.ALTATTACK
		if is_last_hit_successful:
			alt_attack_combo_index = (alt_attack_combo_index + 1) % anim_alt_attacks.size()
			is_last_hit_successful = false
		else:
			alt_attack_combo_index = 0
	if can_jump() and Input.is_action_just_pressed("jump"):
		state = State.TAKEOFF
		attack_combo_index = 0
		alt_attack_combo_index = 0
	if can_jumpkick() and Input.is_action_just_pressed("attack"):
		state = State.JUMPKICK

func set_heading() -> void:
	if opponent == null:
		return
	if position.x < opponent.position.x:
		heading = Vector2.RIGHT
	else:
		heading = Vector2.LEFT
