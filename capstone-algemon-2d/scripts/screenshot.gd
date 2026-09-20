extends Node

const SCREENSHOT_DIR := "user://screenshots"

@export var map_scene: PackedScene
@export var map_size := Vector2i(1920, 1080)

func take_full_map_screenshot() -> String:
	if map_scene == null:
		push_error("Cannot take screenshot: map_scene is not assigned.")
		return ""

	_ensure_directory_exists()

	var viewport := SubViewport.new()
	viewport.size = map_size
	viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(viewport)

	var map_instance := map_scene.instantiate()
	viewport.add_child(map_instance)

	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw

	var image := viewport.get_texture().get_image()
	viewport.queue_free()

	var datetime := Time.get_datetime_dict_from_system()
	var timestamp := "%04d%02d%02d_%02d%02d%02d" % [
		datetime.year, datetime.month, datetime.day,
		datetime.hour, datetime.minute, datetime.second
	]
	var file_path := "%s/full_map_%s.png" % [SCREENSHOT_DIR, timestamp]

	var save_error := image.save_png(file_path)
	if save_error != OK:
		push_error("Failed to save screenshot: %s" % error_string(save_error))
		return ""

	return file_path

func _ensure_directory_exists():
	if not DirAccess.dir_exists_absolute(SCREENSHOT_DIR):
		DirAccess.make_dir_recursive_absolute(SCREENSHOT_DIR)
