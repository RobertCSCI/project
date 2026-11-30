class_name UI
extends CanvasLayer

@onready var player_healthbar : Healthbar = $UIContainer/PlayerHealthbar
@onready var opponent_healthbar : Healthbar = $UIContainer/OpponentHealthbar

func _init() -> void:
	DamageManager.health_change.connect(on_character_health_change.bind())
	
func on_character_health_change(current_health: int, max_health: int) -> void: 
	player_healthbar.refresh(current_health,max_health)
	#opponent_healthbar.refresh(current_health,max_health)
