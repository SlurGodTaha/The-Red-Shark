## submarine_large.gd
## Large submarine NPC — slow, wide detection, chases the player.

extends "res://Scripts/submarine_base.gd"

func _ready() -> void:
	move_speed         = 80.0
	rotation_speed     = 1.5
	detection_radius   = 700.0
	fire_cooldown      = 2.5
	wander_speed       = 30.0
	wander_radius      = 400.0
	wander_change_time = 4.0
	max_health         = 5.0
	missile_scene      = preload("res://Scenes/large_missile.tscn")
	super._ready()
	
	if health_ui:
		health_ui.scale = Vector2(1.5, 1.5)
		health_ui.position.y -= 30 # move it up slightly more so it doesn't clip the large sprite
