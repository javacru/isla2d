extends Control

@export var player_path: NodePath
@export var edge_margin: float = 40.0
@export var arrow_texture: Texture2D

var player: Node2D
var targets: Array[Node2D] = []
var arrow: Sprite2D

func _ready() -> void:
	print("EnemyIndicator ready. player_path = ", player_path)
	if player_path != NodePath():
		player = get_node_or_null(player_path)
	print("Resolved player = ", player)
	arrow = Sprite2D.new()
	arrow.texture = arrow_texture
	print("Arrow texture = ", arrow_texture)
	add_child(arrow)
	arrow.visible = false
	set_process(true)

func set_targets(new_targets: Array[Node2D]) -> void:
	targets = new_targets
	print("set_targets called, count = ", new_targets.size())

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		print("no valid player")
		arrow.visible = false
		return

	var nearest: Node2D = _get_nearest_target()
	if nearest == null:
		print("no target found, targets array size = ", targets.size())
		arrow.visible = false
		return

	var cam := get_viewport().get_camera_2d()
	if cam == null:
		print("no active camera")
		arrow.visible = false
		return

	var screen_pos: Vector2 = nearest.global_position - cam.get_screen_center_position() + get_viewport_rect().size / 2.0
	var screen_rect := get_viewport_rect()

	if screen_rect.has_point(screen_pos):
		print("target on-screen, hiding arrow")
		arrow.visible = false
		return

	arrow.visible = true
	var center: Vector2 = screen_rect.size / 2.0
	var dir: Vector2 = (screen_pos - center).normalized()

	var scale_factor: float = min(
		(screen_rect.size.x / 2.0 - edge_margin) / max(abs(dir.x), 0.0001),
		(screen_rect.size.y / 2.0 - edge_margin) / max(abs(dir.y), 0.0001)
	)
	var clamped: Vector2 = center + dir * scale_factor
	arrow.position = clamped
	arrow.rotation = dir.angle() + PI / 2.0
	print("arrow drawn at ", clamped)

func _get_nearest_target() -> Node2D:
	var nearest: Node2D = null
	var nearest_dist := INF
	for t in targets:
		if not is_instance_valid(t):
			continue
		var d := player.global_position.distance_squared_to(t.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest = t
	return nearest
