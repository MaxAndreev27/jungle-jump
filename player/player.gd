extends CharacterBody2D

signal life_changed
signal died

const SPRITE_FX_SHADER := preload("res://shaders/sprite_fx.gdshader")

@export var gravity = 750
@export var run_speed = 150
@export var jump_speed = -300
@export var climb_speed = 50
@export var max_jumps = 2
@export var double_jump_factor = 1.5
@export var coyote_time = 0.1
@export var invulnerability_time = 1.0

enum {IDLE, RUN, JUMP, HURT, DEAD, CLIMB}
var state = IDLE
var jump_count = 0
var coyote_timer = 0.0
var invulnerability_timer = 0.0
var last_floor = false
var is_on_ladder = false
var life = 3:
	set = set_life

var _camera: Camera2D
var _sprite: Sprite2D
var _fx_material: ShaderMaterial
var _lookahead := 0.0
var _shake_strength := 0.0
var _shake_time := 0.0
var _shake_duration := 0.0
var _squash_tween: Tween
var _flash_tween: Tween
var _run_dust_timer := 0.0
var _was_invulnerable := false


func _ready() -> void:
	_camera = $Camera2d
	_sprite = $Sprite2d
	_fx_material = ShaderMaterial.new()
	_fx_material.shader = SPRITE_FX_SHADER
	_sprite.material = _fx_material
	change_state(IDLE)


func reset(_position) -> void:
	position = _position
	velocity = Vector2.ZERO
	show()
	change_state(IDLE)
	coyote_timer = 0.0
	invulnerability_timer = 0.0
	jump_count = 0
	life = 3
	_lookahead = 0.0
	_shake_strength = 0.0
	_shake_time = 0.0
	_run_dust_timer = 0.0
	_was_invulnerable = false
	if _squash_tween and _squash_tween.is_valid():
		_squash_tween.kill()
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()
	if _sprite:
		_sprite.modulate = Color.WHITE
		_sprite.scale = Vector2.ONE
		if _fx_material:
			_fx_material.set_shader_parameter("flash", 0.0)
			_fx_material.set_shader_parameter("dissolve", 0.0)
	if _camera:
		_camera.offset = Vector2.ZERO
		_camera.reset_smoothing()


func hurt() -> void:
	if state != HURT and invulnerability_timer <= 0.0:
		invulnerability_timer = invulnerability_time
		$HurtSound.play()
		change_state(HURT)


func fall_into_pit(respawn_position: Vector2) -> void:
	if state == DEAD:
		return
	$HurtSound.play()
	life -= 1
	if life <= 0:
		change_state(DEAD)
		return
	_respawn_at(respawn_position)


func _respawn_at(respawn_position: Vector2) -> void:
	global_position = respawn_position
	velocity = Vector2.ZERO
	jump_count = 0
	coyote_timer = 0.0
	is_on_ladder = false
	invulnerability_timer = invulnerability_time
	_lookahead = 0.0
	_shake_strength = 0.0
	_shake_time = 0.0
	_shake_duration = 0.0
	_run_dust_timer = 0.0
	_was_invulnerable = false
	if _squash_tween and _squash_tween.is_valid():
		_squash_tween.kill()
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()
	if _sprite:
		_sprite.modulate = Color.WHITE
		_sprite.scale = Vector2.ONE
		if _fx_material:
			_fx_material.set_shader_parameter("flash", 0.0)
			_fx_material.set_shader_parameter("dissolve", 0.0)
	if _camera:
		_camera.offset = Vector2.ZERO
		_camera.reset_smoothing()
	show()
	change_state(IDLE)
	Fx.leaves(global_position + Vector2(0.0, -14.0), Color(0.9, 1.0, 0.82, 1.0))
	_camera_shake(3.0, 0.2)


func get_input() -> void:
	if state == HURT:
		return  # don't allow movement during hurt state
	var right = Input.is_action_pressed("right")
	var left = Input.is_action_pressed("left")
	var jump = Input.is_action_just_pressed("jump")
	var up = Input.is_action_pressed("up")
	var down = Input.is_action_pressed("down")

	# climbing ladder (jumping takes priority over grabbing the ladder)
	var jump_held = Input.is_action_pressed("jump")
	if up and state != CLIMB and is_on_ladder and not jump_held and velocity.y >= 0.0:
		change_state(CLIMB)
	if state == CLIMB:
		if up:
			velocity.y = -climb_speed
			$AnimationPlayer.play("climb")
		elif down:
			velocity.y = climb_speed
			$AnimationPlayer.play("climb")
		else:
			velocity.y = 0
			$AnimationPlayer.stop()
	if state == CLIMB and not is_on_ladder:
		change_state(IDLE)
	# movement occurs in all states
	velocity.x = 0
	if right:
		velocity.x += run_speed if state != CLIMB else run_speed / 3.0
		$Sprite2d.flip_h = false
	if left:
		velocity.x -= run_speed if state != CLIMB else run_speed / 3.0
		$Sprite2d.flip_h = true
	# Allow a short jump window after leaving a platform.
	if jump and coyote_timer > 0.0 and not is_on_floor() and state != CLIMB:
		$JumpSound.play()
		change_state(JUMP)
		velocity.y = jump_speed
		coyote_timer = 0.0
		_on_jump(false)
	# double jumping
	elif jump and state == JUMP and jump_count < max_jumps and jump_count > 0:
		$JumpSound.play()
		$AnimationPlayer.play("jump_up")
		velocity.y = jump_speed / double_jump_factor
		jump_count += 1
		_on_jump(true)
	# only allow jumping when on the ground
	elif jump and is_on_floor():
		$JumpSound.play()
		change_state(JUMP)
		velocity.y = jump_speed
		coyote_timer = 0.0
		_on_jump(false)
	# jump off a ladder while climbing
	elif jump and state == CLIMB:
		$JumpSound.play()
		change_state(JUMP)
		velocity.y = jump_speed
		coyote_timer = 0.0
		_on_jump(false)
	# IDLE transitions to RUN when moving
	if state == IDLE and velocity.x != 0:
		change_state(RUN)
	# RUN transitions to IDLE when standing still
	if state == RUN and velocity.x == 0:
		change_state(IDLE)
	# transition to JUMP when in the air
	if state in [IDLE, RUN] and !is_on_floor():
		change_state(JUMP)


func change_state(new_state) -> void:
	state = new_state
	match state:
		IDLE:
			$AnimationPlayer.play("idle")
		RUN:
			$AnimationPlayer.play("run")
		HURT:
			$AnimationPlayer.play("hurt")
			velocity.y = -200
			var knockback_direction = -sign(velocity.x)
			if is_zero_approx(knockback_direction):
				knockback_direction = -1.0 if not $Sprite2d.flip_h else 1.0
			velocity.x = 100 * knockback_direction
			life -= 1
			_hurt_feedback()
			await get_tree().create_timer(0.5).timeout
			if state != HURT:
				return
			if life > 0:
				change_state(IDLE)
			else:
				change_state(DEAD)
		JUMP:
			$AnimationPlayer.play("jump_up")
			jump_count = 1
		DEAD:
			died.emit()
			Fx.leaves(global_position + Vector2(0.0, -12.0), Color(1.0, 0.84, 0.78, 1.0))
			hide()
		CLIMB:
			$AnimationPlayer.play("climb")


func _physics_process(delta: float) -> void:
	var fall_speed := velocity.y
	if state != CLIMB:
		velocity.y += gravity * delta
	invulnerability_timer = maxf(invulnerability_timer - delta, 0.0)
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer = maxf(coyote_timer - delta, 0.0)
	get_input()

	move_and_slide()
	_update_visual_state(delta)
	_update_camera(delta)
	if state == HURT:
		return
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision.get_collider().is_in_group("danger"):
			hurt()
		if collision.get_collider().is_in_group("enemies"):
			if position.y < collision.get_collider().position.y:
				collision.get_collider().take_damage()
				velocity.y = -200
				_camera_shake(3.0, 0.16)
				_squash(Vector2(0.86, 1.14))
			else:
				hurt()

	if state == JUMP and is_on_floor():
		change_state(IDLE)
		jump_count = 0
		_on_land(fall_speed)
	if state == JUMP and velocity.y > 0:
		$AnimationPlayer.play("jump_down")

	if state == RUN and is_on_floor():
		_run_dust_timer -= delta
		if _run_dust_timer <= 0.0:
			_run_dust_timer = 0.22
			var facing := -1.0 if $Sprite2d.flip_h else 1.0
			Fx.run_dust(global_position + Vector2(-facing * 5.0, -1.0), facing)
	else:
		_run_dust_timer = 0.0

	last_floor = is_on_floor()


func _on_jump(is_double: bool) -> void:
	_squash(Vector2(0.82, 1.18))
	if is_double:
		Fx.double_jump(global_position + Vector2(0.0, -8.0))
		_camera_shake(1.2, 0.1)
	else:
		Fx.jump_dust(global_position + Vector2(0.0, -1.0), velocity.x)


func _on_land(fall_speed: float) -> void:
	var strength := clampf(fall_speed / 350.0, 0.7, 1.3)
	_squash(Vector2(1.16, 0.84))
	Fx.land_dust(global_position + Vector2(0.0, -1.0), strength)
	if fall_speed > 260.0:
		_camera_shake(1.6, 0.1)


func _hurt_feedback() -> void:
	Fx.hit(global_position + Vector2(0.0, -14.0))
	_camera_shake(5.0, 0.28)
	_squash(Vector2(1.2, 0.8))
	if _fx_material:
		if _flash_tween and _flash_tween.is_valid():
			_flash_tween.kill()
		_fx_material.set_shader_parameter("flash", 1.0)
		_flash_tween = create_tween()
		_flash_tween.tween_method(_set_flash, 1.0, 0.0, 0.28)


func _set_flash(value: float) -> void:
	if _fx_material:
		_fx_material.set_shader_parameter("flash", value)


func _update_visual_state(_delta: float) -> void:
	if _sprite == null:
		return
	var vulnerable: bool = invulnerability_timer > 0.0 and state != HURT
	if vulnerable:
		var blink := int(invulnerability_timer * 18.0) % 2 == 0
		_sprite.modulate = Color(1.0, 1.0, 1.0, 0.42 if blink else 1.0)
	else:
		_sprite.modulate = Color.WHITE
	_was_invulnerable = vulnerable


func _update_camera(delta: float) -> void:
	if _camera == null:
		return
	var target_lookahead := clampf(velocity.x / maxf(run_speed, 1.0), -1.0, 1.0) * 20.0
	target_lookahead += (1.0 if not $Sprite2d.flip_h else -1.0) * 4.0 if absf(velocity.x) > 5.0 else 0.0
	_lookahead = lerpf(_lookahead, target_lookahead, 1.0 - exp(-delta * 3.6))
	var shake_offset := Vector2.ZERO
	if _shake_time > 0.0:
		_shake_time = maxf(_shake_time - delta, 0.0)
		var fade := _shake_time / maxf(_shake_duration, 0.001)
		var strength := _shake_strength * fade * fade
		shake_offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength
	_camera.offset = Vector2(_lookahead, 0.0) + shake_offset


func _camera_shake(strength: float, duration: float) -> void:
	if strength >= _shake_strength or _shake_time <= 0.0:
		_shake_strength = strength
		_shake_duration = duration
		_shake_time = duration


func _squash(target: Vector2) -> void:
	if _sprite == null:
		return
	if _squash_tween and _squash_tween.is_valid():
		_squash_tween.kill()
	_sprite.scale = target
	_squash_tween = create_tween()
	_squash_tween.tween_property(_sprite, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_life(value):
	life = value
	life_changed.emit(life)
