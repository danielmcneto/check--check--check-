extends ProgressBar
class_name CustomHealthBar
#do jwoadj oajdo awd jawod joawdj oa aw
var change_value_tween: Tween
var opcatity_tween: Tween

func _setup(max_val: float):
	modulate.a = 0.0
	value = max_val
	max_value = max_val
	$ProgressBar.value = max_val
	$ProgressBar.max_value = max_val

func _change_values(new_value: float):
	_change_opacity(1.0)
	#await opcatity_tween.finished

	value = new_value

	if change_value_tween:
		change_value_tween.kill()
	change_value_tween = create_tween()
	change_value_tween.finished.connect($ResetVisible.start)
	change_value_tween.tween_property($ProgressBar, "value", new_value, 0.35).set_trans(Tween.TRANS_SINE)

func _change_opacity(new_amount: float):
	if opcatity_tween:
		opcatity_tween.kill()
	opcatity_tween = create_tween()
	opcatity_tween.tween_property(self, "modulate:a", new_amount, 0.12).set_trans(Tween.TRANS_SINE)

func _on_reset_visible_timeout() -> void:
	_change_opacity(1.0)
