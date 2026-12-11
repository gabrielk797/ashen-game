extends Node

## SaveManager - Save/load system for ASHEN
## FASE 0: Basic structure with JSON serialization

class_name SaveManager

signal save_completed(slot: int, success: bool)
signal load_completed(slot: int, success: bool)
signal save_deleted(slot: int)

const SAVE_DIR = "user://saves/"
const SAVE_EXTENSION = ".save"
const CURRENT_SAVE_VERSION = 1
const MAX_SAVE_SLOTS = 10

var current_slot: int = -1

func _ready() -> void:
	_ensure_save_dir()
	print("[ASHEN] SaveManager initialized")

func _ensure_save_dir() -> void:
	var dir = DirAccess.open(SAVE_DIR)
	if not dir:
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func _get_save_path(slot: int) -> String:
	return "%s/save_slot_%02d%s" % [SAVE_DIR, slot, SAVE_EXTENSION]

func _get_meta_path(slot: int) -> String:
	return "%s/save_slot_%02d.meta" % [SAVE_DIR, slot]

func save_game(slot: int, game_data: Dictionary) -> bool:
	if slot < 0 or slot >= MAX_SAVE_SLOTS:
		push_error("[ASHEN] Invalid save slot: ", slot)
		save_completed.emit(slot, false)
		return false
	
	var save_data = {
		"version": CURRENT_SAVE_VERSION,
		"timestamp": Time.get_unix_time_from_system(),
		"timestamp_iso": Time.get_datetime_string_from_system(),
		"game_data": game_data
	}
	
	var json_string = JSON.stringify(save_data, "\t")
	var path = _get_save_path(slot)
	
	var file = FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_error("[ASHEN] Failed to open save file for writing: ", path)
		save_completed.emit(slot, false)
		return false
	
	file.store_string(json_string)
	file.close()
	
	# Save metadata separately for quick listing
	var meta = {
		"slot": slot,
		"timestamp": save_data["timestamp"],
		"timestamp_iso": save_data["timestamp_iso"],
		"version": CURRENT_SAVE_VERSION
	}
	
	var meta_file = FileAccess.open(_get_meta_path(slot), FileAccess.WRITE)
	if meta_file:
		meta_file.store_string(JSON.stringify(meta))
		meta_file.close()
	
	current_slot = slot
	print("[ASHEN] Game saved to slot ", slot)
	save_completed.emit(slot, true)
	return true

func load_game(slot: int) -> Dictionary:
	if slot < 0 or slot >= MAX_SAVE_SLOTS:
		push_error("[ASHEN] Invalid save slot: ", slot)
		load_completed.emit(slot, false)
		return {}
	
	var path = _get_save_path(slot)
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		push_error("[ASHEN] Save file not found: ", path)
		load_completed.emit(slot, false)
		return {}
	
	var json_string = file.get_as_text()
	file.close()
	
	var parse_result = JSON.parse_string(json_string)
	if parse_result.error != OK:
		push_error("[ASHEN] Failed to parse save file: ", parse_result.error_string)
		load_completed.emit(slot, false)
		return {}
	
	var save_data = parse_result.value
	if save_data["version"] != CURRENT_SAVE_VERSION:
		push_warning("[ASHEN] Save version mismatch: ", save_data["version"], " vs ", CURRENT_SAVE_VERSION)
		# Could add migration logic here
	
	current_slot = slot
	print("[ASHEN] Game loaded from slot ", slot)
	load_completed.emit(slot, true)
	return save_data["game_data"]

func delete_save(slot: int) -> bool:
	if slot < 0 or slot >= MAX_SAVE_SLOTS:
		return false
	
	var save_path = _get_save_path(slot)
	var meta_path = _get_meta_path(slot)
	
	var deleted = false
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
		deleted = true
	
	if FileAccess.file_exists(meta_path):
		DirAccess.remove_absolute(meta_path)
		deleted = true
	
	if deleted and current_slot == slot:
		current_slot = -1
	
	if deleted:
		save_deleted.emit(slot)
	
	return deleted

func list_saves() -> Array[Dictionary]:
	var saves = []
	
	for i in range(MAX_SAVE_SLOTS):
		var meta_path = _get_meta_path(i)
		if FileAccess.file_exists(meta_path):
			var file = FileAccess.open(meta_path, FileAccess.READ)
			if file:
				var json_string = file.get_as_text()
				file.close()
				
				var parse_result = JSON.parse_string(json_string)
				if parse_result.error == OK:
					saves.append(parse_result.value)
	
	# Sort by timestamp, newest first
	var i = 0
	while i < saves.size():
		var j = i + 1
		while j < saves.size():
			if saves[j]["timestamp"] > saves[i]["timestamp"]:
				var tmp = saves[i]
				saves[i] = saves[j]
				saves[j] = tmp
			j += 1
		i += 1
	return saves

func has_save(slot: int) -> bool:
	return FileAccess.file_exists(_get_save_path(slot))

func get_current_slot() -> int:
	return current_slot

func quick_save(game_data: Dictionary) -> bool:
	if current_slot >= 0:
		return save_game(current_slot, game_data)
	return false

func quick_load() -> Dictionary:
	if current_slot >= 0:
		return load_game(current_slot)
	return {}

# Data structure helpers for game systems
static func create_empty_game_data() -> Dictionary:
	return {
		"player": {
			"position": vector3_to_array(Vector3.ZERO),
			"rotation": vector3_to_array(Vector3.ZERO),
			"stats": {},
			"inventory": [],
			"equipment": {},
			"bonfire_last": ""
		},
		"world": {
			"current_scene": "",
			"flags": {},
			"enemies_defeated": [],
			"items_collected": []
		},
		"progress": {
			"playtime": 0.0,
			"deaths": 0,
			"bonfires_lit": []
		}
	}

# Vector3 serialization helpers for JSON compatibility
static func vector3_to_array(v: Vector3) -> Array[float]:
	return [v.x, v.y, v.z]

static func array_to_vector3(arr: Array) -> Vector3:
	if arr.size() >= 3:
		return Vector3(arr[0], arr[1], arr[2])
	return Vector3.ZERO
