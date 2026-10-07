extends MapBase

const BADGE_UNLOCK_MESSAGES := {
	"Addition": "You've mastered Addition! Here's your Addition badge.",
	"Subtraction": "Subtraction conquered! Take this badge as proof.",
	"Multiplication": "Multiplication mastered! This badge is yours.",
	"Division": "You cracked Division! Wear this badge with pride.",
	"Fraction": "Fractions no longer stand a chance. Badge earned!",
	"Geometry": "Geometry unlocked! You've earned the final badge.",
}

@onready var tutorial_scene = $Tutorial/Tutorial

var badge_dialogue_active := false

func _ready():
	super._ready()
	GlobalData.current_island = "numerina"
	TransitionManager.fade_in()
	tutorial_scene.visible = false
	call_deferred("_show_starting_dialogue")
	GlobalData.badge_unlocked.connect(_on_badge_unlocked)
	call_deferred("_show_pending_badge_dialogue")

func _on_badge_unlocked(_island: String) -> void:
	_show_pending_badge_dialogue()

func _show_pending_badge_dialogue() -> void:
	if badge_dialogue_active or not GlobalData.safe_zone_intro_seen:
		return
	if GlobalData.pending_badge_unlocks.is_empty() or $Dialogue/CanvasLayer.visible or tutorial_scene.visible:
		return

	badge_dialogue_active = true
	var island = GlobalData.pending_badge_unlocks[0]
	var message: String = BADGE_UNLOCK_MESSAGES.get(island, "You unlocked the %s badge!" % island)
	$CanvasLayer.visible = false
	$Dialogue.start([
		{
			"speaker": "Prof. Cal",
			"text": message
		}
	], func():
		GlobalData.pending_badge_unlocks.pop_front()
		SaveManager.save()
		$CanvasLayer.visible = true
		badge_dialogue_active = false
		call_deferred("_show_pending_badge_dialogue")
	)

func _show_starting_dialogue() -> void:
	if GlobalData.safe_zone_intro_seen:
		return

	GlobalData.safe_zone_intro_seen = true
	SaveManager.save()
	$CanvasLayer.visible = false
	$CanvasLayer/Control/TouchControls.visible = false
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
	], _show_tutorial)

func _show_tutorial() -> void:
	tutorial_scene.visible = true
	tutorial_scene.visibility_changed.connect(_on_tutorial_visibility_changed)

func _on_tutorial_visibility_changed() -> void:
	if not tutorial_scene.visible:
		tutorial_scene.visibility_changed.disconnect(_on_tutorial_visibility_changed)
		_show_player_ui()

func _show_player_ui() -> void:
	tutorial_scene.visible = false
	$CanvasLayer.visible = true
	$CanvasLayer/Control/TouchControls.visible = true
	_show_pending_badge_dialogue()
