extends MarginContainer

@onready var _score: Label = $TopRow/Score
@onready var _level_label: Label = $TopRow/LevelLabel
@onready var _hearts: Array[TextureRect] = [
	$TopRow/Hearts/L1,
	$TopRow/Hearts/L2,
	$TopRow/Hearts/L3,
]

var _life_initialized := false
var _score_initialized := false
var _last_life := 3


func _ready() -> void:
	_level_label.text = "Level %d / %d" % [GameState.current_level, GameState.num_levels]


func update_life(value: int) -> void:
	if not _life_initialized:
		_life_initialized = true
		_last_life = value
		for i in _hearts.size():
			_hearts[i].visible = value > i
			_hearts[i].modulate = Color.WHITE
			_hearts[i].scale = Vector2.ONE
		return

	for i in _hearts.size():
		var heart := _hearts[i]
		var should_show := value > i
		if should_show and not heart.visible:
			heart.visible = true
			heart.modulate = Color(1.0, 1.0, 1.0, 0.0)
			heart.pivot_offset = heart.size * 0.5
			heart.scale = Vector2(0.55, 0.55)
			var show_tween := heart.create_tween().set_parallel(true)
			show_tween.tween_property(heart, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			show_tween.tween_property(heart, "modulate:a", 1.0, 0.16)
		elif not should_show and heart.visible and _last_life > value:
			heart.pivot_offset = heart.size * 0.5
			var hide_tween := heart.create_tween().set_parallel(true)
			hide_tween.tween_property(heart, "scale", Vector2(1.55, 1.55), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			hide_tween.tween_property(heart, "modulate", Color(1.0, 0.45, 0.45, 0.0), 0.2)
			hide_tween.chain().tween_callback(_finish_heart_hide.bind(i, heart))
	_last_life = value


func _finish_heart_hide(index: int, heart: TextureRect) -> void:
	if is_instance_valid(heart) and _last_life <= index:
		heart.visible = false


func update_score(value: int) -> void:
	_score.text = str(value)
	if not _score_initialized:
		_score_initialized = true
		return
	_score.pivot_offset = _score.size * 0.5
	_score.scale = Vector2(1.32, 1.32)
	var tween := _score.create_tween()
	tween.tween_property(_score, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
