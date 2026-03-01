## submarine_base.gd
## Base AI for submarine enemies.
## Wanders randomly until player enters detection radius, then chases and fires missiles.

extends CharacterBody2D

# ── Tuneable exports ───────────────────────────────────────────────────────────
@export var move_speed: float           = 100.0  # px/s while chasing
@export var rotation_speed: float       = 2.0    # rad/s smooth rotation
@export var detection_radius: float     = 600.0  # px before activating
@export var fire_cooldown: float        = 2.5    # seconds between shots
@export var missile_scene: PackedScene  = null   # set in subclass _ready()

@export var wander_speed: float         = 40.0   # px/s while idling
@export var wander_radius: float        = 300.0  # px from spawn
@export var wander_change_time: float   = 3.0    # seconds before picking new target

# ── Internal ───────────────────────────────────────────────────────────────────
enum State { IDLE, CHASE }
var _state: State = State.IDLE

var _player: Node2D    = null
var _fire_timer: float = 0.0

var _spawn_pos: Vector2
var _wander_target: Vector2
var _wander_timer: float = 0.0

@export var max_health: float = 0.0
var current_health: float = 0.0
var health_ui: Control = null
var health_ui_scene: PackedScene = preload("res://Scenes/submarine_health_ui.tscn")


# ── Lifecycle ──────────────────────────────────────────────────────────────────
func _ready() -> void:
	add_to_group("submarines")
	_spawn_pos = global_position
	_pick_new_wander_target()
	
	if max_health > 0:
		current_health = max_health
		health_ui = health_ui_scene.instantiate()
		add_child(health_ui)
		health_ui.position = Vector2(0, -60) # Position above the submarine
		health_ui.update_health(current_health, max_health)


func _physics_process(delta: float) -> void:
	_find_player()

	match _state:
		State.IDLE:
			_do_wander(delta)
		State.CHASE:
			_do_chase(delta)
			_fire_timer -= delta
			if _fire_timer <= 0.0:
				_try_fire()
				_fire_timer = fire_cooldown

	move_and_slide()

	# Instant-kill on direct body collision with the player
	for i in get_slide_collision_count():
		var col = get_slide_collision(i)
		var collider = col.get_collider()
		if collider != null and collider.is_in_group("player"):
			if collider.has_method("take_damage"):
				collider.take_damage(999.0, true)   # instant death

func take_damage(amount: float) -> void:
	if max_health <= 0: return # Invincible if health not configured
	
	current_health = maxf(current_health - amount, 0.0)
	if health_ui:
		health_ui.update_health(current_health, max_health)
		
	if current_health <= 0:
		var level_manager = get_tree().get_first_node_in_group("level_manager")
		level_manager.enemy_killed()
		queue_free()

# ── State logic ────────────────────────────────────────────────────────────────
func _find_player() -> void:
	if not is_instance_valid(_player):
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			_player = players[0]

	if is_instance_valid(_player):
		var dist = global_position.distance_to(_player.global_position)
		_state = State.CHASE if dist <= detection_radius else State.IDLE
	else:
		_state = State.IDLE

func _pick_new_wander_target() -> void:
	var random_angle = randf_range(0, TAU)
	var random_dist = randf_range(0, wander_radius)
	var offset = Vector2(cos(random_angle), sin(random_angle)) * random_dist
	_wander_target = _spawn_pos + offset

func _do_wander(delta: float) -> void:
	_wander_timer -= delta
	if _wander_timer <= 0.0:
		_pick_new_wander_target()
		_wander_timer = wander_change_time

	var to_target = (_wander_target - global_position)
	if to_target.length() > 10.0:
		var target_angle = to_target.angle()
		rotation = lerp_angle(rotation, target_angle, rotation_speed * delta)
		
		var forward = Vector2(cos(rotation), sin(rotation))
		velocity = velocity.move_toward(forward * wander_speed, move_speed * 4 * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, move_speed * 4 * delta)

func _do_chase(delta: float) -> void:
	if not is_instance_valid(_player):
		return

	var to_player    = (_player.global_position - global_position)
	var target_angle = to_player.angle()

	# Smooth rotation toward player
	rotation = lerp_angle(rotation, target_angle, rotation_speed * delta)

	# Move forward along facing direction
	var forward = Vector2(cos(rotation), sin(rotation))
	velocity = velocity.move_toward(forward * move_speed, move_speed * 4 * delta)

# ── Attack ─────────────────────────────────────────────────────────────────────
func _try_fire() -> void:
	if missile_scene == null or not is_instance_valid(_player):
		return

	var missile = missile_scene.instantiate()
	get_tree().current_scene.add_child(missile)

	# Fire from MissileSpawn marker if present, otherwise from sub centre
	var spawn_node = get_node_or_null("MissileSpawn")
	missile.global_position = spawn_node.global_position if spawn_node else global_position

	# Aim at player's position at time of firing
	var dir = (_player.global_position - missile.global_position)
	missile.set_direction(dir)
