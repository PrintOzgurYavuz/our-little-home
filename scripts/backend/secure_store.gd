class_name SecureStore
extends RefCounted
## Keeps the "stay signed in" refresh token encrypted by the operating system.
##
## Windows: DPAPI (CurrentUser scope) through Windows PowerShell's
## ProtectedData, so only the same Windows account can decrypt it. The secret
## travels to PowerShell in an environment variable of this process (readable
## only by the same user), never on the command line.
## macOS: the login Keychain through the `security` tool.
## Elsewhere: not available; the caller must not save the token.

const KEYCHAIN_SERVICE: String = "Our Little Home"
const KEYCHAIN_ACCOUNT: String = "refresh_token"
const SECRET_VARIABLE: String = "OUR_LITTLE_HOME_SECRET_IO"

const _PROTECT_SCRIPT: String = "Add-Type -AssemblyName System.Security; $b=[Text.Encoding]::UTF8.GetBytes($env:%s); $p=[Security.Cryptography.ProtectedData]::Protect($b,$null,'CurrentUser'); [Convert]::ToBase64String($p)"
const _UNPROTECT_SCRIPT: String = "Add-Type -AssemblyName System.Security; $b=[Convert]::FromBase64String($env:%s); $p=[Security.Cryptography.ProtectedData]::Unprotect($b,$null,'CurrentUser'); [Convert]::ToBase64String($p)"


static func method() -> String:
	match OS.get_name():
		"Windows":
			return "dpapi"
		"macOS":
			return "keychain"
	return ""


static func is_available() -> bool:
	return method() != ""


## Returns the value to store in the session file ("" on failure). For the
## Keychain the secret itself lives in the Keychain and "keychain" is returned.
static func protect(secret: String) -> String:
	match method():
		"dpapi":
			return _run_powershell(_PROTECT_SCRIPT % SECRET_VARIABLE, secret)
		"keychain":
			var output: Array = []
			var code: int = OS.execute("security", PackedStringArray([
				"add-generic-password", "-U", "-a", KEYCHAIN_ACCOUNT, "-s", KEYCHAIN_SERVICE, "-w", secret,
			]), output, true)
			return "keychain" if code == 0 else ""
	return ""


## Reverses protect(); "" when it cannot be decrypted (other user/PC, damage).
static func unprotect(stored: String) -> String:
	match method():
		"dpapi":
			var base64: String = _run_powershell(_UNPROTECT_SCRIPT % SECRET_VARIABLE, stored)
			if base64 == "":
				return ""
			return Marshalls.base64_to_raw(base64).get_string_from_utf8()
		"keychain":
			var output: Array = []
			var code: int = OS.execute("security", PackedStringArray([
				"find-generic-password", "-a", KEYCHAIN_ACCOUNT, "-s", KEYCHAIN_SERVICE, "-w",
			]), output, true)
			return str(output[0]).strip_edges() if code == 0 and not output.is_empty() else ""
	return ""


static func forget() -> void:
	if method() == "keychain":
		OS.execute("security", PackedStringArray([
			"delete-generic-password", "-a", KEYCHAIN_ACCOUNT, "-s", KEYCHAIN_SERVICE,
		]), [], true)


static func _run_powershell(script: String, secret_input: String) -> String:
	OS.set_environment(SECRET_VARIABLE, secret_input)
	var output: Array = []
	var code: int = OS.execute("powershell.exe", PackedStringArray([
		"-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-Command", script,
	]), output, true)
	OS.unset_environment(SECRET_VARIABLE)
	if code != 0 or output.is_empty():
		return ""
	var text: String = str(output[0]).strip_edges()
	# Base64 only; anything else means PowerShell printed an error.
	var pattern: RegEx = RegEx.new()
	pattern.compile("^[A-Za-z0-9+/=]+$")
	return text if pattern.search(text) != null else ""
