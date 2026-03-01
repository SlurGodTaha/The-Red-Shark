extends CanvasLayer

func _ready() -> void:
	$ColorRect.hide()
	process_mode = Node.PROCESS_MODE_ALWAYS # keep processing while game is paused
	
	$ColorRect/VBoxContainer/ResumeButton.pressed.connect(_on_resume)
	$ColorRect/VBoxContainer/QuitButton.pressed.connect(_on_quit)

func _input(event: InputEvent) -> void:
	# Accept Escape key directly, or standard ui_cancel / custom pause bindings
	if (event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed) \
	or event.is_action_pressed("ui_cancel") \
	or event.is_action_pressed("pause") \
	or (InputMap.has_action("pause_game") and event.is_action_pressed("pause_game")):
		if not get_tree().paused:
			_pause_game()
		else:
			_resume_game()

func _pause_game() -> void:
	get_tree().paused = true
	$ColorRect.show()

func _resume_game() -> void:
	get_tree().paused = false
	$ColorRect.hide()

func _on_resume() -> void:
	_resume_game()

func _on_quit() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
