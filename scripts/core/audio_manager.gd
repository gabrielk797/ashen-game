extends Node

## AudioManager - Centralized audio management
## FASE 0: Basic structure for future audio implementation

class_name AudioManager

# Bus names
const BUS_MASTER = "Master"
const BUS_MUSIC = "Music"
const BUS_SFX = "SFX"
const BUS_AMBIENCE = "Ambience"
const BUS_UI = "UI"
const BUS_VOICE = "Voice"

# Volume settings (0.0 to 1.0)
var master_volume: float = 1.0
var music_volume: float = 0.7
var sfx_volume: float = 1.0
var ambience_volume: float = 0.6
var ui_volume: float = 0.8
var voice_volume: float = 1.0

# Current music tracking
var current_music: AudioStreamPlayer = null
var current_music_path: String = ""
var music_fade_duration: float = 2.0

func _ready() -> void:
	_ensure_buses()
	print("[ASHEN] AudioManager initialized")

func _ensure_buses() -> void:
	# Create audio buses at runtime if they don't exist in Project Settings
	var bus_layout = [
		BUS_MASTER,
		BUS_MUSIC,
		BUS_SFX,
		BUS_AMBIENCE,
		BUS_UI,
		BUS_VOICE
	]
	
	for bus_name in bus_layout:
		var bus_index = AudioServer.get_bus_index(bus_name)
		if bus_index == -1:
			# Bus doesn't exist, create it
			var new_index = AudioServer.get_bus_count()
			AudioServer.add_bus(new_index)
			AudioServer.set_bus_name(new_index, bus_name)
			print("[ASHEN] Created audio bus: ", bus_name, " at index ", new_index)
	
	# Set initial volumes for all buses
	set_master_volume(master_volume)
	set_music_volume(music_volume)
	set_sfx_volume(sfx_volume)
	set_ambience_volume(ambience_volume)
	set_ui_volume(ui_volume)
	set_voice_volume(voice_volume)

func set_master_volume(volume: float) -> void:
	master_volume = clamp(volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_MASTER), linear_to_db(master_volume))

func set_music_volume(volume: float) -> void:
	music_volume = clamp(volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_MUSIC), linear_to_db(music_volume))

func set_sfx_volume(volume: float) -> void:
	sfx_volume = clamp(volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_SFX), linear_to_db(sfx_volume))

func set_ambience_volume(volume: float) -> void:
	ambience_volume = clamp(volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_AMBIENCE), linear_to_db(ambience_volume))

func set_ui_volume(volume: float) -> void:
	ui_volume = clamp(volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_UI), linear_to_db(ui_volume))

func set_voice_volume(volume: float) -> void:
	voice_volume = clamp(volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_VOICE), linear_to_db(voice_volume))

func get_master_volume() -> float:
	return master_volume

func get_music_volume() -> float:
	return music_volume

func get_sfx_volume() -> float:
	return sfx_volume

func get_ambience_volume() -> float:
	return ambience_volume

func get_ui_volume() -> float:
	return ui_volume

func get_voice_volume() -> float:
	return voice_volume

func play_music(music_path: String, fade_in: float = -1.0) -> void:
	if current_music_path == music_path and current_music and current_music.playing:
		return
	
	stop_music(fade_in if fade_in >= 0 else music_fade_duration)
	
	var stream = load(music_path)
	if not stream:
		push_error("[ASHEN] Failed to load music: ", music_path)
		return
	
	current_music = AudioStreamPlayer.new()
	current_music.stream = stream
	current_music.bus = BUS_MUSIC
	current_music.autoplay = false
	add_child(current_music)
	current_music.play()
	current_music_path = music_path
	
	if fade_in > 0:
		_fade_bus(BUS_MUSIC, -80.0, linear_to_db(music_volume), fade_in)

func stop_music(fade_out: float = -1.0) -> void:
	if current_music:
		var duration = fade_out if fade_out >= 0 else music_fade_duration
		if duration > 0:
			_fade_bus(BUS_MUSIC, linear_to_db(music_volume), -80.0, duration).finished.connect(_on_music_fade_finished.bind(current_music))
		else:
			current_music.stop()
			current_music.queue_free()
			current_music = null
			current_music_path = ""

func _on_music_fade_finished(player: AudioStreamPlayer) -> void:
	if player == current_music:
		player.stop()
		player.queue_free()
		current_music = null
		current_music_path = ""

func play_sfx(sfx_path: String, position: Vector3 = Vector3.ZERO, volume_db: float = 0.0, pitch_scale: float = 1.0) -> AudioStreamPlayer3D:
	var stream = load(sfx_path)
	if not stream:
		push_error("[ASHEN] Failed to load SFX: ", sfx_path)
		return null
	
	var player = AudioStreamPlayer3D.new()
	player.stream = stream
	player.bus = BUS_SFX
	player.position = position
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale
	player.autoplay = false
	add_child(player)
	player.play()
	
	# Auto-free when finished
	player.finished.connect(player.queue_free.bind())
	return player

func play_sfx_2d(sfx_path: String, volume_db: float = 0.0, pitch_scale: float = 1.0) -> AudioStreamPlayer:
	var stream = load(sfx_path)
	if not stream:
		push_error("[ASHEN] Failed to load SFX: ", sfx_path)
		return null
	
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.bus = BUS_SFX
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale
	player.autoplay = false
	add_child(player)
	player.play()
	
	player.finished.connect(player.queue_free.bind())
	return player

func play_ambience(ambience_path: String, fade_in: float = 3.0) -> AudioStreamPlayer:
	var stream = load(ambience_path)
	if not stream:
		push_error("[ASHEN] Failed to load ambience: ", ambience_path)
		return null
	
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.bus = BUS_AMBIENCE
	player.autoplay = false
	add_child(player)
	player.play()
	
	if fade_in > 0:
		_fade_bus(BUS_AMBIENCE, -80.0, linear_to_db(ambience_volume), fade_in)
	
	return player

func play_ui_sound(sound_path: String, volume_db: float = 0.0) -> AudioStreamPlayer:
	var stream = load(sound_path)
	if not stream:
		push_error("[ASHEN] Failed to load UI sound: ", sound_path)
		return null
	
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.bus = BUS_UI
	player.volume_db = volume_db
	player.autoplay = false
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free.bind())
	return player

func _fade_bus(bus_name: String, from_db: float, to_db: float, duration: float) -> Tween:
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(AudioServer, "bus_volume_db:" + str(AudioServer.get_bus_index(bus_name)), to_db, duration)
	return tween

func pause_all() -> void:
	print("[ASHEN] Audio paused")

func resume_all() -> void:
	print("[ASHEN] Audio resumed")

# Helper for linear to dB conversion
static func linear_to_db(linear: float) -> float:
	if linear <= 0.0:
		return -80.0
	return 20.0 * log(linear) / log(10.0)

# Helper for dB to linear conversion
static func db_to_linear(db: float) -> float:
	return pow(10.0, db / 20.0)
