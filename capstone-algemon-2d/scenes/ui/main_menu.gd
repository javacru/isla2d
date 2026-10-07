extends Control

func _ready():
	if GlobalData.terms_and_conditions_seen:
		$TermsAndCondition.hide()
	TransitionManager.fade_in()
	$Options.visible = false
func _on_start_game_pressed() -> void:
	TransitionManager.fade_to("res://scenes/objects/Maps/Numerina Village/safe_zone.tscn")

func _on_options_pressed() -> void:
	$Options.visible = true

func _on_logout_pressed() -> void:
	if Firebase.Auth.auth != null:
		Firebase.Auth.logout()
	ProjectSettings.set_setting("user/stay_logged_out", true)
	var config = ConfigFile.new()
	config.set_value("auth", "stay_logged_out", true)
	config.save("user://auth.cfg")
	TransitionManager.fade_to("res://scenes/ui/authentication.tscn")

func _on_terms_and_condition_button_pressed() -> void:
	$TermsAndCondition.visible = true
