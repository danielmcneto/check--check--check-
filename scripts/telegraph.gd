extends ColorRect
class_name Telegraph


func _ready() -> void:
	visible = false
	top_level = true
	z_index = -1

# Use na Torre / Bispo / Rainha (faixa reta ligando start até dest)
func play_line(start: Vector2, dest: Vector2, width: float, duration: float) -> void:
	var half := width * 0.5
	var min_x := minf(start.x, dest.x) - half
	var min_y := minf(start.y, dest.y) - half
	var max_x := maxf(start.x, dest.x) + half
	var max_y := maxf(start.y, dest.y) + half
	
	global_position = Vector2(min_x, min_y)
	size = Vector2(max_x - min_x, max_y - min_y)
	await _animate_flash(duration)

# Use no Cavalo (quadrado marcando onde ele vai pousar)
func play_square(center: Vector2, box_size: float, duration: float) -> void:
	var half := box_size * 0.5
	global_position = center - Vector2(half, half)
	size = Vector2(box_size, box_size)
	await _animate_flash(duration)

# Animação juicy reutilizada pelos dois modos
func _animate_flash(duration: float) -> void:
	visible = true
	modulate = Color(1.0, 0.15, 0.15, 0.15)
	
	var tween := create_tween()
	# Sobe o vermelho (65% do tempo)
	tween.tween_property(self, "modulate", Color(1.0, 0.15, 0.15, 0.65), duration * 0.65)
	# Pisca branco -> vermelho -> branco no final (35% do tempo)
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.9), duration * 0.12)
	tween.tween_property(self, "modulate", Color(1.0, 0.05, 0.05, 0.85), duration * 0.12)
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), duration * 0.11)
	
	await tween.finished
	visible = false