## enemy_shark.gd  ─  Shark NPC
## Fast, wide-ranging wanderer — covers the most territory.

extends "res://Scripts/enemy_base.gd"

func _ready() -> void:
	wander_speed      = 80.0
	wander_radius     = 350.0
	wander_change_time = 2.0
	super._ready()
