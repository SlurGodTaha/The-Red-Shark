## sea_worm.gd  ─  Sea Worm NPC
## Erratic fast mover — twitchy direction changes, smallest home radius.

extends "res://Scripts/enemy_base.gd"

func _ready() -> void:
	wander_speed      = 90.0
	wander_radius     = 180.0
	wander_change_time = 1.0
	super._ready()
