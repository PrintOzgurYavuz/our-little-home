extends Node

const MUSIC_BUS: StringName = &"Music"
const AMBIENCE_BUS: StringName = &"Ambience"
const SFX_BUS: StringName = &"SFX"
const MAX_ACTIVE_EFFECTS: int = 6

var _music_player: AudioStreamPlayer
var _ambience_player: AudioStreamPlayer
var _active_effects: Array[AudioStreamPlayer] = []
var _effect_timestamps: Dictionary = {}
var _music_task_id: int = -1


func _ready() -> void:
	_ensure_buses()
	apply_settings(SaveManager.get_user_settings())
	# Every button in every menu clicks softly when pressed.
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.has_meta("silent"):
		var button: BaseButton = node
		if not button.pressed.is_connected(_play_button_click):
			button.pressed.connect(_play_button_click)


func _play_button_click() -> void:
	play_effect(SoundLibrary.ui_click(), SFX_BUS, "ui_click", 0.05, randf_range(0.97, 1.03), -10.0)


func apply_settings(settings: Dictionary) -> void:
	_set_bus_volume(&"Master", float(settings.get("master_volume", 1.0)))
	_set_bus_volume(MUSIC_BUS, float(settings.get("music_volume", 0.7)))
	_set_bus_volume(AMBIENCE_BUS, float(settings.get("music_volume", 0.7)))
	_set_bus_volume(SFX_BUS, float(settings.get("sfx_volume", 0.8)))
	var master_index: int = AudioServer.get_bus_index(&"Master")
	if master_index >= 0:
		AudioServer.set_bus_mute(master_index, bool(settings.get("audio_muted", false)))


func play_music(stream: AudioStream, fade_seconds: float = 0.6) -> void:
	_play_looping_stream(stream, MUSIC_BUS, _music_player, fade_seconds, true)


func play_ambience(stream: AudioStream, fade_seconds: float = 0.8) -> void:
	_play_looping_stream(stream, AMBIENCE_BUS, _ambience_player, fade_seconds, false)


func stop_music(fade_seconds: float = 0.4) -> void:
	_fade_out_player(_music_player, fade_seconds)


func stop_ambience(fade_seconds: float = 0.6) -> void:
	_fade_out_player(_ambience_player, fade_seconds)


## Starts the synthesised background music. The first run builds it on a
## worker thread (a few seconds) and caches it, so the game never stalls.
func start_background_music() -> void:
	if DisplayServer.get_name() == "headless":
		return  # Tests: no audio device and no lingering worker thread.
	if FileAccess.file_exists(ProceduralAudio.MUSIC_CACHE_PATH):
		play_music(ProceduralAudio.music(), 2.0)
		return
	if _music_task_id >= 0:
		return
	_music_task_id = WorkerThreadPool.add_task(_build_music_in_background, false, "Build music")


func _build_music_in_background() -> void:
	ProceduralAudio.music()
	call_deferred("_on_background_music_ready")


func _on_background_music_ready() -> void:
	if _music_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_music_task_id)
		_music_task_id = -1
	play_music(ProceduralAudio.music(), 2.0)


func _exit_tree() -> void:
	if _music_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_music_task_id)
		_music_task_id = -1


func play_effect(
	stream: AudioStream,
	bus_name: StringName = SFX_BUS,
	throttle_key: String = "",
	minimum_interval: float = 0.08,
	pitch_scale: float = 1.0,
	volume_db: float = 0.0
) -> void:
	if stream == null:
		return
	var now_msec: int = Time.get_ticks_msec()
	if throttle_key != "":
		var last_played: int = int(_effect_timestamps.get(throttle_key, -1))
		if last_played >= 0 and float(now_msec - last_played) / 1000.0 < minimum_interval:
			return
		_effect_timestamps[throttle_key] = now_msec
	while _active_effects.size() >= MAX_ACTIVE_EFFECTS:
		var oldest: AudioStreamPlayer = _active_effects.pop_front()
		if is_instance_valid(oldest):
			oldest.stop()
			oldest.queue_free()
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = stream
	player.pitch_scale = pitch_scale
	player.volume_db = volume_db
	player.bus = String(bus_name) if AudioServer.get_bus_index(bus_name) >= 0 else String(SFX_BUS)
	player.finished.connect(player.queue_free)
	player.finished.connect(_remove_effect_player.bind(player))
	add_child(player)
	_active_effects.append(player)
	player.play()


func _ensure_buses() -> void:
	for bus_name: StringName in [MUSIC_BUS, AMBIENCE_BUS, SFX_BUS]:
		if AudioServer.get_bus_index(bus_name) >= 0:
			continue
		var index: int = AudioServer.bus_count
		AudioServer.add_bus(index)
		AudioServer.set_bus_name(index, String(bus_name))
		AudioServer.set_bus_send(index, "Master")


func _set_bus_volume(bus_name: StringName, linear_volume: float) -> void:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		push_error("Audio bus '%s' is not available." % bus_name)
		return
	var bounded_volume: float = clampf(linear_volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(bounded_volume, 0.0001)))


func _play_looping_stream(
	stream: AudioStream,
	bus_name: StringName,
	player: AudioStreamPlayer,
	fade_seconds: float,
	is_music: bool
) -> void:
	if stream == null:
		push_warning("No %s stream is configured; add a licensed project audio asset before playback." % ("music" if is_music else "ambient"))
		return
	if not is_instance_valid(player):
		player = AudioStreamPlayer.new()
		player.name = "MusicPlayer" if is_music else "AmbiencePlayer"
		player.bus = String(bus_name)
		add_child(player)
		if is_music:
			_music_player = player
		else:
			_ambience_player = player
	if player.stream == stream and player.playing:
		return
	player.stream = stream
	player.volume_db = -48.0 if fade_seconds > 0.0 else 0.0
	player.play()
	if fade_seconds > 0.0:
		var tween: Tween = create_tween()
		tween.tween_property(player, "volume_db", 0.0, fade_seconds)


func _fade_out_player(player: AudioStreamPlayer, fade_seconds: float) -> void:
	if not is_instance_valid(player) or not player.playing:
		return
	if fade_seconds <= 0.0:
		player.stop()
		return
	var tween: Tween = create_tween()
	tween.tween_property(player, "volume_db", -48.0, fade_seconds)
	tween.tween_callback(player.stop)


func _remove_effect_player(player: AudioStreamPlayer) -> void:
	_active_effects.erase(player)
