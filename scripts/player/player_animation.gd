extends Node

## PlayerAnimation - Animation handling for ASHEN player
## Manages AnimationPlayer and state transitions

class_name PlayerAnimation

@onready var animation_player: AnimationPlayer = get_parent().get_node("AnimationPlayer")
@onready var player_controller: PlayerController = get_parent().get_node("PlayerController")
@onready var mesh: MeshInstance3D = get_parent().get_node("Mesh")

# Animation names
const ANIM_IDLE = "idle"
const ANIM_WALK = "walk"
const ANIM_RUN = "run"
const ANIM_JUMP_START = "jump_start"
const ANIM_JUMP_LOOP = "jump_loop"
const ANIM_LAND = "land"
const ANIM_ATTACK_LIGHT = "attack_light"
const ANIM_DODGE = "dodge"
const ANIM_BLOCK = "block"

# State
var current_state: String = ANIM_IDLE
var previous_state: String = ANIM_IDLE

func _ready() -> void:
	_create_default_animations()
	animation_player.play(ANIM_IDLE)
	print("[ASHEN] PlayerAnimation initialized")

func _physics_process(delta: float) -> void:
	_update_animation_state()

func _euler_to_quat(euler: Vector3) -> Quaternion:
	var q = Quaternion.IDENTITY
	q = q * Quaternion(Vector3.RIGHT, deg_to_rad(euler.x))
	q = q * Quaternion(Vector3.UP, deg_to_rad(euler.y))
	q = q * Quaternion(Vector3.FORWARD, deg_to_rad(euler.z))
	return q

func _create_default_animations() -> void:
	# Create basic procedural animations since we don't have imported models yet
	
	# IDLE - slight breathing motion
	var idle_anim = Animation.new()
	idle_anim.length = 4.0
	idle_anim.loop_mode = Animation.LOOP_MODE_LINEAR
	
	var track_idx = idle_anim.add_track(Animation.TYPE_ROTATION_3D)
	idle_anim.track_set_path(track_idx, "Mesh:rotation")
	idle_anim.rotation_track_insert_key(track_idx, 0.0, _euler_to_quat(Vector3(0, 0, 0)))
	idle_anim.rotation_track_insert_key(track_idx, 2.0, _euler_to_quat(Vector3(1.0, 0, 0.5)))
	idle_anim.rotation_track_insert_key(track_idx, 4.0, _euler_to_quat(Vector3(0, 0, 0)))
	animation_player.add_animation(ANIM_IDLE, idle_anim)
	
	# WALK - leg swing motion
	var walk_anim = Animation.new()
	walk_anim.length = 0.8
	walk_anim.loop_mode = Animation.LOOP_MODE_LINEAR
	
	track_idx = walk_anim.add_track(Animation.TYPE_ROTATION_3D)
	walk_anim.track_set_path(track_idx, "Mesh:rotation")
	walk_anim.rotation_track_insert_key(track_idx, 0.0, _euler_to_quat(Vector3(-10, 0, 0)))
	walk_anim.rotation_track_insert_key(track_idx, 0.4, _euler_to_quat(Vector3(10, 0, 0)))
	walk_anim.rotation_track_insert_key(track_idx, 0.8, _euler_to_quat(Vector3(-10, 0, 0)))
	animation_player.add_animation(ANIM_WALK, walk_anim)
	
	# RUN - faster leg swing
	var run_anim = Animation.new()
	run_anim.length = 0.5
	run_anim.loop_mode = Animation.LOOP_MODE_LINEAR
	
	track_idx = run_anim.add_track(Animation.TYPE_ROTATION_3D)
	run_anim.track_set_path(track_idx, "Mesh:rotation")
	run_anim.rotation_track_insert_key(track_idx, 0.0, _euler_to_quat(Vector3(-20, 0, 0)))
	run_anim.rotation_track_insert_key(track_idx, 0.25, _euler_to_quat(Vector3(20, 0, 0)))
	run_anim.rotation_track_insert_key(track_idx, 0.5, _euler_to_quat(Vector3(-20, 0, 0)))
	animation_player.add_animation(ANIM_RUN, run_anim)
	
	# JUMP START
	var jump_start_anim = Animation.new()
	jump_start_anim.length = 0.2
	jump_start_anim.loop_mode = Animation.LOOP_MODE_DISABLED
	
	track_idx = jump_start_anim.add_track(Animation.TYPE_ROTATION_3D)
	jump_start_anim.track_set_path(track_idx, "Mesh:rotation")
	jump_start_anim.rotation_track_insert_key(track_idx, 0.0, _euler_to_quat(Vector3(0, 0, 0)))
	jump_start_anim.rotation_track_insert_key(track_idx, 0.2, _euler_to_quat(Vector3(-30, 0, 0)))
	animation_player.add_animation(ANIM_JUMP_START, jump_start_anim)
	
	# JUMP LOOP
	var jump_loop_anim = Animation.new()
	jump_loop_anim.length = 1.0
	jump_loop_anim.loop_mode = Animation.LOOP_MODE_LINEAR
	
	track_idx = jump_loop_anim.add_track(Animation.TYPE_ROTATION_3D)
	jump_loop_anim.track_set_path(track_idx, "Mesh:rotation")
	jump_loop_anim.rotation_track_insert_key(track_idx, 0.0, _euler_to_quat(Vector3(-30, 0, 0)))
	jump_loop_anim.rotation_track_insert_key(track_idx, 1.0, _euler_to_quat(Vector3(-30, 0, 0)))
	animation_player.add_animation(ANIM_JUMP_LOOP, jump_loop_anim)
	
	# LAND
	var land_anim = Animation.new()
	land_anim.length = 0.3
	land_anim.loop_mode = Animation.LOOP_MODE_DISABLED
	
	track_idx = land_anim.add_track(Animation.TYPE_ROTATION_3D)
	land_anim.track_set_path(track_idx, "Mesh:rotation")
	land_anim.rotation_track_insert_key(track_idx, 0.0, _euler_to_quat(Vector3(-30, 0, 0)))
	land_anim.rotation_track_insert_key(track_idx, 0.15, _euler_to_quat(Vector3(10, 0, 0)))
	land_anim.rotation_track_insert_key(track_idx, 0.3, _euler_to_quat(Vector3(0, 0, 0)))
	animation_player.add_animation(ANIM_LAND, land_anim)
	
	# ATTACK LIGHT
	var attack_anim = Animation.new()
	attack_anim.length = 0.6
	attack_anim.loop_mode = Animation.LOOP_MODE_DISABLED
	
	track_idx = attack_anim.add_track(Animation.TYPE_ROTATION_3D)
	attack_anim.track_set_path(track_idx, "Sword:rotation")
	attack_anim.rotation_track_insert_key(track_idx, 0.0, _euler_to_quat(Vector3(0, 0, 0)))
	attack_anim.rotation_track_insert_key(track_idx, 0.15, _euler_to_quat(Vector3(-90, 0, 45)))
	attack_anim.rotation_track_insert_key(track_idx, 0.4, _euler_to_quat(Vector3(0, 0, 0)))
	animation_player.add_animation(ANIM_ATTACK_LIGHT, attack_anim)
	
	# DODGE
	var dodge_anim = Animation.new()
	dodge_anim.length = 0.5
	dodge_anim.loop_mode = Animation.LOOP_MODE_DISABLED
	
	track_idx = dodge_anim.add_track(Animation.TYPE_ROTATION_3D)
	dodge_anim.track_set_path(track_idx, "Mesh:rotation")
	dodge_anim.rotation_track_insert_key(track_idx, 0.0, _euler_to_quat(Vector3(0, 0, 0)))
	dodge_anim.rotation_track_insert_key(track_idx, 0.15, _euler_to_quat(Vector3(0, 0, -30)))
	dodge_anim.rotation_track_insert_key(track_idx, 0.5, _euler_to_quat(Vector3(0, 0, 0)))
	animation_player.add_animation(ANIM_DODGE, dodge_anim)
	
	# BLOCK
	var block_anim = Animation.new()
	block_anim.length = 0.2
	block_anim.loop_mode = Animation.LOOP_MODE_LINEAR
	
	track_idx = block_anim.add_track(Animation.TYPE_ROTATION_3D)
	block_anim.track_set_path(track_idx, "Shield:rotation")
	block_anim.rotation_track_insert_key(track_idx, 0.0, _euler_to_quat(Vector3(0, 0, 0)))
	block_anim.rotation_track_insert_key(track_idx, 0.2, _euler_to_quat(Vector3(-10, 0, 0)))
	animation_player.add_animation(ANIM_BLOCK, block_anim)

func _update_animation_state() -> void:
	var is_on_floor = (get_parent() as CharacterBody3D).is_on_floor()
	var speed = player_controller.get_speed()
	var velocity = player_controller.get_velocity()
	var is_running = player_controller.is_running()
	var is_moving = player_controller.is_moving()
	
	# Determine target animation
	var target_anim = ANIM_IDLE
	
	if not is_on_floor:
		if velocity.y > 0.5:
			target_anim = ANIM_JUMP_START
		else:
			target_anim = ANIM_JUMP_LOOP
	elif is_moving:
		target_anim = ANIM_RUN if is_running else ANIM_WALK
	else:
		target_anim = ANIM_IDLE
	
	# Handle action animations (priority over movement)
	if animation_player.current_animation in [ANIM_ATTACK_LIGHT, ANIM_DODGE, ANIM_BLOCK]:
		if not animation_player.is_playing():
			# Action finished, return to movement state
			animation_player.play(target_anim)
		return
	
	# Transition to target animation
	if target_anim != current_state:
		var blend_time = 0.15
		if current_state in [ANIM_JUMP_START, ANIM_JUMP_LOOP] and target_anim == ANIM_IDLE:
			# Land transition
			animation_player.play(ANIM_LAND)
			current_state = ANIM_LAND
		else:
			animation_player.play(target_anim, blend_time)
			current_state = target_anim

func play_attack_light() -> void:
	if animation_player.current_animation not in [ANIM_ATTACK_LIGHT, ANIM_DODGE]:
		animation_player.play(ANIM_ATTACK_LIGHT)
		current_state = ANIM_ATTACK_LIGHT

func play_dodge() -> void:
	if animation_player.current_animation not in [ANIM_ATTACK_LIGHT, ANIM_DODGE]:
		animation_player.play(ANIM_DODGE)
		current_state = ANIM_DODGE

func play_block() -> void:
	if animation_player.current_animation != ANIM_BLOCK:
		animation_player.play(ANIM_BLOCK)
		current_state = ANIM_BLOCK

func stop_block() -> void:
	if animation_player.current_animation == ANIM_BLOCK:
		_update_animation_state()
