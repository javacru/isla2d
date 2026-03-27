extends Node

var last_scene: String = ""
var last_position: Vector2 = Vector2.ZERO
var slime_position: Vector2 = Vector2.ZERO
var slime_defeated: bool = false
var defeated_slime_positions: Array = []
var battle_file: String = ""
var algemon_states: Dictionary = {}
var defeated_algemon_ids: Array = []
var algemons_defeated: int = 0
var slime_path: String = ""

func _ready() -> void:
	SaveManager.load_save()
