extends Node

# Level Manager
# Attach this script to the root node of each level.
# Set next_level_path to the path of the next level scene.

@export var next_level_path: String = ""
@export var enemies: int = 0

var enemies_killed = 0
var total_pearls: int = 0
var collected_pearls: int = 0

var pearl_label: Label = null
var portal: Area2D = null

func _ready() -> void:
	add_to_group("level_manager")
	
	pearl_label = get_node_or_null("PearlCounterUI/Label")
	if not pearl_label:
		pearl_label = get_node_or_null("UI/PearlCounterUI/Label")


	# Count all pearls in the scene (they self-register in the "pearls" group)
	# Use a deferred call so all nodes have had time to _ready() and add themselves
	call_deferred("_count_pearls")

func _count_pearls() -> void:
	total_pearls = get_tree().get_nodes_in_group("pearls").size()
	collected_pearls = 0
	# Find portal anywhere in the tree via group — works regardless of scene structure
	var portals = get_tree().get_nodes_in_group("portal")
	if portals.size() > 0:
		portal = portals[0]
	_update_ui()

func on_pearl_collected() -> void:
	collected_pearls += 1
	_update_ui()

	# Unlock the portal when all pearls are collected
	if collected_pearls >= total_pearls and enemies_killed == enemies:
		if portal:
			portal.open_portal()

func enemy_killed() -> void:
	enemies_killed += 1

	if collected_pearls >= total_pearls and enemies_killed == enemies:
		if portal:
			portal.open_portal()

func enter_portal() -> void:
	if next_level_path != "":
		get_tree().change_scene_to_file(next_level_path)
	else:
		# No next level defined — go back to main menu
		get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _update_ui() -> void:
	if pearl_label:
		pearl_label.text = "Pearls: %d / %d" % [collected_pearls, total_pearls]
