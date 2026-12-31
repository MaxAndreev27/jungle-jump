extends CharacterBody2D

const SPRITE_FX_SHADER := preload("res://shaders/sprite_fx.gdshader")

@export var speed = 50
@export var gravity = 900

var facing = 1
var _fx_material: ShaderMaterial
var _flash_tween: Tween
var _dying := false


func _ready() -> void:
	_fx_material = ShaderMaterial.new()
	_fx_material.shader = SPRITE_FX_SHADER
	$Sprite2D.material = _fx_material


func _physics_process(delta):
	if _dying:
		velocity.y += gravity * delta
		velocity.x = move_toward(velocity.x, 0.0, 260.0 * delta)
		move_and_slide()
		return
	if is_on_floor():
		# The ray probes for ground just ahead; it is too short to reach pit floors or spikes.
		$EdgeDetector.position.x = facing * 13
		$EdgeDetector.force_raycast_update()
		if not $EdgeDetector.is_colliding():
			facing *= -1

	velocity.y += gravity * delta
	velocity.x = facing * speed
	$Sprite2D.flip_h = velocity.x > 0

	move_and_slide()
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision.get_normal().x != 0:
			facing = sign(collision.get_normal().x)
			velocity.y = -100
	if position.y > 10000:
		queue_free()


func take_damage():
	if _dying:
		return
	_dying = true
	$HitSound.play()
	$AnimationPlayer.play("death")
	$CollisionShape2D.set_deferred("disabled", true)
	set_physics_process(false)
	var burst_pos := global_position + Vector2(0.0, -10.0)
	Fx.hit(burst_pos, Color(1.0, 0.82, 0.64))
	Fx.leaves(burst_pos, Color(1.0, 0.92, 0.82, 1.0))
	Fx.sparkle(burst_pos, Color(1.0, 0.88, 0.62))
	if _fx_material:
		_fx_material.set_shader_parameter("flash", 1.0)
		_flash_tween = create_tween().set_parallel(true)
		_flash_tween.tween_method(_set_fx_parameter.bind("flash"), 1.0, 0.0, 0.16)
		_flash_tween.tween_method(_set_fx_parameter.bind("dissolve"), 0.0, 0.9, 0.24).set_delay(0.04)


func _set_fx_parameter(value: float, parameter: String) -> void:
	if _fx_material:
		_fx_material.set_shader_parameter(parameter, value)


func _on_animation_player_animation_finished(anim_name):
	if anim_name == "death":
		queue_free()
