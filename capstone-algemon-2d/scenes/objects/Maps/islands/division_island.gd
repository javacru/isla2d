extends QuestIsland

const EASY_DIVIDOR_SCENE := preload("res://scenes/characters/algemon/division/easy/easy_dividor.tscn")
const MEDIUM_DIVIDOR_SCENE := preload("res://scenes/characters/algemon/division/medium/medium_dividor.tscn")
const HARD_DIVIDOR_SCENE := preload("res://scenes/characters/algemon/division/hard/hard_dividor.tscn")

## Sets up Division Island before the shared island quest code runs.
func _ready():
	island_name = "Division"
	welcome_title = "Welcome to Division Island!"
	welcome_goal = "Defeat all the Algemon using your division skills!"
	replay_title = "You have already completed Division Island!"
	easy_algemon_scene = EASY_DIVIDOR_SCENE
	medium_algemon_scene = MEDIUM_DIVIDOR_SCENE
	hard_algemon_scene = HARD_DIVIDOR_SCENE
	super._ready()
