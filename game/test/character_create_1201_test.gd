extends GdUnitTestSuite
## 2026-12-01 角色创建（性情、筋骨、秉性）：docs/specs/system/07-角色创建.md、docs/updates/2026-12-01-character-create.md。
## 一、寻常萧白（旧存档、“就按寻常的萧白来”）和以前一模一样；二、创建规则；三、22 条特质、5 种性格逐条接到真实入口；
## 四、培养专属选项（选项、短枝）；五、第一章 ink 专属选项。

const PLAIN_ST := {"str": 3, "con": 3, "agi": 3, "wil": 3, "wis": 3}

func _state(choice = null, alloc := {}) -> Dictionary:
	if Menu.is_open(): Menu.close()
	var s: Dictionary = G.new_state()
	s.name = "萧白"; s.armor = null; s.party = []
	var c = choice
	if c is Array: c = {"temper": "", "alloc": PLAIN_ST.duplicate(), "traits": c}
	if c is String: c = {"temper": c, "alloc": PLAIN_ST.duplicate(), "traits": []}
	if c is Dictionary and not alloc.is_empty(): c.alloc = alloc
	Persona.apply_new(s, c)
	G.S = s
	return s

func _hero() -> Dictionary: return Stats.mk_hero()

# ───────── 一、寻常萧白不变 ─────────
func test_寻常萧白_存档字段和以前完全一样() -> void:
	var a: Dictionary = G.new_state()
	var b: Dictionary = G.new_state()
	Persona.apply_new(b, Persona.blank())
	Persona.apply_new(b, null)
	Persona.apply_new(b, {})
	assert_dict(b).is_equal(a)
	assert_bool(b.has("create")).is_false()

func test_寻常萧白_初始属性与战斗数值逐项等于原公式() -> void:
	var s := _state(Persona.blank())
	assert_dict(s.st).is_equal(PLAIN_ST)
	var d := Stats.derived(s)
	# 原公式（stats.gd derived）：1 级、五项全 3、不穿戴
	var want := {"mhp": 60 + 3 * 14 + 12, "mmp": 30 + 3 * 7 + 3 * 2 + 5, "atk": 8 + 3 * 3 + 2, "def": 3 + 3 * 2, "spd": 3, "crit": 5 + 3 * 2, "dodge": roundi(3 * 1.5), "block": 3, "move": 2}
	for k in want: assert_int(int(d[k])).override_failure_message(k).is_equal(want[k])
	var h := _hero()
	for k in ["mhp", "mmp", "atk", "def", "spd", "crit", "dodge", "block"]: assert_int(int(h[k])).override_failure_message(k).is_equal(int(d[k]))
	var m := QJModel.calc(s, "hero")
	for k in ["mhp", "mmp", "atk", "def", "spd", "crit", "dodge"]: assert_int(int(m[k])).override_failure_message("菜单 " + k).is_equal(int(d[k]))

func test_寻常萧白_教学战主角仍是写死的五项全4() -> void:
	_state(null)
	var h: Dictionary = preload("res://scripts/battle/lesson.gd")._prologue_allies()[0]
	var base := Stats.stat_unit({"name": "萧白", "lv": 1, "st": {"str": 4, "con": 4, "agi": 4, "wil": 4, "wis": 4}}, "ally")
	for k in ["mhp", "mmp", "atk", "def", "spd"]: assert_int(int(h[k])).override_failure_message(k).is_equal(int(base[k]))

func test_旧存档_各处入口全部原样() -> void:
	_state(null)
	var h := _hero()
	assert_int(Persona.buy_price("club", 16)).is_equal(16)
	assert_int(Persona.sell_price(3)).is_equal(3)
	assert_float(Persona.steal_chance(50.0)).is_equal(50.0)
	assert_bool(Persona.steal_hidden(0.0)).is_false()
	assert_int(Persona.loot_bonus(0.0)).is_equal(0)
	assert_int(Persona.herb_bonus(0.0)).is_equal(0)
	assert_int(Persona.heal_of("pill", 120)).is_equal(120)
	assert_int(Persona.heal_of("bun", 40)).is_equal(40)
	assert_int(Persona.rest_of(17)).is_equal(17)
	assert_float(Persona.rep_gain("map", "ye", 2.0)).is_equal(2.0)
	assert_int(Persona.first_meet("map", "ye")).is_equal(0)
	assert_int(Persona.first_meet("cu", "shimu")).is_equal(0)
	assert_float(Persona.train_mul("fist", "skill", true)).is_equal(1.0)
	assert_int(Persona.train_cost("basic")).is_equal(0)
	assert_int(Persona.energy_add()).is_equal(0)
	assert_float(Persona.crit_of(h, "棍", 1)).is_equal(float(h.crit))
	assert_float(Persona.deal_mul(h, "棍")).is_equal(1.0)
	assert_float(Persona.flee_bonus([h])).is_equal(0.0)
	var foes := [Stats.mk_foe(Boar.wolf(1))]
	var spd0 := int(h.spd)
	assert_array(Persona.battle_open([h], foes, {"tone": "night"})).is_empty()
	assert_bool(h.get("stun", false)).is_false()
	assert_bool(h.get("prio", false)).is_false()
	assert_int(int(h.spd)).is_equal(spd0)
	assert_int(CuCore.energyCap(CuCore.D().economyVersion)).is_equal(int(CuCore.D().energyPerPeriod))
	assert_dict(Persona.cu_progress0()).is_empty()

# ───────── 二、创建规则 ─────────
func test_规则_份量3_最多4样_短处最多2样_互斥() -> void:
	assert_str(Persona.why_not([], "quick_wit")).is_equal("")
	assert_str(Persona.why_not(["quick_wit"], "nimble")).contains("份量不够")
	assert_str(Persona.why_not(["frail", "beast_fear"], "clumsy")).contains("短处最多")
	assert_str(Persona.why_not(["frail", "beast_fear", "quick_wit", "herb_nose"], "stubborn")).contains("最多挑 4")
	assert_str(Persona.why_not(["tough"], "frail")).contains("不能同时有")
	for p in Persona.exclusives():
		assert_str(Persona.why_not([p[0]], p[1])).override_failure_message("%s↔%s" % p).contains("不能同时有")
	var c := Persona.blank()
	c.traits = ["frail", "beast_fear", "quick_wit", "nimble"]   # −2 −2 +3 +2 = 1 ≤ 3
	assert_str(Persona.valid(c)).is_equal("")
	c.traits = ["quick_wit", "nimble"]
	assert_str(Persona.valid(c)).contains("透支")

func test_规则_加点底2自由5每项2到6() -> void:
	var c := Persona.blank()
	assert_int(Persona.alloc_left(c.alloc)).is_equal(0)
	c.alloc = {"str": 6, "con": 2, "agi": 2, "wil": 3, "wis": 2}
	assert_str(Persona.valid(c)).is_equal("")
	c.alloc = {"str": 7, "con": 2, "agi": 2, "wil": 2, "wis": 2}
	assert_str(Persona.valid(c)).is_not_equal("")
	c.alloc = {"str": 1, "con": 4, "agi": 4, "wil": 3, "wis": 3}
	assert_str(Persona.valid(c)).is_not_equal("")
	c.alloc = {"str": 3, "con": 3, "agi": 3, "wil": 3, "wis": 2}
	assert_str(Persona.valid(c)).contains("没拨完")

func test_随缘一掷_一千次都合规() -> void:
	var rng := RandomNumberGenerator.new()
	for i in 1000:
		rng.seed = i
		var c := Persona.roll(rng)
		assert_str(Persona.valid(c)).override_failure_message("种子 %d：%s" % [i, c]).is_equal("")
		assert_bool(c.temper != "").is_true()

func test_特质加减属性_加点后结算最低1() -> void:
	var s := _state({"temper": "", "alloc": {"str": 3, "con": 2, "agi": 3, "wil": 2, "wis": 5}, "traits": ["frail", "restless", "quick_wit"]})
	assert_int(int(s.st.con)).is_equal(1)
	assert_int(int(s.st.wil)).is_equal(1)
	assert_int(int(s.st.wis)).is_equal(6)
	assert_str(str(s.create.temper)).is_equal("")
	assert_bool(s.create.has.frail).is_true()

func test_数据_玩家看的文字照内容稿原文() -> void:
	assert_int(Persona.traits().size()).is_equal(22)
	assert_int(Persona.temperaments().size()).is_equal(5)
	for t in Persona.traits():
		for k in ["name", "desc", "effect"]:
			assert_str(str(t[k]).strip_edges()).override_failure_message("%s.%s 不能为空" % [t.id, k]).is_not_empty()
		# 第四轮核对：不出现游戏里不存在的“集市”“箱笼”“小物”
		assert_bool(str(t.effect).contains("集市")).override_failure_message(t.id + " 仍含集市").is_false()
		assert_bool(str(t.effect).contains("箱笼")).override_failure_message(t.id + " 仍含箱笼").is_false()
	assert_bool(str(Persona.trait_def("tough").effect).contains("古井、借宿榻")).is_true()
	assert_bool(str(Persona.trait_def("thrifty").effect).contains("客栈、药商、货郎")).is_true()
	assert_bool(str(Persona.trait_def("soft_ear").effect).contains("客栈、药商、货郎")).is_true()
	assert_bool(str(Persona.trait_def("light_fingers").effect).contains("村里的木桶")).is_true()
	for t in Persona.temperaments():
		for k in ["name", "desc", "knack"]:
			assert_str(str(t[k]).strip_edges()).override_failure_message("%s.%s 不能为空" % [t.id, k]).is_not_empty()
	assert_bool(str(Persona.temper("shrewd").knack).contains("识破来意")).is_true()

# ───────── 三、22 条特质逐条 ─────────
func test_T01_筋强骨健() -> void:
	var s := _state(["tough"])
	assert_int(int(s.st.con)).is_equal(4)
	assert_int(int(Stats.derived(s).mhp)).is_equal(roundi((60 + 4 * 14 + 12) * 1.1))
	assert_int(int(QJModel.calc(s, "hero").mhp)).is_equal(int(Stats.derived(s).mhp))
	assert_int(Persona.heal_of("pill", 120)).is_equal(138)
	assert_int(Persona.rest_of(20)).is_equal(23)

func test_T02_身手矫健() -> void:
	var s := _state(["nimble"])
	var d := Stats.derived(s)
	assert_int(int(d.spd)).is_equal(5)
	assert_int(int(d.dodge)).is_equal(roundi(4 * 1.5) + 3)
	assert_float(Persona.train_mul("footwork", "basic")).is_equal_approx(1.1, 0.001)
	assert_float(Persona.train_mul("fist", "skill")).is_equal(1.0)
	var cs := _cu()
	var a = CuDB.action("B02")
	var g1: int = CuBalance.preview(cs, a).gain
	_state(null)
	var g0: int = CuBalance.preview(cs, a).gain
	assert_int(g1).is_equal(roundi(g0 * 1.1))

func test_T03_耳聪目明() -> void:
	var s := _state(["sharp_eye"])
	assert_int(int(s.st.wis)).is_equal(4)
	assert_int(int(Stats.derived(s).crit)).is_equal(5 + 4 * 2 + 3)
	var h := _hero()
	Persona.battle_open([h], [], {})
	assert_bool(h.prio).is_true()

func test_T04_举一反三() -> void:
	var s := _state(["quick_wit"])
	assert_int(int(s.st.wis)).is_equal(4)   # 2026-12-07 悟性 +2 收成 +1：叠天资聪颖时练功速度拉得太开
	for cat in ["basic", "skill", "arts"]: assert_float(Persona.train_mul("understanding", cat)).is_equal_approx(1.15, 0.001)
	assert_float(Persona.train_mul("sewing", "chores")).is_equal(1.0)

func test_T05_拳脚生风() -> void:
	var s := _state(["fist_true"])
	assert_int(int(s.st.str)).is_equal(4)
	assert_float(Persona.train_mul("fist", "skill")).is_equal_approx(1.2, 0.001)
	assert_float(Persona.train_mul("qh_staff", "skill")).is_equal_approx(1.2, 0.001)
	var h := _hero()
	assert_float(Persona.deal_mul(h, "棍")).is_equal_approx(1.08, 0.001)
	assert_float(Persona.deal_mul(h, "拳")).is_equal_approx(1.08, 0.001)
	assert_float(Persona.deal_mul(h, "剑")).is_equal(1.0)

func test_T06_稳如泰山() -> void:
	_state(["steady_wrist"])
	assert_float(Persona.train_mul("sword", "skill")).is_equal_approx(1.2, 0.001)
	assert_float(Persona.train_mul("hidden", "skill")).is_equal_approx(1.2, 0.001)
	var h := _hero()
	assert_float(Persona.crit_of(h, "剑", 3)).is_equal(float(h.crit) + 8)
	assert_float(Persona.crit_of(h, "暗器", 3)).is_equal(float(h.crit) + 8)
	assert_float(Persona.crit_of(h, "棍", 3)).is_equal(float(h.crit))

func test_T07_百草通灵() -> void:
	var s := _state(["herb_nose"])
	assert_int(int(s.ji.yi)).is_equal(2)
	assert_int(int(s.ji.shi)).is_equal(10)
	assert_int(Persona.herb_bonus(10.0)).is_equal(1)
	assert_int(Persona.herb_bonus(50.0)).is_equal(0)
	assert_int(Persona.heal_of("pill", 120)).is_equal(132)
	assert_int(Persona.heal_of("bun", 40)).is_equal(40)

func test_T08_精打细算() -> void:
	var s := _state(["thrifty"])
	assert_bool(Persona.fx_map_of(s.create, "ji").is_empty()).is_true()   # 2026-12-07 去掉只在菜单里显示、没有用途的“常识 +2”
	assert_int(Persona.buy_price("club", 16)).is_equal(14)
	assert_int(Persona.sell_price(3)).is_equal(4)
	assert_int(Persona.sell_price(2)).is_equal(3)

func test_T08_买卖价走到商店统一入口() -> void:
	var side = Flow.get_node_or_null("Side")
	if side == null or side.get("town") == null: return
	_state(["thrifty"])
	G.S.prologue = Flow.prologue().fresh(); G.S.qiheTown = {"version": 1, "tab": {"stage": "none"}}
	assert_int(side.town.shop_price("peddler", "club")).is_equal(14)
	assert_int(int(side.town.sell_table("peddler").qh_wild_herb)).is_equal(4)
	_state(["soft_ear"])
	G.S.prologue = Flow.prologue().fresh(); G.S.qiheTown = {"version": 1, "tab": {"stage": "none"}}
	assert_int(side.town.shop_price("peddler", "club")).is_equal(18)
	assert_int(int(side.town.sell_table("peddler").qh_wild_herb)).is_equal(2)
	_state(null)
	G.S.prologue = Flow.prologue().fresh(); G.S.qiheTown = {"version": 1, "tab": {"stage": "none"}}
	assert_int(side.town.shop_price("peddler", "club")).is_equal(16)
	assert_int(int(side.town.sell_table("peddler").qh_wild_herb)).is_equal(3)

func test_T09_顺手牵羊() -> void:
	_state(["light_fingers"])
	assert_float(Persona.steal_chance(50.0)).is_equal(60.0)
	assert_float(Persona.steal_chance(90.0)).is_equal(95.0)
	assert_bool(Persona.steal_hidden(10.0)).is_true()
	assert_bool(Persona.steal_hidden(50.0)).is_false()
	assert_int(Persona.loot_bonus(10.0)).is_equal(1)
	assert_int(Persona.loot_bonus(60.0)).is_equal(0)

func test_T10_如沐春风_好感涨一成半_小数攒着() -> void:
	_state(["likable"])
	var got := []
	for i in 4: got.append(Persona.rep_gain("map", "ye", 2.0))
	assert_array(got).is_equal([2.0, 2.0, 2.0, 3.0])
	_state(["likable"])
	var r: Dictionary = Npc.bond_add("ye", 10, {"quiet": true})
	assert_int(int(r.after)).is_equal(11)

func test_T11_锲而不舍() -> void:
	_state(["stubborn"])
	assert_int(Persona.train_cost("basic")).is_equal(1)
	assert_int(Persona.train_cost("arts")).is_equal(0)
	assert_int(CuCore.actionCost(CuDB.action("B03"))).is_equal(6)
	assert_float(Persona.train_mul("foundation", "basic", true)).is_equal_approx(1.2, 0.001)
	assert_float(Persona.train_mul("foundation", "basic", false)).is_equal(1.0)

func test_T12_口直心快() -> void:
	var s := _state(["loose_tongue"])
	var d := Stats.derived(s)
	assert_int(int(d.crit)).is_equal(11 + 4)
	assert_int(int(d.def)).is_equal(9 - 2)
	assert_float(Persona.rep_mul("cu", "yin")).is_equal_approx(1.15, 0.001)
	assert_float(Persona.rep_mul("cu", "zhou")).is_equal(1.0)
	assert_int(Persona.first_meet("map", "xulingyi")).is_equal(-2)
	assert_int(Persona.first_meet("cu", "fang")).is_equal(-2)
	assert_int(int(Npc.bond_get("xulingyi").score)).is_equal(-2)

func test_T13_昼伏夜出() -> void:
	_state(["night_owl"])
	var h := _hero(); var spd := int(h.spd)
	Persona.battle_open([h], [], {"tone": "night"})
	assert_int(int(h.spd)).is_equal(spd + 1)
	assert_float(Persona.dodge_of(h)).is_equal(float(h.dodge) + 5)
	var h2 := _hero()
	Persona.battle_open([h2], [], {"tone": "dusk"})
	assert_int(int(h2.spd)).is_equal(spd)
	# 2026-12-07 代价改成打杂多耗 1 点体力（原“进度慢半成”四舍五入后不生效）
	assert_float(Persona.train_mul("foundation", "chores")).is_equal(1.0)
	assert_int(Persona.train_cost("chores")).is_equal(1)
	assert_int(Persona.train_cost("basic")).is_equal(0)
	var d01 = CuDB.find_by(CuCore.D().actions, "id", "D01")
	assert_int(CuCore.actionCost(d01)).is_equal(int(CuCore.nominalCost(d01)) + 1)

func test_T14_明哲保身() -> void:
	var s := _state(["cautious"])
	assert_int(int(s.bag.get("pill", 0))).is_equal(1)
	var d := Stats.derived(s)
	assert_int(int(d.def)).is_equal(9 + 2)
	assert_int(int(d.dodge)).is_equal(5 + 3)
	assert_int(int(d.atk)).is_equal(roundi(19 * 0.95))
	var h := _hero()
	assert_float(Persona.flee_bonus([h])).is_equal(35.0)
	assert_float(Persona.crit_of(h, "棍", 1)).is_equal(0.0)
	assert_float(Persona.crit_of(h, "棍", 2)).is_equal(0.0)
	assert_float(Persona.crit_of(h, "棍", 3)).is_equal(float(h.crit))

func test_T15_争强好胜() -> void:
	var s := _state(["competitive"])
	assert_int(int(Stats.derived(s).def)).is_equal(7)
	var h := _hero()
	h.hp = h.mhp
	assert_float(Persona.deal_mul(h, "棍")).is_equal(1.0)
	h.hp = int(h.mhp * 0.4)
	assert_float(Persona.deal_mul(h, "棍")).is_equal_approx(1.2, 0.001)
	assert_float(Persona.crit_of(h, "棍", 3)).is_equal(float(h.crit) + 10)

func test_T16_大快朵颐() -> void:
	var s := _state(["glutton"])
	assert_int(int(Stats.derived(s).mhp)).is_equal(roundi(114 * 1.05))
	assert_int(Persona.heal_of("bun", 40)).is_equal(52)
	assert_int(Persona.heal_of("pill", 120)).is_equal(120)
	assert_int(Persona.buy_price("qh_fried_rice", 3)).is_equal(4)
	assert_int(Persona.buy_price("club", 16)).is_equal(16)
	s.bag = {"bun": 1}
	assert_int(int(Stats.derived(s).spd)).is_equal(3)
	s.bag = {}
	assert_int(int(Stats.derived(s).spd)).is_equal(2)

func test_T17_闻兽色变() -> void:
	_state(["beast_fear"])
	var wolf := Stats.mk_foe({"name": "野狼", "sp": "c_wolf", "lv": 1, "st": {"str": 4, "con": 3, "agi": 5, "wil": 2, "wis": 2}})
	var thug := Stats.mk_foe({"name": "拦路帮众", "sp": "c_qh_raider_front_v1", "lv": 1, "st": {"str": 4, "con": 4, "agi": 3, "wil": 2, "wis": 2}})
	var h := _hero()
	Persona.battle_open([h], [wolf], {})
	assert_bool(h.get("stun", false)).is_true()
	assert_str(str(h.stunTxt)).is_equal("发懵")
	var h2 := _hero()
	Persona.battle_open([h2], [thug], {})
	assert_bool(h2.get("stun", false)).is_false()
	# 后山开篇教学战（一步步教点哪里）不发懵
	var L = preload("res://scripts/battle/lesson.gd").make_lesson()
	var h3 := _hero()
	Persona.battle_open([h3], [wolf], {"storyLesson": L})
	assert_bool(h3.get("stun", false)).is_false()

func test_T17_对头目只慢半拍不发懵() -> void:
	# 2026-12-07：野猪王这类头目在场时不丢整回合，只是头一回合排到最后出手
	_state(["beast_fear"])
	var king := Stats.mk_foe(Boar.king())
	var h := _hero()
	Persona.battle_open([h], [king], {})
	assert_bool(h.get("stun", false)).is_false()
	assert_bool(h.get("late", false)).is_true()
	# 普通山猪照旧发懵
	var h2 := _hero()
	Persona.battle_open([h2], [Stats.mk_foe(Boar.boar(2))], {})
	assert_bool(h2.get("stun", false)).is_true()
	assert_bool(h2.get("late", false)).is_false()

func test_T16_入谷后的干粮也算带着吃食() -> void:
	# 2026-12-07：培养段干粮记在 cultivation.resources.food，不在背包
	var s := _state(["glutton"])
	s.bag = {}
	assert_int(int(Stats.derived(s).spd)).is_equal(2)
	s.cultivation = {"resources": {"food": 1}}
	assert_int(int(Stats.derived(s).spd)).is_equal(3)
	s.cultivation.resources.food = 0
	assert_int(int(Stats.derived(s).spd)).is_equal(2)
	s.erase("cultivation")

func test_T17_模拟战里发懵的那一回合不出手() -> void:
	var foes := [Boar.wolf(1)]
	_state(null)
	var plain := BattleSim.batch(BattleSim.hero_state(1, false, 0), func(): return foes, 300)
	var s := BattleSim.hero_state(1, false, 0)
	Persona.apply_new(s, {"temper": "", "alloc": PLAIN_ST.duplicate(), "traits": ["beast_fear"]})
	var feared := BattleSim.batch(s, func(): return foes, 300)
	assert_float(float(feared.get("rounds", 0))).is_greater_equal(float(plain.get("rounds", 0)))

func test_T18_体弱多病() -> void:
	var s := _state(["frail"])
	assert_int(int(s.st.con)).is_equal(2)
	assert_int(int(Stats.derived(s).mhp)).is_equal(roundi((60 + 2 * 14 + 12) * 0.9))
	assert_int(Persona.energy_add()).is_equal(-1)
	assert_int(CuCore.energyCap(CuCore.D().economyVersion)).is_equal(int(CuCore.D().energyPerPeriod) - 1)
	assert_int(int(CuCore.initial().energy)).is_equal(int(CuCore.D().energyPerPeriod) - 1)

func test_T19_笨手笨脚() -> void:
	var s := _state(["clumsy"])
	assert_float(Persona.steal_chance(50.0)).is_equal(35.0)
	assert_float(Persona.train_mul("hidden", "skill")).is_equal_approx(0.8, 0.001)
	assert_float(Persona.train_mul("sewing", "production")).is_equal_approx(0.8, 0.001)
	# 培养《手上的口子》拿了顶针套：暗器的拖累减半
	s.cultivation = {"facts": {"trait_thimble_given": true}}
	assert_float(Persona.train_mul("hidden", "skill")).is_equal_approx(0.9, 0.001)

func test_T20_心慈手软() -> void:
	_state(["soft_ear"])
	assert_int(Persona.buy_price("club", 16)).is_equal(18)
	assert_int(Persona.sell_price(3)).is_equal(2)

func test_T21_寡言少语() -> void:
	_state(["taciturn"])
	assert_float(Persona.rep_mul("map", "ye")).is_equal_approx(0.85, 0.001)
	var got := 0.0
	for i in 20: got += Persona.rep_gain("cu", "ye", 2.0)
	assert_float(got).is_equal(34.0)

func test_T22_心浮气躁() -> void:
	var s := _state(["restless"])
	assert_int(int(s.st.wil)).is_equal(2)
	assert_int(int(Stats.derived(s).mmp)).is_equal(roundi((30 + 2 * 7 + 3 * 2 + 5) * 0.9))
	assert_float(Persona.train_mul("breathing", "basic")).is_equal_approx(0.85, 0.001)
	assert_float(Persona.train_mul("foundation", "basic")).is_equal_approx(0.85, 0.001)

func test_每条特质都有效果且都有测试() -> void:
	var src := FileAccess.get_file_as_string("res://test/character_create_1201_test.gd")
	for t in Persona.traits():
		assert_bool((t.fx as Dictionary).is_empty()).override_failure_message(t.id + " 没有效果").is_false()
		assert_bool(src.contains("func test_%s_%s" % [t.code, t.name])).override_failure_message(t.name + " 没有测试").is_true()

# ───────── 性格 ─────────
func test_性格_初见好感_略高加3略低减2_周砚叶蘅只加不减() -> void:
	for tp in Persona.temperaments():
		_state(str(tp.id))
		for n in tp.up_names:
			var ids: Array = Persona.PEOPLE[n]
			if ids[0] != "": assert_int(Persona.first_meet("map", ids[0])).override_failure_message("%s %s" % [tp.name, n]).is_equal(3)
			if ids[1] != "": assert_int(Persona.first_meet("cu", ids[1])).override_failure_message("%s %s" % [tp.name, n]).is_equal(3)
		for n in tp.down_names:
			var ids: Array = Persona.PEOPLE[n]
			var want := 0 if n in ["周砚", "叶蘅"] else -2
			if ids[0] != "": assert_int(Persona.first_meet("map", ids[0])).override_failure_message("%s %s" % [tp.name, n]).is_equal(want)
			if ids[1] != "": assert_int(Persona.first_meet("cu", ids[1])).override_failure_message("%s %s" % [tp.name, n]).is_equal(want)
		for who in [["map", "ye"], ["map", "zhouyan"], ["cu", "ye"], ["cu", "zhou"]]:
			assert_int(Persona.first_meet(who[0], who[1])).is_greater_equal(0)

func test_性格_初见好感落到两套关系系统() -> void:
	_state("honest")
	assert_int(int(Npc.bond_get("ye").score)).is_equal(3)
	assert_int(int(Npc.bond_get("censhuang").score)).is_equal(-2)
	var cs := _cu()
	assert_int(int(CuRelations.inspect(cs, "乡邻").score)).is_equal(3)
	assert_int(int(CuRelations.inspect(cs, "岑霜").score)).is_equal(-2)
	_state("carefree")
	cs = _cu()
	assert_int(int(CuRelations.inspect(cs, "江采薇").score)).is_equal(-2)
	assert_int(int(CuRelations.inspect(cs, "殷红缨").score)).is_equal(3)

func test_五种性格都在测试里() -> void:
	for t in ["honest", "bold", "prudent", "shrewd", "carefree"]: assert_bool(Persona.temper(t).is_empty()).is_false()

# ───────── 四、培养专属选项 ─────────
func _cu() -> Dictionary:
	var s := CuCore.initial()
	s.joined = true; s.facts.joined = true
	CuGrowth.ensure(s, CuCore.actions())
	if G.S is Dictionary: G.S.cultivation = s
	return s

func _pend(s: Dictionary, id: String, version = null) -> void:
	s.pending = {"id": "test-" + id, "economyVersion": CuCore.D().economyVersion, "action": id, "period": CuCore.period(s), "cost": 0, "energyBefore": s.energy, "moodBefore": s.mood,
		"balanceVersion": CuBalance.version, "stage": "ready", "theme": null, "recipient": null, "gift": null, "inputs": {}, "result": null, "story": true, "storyStep": 0}
	s.pending.visitor = CuVisitors.init(s, id)
	if version != null: s.pending.visitor.scriptSnapshot = CuDB.copy(version)

## 播完一场：遇到短枝问句按 aside 选（0 专属／1 掠过），遇到选项按 key 选；返回经过的阶段与句子
func _play(s: Dictionary, aside := 0, key := "") -> Dictionary:
	var seen := {"phases": [], "texts": [], "choices": []}
	var steps := 0
	CuDB.clear()
	while s.get("pending") is Dictionary and s.pending.stage != "result" and steps < 400:
		steps += 1
		var p: Dictionary = s.pending
		var cur: Dictionary = CuVisitors.current(p)
		seen.phases.append(p.visitor.phase)
		seen.texts.append(str(cur.get("text", "")))
		if p.visitor.phase == "aside_ask":
			seen.choices.append((cur.choices as Array).map(func(c): return c.text))
			CuCore.visitorChoose(s, aside)
		elif p.visitor.phase == "choice":
			var cs: Array = cur.choices
			seen.choices.append(cs.map(func(c): return c.get("key")))
			var i := 0
			for j in cs.size(): if cs[j].get("key") == key: i = j
			CuCore.visitorChoose(s, i)
		else: CuCore.visitorNext(s)
		if CuDB.error != "": seen.error = CuDB.error; break
	seen.steps = steps
	return seen

func test_培养短枝_拜师面_贪嘴馋肉才问_选了加好感体力() -> void:
	_state(null)
	var s0 := _cu()
	s0.energy = 5
	_pend(s0, "gy_noodles")
	_play(s0, 0)
	var base_energy := int(s0.energy)   # 这场本身结算后的体力（不含短枝）
	var base_shimu := int(s0.relations.get("shimu", {}).get("score", 0))   # 这场本身给江采薇的好感（CultivationHousehold.bonds）
	_state(["glutton"])
	var s := _cu()
	s.energy = 5
	_pend(s, "gy_noodles")
	var r := _play(s, 0)
	assert_str(str(r.get("error", ""))).is_equal("")
	assert_bool(r.phases.has("aside_ask")).is_true()
	assert_bool(r.texts.has("师母，这汤喝着鲜，底下是不是拿干笋和腊肉吊的底？我能先添半勺汤么？")).is_true()
	assert_bool(r.texts.has("正好。师母，谷里有什么规矩，我还没请教。")).is_true()   # 说完接回原文
	assert_int(int(s.relations.shimu.score)).is_equal(base_shimu + 3)
	assert_int(int(s.energy)).is_equal(mini(base_energy + 2, CuCore.energyCap(CuCore.D().economyVersion)))
	assert_bool(s.facts.get("trait_noodles_praised", false)).is_true()

func test_培养短枝_没有对应底子_一句都不多() -> void:
	_state(null)
	var s := _cu()
	_pend(s, "gy_noodles")
	var r := _play(s, 0)
	assert_bool(r.phases.has("aside_ask")).is_false()
	assert_bool(r.phases.has("aside")).is_false()
	assert_bool(s.facts.has("trait_noodles_praised")).is_false()

func test_培养短枝_选照常掠过_没有后果() -> void:
	_state(["glutton"])
	var s := _cu()
	_pend(s, "gy_noodles")
	var r := _play(s, 1)
	assert_bool(r.phases.has("aside")).is_false()
	assert_bool(s.facts.has("trait_noodles_praised")).is_false()

func test_培养短枝_心法_说完跳过说重的两句() -> void:
	_state(["restless"])
	var s := _cu()
	_pend(s, "gy_prelude_xinfa")
	var r := _play(s, 0)
	assert_bool(r.texts.has("那就先别盯。歇一歇，像平时那样喘匀了，再跟着我做。")).is_false()
	assert_bool(r.texts.has("（歇一歇……那就数着喘。一、二、三……三十五……三十六……）")).is_true()
	assert_int(int(s.relations.zhou.score)).is_greater_equal(2)

func test_培养短枝_拳先还是剑先_收起两样都学_所选那门加25() -> void:
	_state(["stubborn"])
	var s := _cu()
	_pend(s, "gy_fist_or_sword")
	var before := int(s.progress.get("sword", 0))
	var r := _play(s, 0, "sword")
	assert_str(str(r.get("error", ""))).is_equal("")
	assert_bool((r.choices[-1] as Array).has("both")).is_false()
	assert_int(int(s.progress.get("sword", 0)) - before).is_greater_equal(25)
	assert_bool(s.facts.get("trait_focus_one_art", false)).is_true()

func test_培养短枝_针眼在收尾里也能插() -> void:
	_state(["steady_wrist"])
	var s := _cu()
	_pend(s, "ms_thread")
	var r := _play(s, 0)
	assert_str(str(r.get("error", ""))).is_equal("")
	assert_bool(r.texts.has("……腕子没晃，针尾也没飘。倒是我看走了眼，明儿多教你两分劲。")).is_true()
	assert_bool(r.texts.has("你师父问起，就说帮我穿线。敢拿将军试针，晚饭没你的份。")).is_true()
	assert_bool(s.facts.get("trait_needle_steady", false)).is_true()

func test_培养专属选项_手上的口子_只有手笨拙计看得到() -> void:
	_state(null)
	var s := _cu()
	_pend(s, "ms_hand")
	assert_int((CuVisitors.eventScript(s.pending).choices as Array).size()).is_equal(2)
	_state(["clumsy"])
	s = _cu()
	_pend(s, "ms_hand")
	assert_int((CuVisitors.eventScript(s.pending).choices as Array).size()).is_equal(3)
	var r := _play(s, 0, "trait_clumsy_thimble")
	assert_str(str(r.get("error", ""))).is_equal("")
	assert_bool(s.facts.get("trait_thimble_given", false)).is_true()
	assert_int(int(s.relations.shimu.score)).is_equal(2)
	assert_int(int(s.progress.get("hidden", 0))).is_greater_equal(15)

func test_培养专属选项_夜归人与照价赔_任一底子都能看到() -> void:
	for who in ["shrewd", ["night_owl"]]:
		_state(who)
		var s := _cu()
		_pend(s, "gy_night_return")
		assert_bool((CuVisitors.eventScript(s.pending).choices as Array).any(func(c): return c.key == "trait_night_banter")).is_true()
	_state(["competitive"])
	var s2 := _cu()
	_pend(s2, "rep_cen_pay")
	var silver := int(G.S.silver)
	_play(s2, 0, "trait_cen_extra")
	assert_int(int(G.S.silver) - silver).is_equal(15)
	assert_bool(s2.facts.get("trait_cen_extra_pay", false)).is_true()

func test_培养短枝_山道截路_第0版不问_其余版本问了算先手() -> void:
	_state(["cautious"])
	var s := _cu()
	var e: Dictionary = CuDB.fix(Data.json("res://data/cultivation/scripts.json")).gy_road_probe
	assert_bool(e.scripts[0].has("asides")).is_false()
	_pend(s, "gy_road_probe", e.scripts[1])
	var p: Dictionary = s.pending
	var n := 0
	while p.visitor.phase == "intro" and n < 20: CuVisitors.next(p); n += 1
	assert_str(str(p.visitor.phase)).is_equal("aside_ask")
	assert_bool(CuVisitors.current(p).get("aside", false)).is_true()
	CuVisitors.choose(p, 0)
	assert_array(p.visitor.get("asideTaken", [])).is_equal([0])
	var h := _hero()
	var f := Stats.mk_foe({"name": "截路闲汉", "sp": "c_qh_raider_front_v1", "lv": 2, "st": {"str": 4, "con": 6, "agi": 3, "wil": 3, "wis": 2}})
	var d0 := int(f.def)
	Persona.battle_open([h], [f], {"edge": true})
	assert_bool(h.prio).is_true()
	assert_int(int(f.def)).is_equal(roundi(d0 * 0.8))

# ───────── 12-01 第二轮：照修订稿补接的三处、改过的夜归人 ─────────
func _keys(s: Dictionary) -> Array:
	return (CuVisitors.eventScript(s.pending).choices as Array).map(func(c): return c.key)

func test_第二轮_隔溪的灯_审慎或一点就透看得到_收尾你不是我爹只说一回() -> void:
	_state(null)
	var s := _cu()
	_pend(s, "gn_lamp")
	assert_bool(_keys(s).has("trait_pei_dyke")).is_false()
	for who in ["prudent", ["quick_wit"]]:
		_state(who)
		s = _cu()
		_pend(s, "gn_lamp")
		assert_bool(_keys(s).has("trait_pei_dyke")).is_true()
	var shi := int(G.S.ji.get("shi", 0)) if G.S.get("ji") is Dictionary else 10   # 没有 ji 时按底数 10 建（同 Persona.gain）
	var r := _play(s, 0, "trait_pei_dyke")
	assert_str(str(r.get("error", ""))).is_equal("")
	assert_bool(r.texts.has("……不对，爹，你嗓音怎么变年轻了？")).is_true()
	assert_int(r.texts.count("……你不是我爹。")).is_equal(1)
	assert_bool(r.texts.has("裴先生去后屋拿东西了，让我帮着扶一下梯子。")).is_true()
	assert_int(int(s.relations.pei.score)).is_greater_equal(3)
	assert_int(int(s.progress.get("understanding", 0))).is_greater_equal(5)
	assert_int(int(G.S.ji.shi) - shi).is_equal(2)
	assert_bool(s.facts.get("trait_pei_dyke_note", false)).is_true()

func test_第二轮_照着书做的饭_两版都接_记下来了接住收尾() -> void:
	var e: Dictionary = CuDB.fix(Data.json("res://data/cultivation/scripts.json")).gn_cook
	for vi in [0, 1]:
		_state(["likable"] if vi == 0 else "carefree")
		var s := _cu()
		_pend(s, "gn_cook", e.scripts[vi])
		var cs: Array = (s.pending.visitor.scriptSnapshot.choices as Array).map(func(c): return c.key)
		assert_bool(cs.has("trait_cook_mixed")).is_true()
		var r := _play(s, 0, "trait_cook_mixed")
		assert_str(str(r.get("error", ""))).is_equal("")
		var i: int = r.texts.find("饭做稀了，拌菜滚成菜粥。——这一条，我记下来了。")
		assert_int(i).is_greater(0)
		assert_str(str(r.texts[i + 1])).is_equal("记在哪本书里？")
		assert_bool(r.texts.has("一刻钟后")).is_true()
		assert_str(str(s.facts.get("gn_cook_style"))).is_equal("mixed")
		assert_bool(s.facts.get("trait_cook_mixed", false)).is_true()
		assert_bool(s.relations.has("peishu")).is_false()

func test_第二轮_出门的家伙_只说护腕_木鸟照常由收尾带走() -> void:
	_state(null)
	var s := _cu()
	_pend(s, "gy_zhong_kit")
	assert_bool(_keys(s).has("trait_zhong_quiet_warm")).is_false()
	_state(["taciturn"])
	s = _cu()
	_pend(s, "gy_zhong_kit")
	assert_bool(_keys(s).has("trait_zhong_quiet_warm")).is_true()
	_state("honest")   # 闷葫芦会把好感打八五折，量好感用温厚实诚
	s = _cu()
	_pend(s, "gy_zhong_kit")
	var r := _play(s, 0, "trait_zhong_quiet_warm")
	assert_str(str(r.get("error", ""))).is_equal("")
	assert_bool(r.texts.has("对了，差点忘了正事！我这木鸟镇上人不识货，城里总有几个长眼的——带一只去汉皋试试！")).is_true()
	assert_int(int(s.relations.zhong.score)).is_greater_equal(3)
	assert_int(int(s.progress.get("sewing", 0))).is_greater_equal(15)
	assert_bool(CuDB.truthy(s.facts.get("zhong_wood_bird_packed"))).is_true()
	assert_bool(s.facts.get("trait_zhong_quiet_warm", false)).is_true()

func test_第二轮_夜归人_萧白不先叫小师叔_殷红缨自报家门() -> void:
	_state(["night_owl"])
	var s := _cu()
	_pend(s, "gy_night_return")
	var r := _play(s, 0, "trait_night_banter")
	assert_str(str(r.get("error", ""))).is_equal("")
	var i: int = r.texts.find("叫我师父一声师兄，满身酒气还不走正门——您不是贼，是怕惊动师母吧？手能先松点不？")
	assert_int(i).is_greater(0)
	assert_str(str(r.texts[i + 1])).is_equal("哟，深更半夜脑子倒转得比谁都快！我叫殷红缨，你师父的小师妹，往后叫小师叔。")
	assert_bool(r.texts.has("这位姑娘是？")).is_true()
	assert_int(int(s.relations.yin.score)).is_greater_equal(3)
	assert_int(int(s.progress.get("footwork", 0))).is_greater_equal(15)

func test_第二轮_初见好感为负的人_培养存档照样读得回来() -> void:
	_state({"temper": "bold", "alloc": PLAIN_ST.duplicate(), "traits": ["loose_tongue"]})   # 裴知古 −2、徐令仪 −2−2
	var s := _cu()
	CuRelations._rel(s, "pei"); CuRelations._rel(s, "xu")
	assert_int(int(s.relations.pei.score)).is_equal(-2)
	assert_int(int(s.relations.xu.score)).is_equal(-4)
	var r: Dictionary = CuCore.recover(CuDB.copy(s))
	assert_bool(r.state != null).override_failure_message("负好感的培养存档被判坏：" + str(r.get("error"))).is_true()

func test_第二轮_第一章两处改后台词编进剧本() -> void:
	var m := FileAccess.get_file_as_string("res://data/story/gd_fq_morning.json")
	assert_bool(m.contains("这八两算补的差价")).is_true()
	assert_bool(m.contains("钱我收下")).is_false()
	assert_bool(m.contains("那几只旧款药罐")).is_true()
	var q := FileAccess.get_file_as_string("res://data/story/gd_qihe_relic.json")
	assert_bool(q.contains("夹层")).is_false()
	assert_bool(q.contains("就放最里侧，别挨着药瓶，免得沾潮。")).is_true()

func test_第一章选项攒下的修习经验_入谷建档时带进去() -> void:
	_state(["beast_fear"])
	Persona.gain("cu", "breathing", 15)
	Persona.gain("cu", "fist", 20)
	var s := CuCore.initial()
	assert_int(int(s.progress.get("breathing", 0))).is_equal(15)
	assert_int(int(s.progress.get("fist", 0))).is_equal(20)

# ───────── 五、第一章 ink 专属选项 ─────────
func _stubs(answer: Array) -> Dictionary:
	var d := {}
	for n in Story._externals_all:
		if n in ["flag", "set_flag", "toast", "toast_for", "mark", "persona_gain"]: continue
		d[n] = func(_a = null, _b = null, _c = null): pass
	d.checkpoint = func(): pass
	d.fq_answer = func(v): answer[0] = v
	return d

## 播一段剧本：选项里有 pick 这句就选它，否则选第一项；返回看到的选项与台词编号
func _ink(knot: String, pick: String, vars := {}) -> Dictionary:
	var seen := {"opts": [], "ids": [], "answer": [null]}
	await Story.play(knot, {"externals": _stubs(seen.answer), "vars": vars,
		"line": func(id, _w, _t, _o = null): seen.ids.append(id),
		"choose": func(_w, _t, o):
			seen.opts.append(o)
			var i := (o as Array).find(pick)
			return maxi(0, i)})
	return seen

func test_ink_货郎_耳根子软_身上够三两才出现_限一次() -> void:
	var s := _state(null); s.silver = 10
	var r := await _ink("qh_peddler_talk", "", {"gossip": false})
	assert_bool((r.opts[0] as Array).has("听货郎顺嘴推销“压箱底的好货”")).is_false()
	s = _state(["soft_ear"]); s.silver = 2
	r = await _ink("qh_peddler_talk", "", {"gossip": false})
	assert_bool((r.opts[0] as Array).has("听货郎顺嘴推销“压箱底的好货”")).is_false()
	s.silver = 10; s.bag = {}
	r = await _ink("qh_peddler_talk", "听货郎顺嘴推销“压箱底的好货”", {"gossip": false})
	assert_bool(r.ids.has("QP-t-T03")).is_true()
	assert_int(int(s.silver)).is_equal(7)
	assert_int(int(s.bag.get("qh_candy", 0))).is_equal(1)
	r = await _ink("qh_peddler_talk", "", {"gossip": false})
	assert_bool((r.opts[0] as Array).has("听货郎顺嘴推销“压箱底的好货”")).is_false()

func test_ink_北坡兽夹_怕狗怵狼_照样算放走灰狼() -> void:
	_state(null)
	var r := await _ink("qh_north_wolf_trap", "")
	assert_int((r.opts[0] as Array).size()).is_equal(2)
	var s := _state(["beast_fear"])
	r = await _ink("qh_north_wolf_trap", "腿直发软，远远拿长木棍把铁夹挑开")
	assert_str(str(r.answer[0])).is_equal("free")
	assert_bool(r.ids.has("HN-WT2")).is_true()
	assert_int(int(s.create.cuGrant.breathing)).is_equal(15)

func test_ink_客栈讨账_爽直豪气或拳脚有准_按当面讨清() -> void:
	for who in [["fist_true"], "bold"]:
		_state(who)
		var r := await _ink("qh_inn_tab_face_ask", "“这账今儿不结，别想走出门。”")
		assert_str(str(r.answer[0])).is_equal("face_bold")
		assert_bool(r.ids.has("QI-fa-T02")).is_true()
	_state(null)
	var r0 := await _ink("qh_inn_tab_face_ask", "")
	assert_int((r0.opts[0] as Array).size()).is_equal(2)

func test_ink_起火_背起陈伯_记carry不扣血() -> void:
	var s := _state(["tough"])
	G.S.qiheChapter = Flow.get_node("Chapter").initial()
	var r := await _ink("fq_rescue", "趁梁没塌，一把背起陈伯冲出侧口")
	assert_bool(r.ids.has("C1-05-T02")).is_true()
	assert_str(str(s.qiheChapter.records.rescue_method)).is_equal("carry")
	assert_int(int(s.create.cuGrant.foundation)).is_equal(20)
	_state(null)
	G.S.qiheChapter = Flow.get_node("Chapter").initial()
	var r0 := await _ink("fq_rescue", "")
	assert_int((r0.opts[0] as Array).size()).is_equal(2)

func test_ink_十二处专属选项都编进剧本() -> void:
	var want := {"gd_qihe_lodging": "P-03-T01", "gd_qihe_relic": "P-04-T01", "gd_fq_morning": "C1-00-T01", "gd_fq_song_basket": "C1-00B-T01",
		"gd_qh_inn_tab": "QI-fa-T01", "gd_qh_peddler_talk": "QP-t-T01", "gd_fq_aqi_back": "C1-AQ2-back-T01", "gd_fq_act_clinic": "C1-A-clinic-T01",
		"gd_qh_north_wolf_trap": "HN-WT1", "gd_qihe_reps_xu": "R1-T01", "gd_fq_rescue": "C1-05-T01", "gd_qh_hid_bandit": "HA-T01"}
	var all := ""
	for f in DirAccess.get_files_at("res://data/story"):
		if f.begins_with("gd_") and f.ends_with(".json"): all += FileAccess.get_file_as_string("res://data/story/" + f)
	for k in want: assert_bool(all.contains("id:" + want[k])).override_failure_message(k + " 没编进去").is_true()

# ───────── 六、创建页界面（2026-12-02 第三版：三步卡片；由第二版一页面板的用例改写成等价的新用例） ─────────
func _page():
	var page = preload("res://scripts/ui/char_create.gd").new()
	page.snap_mode = true
	get_tree().root.add_child(page)
	return page

func _key(page, code: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code; ev.pressed = true
	page._input(ev)

func test_第三轮_创建页_22条秉性卡与萧白六个神态图全部可加载() -> void:
	var page = _page()
	assert_object(Assets.tex(Menu.ALBUM_PAPER)).override_failure_message("缺少江湖菜单宣纸底").is_not_null()
	# 性情六张卡各有一张萧白神态图（不偏、审慎沉稳用现成开局立绘，其余四张 2026-12-02 新出）
	for id in ["", "honest", "bold", "prudent", "shrewd", "carefree"]:
		assert_bool(page.TEMPER_ART.has(id)).is_true()
		assert_object(Assets.tex(page.TEMPER_ART[id])).override_failure_message("缺少性情神态图：" + id).is_not_null()
	assert_int(page._temper_cards.size()).is_equal(6)
	assert_int(page._trait_cards.size()).is_equal(22)
	# 现成的筋骨底子每一套都合规（底 2、另 5 点、每项 2～6），名字不重复
	var names := {}
	for s in page.BODY_SETS:
		var c := Persona.blank(); c.alloc = (s.alloc as Dictionary).duplicate()
		assert_str(Persona.valid(c)).override_failure_message("底子 %s 不合规" % s.name).is_equal("")
		names[s.name] = true
	assert_int(names.size()).is_equal(page.BODY_SETS.size())
	assert_int(page._body_cards.size()).is_equal(page.BODY_SETS.size())
	page.queue_free()

func test_第三轮_创建页_选性情拨点秉性互斥与确认帖交互() -> void:
	var page = _page()
	# 初始：第一步，五项底数 2、余点 5、不偏性情、三步都还没定
	assert_int(page.step).is_equal(0)
	assert_str(str(page.choice.temper)).is_equal("")
	assert_int(Persona.alloc_left(page.choice.alloc)).is_equal(5)
	assert_array(page.picked).is_equal([false, false, false])
	# 没挑性情不能往下走
	page.next_step()
	assert_int(page.step).is_equal(0)
	assert_str(page._live.text).is_not_empty()
	# 选性情：顶部“已定”小栏写上名字，卡下说明不含攻略腔“走法”
	page._pick_temper("shrewd")
	assert_str(str(page.choice.temper)).is_equal("shrewd")
	assert_bool(page._temper_cards["shrewd"].on).is_true()
	assert_str(page._slots[0].val.text).contains("玲珑剔透")
	for ch in page._temper_detail.find_children("*", "Label", true, false):
		assert_bool((ch as Label).text.contains("走法")).is_false()
	page.next_step()
	assert_int(page.step).is_equal(1)
	# 筋骨没定不能往下走；页面里只有现成底子，不再有“自己分”
	page.go_step(3)
	assert_int(page.step).is_equal(1)
	assert_str(page._live.text).contains("先挑一套筋骨")
	page._commit_start()
	assert_str(page._live.text).contains("筋骨")
	assert_bool(page.get("_custom_link") == null).is_true()
	assert_bool(page.get("_custom") == null).is_true()
	# 现成底子：选一套即把 5 点分好
	page.pick_body("quick")
	assert_int(Persona.alloc_left(page.choice.alloc)).is_equal(0)
	assert_int(int(page.choice.alloc.agi)).is_equal(5)
	assert_bool(page._body_cards["quick"].on).is_true()
	assert_str(page._slots[1].val.text).is_equal("身轻如燕")
	page.next_step()
	assert_int(page.step).is_equal(2)
	# 秉性：翻面看说明，收下后卡片置选中、“身上”栏多一样；互斥项给出原因、卡上出一行小字，不收
	page.flip("light_fingers")
	assert_str(page._flip).is_equal("light_fingers")
	page.take("light_fingers")
	assert_str(page._flip).is_equal("")
	page._toggle_trait("beast_fear")
	assert_bool(page._trait_cards["light_fingers"].on).is_true()
	assert_str(page._trait_block_reason("clumsy")).contains("顺手牵羊")
	assert_int(page._stage_trait_box.get_child_count()).is_equal(2)
	page.flip("clumsy")
	page.take("clumsy")
	assert_bool(page.choice.traits.has("clumsy")).is_false()
	assert_str(page._back_msg.text).contains("顺手牵羊")
	assert_str(page._flip).is_equal("clumsy")
	page.flip("")
	# 小结册页打开，可以回上一步，已选保留
	page.next_step()
	assert_int(page.step).is_equal(3)
	assert_object(page.confirm_layer).is_not_null()
	assert_str(page._hero_sub_lab.text).contains("玲珑剔透")
	page.prev_step()
	assert_int(page.step).is_equal(2)
	assert_object(page.confirm_layer).is_null()
	page.go_step(0)
	assert_str(str(page.choice.temper)).is_equal("shrewd")
	assert_array(page.choice.traits).is_equal(["light_fingers", "beast_fear"])
	page.queue_free()

func test_第三版_创建页_确认后交出的选择结构不变() -> void:
	var page = _page()
	var got := [null]
	page.done.connect(func(c): got[0] = c)
	page._pick_temper("bold")
	page.pick_body("strong")
	page.go_step(2)
	page._toggle_trait("tough")
	page.go_step(3)
	page.next_step()
	var want := Persona.normalized({"temper": "bold", "alloc": {"str": 5, "con": 4, "agi": 2, "wil": 2, "wis": 2}, "traits": ["tough"]})
	assert_dict(got[0]).is_equal(want)
	assert_str(Persona.valid(got[0])).is_equal("")
	page.queue_free()

func test_第三版_创建页_寻常与随缘() -> void:
	var page = _page()
	page._do_plain()
	assert_int(page.step).is_equal(3)
	assert_bool(Persona.is_plain(page.choice)).is_true()
	assert_str(Persona.valid(page.choice)).is_equal("")
	var rng := RandomNumberGenerator.new()
	for i in 40:
		rng.seed = i
		page._do_roll(rng)
		assert_str(Persona.valid(page.choice)).override_failure_message("随缘种子 %d 不合规" % i).is_equal("")
		assert_int(page.step).is_equal(3)
		# 随缘也落在现成底子上：筋骨不让玩家自己拨
		page.go_step(1)
		assert_str(page._body_set_of(page.choice.alloc)).is_not_equal("")
		assert_int(page._stage_trait_box.get_child_count()).is_equal((page.choice.traits as Array).size())
	page.queue_free()

func test_第三版_创建页_键盘走完全程() -> void:
	var page = _page()
	var got := [null]
	page.done.connect(func(c): got[0] = c)
	_key(page, KEY_RIGHT); _key(page, KEY_RIGHT)      # 第二张：温厚实诚
	_key(page, KEY_ENTER)                              # 定
	assert_str(str(page.choice.temper)).is_equal("honest")
	_key(page, KEY_ENTER)                              # 下一步
	assert_int(page.step).is_equal(1)
	_key(page, KEY_RIGHT); _key(page, KEY_ENTER); _key(page, KEY_ENTER)
	assert_int(page.step).is_equal(2)
	assert_int(Persona.alloc_left(page.choice.alloc)).is_equal(0)
	_key(page, KEY_RIGHT)                              # 第一张长处
	_key(page, KEY_ENTER)                              # 翻面
	assert_str(page._flip).is_not_equal("")
	_key(page, KEY_ESCAPE)                             # Esc 先翻回去，不退步
	assert_str(page._flip).is_equal("")
	assert_int(page.step).is_equal(2)
	_key(page, KEY_ENTER); _key(page, KEY_ENTER)      # 再翻开、收下
	assert_int((page.choice.traits as Array).size()).is_equal(1)
	_key(page, KEY_E)                                  # 换一叠
	assert_str(page._group).is_equal("mixed")
	_key(page, KEY_DOWN); _key(page, KEY_DOWN); _key(page, KEY_DOWN)   # 走到“下一步”
	_key(page, KEY_ENTER)
	assert_int(page.step).is_equal(3)
	_key(page, KEY_ESCAPE)                             # Esc 上一步
	assert_int(page.step).is_equal(2)
	_key(page, KEY_DOWN); _key(page, KEY_DOWN); _key(page, KEY_DOWN); _key(page, KEY_ENTER)
	_key(page, KEY_ENTER)                              # 动身
	assert_object(got[0]).is_not_null()
	assert_str(str(got[0].temper)).is_equal("honest")
	page.queue_free()

func test_第三版_创建页_连点不出两张选中卡() -> void:
	var page = _page()
	for id in ["bold", "honest", "shrewd", "", "carefree", "prudent", "bold"]: page._pick_temper(id)
	var on := 0
	for id in page._temper_cards: on += 1 if page._temper_cards[id].on else 0
	assert_int(on).is_equal(1)
	page.go_step(1); page.go_step(0); page.go_step(1)
	for id in ["strong", "quick", "clever"]: page.pick_body(id)
	on = 0
	for id in page._body_cards: on += 1 if page._body_cards[id].on else 0
	assert_int(on).is_equal(1)
	page.go_step(2)
	for id in ["tough", "tough", "tough"]: page.flip(id); page.take(id)
	assert_array(page.choice.traits).is_equal(["tough"])
	assert_int(page._stage_trait_box.get_child_count()).is_equal(1)
	page.queue_free()

# ───────── 七、第四轮收尾修复验证 ─────────
func test_第四轮_A3_筋骨有余点时仍可卸下秉性_透支才拦() -> void:
	var page = _page()
	# 此时筋骨余点 5
	assert_int(Persona.alloc_left(page.choice.alloc)).is_equal(5)
	page._toggle_trait("light_fingers")
	assert_bool(page.choice.traits.has("light_fingers")).is_true()
	# 有余点时再次点击必须能顺利卸下
	page._toggle_trait("light_fingers")
	assert_bool(page.choice.traits.has("light_fingers")).is_false()
	# 挑了短处（+2份）+ 长处（-3份、-2份，余0）时，卸短处会透支份量才拦截，且提示份量透支而非筋骨余点
	page._toggle_trait("frail")
	page._toggle_trait("quick_wit")
	page._toggle_trait("nimble")
	page._toggle_trait("frail")
	assert_bool(page.choice.traits.has("frail")).is_true()
	assert_str(page._live.text).contains("份量透支")
	# 卸掉长处则照常成功
	page._toggle_trait("nimble")
	assert_bool(page.choice.traits.has("nimble")).is_false()
	page.queue_free()

func test_第四轮_夜猫子守路战触发夜战加成() -> void:
	_state(["night_owl"])
	var opt: Dictionary = preload("res://scripts/battle/lesson.gd").build("road", {"learned": true})
	assert_bool(bool(opt.get("night", false))).is_true()
	var h := _hero(); var spd0 := int(h.spd)
	Persona.battle_open([h], [], opt)
	assert_int(int(h.spd)).is_equal(spd0 + 1)
	assert_float(Persona.dodge_of(h)).is_equal(float(h.dodge) + 5.0)
	# 寻常萧白不受影响
	_state(null)
	var h0 := _hero(); var spd_plain := int(h0.spd)
	Persona.battle_open([h0], [], opt)
	assert_int(int(h0.spd)).is_equal(spd_plain)
	assert_float(Persona.dodge_of(h0)).is_equal(float(h0.dodge))

func test_第四轮_略生分初见负好感不进赔礼模式_真得罪才赔礼() -> void:
	_state("honest")   # 对岑霜、阿七初见 −2
	var b: Dictionary = Npc.bond_get("aqi")
	assert_int(int(b.score)).is_equal(-2)
	assert_bool(bool(b.get("amends", false))).is_false()
	assert_str(str(b.stage)).is_equal("初识")
	# 送寻常吃食（bun）不应被赔礼模式拒收，且可正常涨过 0
	var p: Dictionary = Npc.core.people().aqi
	var j: Dictionary = Npc.gift.judge(p, "bun")
	assert_bool(bool(j.get("amends", false))).is_false()
	assert_str(str(j.kind)).is_not_equal("amend-no")
	G.S.bag = {"bun": 1}
	var res: Dictionary = Npc.gift.give(p, "bun")
	assert_int(int(res.after)).is_greater_equal(0)
	# 若真的被扣分跌到负（得罪过），立刻进赔礼模式与冷淡
	Npc.bond_add("aqi", -10, {"quiet": true})
	var b2: Dictionary = Npc.bond_get("aqi")
	assert_bool(bool(b2.get("amends", false))).is_true()
	assert_str(str(b2.stage)).is_equal("冷淡")
	var j2: Dictionary = Npc.gift.judge(p, "bun")
	assert_bool(bool(j2.get("amends", false))).is_true()

func test_第四轮_照价赔台词与实得十五两一致() -> void:
	_state(["competitive"])
	var s := _cu()
	_pend(s, "rep_cen_pay")
	var r := _play(s, 0, "trait_cen_extra")
	assert_bool(r.texts.has("……小兄弟倒是不肯吃半点亏。行，伤药钱我另加十五两，收条上写明。")).is_true()
	assert_bool(r.texts.any(func(t): return str(t).contains("三十两"))).is_false()

func test_第四轮_第一章与培养专属选项小签标记() -> void:
	_state(["light_fingers"])
	# ink 选择标签能提取到 persona:light_fingers
	var got_all := []
	await Story.play("fq_aqi_back", {"externals": _stubs([null]),
		"line": func(_id, _w, _t, _o = null): pass,
		"choose": func(_w, _t, o):
			got_all.append(Dialog.pending_choice_tags.duplicate())
			return maxi(0, (o as Array).find("“刚才递钱时，你指头蹭了我袖口。”"))})
	assert_int(got_all.size()).is_greater_equal(1)
	var got_tags: Array = got_all[0]
	assert_int(got_tags.size()).is_equal(3)
	assert_array(got_tags[0]).is_empty()
	assert_array(got_tags[2]).contains_exactly(["light_fingers"])
	# Dialog._choice_button 仅给专属选项挂小签，普通选项不挂
	var b_plain: Button = Dialog._choice_button(0, "普通回答", 17, {})
	assert_bool(b_plain.has_meta("persona_badge")).is_false()
	var badge := Persona.badge_info(["light_fingers"])
	var b_trait: Button = Dialog._choice_button(2, "“刚才递钱时，你指头蹭了我袖口。”", 17, badge)
	assert_bool(b_trait.has_meta("persona_badge")).is_true()
	assert_str(str(b_trait.get_meta("persona_badge").name)).is_equal("顺手牵羊")
	b_plain.free(); b_trait.free()
	# 培养选项同理
	var cu_plain: Button = CuStory.answer("visitor-choice", "0", "普通回答")
	assert_bool(cu_plain.has_meta("persona_badge")).is_false()
	var cu_trait: Button = CuStory.answer("visitor-choice", "1", "专属回答", null, ["light_fingers"])
	assert_bool(cu_trait.has_meta("persona_badge")).is_true()
	assert_str(str(cu_trait.get_meta("persona_badge").name)).is_equal("顺手牵羊")
	cu_plain.free(); cu_trait.free()
