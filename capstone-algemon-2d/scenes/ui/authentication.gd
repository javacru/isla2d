extends Control
func _ready():
	Firebase.Auth.login_succeeded.connect(on_login_succeeded)
	Firebase.Auth.signup_succeeded.connect(on_signup_succeeded)
	Firebase.Auth.login_failed.connect(on_login_failed)
	Firebase.Auth.signup_failed.connect(on_signup_failed)
	
	# Check if user explicitly logged out — if so, don't auto-login
	var config = ConfigFile.new()
	if config.load("user://auth.cfg") == OK:
		if config.get_value("auth", "stay_logged_out", false):
			$CanvasLayer/VBoxContainer2/StatesLabel.text = "Please log in"
			return  # Stop here, don't auto-login
	
	if Firebase.Auth.check_auth_file():
		$CanvasLayer/VBoxContainer2/StatesLabel.text = "Logged in"
		get_tree().change_scene_to_file("res://scenes/safe_zone.tscn")
	elif OS.get_name() == "Web":
		var provider: AuthProvider = Firebase.Auth.get_GoogleProvider()
		Firebase.Auth.set_redirect_uri("http://localhost:8060/index.html")
		var token = Firebase.Auth.get_token_from_url(provider)
		if token:
			Firebase.Auth.login_with_oauth(token, provider)
func _process(delta):
	pass
func _on_login_button_pressed():
	var email = $CanvasLayer/VBoxContainer/EmailLineEdit.text
	var password = $CanvasLayer/VBoxContainer/PasswordLineEdit.text
	Firebase.Auth.login_with_email_and_password(email, password)
	$CanvasLayer/VBoxContainer2/StatesLabel.text = "Logging in"
func _on_signup_button_pressed():
	var email = $CanvasLayer/VBoxContainer/EmailLineEdit.text
	var password = $CanvasLayer/VBoxContainer/PasswordLineEdit.text
	Firebase.Auth.signup_with_email_and_password(email, password)
	$CanvasLayer/VBoxContainer2/StatesLabel.text = "Signing up"
func on_login_succeeded(auth):
	print(auth)
	$CanvasLayer/VBoxContainer2/StatesLabel.text = "Login success!"
	Firebase.Auth.save_auth(auth)
	# Clear the stay_logged_out flag
	var config = ConfigFile.new()
	config.set_value("auth", "stay_logged_out", false)
	config.save("user://auth.cfg")
	get_tree().change_scene_to_file("res://scenes/safe_zone.tscn")
	
func on_signup_succeeded(auth):
	print(auth)
	$CanvasLayer/VBoxContainer2/StatesLabel.text = "Sign up success!"
	Firebase.Auth.save_auth(auth)
	# Clear the stay_logged_out flag
	var config = ConfigFile.new()
	config.set_value("auth", "stay_logged_out", false)
	config.save("user://auth.cfg")
	get_tree().change_scene_to_file("res://scenes/safe_zone.tscn")
	
func on_login_failed(error_code, message):
	print(error_code)
	print(message)
	$CanvasLayer/VBoxContainer2/StatesLabel.text = "Login failed. Error: %s" % message
	
func on_signup_failed(error_code, message):
	print(error_code)
	print(message)
	$CanvasLayer/VBoxContainer2/StatesLabel.text = "Sign up failed. Error: %s" % message
func _on_sign_in_google_button_pressed():
	var provider: AuthProvider = Firebase.Auth.get_GoogleProvider()
	if OS.get_name() == "Web":
		Firebase.Auth.set_redirect_uri("http://localhost:8060/index.html")
		Firebase.Auth.get_auth_with_redirect(provider)
	else:
		Firebase.Auth.get_auth_localhost(provider, 8060)
