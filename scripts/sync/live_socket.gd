extends RefCounted
class_name LiveSocket
## A thin WebSocket wrapper for LiveChannel. Tests replace it with a fake that
## overrides the same five methods.

const CONNECTING: int = 0
const OPEN: int = 1
const CLOSED: int = 2

var _peer: WebSocketPeer


func open(url: String) -> Error:
	_peer = WebSocketPeer.new()
	_peer.inbound_buffer_size = 1 << 20
	return _peer.connect_to_url(url)


func poll() -> void:
	if _peer != null:
		_peer.poll()


func get_state() -> int:
	if _peer == null:
		return CLOSED
	match _peer.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			return OPEN
		WebSocketPeer.STATE_CONNECTING:
			return CONNECTING
	return CLOSED


func send_text(text: String) -> Error:
	if _peer == null or _peer.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return ERR_UNAVAILABLE
	return _peer.send_text(text)


## The text messages that arrived since the last call.
func receive() -> Array[String]:
	var result: Array[String] = []
	if _peer == null:
		return result
	while _peer.get_available_packet_count() > 0:
		result.append(_peer.get_packet().get_string_from_utf8())
	return result


func close() -> void:
	if _peer != null:
		_peer.close()
