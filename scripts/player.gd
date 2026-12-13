extends CharacterBody2D


const SPEED = 100.0
const JUMP_VELOCITY = -350.0
var took_damage = false
var can_move = true
var jump_count = 0

@onready var hurtsound: AudioStreamPlayer2D = $hurtsound
@onready var jumpsound: AudioStreamPlayer2D = $jumpsound
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var game_manager: Node = %GameManager

func bounce_after_stomp():
	velocity.y = -250

func spring():
	velocity.y = -500

func respawn():
	took_damage = true  # set took_damage to true
	self.visible = false # used to hide the player because it got killed
	can_move = false
	await get_tree().create_timer(0.5).timeout # to get delay
	
	self.global_position = Vector2(121, 56.0)
	self.visible = true
	can_move = true
	await get_tree().create_timer(0.5).timeout
	
	took_damage = false

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		jump_count = 0
	
	# collision checking (for the spikes that - are they tuching the player	
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		
		if collision.get_collider().name == "TileMapSpikes":
			if took_damage == false:
				hurtsound.play()
				game_manager.update_player_health(-1)
				respawn() # respawn the player

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and jump_count < 2:
		jumpsound.play()
		jump_count += 1
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("left", "right")
	
	if direction > 0:
		animated_sprite_2d.scale.x = 1
	elif direction < 0:
		animated_sprite_2d.scale.x = -1
		
	if is_on_floor():
		if direction == 0:
			animated_sprite_2d.animation = "Idle"
		else:
			animated_sprite_2d.animation = "Run"
	else:
		animated_sprite_2d.animation = "Jump"
		
	
	if can_move == false:
		return
	else:
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
