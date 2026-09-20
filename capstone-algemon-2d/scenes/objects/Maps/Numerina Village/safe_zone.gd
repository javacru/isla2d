extends MapBase

func _ready():
	super._ready()
	GlobalData.current_island = "numerina"
	TransitionManager.fade_in()
	call_deferred("_show_starting_dialogue")

func _show_starting_dialogue() -> void:
	if GlobalData.safe_zone_intro_seen:
		return

	GlobalData.safe_zone_intro_seen = true
	SaveManager.save()
	$CanvasLayer.visible = false
	$Dialogue.start([
		{
			"speaker": "Prof. Cal",
			"text": "Welcome to Numerina Village, young learner! This safe zone is your home base while you begin your Algemon adventure."
		},
		{
			"speaker": "Prof. Cal",
			"text": "I am Prof. Cal. I will guide you as you travel through the islands and sharpen your math skills."
		},
		{
			"speaker": "Prof. Cal",
			"text": "Your objective is to visit each island, battle Algemons, answer their questions correctly, and complete the quests shown on your quest tab."
		},
		{
			"speaker": "Prof. Cal",
			"text": "Start with Chapter 1 when you are ready. Learn bravely, answer carefully, and collect every badge you can!"
		},
				{
			"speaker": "Prof. Cal",
			"text": "...But before all that you must learn all the controls"
		},
				{
			"speaker": "Prof. Cal",
			"text": "Go to the signage over there and start a trial"
		}
	], _show_player_ui)

func _show_player_ui() -> void:
	$CanvasLayer.visible = true
