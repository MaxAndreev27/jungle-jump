extends Area2D

signal picked_up

const SPRITE_FX_SHADER := preload("res://shaders/sprite_fx.gdshader")
const GLOW_TEXTURE := preload("res://assets/fx/glow_pixel.png")

var textures = {
	"cherry": "res://assets/sprites/cherry.png",
	"gem": "res://assets/sprites/gem.png"
}

var _kind := "cherry"
var _material: ShaderMaterial
var _glow: Sprite2D
var _base_y := 0.0
var _bob_time := 0.0
var _collected := false
var _ready_done := false


func _ready() -> void:
	_material = ShaderMaterial.new()
	_material.shader = SPRITE_FX_SHADER
	_material.set_shader_parameter("shimmer", 0.8)
	_material.set_shader_parameter("shimmer_speed", 2.6)
	_material.set_shader_parameter("shimmer_scale", 3.2)
	$Sprite2d.material = _material

	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow = Sprite2D.new()
	_glow.texture = GLOW_TEXTURE
	_glow.material = additive
	_glow.modulate = Color(1.0, 0.86, 0.55, 0.5)
	_glow.scale = Vector2(1.15, 1.15)
	_glow.z_index = -1
	_glow.show_behind_parent = true
	add_child(_glow)
	_ready_done = true
	_base_y = position.y
	_bob_time = randf() * TAU
	_apply_kind_color()


func init(type, _position):
	_kind = type
	$Sprite2d.texture = load(textures[type])
	position = _position
	_base_y = position.y
	_bob_time = randf() * TAU
	if _ready_done:
		_apply_kind_color()


func _apply_kind_color() -> void:
	if _glow == null:
		return
	if _kind == "gem":
		_glow.modulate = Color(0.72, 0.88, 1.0, 0.55)
	else:
		_glow.modulate = Color(1.0, 0.66, 0.6, 0.5)


func _process(delta: float) -> void:
	_bob_time += delta
	var bob := sin(_bob_time * 2.8) * 1.8
	$Sprite2d.position.y = bob
	if _glow:
		_glow.position.y = bob
		_glow.modulate.a = (0.42 if _kind == "gem" else 0.38) + sin(_bob_time * 2.8 + 0.7) * 0.12


func _on_item_body_entered(_body):
	if _collected:
		return
	_collected = true
	set_deferred("monitoring", false)
	var burst_pos := global_position
	picked_up.emit()
	if _kind == "gem":
		Fx.sparkle(burst_pos, Color(0.78, 0.86, 1.0), true)
	else:
		Fx.sparkle(burst_pos, Color(1.0, 0.58, 0.62), true)
		Fx.leaves(burst_pos, Color(1.0, 0.86, 0.86, 1.0))
	queue_free()
