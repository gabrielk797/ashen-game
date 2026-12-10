extends Node3D

## CameraController - Third-person Souls-like camera
## Handles orbit, collision avoidance, smoothing, shoulder offset

class_name CameraController

# Camera settings
@export var distance: float = 3.5
@export var min_distance: float = 1.5
@export var max_distance: float = 6.0
@export var height_offset: float = 1.6
@export var shoulder_offset: float = 0.6
@export var yaw_speed: float = 0.003
@export var pitch_speed: float = 0.003
@export var min_pitch: float = -60.0
@export var max_pitch: float = 60.0
@export var collision_radius: float = 0.2
@export var collision_margin: float = 0.1
@export var smoothing: float = 12.0
@export var zoom_speed: float = 2.0

# Target
@onready var player: Node3D = get_parent()
@onready var camera: Camera3D = get_node("Camera3D")

# State
var target_yaw: float = 0.0
var target_pitch: float = 15.0
var current_yaw: float = 0.0
var current_pitch: float = 15.0
var target_distance: float = 3.5
var current_distance: float = 3.5
var is_dragging: bool = false
var drag_start_pos: Vector2 = Vector2.ZERO

func _ready() -> void:
	# Set initial camera position
	current_yaw = target_yaw
	current_pitch = target_pitch
	current_distance = target_distance
	_update_camera_transform(true)
	
	# Set as current camera
	camera.current = true
	print("[ASHEN] CameraController initialized")

func _physics_process(delta: float) -> void:
	_handle_zoom(delta)
	_process_smoothing(delta)
	_handle_collision(delta)

func _unhandled_input(event: InputEvent) -> void:
	# Mouse orbit (desktop)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				is_dragging = true
				drag_start_pos = event.position
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				is_dragging = false
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	elif event is InputEventMouseMotion and is_dragging:
		target_yaw -= event.relative.x * yaw_speed
		target_pitch = clamp(target_pitch - event.relative.y * pitch_speed, min_pitch, max_pitch)
	
	# Touch orbit (mobile) - handled by UI overlay
	
	# Zoom with scroll wheel
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			target_distance = clamp(target_distance - zoom_speed, min_distance, max_distance)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			target_distance = clamp(target_distance + zoom_speed, min_distance, max_distance)

func _handle_zoom(delta: float) -> void:
	# Smooth zoom
	current_distance = lerp(current_distance, target_distance, 10.0 * delta)

func _process_smoothing(delta: float) -> void:
	# Smooth yaw and pitch
	current_yaw = lerp_angle(current_yaw, target_yaw, smoothing * delta)
	current_pitch = lerp(current_pitch, target_pitch, smoothing * delta)

func _handle_collision(delta: float) -> void:
	# Cast ray from player to desired camera position
	var player_pos = player.global_position + Vector3(0, height_offset, 0)
	var direction = _get_camera_direction()
	var desired_pos = player_pos + direction * current_distance
	
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(player_pos, desired_pos, collision_radius)
	query.exclude = [player.get_rid()]
	query.collision_mask = 1  # World layer
	
	var result = space_state.intersect_ray(query)
	
	if result:
		var hit_pos = result.position
		var safe_dist = (hit_pos - player_pos).length() - collision_margin
		current_distance = min(current_distance, safe_dist)
	else:
		# No collision, smoothly return to target distance
		pass
	
	_update_camera_transform()

func _get_camera_direction() -> Vector3:
	var yaw_rot = Basis().rotated(Vector3.UP, current_yaw)
	var pitch_rot = Basis().rotated(Vector3.RIGHT, deg_to_rad(current_pitch))
	return (yaw_rot * pitch_rot).get_column(2).normalized()

func _update_camera_transform(immediate: bool = false) -> void:
	var player_pos = player.global_position + Vector3(0, height_offset, 0)
	var direction = _get_camera_direction()
	var camera_pos = player_pos + direction * current_distance
	
	# Shoulder offset
	var right = (direction.cross(Vector3.UP)).normalized()
	camera_pos += right * shoulder_offset
	
	if immediate:
		global_position = camera_pos
		look_at(player_pos + Vector3(0, 0.2, 0))
	else:
		global_position = global_position.lerp(camera_pos, smoothing * get_physics_process_delta_time())
		look_at(player_pos + Vector3(0, 0.2, 0))

# Public API for touch input
func orbit(delta_yaw: float, delta_pitch: float) -> void:
	target_yaw -= delta_yaw
	target_pitch = clamp(target_pitch - delta_pitch, min_pitch, max_pitch)

func set_distance(new_distance: float) -> void:
	target_distance = clamp(new_distance, min_distance, max_distance)

func reset_behind_player() -> void:
	target_yaw = player.global_rotation.y
	target_pitch = 15.0
