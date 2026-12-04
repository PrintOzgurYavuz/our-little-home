extends RefCounted
class_name ProceduralAudio

## Sounds and music synthesised in code, so the game ships without audio files
## (no licences to track). Every stream is generated once and cached.

const MIX_RATE: int = 22050
const MUSIC_CACHE_PATH: String = "user://cache/music_box_v1.wav"

static var _cache: Dictionary = {}


## A slow music-box lullaby (about 38 s) that loops seamlessly.
## Generating takes a moment, so it is cached on disk after the first run.
static func music() -> AudioStreamWAV:
	if _cache.has("music"):
		return _cache["music"]
	var stream: AudioStreamWAV = null
	if FileAccess.file_exists(MUSIC_CACHE_PATH):
		stream = AudioStreamWAV.load_from_file(MUSIC_CACHE_PATH)
	if stream == null:
		stream = _build_music()
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://cache"))
		stream.save_to_wav(MUSIC_CACHE_PATH)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * float(stream.mix_rate))
	_cache["music"] = stream
	return stream


static func footstep() -> AudioStreamWAV:
	return _cached("footstep", func() -> PackedFloat32Array:
		var samples: PackedFloat32Array = _silence(0.14)
		var rng := RandomNumberGenerator.new()
		rng.seed = 11
		var low: float = 0.0
		for i: int in samples.size():
			var t: float = float(i) / MIX_RATE
			low += (rng.randf_range(-1.0, 1.0) - low) * 0.08
			var thump: float = sin(TAU * 70.0 * t) * exp(-t * 45.0)
			samples[i] = (low * 1.6 + thump * 0.6) * exp(-t * 32.0) * 0.55
		return samples
	)


static func paper() -> AudioStreamWAV:
	return _cached("paper", func() -> PackedFloat32Array:
		var samples: PackedFloat32Array = _silence(0.55)
		var rng := RandomNumberGenerator.new()
		rng.seed = 23
		var previous: float = 0.0
		for i: int in samples.size():
			var t: float = float(i) / MIX_RATE
			var noise: float = rng.randf_range(-1.0, 1.0)
			var high: float = noise - previous  # crude high-pass = crisp rustle
			previous = noise
			# Three small crinkles of decreasing loudness.
			var envelope: float = 0.0
			for start: float in [0.0, 0.17, 0.33]:
				if t >= start:
					envelope += exp(-(t - start) * 18.0) * (1.0 - start)
			samples[i] = high * envelope * 0.22
		return samples
	)


static func photo_place() -> AudioStreamWAV:
	return _cached("photo_place", func() -> PackedFloat32Array:
		var samples: PackedFloat32Array = _silence(0.3)
		for i: int in samples.size():
			var t: float = float(i) / MIX_RATE
			var tap: float = sin(TAU * 180.0 * t) * exp(-t * 40.0)
			var tick: float = sin(TAU * 1400.0 * t) * exp(-t * 120.0)
			samples[i] = (tap * 0.6 + tick * 0.25)
		return samples
	)


static func chime() -> AudioStreamWAV:
	return _cached("chime", func() -> PackedFloat32Array:
		var samples: PackedFloat32Array = _silence(1.4)
		_add_bell(samples, 0.0, 1046.5, 0.25, 1.3)
		_add_bell(samples, 0.12, 1568.0, 0.2, 1.2)
		return samples
	)


static func _cached(key: String, build: Callable) -> AudioStreamWAV:
	if not _cache.has(key):
		_cache[key] = _to_stream(build.call())
	return _cache[key]


static func _silence(seconds: float) -> PackedFloat32Array:
	var samples: PackedFloat32Array = PackedFloat32Array()
	samples.resize(int(seconds * MIX_RATE))
	samples.fill(0.0)
	return samples


## Music-box note: a few inharmonic partials with a fast attack and long decay.
static func _add_bell(samples: PackedFloat32Array, start: float, frequency: float, volume: float, length: float) -> void:
	var first: int = int(start * MIX_RATE)
	var count: int = mini(int(length * MIX_RATE), samples.size() - first)
	var partials: Array = [[1.0, 1.0, 3.2], [2.0, 0.35, 5.0], [3.01, 0.12, 8.0], [4.2, 0.06, 11.0]]
	for i: int in range(count):
		var t: float = float(i) / MIX_RATE
		var attack: float = minf(1.0, t * 400.0)
		var value: float = 0.0
		for partial: Array in partials:
			value += sin(TAU * frequency * float(partial[0]) * t) * float(partial[1]) * exp(-t * float(partial[2]))
		var index: int = (first + i) % samples.size()  # wrap so the loop tail is seamless
		samples[index] += value * attack * volume


static func _build_music() -> AudioStreamWAV:
	var beat: float = 0.6
	# Gentle I - vi - IV - V progression in F major, two bars each, played twice
	# with a small melody variation the second time.
	var chords: Array = [
		[349.23, 440.0, 523.25], [293.66, 349.23, 440.0], [233.08, 293.66, 349.23], [261.63, 329.63, 392.0],
	]
	var melody_a: Array = [698.46, 659.25, 587.33, 523.25, 587.33, 523.25, 440.0, 466.16]
	var melody_b: Array = [523.25, 587.33, 698.46, 783.99, 698.46, 659.25, 587.33, 523.25]
	var bars: int = chords.size() * 4
	var samples: PackedFloat32Array = _silence(bars * 4.0 * beat)
	for bar: int in range(bars):
		var chord: Array = chords[(bar / 2) % chords.size()]
		var bar_start: float = bar * 4.0 * beat
		# Arpeggio on every beat.
		for step: int in range(4):
			var note: float = float(chord[[0, 1, 2, 1][step]]) / 2.0
			_add_bell(samples, bar_start + step * beat, note, 0.10, 2.2)
		# Melody on the first and third beat.
		var melody: Array = melody_a if bar < bars / 2 else melody_b
		for half: int in range(2):
			var note_index: int = (bar * 2 + half) % melody.size()
			if (bar + half) % 3 == 2:
				continue  # leave some air
			_add_bell(samples, bar_start + half * 2.0 * beat, float(melody[note_index]), 0.13, 2.6)
	# Soft limiter so overlapping notes never clip.
	for i: int in samples.size():
		samples[i] = tanh(samples[i] * 1.4) * 0.6
	return _to_stream(samples)


static func _to_stream(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i: int in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = bytes
	return stream
