## jellyfishenemy.gd  ─  Jellyfish NPC
## Slow, floaty drifter — gentle bobbing movement around its home area.

extends "res://Scripts/enemy_base.gd"

func _ready() -> void:
	wander_speed      = 40.0
	wander_radius     = 200.0
	wander_change_time = 3.5
	super._ready()
