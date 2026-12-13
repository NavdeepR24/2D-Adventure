extends Area2D
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D


@onready var game_manager: Node = get_tree().current_scene.get_node("%GameManager")


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		game_manager.update_player_health(-1)
		audio_stream_player_2d.play()
		body.respawn()
