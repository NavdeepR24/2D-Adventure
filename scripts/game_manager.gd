extends Node
@onready var hearts: Control = $"../CanvasLayer/Control/VBoxContainer/Hearts/Label"
@onready var score: Control = $"../CanvasLayer/Control/VBoxContainer/Score/Label"
@onready var timer: Control = $"../CanvasLayer/Control/VBoxContainer/Timer/Label"
@onready var leveltimer: Timer = $"../leveltimer"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hearts.text = str(GameState.player_health)
	score.text = str(GameState.score)
	timer.text = str(int(leveltimer.time_left))

func update_player_health(amount: int):
	GameState.player_health += amount
	hearts.text = str(GameState.player_health)
	

func add_score():
	GameState.score += 1
	score.text = str(GameState.score)
	
	
func next_level():
	if GameState.level == 1:
		get_tree().change_scene_to_file("res://scenes/game_won.tscn")
	

func game_over():
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer.text = str(int(leveltimer.time_left))
	if GameState.player_health == 0:
		game_over()


func _on_leveltimer_timeout() -> void:
	game_over()
