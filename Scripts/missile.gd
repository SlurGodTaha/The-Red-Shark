## missile.gd
## Generic missile projectile for both submarine types.
## Travels in a straight line toward the player's position at fire time.
## Deals damage on contact and self-destructs.

extends Area2D

# ── Exports ────────────────────────────────────────────────────────────────────
@export var speed: float    = 350.0   # pixels per second
@export var damage: float   = 1.0     # how much health this removes
@export var lifetime: float = 4.0     # seconds before auto-destroy

# ── Internal ───────────────────────────────────────────────────────────────────
var _direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# Auto-destroy after lifetime
	var timer := get_tree().create_timer(lifetime)
	timer.timeout.connect(queue_free)

## Called by the submarine after instancing, sets travel direction.
func set_direction(dir: Vector2) -> void:
	_direction = dir.normalized()
	# Rotate sprite to face travel direction
	rotation = _direction.angle()

func _process(delta: float) -> void:
	position += _direction * speed * delta

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(damage, true)
		queue_free()
	elif body is TileMap or body is TileMapLayer or body is StaticBody2D or body.get_class() == "TileMapLayer":
		queue_free()
