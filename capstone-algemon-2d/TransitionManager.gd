extends CanvasLayer

var overlay: ColorRect

func _ready():
	layer = 99
	overlay = ColorRect.new()
	overlay.color = Color.BLACK
	overlay.modulate.a = 0.0
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)

func fade_to_battle(scene_path: String):
	overlay.color = Color.WHITE
	# 1 soft flash instead of 3
	var tween = create_tween()
	tween.tween_property(overlay, "modulate:a", 0.5, 0.1)
	tween.tween_property(overlay, "modulate:a", 0.0, 0.1)
	await tween.finished
	# fade to black
	overlay.color = Color.BLACK
	var tween2 = create_tween()
	tween2.tween_property(overlay, "modulate:a", 1.0, 0.4)
	await tween2.finished
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file(scene_path)

func fade_in():
	overlay.modulate.a = 1.0
	overlay.color = Color.BLACK
	var tween = create_tween()
	tween.tween_property(overlay, "modulate:a", 0.0, 0.5)
	await tween.finished

func fade_to(scene_path: String):
	overlay.color = Color.BLACK
	var tween = create_tween()
	tween.tween_property(overlay, "modulate:a", 1.0, 0.4)
	await tween.finished
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file(scene_path)
