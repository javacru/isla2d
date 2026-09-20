extends QuestIsland

const EASY_GEOMON_SCENE := preload("res://scenes/characters/algemon/geometry/easy/easy_geomon.tscn")
const MEDIUM_GEOMON_SCENE := preload("res://scenes/characters/algemon/geometry/medium/medium_geomon.tscn")
const HARD_GEOMON_SCENE := preload("res://scenes/characters/algemon/geometry/hard/hard_geomon.tscn")

## Sets up Geometry Island before the shared island quest code runs.
func _ready():
	island_name = "Geometry"
	welcome_title = "Welcome to Geometry Island!"
	welcome_goal = "Defeat all the Algemon using your geometry skills!"
	replay_title = "You have already completed Geometry Island!"
	easy_algemon_scene = EASY_GEOMON_SCENE
	medium_algemon_scene = MEDIUM_GEOMON_SCENE
	hard_algemon_scene = HARD_GEOMON_SCENE
	super._ready()
