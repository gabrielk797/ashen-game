extends Node

## Test Scene Controller
## Simple controller to verify scene rendering and basic functionality
## Not a gameplay script - only for FASE 0 verification

@onready var camera: Camera3D = get_tree().root.get_node("TestScene/Camera3D")
@onready var reference_cube: MeshInstance3D = get_tree().root.get_node("TestScene/ReferenceCube")
@onready var reference_sphere: MeshInstance3D = get_tree().root.get_node("TestScene/ReferenceSphere")
@onready var directional_light: DirectionalLight3D = get_tree().root.get_node("TestScene/DirectionalLight3D")

var rotation_speed := 0.5
var light_rotation_speed := 0.1
var time_accumulator := 0.0

func _ready() -> void:
	print("[ASHEN] Test Scene loaded successfully")
	print("[ASHEN] Renderer: ", RenderingServer.get_rendering_method())
	print("[ASHEN] Godot Version: ", Engine.get_version_info()["string"])
	
	# Verify critical nodes exist
	assert(camera != null, "Camera3D not found")
	assert(reference_cube != null, "ReferenceCube not found")
	assert(reference_sphere != null, "ReferenceSphere not found")
	assert(directional_light != null, "DirectionalLight3D not found")
	
	print("[ASHEN] All critical nodes verified")
	print("[ASHEN] Scene ready for rendering verification")

func _process(delta: float) -> void:
	time_accumulator += delta
	
	# Slowly rotate reference objects for visual verification
	if reference_cube:
		reference_cube.rotate_y(rotation_speed * delta)
	
	if reference_sphere:
		reference_sphere.rotate_x(rotation_speed * delta * 0.7)
		reference_sphere.rotate_z(rotation_speed * delta * 0.3)
	
	# Slowly rotate light direction for shadow verification
	if directional_light:
		directional_light.rotate_y(light_rotation_speed * delta)
	
	# Print status every 5 seconds
	if time_accumulator >= 5.0:
		time_accumulator = 0.0
		print("[ASHEN] Scene running - FPS: ", Performance.get_monitor(Performance.TIME_FPS))
		print("[ASHEN] Objects: ", RenderingServer.get_render_info(RenderingServer.INFO_OBJECTS_IN_FRAME))
		print("[ASHEN] Draw calls: ", RenderingServer.get_render_info(RenderingServer.INFO_DRAW_CALLS_IN_FRAME))
		print("[ASHEN] Vertices: ", RenderingServer.get_render_info(RenderingServer.INFO_VERTICES_IN_FRAME))

func _input(event: InputEvent) -> void:
	# Allow closing with Escape or back button
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_tree().quit()
	
	# Camera movement for testing (WASD + QE)
	if event is InputEventKey and event.pressed:
		var move_speed := 2.0
		var rot_speed := 0.02
		
		match event.keycode:
			KEY_W:
				camera.translate(Vector3(0, 0, -move_speed))
			KEY_S:
				camera.translate(Vector3(0, 0, move_speed))
			KEY_A:
				camera.translate(Vector3(-move_speed, 0, 0))
			KEY_D:
				camera.translate(Vector3(move_speed, 0, 0))
			KEY_Q:
				camera.translate(Vector3(0, move_speed, 0))
			KEY_E:
				camera.translate(Vector3(0, -move_speed, 0))
			KEY_UP:
				camera.rotate_x(-rot_speed)
			KEY_DOWN:
				camera.rotate_x(rot_speed)
			KEY_LEFT:
				camera.rotate_y(-rot_speed)
			KEY_RIGHT:
				camera.rotate_y(rot_speed)
			KEY_R:
				# Reset camera
				camera.transform = Transform3D(
					Vector3(0.9848077535629272, 0, -0.1736481785774231),
					Vector3(0, 1, 0),
					Vector3(0.1736481785774231, 0, 0.9848077535629272),
					Vector3(-2.5, 2.5, 3.5)
				)
			KEY_F1:
				# Print debug info
				print_debug_info()

func print_debug_info() -> void:
	print("=== ASHEN Debug Info ===")
	print("Camera Position: ", camera.global_position)
	print("Camera Rotation: ", camera.global_rotation_degrees)
	print("Light Direction: ", -directional_light.global_transform.basis.get_column(2))
	print("Objects in Frame: ", RenderingServer.get_render_info(RenderingServer.INFO_OBJECTS_IN_FRAME))
	print("Draw Calls: ", RenderingServer.get_render_info(RenderingServer.INFO_DRAW_CALLS_IN_FRAME))
	print("Vertices: ", RenderingServer.get_render_info(RenderingServer.INFO_VERTICES_IN_FRAME))
	print("Video Memory: ", OS.get_static_memory_usage_peak(), " KB")
	print("========================")
