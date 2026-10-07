extends Node

const SETTINGS_PATH := "user://settings.cfg"
signal quest_updated
signal quest_completed
signal badge_unlocked(island: String)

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
var sound_volume: float = 1.0
var music_volume: float = 1.0
var battle_stats: Array = []
var battle_return_scene: String = "" 
var safe_zone_intro_seen: bool = false
var terms_and_conditions_seen: bool = false

var addition_island_welcomed := false
var addition_island_started := false
var easy_addling_defeated_count: int = 0
var medium_addling_defeated_count: int = 0
var hard_addling_defeated_count: int = 0

var subtraction_island_welcomed := false
var multiplication_island_welcomed := false
var division_island_welcomed := false
var fraction_island_welcomed := false
var geometry_island_welcomed := false

const SAFE_ZONE_SCENE_PATH := "res://scenes/objects/Maps/Numerina Village/safe_zone.tscn"
const TRIAL_SIGN_TARGET_POSITION := Vector2(24, 288)
const CHAPTER_1_SIGN_TARGET_POSITION := Vector2(0, -568)

var quest_marker_ref: Node = null
var quest_marker_target_scene: String = SAFE_ZONE_SCENE_PATH
var quest_marker_target_position: Vector2 = TRIAL_SIGN_TARGET_POSITION
var pending_badge_unlocks: Array[String] = []
var subject_records: Dictionary = {
	"addition_easy": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"addition_medium": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"addition_hard": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"division_easy": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"division_medium": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"division_hard": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"fractions_easy": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"fractions_medium": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"fractions_hard": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"geometry_easy": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"geometry_medium": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"geometry_hard": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"multiplication_easy": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"multiplication_medium": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"multiplication_hard": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"subtraction_easy": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"subtraction_medium": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 },
	"subtraction_hard": { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 }
}

var island_correct_answers: int = 0
var island_total_questions: int = 0
var island_hints_used: int = 0
var island_timeouts: int = 0
var island_time_taken: float = 0.0
var island_stars: int = 0
var island_time: float = 0.0
var island_algemon_total: int = 0

## Stores the island quest that is running now.
var current_quest: Dictionary = {}
## Stores finished island quests for results and replay checks.
var completed_quests: Dictionary = {}

## Used when an island does not give its own target numbers.
const DEFAULT_QUEST_TARGETS := {
	"easy": 5,
	"medium": 3,
	"hard": 2
}

const ISLAND_QUEST_NAMES := {
	"Addition": "Defeat addlings",
	"Subtraction": "Defeat subtrons",
	"Multiplication": "Defeat multiplugs",
	"Division": "Defeat dividors",
	"Fraction": "Defeat fracturs",
	"Fractions": "Defeat fracturs",
	"Geometry": "Defeat geomons"
}

# Playtime
var total_playtime_seconds: float = 0.0
var _session_start_time: float = 0.0

func _ready() -> void:
	_session_start_time = Time.get_ticks_msec() / 1000.0
	get_tree().node_added.connect(_on_node_added)
	_load_terms_seen()
	SaveManager.load_save()
	call_deferred("apply_audio_settings")

func _load_terms_seen() -> void:
	var config = ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		terms_and_conditions_seen = config.get_value("player", "terms_seen", false)

func mark_terms_seen() -> void:
	terms_and_conditions_seen = true
	var config = ConfigFile.new()
	config.load(SETTINGS_PATH) # keep any other saved settings
	config.set_value("player", "terms_seen", true)
	config.save(SETTINGS_PATH)

func set_quest_marker_target(scene_path: String, target_position: Vector2) -> void:
	quest_marker_target_scene = scene_path
	quest_marker_target_position = target_position
	if is_instance_valid(quest_marker_ref) and quest_marker_ref.has_method("set_quest_target"):
		quest_marker_ref.set_quest_target(scene_path, target_position)

func clear_quest_marker_target() -> void:
	set_quest_marker_target("", Vector2.ZERO)
	
func reset_save_data() -> void:
	last_scene = ""
	last_position = Vector2.ZERO
	algemon_position = Vector2.ZERO
	algemon_defeated = false
	defeated_algemon_positions = []
	battle_file = ""
	algemon_states = {}
	algemon_id = []
	algemon_defeated_count = 0
	algemon_path = ""
	defeated_algemon_ids = []
	signage_survivors = {}
	current_island = "numerina"
	defeated_slime_positions = []
	sound_volume = 1.0
	music_volume = 1.0
	battle_stats = []
	battle_return_scene = ""
	safe_zone_intro_seen = false
	addition_island_welcomed = false
	addition_island_started = false
	easy_addling_defeated_count = 0
	medium_addling_defeated_count = 0
	hard_addling_defeated_count = 0
	subtraction_island_welcomed = false
	multiplication_island_welcomed = false
	division_island_welcomed = false
	fraction_island_welcomed = false
	geometry_island_welcomed = false
	set_quest_marker_target(SAFE_ZONE_SCENE_PATH, TRIAL_SIGN_TARGET_POSITION)
	pending_badge_unlocks = []
	for subject in subject_records:
		subject_records[subject] = { "correct": 0, "total": 0, "hints": 0, "timeouts": 0, "time": 0.0 }
	island_correct_answers = 0
	island_total_questions = 0
	island_hints_used = 0
	island_timeouts = 0
	island_time_taken = 0.0
	island_stars = 0
	island_time = 0.0
	island_algemon_total = 0
	current_quest = {}
	completed_quests = {}
	unlocked_badges = {
		"Addition": false,
		"Subtraction": false,
		"Multiplication": false,
		"Division": false,
		"Fraction": false,
		"Geometry": false,
	}
	total_playtime_seconds = 0.0
	_session_start_time = Time.get_ticks_msec() / 1000.0
	apply_audio_settings()

func get_total_playtime() -> float:
	return total_playtime_seconds + (Time.get_ticks_msec() / 1000.0 - _session_start_time)

func apply_audio_settings() -> void:
	for player in get_tree().get_nodes_in_group("music"):
		_apply_audio_to_node(player)
	for player in get_tree().get_nodes_in_group("sound"):
		_apply_audio_to_node(player)

func _on_node_added(node: Node) -> void:
	call_deferred("_apply_audio_to_node", node)

func _apply_audio_to_node(node: Node) -> void:
	if not is_instance_valid(node):
		return
	if not (node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D):
		return
	if node.is_in_group("music"):
		node.volume_db = linear_to_db(music_volume)
	elif node.is_in_group("sound"):
		node.volume_db = linear_to_db(sound_volume)

func format_playtime(seconds: float) -> String:
	var h = int(seconds / 3600)
	var m = int(fmod(seconds, 3600) / 60)
	var s = int(fmod(seconds, 60))
	return "%02d:%02d:%02d" % [h, m, s]

func get_quest_name(island: String = "") -> String:
	if island == "":
		island = current_island
	return ISLAND_QUEST_NAMES.get(island, "Defeat Algemons")

## Starts a new island quest and resets result numbers.
func start_island_quest(island: String, targets: Dictionary = {}) -> void:
	current_island = island
	if current_quest.get("active", false) and current_quest.get("island", "") == island:
		quest_updated.emit()
		return
	if targets.is_empty():
		targets = DEFAULT_QUEST_TARGETS.duplicate(true)

	current_quest = {
		"island": island,
		"name": get_quest_name(island),
		"active": true,
		"completed": false,
		"started_at": Time.get_unix_time_from_system(),
		"finished_at": 0,
		"targets": targets.duplicate(true),
		"progress": {
			"easy": 0,
			"medium": 0,
			"hard": 0
		}
	}

	island_correct_answers = 0
	island_total_questions = 0
	island_hints_used = 0
	island_timeouts = 0
	island_time_taken = 0.0
	island_stars = 0
	island_time = 0.0
	quest_updated.emit()

func has_active_quest_for_island(island: String = "") -> bool:
	if island == "":
		island = current_island
	return current_quest.get("active", false) and current_quest.get("island", "") == island

## Adds one defeated Algemon to the quest progress.
func record_quest_defeat(difficulty: String) -> void:
	if not current_quest.get("active", false) or current_quest.get("completed", false):
		return

	difficulty = difficulty.to_lower()
	var progress: Dictionary = current_quest.get("progress", {})
	var targets: Dictionary = current_quest.get("targets", DEFAULT_QUEST_TARGETS)
	if not targets.has(difficulty):
		return

	progress[difficulty] = min(int(progress.get(difficulty, 0)) + 1, int(targets[difficulty]))
	current_quest["progress"] = progress
	quest_updated.emit()

func record_quest_defeat_from_battle_file() -> void:
	var parts = battle_file.split("/")
	if parts.size() < 2:
		return
	record_quest_defeat(parts[1].split("_")[0])

func get_quest_progress(difficulty: String) -> int:
	return int(current_quest.get("progress", {}).get(difficulty, 0))

func get_quest_target(difficulty: String) -> int:
	return int(current_quest.get("targets", DEFAULT_QUEST_TARGETS).get(difficulty, 0))

func is_current_quest_complete() -> bool:
	if not current_quest.get("active", false):
		return false

	var targets: Dictionary = current_quest.get("targets", DEFAULT_QUEST_TARGETS)
	var progress: Dictionary = current_quest.get("progress", {})
	for difficulty in targets.keys():
		if int(progress.get(difficulty, 0)) < int(targets[difficulty]):
			return false
	return true

## Marks the quest complete and prepares the result data.
func finish_current_quest() -> bool:
	if not is_current_quest_complete() or current_quest.get("completed", false):
		return false

	current_quest["active"] = false
	current_quest["completed"] = true
	current_quest["finished_at"] = Time.get_unix_time_from_system()
	island_time = island_time_taken
	island_algemon_total = get_quest_target("easy") + get_quest_target("medium") + get_quest_target("hard")
	island_stars = _calculate_island_stars()
	current_quest["results"] = {
		"correct_answers": island_correct_answers,
		"total_questions": island_total_questions,
		"hints_used": island_hints_used,
		"timeouts": island_timeouts,
		"time_taken": island_time_taken,
		"stars": island_stars
	}
	completed_quests[current_quest.get("island", current_island)] = current_quest.duplicate(true)
	quest_completed.emit()
	quest_updated.emit()
	return true

func _calculate_island_stars() -> int:
	if island_total_questions <= 0:
		return 1

	var accuracy = float(island_correct_answers) / float(island_total_questions)
	if accuracy >= 0.9:
		return 3
	if accuracy >= 0.7:
		return 2
	return 1
var unlocked_badges: Dictionary = {
	"Addition": false,
	"Subtraction": false,
	"Multiplication": false,
	"Division": false,
	"Fraction": false,
	"Geometry": false,
}

func unlock_badge(island: String) -> void:
	if unlocked_badges.has(island) and not unlocked_badges[island]:
		unlocked_badges[island] = true
		pending_badge_unlocks.append(island)
		SaveManager.save()
		badge_unlocked.emit(island)

func is_badge_unlocked(island: String) -> bool:
	return unlocked_badges.get(island, false)
	
var scene_to_island := {
	"res://scenes/objects/Maps/islands/addition_island.tscn": "Addition",
	"res://scenes/objects/Maps/islands/division_island.tscn": "Division",
	"res://scenes/objects/Maps/islands/fraction_island.tscn": "Fraction",
	"res://scenes/objects/Maps/islands/geometry_island.tscn": "Geometry",
	"res://scenes/objects/Maps/islands/multiplication_island.tscn": "Multiplication",
	"res://scenes/objects/Maps/islands/subtraction_island.tscn": "Subtraction",  # add once created
}

func get_current_island() -> String:
	var path = Engine.get_main_loop().current_scene.scene_file_path
	return scene_to_island.get(path, "")
