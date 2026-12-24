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

# Spawns crisp 32x32 squares along the diagonal from start -> dest
func play_diagonal_tiles(start: Vector2, dest: Vector2, tile_size: float, duration: float) -> void:
	var delta := dest - start
	var steps := int(round(maxf(absf(delta.x), absf(delta.y)) / tile_size))
	if steps <= 0:
		await get_tree().create_timer(duration).timeout
		return

	var step_vec := delta / float(steps)
	var half := Vector2(tile_size * 0.5, tile_size * 0.5)
	var squares: Array[ColorRect] = []

	# Spawn 1-3 squares along the path (skips step 0, where the Bishop already stands)
	for i in range(1, steps + 1):
		var center := start + step_vec * float(i)
		var rect := ColorRect.new()
		rect.top_level = true
		rect.z_index = -1
		rect.size = Vector2(tile_size, tile_size)
		rect.global_position = center - half
		rect.color = Color.WHITE
		rect.modulate = Color(1.0, 0.15, 0.15, 0.0)
		get_parent().add_child(rect)
		squares.append(rect)

	# Pop each square in sequentially along the diagonal, then flash all together
	var pop_step := (duration * 0.4) / float(squares.size())
	var tween := create_tween()

	for rect in squares:
		tween.tween_property(rect, "modulate", Color(1.0, 0.15, 0.15, 0.65), pop_step)

	# Final juicy white/red flash on all squares at once
	var flash_time := duration * 0.6
	tween.tween_callback(func():
		for rect in squares:
			rect.modulate = Color(1.0, 1.0, 1.0, 0.9)
	)
	tween.tween_interval(flash_time * 0.35)
	tween.tween_callback(func():
		for rect in squares:
			rect.modulate = Color(1.0, 0.05, 0.05, 0.85)
	)
	tween.tween_interval(flash_time * 0.35)
	tween.tween_callback(func():
		for rect in squares:
			rect.modulate = Color(1.0, 1.0, 1.0, 1.0)
	)

	tween.tween_interval(flash_time * 0.3)

	await tween.finished

	for rect in squares:
		rect.queue_free()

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