## enemy_base.gd
## NPC base — peaceful random wandering. No chasing, no killing.
## Each NPC drifts around its spawn point and auto-respawns there if it strays too far.

extends CharacterBody2D

# ── Tuneable exports ───────────────────────────────────────────────────────────
@export var wander_speed: float       = 60.0   # px/s while wandering
@export var wander_radius: float      = 300.0  # px — max drift from spawn point
@export var wander_change_time: float = 2.5    # seconds between new wander targets
@export var respawn_delay: float      = 5.0    # seconds out-of-bounds before respawning

# ── Internal state ─────────────────────────────────────────────────────────────
var _sprite: AnimatedSprite2D
var _wander_target: Vector2 = Vector2.ZERO
var _spawn_point:   Vector2 = Vector2.ZERO
var _wander_timer:  float   = 0.0
var _out_timer:     float   = 0.0   # how long we've been outside wander_radius

# ── Lifecycle ──────────────────────────────────────────────────────────────────
func _ready() -> void:
	_sprite        = $AnimatedSprite2D
	_spawn_point   = global_position
	_wander_target = _random_wander_point()
	_sprite.play("idle")
	add_to_group("npcs")

func _physics_process(delta: float) -> void:
	_do_wander(delta)
	_check_respawn(delta)
	move_and_slide()
	_flip_sprite()

# ── Wander logic ───────────────────────────────────────────────────────────────
func _do_wander(delta: float) -> void:
	_wander_timer -= delta
	if _wander_timer <= 0.0:
		_wander_target = _random_wander_point()
		_wander_timer  = wander_change_time + randf_range(-0.5, 0.5)

	var dir = (_wander_target - global_position)
	if dir.length() < 8.0:
		velocity = velocity.move_toward(Vector2.ZERO, wander_speed * 4 * delta)
		_sprite.play("idle")
		_wander_timer = minf(_wander_timer, 0.4)
	else:
		velocity = velocity.move_toward(dir.normalized() * wander_speed, wander_speed * 5 * delta)
		_sprite.play("walk")

# ── Respawn if too far from spawn ──────────────────────────────────────────────
func _check_respawn(delta: float) -> void:
	var dist_from_spawn = global_position.distance_to(_spawn_point)
	if dist_from_spawn > wander_radius * 1.5:
		_out_timer += delta
		if _out_timer >= respawn_delay:
			_respawn()
	else:
		_out_timer = 0.0

func _respawn() -> void:
	global_position = _spawn_point
	velocity        = Vector2.ZERO
	_wander_target  = _random_wander_point()
	_wander_timer   = 0.0
	_out_timer      = 0.0

# ── Helpers ────────────────────────────────────────────────────────────────────
func _random_wander_point() -> Vector2:
	var angle = randf_range(0.0, TAU)
	var dist  = randf_range(30.0, wander_radius)
	return _spawn_point + Vector2(cos(angle), sin(angle)) * dist

func _flip_sprite() -> void:
	if velocity.x < -5.0:
		_sprite.flip_h = true
	elif velocity.x > 5.0:
		_sprite.flip_h = false
