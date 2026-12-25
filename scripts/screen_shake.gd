extends Node

var shake_strength: float = 0.0
var shake_decay: float = 12.0

func shake(strength: float = 3.0, decay: float = 12.0) -> void:
	# Keeps the stronger shake if two happen at once
	shake_strength = maxf(shake_strength, strength)
	shake_decay = decay

func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if not cam:
		return

	if shake_strength > 0.05:
		shake_strength = lerpf(shake_strength, 0.0, shake_decay * delta)
		cam.offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
	else:
		shake_strength = 0.0
		cam.offset = Vector2.ZERO