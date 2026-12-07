extends Control
## 标题页与选档（2026-12-07 像素v3 定稿：《江湖纪行：风起栖河》）。
## 画面：原生 1280×720 高精像素归云谷崖台清晨全景，远望栖河河谷与汉皋城影，右侧老松与石阶；
## 首页固定展示主角萧白与四女主（叶蘅、岑霜、徐令仪、沈雁回）及树上殷红缨共 6 人立体错峰 24 帧像素动画：
##   - 殷红缨：右上老松横枝（饮酒晃腿）
##   - 萧白：中央望石主位（指远方、迎风远眺）
##   - 徐令仪：右侧石阶（展册翻页、抬眸轻笑）
##   - 沈雁回：左崖高苔石（拄杖搭凉棚远眺、顿杖微笑）
##   - 叶蘅：望石下白花草丛旁（拈药细看、仰脸微笑）
##   - 岑霜：石阶前平地（坐凳品茶展扇、茶壶细烟）
## 左上为《江湖纪行：风起栖河》江西拙楷 2.0 标题图与横展卷轴菜单（从头开始 / 继续进度 / 设置 / 退出）。
## 所有动效走同一个时钟 _t，截图测试可用 freeze(秒) 停在固定一帧；入场约 1.6 秒，点一下或按键跳过。

const DIR := "res://assets/ui/title/"
const BG := "title_px3_bg_20261207"
const LOGO_FILE := "title_logo_20261207.png"
const BG_SIZE := Vector2(1280, 720)
const BTN_W := 248.0
const ANIM_FPS := 6.0
const CYCLE_SEC := 12.0
const FRAME_COUNT := 24

const INK := Color("#3a2a18")
const SCROLL_PAPER := Color("#efe3c4")
const SCROLL_EDGE := Color("#c3aa78")
const SCROLL_ROD := Color("#6b4a2b")
const SCROLL_ROD_HI := Color("#9a7047")

## 首页六人立体摆位（1280×720 坐标，按从后到前绘制顺序排列）：
## pos＝落脚点/坐点；anchor＝单帧内对应的像素锚点；off＝12 秒大循环里各自开始做动作的错峰偏移（秒）；
## shadows＝脚下/坐下接地柔影列表（[中心, 半径]）
const ENSEMBLE := [
	{"id": "yinhongying", "img": "title_px3_yin_20261207", "fw": 119, "fh": 132,
		"pos": Vector2(1016, 176), "anchor": Vector2(65, 86), "off": 2.5,
		"shadows": [[Vector2(1020, 178), Vector2(26, 6)], [Vector2(988, 184), Vector2(10, 4)]]},
	{"id": "hero", "img": "title_px3_hero_20261207", "fw": 124, "fh": 151,
		"pos": Vector2(722, 412), "anchor": Vector2(67, 148), "off": 0.5,
		"shadows": [[Vector2(728, 410), Vector2(34, 9)]]},
	{"id": "xulingyi", "img": "title_px3_xu_20261207", "fw": 82, "fh": 143,
		"pos": Vector2(1142, 496), "anchor": Vector2(48, 140), "off": 10.5,
		"shadows": [[Vector2(1144, 495), Vector2(24, 7)]]},
	{"id": "shenyanhui", "img": "title_px3_shen_20261207", "fw": 116, "fh": 159,
		"pos": Vector2(462, 520), "anchor": Vector2(74, 156), "off": 4.5,
		"shadows": [[Vector2(466, 518), Vector2(28, 8)]]},
	{"id": "ye", "img": "title_px3_ye_20261207", "fw": 81, "fh": 142,
		"pos": Vector2(716, 598), "anchor": Vector2(48, 139), "off": 6.5,
		"shadows": [[Vector2(720, 596), Vector2(26, 8)]]},
	{"id": "censhuang", "img": "title_px3_cen_20261207", "fw": 136, "fh": 140,
		"pos": Vector2(936, 618), "anchor": Vector2(61, 140), "off": 8.5,
		"shadows": [[Vector2(932, 614), Vector2(44, 11)], [Vector2(984, 612), Vector2(22, 7)]]},
]

## 河面波光闪烁点（1280×720 坐标）
const SPARKLES := [
	Vector2(504, 412), Vector2(536, 428), Vector2(484, 448), Vector2(528, 464),
	Vector2(568, 436), Vector2(452, 476), Vector2(512, 490), Vector2(550, 404),
	Vector2(744, 316), Vector2(788, 304), Vector2(832, 296), Vector2(716, 330),
]
## 岑霜茶壶嘴位置（细烟起点）
const TEA_STEAM_AT := Vector2(983, 565)

var _menu: VBoxContainer
var _buttons: Array = []
var _cast: Control
var _shown: Array = []
var _placed := {}
var _cam := "ensemble"
var _look := "guiyun"
var _t := 0.0
var _frozen := false
var _stage: Control
var _bg: TextureRect
var _sky: Control          # 河面波光与远山飞鸟（人物后面）
var _front: Control        # 飘落松针与茶壶细烟（人物前面）
var _figs: Array = []      # [{id, node, frames, off}]
var _tex := {}
var _intro: Array = []
var _logo: Control
var _col: Control

func _ready() -> void:
	G.mode = "title"
	World.active = false
	Lights.vignette(true, 0.22)
	UI.hud()
	size = BG_SIZE; scale = Vector2(0.75, 0.75); clip_contents = true
	Paint.crisp(self)
	_stage = Control.new(); _stage.size = BG_SIZE
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	_bg = TextureRect.new()
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bg.texture = _texture(BG)
	_bg.size = BG_SIZE
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_bg)

	_sky = Control.new(); _sky.size = BG_SIZE; _sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky.draw.connect(_draw_sky)
	_stage.add_child(_sky)

	_cast = Control.new(); _cast.size = BG_SIZE; _cast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cast.draw.connect(_draw_shadows)
	_stage.add_child(_cast)

	_front = Control.new(); _front.size = BG_SIZE; _front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.draw.connect(_draw_front)
	_stage.add_child(_front)

	var runs := G.runs()
	cast_from(runs[0].state if runs.size() else null)

	# 仅在标题与按钮背后衬一团柔和暗影，河谷与竹林保持通透
	var veil := TextureRect.new(); veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gt := GradientTexture2D.new(); gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 128; gt.height = 128
	var gr := Gradient.new(); var vc := Color(10 / 255.0, 8 / 255.0, 5 / 255.0)
	gr.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gr.colors = PackedColorArray([Color(vc, 0.34), Color(vc, 0.18), Color(vc, 0.0)])
	gt.gradient = gr; veil.texture = gt
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; veil.stretch_mode = TextureRect.STRETCH_SCALE
	veil.position = Vector2(-120, 10); veil.size = Vector2(540, 620)
	add_child(veil)

	_logo = _make_logo(); add_child(_logo)
	_col = VBoxContainer.new(); _col.add_theme_constant_override("separation", 14)
	_col.position = Vector2(76, 248); _col.size = Vector2(BTN_W, 0); _col.custom_minimum_size.x = BTN_W
	add_child(_col)
	_menu = VBoxContainer.new(); _menu.add_theme_constant_override("separation", 10)
	_menu.custom_minimum_size.x = BTN_W
	_col.add_child(_menu)
	_main_menu(runs)
	_apply()
	_play_intro()

## 标题图：《江湖纪行：风起栖河》（江西拙楷 2.0 主标 + 站酷小薇副标 + 纪行朱印，2× 透明 PNG）
func _make_logo() -> Control:
	var r := TextureRect.new()
	r.texture = load(DIR + LOGO_FILE)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.position = Vector2(48, 42)
	r.size = Vector2(440, 159)
	r.pivot_offset = Vector2(220, 80)
	return r

## 入场：背景从暗里亮起，人物与景物淡入，标题图落定，菜单浮现；约 1.6 秒，点一下或按键跳过
func _play_intro() -> void:
	_bg.modulate = Color(0.32, 0.32, 0.38); _sky.modulate.a = 0; _cast.modulate.a = 0; _front.modulate.a = 0
	_logo.modulate.a = 0; _logo.scale = Vector2(1.08, 1.08); _col.modulate.a = 0
	var a := create_tween(); a.tween_property(_bg, "modulate", Color.WHITE, 0.6).set_trans(Tween.TRANS_SINE)
	var b := create_tween().set_parallel()
	b.tween_property(_sky, "modulate:a", 1.0, 0.5).set_delay(0.3)
	b.tween_property(_cast, "modulate:a", 1.0, 0.5).set_delay(0.4)
	b.tween_property(_front, "modulate:a", 1.0, 0.5).set_delay(0.4)
	var c := create_tween().set_parallel()
	c.tween_property(_logo, "modulate:a", 1.0, 0.5).set_delay(0.75)
	c.tween_property(_logo, "scale", Vector2.ONE, 0.6).set_delay(0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var d := create_tween(); d.tween_interval(1.15); d.tween_property(_col, "modulate:a", 1.0, 0.45)
	d.tween_callback(func(): _intro = [])
	_intro = [a, b, c, d]

func _intro_running() -> bool:
	return _intro.any(func(tw): return tw != null and tw.is_valid() and tw.is_running())

func skip_intro() -> void:
	for tw in _intro:
		if tw != null and tw.is_valid(): tw.kill()
	_intro = []
	_bg.modulate = Color.WHITE; _sky.modulate.a = 1; _cast.modulate.a = 1; _front.modulate.a = 1
	_logo.modulate.a = 1; _logo.scale = Vector2.ONE; _col.modulate.a = 1

func _input(e: InputEvent) -> void:
	if _intro.is_empty(): return
	if not _intro_running():
		_intro = []
		return
	if (e is InputEventMouseButton or e is InputEventKey or e is InputEventScreenTouch) and e.is_pressed():
		skip_intro(); get_viewport().set_input_as_handled()

## 截图测试：动效停在第 at 秒那一帧，入场直接走完
func freeze(at := 3.0) -> void:
	_frozen = true; _t = at
	skip_intro(); _apply()

func _process(dt: float) -> void:
	if _frozen or not visible: return
	_t += dt
	_apply()

## 按时钟摆一帧：6 人按各自错峰区间播 24 帧（4 秒），其余时间静立在第 0 帧；同步重绘波光、飞鸟、松针、茶烟
func _apply() -> void:
	var active_dur := float(FRAME_COUNT) / ANIM_FPS
	for f in _figs:
		var u := fmod(_t - float(f.off) + CYCLE_SEC * 100.0, CYCLE_SEC)
		var k := 0
		if u < active_dur:
			k = clampi(int(floor(u * ANIM_FPS)), 0, FRAME_COUNT - 1)
		var r: TextureRect = f.node
		if r.texture != f.frames[k]: r.texture = f.frames[k]
	_sky.queue_redraw()
	_front.queue_redraw()

func _texture(n: String) -> Texture2D:
	if not _tex.has(n): _tex[n] = load(DIR + n + ".webp")
	return _tex[n]

## 首页固定展示全员 6 人群像（不依赖存档进度）
func cast_from(_s = null) -> void:
	for c in _cast.get_children():
		_cast.remove_child(c); c.queue_free()
	_figs = []; _shown = []; _placed = {}
	for entry in ENSEMBLE:
		var tex := _texture(entry.img)
		var img: Image = tex.get_image()
		var fw: int = int(entry.fw); var fh: int = int(entry.fh)
		var frames := []
		for i in FRAME_COUNT:
			frames.append(ImageTexture.create_from_image(img.get_region(Rect2i(i * fw, 0, fw, fh))))
		var r := TextureRect.new()
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.stretch_mode = TextureRect.STRETCH_KEEP
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r.texture = frames[0]
		r.size = Vector2(fw, fh)
		r.position = (entry.pos - entry.anchor).round()
		_cast.add_child(r)
		_figs.append({"id": entry.id, "node": r, "frames": frames, "off": float(entry.off)})
		if entry.id != "hero":
			_shown.append(entry.id)
			_placed[entry.id] = entry.pos
	_apply()
	_cast.queue_redraw()

func cam() -> String: return _cam
func shown() -> Array: return _shown
func placed() -> Dictionary: return _placed
func look() -> String: return _look

## 柔和接地三层阴影
func _draw_shadows() -> void:
	for entry in ENSEMBLE:
		for sh in entry.shadows:
			var center: Vector2 = sh[0]
			var rad: Vector2 = sh[1]
			for k in 3:
				var f := 1.0 - 0.22 * k
				_ellipse(center, rad * f, Color(0.16, 0.11, 0.06, 0.18 + 0.07 * k))

func _ellipse(c: Vector2, r: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24: pts.append(c + Vector2(cos(TAU * i / 24.0) * r.x, sin(TAU * i / 24.0) * r.y))
	_cast.draw_colored_polygon(pts, col)

## 河面波光与远山双燕（像素级点绘，走 6fps 时钟）
func _draw_sky() -> void:
	var step := int(floor(_t * ANIM_FPS))
	var sp_col := Color(1.0, 0.96, 0.76, 0.62)
	for i in SPARKLES.size():
		var phase := (step + i * 3) % 12
		if phase < 5:
			var p: Vector2 = SPARKLES[i] + Vector2(phase, 0)
			var ln := 6.0 if (phase >= 1 and phase <= 3) else 4.0
			_sky.draw_rect(Rect2(p, Vector2(ln, 2.0)), sp_col)
	var bt := step % 60
	if bt < 48:
		var bx0 := 280.0 + bt * 9.0
		var by0: float = 176.0 + floorf(sin(bt * 0.3) * 8.0)
		var wing := -2.0 if (bt % 4 < 2) else 2.0
		var bcol := Color(0.25, 0.31, 0.38, 0.88)
		for off in [Vector2.ZERO, Vector2(-26, 16)]:
			var b: Vector2 = Vector2(bx0, by0) + off
			for d in [Vector2(0, 0), Vector2(1, 0), Vector2(-2, wing), Vector2(-3, wing), Vector2(-4, wing), Vector2(2, wing), Vector2(3, wing), Vector2(4, wing)]:
				_sky.draw_rect(Rect2(b + d, Vector2(2, 2)), bcol)

## 飘落松针与岑霜茶壶细烟
func _draw_front() -> void:
	var step := int(floor(_t * ANIM_FPS))
	var leaf_col := Color(0.54, 0.69, 0.27, 0.92)
	var leaf_dark := Color(0.42, 0.54, 0.21, 0.85)
	for li in 3:
		var t := (step + li * 20) % 60
		var lx: float = floorf(980.0 + li * 76.0 - t * 3.0 + sin(t * 0.4 + li) * 10.0)
		var ly: float = floorf(236.0 + t * 5.8)
		if lx >= 0 and lx < BG_SIZE.x - 4 and ly >= 0 and ly < BG_SIZE.y - 4:
			_front.draw_rect(Rect2(lx, ly, 3, 2), leaf_col)
			_front.draw_rect(Rect2(lx + 2, ly + 2, 2, 1), leaf_dark)
	for si in 2:
		var age := (step + si * 5) % 10
		var sx: float = TEA_STEAM_AT.x + floorf(age * 0.6) + (2.0 if (age % 4 < 2) else 0.0)
		var sy := TEA_STEAM_AT.y - 4.0 - age * 2.0
		var al := maxf(0.0, 0.48 * (1.0 - float(age) / 10.0))
		_front.draw_rect(Rect2(sx, sy, 2, 2), Color(0.96, 0.94, 0.89, al))

## 主菜单：从头开始、各旅程的继续、设置、退出（网页版不显示退出）
func _main_menu(runs: Array) -> void:
	_clear_menu()
	_add_button("从头开始", "", func(): _new_journey())
	for i in runs.size():
		var r: Dictionary = runs[i]
		var t := "继续进度" if i == 0 else ("继续原有进度" if r.key == G.ORIGINAL else "继续另一旅程")
		_add_button(t, _desc(r.state), func(): _continue(r.key)).set_meta("run", true)
	_add_button("设置", "", func(): _settings_menu())
	if not OS.has_feature("web"): _add_button("退出", "", func(): get_tree().quit())
	_buttons[0].call_deferred("grab_focus")

## 设置：声音开关（与 M 键、江湖菜单设置页同一个开关）
func _settings_menu() -> void:
	_clear_menu()
	var snd := _add_button(_sound_text(), "", func(): pass)
	snd.pressed.connect(func(): Audio.set_mute(not Audio.muted); snd.text = _sound_text())
	_add_button("返回", "", func(): _main_menu(G.runs()))
	snd.call_deferred("grab_focus")

func _sound_text() -> String: return "声音　关" if Audio.muted else "声音　开"

func _clear_menu() -> void:
	for b in _menu.get_children():
		_menu.remove_child(b); b.queue_free()
	_buttons = []

func _desc(s: Dictionary) -> String:
	var m: String = Flow.save_when(s) if Flow.has_method("save_when") else "初到栖河"
	return m + " · " + Flow.save_place(s)

## 按钮：横展小卷轴（两头木轴、中间旧纸），宽度固定 BTN_W（248px），选中或悬停时纸面提亮、左端朱印、字转深红
func _add_button(text: String, small: String, cb: Callable) -> Button:
	var b := Button.new(); b.focus_mode = Control.FOCUS_ALL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text = text + ("\n" + small if small != "" else "")
	b.clip_text = true
	b.add_theme_font_override("font", Paint.font(UI.serif, 19, 0.3))
	b.add_theme_font_size_override("font_size", 19)
	b.add_theme_constant_override("line_spacing", -2)
	b.custom_minimum_size = Vector2(BTN_W, 74 if small != "" else 46)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var sb := StyleBoxEmpty.new(); sb.content_margin_left = 34; sb.content_margin_right = 18; sb.content_margin_top = 6; sb.content_margin_bottom = 6
	for st in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]: b.add_theme_stylebox_override(st, sb)
	var plate := Control.new(); plate.show_behind_parent = true; plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(plate)
	var hi := Color("#7a2414")
	var sub_col := Color("#5b462c")
	var main_l: Label = null
	var sub_l: Label = null
	if small != "":
		for k in ["font_color", "font_focus_color", "font_disabled_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(k, Color(0, 0, 0, 0))
		var inner := VBoxContainer.new()
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.position = Vector2(34, 7)
		inner.size = Vector2(BTN_W - 52, 60)
		inner.add_theme_constant_override("separation", 2)
		b.add_child(inner)
		main_l = Label.new()
		main_l.text = text
		main_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		main_l.add_theme_font_override("font", Paint.font(UI.serif, 19, 0.3))
		main_l.add_theme_font_size_override("font_size", 19)
		main_l.add_theme_color_override("font_color", INK)
		inner.add_child(main_l)
		sub_l = Label.new()
		sub_l.text = small
		sub_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sub_l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
		sub_l.max_lines_visible = 2
		sub_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		sub_l.custom_minimum_size.x = BTN_W - 52
		sub_l.add_theme_font_override("font", Paint.font(UI.serif, 13, 0.1))
		sub_l.add_theme_font_size_override("font_size", 13)
		sub_l.add_theme_constant_override("line_spacing", -1)
		sub_l.add_theme_color_override("font_color", sub_col)
		inner.add_child(sub_l)
	else:
		for k in ["font_color", "font_focus_color", "font_disabled_color"]: b.add_theme_color_override(k, INK)
		for k in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(k, hi)
	var sync_visual := func():
		var on: bool = b.has_focus() or b.is_hovered()
		plate.queue_redraw()
		if main_l != null:
			main_l.add_theme_color_override("font_color", hi if on else INK)
			sub_l.add_theme_color_override("font_color", hi if on else sub_col)
	plate.draw.connect(func(): _draw_scroll(plate, b.has_focus() or b.is_hovered()))
	for sg in [b.focus_entered, b.focus_exited, b.mouse_entered, b.mouse_exited]: sg.connect(sync_visual)
	b.pressed.connect(cb)
	_menu.add_child(b); _buttons.append(b)
	return b

func _draw_scroll(c: Control, on: bool) -> void:
	var r := Rect2(Vector2.ZERO, c.size)
	var paper := Rect2(r.position.x + 7, r.position.y + 3, r.size.x - 14, r.size.y - 6)
	c.draw_rect(Rect2(paper.position + Vector2(2, 3), paper.size), Color(0, 0, 0, 0.28))
	c.draw_rect(paper, SCROLL_PAPER.lightened(0.25) if on else Color(SCROLL_PAPER, 0.94))
	c.draw_rect(Rect2(paper.position, Vector2(paper.size.x, 2)), SCROLL_EDGE)
	c.draw_rect(Rect2(paper.position.x, paper.end.y - 2, paper.size.x, 2), SCROLL_EDGE)
	for x in [r.position.x + 2, r.end.x - 9]:
		var rod := Rect2(x, r.position.y, 7, r.size.y)
		c.draw_rect(rod, SCROLL_ROD)
		c.draw_rect(Rect2(rod.position.x + 1, rod.position.y, 2, rod.size.y), SCROLL_ROD_HI)
		c.draw_circle(Vector2(rod.get_center().x, rod.position.y), 4.0, SCROLL_ROD)
		c.draw_circle(Vector2(rod.get_center().x, rod.end.y), 4.0, SCROLL_ROD)
	if on:
		c.draw_rect(Rect2(paper.position.x + 9, paper.get_center().y - 6, 12, 12), Color("#a8321e"))
		c.draw_rect(Rect2(paper.position.x + 11, paper.get_center().y - 4, 8, 8), Color("#c94a2c"))

func _new_journey() -> void:
	var c = await preload("res://scripts/ui/char_create.gd").ask(self)
	if c == null: return
	G.create_choice = c
	G.save_key = G.new_journey_key()
	await _enter(null)

func _continue(key: String) -> void:
	G.save_key = key
	await _enter(G.read(key))

func _enter(old) -> void:
	for b in _buttons: b.disabled = true
	await UI.black(true, 0.45)
	Lights.vignette(false)
	visible = false
	var p: Node = Flow.prologue()
	p.start(old == null, old)
	await UI.black(false, 0.3)
	queue_free()
