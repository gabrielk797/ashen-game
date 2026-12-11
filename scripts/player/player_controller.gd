extends Node

## PlayerController - Movement logic for ASHEN
## Souls-like movement with walk, run, gravity, camera-relative controls

class_name PlayerController

# Movement speeds
@export var walk_speed: float = 3.0
@export var run_speed: float = 6.0
@export var acceleration: float = 15.0
@export var deceleration: float = 20.0
@export var air_acceleration: float = 8.0
@export var turn_speed: float = 12.0

# Jump/Gravity
@export var gravity: float = 25.0
@export var jump_velocity: float = 8.0
@export var coyote_time: float = 0.1
@export var jump_buffer_time: float = 0.1

# Camera reference
@onready var camera_pivot: Node3D = get_parent().get_node("Pivot")
@onready var camera: Camera3D = camera_pivot.get_node("Camera3D")

# Input (singleton accessed via scene tree root)
@onready var input_manager = get_node("/root/InputManager")

# State
var velocity: Vector3 = Vector3.ZERO
var target_velocity: Vector3 = Vector3.ZERO
var is_on_floor: bool = false
var was_on_floor: bool = false
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var move_input: Vector2 = Vector2.ZERO

# References
var owner_body: CharacterBody3D = get_parent() as CharacterBody3D

func _ready() -> void:
	owner_body.move_and_slide()
	print("[ASHEN] PlayerController initialized")

func _physics_process(delta: float) -> void:
	_process_input(delta)
	_process_movement(delta)
	_process_gravity(delta)
	_process_ground_detection()
	_process_rotation(delta)
	
	owner_body.velocity = velocity
	owner_body.move_and_slide()
	
	is_on_floor = owner_body.is_on_floor()

func _process_input(delta: float) -> void:
	# Get movement input from InputManager (keyboard + virtual joystick)
	var kb_input: Vector2 = input_manager.get_movement_vector()
	var touch_input: Vector2 = input_manager.get_virtual_joystick_vector()
	
	# Combine inputs (keyboard takes priority if active, otherwise touch)
	move_input = kb_input if kb_input.length() > 0.0 else touch_input
	
	# Jump buffer
	if input_manager.is_action_just_pressed(InputManager.ACTION_DODGE):  # Using dodge as jump for now
		jump_buffer_timer = jump_buffer_time
	
	# Run modifier (Shift on keyboard, could be a touch button later)
	var is_running = Input.is_key_pressed(KEY_SHIFT) || Input.is_action_pressed("run")
	
	# Calculate target velocity relative to camera
	if move_input.length() > 0.0:
		var camera_basis = camera.global_transform.basis
		var forward = -camera_basis.get_column(2).normalized()
		var right = camera_basis.get_column(0).normalized()
		
		# Flatten to horizontal plane
		forward.y = 0.0
		right.y = 0.0
		forward = forward.normalized()
		right = right.normalized()
		
		var wish_dir = (forward * -move_input.y + right * move_input.x).normalized()
		var current_speed = run_speed if is_running else walk_speed
		target_velocity = wish_dir * current_speed
	else:
		target_velocity = Vector3.ZERO

func _process_movement(delta: float) -> void:
	var accel = acceleration if is_on_floor else air_acceleration
	var decel = deceleration if is_on_floor else 0.0
	
	if target_velocity.length() > 0.0:
		velocity.x = lerp(velocity.x, target_velocity.x, accel * delta)
		velocity.z = lerp(velocity.z, target_velocity.z, accel * delta)
	else:
		velocity.x = lerp(velocity.x, 0.0, decel * delta)
		velocity.z = lerp(velocity.z, 0.0, decel * delta)

func _process_gravity(delta: float) -> void:
	if is_on_floor:
		velocity.y = 0.0
		coyote_timer = coyote_time
	else:
		velocity.y -= gravity * delta
		coyote_timer -= delta
	
	# Jump with coyote time and buffer
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
	
	jump_buffer_timer -= delta

func _process_ground_detection() -> void:
	was_on_floor = is_on_floor

func _process_rotation(delta: float) -> void:
	# Rotate character to face movement direction
	if move_input.length() > 0.0 and target_velocity.length() > 0.0:
		var target_angle = atan2(target_velocity.x, target_velocity.z)
		var current_angle = owner_body.rotation.y
		owner_body.rotation.y = lerp_angle(current_angle, target_angle, turn_speed * delta)

func get_velocity() -> Vector3:
	return velocity

func get_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()

func is_moving() -> bool:
	return move_input.length() > 0.0

func is_running() -> bool:
	return Input.is_key_pressed(KEY_SHIFT) || Input.is_action_pressed("run")
