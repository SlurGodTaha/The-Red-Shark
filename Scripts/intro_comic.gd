extends Control

var current_page = 0
var max_pages = 5
var images = [
	preload("res://IntroComics/1.png"),
	preload("res://IntroComics/2.png"),
	preload("res://IntroComics/3.png"),
	preload("res://IntroComics/4.png"),
	preload("res://IntroComics/5.png")
]

@onready var texture_rect = $TextureRect
@onready var fade_layer = get_node("/root/FadeLayer")

func _ready():
	update_page()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo(): return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		next_page()
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_RIGHT:
			next_page()
		elif event.keycode == KEY_LEFT:
			previous_page()

var is_transitioning = false

func next_page():
	if is_transitioning:
		return
		
	if current_page < max_pages - 1:
		is_transitioning = true
		if fade_layer:
			fade_layer.transition()
			await fade_layer.fade_in_halfway
		current_page += 1
		update_page()
		is_transitioning = false
	else:
		is_transitioning = true
		if fade_layer:
			fade_layer.transition()
			await fade_layer.fade_in_halfway
		get_tree().change_scene_to_file("res://Levels/level_1.tscn")

func previous_page():
	if is_transitioning:
		return
		
	if current_page > 0:
		is_transitioning = true
		if fade_layer:
			fade_layer.transition()
			await fade_layer.fade_in_halfway
		current_page -= 1
		update_page()
		is_transitioning = false

func update_page():
	texture_rect.texture = images[current_page]
