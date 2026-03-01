extends CharacterBody2D

# ── Movement ───────────────────────────────────────────────────────────────────
@export var max_speed: float      = 400.0
@export var acceleration: float   = 1500.0
@export var friction: float       = 1200.0
@export var boost_dr: float = 0.1
@export var boost_cd_t: float = 0.2
@export var boost_speed: float = 2000.0
@export var boost_acc: float = 10000.0
var boost_cd = true
var boost = false

# ── Health ─────────────────────────────────────────────────────────────────────
@export var max_health: float              = 3.0
@export var invincibility_duration: float  = 1.0   # seconds of invincibility after hit
@export var shake_intensity: float         = 12.0  # px offset during screen shake
@export var shake_duration: float          = 0.35  # total shake time in seconds

signal health_changed(current: float, maximum: float)

@export var shoot_cooldown: float = 0.5
var _shoot_timer: float   = 0.0
var _teeth_scene: PackedScene = preload("res://Scenes/shark_teeth.tscn")

var current_health: float = max_health
var _invincible: bool     = false
var _dead: bool           = false

@onready var animated_sprite = $AnimatedSprite2D

func _ready() -> void:
	add_to_group("player")
	current_health = max_health

# ── Movement ───────────────────────────────────────────────────────────────────
func _physics_process(delta: float) -> void:
	if _dead:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		move_and_slide()
		return

	var input_dir = Input.get_vector("left", "right", "up", "down")
	
	_shoot_timer -= delta
	if Input.is_action_just_pressed("shoot") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_shoot()
	
	if boost:
		max_speed = boost_speed
		acceleration = boost_acc
	else:
		max_speed = 400.0

	if input_dir != Vector2.ZERO:
		velocity = velocity.move_toward(input_dir * max_speed, acceleration * delta)
		animated_sprite.play("move")
		var target_angle = input_dir.angle() + (PI / 2.0)
		rotation = target_angle
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		if velocity.length() < 10:
			animated_sprite.play("idle")
		else:
			animated_sprite.play("move")

	move_and_slide()

func _shoot() -> void:
	if _shoot_timer > 0.0 or _dead: return
	_shoot_timer = shoot_cooldown
	
	var teeth = _teeth_scene.instantiate()
	get_parent().add_child(teeth)
	
	# The shark sprite points UP by default and is rotated using velocity + PI/2.
	# The actual forward physical direction vector is derived directly from rotation - PI/2.
	var forward_dir = Vector2.UP.rotated(rotation)
	
	# Spawn slightly in front of the shark
	teeth.global_position = global_position + (forward_dir * 40.0)
	teeth.fire(forward_dir)

# ── Health System ──────────────────────────────────────────────────────────────
func take_damage(amount: float, cause_shake: bool = false) -> void:
	if _invincible or _dead:
		return

	current_health = maxf(current_health - amount, 0.0)
	health_changed.emit(current_health, max_health)

	_flash_hit()
	if cause_shake:
		_screen_shake()

	if current_health <= 0.0:
		_die()
	else:
		_start_invincibility()

func _start_invincibility() -> void:
	_invincible = true
	await get_tree().create_timer(invincibility_duration).timeout
	_invincible = false
	# Restore full visibility after iframes
	animated_sprite.modulate = Color.WHITE

func _flash_hit() -> void:
	# Quick red flash to signal damage
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate", Color(1.0, 0.2, 0.2, 1.0), 0.05)
	tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.08)
	tween.tween_property(animated_sprite, "modulate", Color(1.0, 0.2, 0.2, 1.0), 0.05)
	tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.08)

func _screen_shake() -> void:
	# Find the Camera2D (direct child of this node)
	var cam: Camera2D = get_node_or_null("Camera2D")
	if cam == null:
		return

	var tween = create_tween()
	var steps  := 6
	var step_t := shake_duration / steps
	for i in steps:
		var offset := Vector2(
			randf_range(-shake_intensity, shake_intensity),
			randf_range(-shake_intensity, shake_intensity)
		)
		tween.tween_property(cam, "offset", offset, step_t)
	# Snap back to centre
	tween.tween_property(cam, "offset", Vector2.ZERO, step_t * 0.5)

func _die() -> void:
	if _dead: return
	_dead = true
	animated_sprite.play("idle")
	animated_sprite.modulate = Color(0.4, 0.4, 0.4, 0.7)
	set_physics_process(false)
	
	# Play standard death fade if FadeLayer singleton exists
	var fade = get_node_or_null("/root/FadeLayer")
	if fade:
		fade.transition()
		await fade.fade_in_halfway
	else:
		# Fallback if no FadeLayer exists
		await get_tree().create_timer(1.5).timeout
		
	get_tree().reload_current_scene()

func _input(event):
	if event.is_action_pressed("boost") and boost_cd:
		boost_cd = false
		boost = true
		await get_tree().create_timer(boost_dr).timeout
		boost = false
		acceleration = 1500.0
		await get_tree().create_timer(boost_cd_t).timeout
		boost_cd = true
