extends Control

var _busy: bool = false
var _latest_invitation_id: String = ""
var _latest_invitation_token: String = ""
var _current_user_id: String = ""
var _current_home_id: String = ""
## "sign_in" or "sign_up": two separate screens instead of one mixed form.
var mode: String = "sign_in"
var _confirm_field: LineEdit
var _switch_button: Button
var _homes_hint: Label

const AUTH: String = "Center/Panel/Margin/Scroll/Contents/AuthForm"
const HOME: String = "Center/Panel/Margin/Scroll/Contents/HomeForm"


func _ready() -> void:
	visible = false
	$Center/Panel/Margin/Scroll/Contents/FooterButtons/CloseButton.pressed.connect(close_panel)
	$Center/Panel/Margin/Scroll/Contents/FooterButtons/OfflineButton.pressed.connect(close_panel)
	$Center/Panel/Margin/Scroll/Contents/AuthForm/AuthButtons/SignInButton.pressed.connect(_on_sign_in_pressed)
	$Center/Panel/Margin/Scroll/Contents/AuthForm/AuthButtons/RegisterButton.pressed.connect(_on_register_pressed)
	$Center/Panel/Margin/Scroll/Contents/HomeForm/CreateHomeButton.pressed.connect(_on_create_home_pressed)
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/CreateInvitationButton.pressed.connect(
		_on_create_invitation_pressed
	)
	$Center/Panel/Margin/Scroll/Contents/HomeForm/JoinSection/JoinHomeButton.pressed.connect(_on_join_home_pressed)
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/RevokeInvitationButton.pressed.connect(
		_on_revoke_invitation_pressed
	)
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/CopyInvitationButton.pressed.connect(
		_on_copy_invitation_pressed
	)
	$Center/Panel/Margin/Scroll/Contents/HomeForm/SignOutButton.pressed.connect(_on_sign_out_pressed)
	_build_mode_controls()
	SessionManager.session_changed.connect(_refresh_view)
	_refresh_view()


func _exit_tree() -> void:
	if SessionManager.session_changed.is_connected(_refresh_view):
		SessionManager.session_changed.disconnect(_refresh_view)


func open_panel() -> void:
	visible = true
	set_mode("sign_in")
	_refresh_view()
	if BackendClient.is_configured and SessionManager.auth_state != "loading":
		await SessionManager.ensure_session_valid()
		if SessionManager.is_authenticated():
			await SessionManager.refresh_home()
	_refresh_view()


func close_panel() -> void:
	visible = false


func _build_mode_controls() -> void:
	var auth_form: VBoxContainer = get_node(AUTH)
	var password: LineEdit = get_node(AUTH + "/PasswordField")
	password.max_length = 0
	get_node(AUTH + "/DisplayNameField").placeholder_text = "Your name (shown to the people you share a home with)"
	_confirm_field = LineEdit.new()
	_confirm_field.name = "ConfirmPasswordField"
	_confirm_field.placeholder_text = "Password again"
	_confirm_field.secret = true
	_confirm_field.custom_minimum_size = Vector2(0, 42)
	auth_form.add_child(_confirm_field)
	auth_form.move_child(_confirm_field, password.get_index() + 1)
	_switch_button = Button.new()
	_switch_button.name = "SwitchModeButton"
	_switch_button.flat = true
	_switch_button.pressed.connect(func() -> void: set_mode("sign_up" if mode == "sign_in" else "sign_in"))
	auth_form.add_child(_switch_button)
	# Creating, joining and inviting live in My Homes now.
	_homes_hint = Label.new()
	_homes_hint.name = "HomesHint"
	_homes_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_homes_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_homes_hint.text = "Your homes, new homes, joining with a code and invitations are all in My Homes."
	get_node(HOME).add_child(_homes_hint)
	get_node(HOME).move_child(_homes_hint, get_node(HOME + "/SignOutButton").get_index())
	set_mode("sign_in")


## Switches between the sign-in screen and the create-account screen.
func set_mode(next_mode: String) -> void:
	mode = next_mode
	var signing_up: bool = mode == "sign_up"
	get_node(AUTH + "/DisplayNameField").visible = signing_up
	_confirm_field.visible = signing_up
	_confirm_field.clear()
	get_node(AUTH + "/AuthButtons/SignInButton").visible = not signing_up
	get_node(AUTH + "/AuthButtons/RegisterButton").visible = signing_up
	_switch_button.text = "Already have an account? Sign in" if signing_up else "No account yet? Create one"
	if not SessionManager.is_authenticated():
		$Center/Panel/Margin/Scroll/Contents/Heading.text = "Create an account" if signing_up else "Sign in"
		$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = (
			"Choose a name, your email and a password (at least %d characters)." % SessionManager.MIN_PASSWORD_LENGTH
			if signing_up
			else "Sign in with your email and password."
		)


func _refresh_view() -> void:
	if not is_inside_tree():
		return
	var authenticated: bool = SessionManager.is_authenticated()
	$Center/Panel/Margin/Scroll/Contents/AuthForm.visible = not authenticated
	$Center/Panel/Margin/Scroll/Contents/HomeForm.visible = authenticated
	$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = SessionManager.status_message
	_refresh_controls()
	if not authenticated:
		$Center/Panel/Margin/Scroll/Contents/OfflineNote.visible = true
		if _current_user_id != "":
			_clear_invitation_display()
		_current_user_id = ""
		_current_home_id = ""
		$Center/Panel/Margin/Scroll/Contents/HomeForm/AccountLabel.text = ""
		$Center/Panel/Margin/Scroll/Contents/HomeForm/HomeLabel.text = ""
		$Center/Panel/Margin/Scroll/Contents/HomeForm/CreateHomeButton.visible = true
		$Center/Panel/Margin/Scroll/Contents/HomeForm/HomeNameField.visible = true
		$Center/Panel/Margin/Scroll/Contents/HomeForm/JoinSection.visible = true
		$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions.visible = false
		$Center/Panel/Margin/Scroll/Contents/Heading.text = "Create an account" if mode == "sign_up" else "Sign in"
		return

	$Center/Panel/Margin/Scroll/Contents/Heading.text = "Your account"
	for old_control: String in ["HomeLabel", "HomeNameField", "CreateHomeButton", "JoinSection", "InviteActions"]:
		get_node(HOME + "/" + old_control).visible = false
	$Center/Panel/Margin/Scroll/Contents/OfflineNote.visible = false
	var user: Dictionary = SessionManager.get_user()
	var user_id: String = str(user.get("id", ""))
	var home: Dictionary = SessionManager.get_current_home()
	var home_id: String = str(home.get("home_id", ""))
	if user_id != _current_user_id or home_id != _current_home_id:
		_clear_invitation_display()
		_current_user_id = user_id
		_current_home_id = home_id
	$Center/Panel/Margin/Scroll/Contents/HomeForm/AccountLabel.text = (
		"Signed in as %s" % str(user.get("email", user.get("id", "account")))
	)


func _on_sign_in_pressed() -> void:
	var email: String = $Center/Panel/Margin/Scroll/Contents/AuthForm/EmailField.text
	var password: String = $Center/Panel/Margin/Scroll/Contents/AuthForm/PasswordField.text
	await _run_auth_action(
		SessionManager.sign_in.bind(
			email,
			password,
			$Center/Panel/Margin/Scroll/Contents/AuthForm/RememberDeviceCheck.button_pressed
		)
	)
	$Center/Panel/Margin/Scroll/Contents/AuthForm/PasswordField.clear()


func _on_register_pressed() -> void:
	var email: String = $Center/Panel/Margin/Scroll/Contents/AuthForm/EmailField.text
	var password: String = $Center/Panel/Margin/Scroll/Contents/AuthForm/PasswordField.text
	var display_name: String = $Center/Panel/Margin/Scroll/Contents/AuthForm/DisplayNameField.text
	if password != _confirm_field.text:
		$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = "Not accepted: the two passwords are different. Type the same password twice."
		return
	await _run_auth_action(
		SessionManager.register_account.bind(
			email,
			password,
			display_name,
			$Center/Panel/Margin/Scroll/Contents/AuthForm/RememberDeviceCheck.button_pressed
		)
	)
	$Center/Panel/Margin/Scroll/Contents/AuthForm/PasswordField.clear()
	_confirm_field.clear()


func _run_auth_action(action: Callable) -> void:
	if _busy:
		return
	if not BackendClient.is_configured:
		$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = BackendClient.configuration_error
		return
	_set_busy(true)
	var result: Dictionary = await action.call()
	_set_busy(false)
	if not bool(result.get("ok", false)):
		$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = str(
			result.get("error", SessionManager.status_message)
		)
	elif bool(result.get("confirmation_required", false)):
		$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = str(result.get("message", "Check your email to confirm your account."))
	else:
		$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = SessionManager.status_message
		if SessionManager.is_authenticated():
			# Back to whatever was open (usually My Homes), now signed in.
			close_panel()
	_refresh_view()


func _on_create_home_pressed() -> void:
	_set_busy(true)
	var result: Dictionary = await SessionManager.create_home(
		$Center/Panel/Margin/Scroll/Contents/HomeForm/HomeNameField.text
	)
	_set_busy(false)
	_set_result_message(result, "Shared home created.")
	_refresh_view()


func _on_create_invitation_pressed() -> void:
	var home: Dictionary = SessionManager.get_current_home()
	_set_busy(true)
	var result: Dictionary = await SessionManager.create_home_invitation(
		str(home.get("home_id", ""))
	)
	_set_busy(false)
	if not bool(result.get("ok", false)):
		_set_result_message(result, "")
		return
	var invitation: Variant = result.get("data")
	if not invitation is Dictionary:
		$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = (
			"Supabase returned an unexpected invitation response."
		)
		return
	_latest_invitation_id = str(invitation.get("invitation_id", ""))
	_latest_invitation_token = str(invitation.get("token", ""))
	if _latest_invitation_id == "" or _latest_invitation_token == "":
		$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = (
			"Supabase did not return a usable invitation. No code was shown."
		)
		_latest_invitation_id = ""
		_latest_invitation_token = ""
		return
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InvitationCodeLabel.text = (
		"Share this one-time code privately. It expires in 7 days:\n%s"
		% _latest_invitation_token
	)
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InvitationCodeLabel.visible = true
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/CopyInvitationButton.visible = true
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/RevokeInvitationButton.visible = true
	$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = "Invitation created. The code is shown only on this device."
	_refresh_view()


func _on_join_home_pressed() -> void:
	_set_busy(true)
	var result: Dictionary = await SessionManager.join_home_invitation(
		$Center/Panel/Margin/Scroll/Contents/HomeForm/JoinSection/InvitationField.text
	)
	_set_busy(false)
	_set_result_message(result, "You joined the shared home.")
	_refresh_view()


func _on_revoke_invitation_pressed() -> void:
	_set_busy(true)
	var result: Dictionary = await SessionManager.revoke_home_invitation(_latest_invitation_id)
	_set_busy(false)
	if bool(result.get("ok", false)):
		_latest_invitation_id = ""
		_latest_invitation_token = ""
		$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InvitationCodeLabel.text = ""
		$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InvitationCodeLabel.visible = false
		$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/CopyInvitationButton.visible = false
		$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/RevokeInvitationButton.visible = false
	_set_result_message(result, "Invitation revoked.")
	_refresh_view()


func _on_copy_invitation_pressed() -> void:
	if _latest_invitation_token == "":
		return
	DisplayServer.clipboard_set(_latest_invitation_token)
	$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = "Invitation code copied. Share it privately."


func _on_sign_out_pressed() -> void:
	_set_busy(true)
	var result: Dictionary = await SessionManager.sign_out()
	_set_busy(false)
	_set_result_message(result, "Signed out on this device.")
	_refresh_view()


func _set_result_message(result: Dictionary, success_message: String) -> void:
	if bool(result.get("ok", false)):
		$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = success_message
	else:
		$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = str(result.get("error", "The request failed."))


func _set_busy(busy: bool) -> void:
	_busy = busy
	_refresh_controls()


func _refresh_controls() -> void:
	var disabled: bool = _busy or SessionManager.auth_state == "loading"
	var remember_check: CheckBox = $Center/Panel/Margin/Scroll/Contents/AuthForm/RememberDeviceCheck
	remember_check.disabled = disabled or not BackendClient.is_configured or not SecureStore.is_available()
	if not SecureStore.is_available():
		remember_check.button_pressed = false
	$Center/Panel/Margin/Scroll/Contents/AuthForm/AuthButtons/SignInButton.disabled = disabled
	$Center/Panel/Margin/Scroll/Contents/AuthForm/AuthButtons/RegisterButton.disabled = disabled
	$Center/Panel/Margin/Scroll/Contents/HomeForm/CreateHomeButton.disabled = disabled
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/CreateInvitationButton.disabled = disabled
	$Center/Panel/Margin/Scroll/Contents/HomeForm/JoinSection/JoinHomeButton.disabled = disabled
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/RevokeInvitationButton.disabled = (
		disabled or _latest_invitation_id == ""
	)
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/CopyInvitationButton.disabled = (
		_latest_invitation_token == ""
	)
	$Center/Panel/Margin/Scroll/Contents/HomeForm/SignOutButton.disabled = disabled


func _clear_invitation_display() -> void:
	_latest_invitation_id = ""
	_latest_invitation_token = ""
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InvitationCodeLabel.text = ""
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InvitationCodeLabel.visible = false
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/CopyInvitationButton.visible = false
	$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/RevokeInvitationButton.visible = false
