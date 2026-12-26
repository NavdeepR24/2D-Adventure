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
var shake_strength := 0.0
const SHAKE_DECAY = 23.0

@onready var camera: Camera2D = $Camera2D
@onready var jump_buffer_timer: Timer = $JumpBufferTimer
@onready var coyote_timer: Timer = $CoyoteTimer
@onready var hurtsound: AudioStreamPlayer2D = $hurtsound
@onready var jumpsound: AudioStreamPlayer2D = $jumpsound
@onready var animations: AnimatedSprite2D = $AnimatedSprite2D
@onready var game_manager: Node = %GameManager

enum State{Idle, Run, Jump, Down}
var state: State = State.Idle

func add_shake(amount: float):
	shake_strength = max(shake_strength, amount)

func _process(delta):
	if shake_strength > 0.0:
		shake_strength = move_toward(shake_strength, 0.0, SHAKE_DECAY * delta)
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_strength


func _physics_process(delta: float) -> void:
	if not can_move:
		return
	collision_check_with_spikes()
	handle_input()
	update_movement(delta)
	update_states()
	update_animation()
	var was_on_floor := is_on_floor()
	var impact := velocity.y
	move_and_slide()
	if is_on_floor() and not was_on_floor:
		add_shake(clamp((impact - 120.0) / 100.0, 0.0, 4.0))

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
	reset_physics_interpolation()
	self.visible = true
	can_move = true
	velocity = Vector2.ZERO  # new line
	await get_tree().create_timer(0.5).timeout
	
	took_damage = false
