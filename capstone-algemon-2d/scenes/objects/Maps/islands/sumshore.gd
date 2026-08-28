extends MapBase

## Marks this map as the current island when it opens.
func _ready():
	super._ready()
	GlobalData.current_island = "sumshore"
