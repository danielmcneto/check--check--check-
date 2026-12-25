extends Area2D
class_name Bullet

@export var speed: float = 110.0
var direction: Vector2 = Vector2.RIGHT

func setup(start_pos: Vector2, dir: Vector2, bullet_speed: float = 110.0) -> void:
	global_position = start_pos
	direction = dir.normalized()
	speed = bullet_speed
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage()
		ScreenShake.shake(4.0, 12.0)
		queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()