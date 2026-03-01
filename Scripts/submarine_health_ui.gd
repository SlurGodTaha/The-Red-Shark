extends Control

@onready var texture_rect: TextureRect = $TextureRect

var textures: Array[AtlasTexture] = []
var num_frames: int = 5

func _ready() -> void:
	_init_textures()
	if textures.size() > 0:
		texture_rect.texture = textures[0]

func _init_textures() -> void:
	var base_tex = preload("res://Assets/Extra/submarine health.png")
	var img = base_tex.get_image()
	var rect = img.get_used_rect()
	
	var bar_width = rect.size.x / float(num_frames)
	
	for i in range(num_frames):
		var tex = AtlasTexture.new()
		tex.atlas = base_tex
		tex.region = Rect2(rect.position.x + (i * bar_width), rect.position.y, bar_width, rect.size.y)
		textures.append(tex)

func update_health(current: float, maximum: float) -> void:
	if textures.size() == 0 or maximum <= 0: return

	var ratio = clampf(current / maximum, 0.0, 1.0)
	var max_idx = textures.size() - 1
	
	# Math: ratio 1.0 -> index 0. ratio 0.0 -> index 4.
	var idx = clampi(int(floor((1.0 - ratio) * textures.size())), 0, max_idx)
	
	# Ensure if health > 0 but ratio is tiny, it doesn't show the completely empty frame
	if idx == max_idx and ratio > 0.0:
		idx = max_idx - 1
		
	texture_rect.texture = textures[idx]
