extends Node
## HER FAVORITE: the story engine.
## Builds the whole scene tree in code, then plays story/her_favorite.story.

const VW := 320.0
const VH := 180.0
const STORY_PATH := "res://story/her_favorite.story"
const SAVE_PATH := "user://progress.cfg"
const CPS := 42.0  # typewriter characters per second

const NAME_COLORS := {
	"Vola": Color("ff5a4a"), "Tobin": Color("e8c89a"), "Holt": Color("a8c09a"),
	"Aldric": Color("9ab8d8"), "King": Color("b8a8d8"),
}
const PORTRAIT_KEYS := {
	"Vola": "vola", "Tobin": "tobin", "Holt": "holt", "Aldric": "aldric", "King": "king",
	"Innkeeper": "innkeeper", "Bett": "bett", "Pell": "pell", "Steward": "steward",
	"Old man": "favorite",
}

var font: Font
var title_font: Font
var cmds: Array = []
var chapters: Array = []
var pc := 0
var mode := "boot"
var run_id := 0
var portrait_defaults := {}
var unlocked := 1

# world
var world: Node2D
var bg_root: Node2D
var actors_root: Node2D
var glow_root: Node2D
var fire_root: Node2D
var cam: Camera2D
var tint: CanvasModulate
var actors := {}
var glows := {}
var shake_time := 0.0
var shake_amt := 0.0
var cam_base := Vector2(VW / 2, VH / 2)
var _t := 0.0

# layers
var weather: CanvasLayer
var fx_nodes := {}
var overlay: CanvasLayer
var vignette: TextureRect
var flash_rect: ColorRect
var fade_rect: ColorRect
var marks: Node2D
var big_label: RichTextLabel
var counter_label: Label
var whisper_root: Control

# ui
var ui: CanvasLayer
var box: Panel
var name_tab: Panel
var name_label: Label
var text_label: RichTextLabel
var portrait: TextureRect
var indicator: Label
var choice_box: VBoxContainer
var prompt_label: Label
var meter_bg: ColorRect
var meter_fill: ColorRect
var hint_label: Label
var menu_root: Control

var amb: Node

# input state
var typing := false
var waiting := false
var adv_flag := false
var interact_flag := false
var any_key_flag := false
var say_token := 0
var choice_result := -1
var breathing := false
var breath_count := 0
# --auto: plays itself (for recording/testing).  --chapter=N  --shots=DIR
var auto := false
var shot_dir := ""
var shot_every := 2.0
var _shot_t := 0.0
var _shot_n := 0


func _ready() -> void:
	randomize()
	_setup_input()
	font = load("res://assets/fonts/VT323-Regular.ttf")
	title_font = load("res://assets/fonts/Jacquard12-Regular.ttf")
	_build_world()
	_build_overlay()
	_build_ui()
	amb = preload("res://scripts/ambience.gd").new()
	add_child(amb)
	var parsed := StoryParser.parse(FileAccess.get_file_as_string(STORY_PATH))
	cmds = parsed["cmds"]
	chapters = parsed["chapters"]
	_load_progress()
	var uargs := OS.get_cmdline_user_args()
	if uargs.has("--smoke"):
		_smoke_test()
		return
	var start_chapter := -1
	var title_only := false
	for ua in uargs:
		if ua == "--auto":
			auto = true
		elif ua.begins_with("--shots="):
			shot_dir = ua.substr(8)
		elif ua.begins_with("--every="):
			shot_every = float(ua.substr(8))
		elif ua.begins_with("--chapter="):
			auto = true
			start_chapter = int(ua.substr(10))
		elif ua == "--title":
			title_only = true
	if start_chapter >= 0:
		_start_at(chapters[start_chapter]["index"] if start_chapter < chapters.size() else 0)
		return
	if title_only:
		_show_title()
		return
	_show_warning()


# ------------------------------------------------------------------ input
func _setup_input() -> void:
	_bind("advance", [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_E, KEY_Z], true)
	_bind("interact", [KEY_E, KEY_SPACE, KEY_ENTER, KEY_Z], true)
	_bind("walk_left", [KEY_A, KEY_LEFT], false)
	_bind("walk_right", [KEY_D, KEY_RIGHT], false)
	_bind("skip", [KEY_CTRL], false)
	_bind("menu", [KEY_ESCAPE], false)


func _bind(action: String, keys: Array, mouse: bool) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var e := InputEventKey.new()
		e.physical_keycode = k
		InputMap.action_add_event(action, e)
	if mouse:
		var m := InputEventMouseButton.new()
		m.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event(action, m)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and (event is InputEventKey or event is InputEventMouseButton):
		any_key_flag = true
	if event.is_action_pressed("menu") and mode != "title" and mode != "boot":
		_to_title()
		return
	if mode == "choice" or mode == "title":
		return
	if event.is_action_pressed("interact"):
		interact_flag = true
	if event.is_action_pressed("advance"):
		if typing:
			typing = false
		elif waiting:
			adv_flag = true


# ------------------------------------------------------------- build tree
func _build_world() -> void:
	world = Node2D.new()
	add_child(world)
	tint = CanvasModulate.new()
	world.add_child(tint)
	bg_root = Node2D.new()
	world.add_child(bg_root)
	fire_root = Node2D.new()
	fire_root.z_index = 1
	world.add_child(fire_root)
	actors_root = Node2D.new()
	actors_root.z_index = 2
	world.add_child(actors_root)
	glow_root = Node2D.new()
	glow_root.z_index = 3
	world.add_child(glow_root)
	cam = Camera2D.new()
	cam.position = cam_base
	world.add_child(cam)
	cam.make_current()
	weather = CanvasLayer.new()
	weather.layer = 2
	add_child(weather)


func _build_overlay() -> void:
	overlay = CanvasLayer.new()
	overlay.layer = 5
	add_child(overlay)
	marks = preload("res://scripts/marks.gd").new()
	marks.visible = false
	overlay.add_child(marks)
	vignette = TextureRect.new()
	vignette.texture = load("res://assets/fx/vignette.png")
	vignette.modulate = Color(0, 0, 0, 0.6)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(vignette)
	whisper_root = Control.new()
	whisper_root.size = Vector2(VW, VH)
	whisper_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(whisper_root)
	flash_rect = _rect(Color(1, 1, 1, 0))
	overlay.add_child(flash_rect)
	fade_rect = _rect(Color(0, 0, 0, 1))
	overlay.add_child(fade_rect)
	big_label = RichTextLabel.new()
	big_label.bbcode_enabled = true
	big_label.scroll_active = false
	big_label.add_theme_font_override("normal_font", title_font)
	big_label.add_theme_font_size_override("normal_font_size", 24)
	big_label.add_theme_color_override("default_color", Color("e8dcd8"))
	big_label.add_theme_color_override("font_shadow_color", Color("5a0a0e"))
	big_label.add_theme_constant_override("shadow_offset_x", 1)
	big_label.add_theme_constant_override("shadow_offset_y", 1)
	big_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	big_label.position = Vector2(20, 62)
	big_label.size = Vector2(VW - 40, 70)
	big_label.modulate.a = 0
	overlay.add_child(big_label)
	counter_label = _label(10, Color("ff5a4a"))
	counter_label.position = Vector2(VW - 60, 164)
	counter_label.size = Vector2(54, 12)
	counter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	counter_label.modulate.a = 0
	overlay.add_child(counter_label)


func _rect(c: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = c
	r.size = Vector2(VW, VH)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _label(sz: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _panel_style(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_content_margin_all(3)
	return s


func _build_ui() -> void:
	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	box = Panel.new()
	box.position = Vector2(4, 4)
	box.size = Vector2(VW - 8, 50)
	box.add_theme_stylebox_override("panel", _panel_style(Color(0.03, 0.02, 0.03, 0.86), Color("5a1a1c")))
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.visible = false
	ui.add_child(box)
	portrait = TextureRect.new()
	portrait.position = Vector2(1, 1)
	portrait.size = Vector2(48, 48)
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	box.add_child(portrait)
	text_label = RichTextLabel.new()
	text_label.bbcode_enabled = true
	text_label.scroll_active = false
	text_label.add_theme_font_override("normal_font", font)
	text_label.add_theme_font_override("italics_font", font)
	text_label.add_theme_font_size_override("normal_font_size", 10)
	text_label.add_theme_font_size_override("italics_font_size", 10)
	text_label.add_theme_constant_override("line_separation", -1)
	text_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	text_label.add_theme_constant_override("shadow_offset_x", 1)
	text_label.add_theme_constant_override("shadow_offset_y", 1)
	text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(text_label)
	indicator = _label(10, Color("ff5a4a"))
	indicator.text = "v"
	indicator.position = Vector2(VW - 18, 38)
	indicator.visible = false
	box.add_child(indicator)
	name_tab = Panel.new()
	name_tab.position = Vector2(54, 52)
	name_tab.size = Vector2(60, 12)
	name_tab.add_theme_stylebox_override("panel", _panel_style(Color(0.05, 0.02, 0.03, 0.95), Color("5a1a1c")))
	name_tab.visible = false
	ui.add_child(name_tab)
	name_label = _label(10, Color.WHITE)
	name_label.position = Vector2(4, -1)
	name_tab.add_child(name_label)
	choice_box = VBoxContainer.new()
	choice_box.position = Vector2(60, 62)
	choice_box.size = Vector2(200, 80)
	choice_box.add_theme_constant_override("separation", 3)
	choice_box.alignment = BoxContainer.ALIGNMENT_CENTER
	ui.add_child(choice_box)
	prompt_label = _label(10, Color("ffd59a"))
	prompt_label.position = Vector2(0, 104)
	prompt_label.size = Vector2(VW, 12)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.visible = false
	ui.add_child(prompt_label)
	meter_bg = ColorRect.new()
	meter_bg.color = Color(0, 0, 0, 0.7)
	meter_bg.position = Vector2(110, 118)
	meter_bg.size = Vector2(100, 4)
	meter_bg.visible = false
	ui.add_child(meter_bg)
	meter_fill = ColorRect.new()
	meter_fill.color = Color("ff5a2a")
	meter_fill.size = Vector2(0, 4)
	meter_bg.add_child(meter_fill)
	hint_label = _label(10, Color(1, 1, 1, 0.55))
	hint_label.position = Vector2(6, 166)
	hint_label.visible = false
	ui.add_child(hint_label)


# ------------------------------------------------------------- per frame
func _process(delta: float) -> void:
	_t += delta
	if shot_dir != "":
		_shot_t += delta
		if _shot_t >= shot_every:
			_shot_t = 0.0
			_shot_n += 1
			get_viewport().get_texture().get_image().save_png("%s/shot_%03d.png" % [shot_dir, _shot_n])
	if shake_time > 0.0:
		shake_time -= delta
		cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_amt * clamp(shake_time * 3.0, 0.0, 1.0)
	else:
		cam.offset = Vector2.ZERO
	for g in glows.values():
		if g.has_meta("flicker"):
			var base: float = g.get_meta("alpha")
			var f: float = 0.82 + 0.1 * sin(_t * 9.0 + g.position.x) + 0.08 * randf()
			g.modulate.a = base * f
			var sc: float = g.get_meta("scale")
			g.scale = Vector2.ONE * sc * (0.97 + 0.03 * sin(_t * 7.0 + g.position.y))
	if indicator.visible:
		indicator.modulate.a = 0.5 + 0.5 * sin(_t * 6.0)
	if prompt_label.visible:
		prompt_label.modulate.a = 0.6 + 0.4 * sin(_t * 4.0)


# ------------------------------------------------------------ boot/menus
func _show_warning() -> void:
	mode = "boot"
	_set_bg("black", 0.0)
	fade_rect.color.a = 0.0
	var l := _label(10, Color("c8b8b0"))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(30, 46)
	l.size = Vector2(VW - 60, 100)
	l.text = "HER FAVORITE is a dark romance.\n\nIt contains blood, violence, death, and a love built on obsession, possession and control. Intimate scenes are implied, never shown.\n\n[ press any key ]"
	l.modulate.a = 0
	ui.add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 1.5)
	any_key_flag = false
	while not any_key_flag:
		await get_tree().process_frame
	var tw2 := create_tween()
	tw2.tween_property(l, "modulate:a", 0.0, 0.8)
	await tw2.finished
	l.queue_free()
	_show_title()


func _show_title() -> void:
	mode = "title"
	run_id += 1
	_hide_box()
	_clear_stage()
	_clear_fx()
	marks.visible = false
	counter_label.modulate.a = 0
	breathing = false
	big_label.modulate.a = 0
	tint.color = Color(0.85, 0.85, 0.95)
	amb.all_off(0.5)
	amb.set_layer("wind", 0.6, 2.0)
	amb.set_layer("drone", 0.25, 3.0)
	_set_layers([["storm_far", 0.0], ["storm_near", 0.0]])
	cam.position = cam_base
	_set_fx("snow", 1.2)
	var a := _make_actor("title_vola", "vola_coat", 238, 150)
	a.flip_h = true
	a.frame = 0
	var g := _make_glow("title_eye", 233, 132, Color("ff2a2a"), 0.25, 0.5, true)
	g.z_index = 4
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 0.0, 2.0)
	if menu_root:
		menu_root.queue_free()
	menu_root = Control.new()
	menu_root.size = Vector2(VW, VH)
	ui.add_child(menu_root)
	var title := Label.new()
	title.add_theme_font_override("font", title_font)
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color("e8dcd8"))
	title.add_theme_color_override("font_shadow_color", Color("5a0a0e"))
	title.add_theme_constant_override("shadow_offset_x", 1)
	title.add_theme_constant_override("shadow_offset_y", 2)
	title.text = "Her Favorite"
	title.position = Vector2(18, 22)
	menu_root.add_child(title)
	var sub := _label(10, Color("ff5a4a"))
	sub.text = "a dark romance"
	sub.position = Vector2(22, 60)
	menu_root.add_child(sub)
	var vb := VBoxContainer.new()
	vb.position = Vector2(22, 84)
	vb.add_theme_constant_override("separation", 1)
	menu_root.add_child(vb)
	var begin := _menu_button("Begin")
	begin.pressed.connect(func(): _start_at(0))
	vb.add_child(begin)
	if unlocked > 1:
		var cont := _menu_button("Chapters")
		cont.pressed.connect(_show_chapters)
		vb.add_child(cont)
	var quit := _menu_button("Leave")
	quit.pressed.connect(func(): get_tree().quit())
	vb.add_child(quit)
	var help := _label(10, Color(1, 1, 1, 0.35))
	help.text = "space / click: continue    A D: walk    E: act    ctrl: hurry    esc: title"
	help.position = Vector2(8, 166)
	menu_root.add_child(help)
	begin.grab_focus()


func _menu_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", font)
	b.add_theme_font_size_override("font_size", 10)
	b.add_theme_color_override("font_color", Color("b8aca8"))
	b.add_theme_color_override("font_hover_color", Color("ff5a4a"))
	b.add_theme_color_override("font_focus_color", Color("ff5a4a"))
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.4, 0.4, 0.7))
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, empty)
	b.custom_minimum_size = Vector2(80, 11)
	return b


func _show_chapters() -> void:
	for c in menu_root.get_children():
		c.queue_free()
	var vb := VBoxContainer.new()
	vb.position = Vector2(22, 12)
	vb.add_theme_constant_override("separation", -1)
	menu_root.add_child(vb)
	var first: Button = null
	for i in chapters.size():
		var ch: Dictionary = chapters[i]
		var b := _menu_button(ch["num"] + (": " + ch["title"] if ch["title"] != "" else ""))
		b.custom_minimum_size = Vector2(200, 9)
		if i >= unlocked:
			b.disabled = true
			b.text = "- - -"
			b.focus_mode = Control.FOCUS_NONE
		else:
			var idx: int = ch["index"]
			b.pressed.connect(func(): _start_at(idx))
			if first == null:
				first = b
		vb.add_child(b)
	var back := _menu_button("Back")
	back.pressed.connect(_show_title)
	vb.add_child(back)
	if first:
		first.grab_focus()


func _start_at(index: int) -> void:
	if menu_root:
		menu_root.queue_free()
		menu_root = null
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 1.0, 1.0)
	await tw.finished
	_clear_stage()
	_clear_fx()
	amb.all_off(0.8)
	tint.color = Color.WHITE
	pc = index
	mode = "play"
	run_id += 1
	_run(run_id)


func _to_title() -> void:
	run_id += 1
	typing = false
	waiting = false
	for c in choice_box.get_children():
		c.queue_free()
	prompt_label.visible = false
	meter_bg.visible = false
	hint_label.visible = false
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 1.0, 0.6)
	await tw.finished
	_show_title()


func _load_progress() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) == OK:
		unlocked = int(cf.get_value("progress", "unlocked", 1))


func _save_progress(ch_index: int) -> void:
	if ch_index + 1 > unlocked:
		unlocked = ch_index + 1
		var cf := ConfigFile.new()
		cf.set_value("progress", "unlocked", unlocked)
		cf.save(SAVE_PATH)


# --------------------------------------------------------------- runner
func _run(my_id: int) -> void:
	while pc < cmds.size() and my_id == run_id:
		var c: Dictionary = cmds[pc]
		pc += 1
		await _exec(c, my_id)
	if my_id == run_id and mode == "play":
		_show_title()


func _alive(my_id: int) -> bool:
	return my_id == run_id


func _exec(c: Dictionary, my_id: int) -> void:
	var a: Array = c.get("args", []).duplicate()
	var kv: Dictionary = c.get("kv", {}).duplicate()
	for flag in ["keep", "glide", "flicker", "noface", "wait"]:
		if a.has(flag):
			kv[flag] = true
			if c["t"] != "marks":
				a.erase(flag)
	match c["t"]:
		"say":
			await _say(c, true, my_id)
		"goto":
			pc = c["target"]
		"chapter":
			await _chapter(c, my_id)
		"bg":
			_hide_box()
			if not kv.has("keep"):
				_clear_stage()
			var fade := float(kv.get("fade", "0.8"))
			if a.size() > 1:
				var layers := []
				for i in a.size():
					layers.append([a[i], 0.0])
				_set_layers(layers)
			else:
				await _set_bg(a[0], fade)
			if kv.has("cam"):
				cam.position = Vector2(float(kv["cam"]), VH / 2)
		"show":
			var x := float(a[2]) if a.size() > 2 else 160.0
			var y := float(a[3]) if a.size() > 3 else 160.0
			var act := _make_actor(a[0], a[1], x, y)
			act.flip_h = a.has("left")
			if kv.has("z"):
				act.z_index = int(kv["z"])
			if kv.has("frame"):
				act.frame = int(kv["frame"])
			var fd := float(kv.get("fade", "0.5"))
			if fd > 0:
				act.modulate.a = 0
				create_tween().tween_property(act, "modulate:a", 1.0, fd)
		"hide":
			if actors.has(a[0]):
				var node: Sprite2D = actors[a[0]]
				actors.erase(a[0])
				var fd2 := float(kv.get("fade", "0.5"))
				var tw := create_tween()
				tw.tween_property(node, "modulate:a", 0.0, max(fd2, 0.01))
				tw.tween_callback(node.queue_free)
		"sprite":
			if actors.has(a[0]):
				_set_actor_tex(actors[a[0]], a[1])
		"face":
			if actors.has(a[0]):
				actors[a[0]].flip_h = a[1] == "left"
		"move":
			await _move(a[0], float(a[1]), float(a[2]) if a.size() > 2 else 1.0, kv, my_id)
		"glow":
			_make_glow(a[0], float(a[1]), float(a[2]), Color(a[3]), float(a[4]), float(kv.get("a", "0.5")), kv.has("flicker"))
		"unglow":
			if glows.has(a[0]):
				var gnode: Sprite2D = glows[a[0]]
				glows.erase(a[0])
				var tw3 := create_tween()
				tw3.tween_property(gnode, "modulate:a", 0.0, float(kv.get("fade", "0.6")))
				tw3.tween_callback(gnode.queue_free)
		"fire":
			_make_fire(a[0], float(a[1]), float(a[2]), float(a[3]) if a.size() > 3 else 1.0)
		"unfire":
			_unfire(a[0] if a.size() > 0 else "")
		"fx":
			if a[0] == "none":
				_clear_fx()
			else:
				_set_fx(a[0], float(a[1]) if a.size() > 1 else 1.0)
		"amb":
			if a[0] == "off":
				amb.all_off(float(a[1]) if a.size() > 1 else 1.5)
			else:
				amb.set_layer(a[0], float(a[1]), float(a[2]) if a.size() > 2 else 1.5)
		"bpm":
			amb.heart_bpm = float(a[0])
		"sfx":
			amb.sfx(a[0])
		"tint":
			var tw4 := create_tween()
			tw4.tween_property(tint, "color", Color(a[0]), float(a[1]) if a.size() > 1 else 0.8)
		"vignette":
			create_tween().tween_property(vignette, "modulate:a", float(a[0]), float(a[1]) if a.size() > 1 else 0.8)
		"shake":
			shake_amt = float(a[0])
			shake_time = float(a[1]) if a.size() > 1 else 0.5
		"flash":
			flash_rect.color = Color(a[0])
			flash_rect.color.a = float(kv.get("a", "0.85"))
			create_tween().tween_property(flash_rect, "color:a", 0.0, float(a[1]) if a.size() > 1 else 0.4)
		"fade":
			_hide_box()
			var target := 1.0 if a[0] == "out" else 0.0
			if a.size() > 2:
				fade_rect.color = Color(a[2], fade_rect.color.a)
			var tw5 := create_tween()
			tw5.tween_property(fade_rect, "color:a", target, float(a[1]) if a.size() > 1 else 1.0)
			await tw5.finished
		"wait":
			await _sleep(float(a[0]), my_id)
		"title":
			await _big(c["rest"], float(kv.get("hold", "0")), my_id)
		"whisper":
			_whisper(c["rest"])
		"choice":
			await _choice(c, my_id)
		"prompt":
			await _prompt(c["rest"], my_id)
		"mash":
			await _mash(int(a[0]), " ".join(a.slice(1)), false, my_id)
		"resist":
			await _mash(0, c["rest"], true, my_id)
		"still":
			await _still(float(a[0]), " ".join(a.slice(1)), my_id)
		"walk":
			await _walk(c, my_id)
		"marks":
			await _marks(a, my_id)
		"breaths":
			if a[0] == "off":
				breathing = false
				create_tween().tween_property(counter_label, "modulate:a", 0.0, 1.0)
			else:
				_breaths(int(a[0]), my_id)
		"portrait":
			portrait_defaults[a[0]] = a[1]
		"hidebox":
			_hide_box()
		"credits":
			await _credits(my_id)
		_:
			push_warning("unknown command @" + str(c["t"]))


# ----------------------------------------------------------------- text
func _format(c: Dictionary) -> String:
	var t: String = c["text"]
	match c["kind"]:
		"thought":
			return "[color=#ff8a7a][i]" + t + "[/i][/color]"
		"narr":
			return "[color=#d8ccc4]" + t + "[/color]"
		_:
			return "[color=#f2ece8]" + t + "[/color]"


func _say(c: Dictionary, blocking: bool, my_id: int) -> void:
	say_token += 1
	var tok := say_token
	var who: String = c["who"]
	var mood: String = c["mood"]
	box.visible = true
	box.modulate.a = 1.0
	var pkey := ""
	if who != "":
		pkey = portrait_defaults.get(who, PORTRAIT_KEYS.get(who, ""))
		if mood != "":
			pkey = pkey.split("_")[0] + "_" + mood if pkey != "" else ""
	var tex: Texture2D = null
	if pkey != "" and ResourceLoader.exists("res://assets/portraits/%s.png" % pkey):
		tex = load("res://assets/portraits/%s.png" % pkey)
	elif who != "" and PORTRAIT_KEYS.has(who):
		var fallback: String = portrait_defaults.get(who, PORTRAIT_KEYS[who])
		if ResourceLoader.exists("res://assets/portraits/%s.png" % fallback):
			tex = load("res://assets/portraits/%s.png" % fallback)
	portrait.texture = tex
	portrait.visible = tex != null
	var x0 := 54.0 if tex else 8.0
	text_label.position = Vector2(x0, 2)
	text_label.size = Vector2(box.size.x - x0 - 10, 46)
	if who != "":
		name_tab.visible = true
		name_label.text = who
		name_label.add_theme_color_override("font_color", NAME_COLORS.get(who, Color("c8c0b8")))
		name_tab.position.x = 4 + x0 - 2
		name_tab.size.x = font.get_string_size(who, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 10
	else:
		name_tab.visible = false
	text_label.text = _format(c)
	text_label.visible_characters = 0
	indicator.visible = false
	var total := text_label.get_total_character_count()
	typing = true
	var shown := 0.0
	while typing and shown < total and tok == say_token and _alive(my_id):
		await get_tree().process_frame
		var speed := CPS * (6.0 if Input.is_action_pressed("skip") else 1.0)
		var ch_before := int(shown)
		shown += get_process_delta_time() * speed
		# linger on punctuation
		var plain := text_label.get_parsed_text()
		if ch_before < plain.length() and ".,;:!?—".contains(plain[ch_before]) and not Input.is_action_pressed("skip"):
			shown -= get_process_delta_time() * speed * 0.6
		text_label.visible_characters = int(shown)
	if tok != say_token:
		return
	typing = false
	text_label.visible_characters = -1
	if not blocking:
		return
	await _wait_advance(my_id)


func _wait_advance(my_id: int) -> void:
	indicator.visible = true
	waiting = true
	adv_flag = false
	var held := 0.0
	var auto_t := 0.0
	while not adv_flag and _alive(my_id):
		await get_tree().process_frame
		auto_t += get_process_delta_time()
		if auto and auto_t > 1.6:
			break
		if Input.is_action_pressed("skip"):
			held += get_process_delta_time()
			if held > 0.08:
				break
	waiting = false
	indicator.visible = false


func _hide_box() -> void:
	box.visible = false
	name_tab.visible = false
	indicator.visible = false


func _sleep(sec: float, my_id: int) -> void:
	var t := 0.0
	while t < sec and _alive(my_id):
		await get_tree().process_frame
		t += get_process_delta_time() * (5.0 if Input.is_action_pressed("skip") else 1.0)


func _big(text: String, hold: float, my_id: int) -> void:
	_hide_box()
	big_label.text = "[center]" + text + "[/center]"
	var tw := create_tween()
	tw.tween_property(big_label, "modulate:a", 1.0, 1.2)
	await tw.finished
	if hold > 0:
		await _sleep(hold, my_id)
	else:
		await _wait_advance(my_id)
	var tw2 := create_tween()
	tw2.tween_property(big_label, "modulate:a", 0.0, 1.0)
	await tw2.finished


func _whisper(text: String) -> void:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.add_theme_font_override("normal_font", title_font)
	l.add_theme_font_size_override("normal_font_size", 16 + randi() % 10)
	l.text = "[shake rate=12 level=6][color=#ff3a2a]" + text + "[/color][/shake]"
	l.size = Vector2(160, 30)
	l.position = Vector2(randf_range(10, VW - 120), randf_range(8, 100))
	l.modulate.a = 0
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	whisper_root.add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "modulate:a", 0.9, 0.5)
	tw.tween_interval(1.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.2)
	tw.tween_callback(l.queue_free)


func _chapter(c: Dictionary, my_id: int) -> void:
	for i in chapters.size():
		if chapters[i]["index"] == pc - 1:
			_save_progress(i)
	_hide_box()
	_clear_fx()
	amb.all_off(1.5)
	fade_rect.color = Color(0, 0, 0, fade_rect.color.a)
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 1.0, 1.0)
	await tw.finished
	_clear_stage()
	tint.color = Color.WHITE
	marks.visible = false
	var num := _label(10, Color("ff5a4a"))
	num.text = c["num"]
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num.size = Vector2(VW, 12)
	num.position = Vector2(0, 66)
	num.modulate.a = 0
	var ttl := Label.new()
	ttl.add_theme_font_override("font", title_font)
	ttl.add_theme_font_size_override("font_size", 24)
	ttl.add_theme_color_override("font_color", Color("e8dcd8"))
	ttl.text = c["title"]
	ttl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ttl.size = Vector2(VW, 30)
	ttl.position = Vector2(0, 80)
	ttl.modulate.a = 0
	ui.add_child(num)
	ui.add_child(ttl)
	amb.sfx("bell")
	var t2 := create_tween().set_parallel()
	t2.tween_property(num, "modulate:a", 1.0, 1.0)
	t2.tween_property(ttl, "modulate:a", 1.0, 1.6)
	await _sleep(3.2, my_id)
	var t3 := create_tween().set_parallel()
	t3.tween_property(num, "modulate:a", 0.0, 0.8)
	t3.tween_property(ttl, "modulate:a", 0.0, 0.8)
	await t3.finished
	num.queue_free()
	ttl.queue_free()


# --------------------------------------------------------------- stage
func _set_bg(name: String, fade: float) -> void:
	var tex: Texture2D = load("res://assets/bg/%s.png" % name)
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	bg_root.add_child(s)
	cam.position = cam_base
	var old := bg_root.get_children().filter(func(n): return n != s)
	if fade > 0 and fade_rect.color.a < 0.99:
		s.modulate.a = 0
		var tw := create_tween()
		tw.tween_property(s, "modulate:a", 1.0, fade)
		await tw.finished
	for o in old:
		o.queue_free()
	if fade_rect.color.a > 0.5 and fade > 0:
		var tw2 := create_tween()
		tw2.tween_property(fade_rect, "color:a", 0.0, max(fade, 0.6))
		await tw2.finished


func _set_layers(layers: Array) -> void:
	for o in bg_root.get_children():
		o.queue_free()
	for l in layers:
		var s := Sprite2D.new()
		s.texture = load("res://assets/bg/%s.png" % l[0])
		s.centered = false
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		s.region_enabled = true
		s.region_rect = Rect2(0, 0, max(s.texture.get_width(), 6000), 180)
		s.set_meta("factor", l[1])
		bg_root.add_child(s)
	if fade_rect.color.a > 0.5:
		create_tween().tween_property(fade_rect, "color:a", 0.0, 1.0)


func _update_parallax() -> void:
	var left := cam.position.x - VW / 2
	for s in bg_root.get_children():
		if s.has_meta("factor"):
			s.position.x = left * (1.0 - float(s.get_meta("factor")))


func _clear_stage() -> void:
	for k in actors.keys():
		actors[k].queue_free()
	actors.clear()
	for k in glows.keys():
		glows[k].queue_free()
	glows.clear()
	for f in fire_root.get_children():
		f.queue_free()
	for w in whisper_root.get_children():
		w.queue_free()


func _make_actor(id: String, sprite: String, x: float, y: float) -> Sprite2D:
	if actors.has(id):
		actors[id].queue_free()
	var s := Sprite2D.new()
	_set_actor_tex(s, sprite)
	s.position = Vector2(round(x), round(y))
	actors_root.add_child(s)
	actors[id] = s
	return s


func _set_actor_tex(s: Sprite2D, sprite: String) -> void:
	var tex: Texture2D = load("res://assets/sprites/%s.png" % sprite)
	s.texture = tex
	s.hframes = 4
	s.frame = 0
	s.centered = true
	s.offset = Vector2(0, -tex.get_height() / 2.0)
	s.set_meta("sprite", sprite)


func _make_glow(id: String, x: float, y: float, col: Color, radius: float, alpha: float, flicker: bool) -> Sprite2D:
	if glows.has(id):
		glows[id].queue_free()
	var g := Sprite2D.new()
	g.texture = load("res://assets/fx/glow.png")
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	g.material = mat
	g.position = Vector2(x, y)
	g.scale = Vector2.ONE * radius / 32.0
	g.modulate = Color(col, alpha)
	g.set_meta("alpha", alpha)
	g.set_meta("scale", radius / 32.0)
	if flicker:
		g.set_meta("flicker", true)
	glow_root.add_child(g)
	glows[id] = g
	return g


func _make_fire(id: String, x: float, y: float, size: float) -> void:
	var p := CPUParticles2D.new()
	p.name = "fire_" + id
	p.position = Vector2(x, y)
	p.amount = int(30 * size)
	p.lifetime = 0.8
	p.preprocess = 1.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(5 * size, 1)
	p.direction = Vector2(0, -1)
	p.spread = 12
	p.gravity = Vector2(0, -20)
	p.initial_velocity_min = 8 * size
	p.initial_velocity_max = 22 * size
	p.scale_amount_min = 1
	p.scale_amount_max = 2
	p.texture = load("res://assets/fx/dot.png")
	var grad := Gradient.new()
	grad.set_color(0, Color("ffe49c"))
	grad.set_color(1, Color(0.6, 0.1, 0.05, 0))
	grad.add_point(0.35, Color("f98f34"))
	grad.add_point(0.7, Color("a8281e"))
	p.color_ramp = grad
	fire_root.add_child(p)
	_make_glow("fireglow_" + id, x, y - 4, Color("ff7a2a"), 60 * size, 0.45, true)


func _unfire(id: String) -> void:
	for f in fire_root.get_children():
		if id == "" or f.name == "fire_" + id:
			f.emitting = false
			get_tree().create_timer(1.0).timeout.connect(f.queue_free)
	for k in glows.keys():
		if k.begins_with("fireglow_") and (id == "" or k == "fireglow_" + id):
			var g: Sprite2D = glows[k]
			glows.erase(k)
			var tw := create_tween()
			tw.tween_property(g, "modulate:a", 0.0, 0.6)
			tw.tween_callback(g.queue_free)


func _move(id: String, x: float, dur: float, kv: Dictionary, my_id: int) -> void:
	if not actors.has(id):
		return
	var s: Sprite2D = actors[id]
	var from := s.position.x
	if not kv.has("noface"):
		s.flip_h = x < from
	var t := 0.0
	var walk := not kv.has("glide")
	while t < dur and _alive(my_id):
		await get_tree().process_frame
		if not is_instance_valid(s):
			return
		t += get_process_delta_time()
		var k: float = clamp(t / dur, 0.0, 1.0)
		s.position.x = round(lerp(from, x, k))
		if kv.has("y"):
			pass
		if walk:
			s.frame = [1, 2, 3, 2][int(t * 7.0) % 4]
	if is_instance_valid(s):
		s.position.x = x
		s.frame = 0


# ------------------------------------------------------------- weather
func _clear_fx() -> void:
	for k in fx_nodes.keys():
		fx_nodes[k].queue_free()
	fx_nodes.clear()


func _set_fx(kind: String, intensity: float) -> void:
	if intensity <= 0.0:
		if fx_nodes.has(kind):
			var n: CPUParticles2D = fx_nodes[kind]
			fx_nodes.erase(kind)
			n.emitting = false
			get_tree().create_timer(n.lifetime).timeout.connect(n.queue_free)
		return
	if fx_nodes.has(kind):
		fx_nodes[kind].queue_free()
	var p := CPUParticles2D.new()
	p.texture = load("res://assets/fx/dot.png")
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.scale_amount_min = 1
	p.scale_amount_max = 1
	match kind:
		"snow":
			p.position = Vector2(200, -10)
			p.emission_rect_extents = Vector2(260, 4)
			p.amount = int(120 * intensity)
			p.lifetime = 5.0
			p.direction = Vector2(-0.6 * intensity, 1).normalized()
			p.spread = 15
			p.gravity = Vector2(-20 * intensity, 10)
			p.initial_velocity_min = 25 + 20 * intensity
			p.initial_velocity_max = 45 + 50 * intensity
			p.scale_amount_max = 2
			p.color = Color(0.92, 0.95, 1.0, 0.85)
		"snow_soft":
			p.position = Vector2(160, -10)
			p.emission_rect_extents = Vector2(200, 4)
			p.amount = int(60 * intensity)
			p.lifetime = 9.0
			p.direction = Vector2(0, 1)
			p.spread = 20
			p.gravity = Vector2(0, 3)
			p.initial_velocity_min = 10
			p.initial_velocity_max = 20
			p.color = Color(0.92, 0.95, 1.0, 0.7)
		"embers", "sparks":
			p.position = Vector2(160, 186)
			p.emission_rect_extents = Vector2(180, 4)
			p.amount = int((40 if kind == "embers" else 120) * intensity)
			p.lifetime = 6.0
			p.direction = Vector2(0.2, -1)
			p.spread = 25
			p.gravity = Vector2(4, -6)
			p.initial_velocity_min = 10
			p.initial_velocity_max = 35 if kind == "embers" else 60
			var g := Gradient.new()
			g.set_color(0, Color("ffd08a"))
			g.set_color(1, Color(0.7, 0.1, 0.05, 0))
			g.add_point(0.4, Color("ff6a2a"))
			p.color_ramp = g
		"ash":
			p.position = Vector2(180, -10)
			p.emission_rect_extents = Vector2(220, 4)
			p.amount = int(70 * intensity)
			p.lifetime = 9.0
			p.direction = Vector2(-0.2, 1)
			p.spread = 30
			p.gravity = Vector2(-2, 4)
			p.initial_velocity_min = 6
			p.initial_velocity_max = 16
			p.scale_amount_max = 2
			p.color = Color(0.5, 0.48, 0.5, 0.75)
		"steam":
			p.texture = load("res://assets/fx/puff.png")
			p.position = Vector2(160, 150)
			p.emission_rect_extents = Vector2(70, 6)
			p.amount = int(24 * intensity)
			p.lifetime = 6.0
			p.direction = Vector2(0, -1)
			p.spread = 30
			p.gravity = Vector2(0, -3)
			p.initial_velocity_min = 4
			p.initial_velocity_max = 12
			p.scale_amount_min = 1
			p.scale_amount_max = 3
			var g2 := Gradient.new()
			g2.set_color(0, Color(1, 1, 1, 0))
			g2.set_color(1, Color(1, 1, 1, 0))
			g2.add_point(0.4, Color(1, 0.95, 0.92, 0.16))
			p.color_ramp = g2
		"motes":
			p.position = Vector2(160, 90)
			p.emission_rect_extents = Vector2(160, 90)
			p.amount = int(30 * intensity)
			p.lifetime = 8.0
			p.direction = Vector2(0, -1)
			p.spread = 180
			p.gravity = Vector2.ZERO
			p.initial_velocity_min = 1
			p.initial_velocity_max = 4
			var g3 := Gradient.new()
			g3.set_color(0, Color(1, 0.8, 0.5, 0))
			g3.set_color(1, Color(1, 0.8, 0.5, 0))
			g3.add_point(0.5, Color(1, 0.75, 0.45, 0.6))
			p.color_ramp = g3
		"runes":
			p.position = Vector2(160, 90)
			p.emission_rect_extents = Vector2(160, 90)
			p.amount = int(60 * intensity)
			p.lifetime = 3.0
			p.direction = Vector2(0, -1)
			p.spread = 10
			p.gravity = Vector2.ZERO
			p.initial_velocity_min = 0
			p.initial_velocity_max = 2
			var g4 := Gradient.new()
			g4.set_color(0, Color(1, 1, 1, 0))
			g4.set_color(1, Color(0.8, 0.9, 1, 0))
			g4.add_point(0.5, Color(1, 1, 1, 0.9))
			p.color_ramp = g4
		_:
			push_warning("unknown fx " + kind)
	p.preprocess = p.lifetime
	weather.add_child(p)
	fx_nodes[kind] = p


# ---------------------------------------------------------- interaction
func _choice(c: Dictionary, my_id: int) -> void:
	mode = "choice"
	choice_result = -1
	var first: Button = null
	for i in c["opts"].size():
		var o: Dictionary = c["opts"][i]
		var b := _menu_button(o["text"])
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(200, 13)
		var st := _panel_style(Color(0.04, 0.02, 0.03, 0.85), Color("5a1a1c"))
		var st_h := _panel_style(Color(0.18, 0.03, 0.04, 0.92), Color("ff5a4a"))
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st_h)
		b.add_theme_stylebox_override("focus", st_h)
		b.add_theme_stylebox_override("pressed", st_h)
		b.add_theme_stylebox_override("disabled", _panel_style(Color(0.02, 0.01, 0.01, 0.6), Color("2a1416")))
		if o["disabled"]:
			b.disabled = true
			b.focus_mode = Control.FOCUS_NONE
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			# struck through: the thing you cannot say
			var line := ColorRect.new()
			line.color = Color(0.55, 0.2, 0.2, 0.8)
			line.size = Vector2(font.get_string_size(o["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 8, 1)
			line.position = Vector2(100 - line.size.x / 2, 7)
			b.add_child(line)
		else:
			var idx: int = i
			b.pressed.connect(func(): choice_result = idx)
			if first == null:
				first = b
		b.modulate.a = 0
		choice_box.add_child(b)
		create_tween().tween_property(b, "modulate:a", 1.0, 0.4 + 0.25 * i)
	if first:
		first.grab_focus()
	var ct := 0.0
	while choice_result < 0 and _alive(my_id):
		await get_tree().process_frame
		ct += get_process_delta_time()
		if auto and ct > 1.5:
			for i in c["opts"].size():
				if not c["opts"][i]["disabled"]:
					choice_result = i
					break
	for b in choice_box.get_children():
		b.queue_free()
	mode = "play"
	if _alive(my_id):
		pc = c["opts"][choice_result]["target"]


func _prompt(text: String, my_id: int) -> void:
	prompt_label.text = "[ E ]  " + text
	prompt_label.visible = true
	interact_flag = false
	var at := 0.0
	while not interact_flag and _alive(my_id):
		await get_tree().process_frame
		at += get_process_delta_time()
		if auto and at > 1.2:
			break
	prompt_label.visible = false
	interact_flag = false


func _mash(n: int, text: String, losing: bool, my_id: int) -> void:
	prompt_label.text = "[ E ]  " + text
	prompt_label.visible = true
	meter_bg.visible = true
	var v := 0.15 if not losing else 1.0
	var t := 0.0
	interact_flag = false
	while _alive(my_id):
		await get_tree().process_frame
		var d := get_process_delta_time()
		t += d
		if auto and fmod(t, 0.1) < d:
			interact_flag = true
		if interact_flag:
			interact_flag = false
			v += (1.0 / max(n, 1)) if not losing else 0.07
			shake_amt = 1.5
			shake_time = 0.1
		if losing:
			v -= d * (0.05 + t * 0.09)
			meter_fill.color = Color("a8c09a").lerp(Color("5a1a1c"), clamp(t / 8.0, 0.0, 1.0))
			if v <= 0.0:
				break
		else:
			v -= d * 0.22
			v = max(v, 0.0)
			meter_fill.color = Color("ff5a2a")
			if v >= 1.0:
				break
		v = min(v, 1.0)
		meter_fill.size.x = 100.0 * v
	meter_bg.visible = false
	prompt_label.visible = false


func _still(sec: float, text: String, my_id: int) -> void:
	prompt_label.text = text
	prompt_label.visible = true
	var t := 0.0
	any_key_flag = false
	while t < sec and _alive(my_id):
		await get_tree().process_frame
		t += get_process_delta_time()
		if auto:
			any_key_flag = false
		if any_key_flag:
			any_key_flag = false
			t = 0.0
			_whisper("Patience.")
	prompt_label.visible = false


func _walk(c: Dictionary, my_id: int) -> void:
	var kv: Dictionary = c["kv"]
	_hide_box()
	_clear_stage()
	var layers := []
	for l in String(kv.get("layers", "")).split(",", false):
		var parts := l.split(":")
		layers.append([parts[0], float(parts[1]) if parts.size() > 1 else 1.0])
	_set_layers(layers)
	var ground := float(kv.get("ground", "150"))
	var length := float(kv.get("length", "900"))
	var speed := float(kv.get("speed", "36"))
	var start := 60.0
	var player := _make_actor("player", kv["player"], start, ground)
	player.z_index = 2
	var comps := []
	for cs in String(kv.get("with", "")).split(",", false):
		var p := cs.split("@")
		var id := "comp%d" % comps.size()
		var gap := float(p[1]) if p.size() > 1 else 40.0
		var a := _make_actor(id, p[0], start + gap, ground + (float(p[2]) if p.size() > 2 else 0.0))
		a.z_index = 1 if p[0] == "carriage" else 2
		comps.append([a, gap])
	if kv.has("fade"):
		create_tween().tween_property(fade_rect, "color:a", 0.0, 1.5)
	var events: Array = c["events"].duplicate()
	events.sort_custom(func(x, y): return x["at"] < y["at"])
	var fired := 0
	var anim := 0.0
	mode = "walk"
	hint_label.text = String(kv.get("hint", "hold D or -> to walk"))
	hint_label.visible = true
	hint_label.modulate.a = 1.0
	var hint_faded := false
	var travelled := 0.0
	while _alive(my_id):
		var d := get_process_delta_time()
		var dir := Input.get_axis("walk_left", "walk_right")
		if Input.is_action_pressed("skip"):
			dir = 2.0
		if auto:
			dir = 1.6
		if dir < 0 and player.position.x <= start:
			dir = 0
		var moving := absf(dir) > 0.1
		if moving:
			player.position.x += dir * speed * d
			travelled = max(travelled, player.position.x - start)
			anim += d * 7.0 * absf(dir)
			player.frame = [1, 2, 3, 2][int(anim) % 4]
			player.flip_h = dir < 0
			if not hint_faded and travelled > 30:
				hint_faded = true
				create_tween().tween_property(hint_label, "modulate:a", 0.0, 1.0)
		else:
			player.frame = 0
		for cp in comps:
			var s: Sprite2D = cp[0]
			s.position.x = round(player.position.x + cp[1])
			s.frame = player.frame
		cam.position.x = clamp(player.position.x + 50.0, VW / 2, length + 140.0)
		cam.position.y = VH / 2
		_update_parallax()
		while fired < events.size() and events[fired]["at"] <= travelled:
			for ec in events[fired]["cmds"]:
				if ec["t"] == "say":
					_say(ec, false, my_id)
				else:
					_exec(ec, my_id)
			fired += 1
		if travelled >= length:
			break
		await get_tree().process_frame
	player.frame = 0
	for cp in comps:
		cp[0].frame = 0
	hint_label.visible = false
	mode = "play"
	await _sleep(0.4, my_id)


func _marks(a: Array, my_id: int) -> void:
	match a[0]:
		"show":
			marks.visible = true
			marks.progress = float(a[1]) if a.size() > 1 else 0.0
			marks.glow = 0.0
		"draw":
			var to := float(a[1])
			var dur := float(a[2]) if a.size() > 2 else 3.0
			var tw := create_tween()
			tw.tween_property(marks, "progress", to, dur)
			if a.has("wait"):
				await tw.finished
		"glow":
			create_tween().tween_property(marks, "glow", float(a[1]), float(a[2]) if a.size() > 2 else 2.0)
		"hide":
			marks.visible = false


func _breaths(start: int, my_id: int) -> void:
	breathing = true
	breath_count = start
	counter_label.text = str(breath_count)
	create_tween().tween_property(counter_label, "modulate:a", 0.8, 1.0)
	while breathing and _alive(my_id):
		await get_tree().create_timer(2.6).timeout
		if not breathing:
			break
		breath_count += 1
		counter_label.text = str(breath_count)


func _credits(my_id: int) -> void:
	_hide_box()
	var l := _label(10, Color("c8b8b0"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(VW, 400)
	l.position = Vector2(0, VH)
	l.text = "HER FAVORITE\n\na dark romance\n\n\nadapted from the novel\n\"Her Favorite\"\n\n\nall pixels and sounds\ngenerated by code\n\nfonts: VT323 & Jacquard 12\n(SIL Open Font License)\n\n\n\nNobody ever lit a fire\nin the great hall again."
	ui.add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", -260.0, 26.0)
	while tw.is_running() and _alive(my_id):
		await get_tree().process_frame
		if Input.is_action_pressed("skip") or adv_flag:
			break
	l.queue_free()


# ------------------------------------------------------------ testing
## godot --headless -- --smoke : parses the story, executes every command
## with all waits collapsed, and reports any errors. Used by CI and by me.
func _smoke_test() -> void:
	print("story commands: ", cmds.size(), "  chapters: ", chapters.size())
	var missing := []
	var check := func(path: String):
		if not ResourceLoader.exists(path):
			missing.append(path)
	var all_cmds := []
	for c in cmds:
		all_cmds.append(c)
		if c["t"] == "walk":
			for e in c["events"]:
				all_cmds.append_array(e["cmds"])
			for l in String(c["kv"].get("layers", "")).split(",", false):
				check.call("res://assets/bg/%s.png" % l.split(":")[0])
			check.call("res://assets/sprites/%s.png" % c["kv"].get("player", "?"))
			for cs in String(c["kv"].get("with", "")).split(",", false):
				check.call("res://assets/sprites/%s.png" % cs.split("@")[0])
	var known := ["say", "goto", "chapter", "bg", "show", "hide", "sprite", "face", "move", "glow", "unglow", "fire", "unfire",
		"fx", "amb", "bpm", "sfx", "tint", "vignette", "shake", "flash", "fade", "wait", "title", "whisper", "choice", "prompt",
		"mash", "resist", "still", "walk", "marks", "breaths", "portrait", "hidebox", "credits"]
	var unknown := []
	var speakers := {}
	for c in all_cmds:
		if not known.has(c["t"]):
			unknown.append(c["t"])
		match c["t"]:
			"bg":
				for b in c["args"]:
					if b != "keep":
						check.call("res://assets/bg/%s.png" % b)
			"show":
				check.call("res://assets/sprites/%s.png" % c["args"][1])
			"sprite":
				check.call("res://assets/sprites/%s.png" % c["args"][1])
			"portrait":
				check.call("res://assets/portraits/%s.png" % c["args"][1])
			"say":
				if c["who"] != "":
					speakers[c["who"]] = true
					if c["mood"] != "":
						var base: String = PORTRAIT_KEYS.get(c["who"], "")
						if base != "":
							check.call("res://assets/portraits/%s_%s.png" % [base, c["mood"]])
	var longest := 0
	for c in all_cmds:
		if c["t"] == "say":
			longest = max(longest, StoryParser._strip_bb(c["text"]).length())
	print("speakers: ", speakers.keys())
	print("longest page: ", longest, " chars")
	print("missing assets: ", missing)
	print("unknown commands: ", unknown)
	# run the real executor over everything, fast, to shake out runtime errors
	Engine.time_scale = 1.0
	var t0 := Time.get_ticks_msec()
	await _fast_run()
	print("fast run finished in %d ms, pc=%d/%d" % [Time.get_ticks_msec() - t0, pc, cmds.size()])
	print("SMOKE ", "OK" if missing.is_empty() and unknown.is_empty() else "FAIL")
	get_tree().quit(0 if missing.is_empty() and unknown.is_empty() else 1)


func _fast_run() -> void:
	# auto-press everything: every wait ends at once
	pc = 0
	mode = "play"
	run_id += 1
	var my_id := run_id
	var steps := 0
	while pc < cmds.size() and steps < 20000:
		steps += 1
		var c: Dictionary = cmds[pc]
		pc += 1
		match c["t"]:
			"choice":
				var pick := 0
				for i in c["opts"].size():
					if not c["opts"][i]["disabled"]:
						pick = i
						break
				pc = c["opts"][pick]["target"]
			"say":
				var r := _say_instant(c)
			"wait", "title", "prompt", "mash", "resist", "still", "credits", "chapter", "fade":
				if c["t"] == "chapter":
					_clear_stage()
				pass
			"walk":
				for e in c["events"]:
					for ec in e["cmds"]:
						if ec["t"] != "say" and ec["t"] != "wait":
							_exec(ec, my_id)
			"bg":
				var a: Array = c["args"].filter(func(x): return x != "keep")
				if not c["args"].has("keep"):
					_clear_stage()
				if a.size() > 1:
					var layers := []
					for b in a:
						layers.append([b, 0.0])
					_set_layers(layers)
				else:
					_set_bg(a[0], 0.0)
			"move":
				if actors.has(c["args"][0]):
					actors[c["args"][0]].position.x = float(c["args"][1])
			"marks":
				if c["args"][0] != "draw":
					_marks(c["args"], my_id)
			"breaths":
				pass
			_:
				_exec(c, my_id)
		if steps % 50 == 0:
			await get_tree().process_frame


func _say_instant(c: Dictionary) -> int:
	text_label.text = _format(c)
	return text_label.get_total_character_count()
