extends Control

@onready var email_line_edit = $CanvasLayer/VBoxContainer/EmailLineEdit
@onready var password_line_edit = $CanvasLayer/VBoxContainer/PasswordLineEdit
@onready var login_button = $CanvasLayer/VBoxContainer/LoginButton
@onready var signup_button = $CanvasLayer/VBoxContainer/SignupButton
@onready var states_label = $CanvasLayer/StatesLabel

# Each message gets a new token so an old timer can't hide a newer message
var _state_token := 0


func _ready():
	TransitionManager.fade_in()
	Firebase.Auth.login_succeeded.connect(on_login_succeeded)
	Firebase.Auth.signup_succeeded.connect(on_signup_succeeded)
	Firebase.Auth.login_failed.connect(on_login_failed)
	Firebase.Auth.signup_failed.connect(on_signup_failed)

	# Let the label receive clicks/taps
	states_label.mouse_filter = Control.MOUSE_FILTER_STOP
	states_label.gui_input.connect(_on_state_gui_input)

	_show_login_form()
	_hide_state()

	var config = ConfigFile.new()
	if config.load("user://auth.cfg") == OK:
		if config.get_value("auth", "stay_logged_out", false):
			_show_logged_out_state()
			return

	if Firebase.Auth.check_auth_file():
		_show_login_state("Logged in")
		# Wait for login_succeeded signal to fire which will handle load_save
	elif OS.get_name() == "Web":
		var provider: AuthProvider = Firebase.Auth.get_GoogleProvider()
		Firebase.Auth.set_redirect_uri("http://localhost:8060/index.html")
		var token = Firebase.Auth.get_token_from_url(provider)
		if token:
			_show_login_state("Logging in")
			Firebase.Auth.login_with_oauth(token, provider)
			return

	_show_logged_out_state()


func _on_login_button_pressed():
	var email = email_line_edit.text
	var password = password_line_edit.text
	_show_login_state("Logging in")
	Firebase.Auth.login_with_email_and_password(email, password)


func _on_signup_button_pressed():
	var email = email_line_edit.text
	var password = password_line_edit.text
	_show_login_state("Signing up")
	Firebase.Auth.signup_with_email_and_password(email, password)


func on_login_succeeded(auth):
	print("Login succeeded: ", auth)
	_show_login_state("Login success!")
	Firebase.Auth.save_auth(auth)
	var config = ConfigFile.new()
	config.set_value("auth", "stay_logged_out", false)
	config.save("user://auth.cfg")
	await SaveManager.load_save()
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")


func on_signup_succeeded(auth):
	print("Signup succeeded: ", auth)
	_show_login_state("Sign up success!")
	Firebase.Auth.save_auth(auth)
	var config = ConfigFile.new()
	config.set_value("auth", "stay_logged_out", false)
	config.save("user://auth.cfg")
	await SaveManager.load_save()
	get_tree().change_scene_to_file("res://scenes/safe_zone.tscn")


func on_login_failed(error_code, message):
	print(error_code)
	print(message)
	_show_login_form()
	_show_state("Login failed. Error: %s" % message, true)


func on_signup_failed(error_code, message):
	print(error_code)
	print(message)
	_show_login_form()
	_show_state("Sign up failed. Error: %s" % message, true)


func _on_sign_in_google_button_pressed():
	var provider: AuthProvider = Firebase.Auth.get_GoogleProvider()
	_show_login_state("Opening Google sign in")
	if OS.get_name() == "Web":
		Firebase.Auth.set_redirect_uri("http://localhost:8060/index.html")
		Firebase.Auth.get_auth_with_redirect(provider)
	else:
		Firebase.Auth.get_auth_localhost(provider, 8060)


func _show_login_state(message: String) -> void:
	_set_login_form_visible(false)
	_show_state(message)


func _show_login_form() -> void:
	_set_login_form_visible(true)


func _set_login_form_visible(is_visible: bool) -> void:
	email_line_edit.visible = is_visible
	password_line_edit.visible = is_visible
	login_button.visible = is_visible


# auto_hide: hide the message after `duration` seconds (used for warnings/errors)
func _show_state(message: String, auto_hide: bool = false, duration: float = 3.0) -> void:
	states_label.text = message
	states_label.visible = true

	_state_token += 1
	if auto_hide:
		var token := _state_token
		await get_tree().create_timer(duration).timeout
		if token == _state_token:
			_hide_state()


func _show_logged_out_state() -> void:
	_hide_state()


func _hide_state() -> void:
	_state_token += 1  # cancels any pending auto-hide timer
	states_label.visible = false


func _on_state_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_hide_state()
	elif event is InputEventScreenTouch and event.pressed:
		_hide_state()


func _on_terms_and_condition_button_pressed() -> void:
	$TermsAndCondition.visible = true
