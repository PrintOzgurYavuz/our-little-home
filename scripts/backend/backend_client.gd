extends Node

const MAX_RESPONSE_BYTES: int = 1024 * 1024
const REQUEST_TIMEOUT_SECONDS: float = 20.0
const MAX_MEDIA_BYTES: int = 12 * 1024 * 1024
const MEDIA_TIMEOUT_SECONDS: float = 90.0

var is_configured: bool = false
var environment: String = "development"
var configuration_error: String = "Supabase is not configured. The game will continue in offline mode."
var _project_url: String = ""
var _public_key: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var configuration: Dictionary = SupabaseConfig.load_config()
	if not bool(configuration.get("ok", false)):
		configuration_error = str(configuration.get("error", configuration_error))
		return
	is_configured = true
	environment = str(configuration["environment"])
	_project_url = str(configuration["project_url"])
	_public_key = str(configuration["public_key"])
	configuration_error = ""


## The Realtime WebSocket address (with the public key), or "" offline.
func realtime_url() -> String:
	if not is_configured:
		return ""
	var base: String = _project_url.replace("https://", "wss://").replace("http://", "ws://")
	return "%s/realtime/v1/websocket?apikey=%s&vsn=1.0.0" % [base, _public_key.uri_encode()]


func request_json(
	path: String,
	method: HTTPClient.Method,
	payload: Dictionary = {},
	access_token: String = ""
) -> Dictionary:
	if not is_configured:
		return {"ok": false, "status": 0, "error": configuration_error}
	if not path.begins_with("/") or path.begins_with("//"):
		return {"ok": false, "status": 0, "error": "The backend request path is invalid."}

	var request_node: HTTPRequest = HTTPRequest.new()
	request_node.timeout = REQUEST_TIMEOUT_SECONDS
	request_node.body_size_limit = MAX_RESPONSE_BYTES
	request_node.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(request_node)

	var headers: PackedStringArray = PackedStringArray([
		"apikey: " + _public_key,
		"Content-Type: application/json",
		"Accept: application/json",
	])
	if access_token != "":
		headers.append("Authorization: Bearer " + access_token)
	var request_body: String = JSON.stringify(payload) if not payload.is_empty() else ""
	var request_error: Error = request_node.request(
		_project_url + path,
		headers,
		method,
		request_body
	)
	if request_error != OK:
		request_node.queue_free()
		return {
			"ok": false,
			"status": 0,
			"error": "Could not start the network request (error %d)." % request_error,
		}

	var response: Array = await request_node.request_completed
	request_node.queue_free()
	var result: int = int(response[0])
	var status_code: int = int(response[1])
	var response_bytes: PackedByteArray = response[3]
	if result != HTTPRequest.RESULT_SUCCESS:
		var network_message: String = "Network request failed."
		if result == HTTPRequest.RESULT_TIMEOUT:
			network_message = "The request timed out. Check your connection and try again."
		elif result in [
			HTTPRequest.RESULT_CANT_CONNECT,
			HTTPRequest.RESULT_CANT_RESOLVE,
			HTTPRequest.RESULT_CONNECTION_ERROR,
		]:
			network_message = "Could not connect to Supabase. Check your internet connection."
		elif result == HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR:
			network_message = "A secure connection to Supabase could not be established."
		elif result == HTTPRequest.RESULT_BODY_SIZE_LIMIT_EXCEEDED:
			network_message = "Supabase returned a response that was too large."
		return {"ok": false, "status": status_code, "error": network_message}
	if response_bytes.size() > MAX_RESPONSE_BYTES:
		return {"ok": false, "status": status_code, "error": "The server response was too large."}

	var response_text: String = response_bytes.get_string_from_utf8()
	var response_data: Variant = null
	if response_text.strip_edges() != "":
		# A function that finds nothing (e.g. get_my_home before joining a home)
		# answers with a literal `null`, which is valid; only real parse errors
		# count as unreadable.
		var parser: JSON = JSON.new()
		if parser.parse(response_text) == OK:
			response_data = parser.data
		else:
			return {
				"ok": false,
				"status": status_code,
				"error": "Supabase returned an unreadable response.",
			}
	if status_code < 200 or status_code >= 300:
		return {
			"ok": false,
			"status": status_code,
			"error": _read_server_error(response_data, status_code),
			"data": response_data,
		}
	if response_data != null and not (response_data is Dictionary or response_data is Array):
		return {
			"ok": false,
			"status": status_code,
			"error": "Supabase returned an unexpected response format.",
		}
	return {"ok": true, "status": status_code, "data": response_data}


## Binary request for Supabase Storage (photo upload/download). Returns
## {ok, status, body: PackedByteArray, error}. body_bytes may be empty.
func request_raw(
	path: String,
	method: HTTPClient.Method,
	body_bytes: PackedByteArray,
	content_type: String,
	access_token: String,
	extra_headers: PackedStringArray = PackedStringArray()
) -> Dictionary:
	if not is_configured:
		return {"ok": false, "status": 0, "error": configuration_error}
	if not path.begins_with("/") or path.begins_with("//"):
		return {"ok": false, "status": 0, "error": "The backend request path is invalid."}
	var request_node: HTTPRequest = HTTPRequest.new()
	request_node.timeout = MEDIA_TIMEOUT_SECONDS
	request_node.body_size_limit = MAX_MEDIA_BYTES
	request_node.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(request_node)
	var headers: PackedStringArray = PackedStringArray(["apikey: " + _public_key])
	if content_type != "":
		headers.append("Content-Type: " + content_type)
	if access_token != "":
		headers.append("Authorization: Bearer " + access_token)
	headers.append_array(extra_headers)
	var request_error: Error = request_node.request_raw(_project_url + path, headers, method, body_bytes)
	if request_error != OK:
		request_node.queue_free()
		return {"ok": false, "status": 0, "error": "Could not start the network request (error %d)." % request_error}
	var response: Array = await request_node.request_completed
	request_node.queue_free()
	var result: int = int(response[0])
	var status_code: int = int(response[1])
	var response_bytes: PackedByteArray = response[3]
	if result != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "status": 0 if status_code == 0 else status_code, "error": "Network request failed (%d)." % result}
	if status_code < 200 or status_code >= 300:
		var parsed: Variant = JSON.parse_string(response_bytes.get_string_from_utf8())
		return {"ok": false, "status": status_code, "error": _read_server_error(parsed, status_code)}
	return {"ok": true, "status": status_code, "body": response_bytes}


func _read_server_error(response_data: Variant, status_code: int) -> String:
	var message: String = ""
	if response_data is Dictionary:
		for key: String in ["msg", "message", "error_description", "error"]:
			var value: Variant = response_data.get(key)
			if value is String and value.strip_edges() != "":
				message = value.strip_edges()
				break
	if message == "":
		message = "The server rejected the request (HTTP %d)." % status_code
	return message
