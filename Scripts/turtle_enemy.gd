## turtle_enemy.gd  ─  Turtle NPC
## Slow, leisurely wanderer that drifts in wide lazy arcs.

extends "res://Scripts/enemy_base.gd"

func _ready() -> void:
	wander_speed      = 35.0
	wander_radius     = 250.0
	wander_change_time = 4.0
	super._ready()
