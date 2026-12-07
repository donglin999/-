extends RefCounted
## 装备页。对应原版 js/qihe-jianghu-ui.js 的 equipPage / equipNumbers / equipList / renderEquipList / bindEquipment /
## wearEquipment / doubleClick，click 分支 equipSlot / equipPick / equipCategory / equipRemove，onKey 的 Enter 穿戴。
## 样式照 qihe-jianghu-ui.css 的 .qj-equip-v3（三栏 29fr / 31fr / 40fr，gap 18px，padding 16px 2.5%）。

const K := preload("res://scripts/menu/kit.gd")
const PS := preload("res://scripts/menu/page_skill.gd")
const PB := preload("res://scripts/menu/page_bag.gd")
const PP := preload("res://scripts/menu/page_party.gd")
const SLOT_LABEL := {"weapon": "兵器", "armor": "护具", "acc": "佩饰"}
const TYPES := ["all", "刀", "剑", "拳", "棍", "暗器", "音律"]

## equipList()
static func equip_list(m) -> Array:
	var list := QJModel.inventory(QJModel.current(), {"category": "装备", "search": m.s.equipSearch, "sort": m.s.equipSort})
	if m.s.equipCategory != "all": list = list.filter(func(k): return k.slot == m.s.equipCategory)
	if m.s.equipType != "all":
		list = list.filter(func(k):
			var w = DB.ITEMS.get(k.id, {}).get("weapon")
			return w != null and Stats.weapon_type(w.get("kind")) == m.s.equipType)
	return list

static func build(m, v: Dictionary) -> Control:
	if m.s.slot == null: m.s.slot = "weapon"
	# 2026-11-06 重设计（preview-v3 装备页）：人物数值 / 穿戴 / 包裹装备 三块题签面板；人物切换在外壳左列
	var root := K.margin(10, 24, 30, 14)
	var row := K.hbox(16)
	root.add_child(row)
	var a := K.titled("人物数值", _numbers(m, v)); K.expand(a, 330, true, true); row.add_child(a)
	var b := K.titled("穿戴", _person(m, v)); K.expand(b, 330, true, true); row.add_child(b)
	var c := K.titled("包裹装备", _bench(m)); K.expand(c, 470, true, true); row.add_child(c)
	return root

# ───────── 左栏 .qj-equip-numbers ─────────
static func _numbers(m, v: Dictionary) -> Control:
	var sc := K.scroll()
	var col := K.vbox(2)
	K.expand(col)
	sc.add_child(col)
	var h := K.hbox(10)
	h.add_child(K.lab(v.name, 22, K.INK, true, 4))
	var lv := K.lab("%s级 · %s" % [v.level if v.level else 1, v.role if v.role else "江湖同伴"], 13, Color("#5d5340")); lv.size_flags_vertical = Control.SIZE_SHRINK_END
	h.add_child(lv)
	col.add_child(h)
	var vt := K.vitals(v, true, 13); vt.add_theme_constant_override("separation", 4)
	var vm := K.margin(0, 2, 10, 2); vm.add_child(vt)
	col.add_child(vm)
	if v.get("relationship"):
		col.add_child(K.lab("♡ %s %s/100  当前阶段上限 %s" % [v.relationship.stage, v.relationship.score, v.relationship.get("cap", "")], 13))
	var st: Dictionary = v.derived.get("st", v.stats) if v.derived.get("st") else v.stats
	var main_rows := []
	for k in PP.DERIVED_LABEL: main_rows.append([k, PP.DERIVED_LABEL[k], v.derived.get(k, 0)])
	for k in m.STAT_LABEL: main_rows.append([k, m.STAT_LABEL[k], st.get(k, 0)])
	col.add_child(_grid(main_rows))
	col.add_child(_sec("兵器专精"))
	var zy := []
	for k in ["刀", "剑", "拳", "棍", "暗器", "音律"]: zy.append([k, k, v.zy.get(k, 0)])
	col.add_child(_grid(zy, 3))
	col.add_child(_sec("技艺"))
	col.add_child(_grid([["yi", "医术", v.ji.get("yi", 0)], ["du", "毒术", v.ji.get("du", 0)], ["shi", "武学常识", v.ji.get("shi", 0)]]))
	return sc

static func _sec(t: String) -> Control:
	var p := K.panel(Color(0, 0, 0, 0), Color(K.FRAME_LINE, 0.4), [0, 1, 0, 0], [0, 5, 0, 1])
	p.add_child(K.lab(t, 13, K.INK, true, 2))
	return p

## 小图标数值表：图标 22、文字 13
static func _grid(rows: Array, cols := 2) -> Control:
	var g := K.grid(cols, 12, 2)
	for r in rows:
		var line := K.hbox(5)
		line.custom_minimum_size.y = 23
		K.expand(line)
		line.add_child(K.numeric(r[0], 22))
		var l := K.lab(r[1], 13); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(K.expand(l))
		var n := K.lab(str(r[2]) + ("%" if r[0] in ["crit", "dodge", "block"] else ""), 13, K.INK, true)
		n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(n)
		g.add_child(line)
	return g

# ───────── 中栏「穿戴」：三件穿戴卡 + 装备合计 + 换装比较 ─────────
# 2026-11-17 用户试玩：“队伍里面已经有立绘了，装备这里似乎不需要立绘了，看下用什么去补充吧”
# 立绘去掉，换成：三个部位各一张信息卡（名、品级、数值、说明；没穿的提示怎么穿），下面是三件加起来的合计（和左栏人物数值对得上），
# 最下面是“换上右边这件会怎样”的比较（悬停或点选右侧装备时更新，绿升红降）。卡片是淡墨底、细线分隔，不画方框表格。
## 数据表读进来的数是小数型（4.0），显示时整数不带小数点
static func _n(x) -> String:
	return str(int(x)) if typeof(x) == TYPE_FLOAT and x == floorf(x) else str(x)

static func _fx_text(fx: Dictionary) -> Array:
	var out := []
	for k in QJModel.MN_FXN:
		var n = fx.get(k, 0)
		if n: out.append("%s %s%s%s" % [QJModel.MN_FXN[k], "+" if n > 0 else "", _n(n), "%" if QJModel.MN_PCT.has(k) else ""])
	return out

static func _person(m, v: Dictionary) -> Control:
	var sc := K.scroll()
	var col := K.vbox(6)
	K.expand(col)
	sc.add_child(col)
	var total := {}
	for key in SLOT_LABEL:
		var id = v.equipment.get(key)
		var it: Dictionary = DB.ITEMS.get(id, {}) if id else {}
		var c := K.card("equipSlot", {"slot": key, "tip": ("item:" + id) if id else "slot:" + key}, false, 12,
			K.sb(Color("#efe4c955"), Color(K.FRAME_LINE, 0.28), [0, 0, 0, 1], 6), K.sb(Color("#efe4c9aa"), Color(K.FRAME_LINE, 0.28), [0, 0, 0, 1], 6),
			K.sb(Color("#f1e3c4cc"), Color("#a8352a"), [3, 0, 0, 0], 6), [12, 9, 10, 9])
		c.on = key == m.s.slot
		K.expand(c)
		c.custom_minimum_size.y = 96
		var box := K.content(c)
		box.alignment = BoxContainer.ALIGNMENT_BEGIN
		var ic := K.item_icon(id, 54) if id else K.painted("slot", key, 54)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not id: ic.modulate.a = 0.55
		box.add_child(ic)
		var tx := K.vbox(3); K.expand(tx); tx.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var hd := K.hbox(8); hd.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sl := K.lab(SLOT_LABEL[key], 12, Color("#7d6440"), false, 2); sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hd.add_child(sl)
		var nm := K.lab(str(it.get("name", id)) if id else "未装备", 16, K.INK if id else Color("#8b8170"), id != null, 1)
		K.fit_text(nm, 11); K.expand(nm)   # 放不下先缩字（12-01 K-12）
		hd.add_child(nm)
		if id:
			var q := QJModel.mn_q(id)
			var gt := K.lab(str(q[0]), 13, Color(q[1]), true); gt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			hd.add_child(gt)
		tx.add_child(hd)
		if id:
			var fx := Stats.item_fx(id)
			for k in fx: total[k] = total.get(k, 0) + fx[k]
			var parts := _fx_text(fx)
			tx.add_child(K.lab("　".join(parts) if parts.size() else "没有数值加成", 13, Color("#347153") if parts.size() else Color("#8b8170"), parts.size() > 0))
			var d := K.para(str(it.get("desc", "")), 12, Color("#5d5340"), 1.5, 2); d.custom_minimum_size.x = 180
			tx.add_child(d)
		else:
			var d := K.para("右侧包裹里双击%s即可穿上；点这里把右侧筛成%s。" % [SLOT_LABEL[key], SLOT_LABEL[key]], 12, Color("#8b8170"), 1.5, 2); d.custom_minimum_size.x = 180
			tx.add_child(d)
		box.add_child(tx)
		col.add_child(c)
	col.add_child(K.spacer(2))
	col.add_child(K.wash_head("装备合计", 14))
	var keys := []
	for k in QJModel.MN_FXN:
		if total.get(k, 0): keys.append(k)
	if keys.is_empty():
		col.add_child(K.lab("身上还没有穿戴，数值都是自身根基", 13, Color("#8b8170")))
	else:
		var st: Dictionary = v.derived.get("st", v.stats) if v.derived.get("st") else v.stats
		var g := K.grid(2, 18, 4)
		for k in keys:
			var r := K.hbox(6); K.expand(r)
			r.add_child(K.expand(K.lab(QJModel.MN_FXN[k], 13)))
			var pct := "%" if QJModel.MN_PCT.has(k) else ""
			r.add_child(K.lab("%s%s%s" % ["+" if total[k] > 0 else "", _n(total[k]), pct], 13, Color("#347153") if total[k] > 0 else Color("#9a483d"), true))
			var now = st.get(k) if QJModel.KEYS.has(k) else v.derived.get(k)
			var tl := K.lab(("／%s%s" % [_n(now), pct]) if now != null else "", 12, Color("#8b8170")); tl.custom_minimum_size.x = 40
			r.add_child(tl)
			g.add_child(r)
		col.add_child(g)
		col.add_child(K.lab("斜线后是左栏的现值，已含这些加成", 11, Color("#8b8170")))
	col.add_child(K.spacer(2))
	col.add_child(K.wash_head("换装比较", 14))
	var cmp := K.vbox(4); cmp.name = "qj-equip-compare"
	col.add_child(cmp)
	_fill_compare(m, cmp, m.s.selected)
	return sc

## 比较栏：换上 id 这件后各项数值的升降；id 为空时是提示
static func _fill_compare(m, cmp: Control, id) -> void:
	for c in cmp.get_children():
		cmp.remove_child(c); c.queue_free()
	if id == null or not DB.ITEMS.has(id):
		cmp.add_child(K.para("把鼠标停在右侧的装备上，这里显示换上之后各项数值的升降。", 13, Color("#8b8170"), 1.6))
		return
	var it := QJModel.inspect(QJModel.current(), m.s.actor, str(id))
	var old = m.actor().equipment.get(it.slot)
	var worn: bool = old == id
	var hd := K.hbox(8)
	hd.add_child(K.item_icon(id, 30))
	var hn := K.lab(str(it.name), 15, K.INK, true, 1); hn.size_flags_vertical = Control.SIZE_SHRINK_CENTER; hn.clip_text = true; K.expand(hn)
	hd.add_child(hn)
	var note: String = "已穿在身上" if worn else (("换下 " + str(DB.ITEMS.get(old, {}).get("name", old))) if old else "穿到空着的" + str(SLOT_LABEL.get(it.slot, "部位")))
	var hs := K.lab(note, 12, Color("#7d6440")); hs.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hd.add_child(hs)
	cmp.add_child(hd)
	var ds: Array = it.get("deltas", []).filter(func(x): return x.delta)
	for x in ds:
		var r := K.hbox(8)
		var pct := "%" if QJModel.MN_PCT.has(x.key) else ""
		r.add_child(K.expand(K.lab(x.name, 13)))
		r.add_child(K.lab("%s%s → %s%s" % [_n(x.before), pct, _n(x.after), pct], 13, K.INK, true))
		var dl := K.lab(("▲" if x.delta > 0 else "▼") + str(absi(int(x.delta))), 13, Color("#347153") if x.delta > 0 else Color("#9a483d"), true)
		dl.custom_minimum_size.x = 40; dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		r.add_child(dl)
		cmp.add_child(r)
	if ds.is_empty() and not worn: cmp.add_child(K.lab("换上后数值没有变化", 13, Color("#8b8170")))
	if not worn and not it.allowed and it.reason: cmp.add_child(K.para(str(it.reason), 13, Color("#a2402f"), 1.5))

## 悬停（或键盘焦点落到）右侧装备行：比较栏换成这一件（menu.gd hover 调）
static func on_hover(m, node: Control) -> void:
	if node.get_meta("qj", "") != "equipPick" or m.panel == null: return
	var cmp = m.panel.find_child("qj-equip-compare", true, false)
	if cmp: _fill_compare(m, cmp, node.get_meta("id"))


# ───────── 右栏 .qj-equip-workbench ─────────
static func _bench(m) -> Control:
	# 实测：底 rgba(250,247,238,.93)，内容 x791（左 16）；标题 21px 高 30；搜索 y137 高 35；分类行 y181 高 64（签 47×40 12px）；
	# 筛选 y252 高 25；候选 y286；说明 y641 高 34
	var col := K.vbox(8)
	var p := col
	var search := LineEdit.new()
	search.name = "qj-equip-search"
	search.placeholder_text = "搜索装备"
	search.text = m.s.equipSearch
	search.add_theme_font_override("font", UI.song); search.add_theme_font_size_override("font_size", 13)
	search.custom_minimum_size.y = 35
	search.add_theme_stylebox_override("normal", K.sb(Color("#f8f2df88"), Color("#8e7f60"), [0, 0, 0, 1], 0, [24, 5, 8, 5]))
	search.add_theme_stylebox_override("focus", K.sb(Color("#fbf8ef"), Color("#a88a4e"), [0, 0, 0, 1], 0, [24, 5, 8, 5]))
	search.add_theme_color_override("font_color", K.INK)
	search.add_theme_color_override("font_placeholder_color", Color("#8b8170"))
	var glass := K.lab("⌕", 24, K.INK); glass.position = Vector2(0, -1)
	search.add_child(glass)
	search.text_changed.connect(func(t):
		m.s.equipSearch = t; m.s.selected = null; m.s.equipScroll = 0; m.hide_tip(); m.s["_refocus"] = "qj-equip-search"
		m.draw.call_deferred())
	col.add_child(search)
	var cats := K.hbox(5)
	for t in [["all", "全部"], ["weapon", "兵器"], ["armor", "护具"], ["acc", "佩饰"]]:
		var cb := K.btn(t[1], "equipCategory", {"id": t[0]}, "cat_on" if m.s.equipCategory == t[0] else "cat", 12, [10, 6, 10, 6], 40)
		cb.custom_minimum_size.x = 47
		cats.add_child(cb)
	var cm := K.margin(0, 0, 0, 2); cm.add_child(cats)
	col.add_child(cm)
	var f := K.hbox(10)
	var ty := OptionButton.new()
	for i in TYPES.size():
		ty.add_item("全部" if TYPES[i] == "all" else TYPES[i], i)
		if m.s.equipType == TYPES[i]: ty.select(i)
	ty.item_selected.connect(func(i): m.s.equipType = TYPES[i]; m.s.selected = null; m.s.equipScroll = 0; m.draw())
	f.add_child(_sel("兵器类型", ty))
	var so := OptionButton.new()
	var sorts := [["name", "名称"], ["count", "数量"]]
	for i in sorts.size():
		so.add_item(sorts[i][1], i)
		if m.s.equipSort == sorts[i][0]: so.select(i)
	so.item_selected.connect(func(i): m.s.equipSort = sorts[i][0]; m.s.equipScroll = 0; m.draw())
	f.add_child(_sel("排序", so))
	col.add_child(f)
	var sc := K.scroll()
	K.expand(sc, 1, true, true)
	col.add_child(sc)
	var list := equip_list(m)
	var g := K.vbox(0)
	K.expand(g)
	sc.add_child(g)
	for k in list: g.add_child(_tile(m, k))
	if list.is_empty():
		var e := K.lab("没有匹配的装备", 15, Color("#736c56"))
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; e.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; e.custom_minimum_size = Vector2(0, 97)
		g.add_child(e)
	sc.ready.connect(func(): sc.scroll_vertical = int(m.s.equipScroll))
	sc.get_v_scroll_bar().value_changed.connect(func(x): m.s.equipScroll = x)
	var help := K.panel(Color(0, 0, 0, 0), Color(K.FRAME_LINE, 0.4), [0, 1, 0, 0], [0, 7, 0, 0])
	var hl := K.lab("悬停查看 · 双击穿戴 · Enter 穿戴", 12, Color("#72674e")); hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.add_child(hl)
	col.add_child(help)
	return p

static func _sel(label: String, c: OptionButton) -> Control:
	var h := K.hbox(6)
	var l := K.lab(label, 11); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	c.add_theme_font_override("font", UI.song); c.add_theme_font_size_override("font_size", 11)
	var st := K.sb(Color("#fbf8ed"), Color("#a49a7e"), [1, 1, 1, 1], 0, [4, 4, 4, 4])
	for k in ["normal", "focus", "hover", "pressed"]: c.add_theme_stylebox_override(k, st)
	for k in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]: c.add_theme_color_override(k, Color("#403c2c"))
	c.custom_minimum_size.x = 68
	h.add_child(c)
	return h

## 装备行（2026-11-06）：图标 34 ＋ 名 ＋ 品级 ＋ 数量 ＋ 与当前所穿比较（绿升红降，取第一项有变化的数值）
static func _tile(m, k: Dictionary) -> Control:
	var c := K.card("equipPick", {"id": k.id, "tip": "item:" + k.id}, false, 10,
		K.sb(Color(0, 0, 0, 0), Color(K.FRAME_LINE, 0.3), [0, 0, 0, 1]), K.sb(Color("#efe4c9aa"), Color(K.FRAME_LINE, 0.3), [0, 0, 0, 1]),
		K.sb(Color("#ede2c9"), Color("#96783e"), [1, 1, 1, 1], 3), [6, 5, 10, 5])
	c.on = m.s.selected == k.id
	K.expand(c)
	var box := K.content(c)
	box.alignment = BoxContainer.ALIGNMENT_BEGIN
	box.add_child(K.item_icon(k.id, 34))
	var n := K.lab(k.name, 14, K.INK, true); n.clip_text = true; K.expand(n, 2.2); n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(n)
	var q := QJModel.mn_q(k.id)
	var gt := K.lab(str(k.grade), 14, Color(q[1]) if q.size() > 1 else Color("#5d5340"), true); gt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gt.custom_minimum_size.x = 34
	box.add_child(gt)
	var it := QJModel.inspect(QJModel.current(), m.s.actor, str(k.id))
	var cmp := ""; var up := true
	for x in it.get("deltas", []):
		if x.delta:
			cmp = "%s %s%s" % [x.name, "▲" if x.delta > 0 else "▼", absi(int(x.delta))]; up = x.delta > 0; break
	var cl := K.lab(cmp if cmp != "" else ("已穿戴" if it.get("count", 0) == 0 or m.actor().equipment.values().has(k.id) else "—"), 13,
		(Color("#347153") if up else Color("#9a483d")) if cmp != "" else Color("#8b8170"), cmp != "")
	K.expand(cl, 1.6); cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; cl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(cl)
	var ct := K.lab("×%d" % k.count, 12, Color("#5d5340")); ct.size_flags_vertical = Control.SIZE_SHRINK_CENTER; ct.custom_minimum_size.x = 30
	ct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(ct)
	return c

# ───────── 点击 / 双击 / Enter ─────────
static func handle(m, act: String, node: Control) -> bool:
	var id = node.get_meta("id") if node.has_meta("id") else null
	match act:
		"equipSlot":
			var slot: String = node.get_meta("slot")
			m.s.slot = slot
			var k = m.actor().equipment.get(slot)
			if k:
				var it := QJModel.inspect(QJModel.current(), m.s.actor, k)
				m.detail(SLOT_LABEL[slot], func(_mm): return PS.item_details(it), [["卸下当前装备", "equipRemove", {"slot": slot}, ""]])
			else:
				# 2026-11-17 用户试玩：空部位点了顺手把右侧包裹筛到这个部位，好直接挑
				m.s.equipCategory = slot; m.s.equipType = "all"; m.s.selected = null; m.s.equipScroll = 0
				m.draw()
				m.notify("%s尚未装备，右侧已筛出可穿的%s" % [SLOT_LABEL[slot], SLOT_LABEL[slot]])
		"equipPick":
			m.s.selected = id
			for x in m.panel.find_children("*", "QJCard", true, false):
				if x.get_meta("qj", "") == "equipPick": x.set_on(x.get_meta("id") == id)
			var cmp = m.panel.find_child("qj-equip-compare", true, false)
			if cmp: _fill_compare(m, cmp, id)
		"equipCategory":
			m.s.equipCategory = id
			if id in ["armor", "acc"]: m.s.equipType = "all"
			m.s.selected = null; m.s.equipScroll = 0; m.draw()
		"equipRemove":
			var slot: String = node.get_meta("slot")
			m.confirm("卸下%s的%s？" % [m.actor().name, SLOT_LABEL[slot]], func(): m.commit("unequip", {"slot": slot}))
		# 旧属性页装备栏（原版 slot / slotReplace / unequip 分支；本移植的队伍页不显示，仅保留以对齐原版）
		"slot":
			var slot: String = node.get_meta("slot")
			var k = m.actor().equipment.get(slot)
			if k:
				var it := QJModel.inspect(QJModel.current(), m.s.actor, k)
				m.detail(SLOT_LABEL[slot], func(_mm): return PS.item_details(it), [["更换", "slotReplace", {"slot": slot}, ""], ["卸下", "unequip", {"slot": slot}, ""]])
			else: PB.choose_slot(m, slot)
		"slotReplace": PB.choose_slot(m, node.get_meta("slot"))
		"unequip": m.commit("unequip", {"slot": node.get_meta("slot")})
		_: return false
	return true

static func double(m, node: Control) -> void:
	if node.get_meta("qj", "") == "equipPick": wear(m, node.get_meta("id"))
	elif node.get_meta("qj", "") == "item": PB.show_details(m, node.get_meta("id"))

## wearEquipment(id)：已穿戴提示；不可装备提示原因；否则直接 commit('equip')（无确认框）
static func wear(m, id) -> void:
	if m.s.page != "equip" or m.s.busy or id == null: return
	var it := QJModel.inspect(QJModel.current(), m.s.actor, str(id))
	if m.actor().equipment.get(it.slot) == id:
		m.notify("已装备此物"); return
	if it.action != "equip" or not it.allowed:
		m.notify(it.reason if it.reason else "当前无法装备"); return
	m.s.selected = id
	m.commit("equip", {"itemId": id})

static func after_draw(m) -> void:
	PS.after_draw(m)
