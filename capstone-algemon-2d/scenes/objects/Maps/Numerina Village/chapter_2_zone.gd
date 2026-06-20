extends Sprite2D
@onready var zone_label = $CanvasLayer/ZoneLabel

var player_nearby = false

func _ready():
	$Area2D.body_entered.connect(_on_body_entered)
	$Area2D.body_exited.connect(_on_body_exited)
	zone_label.hide()
	zone_label.modulate.a = 0.0

func _on_body_entered(body) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		zone_label.show()
		var tween = create_tween()
		tween.tween_property(zone_label, "modulate:a", 1.0, 0.3)
		await tween.finished
		await get_tree().create_timer(2.0).timeout  # wait 2 seconds
		if player_nearby:
			var fade = create_tween()
			fade.tween_property(zone_label, "modulate:a", 0.0, 0.3)
			await fade.finished
			zone_label.hide()

func _on_body_exited(body) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		var tween = create_tween()
		tween.tween_property(zone_label, "modulate:a", 0.0, 0.3)
		await tween.finished
		zone_label.hide()
