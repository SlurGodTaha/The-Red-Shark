extends Label

func _ready() -> void:
	modulate.a = 0
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.5)
	tween.tween_interval(3.0)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
