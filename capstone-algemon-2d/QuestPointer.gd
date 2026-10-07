extends Control

@export var quest_target_position: Vector2
@export var hide_distance: float = 25
@onready var texture_rect = $TextureRect
@onready var distance_label = $DistanceLabel

const ARROW = preload("res://assets/ui/icons/arrow.png")
const CROSS = preload("res://assets/ui/cross.png")

var camera_zoom 
var quest_completed = false
var player: Node = null
var player_distance_label: Label = null
var quest_target_scene_path: String = ""

func _ready():
	add_to_group("quest_marker")                      # <-- added: so interactables can find this marker
	GlobalData.quest_marker_ref = self
	camera_zoom = get_viewport().get_camera_2d().zoom
	var players = get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		player = players[0]
		player_distance_label = player.get_node("DistanceLabel")
	set_quest_target(GlobalData.quest_marker_target_scene, GlobalData.quest_marker_target_position)

func _exit_tree() -> void:
	if GlobalData.quest_marker_ref == self:
		GlobalData.quest_marker_ref = null

func _process(_delta):
	if not _is_target_in_current_scene():
		_set_marker_visible(false)
		return

	if quest_completed:
		_set_marker_visible(false)
		return
	
	if quest_target_position == Vector2.ZERO:
		return
	
	if player == null:
		return
	
	var camera = get_viewport().get_camera_2d()
	var distance = player.global_position.distance_to(quest_target_position)
	
	if distance <= hide_distance:
		_set_marker_visible(false)
		return
	else:
		_set_marker_visible(true)
	
	if player_distance_label:
		player_distance_label.text = "%dm" % int(distance / 16.0)
	
	var quest_target_screen_position = (quest_target_position - _get_camera_rect().position) * camera_zoom
	
	if _target_on_screen():
		texture_rect.texture = CROSS
		rotation = 0
		global_position = quest_target_screen_position
	else:
		texture_rect.texture = ARROW
		_set_screen_position(quest_target_screen_position)
		_rotate_to_target()

func complete_quest():                                 # <-- added: call this from the interactable object
	quest_completed = true
	quest_target_position = Vector2.ZERO
	_set_marker_visible(false)

func set_quest_target(scene_path: String, target_position: Vector2) -> void:
	quest_target_scene_path = scene_path
	quest_target_position = target_position
	quest_completed = false

func _is_target_in_current_scene() -> bool:
	return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == quest_target_scene_path

func _set_marker_visible(value: bool) -> void:
	visible = value
	if player_distance_label:
		player_distance_label.visible = value

func _get_camera_rect():
	var pos = get_viewport().get_camera_2d().get_screen_center_position()
	var screen_size = get_viewport_rect().size / camera_zoom
	return Rect2(pos - screen_size / 2, screen_size)
	
func _target_on_screen():
	return _get_camera_rect().has_point(quest_target_position)
	
func _set_screen_position(screen_target_position):
	var screen_size = get_viewport_rect().size
	var borderOffSet = 50
	var target_position = screen_target_position
	
	if target_position.x < borderOffSet:
		target_position.x = borderOffSet
	if target_position.x > screen_size.x - borderOffSet:
		target_position.x = screen_size.x - borderOffSet
	if target_position.y < borderOffSet:
		target_position.y = borderOffSet
	if target_position.y > screen_size.y - borderOffSet:
		target_position.y = screen_size.y - borderOffSet	
	
	global_position = target_position
	
func _rotate_to_target():
	var current_position = get_viewport().get_camera_2d().get_screen_center_position()
	var direction = (quest_target_position - current_position).normalized()
	rotation = direction.angle() + PI / 2
