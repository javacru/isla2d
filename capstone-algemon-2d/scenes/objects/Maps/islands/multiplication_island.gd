extends QuestIsland

const EASY_MULTIPLUG_SCENE := preload("res://scenes/characters/algemon/multiplication/easy/easy_multiplug.tscn")
const MEDIUM_MULTIPLUG_SCENE := preload("res://scenes/characters/algemon/multiplication/medium/medium_multiplug.tscn")
const HARD_MULTIPLUG_SCENE := preload("res://scenes/characters/algemon/multiplication/hard/hard_multiplug.tscn")

## Sets up Multiplication Island before the shared island quest code runs.
func _ready():
	island_name = "Multiplication"
	welcome_title = "Welcome to Multiplication Island!"
	welcome_goal = "Defeat all the Algemon using your multiplication skills!"
	replay_title = "You have already completed Multiplication Island!"
	easy_algemon_scene = EASY_MULTIPLUG_SCENE
	medium_algemon_scene = MEDIUM_MULTIPLUG_SCENE
	hard_algemon_scene = HARD_MULTIPLUG_SCENE
	super._ready()
