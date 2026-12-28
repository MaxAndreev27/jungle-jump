extends CharacterBody2D

@export var speed = 50
@export var gravity = 900

var facing = 1

func _physics_process(delta):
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
	$HitSound.play()
	$AnimationPlayer.play("death")
	$CollisionShape2D.set_deferred("disabled", true)
	set_physics_process(false)


func _on_animation_player_animation_finished(anim_name):
	if anim_name == "death":
		queue_free()
