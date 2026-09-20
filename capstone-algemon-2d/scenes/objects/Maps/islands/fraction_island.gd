extends QuestIsland

const EASY_FRACTUR_SCENE := preload("res://scenes/characters/algemon/fractions/easy/easy_fractur.tscn")
const MEDIUM_FRACTUR_SCENE := preload("res://scenes/characters/algemon/fractions/medium/medium_fractur.tscn")
const HARD_FRACTUR_SCENE := preload("res://scenes/characters/algemon/fractions/hard/hard_fractur.tscn")

## Sets up Fraction Island before the shared island quest code runs.
func _ready():
	island_name = "Fraction"
	welcome_title = "Welcome to Fraction Island!"
	welcome_goal = "Defeat all the Algemon using your fraction skills!"
	replay_title = "You have already completed Fraction Island!"
	easy_algemon_scene = EASY_FRACTUR_SCENE
	medium_algemon_scene = MEDIUM_FRACTUR_SCENE
	hard_algemon_scene = HARD_FRACTUR_SCENE
	super._ready()
