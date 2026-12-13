extends CharacterBody2D


var speed = 130.0
var jump_speed = -300.0
var took_damage = false
var can_move = true
var acc = 7
var deacc: int = acc * 3
var gravity: int = speed * 5
var down_gravity_factor: float = 2
var double_jump = false


@onready var jump_buffer_timer: Timer = $JumpBufferTimer
@onready var coyote_timer: Timer = $CoyoteTimer
@onready var hurtsound: AudioStreamPlayer2D = $hurtsound
@onready var jumpsound: AudioStreamPlayer2D = $jumpsound
@onready var animations: AnimatedSprite2D = $AnimatedSprite2D
@onready var game_manager: Node = %GameManager

enum State{Idle, Run, Jump, Down}
var state: State = State.Idle


func _physics_process(delta: float) -> void:
	collision_check_with_spikes()
	handle_input()
	update_movement(delta)
	update_states()
	update_animation()
	move_and_slide()

func collision_check_with_spikes():
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		
		if collision.get_collider().name == "TileMapSpikes":
			if took_damage == false:
				hurtsound.play()
				game_manager.update_player_health(-1)
				respawn()
	

func handle_input():
	if Input.is_action_just_pressed("Jump") and (is_on_floor() or not double_jump):
		jump_buffer_timer.start()
		
	var direction := Input.get_axis("left", "right")
	if direction: velocity.x = move_toward(velocity.x, direction * speed, acc)
	else: velocity.x = move_toward(velocity.x, 0, deacc)


func update_movement(delta) -> void:
	
	if is_on_floor():
		double_jump = false
	elif Input.is_action_just_pressed("Jump") and coyote_timer.time_left <= 0 and not double_jump:
		velocity.y = jump_speed
		double_jump = true
		jump_buffer_timer.stop()
		state = State.Jump
	
	if (is_on_floor() || coyote_timer.time_left > 0) && jump_buffer_timer.time_left > 0:
		velocity.y = jump_speed
		jump_buffer_timer.stop()
		coyote_timer.stop()
		state = State.Jump
		
	if state == State.Jump:
		velocity.y += gravity * delta
	else:
		velocity.y += down_gravity_factor * gravity * delta


func update_states() -> void:
	match state:
		State.Idle when velocity.x != 0:
			change_state(State.Run)
			
		State.Run:
			if velocity.x == 0: change_state(State.Idle)
			if !is_on_floor() && velocity.y > 0:
				change_state(State.Down)
				coyote_timer.start()
				
		State.Jump when velocity.y > 0:
			change_state(State.Down)
		
		State.Down when is_on_floor():
			if velocity.x == 0: change_state(State.Idle)
			else: change_state(State.Run)
		
	
func update_animation() -> void:
	if velocity.x != 0:
		animations.scale.x = sign(velocity.x)
		
	match state:
		State.Idle: animations.play("Idle")
		State.Run: animations.play("Run")
		State.Jump: animations.play("Jump")
		State.Down: animations.play("Down")


func change_state(new_state: State) -> void:
	state = new_state
	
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
