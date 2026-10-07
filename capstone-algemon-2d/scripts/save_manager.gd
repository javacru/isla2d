extends Node

const SAVE_PATH_PREFIX = "user://savegame_"
const COLLECTION_ID = "saves"

## Saves progress locally and to cloud when logged in.
func save():
	var data = {
		"last_position": {
			"x": GlobalData.last_position.x,
			"y": GlobalData.last_position.y
		},
		"last_scene": GlobalData.last_scene,
		"algemon_defeated": GlobalData.algemon_defeated,
		"defeated_algemon_ids": GlobalData.defeated_algemon_ids,
		"defeated_algemon_positions": _serialize_positions(GlobalData.defeated_algemon_positions),
		"algemon_defeated_count": GlobalData.algemon_defeated_count,
		"battle_file": GlobalData.battle_file,
		"algemon_id": GlobalData.algemon_id,
		"algemon_path": GlobalData.algemon_path,
		"defeated_slime_positions": _serialize_positions(GlobalData.defeated_slime_positions),
		"current_island": GlobalData.current_island,
		"sound_volume": GlobalData.sound_volume,
		"music_volume": GlobalData.music_volume,
		"total_playtime_seconds": GlobalData.get_total_playtime(),
		"subject_records": GlobalData.subject_records,
		"current_quest": GlobalData.current_quest,
		"completed_quests": GlobalData.completed_quests,
		"island_correct_answers": GlobalData.island_correct_answers,
		"island_total_questions": GlobalData.island_total_questions,
		"island_hints_used": GlobalData.island_hints_used,
		"island_timeouts": GlobalData.island_timeouts,
		"island_time_taken": GlobalData.island_time_taken,
		"island_stars": GlobalData.island_stars,
		"island_time": GlobalData.island_time,
		"island_algemon_total": GlobalData.island_algemon_total,
		"safe_zone_intro_seen": GlobalData.safe_zone_intro_seen,
		"quest_marker_target_scene": GlobalData.quest_marker_target_scene,
		"quest_marker_target_position": {
			"x": GlobalData.quest_marker_target_position.x,
			"y": GlobalData.quest_marker_target_position.y
		},
		"unlocked_badges": GlobalData.unlocked_badges,
		"pending_badge_unlocks": GlobalData.pending_badge_unlocks,
		"addition_island_welcomed": GlobalData.addition_island_welcomed,
		"addition_island_started": GlobalData.addition_island_started,
		"subtraction_island_welcomed": GlobalData.subtraction_island_welcomed,
		"multiplication_island_welcomed": GlobalData.multiplication_island_welcomed,
		"division_island_welcomed": GlobalData.division_island_welcomed,
		"fraction_island_welcomed": GlobalData.fraction_island_welcomed,
		"geometry_island_welcomed": GlobalData.geometry_island_welcomed,
		"easy_addling_defeated_count": GlobalData.easy_addling_defeated_count,
		"medium_addling_defeated_count": GlobalData.medium_addling_defeated_count,
		"hard_addling_defeated_count": GlobalData.hard_addling_defeated_count,
	}

	_save_local(data)

	var auth = Firebase.Auth.auth
	if auth and auth.localid:
		var collection: FirestoreCollection = Firebase.Firestore.collection(COLLECTION_ID)
		await collection.set_doc(auth.localid, data)

## Loads cloud progress first, or local progress offline.
func load_save():
	GlobalData.reset_save_data()
	var auth = Firebase.Auth.auth
	if auth and auth.localid:
		await load_from_firestore()

func delete_save():
	var save_path = _get_save_path()
	if not save_path.is_empty() and FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)

func _save_local(data: Dictionary):
	var save_path = _get_save_path()
	if save_path.is_empty():
		return

	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func _load_local():
	var save_path = _get_save_path()
	if save_path.is_empty():
		return

	var file = FileAccess.open(save_path, FileAccess.READ)
	if not file:
		return

	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		_apply_save(parsed)

func _get_save_path() -> String:
	var auth = Firebase.Auth.auth
	if not auth or not auth.localid:
		return ""
	return "%s%s.json" % [SAVE_PATH_PREFIX, str(auth.localid).validate_filename()]

## Copies loaded save data back into the game state.
func _apply_save(data: Dictionary):
	GlobalData.last_position = Vector2(data["last_position"]["x"], data["last_position"]["y"])
	GlobalData.last_scene = data.get("last_scene", "")
	GlobalData.algemon_defeated = data.get("algemon_defeated", false)
	GlobalData.defeated_algemon_positions = _deserialize_positions(data.get("defeated_algemon_positions", []))
	GlobalData.algemon_defeated_count = data.get("algemon_defeated_count", 0)
	GlobalData.battle_file = data.get("battle_file", "")
	GlobalData.algemon_id = data.get("algemon_id", [])
	GlobalData.algemon_path = data.get("algemon_path", "")
	GlobalData.defeated_algemon_ids = data.get("defeated_algemon_ids", [])
	GlobalData.defeated_slime_positions = _deserialize_positions(data.get("defeated_slime_positions", []))
	GlobalData.current_island = data.get("current_island", "numerina")
	GlobalData.sound_volume = data.get("sound_volume", 1.0)
	GlobalData.music_volume = data.get("music_volume", 1.0)
	GlobalData.total_playtime_seconds = data.get("total_playtime_seconds", 0.0)
	GlobalData.current_quest = data.get("current_quest", {})
	GlobalData.completed_quests = data.get("completed_quests", {})
	GlobalData.subject_records = data.get("subject_records", {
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
	})
	GlobalData.island_correct_answers = data.get("island_correct_answers", 0)
	GlobalData.island_total_questions = data.get("island_total_questions", 0)
	GlobalData.island_hints_used = data.get("island_hints_used", 0)
	GlobalData.island_timeouts = data.get("island_timeouts", 0)
	GlobalData.island_time_taken = data.get("island_time_taken", 0.0)
	GlobalData.island_stars = data.get("island_stars", 0)
	GlobalData.island_time = data.get("island_time", 0.0)
	GlobalData.island_algemon_total = data.get("island_algemon_total", 0)
	GlobalData.safe_zone_intro_seen = data.get("safe_zone_intro_seen", false)
	var quest_marker_target_scene: String = data.get("quest_marker_target_scene", GlobalData.SAFE_ZONE_SCENE_PATH)
	var quest_marker_target_position: Dictionary = data.get("quest_marker_target_position", {})
	GlobalData.set_quest_marker_target(quest_marker_target_scene, Vector2(
		quest_marker_target_position.get("x", GlobalData.TRIAL_SIGN_TARGET_POSITION.x),
		quest_marker_target_position.get("y", GlobalData.TRIAL_SIGN_TARGET_POSITION.y)
	))
	GlobalData.unlocked_badges = data.get("unlocked_badges", {
		"Addition": false,
		"Subtraction": false,
		"Multiplication": false,
		"Division": false,
		"Fraction": false,
		"Geometry": false,
	})
	GlobalData.pending_badge_unlocks.clear()
	for island in data.get("pending_badge_unlocks", []):
		if island is String and island not in GlobalData.pending_badge_unlocks:
			GlobalData.pending_badge_unlocks.append(island)
	GlobalData.addition_island_welcomed = data.get("addition_island_welcomed", false)
	GlobalData.addition_island_started = data.get("addition_island_started", false)
	GlobalData.subtraction_island_welcomed = data.get("subtraction_island_welcomed", false)
	GlobalData.multiplication_island_welcomed = data.get("multiplication_island_welcomed", false)
	GlobalData.division_island_welcomed = data.get("division_island_welcomed", false)
	GlobalData.fraction_island_welcomed = data.get("fraction_island_welcomed", false)
	GlobalData.geometry_island_welcomed = data.get("geometry_island_welcomed", false)
	GlobalData.easy_addling_defeated_count = data.get("easy_addling_defeated_count", 0)
	GlobalData.medium_addling_defeated_count = data.get("medium_addling_defeated_count", 0)
	GlobalData.hard_addling_defeated_count = data.get("hard_addling_defeated_count", 0)
	GlobalData.apply_audio_settings()

func load_from_firestore():
	var auth = Firebase.Auth.auth
	if auth and auth.localid:
		var collection: FirestoreCollection = Firebase.Firestore.collection(COLLECTION_ID)
		var document = await collection.get_doc(auth.localid)
		if document and not document.keys().is_empty():
			_apply_save(document.get_unsafe_document())
		elif FileAccess.file_exists(_get_save_path()):
			_load_local()

func _serialize_positions(positions: Array) -> Array:
	var result = []
	for pos in positions:
		result.append({"x": pos.x, "y": pos.y})
	return result

func _deserialize_positions(data: Array) -> Array:
	var result = []
	for pos in data:
		result.append(Vector2(pos["x"], pos["y"]))
	return result
