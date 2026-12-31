extends CanvasLayer

## Fades the screen between scenes so level changes do not pop.

var _fade: ColorRect
var _busy := false
var _intro_tween: Tween


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS

	_fade = ColorRect.new()
	_fade.color = Color(0.035, 0.055, 0.07, 1.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_intro_tween = create_tween()
	_intro_tween.tween_property(_fade, "color:a", 0.0, 0.45)


func is_busy() -> bool:
	return _busy


func change_scene(path: String) -> void:
	if _busy:
		return
	_busy = true
	if _intro_tween and _intro_tween.is_valid():
		_intro_tween.kill()

	var out := create_tween()
	out.tween_property(_fade, "color:a", 1.0, 0.22).set_trans(Tween.TRANS_SINE)
	await out.finished

	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame

	var fade_in := create_tween()
	fade_in.tween_property(_fade, "color:a", 0.0, 0.32).set_trans(Tween.TRANS_SINE)
	await fade_in.finished
	_busy = false
