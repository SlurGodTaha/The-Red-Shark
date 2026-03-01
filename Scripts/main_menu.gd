extends Control

@onready var fade_layer = get_node("/root/FadeLayer")

func _ready():
	$StartButton.grab_focus()

func _on_start_button_pressed():
	if fade_layer:
		fade_layer.transition()
		await fade_layer.fade_in_halfway
	get_tree().change_scene_to_file("res://Scenes/intro_comic.tscn")

func _on_exit_button_pressed():
	get_tree().quit()
