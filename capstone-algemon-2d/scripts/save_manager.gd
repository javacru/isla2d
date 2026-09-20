extends Node

const SAVE_PATH = "user://savegame.json"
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
		"safe_zone_intro_seen": GlobalData.safe_zone_intro_seen,
	}

	_save_local(data)

	var auth = Firebase.Auth.auth
	if auth and auth.localid:
		var collection: FirestoreCollection = Firebase.Firestore.collection(COLLECTION_ID)
		await collection.set_doc(auth.localid, data)

## Loads cloud progress first, or local progress offline.
func load_save():
	var auth = Firebase.Auth.auth
	if auth and auth.localid:
		await load_from_firestore()
	elif FileAccess.file_exists(SAVE_PATH):
		_load_local()

func delete_save():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)

func _save_local(data: Dictionary):
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func _load_local():
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return

	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		_apply_save(parsed)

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
	GlobalData.safe_zone_intro_seen = data.get("safe_zone_intro_seen", false)
	GlobalData.apply_audio_settings()

func load_from_firestore():
	var auth = Firebase.Auth.auth
	if auth and auth.localid:
		var collection: FirestoreCollection = Firebase.Firestore.collection(COLLECTION_ID)
		var document = await collection.get_doc(auth.localid)
		if document and not document.keys().is_empty():
			_apply_save(document.get_unsafe_document())
		elif FileAccess.file_exists(SAVE_PATH):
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
