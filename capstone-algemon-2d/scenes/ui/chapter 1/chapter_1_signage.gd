extends Sprite2D

@onready var chapter_selection = $CanvasLayer/"Chapter 1 Selection"
@onready var interact_label = $CanvasLayer/ChapterLabel
@onready var minimap = $"../CanvasLayer/SubViewportContainer"
@onready var menu_button = $"../CanvasLayer/MenuButton"
@onready var touch_controls = $"../CanvasLayer/Control/TouchControls"
@onready var stamina_bar = $"../CanvasLayer/StaminaBar"

var player_nearby = false

func _ready():
	add_to_group("signage")
	$CanvasLayer.layer = 10
	chapter_selection.hide()
	interact_label.hide()
	interact_label.modulate.a = 0.0
	$Area2D.body_entered.connect(_on_area_entered)
	$Area2D.body_exited.connect(_on_area_exited)

func _unhandled_input(event):
	if player_nearby and event.is_action_pressed("attack"):
		chapter_selection.show()
		_set_hud_visible(false)

func _set_hud_visible(value: bool):
	minimap.visible = value
	menu_button.visible = value
	touch_controls.visible = value
	stamina_bar.visible = value

	
func on_chapter_closed():
	chapter_selection.hide()
	_set_hud_visible(true)

func _on_area_entered(body):
	if body.is_in_group("player"):
		player_nearby = true
		interact_label.show()
		var tween = create_tween()
		tween.tween_property(interact_label, "modulate:a", 1.0, 0.3)
		await get_tree().create_timer(2.0).timeout
		if player_nearby:
			var fade = create_tween()
			fade.tween_property(interact_label, "modulate:a", 0.0, 0.3)
			await fade.finished
			interact_label.hide()

func _on_area_exited(body):
	if body.is_in_group("player"):
		player_nearby = false
		var tween = create_tween()
		tween.tween_property(interact_label, "modulate:a", 0.0, 0.3)
		await tween.finished
		interact_label.hide()
