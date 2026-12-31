extends Node

func _ready():
	var level_id = clampi(GameState.current_level, 1, GameState.num_levels)
	GameState.current_level = level_id
	var level_num = str(level_id).pad_zeros(2)
	var path = "res://levels/level_%s.tscn" % level_num
	var level = load(path).instantiate()
	add_child(level)
