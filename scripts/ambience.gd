extends AudioStreamPlayer
## Procedural sound. No audio files: every sound is synthesised here,
## into an AudioStreamGenerator.
##
## Ambience layers (set_layer(name, volume, fade_seconds)):
##   wind    howling filtered noise with gusts
##   fire    low roar plus random crackles
##   drone   a slow, dark minor pad
##   heart   a heartbeat (tempo: heart_bpm)
##   water   lapping bathwater
##   crowd   tavern murmur
##   rumble  distant siege / collapse
##   choir   cold, high, glassy tone (the binding)
##   room    the hush of a closed room
##   drip    water dripping somewhere in the dark, with echo
## Music layers (same call; each is a looping piece with its own clock):
##   theme   music-box lullaby in D minor (the title)
##   vola    low harp, slow and circling, with a flat second that will not resolve
##   tobin   a plain flute tune over a harp, like something from home
##   holt    bowed strings, four slow chords, a hymn
## One-shots: sfx("boom"|"burst"|"bell"|"hiss"|"tick"|"select"),
##   step(material) for footsteps, voice(pitch, vowel, bright) for speech hum.

const RATE := 22050.0

var layers := {
	"wind": [0.0, 0.0, 0.0], "fire": [0.0, 0.0, 0.0], "drone": [0.0, 0.0, 0.0],
	"heart": [0.0, 0.0, 0.0], "water": [0.0, 0.0, 0.0], "crowd": [0.0, 0.0, 0.0],
	"rumble": [0.0, 0.0, 0.0], "choir": [0.0, 0.0, 0.0], "room": [0.0, 0.0, 0.0],
	"drip": [0.0, 0.0, 0.0],
	"theme": [0.0, 0.0, 0.0], "vola": [0.0, 0.0, 0.0], "tobin": [0.0, 0.0, 0.0], "holt": [0.0, 0.0, 0.0],
}  # name -> [current, target, step_per_sample]
var heart_bpm := 62.0

# ---------------------------------------------------------------- music
# Patterns are semitones above the track's root. -99 is a rest. An array in
# a pattern is a chord. Each track: [instrument, pattern, beats per step, root Hz, amp]
const D4 := 293.66
const SONGS := {
	"theme": {"beat": 0.62, "tracks": [
		["box", [7, 12, 10, 7, 8, 7, 5, 3, 2, 3, 5, 7, 0, -99, -99, -99,
			7, 12, 10, 7, 8, 7, 5, 8, 7, 5, 3, 2, 0, -99, -99, -99,
			3, 5, 7, 8, 7, 5, 3, 2, 3, 2, 0, -2, 0, -99, -99, -99], 1, D4, 0.24],
		["box", [-12, -16, -14, -17, -12, -16, -17, -12, -9, -12, -14, -12], 4, D4, 0.16]]},
	# Vola: D minor with the Phrygian E-flat leaning on everything. Slow,
	# low, patient. The high notes come rarely, like her attention.
	"vola": {"beat": 0.48, "tracks": [
		["harp", [0, 7, 12, 13, 12, 7, 3, 7, 0, 7, 12, 15, 13, 12, 7, 1,
			-2, 5, 10, 13, 10, 5, 1, 5, -4, 3, 8, 13, 12, 8, 7, 1], 1, 146.83, 0.30],
		["harp", [-99, -99, 25, -99, 24, -99, -99, -99, -99, -99, 27, -99, 25, 24, -99, -99], 2, 146.83, 0.15],
		["bow", [[0, 7], [1, 8], [-2, 5], [-4, 3]], 8, 73.42, 0.10]]},
	# Tobin: F major, a simple tune he might have whistled on a farm.
	"tobin": {"beat": 0.66, "tracks": [
		["flute", [0, 2, 4, 7, 4, 2, 0, -99, 5, 4, 2, 0, 2, -99, -99, -99,
			0, 2, 4, 7, 9, 7, 4, 2, 0, 2, -1, -3, 0, -99, -99, -99], 1, 349.23, 0.15],
		["harp", [0, 7, 12, 7, -3, 4, 9, 4, 5, 9, 12, 9, 7, 11, 14, 11], 1, 174.61, 0.12]]},
	# Holt: a hymn in G minor, four chords, bowed, very slow.
	"holt": {"beat": 0.9, "tracks": [
		["bow", [[0, 3, 7], [-4, 0, 3], [-2, 2, 5], [-5, -1, 2]], 4, 196.0, 0.07],
		["bow", [-12, -16, -14, -17], 4, 196.0, 0.10],
		["flute", [7, -99, -99, 5, 3, -99, -99, -99, 2, -99, 3, 5, 2, -99, -99, -99], 1, 392.0, 0.07]]},
}
const BASE := {"box": 293.66, "harp": 146.83, "flute": 349.23, "bow": 196.0}
const LEN := {"box": 2.6, "harp": 3.0, "flute": 1.4, "bow": 3.6}
var _samples := {}  # instrument -> AudioStreamWAV at BASE pitch
var _voices := []  # one AudioStreamWAV per vowel, at VOICE_BASE
const VOICE_BASE := 150.0
var _clocks := {}  # song -> [beat_time, step]
var _pool: Array = []  # AudioStreamPlayers for notes
var _vpool: Array = []  # AudioStreamPlayers for voice
var _vnext := 0

var _pb: AudioStreamGeneratorPlayback
var _t := 0.0
var _rng := RandomNumberGenerator.new()
var _echo := PackedFloat32Array()
var _echo_i := 0
# filter states
var _w1 := 0.0
var _w2 := 0.0
var _gust := 0.5
var _gust_target := 0.5
var _f1 := 0.0
var _crackle := 0.0
var _crackle_lp := 0.0
var _wa := 0.0
var _wb := 0.0
var _c1 := 0.0
var _c2 := 0.0
var _cam := 0.5
var _r1 := 0.0
var _rm := 0.0
var _drip_next := 1.0
var _ph := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _oneshots: Array = []  # [kind, age, length, extra...]


func _ready() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = RATE
	gen.buffer_length = 0.25
	stream = gen
	_echo.resize(int(RATE * 0.41))
	volume_db = -4.0
	play()
	_pb = get_stream_playback()
	_make_bus()
	for inst in BASE.keys():
		_samples[inst] = _wav(_render(inst, BASE[inst]))
	for v in 5:
		_voices.append(_wav(_render_voice(v)))
	for i in 20:
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		add_child(p)
		_pool.append(p)
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_vpool.append(p)
	for song in SONGS.keys():
		_clocks[song] = [0.0, 0]


func _make_bus() -> void:
	if AudioServer.get_bus_index("Music") >= 0:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, "Music")
	AudioServer.set_bus_send(i, "Master")
	var rv := AudioEffectReverb.new()
	rv.room_size = 0.85
	rv.damping = 0.55
	rv.wet = 0.38
	rv.dry = 0.8
	rv.spread = 0.6
	AudioServer.add_bus_effect(i, rv)


func _wav(data: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(data.size() * 2)
	for i in data.size():
		bytes.encode_s16(i * 2, int(clamp(data[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = int(RATE)
	w.stereo = false
	w.data = bytes
	return w


func set_layer(name: String, vol: float, fade: float = 1.5) -> void:
	if not layers.has(name):
		push_warning("unknown ambience layer " + name)
		return
	var l: Array = layers[name]
	if SONGS.has(name) and l[0] < 0.001 and vol > 0.0:
		_clocks[name] = [SONGS[name]["beat"], 0]  # start from the top
	l[1] = clamp(vol, 0.0, 1.0)
	l[2] = abs(l[1] - l[0]) / max(fade * RATE, 1.0)


func all_off(fade: float = 1.5) -> void:
	for k in layers.keys():
		set_layer(k, 0.0, fade)


func sfx(kind: String) -> void:
	var length: float = {"boom": 2.2, "burst": 1.4, "bell": 4.0, "hiss": 1.2, "tick": 0.05, "select": 0.6}.get(kind, 1.0)
	_oneshots.append([kind, 0.0, length])


## Footstep. material: snow, wood, stone, carpet
func step(material: String) -> void:
	_oneshots.append(["step_" + material, 0.0, 0.16, _rng.randf_range(0.8, 1.2)])


## A syllable of wordless speech: pitch in Hz, a vowel by index, breathiness.
func voice(pitch: float, vowel: int, breath: float) -> void:
	var p: AudioStreamPlayer = _vpool[_vnext]
	_vnext = (_vnext + 1) % _vpool.size()
	p.stream = _voices[vowel % _voices.size()]
	p.pitch_scale = pitch / VOICE_BASE * _rng.randf_range(0.95, 1.05)
	p.volume_db = linear_to_db(0.16 + 0.05 * breath)
	p.play()
	if breath > 0.5:
		_oneshots.append(["breath", 0.0, 0.1, breath])


# ------------------------------------------------------ note rendering
func _render(inst: String, freq: float) -> PackedFloat32Array:
	var dur: float = LEN[inst]
	var n := int(dur * RATE)
	var b := PackedFloat32Array()
	b.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(inst)
	match inst:
		"box":
			for i in n:
				var t := i / RATE
				var env: float = min(1.0, t * 300.0) * exp(-t * 2.4)
				b[i] = (sin(TAU * freq * t) + 0.3 * sin(TAU * freq * 2.003 * t) + 0.1 * sin(TAU * freq * 4.2 * t) * exp(-t * 6.0)) * env * 0.7
		"harp":
			# Karplus-Strong plucked string
			var period: int = max(2, int(RATE / freq))
			var d := PackedFloat32Array()
			d.resize(period)
			var lp := 0.0
			for i in period:
				lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.5
				d[i] = lp
			var idx := 0
			for i in n:
				var nxt := (idx + 1) % period
				var v := d[idx]
				d[idx] = (d[idx] + d[nxt]) * 0.4985
				idx = nxt
				b[i] = v * 1.4 * min(1.0, i / 30.0) * min(1.0, (n - i) / 3000.0)
		"flute":
			var breath := 0.0
			for i in n:
				var t := i / RATE
				var env: float = min(1.0, t / 0.09) * (1.0 if t < dur - 0.4 else max(0.0, (dur - t) / 0.4))
				var vib: float = 1.0 + 0.004 * sin(TAU * 5.2 * t) * min(1.0, t * 3.0)
				breath += (rng.randf_range(-1.0, 1.0) - breath) * 0.08
				b[i] = (sin(TAU * freq * vib * t) + 0.12 * sin(TAU * freq * 2.0 * vib * t) + breath * 0.35) * env * 0.7
		"bow":
			# one cycle of a soft sawtooth, then read it back with vibrato
			var tab := PackedFloat32Array()
			tab.resize(512)
			for j in 512:
				var x := j / 512.0
				var s := 0.0
				for k in range(1, 8):
					s += sin(TAU * x * k) / (k * 1.3)
				tab[j] = s * 0.6
			var ph := 0.0
			for i in n:
				var t := i / RATE
				var env: float = min(1.0, t / 0.6) * (1.0 if t < dur - 1.2 else max(0.0, (dur - t) / 1.2))
				ph = fmod(ph + freq * (1.0 + 0.003 * sin(TAU * 4.6 * t)) / RATE, 1.0)
				b[i] = tab[int(ph * 512.0)] * env * 0.7
	return b


func _render_voice(v: int) -> PackedFloat32Array:
	var vowels := [[730.0, 1090.0], [530.0, 1840.0], [400.0, 2000.0], [570.0, 840.0], [440.0, 1020.0]]
	var f: Array = vowels[v]
	var n := int(0.12 * RATE)
	var b := PackedFloat32Array()
	b.resize(n)
	for i in n:
		var t := i / RATE
		var env: float = min(1.0, t / 0.015) * pow(max(0.0, 1.0 - t / 0.12), 2.0)
		var s := 0.0
		for h in range(1, 12):
			var hf := VOICE_BASE * h
			var g: float = exp(-pow((hf - f[0]) / 160.0, 2.0)) + 0.6 * exp(-pow((hf - f[1]) / 260.0, 2.0)) + 0.2 / h
			s += sin(TAU * hf * t) * g
		b[i] = s * 0.32 * env
	return b


func _music_step(song: String) -> void:
	var sd: Dictionary = SONGS[song]
	var clk: Array = _clocks[song]
	var stp: int = clk[1]
	clk[1] = stp + 1
	for tr in sd["tracks"]:
		var div: int = tr[2]
		if stp % div != 0:
			continue
		var pat: Array = tr[1]
		var p = pat[(stp / div) % pat.size()]
		var notes: Array = p if p is Array else [p]
		for nn in notes:
			if nn <= -99:
				continue
			var player: AudioStreamPlayer = null
			for q in _pool:
				if not q.playing:
					player = q
					break
			if player == null:
				return
			var f: float = tr[3] * pow(2.0, nn / 12.0)
			player.stream = _samples[tr[0]]
			player.pitch_scale = f / BASE[tr[0]]
			player.set_meta("song", song)
			player.set_meta("amp", tr[4] * _rng.randf_range(0.9, 1.05))
			_note_volume(player)
			player.play()


func _note_volume(p: AudioStreamPlayer) -> void:
	var v: float = float(p.get_meta("amp")) * float(layers[p.get_meta("song")][0]) * 1.6
	p.volume_db = linear_to_db(max(v, 0.00001))


func _physics_process(delta: float) -> void:
	# the music clocks run on frames: a few ms of swing suits a music box
	for song in SONGS.keys():
		var l: Array = layers[song]
		if l[0] <= 0.0005 and l[1] <= 0.0005:
			continue
		var clk: Array = _clocks[song]
		clk[0] += delta
		if clk[0] >= SONGS[song]["beat"]:
			clk[0] -= SONGS[song]["beat"]
			_music_step(song)
	for p in _pool:
		if p.playing:
			_note_volume(p)


# ------------------------------------------------------------- mixing
func _process(_delta: float) -> void:
	if _pb == null:
		return
	var n := _pb.get_frames_available()
	if n <= 0:
		return
	var buf := PackedVector2Array()
	buf.resize(n)
	var dt := 1.0 / RATE
	var active := []
	for k in layers.keys():
		var l: Array = layers[k]
		if l[0] > 0.0005 or l[1] > 0.0005:
			active.append(k)
	for i in n:
		_t += dt
		var s := 0.0
		var wet := 0.0
		for k in active:
			var l: Array = layers[k]
			if l[0] < l[1]:
				l[0] = min(l[1], l[0] + l[2])
			elif l[0] > l[1]:
				l[0] = max(l[1], l[0] - l[2])
			var v: float = l[0]
			if v <= 0.0005:
				continue
			match k:
				"wind":
					if _rng.randf() < 0.00005:
						_gust_target = _rng.randf_range(0.2, 1.0)
					_gust += (_gust_target - _gust) * 0.00004
					var cut := 0.01 + _gust * 0.05 + 0.01 * sin(_t * 0.7)
					_w1 += (_rng.randf_range(-1.0, 1.0) - _w1) * cut
					_w2 += (_w1 - _w2) * cut
					s += _w2 * (2.2 + _gust * 3.0) * v
				"fire":
					_f1 += (_rng.randf_range(-1.0, 1.0) - _f1) * 0.02
					if _rng.randf() < 0.0012:
						_crackle = _rng.randf_range(0.4, 1.0)
					_crackle *= 0.985
					var cr := _rng.randf_range(-1.0, 1.0) * _crackle
					_crackle_lp += (cr - _crackle_lp) * 0.5
					s += (_f1 * 1.6 + _crackle_lp * 0.5) * v
				"drone":
					var sw := 0.6 + 0.4 * sin(_t * 0.15)
					_ph[0] = fmod(_ph[0] + 55.0 * dt, 1.0)
					_ph[1] = fmod(_ph[1] + 65.4 * dt, 1.0)
					_ph[2] = fmod(_ph[2] + 82.4 * dt * (1.0 + 0.002 * sin(_t * 0.3)), 1.0)
					s += (sin(TAU * _ph[0]) * 0.5 + sin(TAU * _ph[1]) * 0.3 * sw + sin(TAU * _ph[2]) * 0.25) * 0.35 * v
				"heart":
					var beat := fmod(_t * heart_bpm / 60.0, 1.0)
					var env := 0.0
					if beat < 0.08:
						env = sin(beat / 0.08 * PI)
					elif beat > 0.16 and beat < 0.24:
						env = sin((beat - 0.16) / 0.08 * PI) * 0.7
					_ph[3] = fmod(_ph[3] + 48.0 * dt, 1.0)
					s += sin(TAU * _ph[3]) * env * 0.9 * v
				"water":
					var lap := 0.5 + 0.5 * sin(_t * 1.3 + sin(_t * 0.4) * 2.0)
					_wa += (_rng.randf_range(-1.0, 1.0) - _wa) * 0.15
					_wb += (_wa - _wb) * 0.08
					s += (_wa - _wb) * lap * 0.8 * v
				"crowd":
					if _rng.randf() < 0.0004:
						_cam = _rng.randf_range(0.2, 1.0)
					_c1 += (_rng.randf_range(-1.0, 1.0) - _c1) * 0.09
					_c2 += (_c1 - _c2) * 0.05
					s += (_c1 - _c2) * (0.6 + 0.4 * sin(_t * 5.3) * _cam) * 1.2 * v
				"rumble":
					_r1 += (_rng.randf_range(-1.0, 1.0) - _r1) * 0.004
					s += _r1 * 6.0 * (0.7 + 0.3 * sin(_t * 0.5)) * v
				"choir":
					_ph[4] = fmod(_ph[4] + 659.3 * dt, 1.0)
					_ph[5] = fmod(_ph[5] + 987.8 * dt * (1.0 + 0.003 * sin(_t * 4.0)), 1.0)
					s += (sin(TAU * _ph[4]) * 0.12 + sin(TAU * _ph[5]) * 0.08) * (0.7 + 0.3 * sin(_t * 0.6)) * v
				"room":
					_rm += (_rng.randf_range(-1.0, 1.0) - _rm) * 0.003
					s += _rm * 4.0 * v
				"drip":
					_drip_next -= dt
					if _drip_next <= 0.0:
						_drip_next = _rng.randf_range(0.8, 3.5)
						_oneshots.append(["drip", 0.0, 0.18, _rng.randf_range(0.8, 1.3), v])
				_:
					pass  # music layers: played by the note pool, faded here
		var o := 0
		while o < _oneshots.size():
			var os: Array = _oneshots[o]
			os[1] += dt
			var age: float = os[1]
			var e: float = max(0.0, 1.0 - age / os[2])
			match os[0]:
				"boom":
					s += (sin(TAU * 38.0 * age * (1.0 - age * 0.15)) * 1.2 + _rng.randf_range(-0.4, 0.4) * e) * e * e
				"burst":
					var sw2: float = min(1.0, age * 6.0)
					_r1 += (_rng.randf_range(-1.0, 1.0) - _r1) * 0.06
					s += _rng.randf_range(-0.5, 0.5) * sw2 * e * 0.8 + _r1 * e
				"bell":
					s += (sin(TAU * 110.0 * age) * 0.4 + sin(TAU * 277.0 * age) * 0.15 + sin(TAU * 440.5 * age) * 0.06) * e * e * e
				"hiss":
					s += _rng.randf_range(-0.3, 0.3) * e * e
				"tick":
					s += sin(TAU * 1500.0 * age) * e * e * 0.12
				"select":
					s += (sin(TAU * 587.3 * age) * 0.6 + sin(TAU * 880.0 * age) * 0.3 * min(1.0, age * 8.0)) * e * e * e * 0.25
				"step_snow":
					# a crunch: a dense cluster of tiny clicks, fading
					var cr2: float = _rng.randf_range(-1.0, 1.0) if _rng.randf() < 0.35 else 0.0
					s += cr2 * e * e * 0.22 * os[3]
				"step_wood":
					s += (sin(TAU * 95.0 * os[3] * age) * 0.5 * exp(-age * 40.0) + _rng.randf_range(-0.2, 0.2) * exp(-age * 90.0)) * 0.55
				"step_stone":
					s += (_rng.randf_range(-0.4, 0.4) * exp(-age * 120.0) + sin(TAU * 180.0 * os[3] * age) * 0.2 * exp(-age * 50.0)) * 0.45
				"step_carpet":
					s += sin(TAU * 70.0 * age) * exp(-age * 35.0) * 0.25
				"drip":
					var f: float = (1400.0 - age * 3000.0) * os[3]
					wet += sin(TAU * f * age) * exp(-age * 30.0) * 0.25 * os[4]
				"breath":
					s += _rng.randf_range(-0.05, 0.05) * e * os[3]
			if age >= os[2]:
				_oneshots.remove_at(o)
			else:
				o += 1
		# drips get a long echo, like a cave with nobody in it
		var ec: float = _echo[_echo_i]
		_echo[_echo_i] = wet + ec * 0.42
		_echo_i = (_echo_i + 1) % _echo.size()
		s += wet + ec * 0.5
		s = clamp(s * 0.5, -1.0, 1.0)
		buf[i] = Vector2(s, s)
	_pb.push_buffer(buf)
