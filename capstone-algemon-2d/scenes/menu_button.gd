extends Button

func _on_menu_button_pressed():
	var menu = get_parent().get_node("Control/menu")
	menu.visible = !menu.visible
