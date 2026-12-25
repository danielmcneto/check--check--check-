extends CharacterBody2D

var player: CharacterBody2D
var health_bar: CustomHealthBar
var target_pos: Vector2
var chunk_size: float = 16.0
var board_offset: Vector2 = Vector2(-8.0, -21.0)
var is_moving: bool = false
var can_attack: bool = true
@export var total_moves: int
@export var tel: Telegraph
var moves_left: int

@export var audio : AudioStreamPlayer2D
@export var attack_timer: Timer

@export var bullet_scene: PackedScene

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	health_bar = get_tree().get_first_node_in_group("health_bar")
	target_pos = global_position
	moves_left = total_moves
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	health_bar._setup(total_moves)
	health_bar._change_values(moves_left)

func _physics_process(delta: float) -> void:
	if is_moving:
		global_position = global_position.move_toward(target_pos, 250.0 * delta)
		audio.pitch_scale = randf_range(0.8, 1.2)
		audio.play()
		if global_position.distance_to(target_pos) < 0.5:
			global_position = target_pos
			is_moving = false
			_on_move_finished()

func _on_attack_timer_timeout() -> void:
	pick_side()
	await tel.play_line(global_position, target_pos, chunk_size, 0.7)
	if can_attack:
		var scale_tween := create_tween()
		scale_tween.tween_property(self, "scale", Vector2(0.8, 1.2), 0.05)
		scale_tween.tween_property(self, "scale", Vector2(1.2, 0.8), 0.05)
		scale_tween.tween_property(self, "scale", Vector2(1, 1), 0.05)
		is_moving = true

func pick_side() -> void:
	if not player:
		return
	
	var snapped_x := snappedf(player.global_position.x - board_offset.x, chunk_size) + board_offset.x
	var snapped_y := snappedf(player.global_position.y - board_offset.y, chunk_size) + board_offset.y
	
	if global_position == Vector2(snapped_x, snapped_y):
		can_attack = false
	else:
		can_attack = true
	if randf() > 0.5:
		if snapped_x == global_position.x:
			target_pos = Vector2(global_position.x, snapped_y)
		else:
			target_pos = Vector2(snapped_x, global_position.y)
	else:
		if snapped_y == global_position.y:
			target_pos = Vector2(snapped_x, global_position.y)
		else:
			target_pos = Vector2(global_position.x, snapped_y)

func _on_move_finished() -> void:
	ScreenShake.shake(1.5, 16.0)
	shoot_pattern([0.0, 90.0, 180.0, -90.0], 40)
	moves_left -= 1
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