## sea_creature_enemy.gd  ─  Sea Creature NPC
## Balanced all-rounder — mid-speed, mid-range wanderer.

extends "res://Scripts/enemy_base.gd"

func _ready() -> void:
	wander_speed      = 60.0
	wander_radius     = 280.0
	wander_change_time = 2.5
	super._ready()
