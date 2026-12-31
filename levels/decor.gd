extends Node2D

## Scatters small pixel-art plants, stones and lanterns on top of the level
## tiles. Purely decorative: nothing here participates in collision.

const DECOR_TEXTURE := preload("res://assets/environment/decor.png")
const LIGHT_TEXTURE := preload("res://assets/fx/light_soft.png")
const GLOW_TEXTURE := preload("res://assets/fx/glow_pixel.png")

const CELL_W := 16.0
const CELL_H := 20.0

const SPRITE_NAMES := [
	"fern", "grass", "flower_red", "flower_yellow",
	"mushroom", "lantern", "bush", "rock",
]
const LANTERN_INDEX := 5

var _lantern_lights: Array[Dictionary] = []
var _time := 0.0
var _additive: CanvasItemMaterial


func populate(world: TileMapLayer, items: TileMapLayer, level_seed: int) -> void:
	_additive = CanvasItemMaterial.new()
	_additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	var surfaces: Array[Vector2i] = []
	for cell in world.get_used_cells():
		var above := cell + Vector2i.UP
		if world.get_cell_source_id(above) != -1:
			continue
		var data := world.get_cell_tile_data(cell)
		if data == null:
			continue
		if data.get_custom_data("special") == "ladder":
			continue
		if items.get_cell_source_id(above) != -1:
			continue
		surfaces.append(cell)
	surfaces.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		if a.y == b.y:
			return a.x < b.x
		return a.y > b.y
	)

	var rng := RandomNumberGenerator.new()
	rng.seed = 7919 + level_seed * 104729
	var last_lantern_x := -1000
	var cooldown := rng.randi_range(6, 11)

	for cell in surfaces:
		cooldown -= 1
		var data := world.get_cell_tile_data(cell)
		if data == null:
			continue
		if data.get_custom_data("special") == "ladder":
			continue
		if cooldown <= 0 and absi(cell.x - last_lantern_x) >= 16 and cell.x > 4:
			_place_sprite(world, cell, LANTERN_INDEX, true)
			last_lantern_x = cell.x
			cooldown = rng.randi_range(13, 20)
			continue
		if rng.randf() > 0.62:
			continue
		var index := rng.randi_range(0, SPRITE_NAMES.size() - 1)
		if index == LANTERN_INDEX:
			index = rng.randi_range(0, 4)
		_place_sprite(world, cell, index, false, rng.randf_range(0.92, 1.05))


func _place_sprite(world: TileMapLayer, cell: Vector2i, index: int, is_lantern: bool, brightness: float = 1.0) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = DECOR_TEXTURE
	sprite.region_enabled = true
	sprite.region_rect = Rect2(index * 16.0, 0.0, 16.0, CELL_H)
	sprite.position = world.map_to_local(cell) + Vector2(0.0, -16.0)
	sprite.modulate = Color(brightness, brightness, brightness, 0.96)
	if index in [0, 1, 6]:
		sprite.modulate = Color(0.94, 1.0, 0.92, 0.96)
	add_child(sprite)

	if is_lantern:
		var glow := Sprite2D.new()
		glow.texture = GLOW_TEXTURE
		glow.material = _additive
		glow.position = Vector2(4.5, -7.0)
		glow.scale = Vector2(1.6, 1.6)
		glow.modulate = Color(1.0, 0.78, 0.42, 0.55)
		glow.z_index = -1
		glow.show_behind_parent = true
		sprite.add_child(glow)

		var light := PointLight2D.new()
		light.texture = LIGHT_TEXTURE
		light.position = Vector2(4.5, -7.0)
		light.color = Color(1.0, 0.76, 0.46)
		light.energy = 0.78
		light.texture_scale = 0.58
		light.blend_mode = Light2D.BLEND_MODE_ADD
		sprite.add_child(light)
		_lantern_lights.append({
			"light": light,
			"glow": glow,
			"phase": randf() * TAU,
			"base": 0.72 + randf() * 0.14,
		})


func _process(delta: float) -> void:
	if _lantern_lights.is_empty():
		return
	_time += delta
	for item in _lantern_lights:
		var light: PointLight2D = item["light"]
		var glow: Sprite2D = item["glow"]
		var wave := sin(_time * 3.1 + item["phase"]) * 0.5 + sin(_time * 7.3 + item["phase"] * 1.7) * 0.25
		light.energy = item["base"] + wave * 0.12
		glow.modulate.a = 0.48 + wave * 0.1
