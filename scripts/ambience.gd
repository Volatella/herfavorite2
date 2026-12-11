extends AudioStreamPlayer
## Procedural ambience. No audio files: every sound is synthesised here,
## layer by layer, into an AudioStreamGenerator.
##
## Layers (set with set_layer(name, volume, fade_seconds)):
##   wind    howling filtered noise with gusts
##   fire    low roar plus random crackles
##   drone   a slow, dark minor pad
##   heart   a heartbeat
##   water   lapping bathwater
##   crowd   tavern murmur
##   rumble  distant siege / collapse
##   choir   cold, high, glassy tone (the binding)
##   theme   a slow music-box lullaby in D minor, with echo
## One-shots: sfx("boom"), sfx("burst"), sfx("bell"), sfx("hiss"),
##            sfx("tick"), sfx("select")

const RATE := 22050.0

var layers := {
	"wind": [0.0, 0.0, 0.0], "fire": [0.0, 0.0, 0.0], "drone": [0.0, 0.0, 0.0],
	"heart": [0.0, 0.0, 0.0], "water": [0.0, 0.0, 0.0], "crowd": [0.0, 0.0, 0.0],
	"rumble": [0.0, 0.0, 0.0], "choir": [0.0, 0.0, 0.0], "theme": [0.0, 0.0, 0.0],
}  # name -> [current, target, step_per_sample]
var heart_bpm := 62.0

var _pb: AudioStreamGeneratorPlayback
var _t := 0.0
var _rng := RandomNumberGenerator.new()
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
var _ph := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _oneshots: Array = []  # [kind, age, length]
# music box: melody as semitones above D4 (-99 = rest), one step per beat
const MELODY := [7, 12, 10, 7, 8, 7, 5, 3, 2, 3, 5, 7, 0, -99, -99, -99,
	7, 12, 10, 7, 8, 7, 5, 8, 7, 5, 3, 2, 0, -99, -99, -99,
	3, 5, 7, 8, 7, 5, 3, 2, 3, 2, 0, -2, 0, -99, -99, -99]
const BASS := [-12, -16, -14, -17, -12, -16, -17, -12, -9, -12, -14, -12]
const BEAT := 0.62
var _notes: Array = []  # [freq, age, amp]
var _beat_t := 0.0
var _step := 0
var _echo := PackedFloat32Array()
var _echo_i := 0
var master := 1.0


func _ready() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = RATE
	gen.buffer_length = 0.2
	stream = gen
	_echo.resize(int(RATE * 0.41))
	volume_db = -4.0
	play()
	_pb = get_stream_playback()


func set_layer(name: String, vol: float, fade: float = 1.5) -> void:
	if not layers.has(name):
		push_warning("unknown ambience layer " + name)
		return
	var l: Array = layers[name]
	l[1] = clamp(vol, 0.0, 1.0)
	l[2] = abs(l[1] - l[0]) / max(fade * RATE, 1.0)


func all_off(fade: float = 1.5) -> void:
	for k in layers.keys():
		set_layer(k, 0.0, fade)


func sfx(kind: String) -> void:
	var length: float = {"boom": 2.2, "burst": 1.4, "bell": 4.0, "hiss": 1.2, "tick": 0.05, "select": 0.6}.get(kind, 1.0)
	_oneshots.append([kind, 0.0, length])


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
				"theme":
					_beat_t += dt
					if _beat_t >= BEAT:
						_beat_t -= BEAT
						var note: int = MELODY[_step % MELODY.size()]
						if note > -99:
							_notes.append([293.66 * pow(2.0, note / 12.0), 0.0, 0.22 + _rng.randf() * 0.05])
						if _step % 4 == 0:
							var b: int = BASS[(_step / 4) % BASS.size()]
							_notes.append([293.66 * pow(2.0, b / 12.0), 0.0, 0.16])
						_step += 1
					var m := 0.0
					var ni := 0
					while ni < _notes.size():
						var nt: Array = _notes[ni]
						nt[1] += dt
						var age2: float = nt[1]
						var f: float = nt[0]
						var env2: float = min(1.0, age2 * 300.0) * exp(-age2 * 2.4)
						m += (sin(TAU * f * age2) + 0.3 * sin(TAU * f * 2.003 * age2) + 0.1 * sin(TAU * f * 4.2 * age2) * exp(-age2 * 6.0)) * env2 * nt[2]
						if age2 > 2.6:
							_notes.remove_at(ni)
						else:
							ni += 1
					wet += m * v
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
			if age >= os[2]:
				_oneshots.remove_at(o)
			else:
				o += 1
		# the theme gets a long echo, like a music box in an empty room
		var ec: float = _echo[_echo_i]
		_echo[_echo_i] = wet + ec * 0.42
		_echo_i = (_echo_i + 1) % _echo.size()
		s += wet + ec * 0.5
		s = clamp(s * 0.5 * master, -1.0, 1.0)
		buf[i] = Vector2(s, s)
	_pb.push_buffer(buf)
