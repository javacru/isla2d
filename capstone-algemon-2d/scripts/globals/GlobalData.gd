extends Node

var last_scene: String = ""
var last_position: Vector2 = Vector2.ZERO
var algemon_position: Vector2 = Vector2.ZERO
var algemon_defeated: bool = false
var defeated_algemon_positions: Array = []
var battle_file: String = ""
var algemon_states: Dictionary = {}
var algemon_id: Array = []
var algemon_defeated_count: int = 0
var algemon_path: String = ""
var defeated_algemon_ids: Array = []
var signage_survivors: Dictionary = {}
var current_island: String = "numerina"
var defeated_slime_positions: Array = []
var tts_enabled: bool = true
var sound_volume: float = 1.0
var music_volume: float = 1.0
var battle_stats: Array = []

# Playtime
var total_playtime_seconds: float = 0.0
var _session_start_time: float = 0.0

func _ready() -> void:
	_session_start_time = Time.get_ticks_msec() / 1000.0
	SaveManager.load_save()

func get_total_playtime() -> float:
	return total_playtime_seconds + (Time.get_ticks_msec() / 1000.0 - _session_start_time)

func format_playtime(seconds: float) -> String:
	var h = int(seconds / 3600)
	var m = int(fmod(seconds, 3600) / 60)
	var s = int(fmod(seconds, 60))
	return "%02d:%02d:%02d" % [h, m, s]
