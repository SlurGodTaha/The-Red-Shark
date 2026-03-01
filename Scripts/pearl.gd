extends Area2D

# Pearl collectible script
# Only the player (group "player") can collect pearls.
# On collection: removes itself from the scene and notifies the LevelManager.

func _ready() -> void:
	add_to_group("pearls")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Only the player character can collect pearls
	if body.is_in_group("player"):
		# Notify the level manager before freeing
		var level_manager = get_tree().get_first_node_in_group("level_manager")
		if level_manager:
			level_manager.on_pearl_collected()
		queue_free()
