extends Node2D

func _ready():
	add_to_group("add_sub_island")
	print("GlobalData position on load: ", GlobalData.last_position)
	if GlobalData.last_position != Vector2.ZERO:
		var player = get_tree().get_first_node_in_group("player")
		if player:
			player.global_position = GlobalData.last_position
	var slimes = get_tree().get_nodes_in_group("slime")
	for slime in slimes:
		for defeated_pos in GlobalData.defeated_slime_positions:
			if slime.global_position.distance_to(defeated_pos) < 10.0:
				slime.defeat()
				break
	call_deferred("_check_defeated_algemons")
	get_tree().set_auto_accept_quit(false)

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		await SaveManager.save()
		get_tree().quit()

func _check_defeated_algemons():
	await get_tree().physics_frame
	await get_tree().physics_frame
	if GlobalData.slime_defeated:
		var algemon = get_node_or_null(GlobalData.slime_path)
		if algemon and algemon.has_method("defeat"):
			algemon.defeat()
		GlobalData.slime_defeated = false
		GlobalData.slime_path = ""
		SaveManager.save()
