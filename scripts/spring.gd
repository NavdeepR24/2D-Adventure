extends Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D




func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.spring()
		animated_sprite_2d.play("Bounce")
		audio_stream_player_2d.play()


func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite_2d.animation == "Bounce":
		animated_sprite_2d.play("Idle")
