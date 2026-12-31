extends Node

## Small, reusable one-shot visual effects. Every effect lives in world space
## and cleans itself up, so gameplay scripts only need a single call.

const DUST_TEXTURE = preload("res://assets/fx/dust.png")
const LEAF_TEXTURE = preload("res://assets/fx/leaf.png")
const SPARKLE_TEXTURE = preload("res://assets/fx/sparkle.png")
const RING_TEXTURE = preload("res://assets/fx/ring_burst.png")
const GLOW_TEXTURE = preload("res://assets/fx/glow_pixel.png")

var _additive: CanvasItemMaterial


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_additive = CanvasItemMaterial.new()
	_additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD


func sparkle(world_pos: Vector2, color: Color = Color(1.0, 0.9, 0.58), strong: bool = false) -> void:
	var p := _particles(SPARKLE_TEXTURE, 10 if strong else 6, 0.55 if strong else 0.42)
	p.position = world_pos
	p.explosiveness = 1.0
	p.direction = Vector2(0.0, -1.0)
	p.spread = 180.0
	p.initial_velocity_min = 28.0
	p.initial_velocity_max = 92.0 if strong else 62.0
	p.gravity = Vector2(0.0, -30.0)
	p.damping_min = 35.0
	p.damping_max = 65.0
	p.scale_amount_min = 0.45
	p.scale_amount_max = 0.9
	p.color = color
	p.color_ramp = _fade_ramp(Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0))
	_spawn(p, 0.9)

	if strong:
		_flash_glow(world_pos, color, 0.3, 0.75, 0.38)


func leaves(world_pos: Vector2, color: Color = Color(1.0, 1.0, 1.0)) -> void:
	var p := _particles(LEAF_TEXTURE, 9, 0.8)
	p.position = world_pos
	p.explosiveness = 0.92
	p.direction = Vector2(0.0, -1.0)
	p.spread = 95.0
	p.initial_velocity_min = 42.0
	p.initial_velocity_max = 105.0
	p.gravity = Vector2(0.0, 190.0)
	p.damping_min = 20.0
	p.damping_max = 40.0
	p.angular_velocity_min = -220.0
	p.angular_velocity_max = 220.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.15
	p.color = color
	p.color_ramp = _fade_ramp(Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0))
	_spawn(p, 1.2)


func jump_dust(world_pos: Vector2, horizontal: float = 0.0) -> void:
	var p := _particles(DUST_TEXTURE, 6, 0.38)
	p.position = world_pos
	p.explosiveness = 0.9
	p.direction = Vector2(-signf(horizontal) * 0.55, -0.25).normalized() if not is_zero_approx(horizontal) else Vector2(0.0, -0.2)
	p.spread = 55.0
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 48.0
	p.gravity = Vector2(0.0, 55.0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 0.95
	p.color = Color(0.98, 0.92, 0.78, 0.92)
	p.color_ramp = _fade_ramp(Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0))
	_spawn(p, 0.55)


func land_dust(world_pos: Vector2, strength: float = 1.0) -> void:
	var p := _particles(DUST_TEXTURE, int(8 * clampf(strength, 0.6, 1.5)), 0.42)
	p.position = world_pos
	p.explosiveness = 0.95
	p.direction = Vector2(0.0, -1.0)
	p.spread = 82.0
	p.initial_velocity_min = 20.0 * strength
	p.initial_velocity_max = 58.0 * strength
	p.gravity = Vector2(0.0, 70.0)
	p.damping_min = 20.0
	p.damping_max = 40.0
	p.scale_amount_min = 0.55
	p.scale_amount_max = 1.1
	p.color = Color(0.98, 0.92, 0.78, 0.94)
	p.color_ramp = _fade_ramp(Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0))
	_spawn(p, 0.65)


func run_dust(world_pos: Vector2, facing: float) -> void:
	var p := _particles(DUST_TEXTURE, 2, 0.32)
	p.position = world_pos
	p.explosiveness = 0.7
	p.direction = Vector2(-signf(facing) * 0.9, -0.3)
	p.spread = 28.0
	p.initial_velocity_min = 10.0
	p.initial_velocity_max = 26.0
	p.gravity = Vector2(0.0, 25.0)
	p.scale_amount_min = 0.35
	p.scale_amount_max = 0.6
	p.color = Color(0.96, 0.9, 0.76, 0.75)
	p.color_ramp = _fade_ramp(Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0))
	_spawn(p, 0.5)


func double_jump(world_pos: Vector2) -> void:
	_ring(world_pos, Color(1.0, 0.94, 0.7))
	sparkle(world_pos, Color(1.0, 0.92, 0.65))
	jump_dust(world_pos + Vector2(0.0, 8.0))


func hit(world_pos: Vector2, color: Color = Color(1.0, 0.86, 0.7)) -> void:
	var p := _particles(SPARKLE_TEXTURE, 5, 0.3)
	p.position = world_pos
	p.explosiveness = 1.0
	p.spread = 180.0
	p.initial_velocity_min = 45.0
	p.initial_velocity_max = 95.0
	p.gravity = Vector2(0.0, 90.0)
	p.scale_amount_min = 0.35
	p.scale_amount_max = 0.65
	p.color = color
	p.color_ramp = _fade_ramp(Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0))
	_spawn(p, 0.6)


func portal(world_pos: Vector2) -> void:
	_ring(world_pos, Color(0.72, 0.95, 1.0))
	_ring(world_pos, Color(1.0, 0.9, 0.62))
	_flash_glow(world_pos, Color(0.68, 0.92, 1.0), 0.35, 1.7, 0.6)
	var p := _particles(SPARKLE_TEXTURE, 14, 0.8)
	p.position = world_pos
	p.explosiveness = 0.9
	p.direction = Vector2(0.0, -1.0)
	p.spread = 180.0
	p.initial_velocity_min = 38.0
	p.initial_velocity_max = 120.0
	p.gravity = Vector2(0.0, -22.0)
	p.damping_min = 30.0
	p.damping_max = 55.0
	p.scale_amount_min = 0.45
	p.scale_amount_max = 0.95
	p.color = Color(0.82, 0.96, 1.0)
	p.color_ramp = _fade_ramp(Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0))
	_spawn(p, 1.1)


func _ring(world_pos: Vector2, color: Color) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = RING_TEXTURE
	sprite.global_position = world_pos
	sprite.z_index = 10
	sprite.material = _additive
	sprite.modulate = Color(color.r, color.g, color.b, 0.95)
	get_tree().current_scene.add_child(sprite)
	sprite.scale = Vector2(0.45, 0.45)
	var tween := sprite.create_tween().set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2(1.5, 1.5), 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(sprite.queue_free)


func _flash_glow(world_pos: Vector2, color: Color, start_scale: float, end_scale: float, duration: float) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = GLOW_TEXTURE
	sprite.global_position = world_pos
	sprite.z_index = 9
	sprite.material = _additive
	sprite.modulate = Color(color.r, color.g, color.b, 0.85)
	get_tree().current_scene.add_child(sprite)
	sprite.scale = Vector2.ONE * start_scale
	var tween := sprite.create_tween().set_parallel(true)
	tween.tween_property(sprite, "scale", Vector2.ONE * end_scale, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(sprite.queue_free)


func _particles(texture: Texture2D, amount: int, lifetime: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.texture = texture
	p.amount = maxi(amount, 1)
	p.lifetime = lifetime
	p.one_shot = true
	p.emitting = false
	p.local_coords = false
	p.z_index = 10
	return p


func _spawn(p: CPUParticles2D, cleanup_delay: float) -> void:
	var parent: Node = get_tree().current_scene
	if parent == null:
		parent = get_tree().root
	parent.add_child(p)
	p.emitting = true
	var cleanup := Timer.new()
	cleanup.one_shot = true
	cleanup.wait_time = cleanup_delay
	cleanup.timeout.connect(p.queue_free)
	p.add_child(cleanup)
	cleanup.start()


func _fade_ramp(start: Color, finish: Color) -> Gradient:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
	gradient.colors = PackedColorArray([start, Color(start.r, start.g, start.b, finish.a * 0.6), finish])
	return gradient
