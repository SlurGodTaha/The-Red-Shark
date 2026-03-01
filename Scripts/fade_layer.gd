extends CanvasLayer

signal fade_in_halfway
signal fade_out_finished

@onready var animation_player = $AnimationPlayer

func _ready():
	hide()

func transition():
	show()
	if has_meta("halfway_emitted"):
		remove_meta("halfway_emitted")
	animation_player.play("new_animation")
	
func _on_animation_player_animation_finished(anim_name):
	if anim_name == "new_animation":
		hide()
		emit_signal("fade_out_finished")
		if has_meta("halfway_emitted"):
			remove_meta("halfway_emitted")

# We can use the animation player's step to trigger a halfway signal if needed
func _process(_delta):
	if animation_player.is_playing() and animation_player.current_animation == "new_animation":
		if animation_player.current_animation_position >= 1.0 and not has_meta("halfway_emitted"):
			set_meta("halfway_emitted", true)
			emit_signal("fade_in_halfway")
