extends Button

func _ready() -> void:
	shortcut = Shortcut.new()
	var event = InputEventAction.new()
	event.action = "attack"
	shortcut.events = [event]
