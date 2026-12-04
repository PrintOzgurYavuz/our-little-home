extends Control

var _busy: bool = false
var _latest_invitation_id: String = ""
var _latest_invitation_token: String = ""
var _current_user_id: String = ""
var _current_home_id: String = ""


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
	SessionManager.session_changed.connect(_refresh_view)
	_refresh_view()


func _exit_tree() -> void:
	if SessionManager.session_changed.is_connected(_refresh_view):
		SessionManager.session_changed.disconnect(_refresh_view)


func open_panel() -> void:
	visible = true
	_refresh_view()
	if BackendClient.is_configured and SessionManager.auth_state != "loading":
		await SessionManager.ensure_session_valid()
		if SessionManager.is_authenticated():
			await SessionManager.refresh_home()
	_refresh_view()


func close_panel() -> void:
	visible = false


func _refresh_view() -> void:
	if not is_inside_tree():
		return
	var authenticated: bool = SessionManager.is_authenticated()
	$Center/Panel/Margin/Scroll/Contents/AuthForm.visible = not authenticated
	$Center/Panel/Margin/Scroll/Contents/HomeForm.visible = authenticated
	$Center/Panel/Margin/Scroll/Contents/StatusLabel.text = SessionManager.status_message
	_refresh_controls()
	if not authenticated:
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
		return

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
	if home.is_empty():
		$Center/Panel/Margin/Scroll/Contents/HomeForm/HomeLabel.text = (
			"No shared home yet. Create one or join with an invitation code."
		)
		$Center/Panel/Margin/Scroll/Contents/HomeForm/CreateHomeButton.visible = true
		$Center/Panel/Margin/Scroll/Contents/HomeForm/HomeNameField.visible = true
		$Center/Panel/Margin/Scroll/Contents/HomeForm/JoinSection.visible = true
		$Center/Panel/Margin/Scroll/Contents/HomeForm/CreateHomeButton.disabled = _busy
		$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions.visible = false
	else:
		var role: String = str(home.get("role", "member"))
		$Center/Panel/Margin/Scroll/Contents/HomeForm/HomeLabel.text = (
			"Shared home: %s (%s)" % [str(home.get("name", "Home")), role]
		)
		$Center/Panel/Margin/Scroll/Contents/HomeForm/CreateHomeButton.visible = false
		$Center/Panel/Margin/Scroll/Contents/HomeForm/HomeNameField.visible = false
		$Center/Panel/Margin/Scroll/Contents/HomeForm/JoinSection.visible = false
		$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions.visible = role == "owner"
		$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/CreateInvitationButton.disabled = _busy
		$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/RevokeInvitationButton.disabled = (
			_busy or _latest_invitation_id == ""
		)
		$Center/Panel/Margin/Scroll/Contents/HomeForm/InviteActions/InviteButtons/CopyInvitationButton.disabled = (
			_latest_invitation_token == ""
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
	await _run_auth_action(
		SessionManager.register_account.bind(
			email,
			password,
			display_name,
			$Center/Panel/Margin/Scroll/Contents/AuthForm/RememberDeviceCheck.button_pressed
		)
	)
	$Center/Panel/Margin/Scroll/Contents/AuthForm/PasswordField.clear()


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
