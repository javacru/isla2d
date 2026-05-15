extends Node
const SAVE_PATH = "user://savegame.json"
const COLLECTION_ID = "saves"

func save():
	var auth = Firebase.Auth.auth
	if auth and auth.localid:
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
			"tts_enabled": GlobalData.tts_enabled,
			"sound_volume": GlobalData.sound_volume,
			"music_volume": GlobalData.music_volume,
			"total_playtime_seconds": GlobalData.get_total_playtime()

		}
		_save_local(data)
		var collection: FirestoreCollection = Firebase.Firestore.collection(COLLECTION_ID)
		await collection.set_doc(auth.localid, data)

func load_save():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	await load_from_firestore()

func delete_save():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)

func _save_local(data: Dictionary):
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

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
	GlobalData.tts_enabled = data.get("tts_enabled", true)
	GlobalData.sound_volume = data.get("sound_volume", 1.0)
	GlobalData.music_volume = data.get("music_volume", 1.0)
	GlobalData.total_playtime_seconds = data.get("total_playtime_seconds", 0.0)
	
func load_from_firestore():
	var auth = Firebase.Auth.auth
	if auth and auth.localid:
		var collection: FirestoreCollection = Firebase.Firestore.collection(COLLECTION_ID)
		var document = await collection.get_doc(auth.localid)
		if document and not document.keys().is_empty():
			_apply_save(document.get_unsafe_document())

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
