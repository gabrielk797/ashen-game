extends Node

## InputManager - Centralized input handling
## FASE 0: Basic action mapping for Android and desktop

class_name InputManager

# Action names - define once, use everywhere
const ACTION_MOVE_FORWARD = "move_forward"
const ACTION_MOVE_BACKWARD = "move_backward"
const ACTION_MOVE_LEFT = "move_left"
const ACTION_MOVE_RIGHT = "move_right"
const ACTION_RUN = "run"
const ACTION_DODGE = "dodge"
const ACTION_ATTACK_LIGHT = "attack_light"
const ACTION_ATTACK_HEAVY = "attack_heavy"
const ACTION_BLOCK = "block"
const ACTION_INTERACT = "interact"
const ACTION_CAMERA_YAW = "camera_yaw"
const ACTION_CAMERA_PITCH = "camera_pitch"
const ACTION_PAUSE = "pause"
const ACTION_MENU_CONFIRM = "menu_confirm"
const ACTION_MENU_CANCEL = "menu_cancel"
const ACTION_MENU_UP = "menu_up"
const ACTION_MENU_DOWN = "menu_down"
const ACTION_MENU_LEFT = "menu_left"
const ACTION_MENU_RIGHT = "menu_right"

func _ready() -> void:
	_setup_default_actions()
	print("[ASHEN] InputManager initialized")

func _setup_default_actions() -> void:
	# Movement actions
	_add_keyboard_mapping(ACTION_MOVE_FORWARD, KEY_W)
	_add_keyboard_mapping(ACTION_MOVE_BACKWARD, KEY_S)
	_add_keyboard_mapping(ACTION_MOVE_LEFT, KEY_A)
	_add_keyboard_mapping(ACTION_MOVE_RIGHT, KEY_D)
	
	# Combat actions
	_add_keyboard_mapping(ACTION_DODGE, KEY_SPACE)
	_add_keyboard_mapping(ACTION_ATTACK_LIGHT, KEY_J)
	_add_keyboard_mapping(ACTION_ATTACK_HEAVY, KEY_K)
	_add_keyboard_mapping(ACTION_BLOCK, KEY_L)
	
	# Movement modifiers
	_add_keyboard_mapping(ACTION_RUN, KEY_SHIFT)
	
	# Interaction
	_add_keyboard_mapping(ACTION_INTERACT, KEY_E)
	
	# Camera (mouse) - handled via _unhandled_input in camera controller
	# No InputMap action needed for raw mouse motion
	
	# System
	_add_keyboard_mapping(ACTION_PAUSE, KEY_ESCAPE)
	_add_keyboard_mapping(ACTION_MENU_CONFIRM, KEY_ENTER)
	_add_keyboard_mapping(ACTION_MENU_CANCEL, KEY_ESCAPE)
	_add_keyboard_mapping(ACTION_MENU_UP, KEY_UP)
	_add_keyboard_mapping(ACTION_MENU_DOWN, KEY_DOWN)
	_add_keyboard_mapping(ACTION_MENU_LEFT, KEY_LEFT)
	_add_keyboard_mapping(ACTION_MENU_RIGHT, KEY_RIGHT)
	
	# Android touch mappings would be added here via project.godot input map
	# or programmatically when detecting mobile platform

func _add_keyboard_mapping(action: String, keycode: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	InputMap.action_add_event(action, InputEventKey.new().setup(0, keycode, false, false))

func get_movement_vector() -> Vector2:
	var input_dir := Vector2.ZERO
	input_dir.x = int(Input.is_action_pressed(ACTION_MOVE_RIGHT)) - int(Input.is_action_pressed(ACTION_MOVE_LEFT))
	input_dir.y = int(Input.is_action_pressed(ACTION_MOVE_BACKWARD)) - int(Input.is_action_pressed(ACTION_MOVE_FORWARD))
	return input_dir.normalized() if input_dir.length() > 0 else Vector2.ZERO

func is_action_just_pressed(action: String) -> bool:
	return Input.is_action_just_pressed(action)

func is_action_pressed(action: String) -> bool:
	return Input.is_action_pressed(action)

func is_action_just_released(action: String) -> bool:
	return Input.is_action_just_released(action)

func get_action_strength(action: String) -> float:
	return Input.get_action_strength(action)

# Touch/virtual joystick support for Android
var virtual_joystick_active := false
var virtual_joystick_center := Vector2.ZERO
var virtual_joystick_current := Vector2.ZERO

func start_virtual_joystick(screen_pos: Vector2) -> void:
	virtual_joystick_active = true
	virtual_joystick_center = screen_pos
	virtual_joystick_current = screen_pos

func update_virtual_joystick(screen_pos: Vector2) -> void:
	if virtual_joystick_active:
		virtual_joystick_current = screen_pos

func end_virtual_joystick() -> void:
	virtual_joystick_active = false
	virtual_joystick_center = Vector2.ZERO
	virtual_joystick_current = Vector2.ZERO

func get_virtual_joystick_vector() -> Vector2:
	if not virtual_joystick_active:
		return Vector2.ZERO
	
	var delta := virtual_joystick_current - virtual_joystick_center
	var max_radius := 80.0 # pixels
	delta = delta.limit_length(max_radius)
	return delta / max_radius
