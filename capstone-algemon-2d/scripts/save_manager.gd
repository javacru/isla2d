extends Node

const SAVE_PATH = "user://savegame.json"  # use user:// for persistent save

func save():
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
		"defeated_algemon_ids": GlobalData.defeated_algemon_ids,  # save unique IDs
		"slime_path": GlobalData.slime_path
	}

	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		print("ERROR: Could not save game")
		return
	file.store_string(JSON.stringify(data))
	file.close()
	print("Game saved! Total defeated algemons: ", GlobalData.defeated_algemon_ids.size())

func load_save():
	if not FileAccess.file_exists(SAVE_PATH):
		print("No save file found")
		return

	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		print("ERROR: Could not load save")
		return

	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_text)
	if error != OK:
		print("ERROR: Failed to parse save file")
		return

	var data = json.get_data()
	GlobalData.last_position = Vector2(data["last_position"]["x"], data["last_position"]["y"])
	GlobalData.last_scene = data["last_scene"]
	GlobalData.slime_defeated = data["slime_defeated"]
	GlobalData.defeated_slime_positions = _deserialize_positions(data["defeated_slime_positions"])
	GlobalData.algemons_defeated = data["algemons_defeated"]
	GlobalData.battle_file = data["battle_file"]
	GlobalData.defeated_algemon_ids = data.get("defeated_algemon_ids", [])  # ensure default empty array
	GlobalData.slime_path = data.get("slime_path", "")
	print("Game loaded! Total defeated algemons: ", GlobalData.defeated_algemon_ids.size())

func delete_save():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
		print("Save deleted!")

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
