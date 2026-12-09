class_name Player extends CharacterBody3D

const SPEED = 15.0
const JUMP_VELOCITY = 4.5

@export var collisionShape: CollisionShape3D
@export var respawnTimer: Timer

func _ready() -> void:
	Signals.player_death.connect(onDeath) # Signals autoload (Singleton) containing all signals

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("player_jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("player_move_left", "player_move_right", "player_move_forward", "player_move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()

func onDeath():
	print("Player dies...")
	collisionShape.disabled = true
	respawnTimer.start()

func _on_respawn_timer_timeout() -> void:
	print("Player respawn")
	collisionShape.disabled = false
	position = Vector3.ZERO
