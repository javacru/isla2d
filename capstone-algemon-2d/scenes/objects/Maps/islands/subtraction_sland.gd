extends QuestIsland

const EASY_SUBTRON_SCENE := preload("res://scenes/characters/algemon/subtraction/easy/easy_subtron.tscn")
const MEDIUM_SUBTRON_SCENE := preload("res://scenes/characters/algemon/subtraction/medium/medium_subtron.tscn")
const HARD_SUBTRON_SCENE := preload("res://scenes/characters/algemon/subtraction/hard/hard_subtron.tscn")

## Sets up Subtraction Island before the shared island quest code runs.
func _ready():
	island_name = "Subtraction"
	welcome_title = "Welcome to Subtraction Island!"
	welcome_goal = "Defeat all the Algemon using your subtraction skills!"
	replay_title = "You have already completed Subtraction Island!"
	easy_algemon_scene = EASY_SUBTRON_SCENE
	medium_algemon_scene = MEDIUM_SUBTRON_SCENE
	hard_algemon_scene = HARD_SUBTRON_SCENE
	super._ready()
