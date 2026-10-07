extends Node2D

@export var algemon_scenes: Array[PackedScene]
@export var spawn_count: int = 1
@export var signage_id: String = "signage_1"

var player_nearby: bool = false
var spawned: bool = false
var spawned_algemons: Array = []
var dialogue_started: bool = false

func _ready():
	$Area2D.body_entered.connect(_on_body_entered)
	$Area2D.body_exited.connect(_on_body_exited)
	$InteractLabel.visible = false
	
	if GlobalData.signage_survivors.has(signage_id):
		var survivors = GlobalData.signage_survivors[signage_id]
		if not survivors.is_empty():
			_respawn_survivors(survivors)
			spawned = true

func _on_body_entered(body) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		if not spawned:
			$InteractLabel.visible = true

func _on_body_exited(body) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		$InteractLabel.visible = false

func _process(_delta) -> void:
	if player_nearby and not spawned and not dialogue_started:
		if Input.is_action_just_pressed("attack"):
			_start_dialogue()
	if spawned:
		_check_all_defeated()

func _get_dialogue() -> Node:
	return get_tree().get_first_node_in_group("dialogue_box")

func _start_dialogue():
	var dialogue = _get_dialogue()
	if dialogue == null:
		print("No dialogue_box found in scene!")
		_spawn_algemons()
		return
	dialogue_started = true
	$InteractLabel.visible = false
	
	for marker in get_tree().get_nodes_in_group("quest_marker"):
		marker.complete_quest()
	
	dialogue.start([
		{"speaker": "Sign", "text": "Enemies have been spotted nearby!"},
		{"speaker": "Sign", "text": "Defeat all Algemons to proceed."}
	], func():
		dialogue_started = false
		_spawn_algemons()
	)

func _spawn_algemons():
	if algemon_scenes.is_empty():
		return

	var nav_region = get_tree().get_first_node_in_group("nav_area")
	if nav_region == null:
		return

	spawned_algemons.clear()
	var survivors = []

	for i in range(spawn_count):
		var scene_index = randi() % algemon_scenes.size()
		var algemon = algemon_scenes[scene_index].instantiate()
		algemon.name = "%s_spawn_%d" % [signage_id, i]
		nav_region.add_child(algemon)
		algemon.global_position = _get_random_point(nav_region)
		spawned_algemons.append(algemon)
		survivors.append({
			"scene_index": scene_index,
			"position": algemon.global_position,
			"spawn_name": algemon.name
		})
	GlobalData.signage_survivors[signage_id] = survivors
	spawned = true
	$InteractLabel.visible = false

func _respawn_survivors(survivors: Array):
	var nav_region = get_tree().get_first_node_in_group("nav_area")
	if nav_region == null:
		return

	spawned_algemons.clear()

	for data in survivors:
		var stable_path = "/root/%s/%s" % [get_tree().current_scene.name, data["spawn_name"]]
		if stable_path in GlobalData.defeated_algemon_ids:
			continue

		var algemon = algemon_scenes[data["scene_index"]].instantiate()
		algemon.name = data["spawn_name"]
		nav_region.add_child(algemon)
		algemon.global_position = data["position"]
		spawned_algemons.append(algemon)

	if spawned_algemons.is_empty():
		_on_all_defeated()

func _check_all_defeated():
	if not spawned:
		return

	var still_alive: Array = []
	var still_alive_data: Array = []
	var survivors = GlobalData.signage_survivors.get(signage_id, [])

	for i in spawned_algemons.size():
		var algemon = spawned_algemons[i]
		if is_instance_valid(algemon) and not algemon.is_defeated:
			still_alive.append(algemon)
			if i < survivors.size():
				still_alive_data.append(survivors[i])

	spawned_algemons = still_alive
	GlobalData.signage_survivors[signage_id] = still_alive_data

	var defeated_from_data = 0
	for data in survivors:
		var stable_path = "/root/%s/%s" % [get_tree().current_scene.name, data["spawn_name"]]
		if stable_path in GlobalData.defeated_algemon_ids:
			defeated_from_data += 1

	if spawned_algemons.is_empty() and spawned:
		_on_all_defeated()
	elif defeated_from_data >= spawn_count:
		_on_all_defeated()

func _get_random_point(nav_region: NavigationRegion2D) -> Vector2:
	var poly = nav_region.navigation_polygon
	if poly == null or poly.get_outline_count() == 0:
		print("NavigationPolygon has no outlines!")
		return nav_region.global_position

	var verts = poly.get_outline(0)
	var rect = Rect2(verts[0], Vector2.ZERO)
	for v in verts:
		rect = rect.expand(v)

	var point = Vector2(
		randf_range(rect.position.x, rect.end.x),
		randf_range(rect.position.y, rect.end.y)
	)
	return nav_region.global_position + point

func _on_all_defeated():
	spawned = false
	dialogue_started = false
	spawned_algemons.clear()

	var to_remove = []
	for id in GlobalData.defeated_algemon_ids:
		if id.contains(signage_id):
			to_remove.append(id)
	for id in to_remove:
		GlobalData.defeated_algemon_ids.erase(id)

	GlobalData.signage_survivors.erase(signage_id)
	GlobalData.set_quest_marker_target(
		GlobalData.SAFE_ZONE_SCENE_PATH,
		GlobalData.CHAPTER_1_SIGN_TARGET_POSITION
	)
	SaveManager.save()

	# show completion dialogue
	var dialogue = _get_dialogue()
	if dialogue:
		dialogue.start([
			{"speaker": "Sign", "text": "All enemies defeated! Well done!"},
			{"speaker": "Sign", "text": "More enemies may appear. Stay alert!"}
		])
	if player_nearby:
		$InteractLabel.visible = true
