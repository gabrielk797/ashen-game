extends CanvasLayer

## TouchControls - Virtual joystick and action buttons for Android
## Handles touch input and forwards to InputManager

class_name TouchControls

@onready var input_manager = get_node("/root/InputManager")

# UI references
@onready var joystick_bg: Control = get_node("LeftPanel/JoystickBG")
@onready var joystick_stick: Control = get_node("LeftPanel/JoystickStick")
@onready var camera_zone: Control = get_node("RightPanel/CameraZone")
@onready var dodge_btn: Button = get_node("RightPanel/ActionButtons/DodgeBtn")
@onready var attack_btn: Button = get_node("RightPanel/ActionButtons/AttackBtn")
@onready var block_btn: Button = get_node("RightPanel/ActionButtons/BlockBtn")
@onready var interact_btn: Button = get_node("RightPanel/ActionButtons/InteractBtn")

# Joystick state
var joystick_active: bool = false
var joystick_id: int = -1
var camera_drag_active: bool = false
var camera_drag_id: int = -1
var last_camera_pos: Vector2 = Vector2.ZERO

# Button states
var block_held: bool = false

func _ready() -> void:
	# Connect button signals
	dodge_btn.pressed.connect(_on_dodge_pressed.bind())
	attack_btn.pressed.connect(_on_attack_pressed.bind())
	block_btn.button_down.connect(_on_block_down.bind())
	block_btn.button_up.connect(_on_block_up.bind())
	interact_btn.pressed.connect(_on_interact_pressed.bind())
	
	# Make joystick_bg pass mouse events to children
	joystick_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camera_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	print("[ASHEN] TouchControls initialized")

func _gui_input(event: InputEvent) -> void:
	# Joystick handling
	if event is InputEventScreenTouch:
		var pos = event.position
		
		if event.pressed:
			# Check joystick area
			if _is_point_in_joystick(pos):
				joystick_active = true
				joystick_id = event.index
				input_manager.start_virtual_joystick(_get_joystick_local_pos(pos))
				_update_joystick_visual(pos)
			
			# Check camera drag zone
			elif _is_point_in_camera_zone(pos):
				camera_drag_active = true
				camera_drag_id = event.index
				last_camera_pos = pos
		
		else:
			# Release joystick
			if event.index == joystick_id:
				joystick_active = false
				joystick_id = -1
				input_manager.end_virtual_joystick()
				_reset_joystick_visual()
			
			# Release camera drag
			if event.index == camera_drag_id:
				camera_drag_active = false
				camera_drag_id = -1
	
	# Drag handling
	elif event is InputEventScreenDrag:
		if event.index == joystick_id and joystick_active:
			_update_joystick_visual(event.position)
			input_manager.update_virtual_joystick(_get_joystick_local_pos(event.position))
		
		elif event.index == camera_drag_id and camera_drag_active:
			var delta = event.position - last_camera_pos
			# Forward to camera controller
			var camera_controller = get_tree().root.get_node("GameScene/Player/Pivot")
			if camera_controller and camera_controller.has_method("orbit"):
				camera_controller.orbit(delta.x * 0.005, delta.y * 0.005)
			last_camera_pos = event.position

func _is_point_in_joystick(screen_pos: Vector2) -> bool:
	var rect = joystick_bg.get_rect()
	# Convert screen position to local coordinates
	var canvas_transform = get_viewport().get_canvas_transform()
	var local_pos = canvas_transform.affine_inverse() * screen_pos
	return rect.has_point(local_pos)

func _is_point_in_camera_zone(screen_pos: Vector2) -> bool:
	var rect = camera_zone.get_rect()
	var canvas_transform = get_viewport().get_canvas_transform()
	var local_pos = canvas_transform.affine_inverse() * screen_pos
	return rect.has_point(local_pos)

func _get_joystick_local_pos(screen_pos: Vector2) -> Vector2:
	var rect = joystick_bg.get_rect()
	var canvas_transform = get_viewport().get_canvas_transform()
	var local_pos = canvas_transform.affine_inverse() * screen_pos
	var center = rect.position + rect.size * 0.5
	return local_pos - center

func _update_joystick_visual(screen_pos: Vector2) -> void:
	var local = _get_joystick_local_pos(screen_pos)
	var max_radius = joystick_bg.get_rect().size.x * 0.5 - joystick_stick.get_rect().size.x * 0.5
	local = local.limit_length(max_radius)
	joystick_stick.position = local

func _reset_joystick_visual() -> void:
	joystick_stick.position = Vector2.ZERO

# Button handlers
func _on_dodge_pressed() -> void:
	# Simulate dodge action press
	Input.action_press(InputManager.ACTION_DODGE)
	call_deferred("_release_dodge")

func _release_dodge() -> void:
	Input.action_release(InputManager.ACTION_DODGE)

func _on_attack_pressed() -> void:
	Input.action_press(InputManager.ACTION_ATTACK_LIGHT)
	call_deferred("_release_attack")

func _release_attack() -> void:
	Input.action_release(InputManager.ACTION_ATTACK_LIGHT)

func _on_block_down() -> void:
	block_held = true
	Input.action_press(InputManager.ACTION_BLOCK)

func _on_block_up() -> void:
	block_held = false
	Input.action_release(InputManager.ACTION_BLOCK)

func _on_interact_pressed() -> void:
	Input.action_press(InputManager.ACTION_INTERACT)
	call_deferred("_release_interact")

func _release_interact() -> void:
	Input.action_release(InputManager.ACTION_INTERACT)

# Show/hide for different game states
func show_controls() -> void:
	visible = true

func hide_controls() -> void:
	visible = false
	# Release any held inputs
	if block_held:
		_on_block_up()
