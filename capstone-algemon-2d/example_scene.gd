extends Node2D

func _ready():
	await $TextToSpeech1.say("Welcome, traveler. For the right price, I have many secrets to share.", "cmu_us_slt")
