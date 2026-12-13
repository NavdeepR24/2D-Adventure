extends Node

var score: int = 0
var level: int = 1
var player_health: int = 3
var time_taken: int = 0
	
func reset():
	score = 0
	level = 1
	player_health = 3
	time_taken = 0
	
	get_tree().change_scene_to_file("res://scenes/level.tscn")
	
