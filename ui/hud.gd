extends MarginContainer

@onready var life_counter = $HBoxContainer/LifeCounter.get_children()

func _ready():
	$LevelLabel.text = "Level %d / %d" % [GameState.current_level, GameState.num_levels]

func update_life(value):
	for heart in life_counter.size():
		life_counter[heart].visible = value > heart
		
func update_score(value):
	$HBoxContainer/Score.text = str(value)
