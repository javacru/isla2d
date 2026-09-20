class_name QuestIsland
extends MapBase

## Name used by the quest tab, result screen, and saved progress.
@export var island_name: String = ""

## Text shown before the island start screen opens.
@export var welcome_title: String = ""
@export var welcome_goal: String = ""
@export var welcome_tip: String = "Answer correctly to deal damage. Good luck!"

## Text shown when the player finished this island before and can replay it.
@export var replay_title: String = ""

## Sets how many easy, medium, and hard Algemons this island creates per run.
@export var default_easy_algemon_count: int = 5
@export var default_medium_algemon_count: int = 3
@export var default_hard_algemon_count: int = 2

## Enemy scenes used for the three island areas.
var easy_algemon_scene: PackedScene
var medium_algemon_scene: PackedScene
var hard_algemon_scene: PackedScene

## Holds spawned Algemons in one place so they can be cleared and remade.
var spawned_algemons_parent: Node2D

## Runs when the island opens. It prepares the quest UI, replay checks, and spawns only when the run starts.
func _ready():
	super._ready()
	GlobalData.current_island = island_name
	TransitionManager.fade_in()
	_hide_gameplay_ui()
	_prepare_spawn_parent()
	if GlobalData.completed_quests.has(island_name):
		_show_replay_prompt()
	elif GlobalData.has_active_quest_for_island(island_name):
		_on_start_pressed()
	else:
		_show_welcome_dialogue()

## Hides island controls until the player presses Start.
func _hide_gameplay_ui() -> void:
	$CanvasLayer/Quest.visible = false
	$CanvasLayer/StaminaBar.visible = false
	$CanvasLayer/MenuButton.visible = false
	$CanvasLayer/Control/TouchControls.visible = false
	$CanvasLayer/SubViewportContainer.visible = false
	$CanvasLayer/StartScreen.visible = false
	$CanvasLayer/Control/TouchControls.visible = false
	$CanvasLayer/BadgesButton.visible = false
## Shows the controls and quest tab once the island run begins.
func _show_gameplay_ui() -> void:
	$CanvasLayer/Quest.visible = true
	$CanvasLayer/StaminaBar.visible = true
	$CanvasLayer/MenuButton.visible = true
	$CanvasLayer/Control/TouchControls.visible = true
	$CanvasLayer/SubViewportContainer.visible = true
	$CanvasLayer/Control/TouchControls.visible = true
	$CanvasLayer/StartScreen.visible = false
	$CanvasLayer/BadgesButton.visible = true
## Shows the replay question after the player has already finished this island.
func _show_replay_prompt() -> void:
	$Dialogue.start([
		{ "speaker": "Prof. Cal", "text": replay_title },
	], func():
		$Dialogue.choose(
			"Would you like to play again?",
			_reset_and_start,
			_go_back
		)
	)

## Clears old island progress so replay starts fresh.
func _reset_and_start() -> void:
	GlobalData.completed_quests.erase(island_name)
	GlobalData.current_quest = {}
	GlobalData.defeated_algemon_ids = GlobalData.defeated_algemon_ids.filter(
		func(id): return not _is_this_island_algemon_id(id)
	)
	_clear_spawned_algemons()
	SaveManager.save()
	_show_welcome_dialogue()

## Sends the player back to Numerina if they do not want to replay.
func _go_back() -> void:
	TransitionManager.fade_to("res://scenes/objects/Maps/Numerina Village/safe_zone.tscn")

## Shows the first-time island introduction before the start screen appears.
func _show_welcome_dialogue() -> void:
	$Dialogue.start([
		{ "speaker": "Prof. Cal", "text": welcome_title },
		{ "speaker": "Prof. Cal", "text": welcome_goal },
		{ "speaker": "Prof. Cal", "text": welcome_tip }
	], _start_screen_show)

## Shows the start screen and connects its Start button to the island start function.
func _start_screen_show() -> void:
	$CanvasLayer/StartScreen.configure(island_name, _get_quest_targets())
	$CanvasLayer/StartScreen.visible = true
	if not $CanvasLayer/StartScreen.start_pressed.is_connected(_on_start_pressed):
		$CanvasLayer/StartScreen.start_pressed.connect(_on_start_pressed)

## Starts the quest, creates the Algemons, turns on gameplay UI, and saves the run.
func _on_start_pressed() -> void:
	GlobalData.start_island_quest(island_name, _get_quest_targets())
	_spawn_algemons_for_run()
	_show_gameplay_ui()
	SaveManager.save()

## Gives the quest tab the target numbers shown as easy, medium, and hard goals.
func _get_quest_targets() -> Dictionary:
	return {
		"easy": default_easy_algemon_count,
		"medium": default_medium_algemon_count,
		"hard": default_hard_algemon_count
	}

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
	_spawn_algemon_set("easy", easy_algemon_scene, default_easy_algemon_count)
	_spawn_algemon_set("medium", medium_algemon_scene, default_medium_algemon_count)
	_spawn_algemon_set("hard", hard_algemon_scene, default_hard_algemon_count)

## Creates one group of Algemons for a difficulty and places each one.
func _spawn_algemon_set(difficulty: String, scene: PackedScene, count: int) -> void:
	if scene == null:
		return
	for i in range(count):
		var algemon = scene.instantiate()
		algemon.name = "%s_%d" % [difficulty, i]
		spawned_algemons_parent.add_child(algemon)
		algemon.global_position = _get_or_create_spawn_position(algemon.name, difficulty)
		if _get_nav_region_for_difficulty(difficulty) == null:
			_keep_algemon_idle_without_nav(algemon)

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

## Stops walking AI on maps that do not have matching nav zones yet.
func _keep_algemon_idle_without_nav(algemon: Node) -> void:
	var state_machine = algemon.get_node_or_null("StateMachine")
	if state_machine:
		state_machine.set_process(false)
		state_machine.set_physics_process(false)
	var navigation_agent = algemon.get_node_or_null("NavigationAgent2D")
	if navigation_agent:
		navigation_agent.avoidance_enabled = false

## Saves each Algemon's first spawn spot so battle returns do not move them.
func _get_or_create_spawn_position(algemon_name: String, difficulty: String) -> Vector2:
	var spawn_positions: Dictionary = GlobalData.current_quest.get("spawn_positions", {})
	if spawn_positions.has(algemon_name):
		var saved_position: Dictionary = spawn_positions[algemon_name]
		return Vector2(saved_position.get("x", global_position.x), saved_position.get("y", global_position.y))

	var spawn_position = _get_spawn_position(difficulty)
	spawn_positions[algemon_name] = {
		"x": spawn_position.x,
		"y": spawn_position.y
	}
	GlobalData.current_quest["spawn_positions"] = spawn_positions
	return spawn_position

## Picks a random point inside the matching nav area, or spreads enemies around the player if no nav exists yet.
func _get_spawn_position(difficulty: String) -> Vector2:
	var nav_region := _get_nav_region_for_difficulty(difficulty)
	if nav_region == null:
		return _get_fallback_spawn_position(difficulty)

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

## Keeps new maps playable until their Nav1Easy, Nav2Medium, and Nav3Hard boxes are added.
func _get_fallback_spawn_position(difficulty: String) -> Vector2:
	var center := global_position
	var player = get_tree().get_first_node_in_group("player")
	if player:
		center = player.global_position

	var area_offset := Vector2.ZERO
	match difficulty:
		"easy":
			area_offset = Vector2(-240, -80)
		"medium":
			area_offset = Vector2(0, -260)
		"hard":
			area_offset = Vector2(240, -80)

	var angle := randf_range(0.0, TAU)
	var radius := randf_range(80.0, 180.0)
	return center + area_offset + Vector2(cos(angle), sin(angle)) * radius

## Finds the middle of a nav shape if random picking fails.
func _get_polygon_center(vertices: PackedVector2Array) -> Vector2:
	var total := Vector2.ZERO
	for vertex in vertices:
		total += vertex
	return total / max(vertices.size(), 1)

## Sends easy to Nav1Easy, medium to Nav2Medium, and hard to Nav3Hard.
func _get_nav_region_for_difficulty(difficulty: String) -> NavigationRegion2D:
	var possible_names := []
	match difficulty:
		"easy":
			possible_names = ["Nav1Easy", "Nav1", "EasyNav", "NavEasy"]
		"medium":
			possible_names = ["Nav2Medium", "Nav2", "MediumNav", "NavMedium"]
		"hard":
			possible_names = ["Nav3Hard", "Nav3", "HardNav", "NavHard"]

	for node_name in possible_names:
		var nav_region = get_node_or_null(node_name)
		if nav_region is NavigationRegion2D:
			return nav_region
	return null

## Checks if a saved enemy id belongs to this island replay.
func _is_this_island_algemon_id(id: String) -> bool:
	var scene_name = get_tree().current_scene.scene_file_path.get_file().get_basename().to_lower()
	var root_name = get_tree().current_scene.name.to_lower()
	var island_space_name = island_name.to_lower() + " island"
	var island_underscore_name = island_space_name.replace(" ", "_")
	var lower_id = id.to_lower()
	return (
		lower_id.contains(scene_name)
		or lower_id.contains(root_name)
		or lower_id.contains(island_space_name)
		or lower_id.contains(island_underscore_name)
	)
