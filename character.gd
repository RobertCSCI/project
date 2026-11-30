class_name Character
extends CharacterBody2D

const GRAVITY := 600.0

@export var damage : int
@export var damage_power : int
@export var duration_grounded : float
@export var jump_intensity : float
@export var knockback_intensity : float
@export var knockdown_intensity : float
@export var max_health : int
@export var speed : float

@onready var animation_player := $AnimationPlayer
@onready var character_sprite := $CharacterSprite
@onready var collision_shape := $CollisionShape2D
@onready var damage_emitter := $DamageEmitter
@onready var damage_receiver : DamageReceiver = $DamageReceiver

enum State {IDLE, WALK, ATTACK, ALTATTACK, TAKEOFF, JUMP, LAND, JUMPKICK, HURT, FALL, GROUNDED, DEATH}

var anim_attacks := ["punch","punch_alt"]
var anim_alt_attacks := ["kick","kick_alt"]
var anim_map : Dictionary = {
	State.IDLE: "idle",
	State.WALK: "walk",
	#State.ATTACK: "punch",
	#State.ALTATTACK: "kick", 
	State.TAKEOFF: "takeoff",
	State.JUMP: "jump",
	State.LAND: "land",
	State.JUMPKICK: "jumpkick",
	State.HURT: "hurt", 
	State.FALL: "fall", 
	State.GROUNDED: "grounded", 
	State.DEATH: "grounded", 
}
var attack_combo_index := 0
var alt_attack_combo_index := 0
var current_health := 0
var heading := Vector2.RIGHT
var height := 0.0
var height_speed := 0.0
var is_last_hit_successful := false
var state = State.IDLE
var time_since_grounded := Time.get_ticks_msec()

func _ready() -> void:
	damage_emitter.area_entered.connect(on_emit_damage.bind())
	damage_receiver.damage_received.connect(on_receive_damage.bind())
	set_health(max_health)

func _process(delta: float) -> void:
	handle_input()
	handle_movement()
	handle_animations()
	handle_airtime(delta)
	handle_grounded()
	handle_death(delta)
	set_heading()
	flip_sprites()
	character_sprite.position= Vector2.UP * height
	collision_shape.disabled = state == State.GROUNDED
	move_and_slide()

func handle_movement():
	if can_move():
		if velocity.length() == 0:
			state = State.IDLE
		else:
			state = State.WALK

func handle_input() -> void:
	pass

func handle_animations() -> void:
	if state == State.ATTACK:
		animation_player.play(anim_attacks[attack_combo_index])
	elif state == State.ALTATTACK:
		animation_player.play(anim_alt_attacks[alt_attack_combo_index])
	elif animation_player.has_animation(anim_map[state]):
		animation_player.play(anim_map[state])

func handle_airtime(delta: float) -> void: 
	if state == State.JUMP or state == State.JUMPKICK or state == State.FALL:
		height += height_speed * delta
		if height < 0:
			height = 0
			if state == State.FALL:
				state = State.GROUNDED
				time_since_grounded = Time.get_ticks_msec()
			else:
				state = State.LAND
			velocity = Vector2.ZERO
		else:
			height_speed -= GRAVITY * delta

func handle_grounded() -> void:
	if state == State.GROUNDED and (Time.get_ticks_msec() - time_since_grounded > duration_grounded):
		if current_health == 0:
			state = State.DEATH
		else:
			state = State.LAND

func handle_death(delta: float) -> void:
	if state == State.DEATH:
		modulate.a -= delta / 2.0
		if modulate.a <= 0:
			#queue_free()
			get_tree().reload_current_scene()

func set_heading() -> void:
	pass

func flip_sprites() -> void: 
	if heading == Vector2.RIGHT:
		character_sprite.flip_h = false
		damage_emitter.scale.x = 1
	else:
		character_sprite.flip_h = true
		damage_emitter.scale.x = -1

func can_move() -> bool:
	return state == State.IDLE or state == State.WALK

func can_attack() -> bool:
	return state == State.IDLE or state == State.WALK

func can_jump() -> bool:
	return state == State.IDLE or state == State.WALK

func can_jumpkick() -> bool:
	return state == State.JUMP

func can_get_hurt() -> bool: 
	return [State.IDLE, State.WALK, State.ATTACK, State.JUMP, State.LAND, State.JUMPKICK, State.FALL].has(state)

func on_action_completed() -> void:
	state = State.IDLE

func on_takeoff_complete() -> void:
	state = State.JUMP
	height_speed = jump_intensity

func on_land_complete() -> void:
	state = State.IDLE

func on_receive_damage(damage_amount: int, direction: Vector2, hit_type: DamageReceiver.HitType) -> void:
	if can_get_hurt():
		print(str(damage_amount))
		attack_combo_index = 0
		alt_attack_combo_index = 0
		set_health(current_health - damage_amount)
		if current_health == 0 or hit_type == DamageReceiver.HitType.KNOCKDOWN:
			state = State.FALL
			height_speed = knockdown_intensity
		else: 
			state = State.HURT
		velocity = direction * knockback_intensity

func on_emit_damage(receiver: DamageReceiver) -> void:
	var hit_type := DamageReceiver.HitType.NORMAL
	var direction := Vector2.LEFT if receiver.global_position.x < global_position.x else Vector2.RIGHT
	var current_damage = damage
	if state == State.JUMPKICK:
		hit_type = DamageReceiver.HitType.KNOCKDOWN
	if alt_attack_combo_index == anim_alt_attacks.size() - 1:
		hit_type = DamageReceiver.HitType.POWER
		current_damage = damage_power
	receiver.damage_received.emit(current_damage, direction, hit_type)
	is_last_hit_successful = true

func set_health(health: int) -> void: 
	current_health = clamp(health, 0, max_health)
	DamageManager.health_change.emit(current_health,max_health)
	
