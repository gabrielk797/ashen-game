extends Node

## GameManager - Core game state singleton
## FASE 0: Minimal implementation for project structure

class_name GameManager

signal game_paused
signal game_resumed
signal game_over

enum GameState {
	MAIN_MENU,
	PLAYING,
	PAUSED,
	GAME_OVER,
	LOADING
}

var current_state: GameState = GameState.MAIN_MENU

func _ready() -> void:
	print("[ASHEN] GameManager initialized")
	_set_process_mode(Node.PROCESS_MODE_ALWAYS)

func _init() -> void:
	# Called when autoloaded
	pass

func change_state(new_state: GameState) -> void:
	if current_state == new_state:
		return
	
	var old_state := current_state
	current_state = new_state
	
	match new_state:
		GameState.PAUSED:
			get_tree().paused = true
			game_paused.emit()
		GameState.PLAYING:
			if old_state == GameState.PAUSED:
				get_tree().paused = false
				game_resumed.emit()
		GameState.GAME_OVER:
			game_over.emit()
		_:
			pass
	
	print("[ASHEN] Game state: ", old_state, " -> ", new_state)

func is_playing() -> bool:
	return current_state == GameState.PLAYING

func is_paused() -> bool:
	return current_state == GameState.PAUSED

func toggle_pause() -> void:
	if current_state == GameState.PLAYING:
		change_state(GameState.PAUSED)
	elif current_state == GameState.PAUSED:
		change_state(GameState.PLAYING)
