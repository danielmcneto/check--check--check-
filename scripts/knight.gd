extends CharacterBody2D

var player: CharacterBody2D
var health_bar: CustomHealthBar
var target_pos: Vector2
var chunk_size: float = 16.0
var board_offset: Vector2 = Vector2(-8.0, -21.0)
var is_moving: bool = false
var can_attack: bool = true
var can_hit_player = false
@export var total_moves: int
@export var tel: Telegraph
var moves_left: int

@export var audio : AudioStreamPlayer2D
@export var sup_audio : AudioStreamPlayer2D
@export var attack_timer: Timer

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
		sup_audio.pitch_scale = randf_range(0.8, 1.2)
		sup_audio.play()
		global_position = global_position.move_toward(target_pos, 100.0 * delta)
		if global_position.distance_to(target_pos) < 0.5:
			global_position = target_pos
			is_moving = false
			_on_move_finished()

func _on_attack_timer_timeout() -> void:
	pick_square()
	await tel.play_square(target_pos, 16, 0.7)
	if can_attack:
		var scale_tween := create_tween()
		can_hit_player = false
		scale_tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.3)
		scale_tween.tween_property(self, "scale", Vector2(0.8, 0.8), 0.2)
		#scale_tween.tween_property(self, "scale", Vector2(1.2, 0.8), 0.05)
		can_hit_player = true
		scale_tween.tween_property(self, "scale", Vector2(1, 1), 0.3)
		
		
		is_moving = true

func pick_square() -> void:
	if not player:
		return
	
	var snapped_x := snappedf(player.global_position.x - board_offset.x, chunk_size) + board_offset.x
	var snapped_y := snappedf(player.global_position.y - board_offset.y, chunk_size) + board_offset.y
	
	if global_position == Vector2(snapped_x, snapped_y):
		can_attack = false
	else:
		can_attack = true
	
	target_pos = Vector2(snapped_x, snapped_y)

func _on_move_finished() -> void:
	ScreenShake.shake(3.0, 12.0)
	audio.pitch_scale = randf_range(0.8, 1.2)
	audio.play()
	moves_left -= 1
	health_bar._change_values(moves_left)
	if moves_left <= 0:
		attack_timer.stop()
		queue_free()
