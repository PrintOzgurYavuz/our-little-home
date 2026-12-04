class_name SupabaseConfig
extends RefCounted

const CONFIG_FILE: String = "user://supabase/config.json"
## Shipped with exported builds (git-ignored). A user:// file still wins, so a
## developer can point a build at another project.
const BUNDLED_CONFIG_FILE: String = "res://config/supabase.json"
const ENVIRONMENT_VARIABLE_PREFIX: String = "OUR_LITTLE_HOME_SUPABASE_"


static func load_config() -> Dictionary:
	var config_document: Dictionary = {}
	var config_path: String = CONFIG_FILE if FileAccess.file_exists(CONFIG_FILE) else BUNDLED_CONFIG_FILE
	if FileAccess.file_exists(config_path):
		var file: FileAccess = FileAccess.open(config_path, FileAccess.READ)
		if file == null:
			return {"ok": false, "error": "Could not read the Supabase configuration file."}
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if not parsed is Dictionary:
			return {"ok": false, "error": "Supabase configuration must be a JSON object."}
		config_document = parsed

	var environment: String = OS.get_environment(ENVIRONMENT_VARIABLE_PREFIX + "ENV")
	if environment == "":
		environment = str(config_document.get("active_environment", "development"))
	if environment not in ["development", "production"]:
		return {"ok": false, "error": "Supabase environment must be development or production."}

	var environments: Variant = config_document.get("environments", {})
	if not environments is Dictionary:
		return {"ok": false, "error": "Supabase environments must be configured as an object."}
	var environment_config: Variant = environments.get(environment, {})
	if not environment_config is Dictionary:
		return {"ok": false, "error": "Supabase environment configuration must be an object."}

	var environment_suffix: String = environment.to_upper()
	var project_url: String = OS.get_environment(
		ENVIRONMENT_VARIABLE_PREFIX + environment_suffix + "_URL"
	)
	if project_url == "":
		project_url = str(environment_config.get("project_url", ""))
	var public_key: String = OS.get_environment(
		ENVIRONMENT_VARIABLE_PREFIX + environment_suffix + "_ANON_KEY"
	)
	if public_key == "":
		public_key = str(environment_config.get("anon_key", ""))

	project_url = project_url.strip_edges().trim_suffix("/")
	public_key = public_key.strip_edges()
	if project_url == "" or public_key == "":
		return {
			"ok": false,
			"error": "Supabase is not configured. The game will continue in offline mode.",
			"environment": environment,
		}
	if not _is_allowed_url(project_url, environment):
		return {
			"ok": false,
			"error": "Supabase project URL must use HTTPS (HTTP is allowed only for a local development server).",
			"environment": environment,
		}
	if _looks_like_private_key(public_key):
		return {
			"ok": false,
			"error": "A service-role or secret key cannot be used by the game client.",
			"environment": environment,
		}
	if public_key.to_lower().contains("placeholder") or public_key.to_lower().contains("your_"):
		return {
			"ok": false,
			"error": "Replace the Supabase public-key placeholder before enabling online features.",
			"environment": environment,
		}
	if public_key.length() > 4096 or public_key.contains("\n") or public_key.contains("\r"):
		return {
			"ok": false,
			"error": "Supabase public key has an invalid format.",
			"environment": environment,
		}

	return {
		"ok": true,
		"environment": environment,
		"project_url": project_url,
		"public_key": public_key,
	}


static func _is_allowed_url(project_url: String, environment: String) -> bool:
	var https_pattern: RegEx = RegEx.new()
	https_pattern.compile("^https://[A-Za-z0-9.-]+(:[0-9]{1,5})?$")
	if https_pattern.search(project_url) != null:
		return true
	if environment != "development":
		return false
	var local_pattern: RegEx = RegEx.new()
	local_pattern.compile("^http://(localhost|127\\.0\\.0\\.1)(:[0-9]{1,5})?$")
	return local_pattern.search(project_url) != null


static func _looks_like_private_key(key: String) -> bool:
	var normalized_key: String = key.to_lower()
	if normalized_key.begins_with("sb_secret_") or normalized_key.contains("service_role"):
		return true
	var jwt_parts: PackedStringArray = key.split(".")
	if jwt_parts.size() < 2:
		return false
	var payload: String = jwt_parts[1].replace("-", "+").replace("_", "/")
	while payload.length() % 4 != 0:
		payload += "="
	var decoded_payload: PackedByteArray = Marshalls.base64_to_raw(payload)
	var claims: Variant = JSON.parse_string(decoded_payload.get_string_from_utf8())
	return claims is Dictionary and str(claims.get("role", "")) == "service_role"
