extends CharacterBody2D

const TILE_SIZE := 8
const MOVE_TIME := 0.15
var is_moving := false

var is_dash_active = false

@export var audio : AudioStreamPlayer2D

@export var rayUp : RayCast2D
@export var rayDown : RayCast2D
@export var rayLeft : RayCast2D
@export var rayRight : RayCast2D

@export var resetScreen : ColorRect

var health = 1

var can_move = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	resetScreen.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if health <= 0:
		if Input.is_action_just_pressed("reset"):
			SceneTrans.change_scene("res://scenes/board.tscn")

	if is_moving or not can_move:
		return
	
	if Input.is_action_just_pressed("dash"):
		is_dash_active = true
	
	var direction := Vector2.ZERO

	if Input.is_action_just_pressed("move_up") and not rayUp.is_colliding():
		direction = Vector2.UP
	elif Input.is_action_just_pressed("move_down") and not rayDown.is_colliding():
		direction = Vector2.DOWN
	elif Input.is_action_just_pressed("move_left") and not rayLeft.is_colliding():
		direction = Vector2.LEFT
	elif Input.is_action_just_pressed("move_right") and not rayRight.is_colliding():
		direction = Vector2.RIGHT
	
	if direction != Vector2.ZERO:
		move(direction)
		audio.pitch_scale = randf_range(0.8, 1.2)
		audio.play()

func move(direction : Vector2):
	is_moving = true
	var target_pos := position + direction * TILE_SIZE
	if is_dash_active:
		target_pos = position + direction * TILE_SIZE * 2

	var tween := create_tween()
	tween.tween_property(self, "position", target_pos, MOVE_TIME)
	var scale_tween := create_tween()
	scale_tween.tween_property(self, "scale", Vector2(0.8, 1.2), 0.05)
	scale_tween.tween_property(self, "scale", Vector2(1.2, 0.8), 0.05)
	scale_tween.tween_property(self, "scale", Vector2(1, 1), 0.05)
	await tween.finished

	is_moving = false
	is_dash_active = false

func take_damage():
	health -= 1
	if health <= 0:
		can_move = false
	resetScreen.visible = true
