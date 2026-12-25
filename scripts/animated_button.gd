extends TextureButton

class_name AnimatedButton

const REST_SCALE := Vector2.ONE
const HOVER_SCALE := Vector2(1.1, 1.1)
const SQUASH_SCALE := Vector2(1.15, 0.9)

const  HOVER_TIME := 0.2
const  SQUASH_TIME := 0.2
var _tween: Tween = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	offset_transform_enabled = true
	mouse_entered.connect(_on_animated_button_mouse_entered)
	mouse_exited.connect(_on_animated_button_mouse_exited)
	button_down.connect(_on_animated_button_down)

func _on_animated_button_mouse_entered():
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, ^"offset_transform_scale", HOVER_SCALE, HOVER_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

func _on_animated_button_mouse_exited():
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, ^"offset_transform_scale", REST_SCALE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

func _on_animated_button_down():
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, ^"offset_transform_scale", SQUASH_SCALE, SQUASH_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	_tween.tween_property(self, ^"offset_transform_scale", HOVER_SCALE, HOVER_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
