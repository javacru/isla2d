extends QuestIsland

const EASY_ADDLING_SCENE := preload("res://scenes/characters/algemon/addition/easy/easy_addling.tscn")
const MEDIUM_ADDLING_SCENE := preload("res://scenes/characters/algemon/addition/medium/medium_addling.tscn")
const HARD_ADDLING_SCENE := preload("res://scenes/characters/algemon/addition/hard/hard_addling.tscn")

func _ready():
	island_name = "Addition"
	welcome_title = "Welcome to Addition Island!"
	welcome_goal = "Defeat all the Algemon using your addition skills!"
	replay_title = "You have already completed Addition Island!"
	easy_algemon_scene = EASY_ADDLING_SCENE
	medium_algemon_scene = MEDIUM_ADDLING_SCENE
	hard_algemon_scene = HARD_ADDLING_SCENE
	super._ready()
