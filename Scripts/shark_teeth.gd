extends Area2D

@export var speed: float = 800.0
@export var damage: float = 1.0

var _direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	# Keep the teeth visually upright or oriented based on the shark's rotation.
	# It usually makes sense for it to just point "up" local to its travel path.
	look_at(global_position + _direction)

func fire(dir: Vector2) -> void:
	_direction = dir.normalized()
	rotation = _direction.angle() + PI/2

func _physics_process(delta: float) -> void:
	position += _direction * speed * delta

func _on_body_entered(body: Node) -> void:
	# Ignore the player to avoid blowing up in our own face
	if body.is_in_group("player"):
		return
		
	# Check if the object we hit can take damage (e.g., small submarine)
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
	# Hit a wall
	elif body is TileMap or body is StaticBody2D or body.get_class() == "TileMapLayer":
		queue_free()

func _on_screen_exited() -> void:
	queue_free()
