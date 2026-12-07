extends Node
var title: Node = null
## 启动：读命令行（测试与截图用），否则进标题页。
## 测试参数（-- 之后）：--scene=<场景id> [--at=x,y] [--capture=毫秒,毫秒 --out=目录] [--quit-after=毫秒]

func _ready() -> void:
	# 游戏名 2026-12-07 定为《江湖纪行：风起栖河》。工程名 config/name 不改：它决定存档目录，改了玩家旧档就找不到了
	DisplayServer.window_set_title("江湖纪行：风起栖河")
	# 后台测试（tools/gd_bg.sh）要求窗口开在虚拟屏上：不在就立刻退出，免得在用户的实际屏幕上跑
	# 只管带窗口的运行：无头的测试与截图并行时也会读到同一份 override.cfg，它们本来就不开窗口
	if ProjectSettings.has_setting("selftest/expect_screen") and DisplayServer.get_name() != "headless":
		var want := int(ProjectSettings.get_setting("selftest/expect_screen"))
		var sc := DisplayServer.window_get_current_screen()
		var sz := DisplayServer.screen_get_size(sc)
		var want_sz := str(ProjectSettings.get_setting("selftest/expect_screen_size", ""))
		if sc != want or (want_sz != "" and "%dx%d" % [sz.x, sz.y] != want_sz):
			printerr("【gd_bg】窗口没在虚拟屏上（在第 %d 块屏 %s，应在第 %d 块 %s），不跑了" % [sc, sz, want, want_sz])
			get_tree().quit(3); return
		print("【gd_bg】窗口在虚拟屏上：第 %d 块屏 %s" % [sc, sz])
		# 并行试玩（2026-11-30）：gd_bg.sh 的 GD_SLOT 把窗口摆在虚拟屏左半或右半，两个窗口不重叠
		var slot := str(ProjectSettings.get_setting("selftest/slot", ""))
		if slot in ["left", "right"]:
			var half := sz.x / 2
			var wsz := DisplayServer.window_get_size()
			var x := (half if slot == "right" else 0) + maxi((half - wsz.x) / 2, 0)
			DisplayServer.window_set_position(DisplayServer.screen_get_position(sc) + Vector2i(x, maxi((sz.y - wsz.y) / 2, 0)))
			print("【gd_bg】窗口摆在虚拟屏%s半：%s" % ["左" if slot == "left" else "右", DisplayServer.window_get_position()])
	await get_tree().process_frame   # 等流程模块装好（Flow 延后安装）
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	await run(args)

## 按测试参数进入对应画面（也给批量截图 tests/shots.gd 逐步调用）
func run(args: Dictionary) -> void:
	if args.has("checkall"):
		add_child(load("res://scripts/tests/check_all.gd").new())
		return
	if args.has("shots") and not args.has("walkthrough"):   # 带 --walkthrough 时 --shots 是自动通关的截图目录，不是批量清单
		var r: Node = load("res://scripts/tests/shots.gd").new()
		r.boot = self; r.list_path = args.shots
		add_child(r)
		return
	if args.has("portrait-snap"):
		# 立绘对齐截图（2026-11-24）：--portrait-snap=<输出目录>，见 tests/portrait_snap.gd
		var ps: Node = load("res://scripts/tests/portrait_snap.gd").new()
		if args["portrait-snap"] != "1": ps.out = args["portrait-snap"]
		add_child(ps)
		return
	if args.has("art-snap"):
		# 精灵表核对截图（2026-11-25）：--art-snap=<输出目录>，见 tests/art_snap.gd
		var asn: Node = load("res://scripts/tests/art_snap.gd").new()
		if args["art-snap"] != "1": asn.out = args["art-snap"]
		add_child(asn)
		return
	if args.has("north-snap"):
		# 后山北坡实机截图（2026-11-25）：--north-snap=<输出目录>，见 tests/north_snap.gd
		var ns: Node = load("res://scripts/tests/north_snap.gd").new()
		if args["north-snap"] != "1": ns.out = args["north-snap"]
		add_child(ns)
		return
	if args.has("backhill-snap"):
		# 后山两张图的树、草药、镜头实机截图（2026-11-27）：--backhill-snap=<输出目录>，见 tests/backhill_snap.gd
		var bs: Node = load("res://scripts/tests/backhill_snap.gd").new()
		if args["backhill-snap"] != "1": bs.out = args["backhill-snap"]
		add_child(bs)
		return
	if args.has("backhill-v3-snap"):
		# 后山两张图第三轮实走验收截图（2026-12-01，brief3.md）：--backhill-v3-snap=<输出目录>，见 tests/backhill_v3_snap.gd
		var b3: Node = load("res://scripts/tests/backhill_v3_snap.gd").new()
		if args["backhill-v3-snap"] != "1": b3.out = args["backhill-v3-snap"]
		add_child(b3)
		return
	if args.has("cg-snap"):
		# 过场 CG 实机截图（2026-11-27）：--cg-snap=<输出目录>，见 tests/cg_snap.gd
		var cs: Node = load("res://scripts/tests/cg_snap.gd").new()
		if args["cg-snap"] != "1": cs.out = args["cg-snap"]
		add_child(cs)
		return
	if args.has("legacy-snap"):
		# 旧战斗精灵清理后的实机核对（2026-11-27）：--legacy-snap=<输出目录>，见 tests/legacy_snap.gd
		var ls: Node = load("res://scripts/tests/legacy_snap.gd").new()
		if args["legacy-snap"] != "1": ls.out = args["legacy-snap"]
		add_child(ls)
		return
	if args.has("create-snap"):
		# 角色创建页实机截图（2026-12-01）：--create-snap=<输出目录>，见 tests/create_snap.gd
		var crs: Node = load("res://scripts/tests/create_snap.gd").new()
		if args["create-snap"] != "1": crs.out = args["create-snap"]
		add_child(crs); return
	if args.has("title-room-snap"):
		# 标题页扩位实机截图（2026-12-02）：--title-room-snap=<输出目录> [--title-room-small=1]，见 tests/title_room_snap.gd
		var trs: Node = load("res://scripts/tests/title_room_snap.gd").new()
		if args["title-room-snap"] != "1": trs.out = args["title-room-snap"]
		trs.small = args.has("title-room-small")
		add_child(trs); return
	if args.has("create-balance"):
		# 角色创建平衡测算（2026-12-01）：--create-balance=<每格场数>，见 battle/sim.gd create_report
		Boar.install()
		print(BattleSim.create_report(int(args["create-balance"]) if args["create-balance"] != "1" else 600))
		get_tree().quit()
		return
	if args.has("north-sim"):
		# 野猪王数值校准（2026-11-25）：--north-sim=<每档场数>，无界面打完打印胜率表，见 battle/sim.gd
		Boar.install()
		print(BattleSim.report(int(args["north-sim"]) if args["north-sim"] != "1" else 2000))
		get_tree().quit()
		return
	if args.has("summon-snap"):
		# 头目招援实机截图（2026-11-27）：--summon-snap=<输出目录>，见 tests/summon_snap.gd
		var ss: Node = load("res://scripts/tests/summon_snap.gd").new()
		if args["summon-snap"] != "1": ss.out = args["summon-snap"]
		add_child(ss)
		return
	if args.has("charge-snap"):
		# 野猪王冲撞预告实机截图（2026-12-01 终验复玩 C-42）：--charge-snap=<输出目录>，见 tests/charge_snap.gd
		var cs: Node = load("res://scripts/tests/charge_snap.gd").new()
		if args["charge-snap"] != "1": cs.out = args["charge-snap"]
		add_child(cs)
		return
	if args.has("fix4-snap"):
		# 第一章末轮复玩第四批实机截图（2026-12-02）：--fix4-snap=<输出目录> --fix4-part=<段,段>，见 tests/fix4_snap.gd
		var f4: Node = load("res://scripts/tests/fix4_snap.gd").new()
		if args["fix4-snap"] != "1": f4.out = args["fix4-snap"]
		f4.parts = str(args.get("fix4-part", "")).split(",", false)
		add_child(f4)
		return
	if args.has("north-prep"):
		# 野猪王备战组合胜率（2026-12-01 终验复玩 C-21）：--north-prep=<每格场数> [--armor=mianjia] [--defend=0 不防御的打法]，见 battle/sim.gd prep_report
		Boar.install()
		print(BattleSim.prep_report(int(args["north-prep"]) if args["north-prep"] != "1" else 1000, str(args.get("armor", "cloth")), str(args.get("defend", "1")) != "0"))
		get_tree().quit()
		return
	if args.has("north-tune"):
		# 野猪王试数（2026-11-27 加招援后）：--north-tune=<一个 JSON 文件，里面是一组 tune>，见 battle/sim.gd tune_report
		Boar.install()
		print(BattleSim.tune_report(JSON.parse_string(FileAccess.get_file_as_string(args["north-tune"])), int(args.get("n", "600"))))
		get_tree().quit()
		return
	if args.has("savecheck"):
		add_child(load("res://scripts/tests/savecheck.gd").new())
		return
	if args.has("menu-sweep"):
		add_child(load("res://scripts/tests/menu_sweep.gd").new())
		return
	if args.has("story-snap"):
		add_child(load("res://scripts/tests/story_snap.gd").new())
		return
	if args.has("sweep-npc"):
		add_child(load("res://scripts/tests/sweep_npc.gd").new())
		return
	if args.has("sidesweep"):
		# 开始部分支线逐条走通（2026-11-30，测试入口，见 tests/side_sweep.gd、docs/branch-coverage.md 第八节）
		add_child(load("res://scripts/tests/side_sweep.gd").new())
		return
	if args.has("walkthrough"):
		add_child(load("res://scripts/tests/walkthrough.gd").new())
		return
	if args.has("scene"):
		G.S = G.new_state()
		G.S.prologue = Flow.prologue().fresh()
		G.S.name = "萧白"; G.S.party = []; G.S.unlocked = {}
		var d0 := G.derived(G.S); G.S.hp = d0.mhp; G.S.mp = d0.mmp
		if args.has("stage"):
			# 调试：--stage=done 表示序章已过；--chapter=<stage>,<halfDay> 造出主线状态
			G.S.prologue.arrival.stage = args.stage; G.S.prologue.arrival.borrowed = args.stage == "done"
		if args.has("chapter"):
			var c: PackedStringArray = args.chapter.split(",")
			G.S.qiheChapter = Flow.get_node("Chapter").initial(); G.S.qiheChapter.stage = c[0]
			if c.size() > 1: G.S.qiheChapter.halfDay = int(c[1])
		G.save_key = "debug"
		G.mode = "scene"
		await Assets.preload_keys(World.scene_asset_keys(args.scene))
		# --arrive=x,y（世界像素）：照换场进场那样落点（走 enter_scene_now 的 at，进场落点离边太近会往里挪，2026-12-01 终验复玩 C-34 截图用）
		if args.has("arrive"):
			var pa: PackedStringArray = args.arrive.split(",")
			World.enter_scene_now(args.scene, [float(pa[0]) / World.TS, float(pa[1]) / World.TS])
		else: World.enter_scene_now(args.scene)
		if args.has("at"):
			var p: PackedStringArray = args.at.split(",")
			World.player.x = float(p[0]); World.player.y = float(p[1]); World.snap_cam()
		if args.has("dir"): World.player.dir = args.dir
		if args.has("dark"): World.cur.dark = "rgba(13,22,32,.32)"
		# 截图用（2026-11-25）：--ambience 按 --chapter 的时段把傍晚的光设上（正常流程由 Chapter.go／refresh 设，这个调试入口不走它们）；
		# --dusk-old 换成 11-24 那版平铺暗棕色罩，只为出新旧对比图
		if args.has("ambience"): Flow.get_node("Chapter").apply_ambience()
		if args.has("dusk-old"):
			World.cur.erase("dusk"); World.cur.erase("lights")
			World.cur.dark = Flow.get_node("Chapter").DUSK_TINT_OLD; World.cur.heroLight = 0.01
		if args.has("rod"): World.cur.holdingRod = true; World.player.alpha = 0   # 截图用（2026-11-08）：后山持棍小人
		if args.has("hide-player"): World.player.alpha = 0   # 试玩审查铺图用（2026-11-09）：镜头跟着主角走，主角会被放到屋顶、柱头上，截图时藏起来
		if args.has("no-npcs"):
			World.cur.npcs = []; World.npcs = []; World.wanderers = []
		UI.hud()
	elif args.has("state"):
		# 对照用：载入从原版页面导出的存档（tools/capture_web.cjs --state=文件），再打开指定界面
		G.S = G._fix_numbers(JSON.parse_string(FileAccess.get_file_as_string(args.state)))
		G.save_key = G.new_journey_key() if args.has("savetest") else "debug"; G.mode = "scene"
		await Assets.preload_keys(World.scene_asset_keys(G.S.scene))
		# enter_scene_now 会把 G.S.x／y 改成场景起点，先记下存档里的位置（2026-12-01 终验复玩截图：原来存档里的站位不生效，一律站在起点）
		var at0 := Vector2(float(G.S.x), float(G.S.y))
		World.enter_scene_now(G.S.scene)
		World.player.x = at0.x; World.player.y = at0.y; G.S.x = at0.x; G.S.y = at0.y; World.snap_cam()
		Flow.prologue().apply_scene(World.cur)
		UI.hud()
		if args.has("savetest"): add_child(load("res://scripts/tests/save_test.gd").new())
		if args.has("open"):
			await get_tree().create_timer(0.5).timeout
			get_node("/root/Menu").open(args.open, "hero")
	elif args.has("battle") or args.has("menu") or args.has("cultivation") or args.has("npc"):
		# 子系统单独调试入口：--battle=<预设> / --menu=<页> / --cultivation=<场景> / --npc=<人物>
		for k in ["battle", "menu", "cultivation", "npc"]:
			if args.has(k):
				var node: Node = {"battle": Battle, "menu": Menu, "cultivation": Cultivation, "npc": Npc}[k]
				node.debug_start(args[k])
	else:
		# 标题页挂在根节点下，启动节点留着（测试用的截图、自动推进协程在这里跑）
		var t: Node = load("res://scenes/title.tscn").instantiate()
		get_tree().root.add_child.call_deferred(t)
		title = t
	if args.has("press-enter"):
		_press_enter()
	if args.has("autoplay"):
		_autoplay(int(args.autoplay) if args.autoplay != "1" else 700)
	if args.has("click-new"):
		await get_tree().create_timer(float(args["click-new"]) / 1000.0).timeout
		G.auto_create = {}   # 2026-12-01 自动点“从头开始”不弹角色创建页，按寻常萧白开局
		if is_instance_valid(title): title._new_journey()
	if args.has("until"):
		_until(args.until, args.get("out", "user://cap"))
	if args.has("capture"):
		_capture(args.capture.split(","), args.get("out", "user://cap"))
	if args.has("pathbench"):
		# 寻路耗时：从当前位置到地图各处随机点
		var ms := []
		for i in 20:
			var tx := randf_range(40, World.WW - 40); var ty := randf_range(40, World.WH - 40)
			var t0 := Time.get_ticks_usec(); var p = World.find_path(tx, ty)
			ms.append((Time.get_ticks_usec() - t0) / 1000.0)
		ms.sort(); print("寻路 20 次：中位 %.1f ms，最慢 %.1f ms" % [ms[10], ms[19]])
		get_tree().quit()
	if args.has("fps"):
		# 帧率测试：关垂直同步，统计 5 秒内的平均帧时与最慢帧
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		await get_tree().create_timer(2.0).timeout
		var times := []; var t0 := Time.get_ticks_usec(); var last := t0
		while Time.get_ticks_usec() - t0 < 5_000_000:
			await get_tree().process_frame
			var now := Time.get_ticks_usec(); times.append(now - last); last = now
			if args.fps == "walk": World.keys = {"right": 1} if (now / 1_000_000) % 2 == 0 else {"left": 1}
		times.sort()
		var avg := 0.0
		for t in times: avg += t
		avg /= times.size()
		print("帧数 %d，平均 %.2f ms（%.0f FPS），中位 %.2f ms，最慢 1%% %.2f ms" % [times.size(), avg / 1000.0, 1e6 / avg, times[times.size() / 2] / 1000.0, times[int(times.size() * 0.99)] / 1000.0])
		get_tree().quit()
	if args.has("quit-after"):
		await get_tree().create_timer(float(args["quit-after"]) / 1000.0).timeout
		get_tree().quit()

## 推进到含指定文字的台词，等 2.5 秒截图后退出
func _until(text: String, out: String) -> void:
	DirAccess.make_dir_recursive_absolute(out)
	while true:
		await get_tree().create_timer(0.25).timeout
		if Dialog.visible_now() and text in Dialog._full or (Dialog.visible_now() and (text in Dialog.txt.text or text in Dialog.prompt_raw)):
			break
		if Dialog.visible_now():
			if Dialog._go.is_valid(): Dialog._go.call()
			elif Dialog._choice_cb.is_valid(): Dialog._choice_cb.call(0)
	await get_tree().create_timer(2.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/line.png")
	get_tree().quit()

## 测试：战斗中每 0.3 秒按一次回车（选默认指令、确认目标），检查战斗能从头打到结算
func _press_enter() -> void:
	while true:
		await get_tree().create_timer(0.3).timeout
		if G.mode == "battle" or Dialog.visible_now():
			for pressed in [true, false]:
				var e := InputEventKey.new(); e.keycode = KEY_ENTER; e.physical_keycode = KEY_ENTER; e.pressed = pressed
				Input.parse_input_event(e)

## 测试用自动推进：对白每隔 ms 推进一次，选项选第一个
func _autoplay(ms: int) -> void:
	while true:
		await get_tree().create_timer(ms / 1000.0).timeout
		if Dialog.visible_now():
			if Dialog._go.is_valid(): Dialog._go.call()
			elif Dialog._choice_cb.is_valid(): Dialog._choice_cb.call(0)

func _capture(times: PackedStringArray, out: String) -> void:
	DirAccess.make_dir_recursive_absolute(out)
	var t0 := Time.get_ticks_msec()
	for t in times:
		var ms := int(t)
		while Time.get_ticks_msec() - t0 < ms: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/cap_%05d.png" % [out, ms])
	get_tree().quit()
