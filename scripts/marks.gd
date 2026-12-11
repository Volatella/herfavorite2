extends Node2D
## Her ink. Branching, curling lines that spiral out from over the heart,
## revealed pixel by pixel, that drink and glow.

var points: Array[Vector2i] = []
var progress := 0.0      # 0..1 of points revealed
var glow := 0.0          # 0 = black ink, 1 = blazing
var center := Vector2(176, 98)
var _t := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_generate()


func _generate() -> void:
	_rng.seed = 1031
	var seen := {}
	# breadth-first growth so the reveal spreads outward like frost
	var walkers: Array = []
	for i in 7:
		var a := TAU * i / 7.0 + _rng.randf_range(-0.2, 0.2)
		walkers.append({"p": center, "a": a, "curl": _rng.randf_range(0.03, 0.08) * (1 if i % 2 else -1), "life": _rng.randi_range(70, 130)})
	var guard := 0
	while not walkers.is_empty() and guard < 9000:
		guard += 1
		var next: Array = []
		for w in walkers:
			w["a"] += w["curl"]
			w["curl"] += _rng.randf_range(-0.006, 0.006)
			w["p"] += Vector2(cos(w["a"]), sin(w["a"]))
			w["life"] -= 1
			var q := Vector2i(int(round(w["p"].x)), int(round(w["p"].y)))
			if not seen.has(q):
				seen[q] = true
				points.append(q)
			if w["life"] > 0 and q.x > 92 and q.x < 236 and q.y > 44 and q.y < 176:
				next.append(w)
				if _rng.randf() < 0.025 and next.size() < 40:
					next.append({"p": w["p"], "a": w["a"] + _rng.randf_range(0.8, 1.6) * (1 if _rng.randf() < 0.5 else -1),
						"curl": -w["curl"] * 1.4, "life": int(w["life"] * 0.6)})
		walkers = next


func _process(delta: float) -> void:
	_t += delta
	if visible:
		queue_redraw()


func _draw() -> void:
	var n := int(points.size() * clamp(progress, 0.0, 1.0))
	var ink := Color("0d0608")
	var hot := Color("ff3a1a")
	var white := Color("ffd59a")
	for i in n:
		var p := points[i]
		var pulse := 0.5 + 0.5 * sin(_t * 2.2 - Vector2(p).distance_to(center) * 0.08)
		var c := ink.lerp(hot, clamp(glow * (0.6 + 0.4 * pulse), 0.0, 1.0))
		if glow > 0.9 and pulse > 0.93:
			c = hot.lerp(white, (pulse - 0.93) * 10.0)
		# the newest few pixels are wet and still burning
		if i > n - 12 and progress < 1.0:
			c = Color("ff6a2a")
		# at the edge of sight they crawl
		var off := Vector2.ZERO
		if _rng.randf() < 0.004:
			off = Vector2(_rng.randi_range(-1, 1), _rng.randi_range(-1, 1))
		draw_rect(Rect2(Vector2(p) + off, Vector2.ONE), c)
