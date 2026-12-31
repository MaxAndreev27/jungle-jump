extends Area2D

const SPRITE_FX_SHADER := preload("res://shaders/sprite_fx.gdshader")
const GLOW_TEXTURE := preload("res://assets/fx/glow_pixel.png")
const LIGHT_TEXTURE := preload("res://assets/fx/light_soft.png")

var _material: ShaderMaterial
var _light: PointLight2D
var _glow: Sprite2D
var _time := 0.0
var _opened := false


func _ready() -> void:
	_material = ShaderMaterial.new()
	_material.shader = SPRITE_FX_SHADER
	_material.set_shader_parameter("shimmer", 0.35)
	_material.set_shader_parameter("shimmer_speed", 1.6)
	_material.set_shader_parameter("shimmer_scale", 2.0)
	$Sprite2D.material = _material

	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow = Sprite2D.new()
	_glow.texture = GLOW_TEXTURE
	_glow.material = additive
	_glow.modulate = Color(1.0, 0.82, 0.52, 0.42)
	_glow.position = Vector2(0.0, -4.0)
	_glow.scale = Vector2(2.4, 2.6)
	_glow.z_index = -1
	_glow.show_behind_parent = true
	add_child(_glow)

	_light = PointLight2D.new()
	_light.texture = LIGHT_TEXTURE
	_light.color = Color(1.0, 0.82, 0.58)
	_light.energy = 0.75
	_light.texture_scale = 0.72
	_light.position = Vector2(0.0, -6.0)
	_light.blend_mode = Light2D.BLEND_MODE_ADD
	add_child(_light)


func _process(delta: float) -> void:
	if _opened:
		return
	_time += delta
	var pulse := sin(_time * 2.2) * 0.5 + 0.5
	if _glow:
		_glow.modulate.a = 0.34 + pulse * 0.14
	if _light:
		_light.energy = 0.65 + pulse * 0.22


func open() -> void:
	if _opened:
		return
	_opened = true
	Fx.portal(global_position + Vector2(0.0, -6.0))
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.25, 1.25), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if _material:
		tween.tween_method(_set_shimmer, 0.35, 1.0, 0.25)


func _set_shimmer(value: float) -> void:
	if _material:
		_material.set_shader_parameter("shimmer", value)
