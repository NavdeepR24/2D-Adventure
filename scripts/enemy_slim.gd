extends Node2D


@onready var killzone: Area2D = $Killzone
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var game_manager: Node = %GameManager
@onready var ray_cast_right: RayCast2D = $Killzone/RayCastRight
@onready var ray_cast_left: RayCast2D = $Killzone/RayCastLeft
const  speed = 60
var direction = 1 

var is_dead = false
		
func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if ray_cast_left.is_colliding():
		animated_sprite_2d.flip_h = false
		direction = 1
	if ray_cast_right.is_colliding():
		animated_sprite_2d.flip_h = true
		direction = -1
	position.x += direction * speed * delta
		


func _on_hit_area_body_entered(body: Node2D) -> void:
	
	if body.name == "Player" and is_dead == false:
		if int(body.global_position.y + 2) < int(global_position.y):
			animated_sprite_2d.visible = false
			is_dead = true
			killzone.set_deferred("monitoring", false)
			body.bounce_after_stomp()
			audio_stream_player_2d.play()
			await get_tree().create_timer(0.5).timeout
			queue_free()
