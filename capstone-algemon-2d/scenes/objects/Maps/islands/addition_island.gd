extends MapBase

func _ready():
	super._ready()
	GlobalData.current_island = "Addition"
	TransitionManager.fade_in()
