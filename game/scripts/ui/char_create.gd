extends CanvasLayer
## 角色创建页（2026-12-02 第三版：三步卡片，规格 docs/specs/system/07-角色创建.md）。
## 标题页“新的江湖”之后、序章之前。主角固定叫萧白，一屏只定一件事：
##   第一步 性情：六张竖卡（萧白六个神态），选中的走到中间变大，其余退后变淡
##   第二步 筋骨：六套现成底子卡（五段小墨条），另有不起眼的“自己分”入口，点开才出五行加减
##   第三步 秉性：长处／有得有失／短处三叠，一次展开一叠（发牌），点卡翻面看说明，“收下”后飞进右侧“身上”栏；份量用铜钱表示
##   收尾 动身：一张小结册页
## 顶部“已定”小栏留着前几步选的东西；“寻常”一键默认，“随缘”洗牌后随机；每步都能回上一步，已选保留。
## 规则、数值、玩家看到的性情与秉性文案全走 Persona（scripts/core/persona.gd）与 data/create/*.json，这里不改一字。
##
## 动画的做法：所有会动的东西都由状态算出“该在哪”（_layout），再用 _pose 缓动过去。
## 动画放到一半又点了别的：状态立刻改，_pose 从当前位置改道去新的终点，所以不会卡死、错位或出现两张选中卡。
## snap_mode（脚本截图）与无头模式：_pose 直接落到终态。
## 用法：var c = await CharCreate.ask(父节点) —— 返回选择（Dictionary），取消返回 null。

signal done(choice)

const K := preload("res://scripts/menu/kit.gd")

const H_HEAD := 0.0
const H_FOOT := 32.0
const HEAD_BAND := 12.0
const RAIL_W := 136.0
const SCROLL_POS := Vector2(154, 22)
const SCROLL_SIZE := Vector2(744, 646)
const STAGE_BG := "assets/ui/char-create/stage_bg.png"

const C_INK := Color("#231a12")
const C_INK_BODY := Color("#2f2519")
const C_INK_SUB := Color("#5d5340")
const C_INK_DIM := Color("#9e927f")
const C_RED := Color("#a8352a")
const C_GREEN := Color("#347153")
const C_WARN := Color("#9a483d")
const C_CARD := Color("#f7f0de")
const C_CARD_HOT := Color("#fbf5e6")
const KIND_COL := {"pos": Color("#3f7d5a"), "mixed": Color("#7a5a36"), "neg": Color("#7d3f63")}

const STAT_LABEL := {"str": "臂力", "con": "根骨", "agi": "身法", "wil": "定力", "wis": "悟性"}
const STEP_NAMES := ["性情", "筋骨", "秉性"]
const GROUPS := [["pos", "长处"], ["mixed", "有得有失"], ["neg", "短处"]]

## 性情六张卡的萧白神态。不偏、审慎沉稳用现成的开局工笔立绘（叉腰站立、托下巴）；其余四张 2026-12-02 新出，
## 记录在 docs/review/2026-12-02-create-cards/art/
const TEMPER_ART := {
	"": "assets/production/portraits/p_opening_hero_20261124.png",
	"honest": "assets/ui/char-create/temper_honest.webp",
	"bold": "assets/ui/char-create/temper_bold.webp",
	"prudent": "assets/production/portraits/p_opening_hero_think_20261124.png",
	"shrewd": "assets/ui/char-create/temper_shrewd.webp",
	"carefree": "assets/ui/char-create/temper_carefree.webp",
}
## 卡面取景（原图 1024×1536）：[横向中心, 顶, 高]，宽按卡面比例算
const TEMPER_CROP := {"": [525, 0, 640], "honest": [485, 0, 700], "bold": [515, 0, 640], "prudent": [530, 0, 640], "shrewd": [535, 0, 740], "carefree": [482, 0, 780]}
## 2026-12-06 用户定：创建页不要每张卡都摆人物立绘（同一个人的不同神态，不携带任何选择信息），
## 整页只在右侧留一张萧白半身。用定稿母图 hero_opening（青灰短褐）裁到腰，旧白袍归云半身已废弃。
const HERO_BUST := "assets/ui/char-create/hero_xiaobai_heroic.png"
const NO_TEMPER_NAME := "不偏不倚"
const NO_TEMPER_DESC := "中正平和"

## 现成的筋骨底子：底数 2 之上把 5 点分好（Persona.ALLOC_BASE／ALLOC_FREE），中正平和＝寻常萧白的五项全 3
const BODY_SETS := [
	{"id": "even", "name": "中正平和", "icon": ["nav", "attr"], "alloc": {"str": 3, "con": 3, "agi": 3, "wil": 3, "wis": 3}},
	{"id": "strong", "name": "天生神力", "icon": ["stat", "str"], "alloc": {"str": 5, "con": 4, "agi": 2, "wil": 2, "wis": 2}},
	{"id": "sturdy", "name": "铜筋铁骨", "icon": ["stat", "con"], "alloc": {"str": 3, "con": 5, "agi": 2, "wil": 3, "wis": 2}},
	{"id": "quick", "name": "身轻如燕", "icon": ["stat", "agi"], "alloc": {"str": 3, "con": 2, "agi": 5, "wil": 2, "wis": 3}},
	{"id": "steady", "name": "不动如山", "icon": ["stat", "wil"], "alloc": {"str": 2, "con": 3, "agi": 2, "wil": 5, "wis": 3}},
	{"id": "clever", "name": "天资聪颖", "icon": ["stat", "wis"], "alloc": {"str": 2, "con": 2, "agi": 3, "wil": 3, "wis": 5}},
]

const TC := Vector2(302, 86)     # 性情：2列×3行，大朱印＋名字＋判词
const BC := Vector2(278, 68)     # 筋骨：左列6枚工笔底子玉牌，右侧实时联动五维罗盘
const RC := Vector2(118, 114)    # 秉性：5列整齐牌阵，领域色带＋成语名＋微效＋铜钱
const BACK := Vector2(336, 388)  # 秉性翻开后的详帖
const BACK_AT := Vector2(204, 128)
const PILE := Vector2(198, 42)   # 长处／有得有失／短处三枚锦纹书签
const GRID_X := 58.0
const GRID_W := 628.0
const SLOT_X := 58.0
const SLOT_Y := 526.0
const CHIP := Vector2(146, 36)
const MAX_COINS := 7             # 份量 3 ＋ 短处最多匀回 4

var choice := {}
var snap_mode := false     # 截图模式：所有动画直接到终态
var step := 0              # 0 性情 1 筋骨 2 秉性 3 小结
var picked := [false, false, false]   # 三步各自定过没有（顶部“已定”小栏看它）

var panel: Control
var stage: Control
var fx: Control
var roots: Array = []
var confirm_layer: Control = null   # 兼容旧调用：小结册页打开时指向它

var _temper_cards: Dictionary = {}   # id -> Card
var _temper_ids: Array = []
var _body_cards: Dictionary = {}     # 底子 id -> Card
var _trait_cards: Dictionary = {}    # id -> Card
var _piles: Dictionary = {}          # kind -> Card
var _chips: Dictionary = {}          # 身上栏：秉性 id -> Control
var _stage_trait_box: Control        # 身上栏容器（子节点＝已收下的秉性）
var _coins: Array = []
var _slots: Array = []               # 顶部已定小栏
var _slot_line: Control

const NONE := "-"
var _hot := [NONE, NONE, NONE]       # 每步鼠标或键盘指着的那张（NONE＝没有；不偏那张卡的 id 是空串，所以不能拿空串当“没有”）
var _zone := "cards"                 # 键盘焦点在卡片区还是“下一步”
var _group := "pos"                  # 秉性：展开的那一叠
var _flip := ""                      # 秉性：翻开的那张
var _dir := 1
var _t := 0.0
var _last_left := -1

var _detail0: Control
var _temper_detail: VBoxContainer
var _back: Control
var _back_box: VBoxContainer
var _back_msg: Label
var _scrim: ColorRect
var _hero1: QJFitTex
var _hero2: QJFitTex
var _hero3: QJFitTex
var _hero_stage: Control
var _scroll_frame: Control
var _body_radar: Control
var _trait_preview: Control
var _sum_box: Control
var _sum_rows: Array = []
var _b_prev: Button
var _b_next: Button
var _live: Label
var _decos: Array = []
var _shuffle: Control = null
var _hero_sub_lab: Label             # 小结册页上的“异乡来客 · 性情名”

## 一张会动的卡：外层由 _pose 摆位置，face 画纸面并做呼吸、晃动（两层分开，互不抢）
class Card extends Control:
	signal clicked
	signal hovered(on)
	var id := ""
	var face: Control
	var on := false
	var hot := false
	var dim := false
	var accent := Color("#a8352a")
	var bare := true          # 2026-12-06：默认不画方框，只在悬停／选中时铺一层淡墨、压一道朱线
	var draw_extra: Callable

	func _init(sz: Vector2, cid := "") -> void:
		id = cid
		size = sz; custom_minimum_size = sz
		pivot_offset = sz / 2.0
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		face = Control.new()
		face.size = sz
		face.pivot_offset = sz / 2.0
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(face)
		face.draw.connect(_draw_face)
		mouse_entered.connect(func(): hovered.emit(true))
		mouse_exited.connect(func(): hovered.emit(false))

	func set_state(p_on: bool, p_hot: bool, p_dim := false) -> void:
		if on == p_on and hot == p_hot and dim == p_dim: return
		on = p_on; hot = p_hot; dim = p_dim
		face.queue_redraw()

	func _draw_face() -> void:
		var r := Rect2(Vector2.ZERO, face.size)
		if bare:
			# 宋画宣纸签牌：暖宣纸底 + 细腻双线微边 + 四角回纹折角 + 选中朱砂压边与微投影
			var bg := Color("#fbf5e6", 0.96) if on else (Color("#f8f1df", 0.92) if hot else Color("#f5ecd8", 0.72))
			var bd := accent if on else (Color("#8a5a2a", 0.78) if hot else Color("#8d7a55", 0.42))
			var sbx := StyleBoxFlat.new()
			sbx.bg_color = bg
			sbx.border_color = bd
			sbx.set_border_width_all(2 if on else 1)
			sbx.set_corner_radius_all(4)
			sbx.anti_aliasing = true
			if on or hot:
				sbx.shadow_color = Color(0.22, 0.16, 0.08, 0.22 if on else 0.13)
				sbx.shadow_size = 7 if on else 4
				sbx.shadow_offset = Vector2(0, 3 if on else 2)
			face.draw_style_box(sbx, r)
			# 内细复线 + 四角极小折角，营造古风纸签装裱质感
			face.draw_rect(r.grow(-4.0), Color(bd, 0.26 if on else 0.16), false, 1.0)
			var k := 6.0
			var cc := Color(bd, 0.75 if on else 0.45)
			for c in [[Vector2(r.position.x + 4, r.position.y + 4), Vector2(1, 1)],
					[Vector2(r.end.x - 4, r.position.y + 4), Vector2(-1, 1)],
					[Vector2(r.position.x + 4, r.end.y - 4), Vector2(1, -1)],
					[Vector2(r.end.x - 4, r.end.y - 4), Vector2(-1, -1)]]:
				var o: Vector2 = c[0]; var d: Vector2 = c[1]
				face.draw_line(o, o + Vector2(d.x * k, 0), cc, 1.2)
				face.draw_line(o, o + Vector2(0, d.y * k), cc, 1.2)
			if on:
				face.draw_rect(Rect2(4, r.size.y - 4, r.size.x - 8, 2.5), Color(accent, 0.92))
			if draw_extra.is_valid(): draw_extra.call(face)
			return
		var sbx := StyleBoxFlat.new()
		sbx.bg_color = Color("#fbf5e6") if (hot or on) else Color("#f7f0de")
		sbx.border_color = accent if on else (Color("#8a5a2a") if hot else Color("#8d7a55", 0.55))
		sbx.set_border_width_all(2 if on else 1)
		sbx.set_corner_radius_all(6)
		sbx.anti_aliasing = true
		sbx.shadow_color = Color(0.22, 0.16, 0.08, 0.26 if (hot or on) else 0.14)
		sbx.shadow_size = 9 if (hot or on) else 4
		sbx.shadow_offset = Vector2(0, 4 if (hot or on) else 2)
		face.draw_style_box(sbx, r)
		face.draw_rect(r.grow(-5), Color("#8d7a55", 0.22), false, 1.0)
		if draw_extra.is_valid(): draw_extra.call(face)

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			clicked.emit()

## 打开创建页并等玩家定下；取消（返回 / 第一步按 Esc）返回 null。
static func ask(parent: Node):
	if G.get("auto_create") != null and G.auto_create is Dictionary:
		return Persona.normalized(G.auto_create)
	if parent.has_meta("char_create_open"): return null
	parent.set_meta("char_create_open", true)
	var p = load("res://scripts/ui/char_create.gd").new()
	parent.add_child(p)
	var c = await p.done
	p.queue_free()
	if is_instance_valid(parent): parent.remove_meta("char_create_open")
	return c

func _anim() -> bool:
	return not snap_mode and DisplayServer.get_name() != "headless"

# ───────── 缓动：所有位置变化都走这里 ─────────
## 把节点缓动到一个完整的姿态（位置、角度、缩放、透明度一起给，中途改道不会留下半截状态）
func _pose(n: Control, pos: Vector2, rot := 0.0, scl := 1.0, alpha := 1.0, dur := 0.32, delay := 0.0, trans := Tween.TRANS_BACK) -> void:
	var goal := [pos, rot, scl, alpha]
	var old = n.get_meta("tw") if n.has_meta("tw") else null
	if n.has_meta("goal") and n.get_meta("goal") == goal and old != null and (old as Tween).is_valid(): return
	if old != null and (old as Tween).is_valid(): (old as Tween).kill()
	n.set_meta("goal", goal)
	if not _anim():
		n.position = pos; n.rotation = rot; n.scale = Vector2(scl, scl); n.modulate.a = alpha
		return
	if n.position == pos and is_equal_approx(n.rotation, rot) and n.scale.is_equal_approx(Vector2(scl, scl)) and is_equal_approx(n.modulate.a, alpha):
		return
	var t := create_tween().set_parallel(true)
	t.tween_property(n, "position", pos, dur).set_delay(delay).set_trans(trans).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "rotation", rot, dur).set_delay(delay).set_trans(trans).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "scale", Vector2(scl, scl), dur).set_delay(delay).set_trans(trans).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "modulate:a", alpha, dur * 0.8).set_delay(delay).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.chain().tween_callback(_recrisp.bind(n))
	n.set_meta("tw", t)

## 不经缓动直接放到某个姿态（进场前先摆到场外用）
func _place(n: Control, pos: Vector2, rot := 0.0, scl := 1.0, alpha := 1.0) -> void:
	if not _anim(): return
	var old = n.get_meta("tw") if n.has_meta("tw") else null
	if old != null and (old as Tween).is_valid(): (old as Tween).kill()
	n.remove_meta("goal")
	n.position = pos; n.rotation = rot; n.scale = Vector2(scl, scl); n.modulate.a = alpha

## 缩放停下后让里面的字按新大小重画一遍（见 Paint.crisp 的说明）
func _recrisp(n: Node) -> void:
	if not is_instance_valid(n): return
	if n is CanvasItem: (n as CanvasItem).queue_redraw()
	for c in n.get_children(): _recrisp(c)

## 不可选：左右轻轻晃一下（晃的是里层，不和 _pose 抢）
func _shake(n: Control) -> void:
	if n == null or not _anim(): return
	var old = n.get_meta("shk") if n.has_meta("shk") else null
	if old != null and (old as Tween).is_valid(): (old as Tween).kill()
	var x0: float = n.get_meta("x0") if n.has_meta("x0") else n.position.x
	n.set_meta("x0", x0)
	n.position.x = x0
	var t := create_tween()
	for d in [8.0, -7.0, 5.0, -3.0, 0.0]:
		t.tween_property(n, "position:x", x0 + d, 0.055).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	n.set_meta("shk", t)

## 轻轻弹一下（落定、数字变化）
func _pop(n: Control, from := 1.18) -> void:
	if n == null or not _anim(): return
	var old = n.get_meta("pop") if n.has_meta("pop") else null
	if old != null and (old as Tween).is_valid(): (old as Tween).kill()
	n.pivot_offset = n.size / 2.0
	n.scale = Vector2(from, from)
	var t := create_tween()
	t.tween_property(n, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	n.set_meta("pop", t)

## 一张小纸片从 a 飞到 b（选中的东西飞进“已定”小栏、“身上”栏；铜钱飞走）。纯演出，飞完自己消失
func _fly(node: Control, a: Vector2, b: Vector2, dur := 0.36, end_scale := 0.7) -> void:
	if not _anim():
		node.queue_free(); return
	fx.add_child(node)
	node.pivot_offset = node.size / 2.0
	node.position = a - node.size / 2.0
	var t := node.create_tween().set_parallel(true)
	t.tween_property(node, "position", b - node.size / 2.0, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(node, "scale", Vector2(end_scale, end_scale), dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(node, "modulate:a", 0.0, dur * 0.35).set_delay(dur * 0.7)
	t.chain().tween_callback(node.queue_free)

func _tag(text: String, col := C_INK, fs := 14) -> Control:
	var p := K.panel(Color("#f6eedb"), Color(col, 0.6), [1, 1, 1, 1], [12, 4, 12, 4])
	(p.get_theme_stylebox("panel") as StyleBoxFlat).set_corner_radius_all(5)
	p.add_child(K.lab(text, fs, col, true))
	p.size = p.get_combined_minimum_size()
	return p

func _center_in_panel(n: Control) -> Vector2:
	return panel.get_global_transform().affine_inverse() * (n.get_global_transform() * (n.size / 2.0))

# ───────── 搭建 ─────────
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 45
	choice = Persona.initial_choice()

	panel = Control.new()
	panel.name = "char_create"
	panel.size = Vector2(1280, 720)
	panel.scale = Vector2(0.75, 0.75)
	Paint.crisp(panel)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)

	_build_backdrop()
	_build_hero_stage()

	# 中央悬浮宣纸画卷案台（四步共享同一张九宫格古风画卷，切步如翻卷）
	_scroll_frame = Control.new()
	_scroll_frame.name = "scroll_frame"
	_scroll_frame.position = SCROLL_POS
	_scroll_frame.size = SCROLL_SIZE
	_scroll_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_frame.draw.connect(func():
		var rect := Rect2(-8, -6, SCROLL_SIZE.x + 16, SCROLL_SIZE.y + 16)
		var sb := _nine_slice_box(SUMMARY_FRAME_B, 108.0)
		if sb: _scroll_frame.draw_style_box(sb, rect)
		var ls := K._tex(K.KIT_DIR + "landscape.png")
		if ls:
			var lw := 240.0
			var lh := lw * ls.get_height() / ls.get_width()
			_scroll_frame.draw_texture_rect(ls, Rect2(SCROLL_SIZE.x - lw - 46, SCROLL_SIZE.y - lh - 32, lw, lh), false, Color(0.55, 0.46, 0.34, 0.16)))
	panel.add_child(_scroll_frame)

	stage = Control.new()
	stage.name = "stage"
	stage.position = SCROLL_POS
	stage.size = SCROLL_SIZE
	stage.clip_contents = true
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(stage)
	for i in 4:
		var r := Control.new()
		r.name = "step%d" % i
		r.size = stage.size
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(r)
		roots.append(r)
	_build_step_temper(roots[0])
	_build_step_body(roots[1])
	_build_step_traits(roots[2])
	_build_step_summary(roots[3])
	_build_actions()
	panel.add_child(_build_header())
	panel.add_child(_build_footer())
	fx = Control.new()
	fx.size = panel.size
	fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(fx)

	_refresh_all()
	_layout_roots(true)
	_enter_fx(0)

func _build_backdrop() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#1b1713")
	bg.size = panel.size
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(bg)
	var stage_tex := _load_ui_tex(STAGE_BG)
	if stage_tex != null:
		var img := TextureRect.new()
		img.texture = stage_tex
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		img.size = panel.size
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(img)
	else:
		var paper := QJFitTex.new()
		paper.cover = true
		paper.size = panel.size
		paper.set_tex(Assets.tex(Menu.ALBUM_PAPER))
		panel.add_child(paper)

## 右侧常驻侠客立绘舞台：宋画团扇墨韵背衬 + 竖排落款闲章 + 萧白半身像
func _build_hero_stage() -> void:
	_hero_stage = Control.new()
	_hero_stage.name = "hero_stage"
	_hero_stage.position = Vector2(900, 0)
	_hero_stage.size = Vector2(380, 688)
	_hero_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_stage.draw.connect(func():
		var c := Vector2(182.0, 290.0)
		var r := 152.0
		# 柔和宣纸团扇光晕
		_hero_stage.draw_circle(c, r, Color("#efe5ce", 0.36))
		_hero_stage.draw_circle(c, r - 16.0, Color("#f7efdc", 0.28))
		_hero_stage.draw_arc(c, r, 0, TAU, 72, Color("#8d6f45", 0.45), 1.4, true)
		_hero_stage.draw_arc(c, r - 6.0, 0, TAU, 72, Color("#8d6f45", 0.24), 0.9, true)
		# 远山微衬
		var ls := K._tex(K.KIT_DIR + "landscape.png")
		if ls:
			var blw := 240.0
			var blh := blw * ls.get_height() / ls.get_width()
			_hero_stage.draw_texture_rect(ls, Rect2(c.x - blw / 2.0, c.y + 42.0, blw, blh), false, Color(0.55, 0.46, 0.34, 0.22))
		# 右上竖排小楷落款与朱红闲章（暖象牙金字配微墨影，在深墨梅枝上清晰通透）
		var cx := 336.0
		var cy := 124.0
		for ch in "异乡来客":
			_hero_stage.draw_string(UI.kai, Vector2(cx + 1.0, cy + 1.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.08, 0.06, 0.04, 0.72))
			_hero_stage.draw_string(UI.kai, Vector2(cx, cy), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#f2e4c7", 0.94))
			cy += 22.0
		_draw_vertical_seal(_hero_stage, Rect2(cx - 1.0, cy - 4.0, 18.0, 34.0), "萧白", 10))
	panel.add_child(_hero_stage)

	_hero1 = QJFitTex.new()
	_hero1.position = Vector2(2, 18); _hero1.size = Vector2(368, 586)
	_hero1.valign = 1.0
	_hero1.set_tex(_load_ui_tex(HERO_BUST))
	_hero_stage.add_child(_hero1)
	_hero2 = _hero1
	_hero3 = _hero1

func _deco(file: String, pos: Vector2, sz: Vector2, alpha: float, flip: bool, pivot: Vector2) -> void:
	var t := TextureRect.new()
	t.texture = K._tex(K.KIT_DIR + file)
	if t.texture == null: return
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	t.flip_h = flip
	t.modulate = Color(1, 1, 1, alpha)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = pos; t.size = sz; t.pivot_offset = pivot
	panel.add_child(t)
	_decos.append(t)

const RAIL_NUMS := ["壹", "贰", "叁", "肆"]
const RAIL_TITLES := ["性情", "筋骨", "秉性", "动身"]

## 左侧深墨漆木竖排章目栏（取代传统顶部横条）
func _build_header() -> Control:
	var rail := Control.new()
	rail.name = "chapter_rail"
	rail.position = Vector2.ZERO
	rail.size = Vector2(RAIL_W, 720.0 - H_FOOT)
	rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail.draw.connect(func():
		var h := rail.size.y
		# 深墨松烟半透底带 + 右侧柔和暗影 + 古铜双线收边
		rail.draw_rect(Rect2(0, 0, RAIL_W, h), Color("#15110d", 0.86))
		Paint.grad(rail, Rect2(RAIL_W, 0, 14, h), [[0.0, Color(0, 0, 0, 0.30)], [1.0, Color(0, 0, 0, 0.0)]], true)
		rail.draw_line(Vector2(RAIL_W - 1.5, 0), Vector2(RAIL_W - 1.5, h), Color("#b89356", 0.72), 1.5)
		rail.draw_line(Vector2(RAIL_W - 5.5, 16), Vector2(RAIL_W - 5.5, h - 16), Color("#b89356", 0.24), 1.0)
		# 顶部竖排书法大题「初入江湖」+ 朱红小印
		var ty := 46.0
		for ch in "初入江湖":
			var cw := UI.kai_bold.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
			rail.draw_string(UI.kai_bold, Vector2((RAIL_W - cw) / 2.0 - 8.0, ty), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#f2e4c7"))
			ty += 31.0
		_draw_vertical_seal(rail, Rect2(RAIL_W - 36.0, 26.0, 20.0, 38.0), "名录", 11)
		# 题头下方古铜分割细线
		Paint.grad(rail, Rect2(18, 162, RAIL_W - 36, 1.0), [[0.0, Color("#b89356", 0.0)], [0.5, Color("#b89356", 0.65)], [1.0, Color("#b89356", 0.0)]], true))

	# 四枚竖排章目玉牌（壹 性情 / 贰 筋骨 / 叁 秉性 / 肆 动身）
	for i in 4:
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.position = Vector2(12, 182 + i * 86)
		b.size = Vector2(RAIL_W - 22, 72)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for s in ["normal", "hover", "pressed", "focus", "disabled"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		var bg_c := Control.new()
		bg_c.name = "bg"
		bg_c.size = b.size
		bg_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var idx := i
		bg_c.draw.connect(func():
			var active := idx == step
			var r := Rect2(Vector2.ZERO, bg_c.size)
			var fill := Color("#f5ebd4", 0.98) if active else Color("#241d17", 0.78)
			var bd := Color("#a8352a", 0.92) if active else Color("#8d7449", 0.42)
			var sbx := K.sb(fill, bd, [1, 1, 1, 1], 4)
			if active:
				sbx.shadow_color = Color(0, 0, 0, 0.32); sbx.shadow_size = 8; sbx.shadow_offset = Vector2(2, 3)
			bg_c.draw_style_box(sbx, r)
			if active:
				bg_c.draw_rect(Rect2(0, 4, 4, r.size.y - 8), Color("#a8352a"))
			# 左侧古风大写序号
			var num_col := Color("#a8352a") if active else Color("#b89356", 0.85)
			bg_c.draw_string(UI.kai_bold, Vector2(12, 30), RAIL_NUMS[idx], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, num_col))
		b.add_child(bg_c)
		var k := K.lab(RAIL_TITLES[i], 16, Color("#e8d9b8"), true)
		k.add_theme_font_override("font", UI.kai_bold)
		k.position = Vector2(36, 11); k.size = Vector2(b.size.x - 42, 22)
		b.add_child(k)
		var v := K.lab("启程" if i == 3 else "未定", 12, Color("#a39478"))
		v.position = Vector2(12, 42); v.size = Vector2(b.size.x - 18, 20)
		v.clip_text = true
		b.add_child(v)
		b.pressed.connect(func(): go_step(idx))
		rail.add_child(b)
		_slots.append({"btn": b, "key": k, "val": v, "bg": bg_c})

	_slot_line = Control.new()
	_slot_line.visible = false
	rail.add_child(_slot_line)

	# 左侧底部：寻常 / 随缘 / 返回 暗金墨钮
	var b_plain := K.btn("寻常", "plain", {}, "", 13, [6, 4, 6, 4], 32)
	b_plain.focus_mode = Control.FOCUS_NONE
	b_plain.position = Vector2(12, 560); b_plain.size = Vector2(54, 34)
	_style_rail_btn(b_plain)
	b_plain.pressed.connect(_do_plain)
	rail.add_child(b_plain)
	var b_roll := K.btn("随缘", "roll", {}, "", 13, [6, 4, 6, 4], 32)
	b_roll.focus_mode = Control.FOCUS_NONE
	b_roll.position = Vector2(72, 560); b_roll.size = Vector2(54, 34)
	_style_rail_btn(b_roll)
	b_roll.pressed.connect(func(): _do_roll())
	rail.add_child(b_roll)

	var exit := K.btn("‹ 返回", "back", {}, "", 14, [10, 4, 10, 4], 34)
	exit.focus_mode = Control.FOCUS_NONE
	exit.position = Vector2(12, 608); exit.size = Vector2(114, 36)
	_style_rail_btn(exit)
	exit.pressed.connect(_quit)
	rail.add_child(exit)
	return rail

func _style_rail_btn(b: Button) -> void:
	for pair in [
		["normal", Color("#251e18", 0.9), Color("#8d7449", 0.55)],
		["hover", Color("#3a2e22", 0.96), Color("#d4a86a", 0.9)],
		["pressed", Color("#1b1510"), Color("#d4a86a")],
		["focus", Color("#3a2e22"), Color("#d4a86a")]]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = pair[1]; sb.border_color = pair[2]
		sb.set_border_width_all(1); sb.set_corner_radius_all(4); sb.anti_aliasing = true
		b.add_theme_stylebox_override(pair[0], sb)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, Color("#eadbc0"))

func _build_footer() -> Control:
	var f := Control.new()
	f.position = Vector2(0, 720 - H_FOOT)
	f.size = Vector2(1280, H_FOOT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.draw.connect(func():
		f.draw_rect(Rect2(Vector2.ZERO, f.size), Color("#120e0b", 0.82))
		f.draw_line(Vector2(0, 0.5), Vector2(1280, 0.5), Color("#b89356", 0.45), 1.0))
	var hint := K.klab("〔←〕〔→〕 挑 · 〔Enter〕 定 · 〔Q〕〔E〕 换叠 · 〔Esc〕 上一步", 12, Color("#dfd1b6"), 2)
	hint.position = Vector2(roundf((1280 - hint.size.x) / 2.0), roundf((H_FOOT - hint.size.y) / 2.0))
	f.add_child(hint)
	return f

## 古风按钮统一样式（暖宣纸双线副按钮 / 朱砂墨金主按钮）
func _style_wuxia_btn(b: Button, primary := false) -> void:
	var n_bg := Color("#962f23") if primary else Color("#f4ead4", 0.96)
	var h_bg := Color("#b03a2c") if primary else Color("#fbf3e2")
	var p_bg := Color("#732118") if primary else Color("#e7d8ba")
	var n_bd := Color("#d4a86a", 0.85) if primary else Color("#8d7a55", 0.85)
	var h_bd := Color("#f2d08f") if primary else Color("#a8352a", 0.85)
	var fg := Color("#fbf2e2") if primary else Color("#2a2017")
	for pair in [["normal", n_bg, n_bd, 5], ["hover", h_bg, h_bd, 7], ["pressed", p_bg, h_bd, 2], ["focus", h_bg, h_bd, 6]]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = pair[1]
		sb.border_color = pair[2]
		sb.set_border_width_all(2 if primary else 1)
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 14; sb.content_margin_right = 14
		sb.content_margin_top = 4; sb.content_margin_bottom = 4
		sb.anti_aliasing = true
		sb.shadow_color = Color(0.14, 0.09, 0.04, 0.34 if primary else 0.16)
		sb.shadow_size = pair[3]
		sb.shadow_offset = Vector2(0, 3)
		b.add_theme_stylebox_override(pair[0], sb)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)

## 右侧立绘下方主流程按钮区（上一步 / 下一步·动身）＋ 提示小字
func _build_actions() -> void:
	_live = K.lab("", 13, Color("#ffd59e"), true)
	_live.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_live.position = Vector2(908, 578); _live.size = Vector2(356, 22)
	_live.clip_text = true
	panel.add_child(_live)

	_b_prev = K.btn("上一步", "prev", {}, "", 15, [16, 4, 16, 4], 40)
	_b_prev.focus_mode = Control.FOCUS_NONE
	_b_prev.position = Vector2(944, 610); _b_prev.size = Vector2(110, 42)
	_style_wuxia_btn(_b_prev, false)
	_b_prev.pressed.connect(prev_step)
	panel.add_child(_b_prev)

	_b_next = K.btn("下一步", "next", {}, "primary", 17, [20, 4, 20, 4], 40)
	_b_next.position = Vector2(1068, 610); _b_next.size = Vector2(162, 42)
	_style_wuxia_btn(_b_next, true)
	_b_next.pressed.connect(next_step)
	panel.add_child(_b_next)

func _step_title(root: Control, text: String, sub := "") -> void:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.position = Vector2(62, 48); c.size = Vector2(620, 48)
	c.draw.connect(func():
		K.sect_mark(c, Vector2(0, 4), text, 21)
		if sub != "":
			c.draw_string(UI.kai, Vector2(88, 22), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, C_INK_SUB)
		var div := K._tex(K.KIT_DIR + "divider.png")
		if div:
			var dh := clampf(620.0 * div.get_height() / div.get_width(), 12.0, 16.0)
			c.draw_texture_rect(div, Rect2(0, 32, 620, dh), false, Color(0.62, 0.48, 0.32, 0.78)))
	root.add_child(c)

# ───────── 第一步：性情 ─────────
func _temper_tex(id: String) -> Texture2D:
	return Assets.tex(TEMPER_ART.get(id, TEMPER_ART[""]))

func _build_step_temper(root: Control) -> void:
	_step_title(root, "性情", "「择一处世心性，定江湖机缘」")
	var list := [{"id": "", "name": NO_TEMPER_NAME, "desc": NO_TEMPER_DESC}]
	for tp in Persona.temperaments(): list.append(tp)
	for tp in list:
		var tid := str(tp.id)
		var c := Card.new(TC, tid)
		var seal := str(tp.name).substr(0, 1)
		c.draw_extra = func(f: Control):
			# 左首一方小朱印记这一样性情；选中时右首再压一个“定”字
			_draw_temper_seal(f, Rect2(16, (TC.y - 42) / 2.0, 42, 42), seal, 22)
			if c.on:
				var q := Rect2(TC.x - 38, (TC.y - 26) / 2.0, 24, 26)
				f.draw_rect(q, Color("#b23a2c"))
				f.draw_rect(q.grow(-2), Color("#f3d9c8"), false, 1.0)
				var cw := UI.song_bold.get_string_size("定", HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
				f.draw_string(UI.song_bold, q.position + Vector2((q.size.x - cw) / 2.0, 18), "定", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#fbeee2"))
		var nm := K.lab(str(tp.name), 25, C_INK)
		nm.add_theme_font_override("font", UI.kai_bold)
		nm.position = Vector2(72, 13); nm.size = Vector2(TC.x - 114, 32)
		c.face.add_child(nm)
		var ds := K.lab(str(tp.desc), 15, C_INK_SUB)
		ds.add_theme_font_override("font", UI.kai)
		ds.position = Vector2(72, 49); ds.size = Vector2(TC.x - 114, 24)
		c.face.add_child(ds)
		c.clicked.connect(func(): _click_temper(tid))
		c.hovered.connect(func(on): _hover(0, tid, on))
		root.add_child(c)
		_temper_cards[tid] = c
		_temper_ids.append(tid)

	# 下方：性情判词与江湖人脉碑帖
	_detail0 = Control.new()
	_detail0.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_detail0.position = Vector2(58, 422); _detail0.size = Vector2(628, 162)
	_detail0.pivot_offset = Vector2(314, 81)
	_detail0.draw.connect(func():
		var r := Rect2(Vector2.ZERO, _detail0.size)
		_detail0.draw_style_box(K.sb(Color("#f7efdc", 0.84), Color("#8d7a55", 0.36), [1, 1, 1, 1], 4), r)
		_detail0.draw_rect(r.grow(-4.0), Color("#8d7a55", 0.16), false, 1.0)
		var div := K._tex(K.KIT_DIR + "divider.png")
		if div:
			var dh := clampf(r.size.x * div.get_height() / div.get_width(), 10.0, 14.0)
			_detail0.draw_texture_rect(div, Rect2(20, -6, r.size.x - 40, dh), false, Color(1, 1, 1, 0.78)))
	root.add_child(_detail0)
	_temper_detail = K.vbox(8)
	_temper_detail.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_temper_detail.add_theme_constant_override("separation", 8)
	_temper_detail.alignment = BoxContainer.ALIGNMENT_CENTER
	var mg := K.margin(24, 16, 24, 16)
	mg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_detail0.add_child(mg)
	mg.add_child(_temper_detail)

func _click_temper(id: String) -> void:
	if picked[0] and str(choice.temper) == id:
		next_step(); return
	_pick_temper(id)

func _pick_temper(id: String) -> void:
	choice.temper = id
	picked[0] = true
	_hot[0] = id
	_say("")
	Audio.sfx("select", 0.55)
	_refresh_all()

func _layout_temper(enter := false) -> void:
	var n := _temper_ids.size()
	var sel := str(choice.temper) if picked[0] else "?"
	for i in n:
		var id: String = _temper_ids[i]
		var c: Card = _temper_cards[id]
		var hot: bool = _hot[0] == id and step == 0
		c.set_state(id == sel, hot)
		var col := i % 2
		var row := i / 2
		var pos := Vector2(58 + col * (TC.x + 24), 104.0 + row * (TC.y + 16))
		var scl := 1.0
		var a := 1.0 if (id == sel or sel == "?") else 0.72
		if id == sel: scl = 1.02
		if hot: scl = maxf(scl, 1.03)
		c.z_index = 3 if id == sel else (2 if hot else 0)
		if enter: _place(c, pos + Vector2(-36, 0), 0.0, 0.96, 0.0)
		_pose(c, pos, 0.0, scl, a, 0.3, (0.035 * i) if enter else 0.0)
	_pose(_detail0, Vector2(58, 422), 0.0, 1.0, 1.0 if sel != "?" else 0.0, 0.3, 0.0, Tween.TRANS_CUBIC)

func _refresh_temper_detail() -> void:
	for c in _temper_detail.get_children():
		_temper_detail.remove_child(c); c.queue_free()
	if not picked[0]: return
	var id := str(choice.temper)
	if id == "":
		var l0 := K.lab("「不偏不倚」· 顺其自然，凡事留三分余地", 16, C_INK_BODY, true)
		l0.add_theme_font_override("font", UI.kai)
		l0.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_temper_detail.add_child(l0)
		return
	var tp := Persona.temper(id)
	if tp.is_empty(): return
	var motto := K.lab("「%s」" % str(tp.desc), 22, C_RED, true)
	motto.add_theme_font_override("font", UI.kai_bold)
	motto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_temper_detail.add_child(motto)
	var kn := K.para(str(tp.knack), 14, C_INK_BODY, 1.5, 2)
	kn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_temper_detail.add_child(kn)
	var row := K.hbox(24)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	if (tp.get("up_names", []) as Array).size(): row.add_child(K.lab("● 亲近：" + "、".join(tp.up_names), 13, C_GREEN))
	if (tp.get("down_names", []) as Array).size(): row.add_child(K.lab("● 生分：" + "、".join(tp.down_names), 13, C_WARN))
	_temper_detail.add_child(row)

# ───────── 第二步：筋骨（左列6枚工笔玉牌 ＋ 右侧实时联动五维罗盘） ─────────
func _body_set_of(alloc: Dictionary) -> String:
	for s in BODY_SETS:
		var same := true
		for k in Persona.KEYS:
			if int(alloc.get(k, 0)) != int(s.alloc[k]): same = false
		if same: return str(s.id)
	return ""

func _body_name() -> String:
	var id := _body_set_of(choice.alloc)
	if id != "":
		for s in BODY_SETS:
			if s.id == id: return str(s.name)
	return "自己分的"

func _body_preview_dict() -> Dictionary:
	var target_id := ""
	if _hot[1] != NONE and _hot[1] != "": target_id = _hot[1]
	elif picked[1]: target_id = _body_set_of(choice.alloc)
	else: target_id = "even"
	for s in BODY_SETS:
		if s.id == target_id: return s
	return BODY_SETS[0]

## 五段小墨条：一项一行，墨块个数＝点数（上限 6）
func _draw_bars(ci: CanvasItem, at: Vector2, vals: Dictionary, row_h := 27.0, seg := Vector2(13, 9), plus := {}) -> void:
	var y := at.y
	for k in Persona.KEYS:
		var v := int(vals.get(k, 0))
		ci.draw_string(UI.song, Vector2(at.x, y + 13), STAT_LABEL[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, C_INK_BODY)
		for j in maxi(Persona.ALLOC_HI, v):
			var r := Rect2(at.x + 36 + j * (seg.x + 3), y + 4, seg.x, seg.y)
			if j < v: ci.draw_style_box(K.sb(Color("#3a2e22", 0.92 - j * 0.07), Color(0, 0, 0, 0), [0, 0, 0, 0], 2), r)
			else: ci.draw_style_box(K.sb(Color("#3a2e22", 0.09), Color("#3a2e22", 0.16), [1, 1, 1, 1], 2), r)
		var d := int(plus.get(k, 0))
		var num_x := at.x + 36 + maxi(Persona.ALLOC_HI, v) * (seg.x + 3) + 4
		ci.draw_string(UI.song_bold, Vector2(num_x, y + 13), str(v), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, C_GREEN if d > 0 else (C_RED if d < 0 else C_INK))
		y += row_h

func _build_step_body(root: Control) -> void:
	_step_title(root, "筋骨", "「选一门根器底子，观五维气韵」")
	for s in BODY_SETS:
		var sid := str(s.id)
		var c := Card.new(BC, sid)
		var alloc: Dictionary = s.alloc
		# 提炼主强项小注
		var best_v := 0
		for k in Persona.KEYS: best_v = maxi(best_v, int(alloc[k]))
		var best_ks := []
		for k in Persona.KEYS:
			if int(alloc[k]) == best_v: best_ks.append(STAT_LABEL[k])
		var sub_txt := "五项均衡（全 3）" if best_ks.size() >= 4 else "尤擅 " + "、".join(best_ks) + "（%d）" % best_v
		c.draw_extra = func(f: Control):
			if c.on:
				var q := Rect2(BC.x - 36, (BC.y - 24) / 2.0, 22, 24)
				f.draw_rect(q, Color("#b23a2c"))
				f.draw_rect(q.grow(-2), Color("#f3d9c8"), false, 1.0)
				f.draw_string(UI.song_bold, q.position + Vector2(3, 17), "定", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#fbeee2"))
		var ic := K.painted(str(s.icon[0]), str(s.icon[1]), 42)
		ic.position = Vector2(14, 13)
		c.face.add_child(ic)
		var nm := K.lab(str(s.name), 21, C_INK)
		nm.add_theme_font_override("font", UI.kai_bold)
		nm.position = Vector2(66, 10); nm.size = Vector2(BC.x - 108, 28)
		c.face.add_child(nm)
		var sb_l := K.lab(sub_txt, 13, C_INK_SUB)
		sb_l.position = Vector2(66, 40); sb_l.size = Vector2(BC.x - 108, 20)
		c.face.add_child(sb_l)
		c.clicked.connect(func(): _click_body(sid))
		c.hovered.connect(func(on): _hover(1, sid, on))
		root.add_child(c)
		_body_cards[sid] = c

	# 右侧实时联动：云纹竖线 + 巨幅水墨五维筋骨罗盘 + 五项条览
	_body_radar = Control.new()
	_body_radar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body_radar.position = Vector2(352, 104); _body_radar.size = Vector2(334, 474)
	_body_radar.draw.connect(func():
		var dv := K._tex(K.KIT_DIR + "divider_v.png")
		if dv:
			var dw := clampf(460.0 * dv.get_width() / dv.get_height(), 12.0, 16.0)
			_body_radar.draw_texture_rect(dv, Rect2(0, 6, dw, 460), false, Color(0.62, 0.48, 0.32, 0.72))
		var cur := _body_preview_dict()
		var alloc: Dictionary = cur.alloc
		var title := str(cur.name)
		var tw := UI.kai_bold.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		var cx := 178.0
		var wash := K._tex(K.KIT_DIR + "wash.png")
		if wash: _body_radar.draw_texture_rect(wash, Rect2(cx - 100, 10, 200, 34), false, Color(0.85, 0.78, 0.65, 0.6))
		_body_radar.draw_string(UI.kai_bold, Vector2(cx - tw / 2.0, 36), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, C_INK)
		# 巨幅五维水墨罗盘（朱砂暖金配色，呼应胡桃木铜角框）
		_draw_radar(_body_radar, Vector2(cx, 198), 102.0, alloc, {}, true)
		# 底部五项精细墨条
		Paint.grad(_body_radar, Rect2(36, 336, 280, 1.0), [[0.0, Color(K.FRAME_LINE, 0.0)], [0.5, Color(K.FRAME_LINE, 0.4)], [1.0, Color(K.FRAME_LINE, 0.0)]], true)
		_draw_bars(_body_radar, Vector2(74, 352), alloc, 22.0, Vector2(16, 8)))
	root.add_child(_body_radar)

func _click_body(sid: String) -> void:
	if picked[1] and _body_set_of(choice.alloc) == sid:
		next_step(); return
	pick_body(sid)

## 选一套现成的底子
func pick_body(sid: String) -> void:
	for s in BODY_SETS:
		if s.id == sid:
			choice.alloc = (s.alloc as Dictionary).duplicate()
			picked[1] = true
			_hot[1] = sid
			_say("")
			Audio.sfx("select", 0.55)
			_refresh_all()
			return

func _layout_body(enter := false) -> void:
	var sel := _body_set_of(choice.alloc) if picked[1] else ""
	var n := BODY_SETS.size()
	var si := -1
	for i in n:
		if BODY_SETS[i].id == sel: si = i
	for i in n:
		var id: String = BODY_SETS[i].id
		var c: Card = _body_cards[id]
		var hot: bool = _hot[1] == id and step == 1
		c.set_state(i == si, hot)
		var pos := Vector2(58 + (6 if (i == si or hot) else 0), 104 + i * (BC.y + 12))
		var scl := 1.0
		var a := 1.0 if (si < 0 or i == si or hot) else 0.72
		if i == si: scl = 1.02
		c.z_index = 3 if i == si else (2 if hot else 0)
		if enter: _place(c, pos + Vector2(-32, 0), 0.0, 0.96, 0.0)
		_pose(c, pos, 0.0, scl, a, 0.3, (0.035 * i) if enter else 0.0)
	if _body_radar != null: _body_radar.queue_redraw()

# ───────── 第三步：秉性 ─────────
func _group_ids(kind: String) -> Array:
	var out := []
	for t in Persona.traits():
		if str(t.kind) == kind: out.append(str(t.id))
	return out

func _draw_coin(ci: CanvasItem, c: Vector2, r: float, bright := true, gain := false) -> void:
	var body := Color("#b48a46") if bright else Color("#bdb5a3", 0.75)
	var rim := Color("#7a5a28") if bright else Color("#948b78", 0.8)
	if gain: body = Color("#7fa487"); rim = Color("#3f7d5a")
	ci.draw_circle(c + Vector2(0, 1), r, Color(0.2, 0.15, 0.08, 0.2))
	ci.draw_circle(c, r, body)
	ci.draw_arc(c, r, 0, TAU, 28, rim, 1.2, true)
	ci.draw_arc(c, r * 0.72, 0, TAU, 24, Color(rim, 0.45), 1.0, true)
	var h := r * 0.36
	ci.draw_rect(Rect2(c - Vector2(h, h), Vector2(h, h) * 2), Color("#f3ead6"))
	ci.draw_rect(Rect2(c - Vector2(h, h), Vector2(h, h) * 2), rim, false, 1.0)

## 性情行首的朱印：不画人物，只用一个字记这一样性情
func _draw_temper_seal(f: Control, r: Rect2, ch: String, fs := 36) -> void:
	f.draw_rect(r, Color("#b23a2c"))
	f.draw_rect(r.grow(-3), Color("#f3d9c8"), false, 1.0)
	var tw := UI.song_bold.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	f.draw_string(UI.song_bold, r.position + Vector2((r.size.x - tw) / 2.0, fs + 2), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#fbeee2"))

## 提炼每条秉性的 4~6 字核心微效，让玩家扫一眼牌阵就能做策略决策
func _trait_micro_effect(t: Dictionary) -> String:
	var fx: Dictionary = t.get("fx", {})
	if fx.has("st"):
		var st: Dictionary = fx.st
		for k in Persona.KEYS:
			if st.has(k):
				var v := int(st[k])
				return "%s %s%d" % [STAT_LABEL[k], "+" if v > 0 else "", v]
	if fx.has("steal_pct"): return "窃术 %+d%%" % int(fx.steal_pct)
	if fx.has("rep_pct"): return "好感 %+d%%" % int(fx.rep_pct)
	if fx.has("buy_pct"): return "买卖省一成" if int(fx.buy_pct) < 0 else "买卖吃亏"
	if fx.has("ji"):
		var ji: Dictionary = fx.ji
		if ji.has("yi"): return "医术 +%d" % int(ji.yi)
		if ji.has("shi"): return "常识 +%d" % int(ji.shi)
	if fx.has("crit_kinds"): return "剑暗暴击高"
	if fx.has("streak_train"): return "连练增效"
	if fx.has("night"): return "夜战增势"
	if fx.has("flee"): return "稳妥脱身"
	if fx.has("half_hp"): return "残血暴怒"
	if fx.has("food_heal_pct"): return "食补增三成"
	if fx.has("beast_stun"): return "遇兽发懵"
	if fx.has("crit"): return "暴击高·防略低"
	return str(t.get("area", ""))

func _trait_preview_id() -> String:
	if _hot[2] != NONE and _hot[2] != "": return _hot[2]
	var tr: Array = choice.traits
	if tr.size() > 0: return str(tr[tr.size() - 1])
	var ids := _group_ids(_group)
	return str(ids[0]) if ids.size() > 0 else ""

func _build_step_traits(root: Control) -> void:
	_step_title(root, "秉性", "「以铜钱掂份量，择四样江湖奇癖」")
	# 顶部三枚横排锦纹书签（选中态实底语义色 + 金线内边，质感鲜明）
	var gi := 0
	for g in GROUPS:
		var kind: String = g[0]
		var cnt := _group_ids(kind).size()
		var pile := Card.new(PILE, kind)
		pile.accent = KIND_COL[kind]
		var k_col: Color = KIND_COL[kind]
		var label_txt := str(g[1])
		pile.draw_extra = func(f: Control):
			var r := Rect2(Vector2.ZERO, PILE)
			if pile.on:
				var sbx := K.sb(k_col, Color("#d4a86a", 0.9), [1, 1, 1, 1], 4)
				sbx.shadow_color = Color(0.16, 0.11, 0.05, 0.28); sbx.shadow_size = 6; sbx.shadow_offset = Vector2(0, 2)
				f.draw_style_box(sbx, r)
				f.draw_rect(r.grow(-3.5), Color("#f6e7c8", 0.45), false, 1.0)
				# 左侧菱形小金点
				var cy := PILE.y / 2.0
				ci_draw_poly_safe(f, PackedVector2Array([Vector2(15, cy - 4), Vector2(19, cy), Vector2(15, cy + 4), Vector2(11, cy)]), Color("#f6e4bc"))
			else:
				f.draw_rect(Rect2(10, (PILE.y - 16.0) / 2.0, 4, 16), Color(k_col, 0.85))
			var fg := Color("#fbf2e2") if pile.on else C_INK
			var sub_fg := Color("#f0dfbe", 0.9) if pile.on else C_INK_SUB
			f.draw_string(UI.kai_bold, Vector2(26, 27), label_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, fg)
			var cnt_s := "%d 样" % cnt
			var cw := UI.song.get_string_size(cnt_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			f.draw_string(UI.song, Vector2(PILE.x - cw - 12, 26), cnt_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, sub_fg)
		pile.clicked.connect(func(): open_group(kind))
		pile.hovered.connect(func(on): pile.set_meta("hot", on); _layout_traits())
		pile.position = Vector2(58 + gi * (PILE.x + 17), 96)
		root.add_child(pile)
		_piles[kind] = pile
		gi += 1

	# 22 张秉性牌（顶部领域色带 + 粗楷成语名 + 核心微效 + 底部古铜钱槽 + 已收朱印）
	for t in Persona.traits():
		var tid := str(t.id)
		var kind := str(t.kind)
		var cost := int(t.get("cost", 0))
		var area_txt := str(t.get("area", "")).replace("、", "·")
		var micro_txt := _trait_micro_effect(t)
		var k_col: Color = KIND_COL[kind]
		var c := Card.new(RC, tid)
		c.set_meta("kind", kind)
		c.draw_extra = func(f: Control):
			# 顶部语义色水墨色带（赋予牌阵鲜明色彩层次与领域分类）
			var band_a := 0.24 if c.on else (0.18 if c.hot else 0.13)
			f.draw_rect(Rect2(4, 4, RC.x - 8, 22), Color(k_col, band_a))
			f.draw_line(Vector2(6, 26), Vector2(RC.x - 6, 26), Color(k_col, 0.32), 1.0)
			var aw := UI.song.get_string_size(area_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			f.draw_string(UI.song, Vector2((RC.x - aw) / 2.0, 19), area_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(k_col, 0.92))
			# 核心微效标签（扫一眼即知效果）
			var mw := UI.song.get_string_size(micro_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			f.draw_string(UI.song, Vector2((RC.x - mw) / 2.0, 74), micro_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, C_INK_SUB)
			# 底部古铜钱微槽
			f.draw_rect(Rect2(10, 82, RC.x - 20, 22), Color("#3a2e22", 0.06))
			var n := absi(cost)
			if n > 0:
				var x0 := RC.x / 2.0 - (n - 1) * 9.0
				for j in n: _draw_coin(f, Vector2(x0 + j * 18, 93), 6.5, true, cost < 0)
			else:
				var z_s := "不占份"
				var zw := UI.song.get_string_size(z_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
				f.draw_string(UI.song, Vector2((RC.x - zw) / 2.0, 97), z_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(k_col, 0.85))
			# 已收卡右上压朱红「收」印
			if c.on:
				var q := Rect2(RC.x - 26, 4, 21, 22)
				f.draw_rect(q, Color("#b23a2c"))
				f.draw_rect(q.grow(-2), Color("#f3d9c8"), false, 1.0)
				var cw := UI.song_bold.get_string_size("收", HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
				f.draw_string(UI.song_bold, q.position + Vector2((q.size.x - cw) / 2.0, 16), "收", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#fbeee2"))
		var nm := K.lab(str(t.name), 17, C_INK, true)
		nm.add_theme_font_override("font", UI.kai_bold)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.position = Vector2(4, 34); nm.size = Vector2(RC.x - 8, 24)
		c.face.add_child(nm)
		c.set_meta("name_lab", nm)
		c.clicked.connect(func(): flip(tid))
		c.hovered.connect(func(on): _hover(2, tid, on))
		root.add_child(c)
		_trait_cards[tid] = c

	# 卷轴右上角：古铜份量钱盘 + 铜钱串
	var coin_tray := Control.new()
	coin_tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin_tray.position = Vector2(434, 46); coin_tray.size = Vector2(248, 30)
	coin_tray.draw.connect(func():
		coin_tray.draw_style_box(K.sb(Color("#efe3c8", 0.72), Color("#8d7a55", 0.42), [1, 1, 1, 1], 4), Rect2(Vector2.ZERO, coin_tray.size)))
	root.add_child(coin_tray)
	var coin_lab := K.lab("份量", 13, C_INK_SUB, true, 1)
	coin_lab.position = Vector2(444, 52); coin_lab.size = Vector2(40, 20)
	root.add_child(coin_lab)
	for i in MAX_COINS:
		var cn := Control.new()
		cn.size = Vector2(24, 24)
		cn.pivot_offset = Vector2(12, 12)
		cn.position = Vector2(488 + i * 26, 49)
		cn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cn.set_meta("bright", true)
		cn.draw.connect(func(): _draw_coin(cn, Vector2(12, 12), 8.5, cn.get_meta("bright")))
		root.add_child(cn)
		_coins.append(cn)

	# 中下方：实时悬停/选中天赋详览卷轴条（不用逐个点开也能扫清来历与效果！）
	_trait_preview = Control.new()
	_trait_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trait_preview.position = Vector2(58, 400); _trait_preview.size = Vector2(628, 72)
	_trait_preview.draw.connect(func():
		var r := Rect2(Vector2.ZERO, _trait_preview.size)
		_trait_preview.draw_style_box(K.sb(Color("#f7efdc", 0.88), Color("#8d7a55", 0.42), [1, 1, 1, 1], 4), r)
		_trait_preview.draw_rect(r.grow(-3.5), Color("#8d7a55", 0.16), false, 1.0)
		var pid := _trait_preview_id()
		if pid == "": return
		var td := Persona.trait_def(pid)
		if td.is_empty(): return
		var k_col: Color = KIND_COL[str(td.get("kind", "pos"))]
		_trait_preview.draw_rect(Rect2(5, 10, 4, r.size.y - 20), Color(k_col, 0.9))
		var tname := str(td.get("name", ""))
		_trait_preview.draw_string(UI.kai_bold, Vector2(18, 28), tname, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, C_INK)
		var nw := UI.kai_bold.get_string_size(tname, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		var cost_s := Persona.cost_text(td)
		_trait_preview.draw_string(UI.song_bold, Vector2(26 + nw, 27), cost_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, k_col)
		var cw := UI.song_bold.get_string_size(cost_s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var desc_s := "「%s」" % str(td.get("desc", ""))
		_trait_preview.draw_string(UI.kai, Vector2(38 + nw + cw, 27), desc_s, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - (50 + nw + cw), 13, C_INK_SUB)
		var eff_s := str(td.get("effect", ""))
		_trait_preview.draw_string(UI.song, Vector2(18, 54), eff_s, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 32, 13, C_INK_BODY))
	root.add_child(_trait_preview)

	# 卷轴底部：「身上 · 已负秉性」4 格八角切角玉牌托盘
	var hd := Control.new()
	hd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hd.position = Vector2(58, 486); hd.size = Vector2(628, 32)
	hd.draw.connect(func():
		var div := K._tex(K.KIT_DIR + "divider.png")
		if div:
			var dh := clampf(628.0 * div.get_height() / div.get_width(), 10.0, 14.0)
			hd.draw_texture_rect(div, Rect2(0, -6, 628, dh), false, Color(1, 1, 1, 0.7))
		K.sect_mark(hd, Vector2(0, 10), "身上", 17)
		hd.draw_string(UI.kai, Vector2(76, 27), "点牌面可翻看详帖 · 点已负玉牌可卸下", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, C_INK_SUB))
	root.add_child(hd)

	_stage_trait_box = Control.new()
	_stage_trait_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_trait_box.position = Vector2(SLOT_X, SLOT_Y)
	_stage_trait_box.size = Vector2(628, 42)
	_stage_trait_box.draw.connect(func():
		for i in Persona.MAX_TRAITS:
			var r := Rect2(i * (CHIP.x + 14.0), 0, CHIP.x, CHIP.y)
			_draw_chamfer_stroke(_stage_trait_box, r, 5.5, Color(K.FRAME_LINE, 0.30), 1.0))
	root.add_child(_stage_trait_box)

	# 翻开时压暗卷轴内部；点空白处翻回去
	_scrim = ColorRect.new()
	_scrim.color = Color("#1e1812")
	_scrim.position = Vector2(34, 30); _scrim.size = Vector2(SCROLL_SIZE.x - 68, SCROLL_SIZE.y - 60)
	_scrim.modulate.a = 0.0
	_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scrim.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT: flip(""))
	root.add_child(_scrim)

	# 翻开的纸页（说明、互斥、收下／放下）
	_back = Control.new()
	_back.size = BACK
	_back.pivot_offset = BACK / 2.0
	_back.position = BACK_AT
	_back.scale = Vector2(0, 1)
	_back.visible = false
	_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_back)
	var inner := Control.new()
	inner.size = BACK
	inner.name = "face"
	inner.mouse_filter = Control.MOUSE_FILTER_STOP
	inner.draw.connect(func():
		var r := Rect2(Vector2.ZERO, BACK)
		var kind := str(Persona.trait_def(_flip).get("kind", "pos")) if _flip != "" else "pos"
		var sb_sm: StyleBoxTexture = _nine_slice_box(SUMMARY_FRAME_B_SM, 60.0)
		if sb_sm: inner.draw_style_box(sb_sm, r.grow(6))
		Paint.grad(inner, Rect2(28.0, 24.0, BACK.x - 56.0, 2.5), [
			[0.0, Color(KIND_COL[kind], 0.85)],
			[0.65, Color(KIND_COL[kind], 0.35)],
			[1.0, Color(KIND_COL[kind], 0.0)]], true))
	inner.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT: flip(""))
	_back.add_child(inner)
	var mg := K.margin(30, 32, 30, 24)
	mg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.add_child(mg)
	_back_box = K.vbox(8)
	mg.add_child(_back_box)

func open_group(kind: String) -> void:
	if _group == kind and _flip == "": return
	_group = kind
	_flip = ""
	_hot[2] = NONE
	_say("")
	Audio.sfx("whoosh", 0.45, 1.35)
	_refresh_all()

## 翻开一张看说明（"" 表示翻回去）；点已翻开的那张也是翻回去
func flip(id: String) -> void:
	if id == _flip: id = ""
	if id != "":
		var t := Persona.trait_def(id)
		if t.is_empty(): return
		_group = str(t.kind)
		_hot[2] = id
	_flip = id
	_say("")
	Audio.sfx("select", 0.5, 1.15 if id != "" else 0.9)
	if id != "":
		_fill_back(id)
		# 背面从这张卡所在的位置翻出来
		if _anim():
			var c: Card = _trait_cards[id]
			_place(_back, c.position + (RC - BACK) / 2.0, 0.0, 1.0, 1.0)
			_back.scale = Vector2(0.0, RC.y / BACK.y)
	_refresh_all()

func _fill_back(id: String) -> void:
	for c in _back_box.get_children():
		_back_box.remove_child(c); c.queue_free()
	var t := Persona.trait_def(id)
	if t.is_empty(): return
	var kind := str(t.kind)
	var hd := K.hbox(10)
	var nm := K.lab(str(t.name), 22, C_INK)
	nm.add_theme_font_override("font", UI.kai_bold)
	hd.add_child(nm)
	var cl := K.lab(Persona.cost_text(t), 13, KIND_COL[kind], true)
	cl.size_flags_vertical = Control.SIZE_SHRINK_END
	hd.add_child(cl)
	_back_box.add_child(hd)
	_back_box.add_child(K.rule(Color(K.FRAME_LINE, 0.4)))
	_back_box.add_child(K.para(str(t.desc), 14, C_INK_SUB, 1.6))
	_back_box.add_child(K.para(str(t.effect), 14, C_INK_BODY, 1.6))
	var ex := Persona.exclusive_names(id)
	if ex.size(): _back_box.add_child(K.para("和「%s」不能同时有" % "」「".join(ex), 12, C_INK_DIM, 1.5))
	_back_box.add_child(K.expand(K.spacer(), 1, false, true))
	_back_msg = K.lab("", 13, C_RED, true)
	_back_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_back_msg.custom_minimum_size = Vector2(10, 20)
	_back_box.add_child(_back_msg)
	var row := K.hbox(10)
	row.alignment = BoxContainer.ALIGNMENT_END
	var b_close := K.btn("翻回去", "unflip", {}, "", 14, [14, 4, 14, 4], 36)
	b_close.focus_mode = Control.FOCUS_NONE
	_style_wuxia_btn(b_close, false)
	b_close.pressed.connect(func(): flip(""))
	row.add_child(b_close)
	var has: bool = choice.traits.has(id)
	var b_ok := K.btn("放下" if has else "收下", "take", {}, "on" if has else "primary", 15, [24, 4, 24, 4], 36)
	b_ok.focus_mode = Control.FOCUS_NONE
	_style_wuxia_btn(b_ok, not has)
	b_ok.pressed.connect(func(): take(id))
	row.add_child(b_ok)
	_back_box.add_child(row)

func _trait_block_reason(id: String) -> String:
	var tr: Array = choice.traits
	if tr.has(id): return ""
	return Persona.why_not(tr, id)

## 翻开的卡上点“收下／放下”。不行的时候卡片晃一下，卡上出一行小字
func take(id: String) -> void:
	var before: Array = (choice.traits as Array).duplicate()
	var bad := _toggle_trait(id)
	if bad != "":
		if _back_msg != null and is_instance_valid(_back_msg): _back_msg.text = bad
		_shake(_back.get_node("face"))
		return
	var c: Card = _trait_cards[id]
	if not before.has(id):
		# 收下：小签从卡上飞进“身上”栏，卡翻回去
		var from := _center_in_panel(_back)
		var to: Vector2 = panel.get_global_transform().affine_inverse() * (_stage_trait_box.get_global_transform() * Vector2(CHIP.x / 2.0, (choice.traits as Array).find(id) * 42 + CHIP.y / 2.0))
		_fly(_chip_face(id), from, to, 0.38, 1.0)
		if _chips.has(id) and _anim():
			var chip: Control = _chips[id]
			_place(chip, chip.get_meta("goal")[0] if chip.has_meta("goal") else chip.position, 0.0, 0.6, 0.0)
			_pose(chip, Vector2(0, (choice.traits as Array).find(id) * 42), 0.0, 1.0, 1.0, 0.3, 0.3)
	_flip = ""
	_refresh_all()
	_pop(c.face, 1.1)

## 收下或放下一样秉性（规则全照 Persona）。返回 "" 表示成了，否则是不行的原因
func _toggle_trait(id: String) -> String:
	var tr: Array = choice.traits
	if tr.has(id):
		var next := tr.duplicate()
		next.erase(id)
		var bad := Persona.valid_traits(next)
		if bad != "":
			_say(bad)
			Audio.sfx("blip", 0.55)
			if _trait_cards.has(id): _shake((_trait_cards[id] as Card).face)
			return bad
		choice.traits = next
		_say("")
		Audio.sfx("select", 0.55)
		_refresh_all()
		return ""
	var why := Persona.why_not(tr, id)
	if why != "":
		_say(why)
		Audio.sfx("blip", 0.55)
		if _trait_cards.has(id): _shake((_trait_cards[id] as Card).face)
		return why
	choice.traits.append(id)
	_say("")
	Audio.sfx("select", 0.55)
	_refresh_all()
	return ""

func _chip_face(id: String) -> Control:
	var t := Persona.trait_def(id)
	var kind := str(t.get("kind", "pos"))
	var col: Color = KIND_COL[kind]
	var p := Control.new()
	p.size = CHIP; p.custom_minimum_size = CHIP
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.draw.connect(func():
		var r := Rect2(Vector2.ZERO, p.size)
		var bg := Color("#ebdcb9", 0.96)
		ci_draw_poly_safe(p, _chamfer_poly(Rect2(r.position + Vector2(0, 1.5), r.size), 5.5), Color(0.22, 0.16, 0.08, 0.14))
		ci_draw_poly_safe(p, _chamfer_poly(r, 5.5), bg)
		_draw_chamfer_stroke(p, r, 5.5, Color(col, 0.65), 1.3)
		_draw_chamfer_stroke(p, r.grow(-3.0), 3.8, Color(col, 0.22), 0.9)
		var cx := 15.0; var cy := r.size.y / 2.0; var d := 4.5
		ci_draw_poly_safe(p, PackedVector2Array([Vector2(cx, cy - d), Vector2(cx + d, cy), Vector2(cx, cy + d), Vector2(cx - d, cy)]), Color(col, 0.92)))
	var l := K.lab(str(t.get("name", id)), 16, col, true)
	l.add_theme_font_override("font", UI.kai_bold)
	l.position = Vector2(26, 0); l.size = Vector2(CHIP.x - 32, CHIP.y)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p

## “身上”栏按已收下的秉性对齐：多的放上去，少的拿掉，顺序变了滑过去
func _sync_chips() -> void:
	var tr: Array = choice.traits
	for id in _chips.keys():
		if not tr.has(id):
			var gone: Control = _chips[id]
			_chips.erase(id)
			gone.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if _anim():
				_pose(gone, gone.position + Vector2(40, 0), 0.0, 0.7, 0.0, 0.22, 0.0, Tween.TRANS_CUBIC)
				get_tree().create_timer(0.3).timeout.connect(gone.queue_free)
			else:
				_stage_trait_box.remove_child(gone); gone.queue_free()
	for i in tr.size():
		var id := str(tr[i])
		var pos := Vector2(i * (CHIP.x + 14.0), 0)
		if not _chips.has(id):
			var b := Button.new()
			b.flat = true
			b.focus_mode = Control.FOCUS_NONE
			b.size = CHIP
			b.pivot_offset = CHIP / 2.0
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			for s in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
			var face := _chip_face(id)
			face.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(face)
			b.set_meta("id", id)
			b.pressed.connect(func(): flip(id))
			_stage_trait_box.add_child(b)
			_chips[id] = b
			_place(b, pos, 0.0, 0.6, 0.0)
		_pose(_chips[id], pos, 0.0, 1.0, 1.0, 0.3)

func _sync_coins() -> void:
	var tr: Array = choice.traits
	var left := Persona.trait_left(tr)
	var total := Persona.BUDGET
	for id in tr:
		var c := int(Persona.trait_def(str(id)).get("cost", 0))
		if c < 0: total -= c
	for i in MAX_COINS:
		var cn: Control = _coins[i]
		var show := i < total
		var bright := i < left
		var was: bool = cn.get_meta("bright")
		if show and was and not bright and _last_left >= 0:
			var ghost := Control.new()
			ghost.size = Vector2(26, 26)
			ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ghost.draw.connect(func(): _draw_coin(ghost, Vector2(13, 13), 11.0, true))
			var from := _center_in_panel(cn)
			_fly(ghost, from, from + Vector2(-90, 120), 0.42, 0.5)
		if was != bright:
			cn.set_meta("bright", bright)
			cn.queue_redraw()
			if bright and show and _last_left >= 0: _pop(cn, 1.5)
		_pose(cn, Vector2(488 + i * 26, 49), 0.0, 1.0 if show else 0.0, 1.0 if show else 0.0, 0.3)
	_last_left = left

func _grid_cols(kind: String) -> int:
	return 5 if _group_ids(kind).size() > 6 else 3

func _layout_traits(enter := false) -> void:
	var tr: Array = choice.traits
	var gi := 0
	for g in GROUPS:
		var kind: String = g[0]
		var pile: Card = _piles[kind]
		var open: bool = kind == _group
		var phot: bool = pile.get_meta("hot") if pile.has_meta("hot") else false
		pile.set_state(open, phot)
		_pose(pile, Vector2(58 + gi * (PILE.x + 17), 96 - (2 if open else (1 if phot else 0))), 0.0, 1.0, 1.0, 0.3)
		var ids := _group_ids(kind)
		var cols := _grid_cols(kind)
		var rows := int(ceil(ids.size() / float(cols)))
		var gap := 10.0
		var gw := cols * RC.x + (cols - 1) * gap
		var x0 := GRID_X + (GRID_W - gw) / 2.0
		var y0 := 164.0 if rows < 2 else 150.0
		for i in ids.size():
			var id: String = ids[i]
			var c: Card = _trait_cards[id]
			var has := tr.has(id)
			var blocked := not has and Persona.why_not(tr, id) != ""
			var hot: bool = _hot[2] == id and step == 2 and _flip == ""
			c.set_state(has, hot, blocked)
			var nl: Label = c.get_meta("name_lab")
			nl.add_theme_color_override("font_color", C_RED if has else (C_INK_DIM if blocked else C_INK))
			if not open:
				c.mouse_filter = Control.MOUSE_FILTER_IGNORE
				c.z_index = 0
				_pose(c, pile.position + Vector2(30, 12), -0.05, 0.86, 0.0, 0.26, 0.0, Tween.TRANS_CUBIC)
				continue
			var pos := Vector2(x0 + (i % cols) * (RC.x + gap), y0 + (i / cols) * (RC.y + 14.0))
			var scl := 1.0; var a := 0.55 if blocked else 1.0; var rot := 0.0
			if _flip == id:
				c.mouse_filter = Control.MOUSE_FILTER_IGNORE
				c.z_index = 4
				_pose(c, BACK_AT + (BACK - RC) / 2.0, 0.0, 1.0, 0.0, 0.2, 0.0, Tween.TRANS_CUBIC)
				continue
			if hot: pos.y -= 5; scl = 1.04
			c.mouse_filter = Control.MOUSE_FILTER_STOP if _flip == "" else Control.MOUSE_FILTER_IGNORE
			c.z_index = 2 if hot else 0
			var deal: bool = enter or (c.has_meta("goal") and float(c.get_meta("goal")[3]) == 0.0)
			if deal: _place(c, pile.position + Vector2(30, 12), -0.2, 0.8, 0.0)
			_pose(c, pos, rot, scl, a, 0.34, (0.03 * i + (0.1 if enter else 0.0)) if deal else 0.0)
		gi += 1
	var flipped := _flip != ""
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP if flipped else Control.MOUSE_FILTER_IGNORE
	if not _anim(): _scrim.modulate.a = 0.45 if flipped else 0.0
	elif not _scrim.has_meta("on") or _scrim.get_meta("on") != flipped:
		create_tween().tween_property(_scrim, "modulate:a", 0.45 if flipped else 0.0, 0.2)
	_scrim.set_meta("on", flipped)
	_pose_back(flipped)
	if _trait_preview != null: _trait_preview.queue_redraw()

func _pose_back(flipped: bool) -> void:
	var old = _back.get_meta("btw") if _back.has_meta("btw") else null
	if old != null and (old as Tween).is_valid():
		if _back.get_meta("bgoal") == flipped: return
		(old as Tween).kill()
	_back.set_meta("bgoal", flipped)
	_back.z_index = 5
	if not _anim():
		_back.visible = flipped
		_back.position = BACK_AT; _back.scale = Vector2.ONE; _back.modulate.a = 1.0
		return
	if flipped:
		_back.visible = true
		_back.modulate.a = 1.0
		var t := create_tween().set_parallel(true)
		t.tween_property(_back, "position", BACK_AT, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(_back, "scale", Vector2.ONE, 0.3).set_delay(0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.chain().tween_callback(_recrisp.bind(_back))
		_back.set_meta("btw", t)
	elif _back.visible:
		var t := create_tween()
		t.tween_property(_back, "scale", Vector2(0.0, 0.9), 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t.tween_callback(func(): _back.visible = false)
		_back.set_meta("btw", t)

# ───────── 收尾：小结册页（胡桃木铜角名帖风） ─────────
const SUMMARY_FRAME_B := "assets/ui/char-create/summary_frame_b.png"
const SUMMARY_FRAME_B_SM := "assets/ui/char-create/summary_frame_b_sm.png"
var _sum_frame_cache: Dictionary = {}

func _load_ui_tex(rel_path: String) -> Texture2D:
	if _sum_frame_cache.has(rel_path): return _sum_frame_cache[rel_path]
	var t := Assets.tex(rel_path)
	if t == null:
		var abs_p := ProjectSettings.globalize_path("res://" + rel_path)
		if FileAccess.file_exists(abs_p):
			var img := Image.load_from_file(abs_p)
			if img != null: t = ImageTexture.create_from_image(img)
	if t != null: _sum_frame_cache[rel_path] = t
	return t

func _nine_slice_box(rel_path: String, margin: float, modulate_col := Color.WHITE) -> StyleBoxTexture:
	var t := _load_ui_tex(rel_path)
	if t == null: return null
	var sb := StyleBoxTexture.new()
	sb.texture = t
	sb.texture_margin_left = margin
	sb.texture_margin_top = margin
	sb.texture_margin_right = margin
	sb.texture_margin_bottom = margin
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.modulate_color = modulate_col
	return sb

func _body_icon() -> Array:
	var bid := _body_set_of(choice.alloc)
	for s in BODY_SETS:
		if s.id == bid: return s.icon
	return ["nav", "attr"]

## 八角切角古风多边形（用于木牌/玉签，告别现代网页圆角矩形）
func _chamfer_poly(r: Rect2, cut: float) -> PackedVector2Array:
	var x0 := r.position.x
	var y0 := r.position.y
	var x1 := r.end.x
	var y1 := r.end.y
	return PackedVector2Array([
		Vector2(x0 + cut, y0), Vector2(x1 - cut, y0),
		Vector2(x1, y0 + cut), Vector2(x1, y1 - cut),
		Vector2(x1 - cut, y1), Vector2(x0 + cut, y1),
		Vector2(x0, y1 - cut), Vector2(x0, y0 + cut),
	])

func _draw_chamfer_stroke(ci: CanvasItem, r: Rect2, cut: float, col: Color, width := 1.2) -> void:
	var pts := _chamfer_poly(r, cut)
	pts.append(pts[0])
	ci.draw_polyline(pts, col, width, true)

## 古风切角秉性签牌（正／中／负三色，含左侧印记菱点与双线切角边框）
func _sum_trait_tag(id: String) -> Control:
	var t := Persona.trait_def(id)
	var kind := str(t.get("kind", "pos"))
	var col: Color = KIND_COL[kind]
	var is_b := true
	var text := str(t.get("name", id))
	var tw := UI.kai_bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var p := Control.new()
	p.size = Vector2(maxf(114.0, tw + 42.0), 34)
	p.custom_minimum_size = p.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.draw.connect(func():
		var r := Rect2(Vector2.ZERO, p.size)
		var bg := Color("#ebdcb9", 0.96) if is_b else Color("#f8f1df", 0.96)
		# 微弱纸张落影
		ci_draw_poly_safe(p, _chamfer_poly(Rect2(r.position + Vector2(0, 1.5), r.size), 5.5), Color(0.22, 0.16, 0.08, 0.14))
		# 主体切角底
		ci_draw_poly_safe(p, _chamfer_poly(r, 5.5), bg)
		# 外切角细框 + 内极淡复线
		_draw_chamfer_stroke(p, r, 5.5, Color(col, 0.72 if is_b else 0.58), 1.3)
		_draw_chamfer_stroke(p, r.grow(-3.0), 3.8, Color(col, 0.22), 0.9)
		# 左侧古风菱形印记（区分长处／有得有失／短处）
		var cx := 14.0
		var cy := r.size.y / 2.0
		var d := 4.5
		ci_draw_poly_safe(p, PackedVector2Array([
			Vector2(cx, cy - d), Vector2(cx + d, cy),
			Vector2(cx, cy + d), Vector2(cx - d, cy)]), Color(col, 0.92)))
	var l := K.lab(text, 16, col, true)
	l.add_theme_font_override("font", UI.kai_bold)
	l.position = Vector2(24, 0); l.size = Vector2(p.size.x - 30, p.size.y)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p

func ci_draw_poly_safe(ci: CanvasItem, pts: PackedVector2Array, col: Color) -> void:
	ci.draw_colored_polygon(pts, col)

## 五维筋骨罗盘（水墨五边形雷达图 + 数值标签）
func _draw_radar(ci: CanvasItem, center: Vector2, radius: float, vals: Dictionary, plus: Dictionary, is_b: bool) -> void:
	var keys := Persona.KEYS # ["str", "con", "agi", "wil", "wis"]
	var n := keys.size()
	var max_v := 6.0
	var grid_col := Color("#7a5a36", 0.34) if is_b else Color("#6e5f47", 0.28)
	var axis_col := Color("#7a5a36", 0.28) if is_b else Color("#6e5f47", 0.22)
	var fill_col := Color("#a8352a", 0.24) if is_b else Color("#3c5a63", 0.22)
	var stroke_col := Color("#8f2b21", 0.88) if is_b else Color("#2e4850", 0.86)

	# 1. 背景极淡宣纸罗盘圆晕
	ci.draw_circle(center, radius + 4.0, Color("#efe4c8", 0.42) if is_b else Color("#e9dfc8", 0.32))
	ci.draw_arc(center, radius + 4.0, 0, TAU, 48, Color(grid_col, 0.22), 1.0, true)

	# 2. 三层同心五边形网格（2, 4, 6）
	for ring in [0.333, 0.666, 1.0]:
		var pts := PackedVector2Array()
		for i in n:
			var ang := -PI / 2.0 + TAU * float(i) / float(n)
			pts.append(center + Vector2(cos(ang), sin(ang)) * (radius * ring))
		pts.append(pts[0])
		ci.draw_polyline(pts, Color(grid_col, 0.42 if ring == 1.0 else 0.24), 1.2 if ring == 1.0 else 0.9, true)

	# 3. 五条轴线 + 中心朱砂点
	for i in n:
		var ang := -PI / 2.0 + TAU * float(i) / float(n)
		ci.draw_line(center, center + Vector2(cos(ang), sin(ang)) * radius, axis_col, 1.0, true)
	ci.draw_circle(center, 2.2, Color(C_RED, 0.55))

	# 4. 角色实际数值多边形
	var data_pts := PackedVector2Array()
	for i in n:
		var k: String = keys[i]
		var v := clampf(float(vals.get(k, 2)), 0.8, 7.0)
		var r_len := radius * minf(v / max_v, 1.08)
		var ang := -PI / 2.0 + TAU * float(i) / float(n)
		data_pts.append(center + Vector2(cos(ang), sin(ang)) * r_len)
	ci.draw_colored_polygon(data_pts, fill_col)
	var closed := data_pts.duplicate()
	closed.append(data_pts[0])
	ci.draw_polyline(closed, stroke_col, 2.0, true)

	# 5. 顶点墨珠 + 外围标签与数值
	for i in n:
		var k: String = keys[i]
		var v := int(vals.get(k, 2))
		var d := int(plus.get(k, 0))
		var pt := data_pts[i]
		var dot_col := C_GREEN if d > 0 else (C_RED if d < 0 else stroke_col)
		ci.draw_circle(pt, 4.2, Color("#fbf5e6"))
		ci.draw_circle(pt, 3.0, dot_col)

		var ang := -PI / 2.0 + TAU * float(i) / float(n)
		var dir := Vector2(cos(ang), sin(ang))
		var lbl_pos := center + dir * (radius + 24.0)
		var name_str: String = STAT_LABEL[k]
		var num_str := str(v) + ("+" if d > 0 else ("-" if d < 0 else ""))
		var full_w := UI.song_bold.get_string_size(name_str + " " + num_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var draw_x := lbl_pos.x - full_w / 2.0
		if i == 1 or i == 2: draw_x = lbl_pos.x - 10.0 # 右侧两项微向右展开
		elif i == 3 or i == 4: draw_x = lbl_pos.x - full_w + 10.0 # 左侧两项微向左展开
		var draw_y := lbl_pos.y + 5.0
		if i == 0: draw_y = lbl_pos.y + 2.0
		elif i == 2 or i == 3: draw_y = lbl_pos.y + 10.0
		ci.draw_string(UI.song, Vector2(draw_x, draw_y), name_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, C_INK_BODY)
		var nw := UI.song.get_string_size(name_str + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var val_col := C_GREEN if d > 0 else (C_RED if d < 0 else (C_RED if v >= 5 else C_INK))
		ci.draw_string(UI.song_bold, Vector2(draw_x + nw, draw_y), str(v), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, val_col)

## 竖排朱红小印
func _draw_vertical_seal(ci: CanvasItem, r: Rect2, text: String, fs := 12) -> void:
	ci.draw_rect(r, Color("#b23a2c"))
	ci.draw_rect(r.grow(-2.0), Color("#f3d9c8", 0.85), false, 1.0)
	var step_y := (r.size.y - 8.0) / float(maxi(1, text.length()))
	var y := r.position.y + 4.0 + step_y * 0.78
	for ch in text:
		var cw := UI.song_bold.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		ci.draw_string(UI.song_bold, Vector2(r.position.x + (r.size.x - cw) / 2.0, y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#fbeee2"))
		y += step_y

func _build_step_summary(root: Control) -> void:
	# 收尾江湖名帖：直接落在中央宣纸画卷内，右侧萧白由常驻立绘舞台呈现
	_sum_box = Control.new()
	_sum_box.size = SCROLL_SIZE
	_sum_box.pivot_offset = _sum_box.size / 2.0
	_sum_box.position = Vector2.ZERO
	_sum_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_sum_box)
	confirm_layer = null

func _rebuild_summary() -> void:
	for c in _sum_box.get_children():
		_sum_box.remove_child(c); c.queue_free()
	_sum_rows.clear()
	_sum_box.queue_redraw()
	if _scroll_frame != null: _scroll_frame.queue_redraw()
	var tp_id := str(choice.get("temper", ""))
	var is_b := true

	var tp := Persona.temper(tp_id) if tp_id != "" else {}
	var tname := NO_TEMPER_NAME if tp_id == "" else str(tp.get("name", ""))
	var tdesc := NO_TEMPER_DESC if tp_id == "" else str(tp.get("desc", ""))
	var knack := "顺其自然，不偏不倚，凡事留三分余地。" if tp_id == "" else str(tp.get("knack", ""))
	var up_names: Array = tp.get("up_names", [])
	var down_names: Array = tp.get("down_names", [])

	var pad_x := 64.0 if is_b else 58.0
	var pad_top := 54.0 if is_b else 46.0
	var inner_w := SCROLL_SIZE.x - pad_x * 2.0

	# ── 1. 题头区：水墨笔触衬底 + 楷书大名 + 朱红名章 + 性情印匾 + 云纹水墨横线 ──
	var head := Control.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.position = Vector2(pad_x, pad_top)
	head.size = Vector2(inner_w, 76.0)
	head.draw.connect(func():
		var wash := K._tex(K.KIT_DIR + "wash.png")
		if wash:
			head.draw_texture_rect(wash, Rect2(-8, 12, 260, 42), false, Color(0.85, 0.78, 0.65, 0.55) if is_b else Color(1, 1, 1, 0.75))
		_draw_vertical_seal(head, Rect2(106, 8, 22, 36), "萧白", 11)
		var plaque_txt := tdesc
		var pw := 0.0
		for ch in plaque_txt: pw += UI.song.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 3.0
		pw += 26.0
		var pr := Rect2(Vector2(inner_w - pw - 4.0, 10.0), Vector2(pw, 30.0))
		head.draw_rect(pr, C_RED if is_b else Color("#f6eedb"))
		head.draw_rect(pr, C_RED, false, 1.6)
		head.draw_rect(pr.grow(-3.0), Color("#f3d9c8", 0.8) if is_b else Color(C_RED, 0.72), false, 0.8)
		var px := pr.position.x + 13.0
		for ch in plaque_txt:
			head.draw_string(UI.song_bold, Vector2(px, pr.get_center().y + 16.0 * 0.36), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#fbeee2") if is_b else C_RED)
			px += UI.song.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 3.0
		var div := K._tex(K.KIT_DIR + "divider.png")
		if div:
			var dh := clampf(inner_w * div.get_height() / div.get_width(), 12.0, 18.0)
			head.draw_texture_rect(div, Rect2(0, 58, inner_w, dh), false, Color(0.62, 0.48, 0.32, 0.75) if is_b else Color(1, 1, 1, 0.85))
		else:
			Paint.grad(head, Rect2(0, 64, inner_w, 1.5), [[0.0, Color(K.FRAME_LINE, 0.5)], [1.0, Color(K.FRAME_LINE, 0.0)]], true))
	var nl := K.lab("萧白", 42, C_INK, true, 6)
	nl.add_theme_font_override("font", UI.kai_bold)
	nl.position = Vector2(2, 0); nl.size = Vector2(106, 52)
	head.add_child(nl)
	_hero_sub_lab = K.lab("异乡来客 · " + tname, 16, Color("#4a3b28"), false, 2)
	_hero_sub_lab.add_theme_font_override("font", UI.kai)
	_hero_sub_lab.position = Vector2(142, 22); _hero_sub_lab.size = Vector2(260, 26)
	head.add_child(_hero_sub_lab)
	_sum_box.add_child(head)
	_sum_rows.append(head)

	# ── 2. 中段双栏核心档案区（左：性情处世＋筋骨底子 ｜ 中：云纹竖线 ｜ 右：五维筋骨罗盘） ──
	var mid_y := pad_top + 86.0
	var mid_h := 312.0
	var left_w := inner_w * 0.50
	var mid := Control.new()
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid.position = Vector2(pad_x, mid_y)
	mid.size = Vector2(inner_w, mid_h)
	var st := Persona.start_st(choice)
	var plus := {}
	for k in Persona.KEYS: plus[k] = Persona.trait_stat(choice.traits, k)
	mid.draw.connect(func():
		K.sect_mark(mid, Vector2(0, 6), "性情", 18)
		Paint.grad(mid, Rect2(0, 178, left_w - 18.0, 1.0), [[0.0, Color(K.FRAME_LINE, 0.35)], [0.8, Color(K.FRAME_LINE, 0.16)], [1.0, Color(K.FRAME_LINE, 0.0)]], true)
		K.sect_mark(mid, Vector2(0, 194), "筋骨", 18)
		var dv := K._tex(K.KIT_DIR + "divider_v.png")
		if dv:
			var dw := clampf(mid_h * dv.get_width() / dv.get_height(), 12.0, 18.0)
			mid.draw_texture_rect(dv, Rect2(left_w - 8.0, 8.0, dw, mid_h - 18.0), false, Color(0.62, 0.48, 0.32, 0.7) if is_b else Color(1, 1, 1, 0.78))
		var rc := Vector2(left_w + (inner_w - left_w) * 0.53, mid_h * 0.50)
		_draw_radar(mid, rc, 94.0 if is_b else 98.0, st, plus, is_b))
	_sum_box.add_child(mid)
	_sum_rows.append(mid)

	var t_name_lab := K.lab(tname, 24, C_INK, true)
	t_name_lab.add_theme_font_override("font", UI.kai_bold)
	t_name_lab.position = Vector2(74, 4); t_name_lab.size = Vector2(left_w - 86, 30)
	mid.add_child(t_name_lab)

	var knack_lab := K.para(knack, 14, C_INK_BODY, 1.6, 3)
	knack_lab.position = Vector2(4, 46); knack_lab.size = Vector2(left_w - 22, 68)
	mid.add_child(knack_lab)

	var rel_y := 118.0
	if up_names.size() > 0:
		var up_l := K.lab("● 亲近：" + "、".join(up_names), 13, C_GREEN)
		up_l.position = Vector2(4, rel_y); up_l.size = Vector2(left_w - 22, 22)
		up_l.clip_text = true
		mid.add_child(up_l)
		rel_y += 24.0
	if down_names.size() > 0:
		var dn_l := K.lab("● 生分：" + "、".join(down_names), 13, C_WARN)
		dn_l.position = Vector2(4, rel_y); dn_l.size = Vector2(left_w - 22, 22)
		dn_l.clip_text = true
		mid.add_child(dn_l)

	var b_ic_spec := _body_icon()
	var b_ic := K.painted(str(b_ic_spec[0]), str(b_ic_spec[1]), 46)
	b_ic.position = Vector2(6, 234)
	mid.add_child(b_ic)
	var b_name := K.lab(_body_name(), 24, C_INK, true)
	b_name.add_theme_font_override("font", UI.kai_bold)
	b_name.position = Vector2(62, 232); b_name.size = Vector2(left_w - 78, 30)
	mid.add_child(b_name)
	var best_v := 0
	for k in Persona.KEYS: best_v = maxi(best_v, int(st.get(k, 0)))
	var best_names := []
	for k in Persona.KEYS:
		if int(st.get(k, 0)) == best_v: best_names.append(STAT_LABEL[k])
	var best_txt := "五项均衡" if best_names.size() >= 4 else "尤擅 " + "、".join(best_names) + "（%d）" % best_v
	var b_sub := K.lab(best_txt, 14, C_INK_SUB)
	b_sub.position = Vector2(62, 266); b_sub.size = Vector2(left_w - 78, 22)
	mid.add_child(b_sub)

	# ── 3. 底段「秉性 · 身负奇能」卷签区 ──
	var bot_y := mid_y + mid_h + 12.0
	var bot := Control.new()
	bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot.position = Vector2(pad_x, bot_y)
	bot.size = Vector2(inner_w, 120.0)
	bot.draw.connect(func():
		var div2 := K._tex(K.KIT_DIR + "divider.png")
		if div2:
			var dh := clampf(inner_w * div2.get_height() / div2.get_width(), 10.0, 14.0)
			bot.draw_texture_rect(div2, Rect2(0, -6, inner_w, dh), false, Color(0.62, 0.48, 0.32, 0.55) if is_b else Color(1, 1, 1, 0.65))
		K.sect_mark(bot, Vector2(0, 22), "秉性", 18))
	if (choice.traits as Array).is_empty():
		var none := K.lab("素身入世，暂无奇癖", 15, C_INK_SUB)
		none.add_theme_font_override("font", UI.kai)
		none.position = Vector2(74, 24); none.size = Vector2(240, 24)
		bot.add_child(none)
	else:
		var tx := 74.0
		var ty := 18.0
		for id in choice.traits:
			var tag := _sum_trait_tag(str(id))
			if tx + tag.size.x > inner_w and tx > 74.0:
				tx = 74.0
				ty += 42.0
			tag.position = Vector2(tx, ty)
			bot.add_child(tag)
			tx += tag.size.x + 12.0
	_sum_box.add_child(bot)
	_sum_rows.append(bot)

func _layout_summary(enter := false, delay := 0.0) -> void:
	if not enter: return
	for i in _sum_rows.size():
		var n: Control = _sum_rows[i]
		var pos: Vector2 = n.position
		if n.has_meta("home"): pos = n.get_meta("home")
		n.set_meta("home", pos)
		_place(n, pos + (Vector2(-30, 0) if i == 0 else Vector2(36, 0)), 0.0, 1.0, 0.0)
		_pose(n, pos, 0.0, 1.0, 1.0, 0.36, delay + 0.12 + 0.07 * i, Tween.TRANS_CUBIC)

# ───────── 状态 → 画面 ─────────
func _say(msg: String) -> void:
	if _live == null: return
	_live.text = msg
	if msg != "": _pop(_live, 1.08)

func _hover(s: int, id: String, on: bool) -> void:
	if on:
		_hot[s] = id; _zone = "cards"
	elif _hot[s] == id: _hot[s] = NONE
	if s == step: _layout_step(s)

func _refresh_all() -> void:
	_refresh_temper_detail()
	_sync_chips()
	_sync_coins()
	if _hero3 != null:
		var tex := _load_ui_tex(HERO_BUST)
		if _hero3.tex != tex:
			_hero3.set_tex(tex)
			if _anim():
				_hero3.modulate.a = 0.3
				create_tween().tween_property(_hero3, "modulate:a", 1.0, 0.3)
	_refresh_slots()
	_rebuild_summary()
	_refresh_buttons()
	for s in 3: _layout_step(s)

func _refresh_slots() -> void:
	var vals := ["", "", "", "江湖名帖"]
	if picked[0]: vals[0] = NO_TEMPER_NAME if str(choice.temper) == "" else str(Persona.temper(str(choice.temper)).get("name", ""))
	if picked[1] and Persona.alloc_left(choice.alloc) == 0: vals[1] = _body_name()
	if picked[2]:
		var n := (choice.traits as Array).size()
		vals[2] = "无" if n == 0 else ("%s" % str(Persona.trait_def(str(choice.traits[0])).get("name", "")) if n == 1 else "%s 等 %d 样" % [str(Persona.trait_def(str(choice.traits[0])).get("name", "")), n])
	for i in _slots.size():
		var e: Dictionary = _slots[i]
		var active := i == step
		var txt: String = vals[i] if vals[i] != "" else "未定"
		var lab: Label = e.val
		if lab.text != txt:
			lab.text = txt
			if vals[i] != "" and i < 3: _pop(lab, 1.12)
		(e.key as Label).add_theme_color_override("font_color", C_INK if active else Color("#ebd9b5"))
		lab.add_theme_color_override("font_color", (C_RED if active else Color("#d8be8f")) if vals[i] != "" else (C_INK_SUB if active else Color("#8a7d68")))
		var btn: Button = e.btn
		var target_pos := Vector2(12 + (10 if active else 0), 182 + i * 86)
		_pose(btn, target_pos, 0.0, 1.0, 1.0, 0.24, 0.0, Tween.TRANS_CUBIC)
		if e.has("bg"): (e.bg as Control).queue_redraw()

func _refresh_buttons() -> void:
	_b_next.text = "启程 · 动身" if step == 3 else "下一步"
	_b_prev.visible = step > 0
	if _zone == "next": _b_next.grab_focus()
	elif _b_next.has_focus(): _b_next.release_focus()

func _layout_step(s: int, enter := false) -> void:
	match s:
		0: _layout_temper(enter)
		1: _layout_body(enter)
		2: _layout_traits(enter)
		3: _layout_summary(enter)

## 整页滑走再滑入：当前步在中央画卷正中
func _layout_roots(instant := false, delay := 0.0) -> void:
	var stride := SCROLL_SIZE.x + 32.0
	for i in roots.size():
		var r: Control = roots[i]
		var pos := Vector2((i - step) * stride, 0)
		if instant and _anim(): _place(r, pos, 0.0, 1.0, 1.0 if i == step else 0.0)
		_pose(r, pos, 0.0, 1.0, 1.0 if i == step else 0.0, 0.42, delay, Tween.TRANS_CUBIC)

## 进场：卡片从场外一张张落位
func _enter_fx(s: int, delay := 0.0) -> void:
	if s == 3: _layout_summary(true, delay)
	else: _layout_step(s, true)

# ───────── 换步 ─────────
func go_step(to: int) -> void:
	to = clampi(to, 0, 3)
	if to == step: return
	if to > step:
		# 往后走：中间每一步都得是定好的
		for s in range(step, to):
			var bad := _step_block(s)
			if bad != "":
				if s != step: _jump(s)
				_say(bad)
				Audio.sfx("blip", 0.55)
				_shake_step(s)
				return
			if s == 2: picked[2] = true
	var from := step
	if to > from: _fly_to_slot(from)
	_jump(to)

func _jump(to: int, delay := 0.0) -> void:
	_dir = 1 if to >= step else -1
	step = to
	_zone = "cards"
	_flip = ""
	_hot = [NONE, NONE, NONE]
	confirm_layer = _sum_box if step == 3 else null
	Audio.sfx("whoosh", 0.5, 1.2)
	_refresh_all()
	_layout_roots(false, delay)
	_enter_fx(step, delay)

func next_step() -> void:
	if step == 3: _commit_start()
	else: go_step(step + 1)

func prev_step() -> void:
	if step > 0: go_step(step - 1)

## 这一步还不能往下走的原因（"" 表示可以）
func _step_block(s: int) -> String:
	match s:
		0:
			if not picked[0]: return "先挑一张性情"
		1:
			var left := Persona.alloc_left(choice.alloc)
			if left == 0: return ""
			return "先挑一套筋骨"
		2:
			return Persona.valid_traits(choice.traits)
	return ""

func _shake_step(s: int) -> void:
	match s:
		0:
			for id in _temper_cards: _shake((_temper_cards[id] as Card).face)
		1:
			for id in _body_cards: _shake((_body_cards[id] as Card).face)

## 往下一步时，这一步定下的东西缩成小签飞进顶部“已定”小栏
func _fly_to_slot(s: int) -> void:
	if s > 2 or not _anim(): return
	var from := Vector2(640, 330)
	var text := ""
	match s:
		0:
			var c: Card = _temper_cards.get(str(choice.temper))
			if c: from = _center_in_panel(c)
			text = NO_TEMPER_NAME if str(choice.temper) == "" else str(Persona.temper(str(choice.temper)).get("name", ""))
		1:
			var sid := _body_set_of(choice.alloc)
			if sid != "": from = _center_in_panel(_body_cards[sid])
			text = _body_name()
		2:
			from = _center_in_panel(_stage_trait_box)
			text = "%d 样" % (choice.traits as Array).size()
	var slot: Button = _slots[s].btn
	_fly(_tag(text, C_RED, 16), from, _center_in_panel(slot) + Vector2(-30, 8), 0.42, 0.85)

func _do_plain() -> void:
	choice = Persona.blank()
	picked = [true, true, true]
	_flip = ""
	_say("")
	Audio.sfx("select", 0.55)
	if step == 3: _refresh_all(); _layout_summary(true)
	else: _jump(3)

func _do_roll(rng: RandomNumberGenerator = null) -> void:
	if rng == null:
		rng = RandomNumberGenerator.new(); rng.randomize()
	choice = Persona.roll(rng)
	picked = [true, true, true]
	# 随缘也落在现成底子上：筋骨不让玩家自己拨
	var _bs: Dictionary = BODY_SETS[rng.randi() % BODY_SETS.size()]
	choice.alloc = (_bs.alloc as Dictionary).duplicate()
	_flip = ""
	_say("")
	Audio.sfx("whoosh", 0.65, 1.2)
	var d := _play_shuffle()
	if step == 3: _refresh_all(); _layout_summary(true, d)
	else: _jump(3, d)

## 洗牌：一叠卡背在中间散开、收拢、再抹开。纯演出，状态早已定好；点一下就跳过。返回演出时长
func _play_shuffle() -> float:
	if _shuffle != null and is_instance_valid(_shuffle): _shuffle.queue_free()
	_shuffle = null
	if not _anim(): return 0.0
	var ov := Control.new()
	ov.size = panel.size
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	ov.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed: ov.queue_free())
	fx.add_child(ov)
	_shuffle = ov
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var n := 9
	var ctr := Vector2(640, 360) - RC / 2.0
	var t := ov.create_tween().set_parallel(true)
	for i in n:
		var c := Control.new()
		c.size = RC
		c.pivot_offset = RC / 2.0
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.draw.connect(func():
			var r := Rect2(Vector2.ZERO, RC)
			var sbx := K.sb(Color("#efe4c9"), Color("#8a5a2a", 0.8), [1, 1, 1, 1], 6)
			sbx.shadow_color = Color(0.22, 0.16, 0.08, 0.2); sbx.shadow_size = 5; sbx.shadow_offset = Vector2(0, 2)
			c.draw_style_box(sbx, r)
			c.draw_rect(r.grow(-7), Color(C_RED, 0.55), false, 1.2)
			c.draw_rect(r.grow(-11), Color(K.FRAME_LINE, 0.4), false, 1.0)
			var q := Rect2(RC / 2.0 - Vector2(11, 11), Vector2(22, 22))
			c.draw_rect(q, Color("#b23a2c")); c.draw_rect(q.grow(-3), Color("#f3d9c8"), false, 1.0))
		c.position = ctr + Vector2(0, 260)
		c.modulate.a = 0.0
		ov.add_child(c)
		var side := -1.0 if i % 2 == 0 else 1.0
		var k := i - (n - 1) / 2.0
		# 落到中间 → 左右分两摞 → 交错收拢 → 一字抹开 → 收走
		t.tween_property(c, "position", ctr + Vector2(k * 2.0, -k * 1.5), 0.22).set_delay(0.012 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(c, "modulate:a", 1.0, 0.12).set_delay(0.012 * i)
		t.tween_property(c, "position", ctr + Vector2(side * 150 + rng.randf_range(-8, 8), rng.randf_range(-10, 10)), 0.2).set_delay(0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(c, "rotation", side * 0.22 + rng.randf_range(-0.08, 0.08), 0.2).set_delay(0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(c, "position", ctr + Vector2(k * 2.0, -k * 1.5), 0.2).set_delay(0.48 + 0.016 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(c, "rotation", 0.0, 0.2).set_delay(0.48 + 0.016 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(c, "position", ctr + Vector2(k * 66, absf(k) * 6.0), 0.22).set_delay(0.76).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(c, "rotation", k * 0.05, 0.22).set_delay(0.76).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(c, "position:y", ctr.y - 300, 0.26).set_delay(1.02 + 0.014 * i).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		t.tween_property(c, "modulate:a", 0.0, 0.2).set_delay(1.08 + 0.014 * i)
	t.chain().tween_callback(ov.queue_free)
	return 0.95

## 返回标题页
func _quit() -> void:
	Audio.sfx("menu_close", 0.6)
	done.emit(null)

## Esc／右键：先翻回卡、再收起“自己分”，然后才是上一步；第一步再按就回标题页
func _cancel() -> void:
	if _shuffle != null and is_instance_valid(_shuffle):
		_shuffle.queue_free(); _shuffle = null
		return
	if step == 2 and _flip != "":
		flip(""); return
	if step > 0:
		prev_step(); return
	_quit()

func _commit_start() -> void:
	var bad := Persona.valid(choice)
	if bad != "":
		_say(bad)
		Audio.sfx("blip", 0.55)
		_shake(_sum_box)
		return
	Audio.sfx("chime", 0.65)
	if not _anim():
		done.emit(Persona.normalized(choice)); return
	# 确认：册页轻轻一按再放大淡出
	set_process_input(false)
	var t := create_tween()
	t.tween_property(_sum_box, "scale", Vector2(0.97, 0.97), 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(_sum_box, "scale", Vector2(1.04, 1.04), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(panel, "modulate:a", 0.0, 0.26).set_delay(0.08)
	t.tween_callback(func(): done.emit(Persona.normalized(choice)))

# ───────── 静止时的轻微动静 ─────────
func _process(delta: float) -> void:
	if not _anim(): return
	_t += delta
	# 选中的卡很轻地浮动
	for id in _temper_cards:
		var c: Card = _temper_cards[id]
		c.face.position.y = sin(_t * 1.7) * 3.0 if (c.on and step == 0) else lerpf(c.face.position.y, 0.0, minf(1.0, delta * 8.0))
	for id in _body_cards:
		var c: Card = _body_cards[id]
		c.face.position.y = sin(_t * 1.7) * 3.0 if (c.on and step == 1) else lerpf(c.face.position.y, 0.0, minf(1.0, delta * 8.0))
	if _back != null and _back.visible: _back.get_node("face").position.y = sin(_t * 1.5) * 2.0
	# 梅竹极慢地摆
	for i in _decos.size():
		(_decos[i] as Control).rotation = sin(_t * (0.5 + i * 0.13) + i * 1.7) * 0.012

# ───────── 键盘与右键 ─────────
func _move_hot(dx: int, dy: int) -> void:
	if _zone == "next":
		if dy < 0: _zone = "cards"; _refresh_buttons(); _layout_step(step)
		return
	match step:
		0, 1:
			if dy > 0:
				_zone = "next"; _refresh_buttons(); return
			var ids: Array = _temper_ids if step == 0 else BODY_SETS.map(func(s): return s.id)
			var i := ids.find(_hot[step])
			if i < 0:
				var cur: String = str(choice.temper) if step == 0 else _body_set_of(choice.alloc)
				i = ids.find(cur) if picked[step] else -1
				i = (0 if dx > 0 else ids.size() - 1) if i < 0 else clampi(i + dx, 0, ids.size() - 1)
			else: i = clampi(i + dx, 0, ids.size() - 1)
			_hot[step] = ids[i]
			_layout_step(step)
		2:
			if _flip != "": return
			var ids := _group_ids(_group)
			var cols := _grid_cols(_group)
			var i := ids.find(_hot[2])
			if i < 0: i = 0
			else:
				if dy > 0 and i + cols >= ids.size() and i / cols == (ids.size() - 1) / cols:
					_zone = "next"; _hot[2] = NONE; _refresh_buttons(); _layout_step(2); return
				i = clampi(i + dx + dy * cols, 0, ids.size() - 1)
			_hot[2] = ids[i]
			_layout_step(2)
		3:
			pass

func _enter_key() -> void:
	if _zone == "next" or step == 3:
		next_step(); return
	match step:
		0:
			if _hot[0] != NONE: _click_temper(_hot[0])
			elif picked[0]: next_step()
			else: _hot[0] = _temper_ids[0]; _layout_step(0)
		1:
			if _hot[1] != NONE: _click_body(_hot[1])
			elif picked[1]: next_step()
			else: _hot[1] = BODY_SETS[0].id; _layout_step(1)
		2:
			if _flip != "": take(_flip)
			elif _hot[2] != NONE: flip(_hot[2])
			else: _zone = "next"; _refresh_buttons()

func _input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
		get_viewport().set_input_as_handled()
		_cancel()
		return
	if not (ev is InputEventKey) or not ev.pressed: return
	if ev.ctrl_pressed or ev.meta_pressed or ev.alt_pressed: return
	var vp := get_viewport()
	var k: int = ev.keycode
	match k:
		KEY_ESCAPE:
			vp.set_input_as_handled()
			if not ev.echo: _cancel()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			vp.set_input_as_handled()
			if not ev.echo: _enter_key()
		KEY_LEFT, KEY_A:
			vp.set_input_as_handled(); _move_hot(-1, 0)
		KEY_RIGHT, KEY_D:
			vp.set_input_as_handled(); _move_hot(1, 0)
		KEY_UP, KEY_W:
			vp.set_input_as_handled(); _move_hot(0, -1)
		KEY_DOWN, KEY_S:
			vp.set_input_as_handled(); _move_hot(0, 1)
		KEY_Q, KEY_E:
			vp.set_input_as_handled()
			if step == 2 and not ev.echo:
				var kinds := GROUPS.map(func(g): return g[0])
				var i := clampi(kinds.find(_group) + (-1 if k == KEY_Q else 1), 0, kinds.size() - 1)
				open_group(kinds[i])
				_hot[2] = _group_ids(_group)[0]
				_layout_step(2)
