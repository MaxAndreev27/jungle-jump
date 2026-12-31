extends Control

const HERO_IDLE_FRAMES := [7, 8, 9, 10]
const BASE_VIEW := Vector2(640.0, 360.0)

@onready var _title: Label = $Title
@onready var _message: Label = $Message
@onready var _foreground: TextureRect = $Foreground
@onready var _background: TextureRect = $Background
@onready var _ledge: Sprite2D = $Ledge
@onready var _leaves: CPUParticles2D = $Leaves
@onready var _fireflies: CPUParticles2D = $Fireflies
@onready var _hero: Node2D = $Hero
@onready var _hero_sprite: Sprite2D = $Hero/Sprite

var _background_mat: ShaderMaterial
var _foreground_mat: ShaderMaterial
var _title_home := Vector2.ZERO
var _hero_home := Vector2.ZERO
var _intro_done := false
var _time := 0.0
var _mouse_shift := 0.0
var _hero_timer := 0.0
var _hero_frame_index := 0


func _ready() -> void:
	_background_mat = _background.material as ShaderMaterial
	_foreground_mat = _foreground.material as ShaderMaterial
	_layout_viewport()
	get_viewport().size_changed.connect(_layout_viewport)

	_title.position = _title_home + Vector2(0.0, -14.0)
	_title.modulate.a = 0.0
	_message.modulate.a = 0.0

	var intro := create_tween().set_parallel(true)
	intro.tween_property(_title, "position", _title_home, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	intro.tween_property(_title, "modulate:a", 1.0, 0.35)
	intro.tween_property(_message, "modulate:a", 1.0, 0.4).set_delay(0.45)
	intro.finished.connect(_on_intro_finished)


func _layout_viewport() -> void:
	var view_size := get_viewport_rect().size
	if _background_mat:
		_background_mat.set_shader_parameter("view_size", view_size)
		_background_mat.set_shader_parameter("tex_size", BASE_VIEW)
	if _foreground_mat:
		_foreground_mat.set_shader_parameter("view_size", view_size)
		_foreground_mat.set_shader_parameter("tex_size", BASE_VIEW)

	var stage_start := Vector2(
		floor((view_size.x - BASE_VIEW.x) * 0.5),
		floor((view_size.y - BASE_VIEW.y) * 0.5)
	)
	_ledge.position = stage_start + Vector2(112.0, 316.0)
	_hero_home = stage_start + Vector2(112.0, 276.0)
	_hero.position.x = _hero_home.x
	if not _intro_done:
		_hero.position.y = _hero_home.y

	_title.offset_top = stage_start.y + 56.0
	_title.offset_bottom = stage_start.y + 116.0
	_title_home = Vector2(0.0, stage_start.y + 56.0)
	if _intro_done:
		_title.position = _title_home
	_message.offset_top = stage_start.y + 312.0 - view_size.y
	_message.offset_bottom = stage_start.y + 338.0 - view_size.y

	var center := view_size * 0.5
	var extent := Vector2(view_size.x * 0.5 + 10.0, view_size.y * 0.5 + 10.0)
	_leaves.position = center
	_leaves.emission_rect_extents = extent
	_fireflies.position = center
	_fireflies.emission_rect_extents = extent


func _on_intro_finished() -> void:
	_intro_done = true
	var pulse := create_tween().set_loops()
	pulse.tween_property(_message, "modulate:a", 0.62, 0.8).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(_message, "modulate:a", 1.0, 0.8).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	_time += delta

	var view_width := maxf(get_viewport_rect().size.x, 1.0)
	var mouse_ratio := clampf((get_viewport().get_mouse_position().x - view_width * 0.5) / view_width, -0.5, 0.5)
	_mouse_shift = lerpf(_mouse_shift, mouse_ratio * 12.0, 1.0 - exp(-delta * 3.0))
	if _foreground_mat:
		_foreground_mat.set_shader_parameter("mouse_shift", _mouse_shift)

	if _intro_done:
		_title.position.y = _title_home.y + sin(_time * 1.5) * 1.8
	_hero.position.y = _hero_home.y + sin(_time * 2.2) * 1.0

	_hero_timer += delta
	if _hero_timer >= 0.15:
		_hero_timer = 0.0
		_hero_frame_index = (_hero_frame_index + 1) % HERO_IDLE_FRAMES.size()
		_hero_sprite.frame = HERO_IDLE_FRAMES[_hero_frame_index]


func _unhandled_input(event: InputEvent) -> void:
	if not (event.is_action_pressed("ui_select") or event.is_action_pressed("jump")):
		return
	if Transition.is_busy():
		return
	get_viewport().set_input_as_handled()
	GameState.next_level()
