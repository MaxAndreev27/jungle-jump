extends Node

var num_levels = 2
var current_level = 0

var game_scene = "res://main.tscn"
var title_screen = "res://ui/title.tscn"

func restart():
	current_level = 0
	Transition.change_scene(title_screen)

func next_level():
	if Transition.is_busy():
		return
	current_level += 1
	if current_level <= num_levels:
		Transition.change_scene(game_scene)
	else:
		restart()
