## submarine_small.gd
## Small submarine NPC — faster and more agile, chases the player.

extends "res://Scripts/submarine_base.gd"

func _ready() -> void:
	move_speed         = 130.0
	rotation_speed     = 2.5
	detection_radius   = 600.0
	fire_cooldown      = 1.5
	wander_speed       = 60.0
	wander_radius      = 600.0
	wander_change_time = 2.0
	max_health         = 2.0
	missile_scene      = preload("res://Scenes/little_missiles.tscn")
	super._ready()
