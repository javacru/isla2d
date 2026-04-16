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
			"slime_defeated": GlobalData.slime_defeated,
			"defeated_slime_positions": _serialize_positions(GlobalData.defeated_slime_positions),
			"algemons_defeated": GlobalData.algemons_defeated,
			"battle_file": GlobalData.battle_file,
			"defeated_algemon_ids": GlobalData.defeated_algemon_ids,
			"slime_path": GlobalData.slime_path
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
	GlobalData.slime_defeated = data.get("slime_defeated", false)
	GlobalData.defeated_slime_positions = _deserialize_positions(data.get("defeated_slime_positions", []))
	GlobalData.algemons_defeated = data.get("algemons_defeated", 0)
	GlobalData.battle_file = data.get("battle_file", "")
	GlobalData.defeated_algemon_ids = data.get("defeated_algemon_ids", [])
	GlobalData.slime_path = data.get("slime_path", "")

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
