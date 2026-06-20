extends Node

signal progress_updated(current: int, total: int)

const RES_PATH = "res://data/"
const LOCAL_PATH = "user://data/"

const FILES = [
	"addition/easy_addition",
	"addition/medium_addition",
	"addition/hard_addition",
	"subtraction/easy_subtraction",
	"subtraction/medium_subtraction",
	"subtraction/hard_subtraction",
	"multiplication/easy_multiplication",
	"multiplication/medium_multiplication",
	"multiplication/hard_multiplication",
	"division/easy_division",
	"division/medium_division",
	"division/hard_division",
	"fractions/easy_fractions",
	"fractions/medium_fractions",
	"fractions/hard_fractions",
	"geometry/easy_geometry",
	"geometry/medium_geometry",
	"geometry/hard_geometry",
]

func _ready():
	DirAccess.make_dir_recursive_absolute(LOCAL_PATH + "addition/")
	DirAccess.make_dir_recursive_absolute(LOCAL_PATH + "subtraction/")
	DirAccess.make_dir_recursive_absolute(LOCAL_PATH + "multiplication/")
	DirAccess.make_dir_recursive_absolute(LOCAL_PATH + "division/")
	DirAccess.make_dir_recursive_absolute(LOCAL_PATH + "fractions/")
	DirAccess.make_dir_recursive_absolute(LOCAL_PATH + "geometry/")

func sync_all() -> void:
	var total = FILES.size()
	for i in range(total):
		progress_updated.emit(i + 1, total)
		await sync_file(FILES[i])
		
func sync_file(file_path: String) -> void:
	var doc_id = file_path.get_file()  # e.g. "easy_addition"
	var local_path = LOCAL_PATH + file_path + ".json"

	var collection = Firebase.Firestore.collection("questions")
	var doc = await collection.get_doc(doc_id)
	if not doc or doc.keys().is_empty():
		print("No cloud data for: ", doc_id)
		return

	var cloud_data = doc.get_unsafe_document()
	var questions = cloud_data.get("questions", [])

	if questions.is_empty():
		print("Skipping empty: ", doc_id)
		return

	if FileAccess.file_exists(local_path):
		DirAccess.remove_absolute(local_path)

	var file = FileAccess.open(local_path, FileAccess.WRITE)
	if file == null:
		print("Failed to write: ", local_path)
		return

	file.store_string(JSON.stringify(questions))
	file.close()
	print("Synced: ", doc_id, ".json")

func get_questions(topic: String, difficulty: String) -> Array:
	var file_path = topic + "/" + difficulty + "_" + topic
	var local_path = LOCAL_PATH + file_path + ".json"
	var res_path = RES_PATH + file_path + ".json"

	var path = local_path if FileAccess.file_exists(local_path) else res_path

	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		print("File not found: ", path)
		return []

	var content = file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(content)
	if parsed == null:
		print("Failed to parse JSON: ", path)
		return []

	return parsed if parsed is Array else parsed.get("questions", [])
