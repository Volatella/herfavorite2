extends Node
## HER FAVORITE: the story engine.
## Builds the whole scene tree in code, then plays story/her_favorite.story.

const VW := 320.0
const VH := 180.0
const STORY_PATH := "res://story/her_favorite.story"
const SAVE_PATH := "user://progress.cfg"
const SETTINGS_PATH := "user://settings.cfg"
const TEXT_SPEEDS := [["slow", 0.6], ["normal", 1.0], ["fast", 1.8], ["instant", 999.0]]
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
# --auto: plays itself (for recording/testing).  --chapter=N  --shots=DIR  --every=S  --speed=X  --one
var auto := false
# remembered choices and things seen; they colour later scenes
var flags := {}
var picks := {}  # choice pc -> option picked, so a resumed scene replays the same path
var sub_depth := 0  # >0 while running an explore spot
var log_lines: Array = []
var settings := {"speed": 1, "volume": 8, "shake": true, "auto_read": false, "fullscreen": false, "voices": true}
var step_mat := "stone"
var rim := [Color("ff9a4a"), -1.0, 0.0]  # colour, side the light comes from, amount
const RIM_BY_BG := {  # background -> [colour, side, amount]
	"inn_common": ["ffa050", -1.0, 0.85], "inn_bath": ["ffc070", 1.0, 0.7], "inn_room": ["ff8a40", 1.0, 0.7],
	"cave": ["ff9a4a", -1.0, 0.8], "cave_door": ["ff9a4a", -1.0, 0.8], "storm": ["c8d4f0", 1.0, 0.45],
	"road": ["b8c4dc", 1.0, 0.35], "pass": ["b8c4dc", 1.0, 0.4], "inn_ext": ["ffd08a", 1.0, 0.5],
	"manor_ext": ["ff8a4a", -1.0, 0.45], "manor_hall": ["ff8a4a", 1.0, 0.75], "small_hall": ["ff9a4a", 1.0, 0.8],
	"stairs": ["ff7a3a", 1.0, 0.5], "red_room": ["ff5a3a", -1.0, 0.85], "courtyard": ["c8d4f0", 1.0, 0.35],
	"manor_bath": ["ff7a4a", 1.0, 0.6], "guardroom": ["ffa060", 1.0, 0.55], "cellar": ["ff9a5a", 1.0, 0.5],
	"hill": ["ff6a3a", -1.0, 0.6], "street": ["ff6a3a", 1.0, 0.75], "throne_hall": ["ffb070", 1.0, 0.6],
	"throne_bound": ["e8f0ff", 1.0, 0.9], "hall_wide": ["e8f0ff", 1.0, 0.6], "manor_dark": ["8a9ac8", 1.0, 0.35],
	"crypt": ["c8c0b0", -1.0, 0.3], "carriage_in": ["ffb060", -1.0, 0.6],
}
const NO_SHADOW := ["carriage", "chain", "vola_tub", "tobin_hang", "iron_servant"]
var rim_shader: Shader
var cg_layer: CanvasLayer
var cg_sprite: Sprite2D
var shadow_tex: Texture2D
const STEP_BY_BG := {
	"storm": "snow", "road": "snow", "pass": "snow", "manor_ext": "snow", "courtyard": "snow", "hill": "snow",
	"inn_ext": "snow", "cave": "stone", "inn": "wood", "carriage_in": "carpet", "dream": "", "lirren": "",
	"chest": "", "cg_": "", "black": "", "white": "", "street": "stone", "red_room": "carpet",
}
const VOICES := {  # speaker -> [pitch Hz, breathiness]
	"Vola": [172.0, 0.9], "Tobin": [138.0, 0.3], "Holt": [104.0, 0.4], "Aldric": [92.0, 0.6],
	"King": [128.0, 0.3], "Bett": [236.0, 0.3], "Innkeeper": [114.0, 0.3], "Steward": [62.0, 0.2],
	"Pell": [132.0, 0.3], "Drover": [108.0, 0.3], "Old man": [98.0, 0.8],
}
var paused := false
var box_tween: Tween
var pause_root: Control
var resume_fade := false
var shot_dir := ""
var one_chapter := false  # --one: stop at the next chapter card (testing)
var _chapters_seen := 0
var shot_every := 2.0
var _shot_t := 0.0
var _shot_n := 0


func _ready() -> void:
	randomize()
	_setup_input()
	font = load("res://assets/fonts/VT323-Regular.ttf")
	title_font = load("res://assets/fonts/Jacquard12-Regular.ttf")
	rim_shader = load("res://shaders/rim.gdshader")
	shadow_tex = load("res://assets/fx/shadow.png")
	_build_world()
	_build_overlay()
	_build_ui()
	amb = preload("res://scripts/ambience.gd").new()
	amb.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(amb)
	var pc_node: Node = preload("res://scripts/pause_ctl.gd").new()
	pc_node.main = self
	add_child(pc_node)
	_load_settings()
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
		elif ua == "--one":
			one_chapter = true
		elif ua.begins_with("--speed="):
			Engine.time_scale = float(ua.substr(8))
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
	_bind("log", [KEY_L, KEY_TAB], false)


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
	cg_layer = CanvasLayer.new()
	cg_layer.layer = 1
	add_child(cg_layer)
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
	var fm := ShaderMaterial.new()
	fm.shader = load("res://shaders/dither_fade.gdshader")
	fade_rect.material = fm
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
	prompt_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var pst := _panel_style(Color(0.03, 0.01, 0.02, 0.72), Color(0, 0, 0, 0))
	pst.set_content_margin_all(1)
	pst.content_margin_left = 6
	pst.content_margin_right = 6
	prompt_label.add_theme_stylebox_override("normal", pst)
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
	# idle breathing: a one-pixel rise every few seconds, each actor on its own clock
	for s in actors.values():
		if not is_instance_valid(s) or not s.has_meta("base_oy"):
			continue
		if s.material is ShaderMaterial:
			var sm: ShaderMaterial = s.material
			sm.set_shader_parameter("rim_color", rim[0])
			sm.set_shader_parameter("rim_dir", rim[1])
			sm.set_shader_parameter("rim_amount", rim[2])
			sm.set_shader_parameter("flip", -1.0 if s.flip_h else 1.0)
		var oy: float = s.get_meta("base_oy")
		if s.frame == 0 and not s.has_meta("still"):
			var ph := float(s.get_instance_id() % 97) / 97.0
			oy -= 1.0 if fmod(_t * 0.31 + ph, 1.0) < 0.42 else 0.0
		s.offset.y = oy
	if indicator.visible:
		indicator.modulate.a = 0.5 + 0.5 * sin(_t * 6.0)
	if prompt_label.visible:
		prompt_label.modulate.a = 0.75 + 0.25 * sin(_t * 4.0)
		var pw := font.get_string_size(prompt_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 14
		prompt_label.size = Vector2(pw, 12)
		prompt_label.position.x = round((VW - pw) / 2)


# -------------------------------------------------------------- settings
func _load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(SETTINGS_PATH) == OK:
		for k in settings.keys():
			settings[k] = cf.get_value("settings", k, settings[k])
	_apply_settings()


func _save_settings() -> void:
	var cf := ConfigFile.new()
	for k in settings.keys():
		cf.set_value("settings", k, settings[k])
	cf.save(SETTINGS_PATH)
	_apply_settings()


func _apply_settings() -> void:
	var v: float = settings["volume"] / 10.0
	AudioServer.set_bus_volume_db(0, linear_to_db(max(v, 0.0001)))
	AudioServer.set_bus_mute(0, v <= 0.0)
	if DisplayServer.get_name() != "headless":
		var want_fs: bool = settings["fullscreen"]
		var is_fs := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		if want_fs != is_fs:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if want_fs else DisplayServer.WINDOW_MODE_WINDOWED)


func _shake(amt: float, time: float) -> void:
	if settings["shake"]:
		shake_amt = amt
		shake_time = time


# ------------------------------------------------------------ pause menu
func toggle_pause(page: String = "main") -> void:
	if mode == "boot":
		return
	if mode == "title":
		return
	if paused:
		_close_pause()
	else:
		_open_pause(page)


func _open_pause(page: String) -> void:
	paused = true
	get_tree().paused = true
	pause_root = Control.new()
	pause_root.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_root.size = Vector2(VW, VH)
	ui.add_child(pause_root)
	var dim := _rect(Color(0.02, 0.0, 0.01, 0.78))
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_root.add_child(dim)
	amb.sfx("tick")
	if page == "log":
		_pause_log()
	else:
		_pause_main()


func _close_pause() -> void:
	amb.sfx("tick")
	if pause_root:
		pause_root.queue_free()
		pause_root = null
	paused = false
	get_tree().paused = false
	# swallow the key that closed the menu
	adv_flag = false
	interact_flag = false
	any_key_flag = false


func _pause_clear() -> void:
	for c in pause_root.get_children():
		if c is ColorRect:
			continue
		c.queue_free()


func _pause_main() -> void:
	_pause_clear()
	var t := Label.new()
	t.add_theme_font_override("font", title_font)
	t.add_theme_font_size_override("font_size", 24)
	t.add_theme_color_override("font_color", Color("e8dcd8"))
	t.text = "Paused"
	t.position = Vector2(22, 22)
	pause_root.add_child(t)
	var vb := VBoxContainer.new()
	vb.position = Vector2(24, 58)
	vb.add_theme_constant_override("separation", 1)
	pause_root.add_child(vb)
	var items := [["Resume", _close_pause], ["Log", _pause_log], ["Settings", _pause_settings.bind(_pause_main)],
		["Title", func(): _close_pause(); _to_title()], ["Leave", func(): get_tree().quit()]]
	for it in items:
		var b := _menu_button(it[0])
		b.pressed.connect(it[1])
		vb.add_child(b)
	vb.get_child(0).grab_focus()
	if not chapters.is_empty():
		var where := _label(10, Color(1, 1, 1, 0.35))
		where.text = _current_chapter_name()
		where.position = Vector2(24, 160)
		pause_root.add_child(where)


func _current_chapter_name() -> String:
	var name := ""
	for ch in chapters:
		if ch["index"] < pc:
			name = ch["num"] + (": " + ch["title"] if ch["title"] != "" else "")
	return name


func _pause_log() -> void:
	_pause_clear()
	var sc := ScrollContainer.new()
	sc.position = Vector2(16, 8)
	sc.size = Vector2(VW - 32, 150)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pause_root.add_child(sc)
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.custom_minimum_size = Vector2(VW - 40, 10)
	rt.add_theme_font_override("normal_font", font)
	rt.add_theme_font_override("italics_font", font)
	rt.add_theme_font_size_override("normal_font_size", 10)
	rt.add_theme_font_size_override("italics_font_size", 10)
	rt.add_theme_constant_override("line_separation", -1)
	var txt := ""
	for l in log_lines:
		txt += l + "\n"
	rt.text = txt if txt != "" else "[color=#776]( nothing yet )[/color]"
	sc.add_child(rt)
	var back := _menu_button("Back")
	back.position = Vector2(16, 164)
	back.pressed.connect(_pause_main)
	pause_root.add_child(back)
	back.grab_focus()
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(sc):
		sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)


func _pause_settings(back_to: Callable) -> void:
	if pause_root:
		_pause_clear()
	var host: Control = pause_root if pause_root else menu_root
	if host == menu_root:
		for c in menu_root.get_children():
			c.queue_free()
	var t := _label(10, Color("ff5a4a"))
	t.text = "settings"
	t.position = Vector2(24, 30)
	host.add_child(t)
	var vb := VBoxContainer.new()
	vb.position = Vector2(24, 48)
	vb.add_theme_constant_override("separation", 1)
	host.add_child(vb)
	var rows := []
	var refresh := func():
		rows[0].text = "Text speed      < %s >" % TEXT_SPEEDS[settings["speed"]][0]
		rows[1].text = "Volume          < %s >" % ("|".repeat(settings["volume"]) + ".".repeat(10 - settings["volume"]))
		rows[2].text = "Auto-read       < %s >" % ("on" if settings["auto_read"] else "off")
		rows[3].text = "Screen shake    < %s >" % ("on" if settings["shake"] else "off")
		rows[4].text = "Fullscreen      < %s >" % ("on" if settings["fullscreen"] else "off")
		rows[5].text = "Voices          < %s >" % ("on" if settings["voices"] else "off")
	var change := func(i: int, d: int):
		match i:
			0: settings["speed"] = clampi(settings["speed"] + d, 0, TEXT_SPEEDS.size() - 1)
			1: settings["volume"] = clampi(settings["volume"] + d, 0, 10)
			2: settings["auto_read"] = not settings["auto_read"]
			3: settings["shake"] = not settings["shake"]
			4: settings["fullscreen"] = not settings["fullscreen"]
			5: settings["voices"] = not settings["voices"]
		_save_settings()
		amb.sfx("tick")
		refresh.call()
	for i in 6:
		var b := _menu_button("")
		b.custom_minimum_size = Vector2(160, 11)
		var idx := i
		b.pressed.connect(func(): change.call(idx, 1))
		b.gui_input.connect(func(e: InputEvent):
			if e.is_action_pressed("walk_left"):
				change.call(idx, -1)
				b.accept_event()
			elif e.is_action_pressed("walk_right"):
				change.call(idx, 1)
				b.accept_event())
		vb.add_child(b)
		rows.append(b)
	refresh.call()
	var back := _menu_button("Back")
	back.pressed.connect(back_to)
	vb.add_child(back)
	rows[0].grab_focus()
	var help := _label(10, Color(1, 1, 1, 0.35))
	help.text = "A D / arrows / click to change"
	help.position = Vector2(24, 140)
	host.add_child(help)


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
		await _frame()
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
	amb.set_layer("theme", 0.55, 4.0)
	_title_menu()


func _title_menu() -> void:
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
	var first: Button = null
	if _has_checkpoint():
		var cont := _menu_button("Continue")
		cont.pressed.connect(_continue)
		vb.add_child(cont)
		first = cont
	var begin := _menu_button("Begin" if first == null else "Begin again")
	begin.pressed.connect(_begin_new)
	vb.add_child(begin)
	if first == null:
		first = begin
	if unlocked > 1:
		var chs := _menu_button("Chapters")
		chs.pressed.connect(_show_chapters)
		vb.add_child(chs)
	var sett := _menu_button("Settings")
	sett.pressed.connect(_pause_settings.bind(_title_menu))
	vb.add_child(sett)
	var quit := _menu_button("Leave")
	quit.pressed.connect(func(): get_tree().quit())
	vb.add_child(quit)
	var help := _label(10, Color(1, 1, 1, 0.35))
	help.text = "space: continue   A D: walk   E: act   ctrl: hurry   L: log   esc: menu"
	help.position = Vector2(8, 166)
	menu_root.add_child(help)
	first.grab_focus()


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
			var ci: int = i
			b.pressed.connect(func(): _begin_chapter(ci))
			if first == null:
				first = b
		vb.add_child(b)
	var back := _menu_button("Back")
	back.pressed.connect(_title_menu)
	vb.add_child(back)
	if first:
		first.grab_focus()


func _start_at(index: int, resume := false) -> void:
	if menu_root:
		menu_root.queue_free()
		menu_root = null
	amb.sfx("select")
	mode = "starting"
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 1.0, 1.0)
	await tw.finished
	_clear_stage()
	_clear_fx()
	amb.all_off(0.8)
	tint.color = Color.WHITE
	vignette.modulate.a = 0.6
	marks.visible = false
	portrait_defaults.clear()
	resume_fade = false
	if resume:
		_replay(index)
	pc = index
	mode = "play"
	run_id += 1
	_run(run_id)


func _begin_new() -> void:
	flags = {}
	picks = {}
	log_lines.clear()
	_start_at(0)


func _begin_chapter(i: int) -> void:
	var cf := ConfigFile.new()
	cf.load(SAVE_PATH)
	flags = cf.get_value("chflags", str(i), {}).duplicate()
	picks = {}
	log_lines.clear()
	_start_at(chapters[i]["index"])


func _continue() -> void:
	var cf := ConfigFile.new()
	cf.load(SAVE_PATH)
	flags = cf.get_value("checkpoint", "flags", {}).duplicate()
	picks = cf.get_value("checkpoint", "picks", {}).duplicate()
	log_lines.clear()
	_start_at(int(cf.get_value("checkpoint", "pc", 0)), true)


func _has_checkpoint() -> bool:
	var cf := ConfigFile.new()
	return cf.load(SAVE_PATH) == OK and cf.has_section_key("checkpoint", "pc")


## Rebuild the mood (sound, light, weather, faces) of the chapter up to a
## checkpoint, instantly, by walking the script from the chapter's start.
func _replay(to_pc: int) -> void:
	var from := 0
	for ch in chapters:
		if ch["index"] <= to_pc:
			from = ch["index"]
	var rpc := from
	var fade_a := 1.0
	var steps := 0
	while rpc < to_pc and steps < 5000:
		steps += 1
		var c: Dictionary = cmds[rpc]
		rpc += 1
		var a: Array = c.get("args", [])
		match c["t"]:
			"goto":
				rpc = c["target"]
			"if":
				if not _cond(c["cond"]):
					rpc = c["target"]
			"choice":
				var pick: int = picks.get(rpc - 1, -1)
				if pick < 0:
					for i in c["opts"].size():
						if not c["opts"][i]["disabled"]:
							pick = i
							break
				rpc = c["opts"][pick]["target"]
			"explore":
				rpc = c["end"]
			"walk":
				for e in c["events"]:
					for ec in e["cmds"]:
						_replay_state(ec)
			"fade":
				fade_a = 1.0 if a[0] == "out" else 0.0
			_:
				_replay_state(c)
	fade_rect.color = Color(0, 0, 0, 1)
	resume_fade = fade_a < 0.5


func _replay_state(c: Dictionary) -> void:
	var a: Array = c.get("args", [])
	match c["t"]:
		"amb":
			if a[0] == "off":
				amb.all_off(0.5)
			else:
				amb.set_layer(a[0], float(a[1]), 1.0)
		"bpm":
			amb.heart_bpm = float(a[0])
		"tint":
			tint.color = Color(a[0])
		"vignette":
			vignette.modulate.a = float(a[0])
		"portrait":
			portrait_defaults[a[0]] = a[1]
		"fx":
			if a[0] == "none":
				_clear_fx()
			else:
				_set_fx(a[0], float(a[1]) if a.size() > 1 else 1.0)
		"marks":
			match a[0]:
				"show":
					marks.visible = true
					marks.progress = float(a[1]) if a.size() > 1 else 0.0
				"draw":
					marks.progress = float(a[1])
				"glow":
					marks.glow = float(a[1])
				"hide":
					marks.visible = false
		"chapter":
			tint.color = Color.WHITE
			marks.visible = false
			_clear_fx()
			amb.all_off(0.3)


func _checkpoint(at: int) -> void:
	if auto or sub_depth > 0 or shot_dir != "":
		return
	var cf := ConfigFile.new()
	cf.load(SAVE_PATH)
	cf.set_value("checkpoint", "pc", at)
	cf.set_value("checkpoint", "flags", flags.duplicate())
	cf.set_value("checkpoint", "picks", picks.duplicate())
	cf.save(SAVE_PATH)


func _cond(expr: String) -> bool:
	expr = expr.strip_edges()
	if expr.begins_with("!"):
		return not _cond(expr.substr(1))
	for op in [">=", "<=", "==", ">", "<"]:
		var i := expr.find(op)
		if i > 0:
			var v := float(flags.get(expr.substr(0, i).strip_edges(), 0))
			var w := float(expr.substr(i + op.length()).strip_edges())
			match op:
				">=": return v >= w
				"<=": return v <= w
				"==": return v == w
				">": return v > w
				"<": return v < w
	return float(flags.get(expr, 0)) != 0.0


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
	if auto or shot_dir != "":
		return
	var cf := ConfigFile.new()
	cf.load(SAVE_PATH)
	if ch_index + 1 > unlocked:
		unlocked = ch_index + 1
	cf.set_value("progress", "unlocked", unlocked)
	cf.set_value("chflags", str(ch_index), flags.duplicate())
	cf.save(SAVE_PATH)


# --------------------------------------------------------------- runner
func _run(my_id: int) -> void:
	var first := true
	while pc < cmds.size() and my_id == run_id:
		var c: Dictionary = cmds[pc]
		pc += 1
		await _exec(c, my_id)
		if first:
			first = false
			if resume_fade and fade_rect.color.a > 0.5:
				create_tween().tween_property(fade_rect, "color:a", 0.0, 1.2)
			resume_fade = false
	if my_id == run_id and mode == "play":
		_show_title()


func _alive(my_id: int) -> bool:
	return my_id == run_id


## Set a walk-cycle frame; a foot coming down makes a sound.
func _step_frame(s: Sprite2D, f: int) -> void:
	if f != s.frame and (f == 1 or f == 3) and step_mat != "" and s.is_inside_tree():
		var sx := s.global_position.x - cam.position.x + VW / 2
		if sx > -20 and sx < VW + 20:
			amb.step(step_mat)
	s.frame = f


func _rim_for(bg_name: String) -> void:
	rim = [Color("ffffff"), 1.0, 0.0]
	for k in RIM_BY_BG.keys():
		if bg_name.begins_with(k):
			var v: Array = RIM_BY_BG[k]
			rim = [Color(v[0]), v[1], v[2]]
			return


func _step_for(bg_name: String) -> void:
	_rim_for(bg_name)
	step_mat = "stone"
	for k in STEP_BY_BG.keys():
		if bg_name.begins_with(k):
			step_mat = STEP_BY_BG[k]
			return


## One frame; holds while the pause menu is open.
func _frame() -> void:
	await get_tree().process_frame
	while paused:
		await get_tree().process_frame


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
			if one_chapter and _chapters_seen > 0:
				get_tree().quit()
				return
			_chapters_seen += 1
			await _chapter(c, my_id)
		"bg":
			_hide_box()
			if not kv.has("keep"):
				_checkpoint(pc - 1)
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
			_shake(float(a[0]), float(a[1]) if a.size() > 1 else 0.5)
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
			_checkpoint(pc - 1)
			await _walk(c, my_id)
		"explore":
			await _explore(c, my_id)
		"spot_return":
			pass
		"if":
			if not _cond(c["cond"]):
				pc = c["target"]
		"set":
			flags[a[0]] = float(a[1]) if a.size() > 1 else 1.0
		"add":
			flags[a[0]] = float(flags.get(a[0], 0)) + (float(a[1]) if a.size() > 1 else 1.0)
		"marks":
			await _marks(a, my_id)
		"cg":
			await _cg(a[0], float(a[1]) if a.size() > 1 else 1.0, float(kv.get("pan", "0")))
		"steps":
			step_mat = "" if a[0] == "none" else a[0]
		"rim":
			if a[0] == "off":
				rim[2] = 0.0
			else:
				rim = [Color(a[0]), -1.0 if a.size() > 1 and a[1] == "left" else 1.0, float(a[2]) if a.size() > 2 else 0.7]
		"pan":
			var tw6 := create_tween()
			tw6.tween_property(cam, "position:x", float(a[0]), float(a[1]) if a.size() > 1 else 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			if kv.has("wait"):
				await tw6.finished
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
	if box_tween:
		box_tween.kill()
	if not box.visible:
		box.modulate.a = 0.0
	box.visible = true
	if box.modulate.a < 1.0:
		box_tween = create_tween()
		box_tween.tween_property(box, "modulate:a", 1.0, 0.18 * (1.0 - box.modulate.a))
	_log(c)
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
	if tex != portrait.texture and tex != null:
		# a new face: let it arrive rather than pop
		portrait.position.x = -4
		portrait.modulate.a = 0.0
		var pt := create_tween().set_parallel()
		pt.tween_property(portrait, "position:x", 1.0, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		pt.tween_property(portrait, "modulate:a", 1.0, 0.22)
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
		await _frame()
		var speed: float = CPS * TEXT_SPEEDS[settings["speed"]][1] * (6.0 if Input.is_action_pressed("skip") else 1.0)
		var ch_before := int(shown)
		shown += get_process_delta_time() * speed
		# linger on punctuation
		var plain := text_label.get_parsed_text()
		if ch_before < plain.length() and ".,;:!?—".contains(plain[ch_before]) and not Input.is_action_pressed("skip"):
			shown -= get_process_delta_time() * speed * 0.6
		if int(shown) != ch_before and settings["voices"] and c["kind"] == "say" and VOICES.has(who):
			var plain2 := text_label.get_parsed_text()
			var ci: int = int(shown) - 1
			if ci >= 0 and ci < plain2.length() and ci % 3 == 0 and plain2[ci] != " ":
				var vo: Array = VOICES[who]
				var q := 1.0 + (0.12 if plain2.find("?", ci) >= 0 and plain2.find("?", ci) < ci + 8 else 0.0)
				amb.voice(vo[0] * q, plain2.unicode_at(ci), vo[1])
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
	var read_time := 1.4 + text_label.get_total_character_count() * 0.045
	while not adv_flag and _alive(my_id):
		await _frame()
		auto_t += get_process_delta_time()
		if auto and auto_t > 1.6:
			break
		if settings["auto_read"] and box.visible and auto_t > read_time:
			break
		if Input.is_action_pressed("skip"):
			held += get_process_delta_time()
			if held > 0.08:
				break
	waiting = false
	indicator.visible = false
	if adv_flag:
		amb.sfx("tick")


func _hide_box() -> void:
	name_tab.visible = false
	indicator.visible = false
	if not box.visible:
		return
	if box_tween:
		box_tween.kill()
	box_tween = create_tween()
	box_tween.tween_property(box, "modulate:a", 0.0, 0.15)
	box_tween.tween_callback(func(): box.visible = false)


func _log(c: Dictionary) -> void:
	var t: String = c["text"]
	var line := ""
	match c["kind"]:
		"thought":
			line = "[color=#ff8a7a][i]" + t + "[/i][/color]"
		"narr":
			line = "[color=#a89c94]" + t + "[/color]"
		_:
			var col: Color = NAME_COLORS.get(c["who"], Color("c8c0b8"))
			line = "[color=#%s]%s[/color]  [color=#f2ece8]%s[/color]" % [col.to_html(false), c["who"], t]
	if not log_lines.is_empty() and log_lines.back() == line:
		return
	log_lines.append(line)
	if log_lines.size() > 250:
		log_lines.pop_front()


func _sleep(sec: float, my_id: int) -> void:
	var t := 0.0
	while t < sec and _alive(my_id):
		await _frame()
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
	l.position = Vector2(randf_range(10, VW - 120), randf_range(58, 116))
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
	_checkpoint(pc - 1)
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
	var rule := ColorRect.new()
	rule.color = Color("8a1a1a")
	rule.position = Vector2(VW / 2, 112)
	rule.size = Vector2(0, 1)
	ui.add_child(num)
	ui.add_child(ttl)
	ui.add_child(rule)
	amb.sfx("bell")
	var t2 := create_tween().set_parallel()
	t2.tween_property(num, "modulate:a", 1.0, 1.0)
	t2.tween_property(ttl, "modulate:a", 1.0, 1.6)
	t2.tween_property(rule, "size:x", 90.0, 2.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t2.tween_property(rule, "position:x", VW / 2 - 45, 2.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	await _sleep(3.2, my_id)
	var t3 := create_tween().set_parallel()
	t3.tween_property(num, "modulate:a", 0.0, 0.8)
	t3.tween_property(ttl, "modulate:a", 0.0, 0.8)
	t3.tween_property(rule, "modulate:a", 0.0, 0.8)
	await t3.finished
	num.queue_free()
	ttl.queue_free()
	rule.queue_free()


# --------------------------------------------------------------- stage
func _set_bg(name: String, fade: float) -> void:
	_step_for(name)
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
	if not layers.is_empty():
		_step_for(String(layers.back()[0]))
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


## A full-screen illustration over the stage (the stage stays underneath).
## pan: seconds to drift across a picture wider than the screen.
func _cg(name: String, fade: float, pan: float) -> void:
	_hide_box()
	var old := cg_sprite
	cg_sprite = null
	if name != "off":
		var s := Sprite2D.new()
		s.texture = load("res://assets/bg/%s.png" % name)
		s.centered = false
		s.modulate.a = 0.0
		cg_layer.add_child(s)
		cg_sprite = s
		var tw := create_tween()
		tw.tween_property(s, "modulate:a", 1.0, max(fade, 0.01))
		if pan > 0 and s.texture.get_width() > VW:
			create_tween().tween_property(s, "position:x", -(s.texture.get_width() - VW), pan).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if fade_rect.color.a > 0.5:
			create_tween().tween_property(fade_rect, "color:a", 0.0, max(fade, 0.6))
		await tw.finished
	if old:
		var tw2 := create_tween()
		tw2.tween_property(old, "modulate:a", 0.0, max(fade, 0.01) if name == "off" else 0.01)
		tw2.tween_callback(old.queue_free)
		if name == "off":
			await tw2.finished


func _clear_stage() -> void:
	for n in cg_layer.get_children():
		n.queue_free()
	cg_sprite = null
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
	var mat := ShaderMaterial.new()
	mat.shader = rim_shader
	s.material = mat
	_set_actor_tex(s, sprite)
	s.position = Vector2(round(x), round(y))
	var sh := Sprite2D.new()
	sh.name = "shadow"
	sh.texture = shadow_tex
	sh.show_behind_parent = true
	sh.position = Vector2(0, -1)
	sh.visible = not NO_SHADOW.has(sprite)
	s.add_child(sh)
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
	s.set_meta("base_oy", s.offset.y)
	var shn := s.get_node_or_null("shadow")
	if shn:
		shn.visible = not NO_SHADOW.has(sprite)
	if sprite in ["carriage", "chain", "vola_tub"]:
		s.set_meta("still", true)
	elif s.has_meta("still"):
		s.remove_meta("still")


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
		await _frame()
		if not is_instance_valid(s):
			return
		t += get_process_delta_time()
		var k: float = clamp(t / dur, 0.0, 1.0)
		s.position.x = round(lerp(from, x, k))
		if kv.has("y"):
			pass
		if walk:
			_step_frame(s, [1, 2, 3, 2][int(t * 7.0) % 4])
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
	var choice_pc := pc - 1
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
		await _frame()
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
		amb.sfx("select")
		picks[choice_pc] = choice_result
		pc = c["opts"][choice_result]["target"]


func _prompt(text: String, my_id: int) -> void:
	prompt_label.text = "[ E ]  " + text
	prompt_label.visible = true
	interact_flag = false
	var at := 0.0
	while not interact_flag and _alive(my_id):
		await _frame()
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
		await _frame()
		var d := get_process_delta_time()
		t += d
		if auto and fmod(t, 0.1) < d:
			interact_flag = true
		if interact_flag:
			interact_flag = false
			v += (1.0 / max(n, 1)) if not losing else 0.07
			_shake(1.5, 0.1)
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
		await _frame()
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
			_step_frame(player, [1, 2, 3, 2][int(anim) % 4])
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
		await _frame()
	player.frame = 0
	for cp in comps:
		cp[0].frame = 0
	hint_label.visible = false
	mode = "play"
	await _sleep(0.4, my_id)


## Free movement in a room with things to look at. Each spot's lines are
## stored inline after the @explore command and run like a subroutine.
func _explore(c: Dictionary, my_id: int) -> void:
	var kv: Dictionary = c["kv"]
	_hide_box()
	var player: Sprite2D
	if kv.has("actor") and actors.has(kv["actor"]):
		player = actors[kv["actor"]]
	else:
		player = _make_actor("player", kv.get("player", "tobin_coat"), float(kv.get("x", "60")), float(kv.get("ground", "162")))
	var bgw := VW
	for b in bg_root.get_children():
		if b is Sprite2D and b.texture and not b.has_meta("factor"):
			bgw = max(bgw, float(b.texture.get_width()))
	var minx := float(kv.get("min", "14"))
	var maxx := float(kv.get("max", str(bgw - 14)))
	var speed := float(kv.get("speed", "40"))
	var spots: Array = c["spots"]
	var seen := {}
	var markers := {}
	for sp in spots:
		var m := Node2D.new()
		m.position = Vector2(sp["x"], player.position.y - player.texture.get_height() - 8)
		m.z_index = 5
		var dot := ColorRect.new()
		dot.size = Vector2(2, 2)
		dot.position = Vector2(-1, 0)
		dot.color = Color("ff5a4a") if sp["exit"] else Color("ffd59a")
		m.add_child(dot)
		actors_root.add_child(m)
		markers[sp["id"]] = m
	mode = "explore"
	hint_label.text = String(kv.get("hint", "A D to move     E to look"))
	hint_label.visible = true
	hint_label.modulate.a = 1.0
	var anim := 0.0
	var near: Dictionary = {}
	interact_flag = false
	while _alive(my_id):
		await _frame()
		var d := get_process_delta_time()
		var dir := Input.get_axis("walk_left", "walk_right")
		if auto:
			var goal: Dictionary = {}
			for sp in spots:
				if not sp["exit"] and not seen.has(sp["id"]):
					goal = sp
					break
			if goal.is_empty():
				for sp in spots:
					if sp["exit"]:
						goal = sp
			var dx: float = goal["x"] - player.position.x
			dir = 0.0 if absf(dx) < 6 else signf(dx)
			if absf(dx) < 6:
				interact_flag = true
		var nx: float = clamp(player.position.x + dir * speed * d, minx, maxx)
		if absf(dir) > 0.1 and nx != player.position.x:
			player.position.x = nx
			anim += d * 7.0 * absf(dir)
			_step_frame(player, [1, 2, 3, 2][int(anim) % 4])
			player.flip_h = dir < 0
		else:
			player.frame = 0
		if bgw > VW:
			cam.position.x = clamp(player.position.x, VW / 2, bgw - VW / 2)
		# the nearest spot within reach
		near = {}
		var best := 18.0
		for sp in spots:
			var dd: float = absf(sp["x"] - player.position.x)
			if dd < best:
				best = dd
				near = sp
		for sp in spots:
			var m: Node2D = markers[sp["id"]]
			var on: bool = not near.is_empty() and near["id"] == sp["id"]
			var base_a := 0.35 if seen.has(sp["id"]) else 0.9
			m.modulate.a = (1.0 if on else base_a) * (0.55 + 0.45 * sin(_t * 3.0 + sp["x"]))
			m.position.y = player.position.y - player.texture.get_height() - 8 - (1 if sin(_t * 2.0 + sp["x"]) > 0.3 else 0)
		if near.is_empty():
			prompt_label.visible = false
		else:
			prompt_label.text = "[ E ]  " + String(near["label"])
			prompt_label.visible = true
		if interact_flag and not near.is_empty():
			interact_flag = false
			prompt_label.visible = false
			hint_label.visible = false
			player.frame = 0
			var sp: Dictionary = near
			amb.sfx("tick")
			sub_depth += 1
			mode = "play"
			var back := pc
			pc = sp["target"]
			await _run_spot(my_id)
			pc = back
			sub_depth -= 1
			_hide_box()
			if not _alive(my_id):
				break
			mode = "explore"
			seen[sp["id"]] = true
			flags["seen_" + String(sp["id"])] = 1.0
			if kv.has("count"):
				var n := 0
				for s2 in spots:
					if not s2["exit"] and seen.has(s2["id"]):
						n += 1
				flags[kv["count"]] = float(n)
			if sp["exit"]:
				break
			interact_flag = false
		if near.is_empty():
			interact_flag = false
	for m in markers.values():
		m.queue_free()
	prompt_label.visible = false
	hint_label.visible = false
	player.frame = 0
	mode = "play"
	pc = c["end"]


func _run_spot(my_id: int) -> void:
	while pc < cmds.size() and _alive(my_id):
		var c: Dictionary = cmds[pc]
		pc += 1
		if c["t"] == "spot_return":
			return
		await _exec(c, my_id)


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
		await get_tree().create_timer(2.6, false).timeout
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
	amb.set_layer("theme", 0.6, 3.0)
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) == OK and cf.has_section("checkpoint"):
		cf.erase_section("checkpoint")
		cf.save(SAVE_PATH)
	var tw := create_tween()
	tw.tween_property(l, "position:y", -260.0, 26.0)
	while tw.is_running() and _alive(my_id):
		await _frame()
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
		"mash", "resist", "still", "walk", "marks", "breaths", "portrait", "hidebox", "credits",
		"explore", "spot_return", "if", "set", "add", "steps", "pan", "rim", "cg"]
	var unknown := []
	var speakers := {}
	for c in all_cmds:
		if not known.has(c["t"]):
			unknown.append(c["t"])
		if c["t"] == "explore" and not c.has("end"):
			unknown.append("unclosed @explore")
		if c["t"] == "if" and c["target"] < 0:
			unknown.append("unclosed @if " + c["cond"])
		if c["t"] == "explore":
			for sp in c["spots"]:
				print("  explore spot: ", sp["id"], " @", sp["x"], sp["exit"])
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
			"cg":
				if c["args"][0] != "off":
					check.call("res://assets/bg/%s.png" % c["args"][0])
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
			"breaths", "explore", "spot_return":
				pass
			_:
				_exec(c, my_id)
		if steps % 50 == 0:
			await _frame()


func _say_instant(c: Dictionary) -> int:
	text_label.text = _format(c)
	return text_label.get_total_character_count()
