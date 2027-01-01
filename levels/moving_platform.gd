extends AnimatableBody2D

@export var offset = Vector2(320, 0)
@export var duration = 10.0

func _ready():
	var start: Vector2 = position
	var target: Vector2 = start + offset
	var tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_loops().set_parallel(false)
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "position", target, duration / 2.0).from_current()
	tween.tween_property(self, "position", start, duration / 2.0)
