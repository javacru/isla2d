extends MapBase

func _ready():
	super._ready()
	GlobalData.current_island = "numerina"
	TransitionManager.fade_in()
