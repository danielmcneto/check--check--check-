class_name Bishop
extends CharacterBody2D

var health_bar: CustomHealthBar

@export var telegraph: Telegraph
@export var attack_timer: Timer
@export var chunk_size: float = 16.0
@export var max_moves: int = 8
@export var telegraph_time: float = 0.7

# Limites do centro das 4x4 casas do boss (0..3)
# Como a Torre começa em (-8, -21), ajuste se ela estiver no canto ou no meio!
@export var min_cell: Vector2i = Vector2i(0, 0)
@export var max_cell: Vector2i = Vector2i(3, 3)

@export var bullet_scene: PackedScene
@export var audio : AudioStreamPlayer2D

var player: CharacterBody2D
var board_offset: Vector2
var current_cell: Vector2i = Vector2i(0, 0) # célula inicial no 4x4
var target_pos: Vector2
var is_moving: bool = false
var moves_left: int

const DIAGONALS: Array[Vector2i] = [
	Vector2i(1, 1),
	Vector2i(1, -1),
	Vector2i(-1, 1),
	Vector2i(-1, -1),
]

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	health_bar = get_tree().get_first_node_in_group("health_bar")
	board_offset = Vector2(-8.0, -21.0)
	target_pos = global_position
	moves_left = max_moves
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	health_bar._setup(max_moves)
	health_bar._change_values(moves_left)

func _physics_process(delta: float) -> void:
	if is_moving:
		audio.pitch_scale = randf_range(0.8, 1.2)
		audio.play()
		global_position = global_position.move_toward(target_pos, 260.0 * delta)
		if global_position.distance_to(target_pos) < 0.5:
			global_position = target_pos
			is_moving = false
			_on_move_finished()

func _on_attack_timer_timeout() -> void:
	if is_moving:
		return
	if not _pick_diagonal_target():
		return
	await telegraph.play_diagonal_tiles(global_position, target_pos, chunk_size, telegraph_time)
	is_moving = true

func _pick_diagonal_target() -> bool:
	var valid_cells: Array[Vector2i] = []

	for dir in DIAGONALS:
		for step in range(1, 4): # 1, 2 ou 3 casas na diagonal
			var candidate := current_cell + dir * step
			if (
				candidate.x >= min_cell.x and candidate.x <= max_cell.x
				and candidate.y >= min_cell.y and candidate.y <= max_cell.y
			):
				valid_cells.append(candidate)

	if valid_cells.is_empty():
		return false

	# Escolhe a casa diagonal mais próxima do player (mantém pressão!)
	var best_cell := valid_cells[0]
	var best_dist := INF
	for cell in valid_cells:
		var world_pos := _cell_to_world(cell)
		var d := world_pos.distance_to(player.global_position) if player else 0.0
		if d < best_dist:
			best_dist = d
			best_cell = cell

	current_cell = best_cell
	target_pos = _cell_to_world(best_cell)
	return true

func _cell_to_world(cell: Vector2i) -> Vector2:
	return board_offset + Vector2(cell) * chunk_size

func _on_move_finished() -> void:
	ScreenShake.shake(1.5, 16.0)
	moves_left -= 1
	shoot_pattern([45, 135, 225, 315], 20)
	health_bar._change_values(moves_left)
	if moves_left <= 0:
		attack_timer.stop()
		queue_free()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and is_moving:
		body.take_damage()

func shoot_pattern(angles_deg: Array[float], bullet_speed: float = 110.0) -> void:
	for deg in angles_deg:
		var bullet = bullet_scene.instantiate() as Bullet
		get_tree().current_scene.add_child(bullet)
		var dir := Vector2.RIGHT.rotated(deg_to_rad(deg))
		bullet.setup(global_position, dir, bullet_speed)