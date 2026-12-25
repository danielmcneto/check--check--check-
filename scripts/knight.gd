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

@export var audio: AudioStreamPlayer2D
@export var sup_audio: AudioStreamPlayer2D
@export var attack_timer: Timer
@onready var hitbox: Area2D = $Area2D # ajuste o nome se o nó tiver outro nome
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
		global_position = global_position.move_toward(target_pos, 100.0 * delta)
		if global_position.distance_to(target_pos) < 0.5:
			global_position = target_pos
			is_moving = false
			_on_move_finished()

func _on_attack_timer_timeout() -> void:
	pick_square()
	await tel.play_square(target_pos, 16, 0.7)
	if can_attack:
		# Toca o som do pulo UMA vez só
		if sup_audio:
			sup_audio.pitch_scale = randf_range(0.8, 1.2)
			sup_audio.play()

		var scale_tween := create_tween()
		scale_tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.3)
		scale_tween.tween_property(self, "scale", Vector2(0.8, 0.8), 0.2)
		scale_tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.3)

		is_moving = true

func pick_square() -> void:
	if not player:
		return

	var snapped_x := snappedf(player.global_position.x - board_offset.x, chunk_size) + board_offset.x
	var snapped_y := snappedf(player.global_position.y - board_offset.y, chunk_size) + board_offset.y

	can_attack = global_position != Vector2(snapped_x, snapped_y)
	target_pos = Vector2(snapped_x, snapped_y)

func _on_move_finished() -> void:
	ScreenShake.shake(3.0, 12.0)
	shoot_pattern([0.0, 90.0, 180.0, -90.0, 45, 135, 225, 315], 40)
	if audio:
		audio.pitch_scale = randf_range(0.8, 1.2)
		audio.play()

	# Dá dano APENAS no momento do pouso, mesmo se o player já estava parado na casa
	for body in hitbox.get_overlapping_bodies():
		if body.is_in_group("player") and body.has_method("take_damage"):
			body.take_damage()

	moves_left -= 1
	health_bar._change_values(moves_left)
	if moves_left <= 0:
		attack_timer.stop()
		queue_free()

func shoot_pattern(angles_deg: Array[float], bullet_speed: float = 110.0) -> void:
	for deg in angles_deg:
		var bullet = bullet_scene.instantiate() as Bullet
		get_tree().current_scene.add_child(bullet)
		var dir := Vector2.RIGHT.rotated(deg_to_rad(deg))
		bullet.setup(global_position, dir, bullet_speed)
