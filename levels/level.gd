extends Node2D

signal score_changed

var score = 0 : set = set_score

var item_scene = load("res://items/item.tscn")
var door_scene = load("res://items/door.tscn")

var _wind_time := 0.0
var _door_entered := false
var _fall_limit_y := 0.0


func _ready():
	score = 0
	$Items.hide()
	var level_number: int = _resolve_level_number()
	_apply_theme(level_number)
	$Decor.populate($World, $Items, level_number)
	$Player.reset($SpawnPoint.position)
	set_camera_limits()
	_layout_viewport()
	get_viewport().size_changed.connect(_layout_viewport)
	spawn_items()
	create_ladders()


func _resolve_level_number() -> int:
	var number: int = GameState.current_level
	if number >= 1 and number <= GameState.num_levels:
		return number
	if scene_file_path.contains("level_02"):
		return 2
	if scene_file_path.contains("level_01"):
		return 1
	return 1


func set_camera_limits():
	var map_size = $World.get_used_rect()
	var cell_size = $World.tile_set.tile_size
	var camera: Camera2D = $Player/Camera2d
	camera.limit_left = (map_size.position.x - 5) * cell_size.x
	camera.limit_right = (map_size.end.x + 5) * cell_size.x
	camera.limit_bottom = map_size.end.y * cell_size.y
	camera.limit_top = 0
	_fall_limit_y = camera.limit_bottom + cell_size.y * 2.0


func _layout_viewport() -> void:
	var view_size := get_viewport_rect().size
	var camera := get_node_or_null("Player/Camera2d") as Camera2D
	var zoom := camera.zoom if camera else Vector2(2.0, 2.0)
	var parallax_anchor := view_size * 0.5 / zoom
	for path in [
		"Background/SkyParallax/Sky",
		"Background/MidParallax/Jungle",
		"Background/NearParallax/Jungle",
		"ForegroundParallax/Leaves",
	]:
		var sprite := get_node_or_null(path) as Sprite2D
		if sprite:
			sprite.position = parallax_anchor

	var center := view_size * 0.5
	var leaves := get_node_or_null("Atmosphere/Leaves") as CPUParticles2D
	if leaves:
		leaves.position = center
		leaves.emission_rect_extents = Vector2(view_size.x * 0.5 + 15.0, view_size.y * 0.5 + 10.0)
	var fireflies := get_node_or_null("Atmosphere/Fireflies") as CPUParticles2D
	if fireflies:
		fireflies.position = center
		fireflies.emission_rect_extents = Vector2(view_size.x * 0.5 + 10.0, view_size.y * 0.5 + 10.0)


func spawn_items():
	var item_cells = $Items.get_used_cells()
	for cell in item_cells:
		var data = $Items.get_cell_tile_data(cell)
		if data == null:
			continue
		var type = data.get_custom_data("type")
		if type == "door":
			var door = door_scene.instantiate()
			add_child(door)
			door.position = $Items.map_to_local(cell)
			door.body_entered.connect(_on_door_entered.bind(door))
		else:
			var item = item_scene.instantiate()
			add_child(item)
			item.init(type, $Items.map_to_local(cell))
			item.picked_up.connect(self._on_item_picked_up)


func create_ladders():
	var cells = $World.get_used_cells()
	for cell in cells:
		var data = $World.get_cell_tile_data(cell)
		if data == null:
			continue
		if data.get_custom_data("special") == "ladder":
			var c = CollisionShape2D.new()
			$Ladders.add_child(c)
			c.position = $World.map_to_local(cell)
			var s = RectangleShape2D.new()
			s.size = Vector2(8, 16)
			c.shape = s


func _apply_theme(level_number: int):
	var twilight := level_number == 2

	var modulate_node := get_node_or_null("CanvasModulate") as CanvasModulate
	if modulate_node:
		modulate_node.color = Color(0.76, 0.78, 0.92) if twilight else Color(0.96, 0.98, 0.94)

	var mist_rect := get_node_or_null("Atmosphere/Mist") as ColorRect
	if mist_rect and mist_rect.material is ShaderMaterial:
		var mist_mat := mist_rect.material as ShaderMaterial
		if twilight:
			mist_mat.set_shader_parameter("fog_color", Color(0.62, 0.74, 0.92))
			mist_mat.set_shader_parameter("density", 0.15)
			mist_mat.set_shader_parameter("speed", 0.019)
			mist_mat.set_shader_parameter("scale", 2.15)
		else:
			mist_mat.set_shader_parameter("fog_color", Color(0.85, 0.97, 0.92))
			mist_mat.set_shader_parameter("density", 0.055)
			mist_mat.set_shader_parameter("speed", 0.013)
			mist_mat.set_shader_parameter("scale", 2.5)

	var grade_rect := get_node_or_null("PostFX/Grade") as ColorRect
	if grade_rect and grade_rect.material is ShaderMaterial:
		var grade_mat := grade_rect.material as ShaderMaterial
		if twilight:
			grade_mat.set_shader_parameter("saturation", 1.06)
			grade_mat.set_shader_parameter("contrast", 1.055)
			grade_mat.set_shader_parameter("vignette_strength", 0.24)
			grade_mat.set_shader_parameter("vignette_start", 0.62)
			grade_mat.set_shader_parameter("vignette_end", 1.34)
		else:
			grade_mat.set_shader_parameter("saturation", 1.08)
			grade_mat.set_shader_parameter("contrast", 1.04)
			grade_mat.set_shader_parameter("vignette_strength", 0.16)
			grade_mat.set_shader_parameter("vignette_start", 0.7)
			grade_mat.set_shader_parameter("vignette_end", 1.4)

	var sky := get_node_or_null("Background/SkyParallax/Sky") as Sprite2D
	if sky:
		sky.modulate = Color(0.64, 0.62, 0.88) if twilight else Color(0.97, 1.0, 1.0)
	var mid := get_node_or_null("Background/MidParallax/Jungle") as Sprite2D
	if mid:
		mid.modulate = Color(0.62, 0.7, 0.9) if twilight else Color(0.92, 0.98, 0.95)
	var near := get_node_or_null("Background/NearParallax/Jungle") as Sprite2D
	if near:
		near.modulate = Color(0.54, 0.62, 0.82) if twilight else Color(0.84, 0.94, 0.9)
	var fg := get_node_or_null("ForegroundParallax/Leaves") as Sprite2D
	if fg:
		fg.modulate = Color(0.62, 0.7, 0.86) if twilight else Color(0.9, 0.97, 0.9)
		if fg.material is ShaderMaterial:
			(fg.material as ShaderMaterial).set_shader_parameter("strength", 1.5 if twilight else 1.1)

	var fireflies := get_node_or_null("Atmosphere/Fireflies") as CPUParticles2D
	if fireflies:
		if twilight:
			fireflies.amount = 28
			fireflies.lifetime = 9.5
			fireflies.initial_velocity_min = 5.0
			fireflies.initial_velocity_max = 17.0
			fireflies.scale_amount_min = 0.6
			fireflies.scale_amount_max = 1.05
			fireflies.color = Color(1.65, 1.32, 0.58, 0.95)
		else:
			fireflies.amount = 8
			fireflies.lifetime = 8.0
			fireflies.initial_velocity_min = 4.0
			fireflies.initial_velocity_max = 13.0
			fireflies.scale_amount_min = 0.4
			fireflies.scale_amount_max = 0.75
			fireflies.color = Color(1.35, 1.2, 0.68, 0.72)

	var leaves := get_node_or_null("Atmosphere/Leaves") as CPUParticles2D
	if leaves:
		leaves.amount = 6 if twilight else 8
		leaves.color = Color(0.68, 0.8, 0.92, 0.55) if twilight else Color(0.86, 0.96, 0.78, 0.62)

	var world_env := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env and world_env.environment:
		var env: Environment = world_env.environment.duplicate()
		env.glow_intensity = 0.8 if twilight else 0.55
		env.glow_strength = 0.96 if twilight else 0.88
		world_env.environment = env


func _process(delta: float) -> void:
	_wind_time += delta
	var gust := Vector2(0.78 + sin(_wind_time * 0.72) * 0.2 + sin(_wind_time * 1.83) * 0.08, 0.0)
	RenderingServer.global_shader_parameter_set("wind", gust)


func _physics_process(_delta: float) -> void:
	if _fall_limit_y <= 0.0:
		return
	var player := get_node_or_null("Player")
	if player == null or player.state == player.DEAD:
		return
	if player.global_position.y > _fall_limit_y:
		player.fall_into_pit($SpawnPoint.global_position)


func _on_item_picked_up():
	score += 1
	$PickupSound.play()


func set_score(value):
	score = value
	score_changed.emit(score)


func _on_door_entered(_body, door = null):
	if _door_entered or Transition.is_busy():
		return
	_door_entered = true
	if door and door.has_method("open"):
		door.open()
	GameState.next_level()


func _on_player_died():
	GameState.restart()


func _on_ladders_body_entered(body):
	body.is_on_ladder = true


func _on_ladders_body_exited(body):
	body.is_on_ladder = false
