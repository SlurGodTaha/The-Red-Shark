extends Area2D

var is_open: bool = false
var player_in_range: CharacterBody2D = null

@onready var before_sprite: Sprite2D = $Before
@onready var after_sprite: Sprite2D = $After
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var prompt_label: Label = $"../PromptLabel"

func _ready() -> void:
	add_to_group("portal")
	
	# Connect the ReciteArea signals
	$Recite.body_entered.connect(_on_recite_area_entered)
	$Recite.body_exited.connect(_on_recite_area_exited)

func _process(_delta):
	# Check for interaction key (e.g., "E" or "ui_accept") while in range
	if player_in_range and is_open and Input.is_action_just_pressed("interact"):
		start_portal_sequence()

func _on_recite_area_entered(body: Node2D) -> void:
	if body.is_in_group("player") and is_open:
		player_in_range = body
		prompt_label.visible = true
		prompt_label.text = "Press E to Recite"

func _on_recite_area_exited(body: Node2D) -> void:
	if body == player_in_range:
		player_in_range = null
		prompt_label.visible = false

func start_portal_sequence() -> void:
	# 1. Disable player movement so they don't walk away during the animation
	if player_in_range.has_method("set_physics_process"):
		player_in_range.set_physics_process(false)
	
	# 2. Play Animations
	prompt_label.visible = false
	player_in_range.animated_sprite.play("recite") # Assuming player has this
	$AnimatedSprite2D.visible = true
	animated_sprite_2d.play("portal_activate") # Animate the portal glowing/spinning
	
	# 3. Wait for animations to finish (adjust time to match your clips)
	await get_tree().create_timer(1.5).timeout
	
	# 4. Trigger the level change
	var level_manager = get_tree().get_first_node_in_group("level_manager")
	if level_manager:
		level_manager.enter_portal()

func open_portal() -> void:
	is_open = true
