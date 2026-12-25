extends Node2D

@export var bosses: Array[PackedScene]
@export var spawn_positions: Array[Vector2] # ajuste no Inspector

var index: int = 0
var current_piece: Node2D = null

func _ready() -> void:
	spawn_boss()

func _process(delta: float) -> void:
	if current_piece == null:
		index += 1
		if index < bosses.size():
			spawn_boss()

func spawn_boss() -> void:
	current_piece = bosses[index].instantiate() as Node2D
	add_child(current_piece)
	var rgn_spawn = randi_range(0, 3)
	current_piece.global_position = spawn_positions[rgn_spawn]
