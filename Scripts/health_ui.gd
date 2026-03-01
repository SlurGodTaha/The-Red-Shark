## health_ui.gd
## Displays 3 heart icons that reflect the player's current health.
## Connects to the player's health_changed signal automatically.

extends CanvasLayer

@onready var hearts: Array = [
	$HeartContainer/Heart1,
	$HeartContainer/Heart2,
	$HeartContainer/Heart3,
]

var tex_full: AtlasTexture
var tex_half: AtlasTexture
var tex_empty: AtlasTexture

func _ready() -> void:
	_init_textures()
	# Wait one frame so the player has finished _ready()
	call_deferred("_connect_to_player")

func _init_textures() -> void:
	var base_tex = preload("res://Assets/Extra/heart.png")
	var img = base_tex.get_image()
	var rect = img.get_used_rect()
	
	# The image contains 3 hearts horizontally: Full, Half, Empty.
	# We slice the used (non-transparent) rectangle into three equal pieces.
	var heart_width = rect.size.x / 3.0
	
	tex_full = AtlasTexture.new()
	tex_full.atlas = base_tex
	tex_full.region = Rect2(rect.position.x, rect.position.y, heart_width, rect.size.y)
	
	tex_half = AtlasTexture.new()
	tex_half.atlas = base_tex
	tex_half.region = Rect2(rect.position.x + heart_width, rect.position.y, heart_width, rect.size.y)
	
	tex_empty = AtlasTexture.new()
	tex_empty.atlas = base_tex
	tex_empty.region = Rect2(rect.position.x + heart_width * 2, rect.position.y, heart_width, rect.size.y)

func _connect_to_player() -> void:
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var player = players[0]
		if player.has_signal("health_changed"):
			player.health_changed.connect(_on_health_changed)
			# Sync immediately
			_on_health_changed(player.current_health, player.max_health)

func _on_health_changed(current: float, maximum: float) -> void:
	for i in hearts.size():
		var heart: TextureRect = hearts[i]
		
		# Each heart represents 1 unit of health.
		if current >= (i + 1):
			heart.texture = tex_full
		elif current > i:
			heart.texture = tex_half
		else:
			heart.texture = tex_empty
