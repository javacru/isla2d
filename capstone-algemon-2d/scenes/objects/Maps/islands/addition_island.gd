extends MapBase

const EASY_ADDLING_SCENE := preload("res://scenes/characters/algemon/addition/easy/easy_addling.tscn")
const MEDIUM_ADDLING_SCENE := preload("res://scenes/characters/algemon/addition/medium/medium_addling.tscn")
const HARD_ADDLING_SCENE := preload("res://scenes/characters/algemon/addition/hard/hard_addling.tscn")

## Sets how many easy, medium, and hard Algemons this island creates per run.
@export var default_easy_algemon_count: int = 5
@export var default_medium_algemon_count: int = 3
@export var default_hard_algemon_count: int = 2

## Holds spawned Algemons in one place so they can be cleared and remade.
var spawned_algemons_parent: Node2D

## Runs when the island opens. Hides gameplay UI, prepares spawning, then checks if this is a new run or replay.
func _ready():
	super._ready()
	GlobalData.current_island = "Addition"
	TransitionManager.fade_in()
	$CanvasLayer/Quest.visible = false
	$CanvasLayer/StaminaBar.visible = false
	$CanvasLayer/MenuButton.visible = false
	$CanvasLayer/Control/TouchControls.visible = false
	$CanvasLayer/SubViewportContainer.visible = false
	$CanvasLayer/StartScreen.visible = false
	_prepare_spawn_parent()
	_check_island_state()

## Checks if Addition Island was already finished. If yes, asks for replay; if not, shows the welcome dialogue.
func _check_island_state():
	if GlobalData.completed_quests.has("Addition"):
		_show_replay_prompt()
	else:
		_show_welcome_dialogue()

## Shows the replay question after the player has already finished this island.
func _show_replay_prompt():
	$Dialogue.start([
		{ "speaker": "Prof. Cal", "text": "You have already completed Addition Island!" },
	], func():
		$Dialogue.choose(
			"Would you like to play again?",
			_reset_and_start,
			_go_back
		)
	)

## Clears old Addition Island progress so replay starts fresh.
func _reset_and_start():
	GlobalData.completed_quests.erase("Addition")
	GlobalData.current_quest = {}
	GlobalData.addition_island_started = false
	GlobalData.easy_addling_defeated_count = 0
	GlobalData.medium_addling_defeated_count = 0
	GlobalData.hard_addling_defeated_count = 0
	GlobalData.defeated_algemon_ids = GlobalData.defeated_algemon_ids.filter(
		func(id): return not _is_addition_algemon_id(id)
	)
	_clear_spawned_algemons()
	SaveManager.save()
	_show_welcome_dialogue()

## Sends the player back to Numerina if they do not want to replay.
func _go_back():
	TransitionManager.fade_to("res://scenes/objects/Maps/Numerina Village/safe_zone.tscn")

## Shows the first-time island introduction before the start screen appears.
func _show_welcome_dialogue():
	if GlobalData.addition_island_welcomed:
		_on_dialogue_finished()
		return
	$Dialogue.start([
		{ "speaker": "Prof. Cal", "text": "Welcome to Addition Island!" },
		{ "speaker": "Prof. Cal", "text": "Defeat all the Algemon using your addition skills!" },
		{ "speaker": "Prof. Cal", "text": "Answer correctly to deal damage. Good luck!" }
	], _on_dialogue_finished)

## Shows the start screen and connects its Start button to the island start function.
func _start_screen_show():
	$CanvasLayer/StartScreen.configure(GlobalData.current_island, _get_quest_targets())
	$CanvasLayer/StartScreen.visible = true
	if not $CanvasLayer/StartScreen.start_pressed.is_connected(_on_start_pressed):
		$CanvasLayer/StartScreen.start_pressed.connect(_on_start_pressed)

## After dialogue, either shows the start screen or resumes the active island run.
func _on_dialogue_finished():
	GlobalData.addition_island_welcomed = true
	if not GlobalData.addition_island_started:
		_start_screen_show()
	else:
		_on_start_pressed()

## Starts the quest, creates the Algemons, turns on gameplay UI, and saves the run.
func _on_start_pressed():
	GlobalData.start_island_quest(GlobalData.current_island, _get_quest_targets())
	_spawn_algemons_for_run()
	GlobalData.addition_island_started = true
	$CanvasLayer/Quest.visible = true
	$CanvasLayer/StaminaBar.visible = true
	$CanvasLayer/MenuButton.visible = true
	$CanvasLayer/Control/TouchControls.visible = true
	$CanvasLayer/SubViewportContainer.visible = true
	SaveManager.save()

## Gives the quest tab the target numbers shown as easy, medium, and hard goals.
func _get_quest_targets() -> Dictionary:
	return {
		"easy": default_easy_algemon_count,
		"medium": default_medium_algemon_count,
		"hard": default_hard_algemon_count
	}

## Reads an Algemon's file or name to know if it is easy, medium, or hard.
func _get_algemon_difficulty(algemon: Node) -> String:
	var add_file = str(algemon.get("add_file")).to_lower()
	if add_file.contains("easy"): return "easy"
	if add_file.contains("medium"): return "medium"
	if add_file.contains("hard"): return "hard"
	var node_name = algemon.name.to_lower()
	if node_name.contains("easy"): return "easy"
	if node_name.contains("medium"): return "medium"
	if node_name.contains("hard"): return "hard"
	return ""

## Creates the parent node that stores all spawned Algemons.
func _prepare_spawn_parent() -> void:
	spawned_algemons_parent = get_node_or_null("SpawnedAlgemons")
	if spawned_algemons_parent == null:
		spawned_algemons_parent = Node2D.new()
		spawned_algemons_parent.name = "SpawnedAlgemons"
		add_child(spawned_algemons_parent)

## Removes old spawned enemies, hides editor-placed ones, then creates the new run enemies.
func _spawn_algemons_for_run() -> void:
	_clear_spawned_algemons()
	_hide_placed_algemons()

	_spawn_algemon_set("easy", EASY_ADDLING_SCENE, default_easy_algemon_count)
	_spawn_algemon_set("medium", MEDIUM_ADDLING_SCENE, default_medium_algemon_count)
	_spawn_algemon_set("hard", HARD_ADDLING_SCENE, default_hard_algemon_count)

## Creates one group of Algemons for a difficulty and places each one.
func _spawn_algemon_set(difficulty: String, scene: PackedScene, count: int) -> void:
	for i in range(count):
		var algemon = scene.instantiate()
		algemon.name = "%s_%d" % [difficulty, i]
		spawned_algemons_parent.add_child(algemon)
		algemon.global_position = _get_or_create_spawn_position(algemon.name, difficulty)

## Deletes spawned enemies before replay or before making a new set.
func _clear_spawned_algemons() -> void:
	if spawned_algemons_parent == null:
		return
	for child in spawned_algemons_parent.get_children():
		spawned_algemons_parent.remove_child(child)
		child.free()

## Hides Algemons that were placed in the scene by hand so only spawned ones are used.
func _hide_placed_algemons() -> void:
	for algemon in get_tree().get_nodes_in_group("algemon"):
		if spawned_algemons_parent != null and spawned_algemons_parent.is_ancestor_of(algemon):
			continue
		if algemon.has_method("hide"):
			algemon.hide()
		algemon.set_process(false)
		algemon.set_physics_process(false)

## Picks a random point inside the matching nav area, not just inside its outer box.
func _get_spawn_position(difficulty: String) -> Vector2:
	var nav_region := _get_nav_region_for_difficulty(difficulty)
	if nav_region == null:
		return global_position

	var poly = nav_region.navigation_polygon
	if poly == null or poly.get_outline_count() == 0:
		return nav_region.global_position

	var verts = poly.get_outline(0)
	var rect = Rect2(verts[0], Vector2.ZERO)
	for v in verts:
		rect = rect.expand(v)

	for i in range(64):
		var point = Vector2(
			randf_range(rect.position.x, rect.end.x),
			randf_range(rect.position.y, rect.end.y)
		)
		if Geometry2D.is_point_in_polygon(point, verts):
			return nav_region.to_global(point)

	return nav_region.to_global(_get_polygon_center(verts))

## Saves each Algemon's first spawn spot so battle returns do not move them.
func _get_or_create_spawn_position(algemon_name: String, difficulty: String) -> Vector2:
	var spawn_positions: Dictionary = GlobalData.current_quest.get("spawn_positions", {})
	if spawn_positions.has(algemon_name):
		var saved_position: Dictionary = spawn_positions[algemon_name]
		return Vector2(saved_position.get("x", global_position.x), saved_position.get("y", global_position.y))

	var position = _get_spawn_position(difficulty)
	spawn_positions[algemon_name] = {
		"x": position.x,
		"y": position.y
	}
	GlobalData.current_quest["spawn_positions"] = spawn_positions
	return position

## Finds the middle of a nav shape if random picking fails.
func _get_polygon_center(vertices: PackedVector2Array) -> Vector2:
	var total := Vector2.ZERO
	for vertex in vertices:
		total += vertex
	return total / max(vertices.size(), 1)

## Sends easy to Nav1Easy, medium to Nav2Medium, and hard to Nav3Hard.
func _get_nav_region_for_difficulty(difficulty: String) -> NavigationRegion2D:
	match difficulty:
		"easy":
			return get_node_or_null("Nav1Easy")
		"medium":
			return get_node_or_null("Nav2Medium")
		"hard":
			return get_node_or_null("Nav3Hard")
	return null

## Checks if a saved enemy id belongs to Addition Island.
func _is_addition_algemon_id(id: String) -> bool:
	return id.contains("addition island") or id.contains("addition_island") or id.contains("SpawnedAlgemons")
