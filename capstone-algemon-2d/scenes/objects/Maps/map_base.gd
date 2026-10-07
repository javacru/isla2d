# map_base.gd
class_name MapBase
extends Node2D
var _defeat_checked: bool = false
var _quest_finish_checked: bool = false

func _ready():
	_defeat_checked = false
	add_to_group("safe_zone")
	
	# Only restore position if returning to the SAME scene we saved from
	var current_scene = get_tree().current_scene.scene_file_path
	if GlobalData.last_scene == current_scene and GlobalData.last_position != Vector2.ZERO:
		var player = get_tree().get_first_node_in_group("player")
		if player:
			player.global_position = GlobalData.last_position

	# Clear after applying
	GlobalData.last_position = Vector2.ZERO
	GlobalData.last_scene = ""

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
		GlobalData.total_playtime_seconds = GlobalData.get_total_playtime()
		await SaveManager.save()
		get_tree().quit()

func _check_defeated_algemons():
	if _defeat_checked:
		return
	_defeat_checked = true
	await get_tree().physics_frame
	await get_tree().physics_frame
	if GlobalData.algemon_defeated:
		var algemon = get_node_or_null(GlobalData.algemon_path)
		print("Trying to defeat: ", GlobalData.algemon_path)
		if algemon and algemon.has_method("defeat"):
			algemon.defeat()
		GlobalData.algemon_defeated = false
		GlobalData.algemon_path = ""
		await SaveManager.save()

	if not _quest_finish_checked and GlobalData.finish_current_quest():
		_quest_finish_checked = true
		await SaveManager.save()
		TransitionManager.fade_to("res://scenes/ui/result_screen.tscn")
