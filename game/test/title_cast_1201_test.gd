extends GdUnitTestSuite
## 标题页测试（2026-12-07 像素v3 定稿：《江湖纪行：风起栖河》）
const Title = preload("res://scripts/ui/title.gd")

var _t: Control

func before_test() -> void:
	_t = Title.new()
	add_child(_t)
	await get_tree().process_frame

func after_test() -> void:
	if is_instance_valid(_t):
		remove_child(_t); _t.queue_free()
	await get_tree().process_frame

func test_首页默认展示六人群像() -> void:
	assert_int(_t._figs.size()).is_equal(6)
	assert_array(_t.shown()).contains_exactly(["yinhongying", "xulingyi", "shenyanhui", "ye", "censhuang"])
	# 无存档也照样展示全员
	_t.cast_from(null)
	assert_int(_t._figs.size()).is_equal(6)

func test_新底图与六人二十四帧精灵表齐全() -> void:
	assert_object(_t._bg.texture).is_not_null()
	assert_vector(_t._bg.texture.get_size()).is_equal(Vector2(1280, 720))
	for entry in Title.ENSEMBLE:
		var tx: Texture2D = load(Title.DIR + entry.img + ".webp")
		assert_object(tx).override_failure_message(entry.img).is_not_null()
		assert_int(tx.get_width()).override_failure_message(entry.img).is_equal(int(entry.fw) * Title.FRAME_COUNT)
		assert_int(tx.get_height()).override_failure_message(entry.img).is_equal(int(entry.fh))

func test_错峰动作会换帧且不齐刷刷同步() -> void:
	var offs := {}
	for f in _t._figs:
		offs[f.off] = true
		assert_int(f.frames.size()).is_equal(Title.FRAME_COUNT)
	assert_int(offs.size()).is_equal(6)
	# 在萧白动作区间内（off=0.5s），萧白会离开第 0 帧，而此时岑霜（off=8.5s）仍静立第 0 帧
	_t.freeze(2.0)
	var hero_f = _t._figs.filter(func(x): return x.id == "hero")[0]
	var cen_f = _t._figs.filter(func(x): return x.id == "censhuang")[0]
	assert_bool(hero_f.node.texture != hero_f.frames[0]).is_true()
	assert_bool(cen_f.node.texture == cen_f.frames[0]).is_true()

func test_冻结后同一时刻画面一致() -> void:
	_t.freeze(5.0)
	var a: Array = _t._figs.map(func(f): return f.node.texture)
	for i in 4: await get_tree().process_frame
	assert_float(_t._t).is_equal(5.0)
	_t.freeze(1.0); _t.freeze(5.0)
	assert_array(_t._figs.map(func(f): return f.node.texture)).is_equal(a)

func test_人物不压左侧标题和菜单栏() -> void:
	var menu_right: float = _t._col.position.x + Title.BTN_W
	for f in _t._figs:
		var r: TextureRect = f.node
		assert_float(r.position.x).override_failure_message("%s x=%s menu_right=%s" % [f.id, r.position.x, menu_right]).is_greater(menu_right + 40.0)

func test_标题图与入场可跳过() -> void:
	_t.skip_intro()
	assert_float(_t._logo.modulate.a).is_equal(1.0)
	assert_float(_t._col.modulate.a).is_equal(1.0)
	assert_bool(_t._logo is TextureRect).is_true()
	assert_object((_t._logo as TextureRect).texture).is_not_null()
	assert_str((_t._logo as TextureRect).texture.resource_path).ends_with("title_logo_20261207.png")

func test_菜单有设置和退出且设置能回来() -> void:
	var texts := func(): return _t._buttons.map(func(b): return str(b.text))
	assert_bool(texts.call().has("从头开始")).is_true()
	assert_bool(texts.call().has("设置")).is_true()
	assert_bool(texts.call().has("退出")).is_true()
	_t._settings_menu()
	assert_int(_t._buttons.size()).is_equal(2)
	assert_bool(str(_t._buttons[0].text).begins_with("声音")).is_true()
	_t._buttons[1].pressed.emit()
	assert_bool(texts.call().has("从头开始")).is_true()

func test_长存档说明不撑宽按钮() -> void:
	_t._clear_menu()
	_t._add_button("从头开始", "", func(): pass)
	_t._add_button("继续进度", "第三日 · 叶蘅家 · 居所与医师工作间", func(): pass)
	_t._add_button("设置", "", func(): pass)
	await get_tree().process_frame
	await get_tree().process_frame
	for b in _t._buttons:
		assert_float(b.size.x).is_less_equal(_t.BTN_W + 1.0)

func test_标题页放安顿() -> void:
	assert_str(str(Audio.soundscape()[0])).is_equal("bgm_qh_settle_v1")
