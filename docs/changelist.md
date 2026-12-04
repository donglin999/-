# 改动清单（两个工作区共用）

状态：现行　最后核对：2026-10-21

规则见 R-文档-03（[规则登记表](rules/规则登记表.md)）。这份清单让接手的 agent 知道别人做了什么、正在做什么。细节写在各自的更新记录里，这里只写一条摘要和链接。

## 怎么用

1. **开工前**：读最近几天的条目和全部“进行中”。别人正在改的文件、场次、素材，先别动；必须动的，先问用户。
2. **动手时**：在“条目”最上面加一条，状态写“进行中”，写明工作区和范围。
3. **完成或交接时**：把自己那条改成结果，补上更新记录链接。只改自己的条目，别人的有误就告诉用户。
4. **检查**：2026-10-21 起，两个工作区 `docs/updates/` 里的每份更新记录都要在这里有链接。`python3 xiaojianghu/tools_docs/check_docs.py` 会检查，发布构建也会跑，漏登会失败。

条目格式：

```markdown
### 2026-10-21 · 标题
- 工作区：xiaojianghu-legacy-prologue ／ xiaojianghu ／ 两边
- 谁：Claude Code（会话主题）／ Codex ／ ……
- 状态：进行中 ／ 本地完成 ／ 已提交 ／ 已发布（分开写）
- 范围：改了哪些文件、场次、素材
- 更新记录：链到本工作区 docs/updates/ 下的那份记录（Markdown 链接，相对本页路径）
- 留给接手的人：未完成、待拍板、要注意的坑
```

## 条目

### 2026-12-04 · 知识图谱第 1～3 期：角色／外观／素材血缘、剧情与世界、战斗与数值
- 工作区：两边
- 谁：Claude Code（主会话）
- 状态：本地完成，未发布
- 范围：新增 `xiaojianghu/docs/graph/`（`graph.json` 真相库、`README.md` 字段说明）和 `xiaojianghu/tools_graph/`（`graph.py` 核心、`brief.py` 开工查询、`check_graph.py` 校验、`seed_graph.py` 建档、`import_story.py` 灌剧情、`import_combat.py` 灌战斗、`test_graph.py` 28 个用例）。`tools_common/imggen.py` 出图前查 `--ref`：参考图是 stale／archived 素材就拒绝并给出母图路径（R-生图-05）。`xiaojianghu-godot/tools/selftest.py` 加“知识图谱校验”“图谱工具自测”两项。数据：57 个角色（登记表导入、带别名）、6 个外观、32 张素材（现用 21／过时 4／归档 7）、112 个场次（汉皋前 24＋培养剧本 88）、11 个地点、84 条定稿事实、9 个前置标记、28 个招式（5 个有角色归属）、4 个敌人、技能图标与命中特效图集 11 张。
- 更新记录：暂无
- 留给接手的人：立绘图在 `docs/review/` 下、被 `.gitignore` 排除，换机器要先有这些图，否则 `check_graph.py` 会报 `E-PATH`；等立绘入库 `game/assets` 后把 `graph.json` 的 path 改过去。8 个场次简称还没对上角色（`world.unmapped_actors`）。表情差分和 `story-hooks.json` 回扣关键词还没接进图谱。加新图先跑 `brief.py <角色>`，再按 `docs/graph/README.md` 的步骤登记，改完必须过 `check_graph.py`。

### 2026-12-04 · 立绘局部修订：叶蘅裙摆收层（取乙，已换定稿）、岑霜姿势（不采用）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（主会话）
- 状态：本地完成（未提交、未发布）
- 范围：`docs/review/handdrawn-cast-test/ye_v5/skirt_fix/`（第一版局部重绘，弃）、`ye_v5/skirt_fix2/`（重出的三版 `jia.png`／`yi.png`／`bing.png`、提示词、对照图和 `README.md`）；`chapter1/final_ye/ye_opening.png` 换成乙版（框 170,1150–760,1415 蒙版局部重绘，只动下半截裙摆），换前原图留作 `ye_opening_before_skirt_patch.png`，`chapter1/final_ye/README.md` 已更新。`censhuang_pose_v1/`、`censhuang_pose_v2/` 是岑霜两版姿势候选，用户决定保持原稿，仅留档，定稿 `<heroines>` 未动。
- 更新记录：暂无（按用户要求结果在会话里汇报，暂不走评审台）
- 留给接手的人：叶蘅原设定（`ye_v5/cast.py`）裙子只有“米白长裙＋一层浅灰薄裙片”两层，成图三四层属出图跑偏；乙版把碎层收成宽褶、轮廓和别处没动，但裙下仍能看出两道裙边（用户认可）。图还没进游戏（chapter1 立绘入库一直是待办）。岑霜的姿势候选（高开衩／低开衩）没有采用，`heroines_v11` 的设定没改。

### 2026-12-02 · 标题页人物改成“一小堆一小堆各干各的”（落脚点、小堆位置、按人数分档的摆法）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行子任务，按 `xiaojianghu-godot/docs/review/2026-12-02-title-groups/brief.md`）
- 状态：本地完成（未提交、未发布）
- 范围：底图加四处落脚点（煮茶的火堆、石桌石凳、草席倒木、兵器架行李；局部重绘 4 次，整张没重出），另存 `game/assets/ui/title/title5_bg_20261202.webp`，新增道具图集 `title5_props`、火苗 `title5_fire`、青烟 `title5_smoke`、遮罩 `title5_bgmask`；上一版 `title4_bg`、`title4_bgmask` 移到 `xiaojianghu-godot/_attic/2026-12-02-title-groups/`。`game/scripts/ui/title.gd`：`SPOTS` 20 个位置分七小堆、带朝向（相反就水平翻转），`TIERS` 按人数分五档，`POSES` 姿势词表 10 种，道具和人一起排前后。`game/scripts/tests/title_room_snap.gd` 改写；12 张占位小人在 `game/assets/ui/title/_placeholder/`（带 `.gdignore`，只给截图脚本用，不是正式同伴）。`game/test/title_cast_1201_test.gd`（30 个用例全过）、截图基线 `tests/shots/baseline/title.png`（只更新这一张）、规格 `docs/specs/flow/11-标题页.md`。截图在 `build/test-shots/2026-12-02-标题页分堆/`。
- 更新记录：[2026-12-02-title-groups](../../xiaojianghu-godot/docs/updates/2026-12-02-title-groups.md)
- 留给接手的人：没有跑全套自测和 Web 导出。以后给新同伴出首页图：从规格 §2.3 的姿势词表挑一种，在 `FIG` 写朝向、在 `CAST` 写姿势和惯用位置。1～4 人时下方仍偏空、道具比例偏大、占位小人画风和正式人物不完全一致，见更新记录“还不够好的地方”。`title.gd` 里的说明文字要避开字体里没有的字（这次避开了炉、墩、枕、汽）。

### 2026-12-02 · 游戏名定为《侠影录》（标题字、胜败朱印、窗口标题）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（主会话）
- 状态：本地完成，未提交
- 范围：`game/scripts/ui/title.gd`、`game/scripts/battle/screen.gd`、`game/scripts/core/boot.gd`、`game/data/bui/`（新印图加索引一条）、`game/test/title_cast_1201_test.gd`、`docs/specs/flow/11-标题页.md`
- 更新记录：[2026-12-02-game-name](../../xiaojianghu-godot/docs/updates/2026-12-02-game-name.md)
- 留给接手的人：工程名 `config/name` 故意没改（决定存档目录）；目录名、导出包名、旧文档里的“小江湖”没动。Steam 上有同名游戏，已告知用户，待用户定是否换名。

### 2026-12-02 · 标题页给同伴留够位置（重出崖台底图，同伴位置从 4 个扩到 14 个）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行子任务，按 `xiaojianghu-godot/docs/review/2026-12-02-title-room/brief.md`）
- 状态：本地完成（未提交）
- 范围：新底图 `game/assets/ui/title/title4_bg_20261202.webp`（1536×1024，宽阔的多层崖台，出图 2 次挑 1，没有局部重绘）和新动效遮罩 `title4_bgmask_20261202.webp`，旧底图、旧遮罩移到 `_attic/2026-12-02-title-room/`；`game/scripts/ui/title.gd`（坐标改按底图像素，`SLOTS` 14 个同伴位，`CAST`、`cast_order`、`assign` 按出战优先、入队先后分位置，放不下的不显示，`CAMS` 近景、拉远两档镜头，云雾鸟叶重新对位）、`game/shaders/title_bg.gdshader`、`game/scripts/core/boot.gd`（加 `--title-room-snap`）、新截图脚本 `game/scripts/tests/title_room_snap.gd`、`game/test/title_cast_1201_test.gd`（23 个用例全过）、截图基线 `tests/shots/baseline/title.png`（只更新这一张）、规格 `docs/specs/flow/11-标题页.md`。截图在 `build/test-shots/2026-12-02-标题页扩位/`。
- 更新记录：[2026-12-02-title-room](../../xiaojianghu-godot/docs/updates/2026-12-02-title-room.md)
- 留给接手的人：没有跑全套自测和 Web 导出。以后给新同伴出首页图：在 `CAST` 登记一行并写姿势，坐姿的图按要坐的那块石头高度画。只有一两个人时下方平台偏空、拉远镜头时人小约 15%，见更新记录“还不够好的地方”。

### 2026-12-02 · 汉皋城前遗留四件事（剑战画面、南门退场、小豆偏白点、殷红缨按人立绘）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行子任务，按 `xiaojianghu-godot/docs/review/2026-12-02-leftovers/brief.md`）
- 状态：本地完成（未提交、未发布）
- 范围：①桃木剑实战画面只查没改，`game/scripts/tests/fix4_snap.gd` 加 `swordfight` 截图段；②南门殷红缨跑开时周砚在同一席叠脸，`game/scripts/cultivation/cu_story.gd` 改成等她退出大半再进场（`enter_delay`），`cu_shot.gd` 加 `seq=` 逐句连拍，`game/test/cu_story_layout_test.gd` 加三条；③`household-v1/dou_surprise.png` 发梢和衣领间剩的白底抠掉，旧图在 `xiaojianghu-godot/_attic/2026-12-02-leftovers/`；④新出殷红缨“按住人”Q 版立绘 `household-v1/yin_pin.png`（表情名 `pin`，生图 2 次用第 2 张），接进 `gy_night_return` 7 句：改了 `game/data/cultivation/scripts.json`（只改表情字段，台词没动）、`actor_layout.json`、`game/data/runtime/globals.json`（表情清单）。规格 `docs/specs/cultivation/48`、`53` 同步。
- 更新记录：[2026-12-02-thin-walls](../../xiaojianghu-godot/docs/updates/2026-12-02-thin-walls.md)（末尾“遗留四件事”）
- 留给接手的人：没跑全套自测和 `sync_assets`；换图后已 `godot --headless --import`。夜归人机灵话分支里她接话的两句仍是举壶大笑那张（剧本原写法），要不要也换成 `pin` 待定。装桃木剑的普通攻击画面没拍。

### 2026-12-02 · 角色创建页第三版（三步卡片，带动画）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行子任务，按 `xiaojianghu-godot/docs/review/2026-12-02-create-cards/brief.md`）
- 状态：本地完成（未提交）
- 范围：重写 `game/scripts/ui/char_create.gd`：一屏只定一件事，性情（六张萧白神态卡）→ 筋骨（六套现成底子卡，另有“自己分”）→ 秉性（三叠、翻面、收下飞进“身上”栏、铜钱表示份量）→ 小结册页；顶部“已定”小栏，寻常、随缘（洗牌），键盘可走完，全部过渡走缓动，`snap_mode` 直接到终态。新出 4 张萧白神态图（`game/assets/ui/char-create/temper_*.webp`，当前源各出一次，记录在 `xiaojianghu-godot/docs/review/2026-12-02-create-cards/art/`），不偏、审慎沉稳用现成开局立绘。同步 `game/scripts/tests/create_snap.gd`、`game/test/character_create_1201_test.gd`（界面用例改写并加到 69 个）、规格 `docs/specs/system/07-角色创建.md`。`persona.gd` 的规则、数值、文案没有动。截图 97 张在 `build/test-shots/2026-12-02-角色创建重做/v3/`。
- 更新记录：[2026-12-02-create-cards](../../xiaojianghu-godot/docs/updates/2026-12-02-create-cards.md)
- 留给接手的人：全量单测 553 个里 1 个没过、全套自测 20 项里 1 项没过，都是同一条：`font_glyphs_test` 缺“凸”字，出自别的在途任务改的 `game/scripts/ui/title.gd`，这次没动它。六套筋骨底子的名字和分法、界面上的几个短词是这一版自己起的，等用户看。没跑 `sync_assets`，Web 包没重打。

### 2026-12-02 · 角色创建页第二版（去“AI 味”，改用江湖菜单界面语言重做）
- 工作区：xiaojianghu-godot
- 谁：Gemini（T3 Code 设计子任务，按 `xiaojianghu-godot/docs/review/2026-12-02-create-redesign/brief2.md`）
- 状态：本地完成（未提交）
- 范围：重写 `game/scripts/ui/char_create.gd` 为一页完成三栏布局，直接复用江湖菜单（`kit.gd`、`menu.gd`、`page_party.gd`、`page_skill.gd`、`page_equip.gd`）的宣纸底、梅竹角花、锦边页眉页脚、朱砂小印栏题、萧白开局工笔全身立绘（灰布村衣）、状态小签、列表行、固定说明框、深墨浮签与居中确认框，删掉所有教程句、修饰句与多余动效；不出新图，第一版 5 张生成图与弃用 Q 版立绘归档至 `_attic/2026-12-02-create-redesign-v2/` 并撤掉 `game/data/js/production-assets.json` 的 5 条登记；同步 `create_snap.gd`（14 张截图＋2 张队伍页／创建页并排对照图存于 `build/test-shots/2026-12-02-角色创建重做/v2/`）、`character_create_1201_test.gd` 与规格 `docs/specs/system/07-角色创建.md`。规则数值文案零改动，全量单测 44 套 541／541（含缺字检查 0 缺字）、全套自测 20／20（`build/selftest/20261202-144508/report.md`，两条开局底子自动通关 0 问题、30 张截图基线 0 变动）全过；未跑 `sync_assets`，未提交。
- 更新记录：[2026-12-02-create-redesign](../../xiaojianghu-godot/docs/updates/2026-12-02-create-redesign.md)（末尾“第二版”）

### 2026-12-02 · 角色创建页整页重新设计（参考《大侠立志传》《鬼谷八荒》）
- 工作区：xiaojianghu-godot
- 谁：Gemini（T3 Code 设计子任务，按 `xiaojianghu-godot/docs/review/2026-12-02-create-redesign/brief.md`）
- 状态：本地完成（未提交）
- 范围：重写 `game/scripts/ui/char_create.gd` 为栖河后山清晨淡墨青绿山水画卷＋两步编辑（性情筋骨／平生秉性）＋独立动身确认页，去三栏黑框与图标卡片网格，改大字文字词条、固定说明笺、无框大立绘与轻量水墨秉性演出、变动红绿飘字及动效音效；新出 5 张图（1 张后山画卷底图＋4 张透明水墨演出，登记 `game/data/js/production-assets.json`，运行用 WebP 放 `game/assets/ui/char-create/` 进 Web 主包），弃用的 14 张旧秉性图标归档至 `_attic/2026-12-02-create-redesign/`；同步 `game/scripts/tests/create_snap.gd`、`game/test/character_create_1201_test.gd` 与规格 `docs/specs/system/07-角色创建.md`。规则数值文案一字未改，全量单测 540／540、全套自测 20／20（含两条开局底子自动通关、30 张截图基线 0 变动）全过；未跑 `sync_assets`，未提交。
- 更新记录：[2026-12-02-create-redesign](../../xiaojianghu-godot/docs/updates/2026-12-02-create-redesign.md)

### 2026-12-02 · 培养 Q 版立绘白底第二轮排查和修复
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行子任务，按 `xiaojianghu-godot/docs/review/2026-12-02-q-white-holes2/brief.md`）
- 状态：本地完成（未提交）
- 范围：培养 Q 版立绘 223 张全量过目，48 张（household-v1）封闭空隙里的白底抠成透明并去白边，没有重新生成；外框不变，取景不用调。新增 `tools/portrait_white_check.py`（只出候选和品红底联络图）。原图在 `xiaojianghu-godot/_attic/2026-12-02-q-white-holes2/`。
- 更新记录：[2026-12-02-q-white-holes2](../../xiaojianghu-godot/docs/updates/2026-12-02-q-white-holes2.md)
- 留给接手的人：换图后要 `godot --headless --path game --import`；截图基线 cult-hub 变化里混有别人的底栏改动，没更新，请主会话确认后更新。

### 2026-12-02 · 自动战斗 2 倍速；最新版手玩复验（培养、新开局到第一章）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（汉皋城前第三轮主会话）；手玩由 codex 做
- 状态：本地完成（未提交）；还有几项没手玩到，见更新记录末尾
- 摘要：托管开着时整场战斗 2 倍速（改战斗时钟，一个常量可调）。两路 codex 手玩在 `/tmp` 副本上进行，记录在 `xiaojianghu-godot/build/test-shots/2026-12-02-复验/`。更新记录：[2026-12-02-auto-battle-2x](../../xiaojianghu-godot/docs/updates/2026-12-02-auto-battle-2x.md)；复验 A 查出的北坡薄墙、叶家门口、教学卡拆行见 [2026-12-02-thin-walls](../../xiaojianghu-godot/docs/updates/2026-12-02-thin-walls.md)

### 2026-12-02 · 网页版缺字：重建裁剪字体，加缺字检查
- 工作区：xiaojianghu-godot
- 谁：Claude Code（汉皋城前第三轮主会话）
- 状态：本地完成（未提交）
- 摘要：裁剪字体自 11-03 起没重建，网页版 183 个字显示成方框（桌面版借系统字体所以没暴露）。重建 8 个字体，新增缺字单元测试；Web 导出后复看正常。更新记录：[2026-12-02-web-fonts](../../xiaojianghu-godot/docs/updates/2026-12-02-web-fonts.md)

### 2026-12-02 · 第一章末轮复玩问题修复（第四批）和陈伯不拿工具立绘
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派，任务说明 `docs/review/2026-11-30-pre-hangao-fix3/brief-final-ch1-fix4.md`）
- 状态：本地完成（未提交）
- 范围：陈伯续话接上（B-13，`side_north.gd`）、野猪王翻转画偏（B-16）、冲撞／刨蹄写进指令页（B-17，`turn.gd`）、浮字让位（A-7／B-15，`view.gd`）、指令菜单按镜头定位（A-6，`panel.gd`）、读档夹气血内力（B-9）、全游戏按键提示改键帽（新 `ui/keycap.gd`、`ui/key_hint.gd`，HUD、提示条、江湖菜单、人物页、送礼、轮盘、商店、偷窃、洞内、战斗、培养）、室内五间前墙／家具可走区（A-8／B-19，`sc.json`、`nav.json`，改前在 `_attic/2026-12-02-final-ch1-fix4/`）、`walkcheck.py` 支持室内、兽骨／野猪王站位（B-10／B-11）、援兵落点和出手运镜（B-18）；陈伯不拿工具立绘（局部重绘，新键 `p_qh_chen_rest`，四句加 `#mood:rest`，台词没动）；新测试 `final_ch1_fix4_1202_test.gd`，两条旧测试按键帽规则改断言。没跑 sync_assets
- 更新记录：[2026-12-01-final-ch1-fix.md](../../xiaojianghu-godot/docs/updates/2026-12-01-final-ch1-fix.md)（“第四批”）
- 留给接手的人：自动战斗是慢不是卡（三狼一场 73～96 秒），要不要加速交主会话；截图基线只更新 scene-clinic、scene-chenhall，另 8 张含别的会话的改动没更新（见更新记录）；B-14 归 Gemini

### 2026-12-01 · 角色创建页与首页收尾（第四轮/第四版：交互、说明核对、专属选项标记、首页调优与 Web 实测）
- 工作区：xiaojianghu-godot
- 谁：Gemini（T3 Code 子任务，主线程派发）
- 状态：本地完成（未提交）
- 范围：
  - 角色创建页（`char_create.gd`、`persona.gd`、`data/create/{traits,temperaments}.json`、`assets/ui/char-create/hero/` 8 张 373×560 预乘 WebP 共 542.4 KB 自动入 Web 主包）：A-3 余点时随时可卸下秉性、A-5 初始五项底 2 余 5 点、A-4 外置说明浮层＋去色斜纹／小锁不可选样式、立绘名牌分离、耗尽份量珠轮廓、删攻略腔「走法」、6 处效果说明与夜战标记对齐（含 `lesson.gd`/`npc/core.gd`/`npc/steal.gd` 夜战标记、`tools/persona_cu_options.py` 写入 `scripts.json`《照价赔》改十五两）。
  - 负好感赔礼副作用与商店涨价：`npc/core.gd` 新增 `offended` 与 `is_amends`（同步 `gift.gd`/`gift_ui.gd`），性格略生分 −2 与嘴比脑快初见 −2 不再误触发赔礼与冷淡；`npc/shop_ui.gd` 涨价不划原价改红字加 `↑`。
  - 专属选项小签（A-10）：第一章 12 处 ink 补 `#persona:<id>` 标签重编，`story_runtime.gd`＋`dialog.gd`、培养 `cu_visitors.gd`＋`cu_hub_views.gd`＋`cu_story.gd` 均接入品级色小签，无专属选项时零变化。
  - 首页第四版（`title.gd`）：按钮定宽 248px＋13px 双行折行不遮河面小船；修入场自然结束后 `_intro` 未清空吞首次点击（A-2）；`_stage` 推近 `1.18` 倍（有效倍率 0.983≤1，1:1 像素不糊不穿帮）；仅更新 `title` 一张截图基线（抖动 0.00%）。
  - 单测与自测：`character_create_1201_test.gd` 65／65、`title_cast_1201_test.gd` 19／19，全量单测 531／531 全过；`selftest.py` 19／20 项全过（`build/selftest/20261202-001822/report.md`）。未碰后山地图与原有剧情台词，未跑 sync_assets，未提交。
- 更新记录：[2026-12-01-character-create](../../xiaojianghu-godot/docs/updates/2026-12-01-character-create.md)（“第四轮”）、[2026-12-01-title-tree](../../xiaojianghu-godot/docs/updates/2026-12-01-title-tree.md)（“第四版”）
- 留给接手的人：`python3 tools/export.py web`（未跳过自测）被另一会话尚未更新的 3 张室内截图基线（`scene-clinic`、`scene-yehouse`、`scene-chenhall`，变化 1.1%，系主角小人与键位提示改动）挡在导出门禁前；待主会话确认更新那 3 张基线后再重跑 `python3 tools/export.py web` 做浏览器开页实测。其余改动已全部通过单测、自测与逐张实机截图自查。

### 2026-12-01 · 后山两张地图第三轮（复玩查出的可走区域和遮挡问题 B-1～B-8）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派，任务说明 `docs/review/2026-12-01-backhill-redesign/brief3.md`）
- 状态：本地完成（未提交）
- 范围：`qh_north`、`qh_north_cliff` 可走区掩码、前景遮挡层（溪水全段、碎石坡、桥面、窝棚背后、高物件上沿）重出，石缝药包挪位；`flow/side_north.gd` 查看物点选框、泥坑节点、名牌避让；`world/world.gd` `click_rect` 认 `clickRect`；村心陈伯家门前掩码；`ui/qihe_hud.gd`、`flow/prologue.gd` 键名；新工具 `tools/walkcheck.py`（接进 `selftest.py`）、实走截图 `tests/backhill_v3_snap.gd`（`boot.gd --backhill-v3-snap`）；新测试 `backhill_round3_1201_test.gd`，`north_slope_test`、`backhill_scenery_test` 各跟改一处。改前数据在 `_attic/2026-12-01-backhill-redesign/v2/`。台词没动，没出图，没跑 sync_assets
- 更新记录：[2026-12-01-backhill-redesign.md](../../xiaojianghu-godot/docs/updates/2026-12-01-backhill-redesign.md)（“第三轮”）
- 留给接手的人：截图基线 scene-clinic／yehouse／chenhall 变了（主角小人是别的会话改的，另有本轮键名），没更新；全量单测另有 3 条在并行会话的文件上；泉眼没放回（和 review1“溪从画面外流进来”冲突）

### 2026-12-01 · 第一章终验复玩第三批问题修复（C-28～C-52）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派，任务说明 `docs/review/2026-11-30-pre-hangao-fix3/brief-final-ch1-fix3.md`；两个会话接力，第一个撞用量上限中止）
- 状态：本地完成（未提交）
- 范围：野猪王冲撞预告（C-42：刨完蹄的冲撞排在我方之后出手，`battle/boar.gd`、`rules.gd`、`sim.gd`、`view.gd`）、陈伯借宿榻白天歇一会儿、护车战兵器与带伤（C-46）、蓄势说明（C-37）、敌踪印点击（C-39）、陈伯寒暄条件（C-29）、续档卡与培养键位提示（C-51、C-52）、培养底栏“培养所得”（C-49）、培养气泡让开地点牌（C-50）、商店详情栏与中文键名（C-32）、HUD 避让改用本地坐标＋操作提示条避让（C-33）、地图边缘落点与名牌（C-28／34／36／41）、招援落点（C-31）、开场推近（C-45）、起火药架歪（C-44）、山居晚饭夜景（C-48）、`sc.json`／`nav.json` 三处（C-30 客栈排序线、C-35 铁箍箱、C-40 茅屋背后，改前在 `_attic/2026-12-01-final-ch1-fix3/`）、后山泥坑名牌／狼影子／草药描边；新测试 `final_ch1_fix3_1201_test.gd`；截图 `build/test-shots/2026-12-01-终验复玩/修后-第一章/第三批/`。台词没改，没出图，没跑 sync_assets
- 更新记录：[2026-12-01-final-ch1-fix.md](../../xiaojianghu-godot/docs/updates/2026-12-01-final-ch1-fix.md)（“第三批”）
- 留给接手的人：缺图 C-43／C-47（陈伯不拿工具的立绘）、台词 C-29（陈伯日常闲话）交主会话；截图基线 scene-inn 没更新（主角小人换衣服不是本批的，确认后再更新）；冲撞的防御收益偏小（会防御／不防御胜率差不多），要不要调交主会话

### 2026-12-01 · 角色创建页界面重做（第三轮：一屏全览、萧白大立绘、图形化筋骨与秉性图标牌）
- 工作区：xiaojianghu-godot
- 谁：Gemini（T3 Code 子任务，主线程派发）
- 状态：本地完成（未提交）
- 范围：`game/scripts/ui/char_create.gd` 重写为深墨金边一屏全览＋动身确认帖（不改规则、效果、`persona.gd`、`data/create/` 玩家文案、剧情及 `title.gd`，旧分步与纯文字汇总代码已删）；新增 14 枚秉性特质图标 `game/assets/ui/char-create/traits/`（原稿与提示词留 `docs/review/2026-12-01-title-and-create/ui-art/`）；同步截图脚本 `game/scripts/tests/create_snap.gd`（实机截图与旧版／新版对照图在 `build/test-shots/2026-12-01-角色创建/v3/`）、单元测试 `game/test/character_create_1201_test.gd`（60／60 全过）、规格 `docs/specs/system/07-角色创建.md` 及更新记录。不碰标题页、后山地图、存档，未跑 `sync_assets`
- 更新记录：[2026-12-01-character-create](../../xiaojianghu-godot/docs/updates/2026-12-01-character-create.md)（末尾“第三轮：界面重做”一节）
- 留给接手的人：全量单测与 `selftest.py`（18／19 过）里其余 3 个单测失败均在并行会话范围（`pre_hangao_fix3_test` 旧首页副标题 1 个、`north_slope_test` 野猪王战斗模拟 2 个），未触碰

### 2026-12-01 · 标题页重做（萧白和同伴的背影，同伴随进度出现）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派，任务说明 `docs/review/2026-12-01-title-and-create/brief-title.md`；第一个会话开工即停，第二个会话做完）
- 状态：第一版、第二版、第三版都本地完成（未提交）。第三版（任务说明 `brief-title3.md`，结果 `result-title3.md`）：人物 4 帧待机动画、环境动效 6 样、萧白白袍与叶蘅衣服对上设定、影子贴脚、标题字加重、去页脚小字、入场。第二版（任务说明 `brief-title2.md`）：人物露侧脸、萧白按进度换装、人物与背景像素对齐并加影子、左侧不压黑、按钮改卷轴
- 范围：`game/scripts/ui/title.gd`（画面、按存档摆人、设置与退出；`_new_journey` 等没动）；`audio.gd` 标题页放《安顿》；`tests/shots.gd` 标题截图收法与 `title_save` 参数；`tools/export.py` 主包规则；新素材 `game/assets/ui/title/`（背景 1 张、殷红缨坐姿、裴知古蹲姿，生图 6 次）；旧 `bg_title` 进 `_attic/2026-12-01-title-bg/`，五个数据表删掉该键；新测试 `title_cast_1201_test.gd`；规格 `docs/specs/flow/11-标题页.md`。不跑 sync_assets、不碰后山地图
- 第二版范围：`title.gd` 画面部分重写（人物、影子、萧白两身 `hero_look`、衬底、卷轴按钮、页脚位置；`_new_journey` 那段没动）；新素材 `game/assets/ui/title/title2_*`（5 张，生图 10 次）；第一版两张小图进 `_attic/2026-12-01-title-v1-figures/`；`tools/export.py` 去掉第一版加的两张待机图；测试加 2 条；规格同步；截图在 `build/test-shots/2026-12-01-标题页/v2/`
- 第三版范围：`title.gd` 画面部分重写（动画时钟、`FIG` 节奏表、`freeze`、入场、云雾鸟叶、影子按脚宽；`_new_journey` 那段没动）；新着色器 `shaders/title_bg.gdshader`、`title_sway.gdshader`；新素材 `game/assets/ui/title/title3_*`（13 个 330 KB，生图 12 次）；第二版五张小图进 `_attic/2026-12-01-title-v2-figures/`；`tests/shots.gd` 标题截图冻结（`title_t`、`title_real`）；测试加 4 条；`title` 基线已更新；连拍在 `build/test-shots/2026-12-01-标题页/v3/`
- 更新记录：[2026-12-01-title-tree](../../xiaojianghu-godot/docs/updates/2026-12-01-title-tree.md)（末尾“第二版”“第三版”两节）
- 留给接手的人：只给游戏数据里的 4 位同伴留位（叶蘅、殷红缨、裴知古有人，苏芷空位没出图），设计里另 15 位要不要留位待定；首页去掉了版本行和说明行，副标题按第三版任务说明不加；有人跑 sync_assets 会把 `bg_title` 键同步回来（无害，没代码读）

### 2026-12-01 · 角色创建页（性格、加点、特质）与专属选项接入
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派，任务说明 `docs/review/2026-12-01-title-and-create/brief-create.md`）
- 状态：第一轮、第二轮都本地完成（未提交）。第二轮任务说明 `brief-create2.md`：9 条特质效果说明和 5 种性格“遇事多一手”按 Gemini 修订稿 `content_fix.md` 改；培养补接《隔溪的灯》《照着书做的饭》（两版）《出门的家伙》；收药箱、次日药摊、夜归人 3 处出入；创建页浮层、英文键名、汇总页一屏放下；顺带修了培养存档遇初见负好感判坏档
- 范围：新模块 `game/scripts/core/persona.gd`、创建页 `game/scripts/ui/char_create.gd`、数据 `game/data/create/`；`title.gd` 只动 `_new_journey`；存档字段 `S.create`；特质、性格效果接进 `Stats.derived`、战斗规则与模拟、教学战主角、培养进度与体力、买卖价、窃术、采药、木桶、古井、两套关系系统；第一章 12 个 `.ink` 各加一处专属选项（`persona_gain` 外部函数），培养 `scripts.json` 加 8 处（新选项 `need`、短枝 `asides`，`tools/persona_cu_options.py` 写入）；江湖菜单队伍页显示性情、秉性；规格 `docs/specs/system/07-角色创建.md`；`selftest.py` 加两种带底子的走法。现有台词未改，没动后山地图与坐标，没跑 sync_assets，没出图
- 更新记录：[2026-12-01-character-create](../../xiaojianghu-godot/docs/updates/2026-12-01-character-create.md)
- 留给接手的人：山道截路第 0 版按定不接；第二轮列了 9 处效果说法仍对不上实际（夜猫子夜战不会触发、顺手牵羊“箱笼小物”、“集市”不存在、大地图初见 −2 进赔礼等），见更新记录“第二轮”第 7 节；野猪王最弱组合胜率 26% 仍待定

### 2026-12-01 · 对话开场的人物走位提速
- 工作区：xiaojianghu-godot
- 谁：Claude Code（汉皋城前第三轮主会话）
- 状态：本地完成（未提交）
- 摘要：第一章地图上对话开场前的走位从最长 1.5 秒降到半秒以内（近的小跑到位，远的淡出淡入换位）；“走到柜台交账”这类走路即剧情的场次保留。更新记录：[2026-12-01-stage-walk-fast](../../xiaojianghu-godot/docs/updates/2026-12-01-stage-walk-fast.md)

### 2026-12-01 · 后山两张地图（采药路、北坡林地）重新设计和统一画风
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派；第一版任务说明 `docs/review/2026-12-01-backhill-redesign/brief.md`，撞时间上限停在接进游戏；第二版按评审 `review1.md` 重改并收尾，任务说明 `brief2.md`）
- 状态：本地完成（未提交）
- 范围：`qh_north`（采药路）、`qh_north_cliff`（北坡林地）两张图。第二版树石窝棚溪桥都画进底图重出（生图 4 次，成 2 张），遮挡改走前景层 `fg`／`fgp`（从底图原样抠），可走区、寻路、遮挡格重出；`flow/side_north.gd` 去掉大树节点、窝棚贴图、拱痕贴花，各点对新图；`tests/backhill_snap.gd`、`north_snap.gd`；测试 `backhill_scenery_test.gd` 重写、`north_slope_test.gd`、`side_replay_fix_1130_test.gd` 跟改；截图基线只更新 `scene-north`。第一版换下的图进 `_attic/2026-12-01-backhill-redesign/v1/`。台词没动，没跑 sync_assets
- 更新记录：[2026-12-01-backhill-redesign.md](../../xiaojianghu-godot/docs/updates/2026-12-01-backhill-redesign.md)
- 留给接手的人：单元测试和截图对比各有一处标题页的没过（另一个会话在改）；野草药丛描边仍比底图略深

### 2026-12-01 · 萧白培养 Q 版按“生动夸张”方向整套重出（11 个表情）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派，任务说明 `docs/review/2026-12-01-hero-q-lively/brief.md`；前一会话断网中止，第二个会话接着做完）
- 状态：本地完成（未提交）
- 范围：新目录 `cultivation/hero-empty-v3/`（11 张，候选 a／b 各一份挑一，生图共 23 次＋此前试稿 4 次）；`cu_household.gd` `portraitFor` 去掉借图映射（fun 改落 laugh）；`globals.json` 路径 v2→v3、`MOODS.hero_short／hero_mid` 补 laugh、hurt；`actor_layout.json` `hero|*|`、`hero_long|*|` 与各表情行重量（新增 smile、laugh），规格 52 节同步；`tools/import_script_drafts_report.py` 目录名；新测试 `hero_q_lively_1201_test.gd`；旧图进 `_attic/2026-12-01-hero-q-v2/`。别的角色、台词不动，没跑 sync_assets
- 更新记录：[2026-12-01-hero-q-lively](../../xiaojianghu-godot/docs/updates/2026-12-01-hero-q-lively.md)
- 留给接手的人：头大小系数人工读取，误差约 ±5%；`hero_mid／hero_short` 取景行已读不到，未删

### 2026-12-01 · 培养 Q 版立绘白洞重新生成；傍晚不再调色
- 工作区：xiaojianghu-godot
- 谁：Claude Code（汉皋城前第三轮主会话）
- 状态：本地完成（未提交）
- 摘要：28 张培养 Q 版立绘被围住的白底空洞（叶蘅脖颈等）改为原生透明重新生成，原图进 _attic；培养剧情傍晚不再给人物和背景调色（用户定只调白天、夜里）。更新记录：[2026-12-01-q-white-holes-dusk](../../xiaojianghu-godot/docs/updates/2026-12-01-q-white-holes-dusk.md)

### 2026-12-01 · 培养终验复玩补图：陆衡持棍立绘、持棍闲汉战斗表（K-10）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：新图 `cultivation/household-v1/lu_staff.png`（`MOODS.lu` 加 staff、`actor_layout` 加 `lu|staff|`）、`battle/b_qh_raider_staff_{front,rear}_hd_20261201.webp`（`BART.qh_raider_staff_{front,rear}_v1`、`defs.json BATTLE_ADULT` 加两键）；登记 `img.json`、`globals.json`、`dlg.json`、`production-assets.json`、`asset_manifest.json`；`scripts.json` `gy_road_probe` 陆衡“先过我这根棍”和败局“退后！——两位”两句 mood 改 staff（4 个分支共 8 处，台词不动）；`globals.json` 这场 6 份定义的敌人 sp 换持棍表（数值不动）。生图 6 次，没跑 sync_assets
- 更新记录：[2026-12-01-final-art2.md](../../xiaojianghu-godot/docs/updates/2026-12-01-final-art2.md)
- 留给接手的人：这场敌人招式仍是刀法（skills blade，招名“劈砍”、标记“刀”），要改属玩法改动；对白立绘闲汉拿短棍、战斗表是长棍

### 2026-12-01 · 终验复玩补图：叶蘅持药立绘（C-13）、村衣空手战斗表（C-19）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：新图 `portraits/p_ye_herbs_20261201.png`（`c_ye:herbs`）、`battle/b_hero_village_fist_hd_20261201.webp`（`BART.hero_village_fist`，野猪王战空手自动换上）；登记 `img.json`、`globals.json`、`dlg.json`、`production-assets.json`、`asset_manifest.json`，`ui/dialog.gd` FRAMES／ONLY_EXPR 各一项；`story/三方-装卸路.ink` R2-11b 表情标记改 herbs 并单独重编（台词不动）。生图 4 次，没跑 sync_assets
- 更新记录：[2026-12-01-final-art.md](../../xiaojianghu-godot/docs/updates/2026-12-01-final-art.md)
- 留给接手的人：建议 R2-11d 也改 herbs（这句叶蘅讲两撮药，现在换回空手）；`final_ch1_fix_1201_test.gd` 193～197 行改了 BART 不还原，现在必走该分支

### 2026-12-01 · 第一章终验复玩第二段问题修复（C-20～C-27）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：遮挡规则扩展——底部提示框压人左右让开（C-20，`ui/ui.gd`）、墨印环两侧都压主角时抬起弧下端、键位条三处择一（C-25，`npc/ring_ui.gd`）、菜单浮签不压详情栏（C-22，`menu/menu.gd`、`page_bag.gd`）；C-23／26 上一批规则已覆盖、重截确认；野猪王备战指引跟着陆衡时限走（C-21，`battle/boar.gd`、`flow/side_north.gd`、`npc/core.gd`，`story/后山-野猪王石洞.ink` 只加条件 `staff_tip`），新模拟 `sim.gd prep_report`（`--north-prep`）；商店持有算身上穿戴（C-27，`npc/shop_ui.gd`）；截图工具 `boot.gd --state` 站位、`story_snap.gd` 新选项。新测试 12 项。台词没动、没出图、没跑 sync_assets
- 更新记录：[2026-12-01-final-ch1-fix.md](../../xiaojianghu-godot/docs/updates/2026-12-01-final-ch1-fix.md)（“第二批”）
- 留给接手的人：交主会话两句台词（C-24 小耗子“昨天才到”第二日傍晚后的说法；C-21 陈伯过了陆衡时限时的备战说法）；截图基线 scene-north／west／refuge 待确认后更新

### 2026-12-01 · 培养终验复玩问题修复（K-6～K-15、续档卡地点）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：站位类共同原因（席位每句按 cast 重排、离场锚点重算、flee 横穿、尖角不看说话人）按通用规则改 `cu_story.gd`：同场席位固定、离场留空席、往外侧退、说“走了”的人下一句才退、气泡尖角对准说话人（K-6／8／11／15）；`scripts.json` 送药到镇上换 `market_town`（K-9）、闲汉撤后出 cast 加 flee（K-11）；护腕“当场戴上”真戴上（K-13，`cu_core.gd`）；小结“武学常识／武学复盘”同值不重复（K-14，`cu_hub.gd`）；续档卡地点按在演的戏写（`cu_scenes.gd`）。共用文件最小改动：`flow/flow.gd` save_place 改调用、`menu/kit.gd` 加 fit_text＋party／equip 各一行（K-12）、`battle/panel.gd` 说明条行首禁则（K-7）。新测试 16 项。台词没动、没出图、没跑 sync_assets；备份 `_attic/2026-12-01-final-cu-fix/`
- 更新记录：[2026-12-01-final-cu-fix.md](../../xiaojianghu-godot/docs/updates/2026-12-01-final-cu-fix.md)
- 留给接手的人：缺图两张交主会话——陆衡持棍 Q 版立绘、持棍闲汉战斗图（K-10）；山道战同伴不入战属设计（培养战斗都单人），要加交代台词需交 Gemini；K-7 画面、药圃小满（K-6 后半，未复现）请复玩再看

### 2026-12-01 · 第一章终验复玩第一段问题修复（C-1～C-19）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：地图傍晚加深、后山挂傍晚（C-1／7／11，`shaders/dusk.gdshader`、`world/lights.gd`、`flow/prologue.gd`）；遮挡通用规则——追踪栏挪左下或收成小签、状态牌收成头像、提示条避人、名牌避主角和底部提示框、墨印环选不压人的一侧并淡化旁人、战斗说明条避状态卡（C-4／5／6／9／12／14／15／16／17）；村心东南树冠改不可走（C-10，`sc.json`／`nav.json`，旧数据进 `_attic/2026-12-01-final-ch1-fix/`）；当前行程与行记主线同源（C-8）；教学去英文键名（C-3）；遇狼持棍推迟（C-2）；备战清单一条一行（C-18）；野猪王战形象跟兵器走（C-19）。新测试 16 项。台词没动、没出图、没跑 sync_assets
- 更新记录：[2026-12-01-final-ch1-fix.md](../../xiaojianghu-godot/docs/updates/2026-12-01-final-ch1-fix.md)
- 留给接手的人：缺图两张交主会话——叶蘅持药立绘（C-13）、村衣空手战斗图 `hero_village_fist`（C-19，登记进 BART 即自动生效）

### 2026-12-01 · 培养两张人物 CG 撤掉，改用 Q 版立绘动作
- 工作区：xiaojianghu-godot
- 谁：Claude Code（汉皋城前第三轮主会话）
- 状态：本地完成（未提交）
- 摘要：按用户意见，夜归人和汉皋南门两场不再用人物 CG，改用立绘动作（被按住时 knock／shake，叶蘅 enter 进场，殷红缨 flee 退场）；两张图进 _attic；药箱物证特写保留。另给全部立绘动作配了专门出的音效（ElevenLabs 直连，story_*.wav）。更新记录：[2026-12-01-cg-to-motion](../../xiaojianghu-godot/docs/updates/2026-12-01-cg-to-motion.md)

### 2026-12-01 · 画面审查第四段：追踪卡可读、人名不拆行、知还步结算口径、更新截图基线
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：追踪卡压到可点物时卡底淡到 0.5、字留 0.9，鼠标移上去才整张淡到 0.3，点击照旧穿透（V46，`ui/qihe_hud.gd`）；排版层人名不断行，名字表从人物数据取（V43，`ui/typeset.gd`）；知还步练功行动 gain sword→footwork，结算写“步法经验”（V47，`data/runtime/globals.json`）；测试 4 项（另改 1 项）。复拍 `build/test-shots/2026-12-01-画面审查/raw/v4d/`；截图基线更新 10 张（scene-village／south／east／west／north／refuge／mountain、cult-entry／hub／p3）。单元 368 全过，sidesweep 0 问题，coverage 64／64，selftest 全套全过。台词没动、没出图、没跑 sync_assets
- 更新记录：[2026-12-01-visual-audit.md](../../xiaojianghu-godot/docs/updates/2026-12-01-visual-audit.md)（“第四段”节）
- 留给接手的人：回岚身法也是身法记在拳路，同口径问题没改；scene-mountain 叶蘅背身来自别的会话未提交的地图人物游走改动

### 2026-12-01 · 画面审查第三段：练功木框、夜归人 CG 时机、南门面板、补拍、基线对照
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：练功木框只画四边（V40，`cultivation/cu_hub.gd`）；夜归人 CG 只在叶蘅那句挂、夜里各句不站周小满（V38、V42，`data/cultivation/scripts.json`、`tools/apply_story_patch_fix3.py`、测试同步，台词没动）；南门结束面板随内容缩高（V39，`cu_hub_views.gd`）；培养对白气泡尾巴停在左上角（V41，`cu_story.gd`）；选项框换选项时高度沿用旧选项、旁白没字时空撑（V44、V45，`ui/dialog.gd`）；截图入口 `cu_shot.gd` 加 `practice=`；测试 3 项。补拍练功画框与结算框、11 条支线（981 张）；基线对照 10 张三联图，基线没更新。单元 364 全过，sidesweep 17 条 0 问题，coverage 64／64。没出图、没跑 sync_assets
- 更新记录：[2026-12-01-visual-audit.md](../../xiaojianghu-godot/docs/updates/2026-12-01-visual-audit.md)（“第三段”节）
- 留给接手的人：基线对照 `build/test-shots/2026-12-01-画面审查/基线对照/说明.md` 待主会话看后决定是否 `shot_regress.py --update`；追踪卡 A-2 淡到三成后几乎读不出字；拜师面气泡人名“小／豆”拆行（V43）；知还步结算写“剑路经验”的口径

### 2026-12-01 · 补图：三张傍晚底图与针法练功动作
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：画面审查 notes 第 12、33 条。生图 4 次全部一次采用（源 openai-sunburst-2.6）。新增 `neighbors-v1/terraces_dusk.png`、`story-bg-v1/dusk_training_ground.png`、`story-bg-v1/dusk_study.png`，接进 globals.json `CultivationScenes.PLACES` 的 `terraces`／`training_ground`／`study` 的 `dusk` 档（rep_cen_gate、gs_sword_tassel、gs_dou_letter、gs_ye_letter 不再叠调色）；新增针法六帧动作图 `v11/N01-six-v1.png`（江采薇授针、萧白练针），登记 `CultivationActionArt.N01`（带固定机位取景），针法三门 `artAlias` K01→N01。只新增文件，无旧图进 _attic。没跑 sync_assets，没改台词、界面代码。截图 `build/test-shots/2026-12-01-画面审查/补图-*.png`。
- 更新记录：[2026-12-01-dusk-needle-art](../../xiaojianghu-godot/docs/updates/2026-12-01-dusk-needle-art.md)
- 留给接手的人：练功木框原有问题——`cu_hub.gd` 的 `board()` 把 `v5/guidance-atlas.png` 框区整块画出，框心带旧的周砚指点插画，所有练功画框都叠在上面（规格 50.5 是只画四边）；没改，归界面代码那边。

### 2026-12-01 · 阿炭单挑战斗动作表 b_qh_atan_*
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：新图 `game/assets/production/battle/b_qh_atan_hd_20261201.webp`（16 帧 480×324，朝右，锚点 240,304）；`globals.json` 登记 `BART.qh_atan` 和图片路径（img.json、dlg.json、production-assets.json、asset_manifest.json 同步登记）；`side_replay_fix2_1201_test.gd` 里“退回行走图静帧”那条按原注释改成验动作表。生图 4 次（openai-sunburst-2.6）。没改台词、界面代码，没跑 sync_assets.py
- 更新记录：[2026-12-01-atan-battle-art.md](../../xiaojianghu-godot/docs/updates/2026-12-01-atan-battle-art.md)
- 留给接手的人：`side_hidden.gd` 112～114 行注释还写着“没有动作表”，没改代码；atk2（前踢）等动作没截实机图

### 2026-12-01 · 第一章与汉皋城前培养 · 全场景画面审查
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派；两段，第一段超时停，第二段复核收尾）
- 状态：本地完成（未提交）
- 范围：游戏自带截图（虚拟屏）拍第一章主线、17 条支线、培养一月到汉皋南门约 8300 张，逐张看；39 条问题，界面／排版／时段光／登记类 31 条直接改（`ui/typeset.gd` 新排版层、`ui/dialog.gd`、`ui/ui.gd`、`ui/qihe_hud.gd`、`flow/chapter.gd`、`flow/prologue.gd`、`world/lights.gd`＋`shaders/night.gdshader`、`cultivation/cu_hub.gd`、`cu_hub_views.gd`、`cu_story.gd`、`battle/view.gd` 等，逐条见更新记录）；接入 Gemini 两句野猪王补台词（`story/后山-北坡支线.ink`、`后山-野猪王石洞.ink`、`side_north.gd`、`boar.gd`）；新截图钩子 `tests/audit_snap.gd`、`story_snap.gd` 加选项；测试 `visual_audit_1201_test.gd`。没出图，没动 `game/assets/`
- 更新记录：[2026-12-01-visual-audit.md](../../xiaojianghu-godot/docs/updates/2026-12-01-visual-audit.md)
- 留给接手的人：交主会话——缺傍晚底图（梯田人家、练武场、书房）、缺江采薇针法练功动作图、夜归人 CG 里叶蘅提前入画；selftest 截图对比 10 张超门槛，均混有别的会话的改动（主角小人换装、头像、拜师面改白天等），没更新基准，确认后统一 `shot_regress.py --update`

### 2026-12-01 · 第一章支线复玩第二段：A-5～A-9 与野猪王入口提示
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：阿炭单挑战斗形象、南村口木桶点选、药棚周砚立绘、宋先生回话日期、智能战斗败后“药带少了”、野猪王入口准备提示；新测试 `game/test/side_replay_fix2_1201_test.gd`。不动 `cu_household.gd`／`cu_story.gd`／`side_town.gd`、`game/assets/`，不改台词
- 结果：A-5 阿炭改用自己的行走图（战斗缺动作表时的静帧退路原来画空，`motion.gd`／`battle.gd` 补上）；A-6 木桶按场景物件表里的桶身判定（`world.gd bg_prop_rect`），蓝光挪到桶上；A-7 中间那人其实是徐令仪，`dialog.gd` 中位改成跟着最近一个在中间说过话的人；A-8 状态牌、续档卡写“傍晚”（另一会话 xiaojianghu-godot-bd 改 `qihe_hud.gd`／`flow.gd`），清单跟改并补回话一修为；A-9 行囊里还有药就不演“药带少了”，界面写用了几份、剩几份；野猪王洞口确认框加备战清单（不写等级，照 q54-04）。单元 349 全过，`--sidesweep` 160 遍全走通、问题 0 条
- 更新记录：[2026-12-01-side-replay-fix2](../../xiaojianghu-godot/docs/updates/2026-12-01-side-replay-fix2.md)
- 留给接手的人：缺阿炭战斗动作表；没开窗口看阿炭静帧、木桶蓝光、确认框三行、败后战况一行；要不要在备战清单写等级（改 q54-04 口径）待主会话定

### 2026-12-01 · 汉皋城前第三轮补素材：江采薇裙摆断口手工修补
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：`household-v1/shimu.png` 手指下方裙摆断口改用手工像素修补：裙边接回原线，围裙断角填平，不调生图。顺查另外四张：shimu_smile 去漏掉的碗沿、袖口拖尾；shimu_worry 去残影、补袖沿描边；fang_smile 修手背和头发的接缝、去糊影；fang 去品红点。修前原图进了 `_attic/2026-11-30-fix3-art/handfix_before/`，manifest、restore.sh 已更新。defringe 0 张有白边，无头导入通过；对照图 `docs/review/2026-11-30-pre-hangao-fix3/art_handfix_compare.png`。不动 `game/scripts/` 和数据
- 更新记录：[2026-11-30-pre-hangao-fix3-art.md](../../xiaojianghu-godot/docs/updates/2026-11-30-pre-hangao-fix3-art.md)（“手工修补”一节）
- 留给接手的人：fang_smile 发梢是手画的，3 倍放大能看出边缘偏硬，按实际显示尺寸看是自然的

### 2026-12-01 · 三件定稿：步法等基本功门槛、酒钱九折收窄、属性一览“技艺”
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，主会话派）
- 状态：本地完成（未提交）
- 范围：`cultivation/cu_balance.gd` 新常量表 `EARLY_STEPS`（身法、身速、根骨、定力、悟性、臂力前四点门槛调低，上限、后段间隔、规则数据不变），`cu_growth.gd` 的 `growth()`／`hints()`／`next_steps()` 改调它；`globals.json` 剑拳说明一句；`flow/side_town.gd` 新 `tab_discounted()`，酒钱九折只算兵器衣甲（平安符 16→18），折扣小字改“兵器衣甲九折”；`cultivation/cu_story.gd` “技艺”去掉干粮、布包。新测试 `game/test/final_decisions_1201_test.gd`（9 项），改 `inn_tab_discount_test.gd`（+1 项）、`replay_fix_1130_test.gd` 一处。没改台词、战斗数值、`game/assets/`。单元 335 全过；`--cultivation=coverage` 事件 64／64、选项 98／101（3 条旧有）
- 更新记录：[2026-12-01-final-decisions](../../xiaojianghu-godot/docs/updates/2026-12-01-final-decisions.md)
- 留给接手的人：新门槛没在窗口里看过底栏、结算框；悟性前期涨了会让学习效率跟着涨（约多三成），codex 手玩时可留意节奏

### 2026-12-01 · 复玩 B-5：酒钱了结后店家“谈”买装备不打九折
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行）
- 状态：本地完成（未提交）
- 范围：根因是店家“谈”→“我看看有什么”走 `chapter.gd equipment_shop()`，一直用物品原价，没接 `side_town.gd discount_for`（只有“易”→“买卖”挂轴商店打九折）。`side_town.gd` 加 `shop_price()`、`chapter.gd` 加 `starter_price()`，列表、确认、扣款都按折后价（短棍 16→14），列表加“（原价 N）”，台词没改。新测试 `game/test/inn_tab_discount_test.gd` 6 项；相关套件共 70 项全过；`--sidesweep --only=tab` 7 遍全走通、问题 0 条
- 更新记录：[2026-11-30-side-replay-fix](../../xiaojianghu-godot/docs/updates/2026-11-30-side-replay-fix.md)（“酒钱折扣”一节）
- 留给接手的人：列表行加“（原价 16）”后的宽度没开窗口看过；`is_gear` 把佩饰也算进九折（原来就是这样），比台词“兵器衣甲”宽一点，要不要收窄待主会话定

### 2026-12-01 · 宋先生／蔺管事线时段台词（接 Gemini lamp_time_fix 26 处）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行）
- 状态：本地完成（未提交）
- 范围：按 `docs/review/2026-11-30-pre-hangao-fix3/lamp_time_fix.md` 26 处全部接上（原句都正好出现一次，没有找不到的）：`story/` 下竹匾、后山回话一二、起火与撤离、蔺管事回话一／灯四／留话、三方-对证；从原版搬入 风起-宋先生闲话.ink、支线-蔺管事-跟脚夫.ink 再改（index 改指 gd_fq_song_idle、gd_qh_lamp_tail）；重编 `game/data/story/`；`tests/side_sweep.gd` 跟改两个选项字样；新检查 `tools/lamp_time_check.cjs`。单元 319 全过，`--sidesweep --only=lamp,song` 39 遍全走通、问题 0 条
- 更新记录：[2026-11-30-side-replay-fix](../../xiaojianghu-godot/docs/updates/2026-11-30-side-replay-fix.md)（“宋先生线时段台词”一节）
- 留给接手的人：`menu/quest.gd` 宋先生回话二仍记“第三日”、`side_lamp.gd` 步骤标题仍叫“天亮的脚夫”，和新台词不一致，待主会话定；build_story 重编全部剧本，工作区里别人未提交的剧本改动也一并编进了数据

### 2026-12-01 · 北坡道具入库（被夹的狼、药田拱痕）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行）
- 状态：本地完成（未提交）
- 范围：入库 `maps/north-props-20261127/` 下的被夹的狼、药田拱痕两张，以及同批的北坡战斗背景 `battle/bb_qh_north_cliff_atmo_20261127.webp`；登记进 `data/js/production-assets.json`、`data/runtime/globals.json`／`dlg.json`／`img.json`，战斗背景另登记 `data/battle/defs.json` 的 `BB_ASSET.qh_north_cliff`；`flow/side_north.gd` 改成北坡没登记背景时才借采药路那张。defringe 0 张有白边；无头导入没有报错；`north_slope_test`、`side_replay_fix_1130_test` 48 项全部通过。不出新图、不改台词、不跑 sync_assets
- 留给接手的人：管事立绘没有入库，因为管事现在没有台词、没地方用，要主会话定；道具大小、位置和战斗背景要开窗口看一眼
- 更新记录：[2026-11-30-side-replay-fix](../../xiaojianghu-godot/docs/updates/2026-11-30-side-replay-fix.md)（“北坡道具入库”一节）

### 2026-11-30 · 第一章支线复玩问题修复（追踪卡遮挡、文案数据、北坡占位、宋先生对白框、酒账挑衅）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，按 `docs/review/2026-11-30-pre-hangao-fix3/brief-prog4.md`）
- 状态：本地完成（未提交）
- 范围：`ui/qihe_hud.gd`（追踪卡压着出口、人、宝箱时逐张淡下去、鼠标穿透）、`world/world.gd`（`click_rect`：有道具图的物件按图框点选，古井）、`ui/dialog.gd`＋`data/runtime/dlg.json`（补登宋先生、徐令仪、沈雁回；同名已登场就沿用立绘）、`ui/title.gd`＋`flow/flow.gd`（续档卡村中日常写日期）、`flow/prologue.gd`（还碗先退到门边）、`flow/side_aqi.gd`／`side_lamp.gd`／`menu/quest.gd`（追踪地点按步骤）、`flow/side_hidden.gd`＋`side_town.gd`（酒账挂着时挑衅照常计数）、`flow/side.gd`＋`chapter.gd`（药棚帮忙指备药案）、`flow/side_north.gd`（北坡两张正式图登记后自动换）、`tests/side_sweep.gd` 改一个名字、`docs/branch-coverage.md` 8.1／8.3；新测试 `game/test/side_replay_fix_1130_test.gd`（22 项）。没改台词、没动 `game/assets/`。单元 319 全过，`--sidesweep` 160 遍全走通、问题 0 条
- 更新记录：[2026-11-30-side-replay-fix](../../xiaojianghu-godot/docs/updates/2026-11-30-side-replay-fix.md)
- 留给接手的人：北坡铁夹狼、药田拱痕的正式图要入库并登记素材键（清单见更新记录第 7 条）；剧本里宋先生两段回话按“过了一夜”写，和游戏日期（半日 2＝第一日傍晚）不一致，要用户定；截图验证没做（不开窗口）

### 2026-11-30 · 支线补台词接入（酒钱第三天托付、字谜第二局开场）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，按 `docs/review/2026-11-30-pre-hangao-fix3/side_lines_fix.md`）
- 状态：本地完成（未提交）
- 范围：`story/村中-客栈酒钱.ink`、`story/村中-猜字谜.ink`（Gemini 新台词照原文接）、`game/scripts/flow/side_town.gd`、`game/test/side_fix_1130_test.gd`，重新编译剧本；不动培养、战斗、菜单代码与 `game/assets/`。删掉出不来的“找管事”项，新增第三天帮众走后的托付 `qh_inn_tab_offer_day3`、字谜第二局开场 `qh_kids_open_again`，二次提醒和行记按帮众在不在换文案；重新编译，没遇到批准关卡。`side_fix_1130_test` 21 项全过，相关单元测试全过，`--sidesweep --only=tab,riddle` 55 遍全走通
- 更新记录：[2026-11-30-side-fix](../../xiaojianghu-godot/docs/updates/2026-11-30-side-fix.md)（末节“补台词接入”）
- 留给接手的人：新台词还没在带窗口的游戏里看过演出；全套自测留给主会话

### 2026-11-30 · 钟拙其余表情去木鸟（复玩-02）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，按 `docs/review/2026-11-30-pre-hangao-fix3/brief-art.md` 的做法补做）
- 状态：本地完成（未提交）
- 范围：`game/assets/production/cultivation/household-v1/zhong_normal.png`、`zhong_sad.png`、`zhong_smile.png`、`zhong_worry.png` 和书信立绘 `mail-classic/portraits/zhong-menu.png` 蒙版局部重绘去木鸟（同名替换，旧图进 `_attic/2026-11-30-fix3-art/`）；原 normal、smile 另存 `zhong_bird.png`、`zhong_bird_smile.png`。生图 6 次（局部重绘）。不动 `game/scripts/`、scripts.json
- 更新记录：[2026-11-30-pre-hangao-fix3-art](../../xiaojianghu-godot/docs/updates/2026-11-30-pre-hangao-fix3-art.md)（“补做二”一节）
- 留给接手的人：带木鸟版要第二批接到 `gy_zhong_kit` 两句（表情名 `bird`、`bird_smile`，见 `docs/review/2026-11-30-pre-hangao-fix3/art_delivery.md`）

### 2026-11-30 · 复玩问题修复（程序 7 条）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，按 `docs/review/2026-11-30-pre-hangao-fix3/brief-prog3.md`）
- 状态：本地完成（未提交）
- 范围：`cultivation/cu_household.gd`（所得提示中文名＋底栏口径属性变化）、`cu_story.gd`（`strip_name`）、`cu_core.gd`（月初快照 `monthStart`）、`cu_hub.gd`／`cu_hub_views.gd`（月底小结只写本月增量）、`battle/panel.gd`（说明条一律换行）、`flow/flow.gd`／`prologue.gd`／`chapter.gd`（接回培养的档读档不弹地名牌；南门后左上行程）、`menu/quest.gd`（南门后主线“汉皋”）、`scripts.json` 只挪 `ys_box_mark` 的 `cg` 字段到“描下来”分支、`tools/apply_story_patch_fix3.py` 同步；新测试 `game/test/replay_fix_1130_test.gd`（13 项），改 `pre_hangao_fix3_story_test.gd` 一处。复玩-03 查明是后台启动器窗口不可聚焦，不是游戏问题。单元 297 全过，`selftest.py --no-shots` 全过
- 更新记录：[2026-11-30-replay-fix](../../xiaojianghu-godot/docs/updates/2026-11-30-replay-fix.md)
- 留给接手的人：截图验证没做（不开窗口），清单见更新记录末节；复玩-03 的 Esc 要在可聚焦窗口里按一次确认

### 2026-11-30 · 修支线自动测试查出的 4 个游戏问题
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，按 `docs/review/2026-11-30-pre-hangao-fix3/brief-sidefix.md`）
- 状态：本地完成（未提交）
- 范围：`game/scripts/core/story_runtime.gd`（新 `Story.query`：剧本拿游戏函数当条件时同步取值）、`flow/side_aqi.gd`、`flow/chapter.gd`、`flow/side_outsiders.gd`、`flow/side_town.gd`（酒钱开到半日 4；字谜一个时段两局）、`flow/side_north.gd`（有三方跑腿要问时周婶、陈伯不先插闲话）、`scripts/tests/side_sweep.gd`；新测试 `game/test/side_fix_1130_test.gd`（12 项）。没改台词、ink、scripts.json。`--sidesweep` 全部支线 160 遍全走通、问题 0 条
- 更新记录：[2026-11-30-side-fix](../../xiaojianghu-godot/docs/updates/2026-11-30-side-fix.md)
- 留给接手的人：交 Gemini 两处（酒钱托付里“我去找他们管事的”一项实际出不来，删或补第三天的店家台词；字谜同时段第二局缺专用开场句），见更新记录末节。全套自测未跑，等主会话统一跑
### 2026-11-30 · 汉皋城前第三轮 · 程序第二批（接台词补丁、选项效果、排期匀平、新素材）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，按 `docs/review/2026-11-30-pre-hangao-fix3/brief-prog2.md`）
- 状态：本地完成（未提交）
- 范围：`story_patch.json` 66 条全部接成（新工具 `tools/apply_story_patch_fix3.py`，备份 `_attic/2026-11-30-fix3-story/`）；撤 `hg_pack_review`、`hg_road`；T10 保留 11 场落效果、10 场改单线；15 场挪窗口，期 0～20 每期 1～4 场；第一章送药、探路两段新台词（新 `story/风起-药棚帮忙.ink`、改 `风起-日常活动-行踪版.ink`，新外部函数 `fq_bond`）；接新表情、傍晚底图、厨房白天、3 张 CG（培养对白新写法 `cg`）。改 `game/scripts/cultivation/` 多处、`flow/chapter.gd`；新测试 `game/test/pre_hangao_fix3_story_test.gd`（16 项）；导出 `docs/review/2026-11-30-pre-hangao-fix3/script_v5.md`。全套自测单元 263 全过、行踪表对不上 0；截图 cult-hub、cult-entry 基线未更新
- 更新记录：[2026-11-30-pre-hangao-fix3-prog2](../../xiaojianghu-godot/docs/updates/2026-11-30-pre-hangao-fix3-prog2.md)
- 留给接手的人：**`tools/sync_assets.py` 别再跑**——它按大小从原版覆盖，这次覆盖了 181 张新图、复活了 335 张旧素材，已逐字节还原（`_attic/2026-11-30-sync-incident/`），`art_delivery.md` 第三节那句要删。`gy_l02` 收尾两句还是旧剧情的话，要 Gemini 补

### 2026-11-30 · 开始部分支线逐条走通的自动测试（--sidesweep）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，按 `docs/review/2026-11-30-pre-hangao-fix3/brief-sidecov.md`）
- 状态：本地完成（未提交）
- 范围：只加测试、测试工具、文档：`game/scripts/tests/side_sweep.gd`（新）、`game/scripts/core/boot.gd`（加 `--sidesweep` 入口三行）、`tools/selftest.py`（第二阶段三组并行）、`docs/branch-coverage.md`（第八节“开始部分支线”）。不动游戏运行代码和数据
- 更新记录：[2026-11-30-side-sweep](../../xiaojianghu-godot/docs/updates/2026-11-30-side-sweep.md)
- 留给接手的人：17 条支线、159 遍，完整走法全部收尾。查出 4 个游戏问题没修，待主会话定：小耗子讨饼一段出不来（剧本拿游戏函数当条件）、酒钱“找管事”出不来、字谜一半出不来、药单头一回问周婶被北坡闲话挤掉（复现见 branch-coverage.md 8.3）。修好后全套自测的“开始部分支线”才会过

### 2026-11-30 · 汉皋城前第三轮 · 补素材补做（shimu、fang 的基础图去道具）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，接 S1～S8 那条）
- 状态：本地完成（未提交）
- 范围：`game/assets/production/cultivation/household-v1/shimu.png`（去面碗、热气、烟影）、`fang.png`（去一摞书），蒙版局部重绘（绿底法）后原地替换，旧图进 `_attic/2026-11-30-fix3-art/`（manifest、restore.sh 已补）。用到它们的场次里没有非得端碗／抱书的，未另存带道具版。生图 3 次（局部重绘），当前源 openai-sunburst-2.6。没动 `game/scripts/`、scripts.json
- 更新记录：[2026-11-30-pre-hangao-fix3-art](../../xiaojianghu-godot/docs/updates/2026-11-30-pre-hangao-fix3-art.md)
- 留给接手的人：`shimu.png` 手指下方裙摆（y≈1405–1420）有一道横向断口，重绘两次没修好按规则停了；对话场景里被底栏挡住。`gy_noodles` 卡面若要端碗，改指已有 `shimu_bowl.png`（见交付清单）

### 2026-11-30 · 汉皋城前第三轮 · 补素材（S1～S8）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，按 `docs/review/2026-11-30-pre-hangao-fix3/brief-art.md`）
- 状态：本地完成（未提交）
- 范围：局部重绘后原地替换 `game/assets/production/cultivation/household-v1/` 的 shimu_smile、shimu_worry、zhong（fun 实际读到的图）、fang_smile、pei*（14 张）；新增 shimu_bowl、shimu_bowl_worry、fang_books、bandit／bandit_normal／bandit_angry，`story-bg-v1/` 的 dusk_courtyard、dusk_porch、dusk_bamboo_path、dusk_mountain_road、kitchen_day，`shared/` 的 cg_gy_ys_box_mark、cg_gy_night_return、cg_hg_gate（均 20261130）。旧图进 `_attic/2026-11-30-fix3-art/`。生图 36 次，当前源 openai-sunburst-2.6。没动 `game/scripts/`、scripts.json、story/*.json
- 更新记录：[2026-11-30-pre-hangao-fix3-art](../../xiaojianghu-godot/docs/updates/2026-11-30-pre-hangao-fix3-art.md)
- 留给接手的人：新图怎么接（表情名、PLACES 的 dusk 档、CG 放哪句）见 `xiaojianghu-godot/docs/review/2026-11-30-pre-hangao-fix3/art_delivery.md`，第二批接入。shimu.png、fang.png（两人的 fun）已由上面一条补做去道具。殷红缨任务写“红衣”，立绘是白衣红发带，CG 按立绘画

### 2026-11-30 · 汉皋城前第三轮 · 程序第一批（P1～P9）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，按 `docs/review/2026-11-30-pre-hangao-fix3/brief-prog1.md`）
- 状态：本地完成（未提交）
- 范围：P2～P9 修好：南门“查看行记”开行记页、首页副标题写汉皋南门外；任务浮标等对白播完；时间字卡加“点击继续”；战斗中菜单不再抢 Esc，子菜单加右键／表头返回；培养换期和切磋考校前回满气血内力（不改数值）；属性一览隐藏没途径的刀法、音律，练功结算只留一种口径；谷中消息补开放日期、行程指路到主线地点；切磋考校结束给结果小结。P1 没复现到 codex 那次，补了两处兜底（南门返回标题走 Flow.to_title、读档入口清残留的主线运行标记）和两份存档夹具 `tests/saves/cult/`。动了 `game/scripts/` 下培养、战斗、流程、界面、菜单代码，新增 `game/test/pre_hangao_fix3_test.gd`（25 项）。没动 scripts.json、story、globals.json、assets。截图 `xiaojianghu-godot/build/test-shots/2026-11-30-fix3/`
- 更新记录：[2026-11-30-pre-hangao-fix3-prog1.md](../../xiaojianghu-godot/docs/updates/2026-11-30-pre-hangao-fix3-prog1.md)
- 留给接手的人：全套自测除截图对比外全过；截图 `cult-hub`（已知）、`cult-entry`（消息多了日期）基线未更新待确认。P1 请 codex 按原步骤复验。步法门槛、月底小结口径、消息日期是否只加几条，待主会话／用户定

### 2026-11-30 · 汉皋城前第三轮修改（合并清单，三路并行）→ 12-01 扩展为第一章＋汉皋城前整改
- 工作区：xiaojianghu-godot（5 月台词草稿在 xiaojianghu/docs/design/script-drafts/T2-01、T2-02）
- 谁：Claude Code（T3，派活、验收、定事）；Gemini（台词）；命令行 Claude（程序、出图、画面审查）；codex（试玩、复玩）
- 状态：本地完成（未提交），只差用户解锁电脑后 codex 在最新版上的最终人工复玩
- 范围：总结见 `xiaojianghu-godot/docs/review/2026-11-30-pre-hangao-fix3/整改总结.md`（各批次的条目和更新记录都在下方各条）
- 更新记录：[2026-12-01-visual-audit](../../xiaojianghu-godot/docs/updates/2026-12-01-visual-audit.md)（最后一批）；其余见总结第一节
- 留给接手的人：用户 12-01 授权主会话直接定事，所定事项列在总结第二节；最终复玩结果填在总结第五节

### 2026-11-30 · codex 体验试玩（第一章＋培养一月到汉皋南门）完成
- 工作区：xiaojianghu-godot
- 谁：Claude Code（T3，派活）；codex（gpt-6.2-sol）试玩
- 状态：试玩本地完成；两处小改动本地完成（未提交）
- 范围：体验记录 `build/test-shots/2026-11-30-codex体验试玩/`（体验-0 第一章 8/10、体验-1 一二月、体验-2 三月、体验-3 四月到城门，汉皋城前总评 8/10，截图约 50 张）。为并行试玩，`tools/gd_bg.sh` 加 `GD_APP`、`GD_SLOT=left|right`（`game/scripts/core/boot.gd` 按它摆窗口），并按用户要求默认静音（无声音频驱动，`GD_SOUND=1` 恢复）。`game/scripts/cultivation/cu_hub_views.gd`：“调试：谷中日程”原来默认开、正式包也会盖住养成栏，改为默认关，开关只在调试版设置里出现（相关测试 22 项过）
- 更新记录：只出试玩记录，入口是 `xiaojianghu-godot/build/test-shots/2026-11-30-codex体验试玩/体验-3-四月到城门.md` 末尾的“汉皋城前总评”
- 留给接手的人：试玩新发现待处理：读档落点又落到山居客院路口（要按 J 才接回对白）；四月月底说“走吧”却回谷中日程、翻五月才上路；武学子菜单 Esc 退不出；考校时内力不够用不出试锋；油纸条三段记录都没见到，要查是分支还是漏看。gd_bg.sh 默认静音后，若有自测要听真实声音输出需加 GD_SOUND=1；静音和左右分屏还没在虚拟屏上开窗实看。codex 绑 Godot 超时先重启 SkyComputerUseService（先问用户）；长时间试玩要分段开新会话，否则截图攒多了每步变 2 分钟

### 2026-11-30 · 汉皋前复评（现版）：Gemini 复评完成，codex 体验试玩卡住
- 工作区：xiaojianghu-godot（只新增评审材料和截图；另有过剧情底栏的界面改动，见 11-30 修问题条目的更新记录）
- 谁：Gemini 复评；codex 体验试玩；Claude Code（桌面）派活、转述
- 状态：Gemini 复评本地完成；codex 体验试玩两次都没玩成（它的电脑操作工具报 `js execution timed out; kernel reset`，游戏窗口本身正常出画）
- 范围：`docs/review/2026-11-30-pre-hangao-recheck/`（任务说明 README、现版剧本 `script_v4.md`、全程截图 `shots/` 70 张、Gemini 的 `report2.md`）；`build/test-shots/2026-11-30-codex体验试玩/`（codex 的记录和一张开场截图）
- 更新记录：只出评审稿和试玩记录，入口是 `xiaojianghu-godot/docs/review/2026-11-30-pre-hangao-recheck/report2.md`
- 留给接手的人：用户 11-30：“重点先放在汉皋城前的剧情”，要 Gemini 的评价和 codex 的游玩体验，“都去完成”。Gemini 新指出四月铺的“照川西市试艺”、木鸟和油纸条“初五前”与 5 月汉皋台词草稿没接上。codex 的体验试玩（一二月、三月、四月到城门三段）还欠着，等它的电脑操作恢复后重派

### 2026-11-30 · 移走被替换掉的旧素材
- 工作区：xiaojianghu-godot（规则在 xiaojianghu）
- 谁：Claude Code（桌面，素材白边会话）
- 状态：本地完成（未提交）。全套自测除截图对比 1 张外都过；那张是培养主界面多了底部属性栏，属于别处的界面改动，和素材无关。培养全程重跑一遍，问题 0 条
- 范围：`game/assets/` 下 335 张已被新版替换、运行读不到的旧图连同 .import 移到项目根 `_attic/2026-11-30-old-assets/`（manifest.json、restore.sh），不动脚本和剧情数据；去白边备份的 restore.sh 跳过了其中 57 张；R-清理-01 补上“替换素材时同一次改动就移走旧图”（用户原话，指纹已登记）
- 更新记录：[2026-11-30-old-assets](../../xiaojianghu-godot/docs/updates/2026-11-30-old-assets.md)
- 留给接手的人：登记表（production-assets、PRODUCTION_ASSET_PATHS、dlg paths、asset_manifest）里还留着已移走文件的路径，运行时不读这些条目；packs.json、export_presets.cfg 下次跑 `tools/export.py` 时会重新生成。不要再跑 `tools/sync_assets.py`，它会从原版把旧图拷回来。gj_v1 特效、song_gifts 等只是暂时没接进游戏、找不到替换它们的新版，这次没动

### 2026-11-30 · 汉皋前问题第二轮修复（截路拖后、运行中读档落点）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（命令行，按 `docs/review/2026-11-30-pre-hangao-fix/brief-fix2.md`）
- 状态：本地完成（未提交）；全套自测全过，虚拟屏全程测试问题 0 条
- 范围：`game/scripts/cultivation/cu_core.gd`（closeResult）、`game/scripts/flow/flow.gd`（to_title）、`game/scripts/ui/typeset.gd`（_refit）、`game/scripts/tests/fullrun.gd`、`savecheck.gd`、`game/test/pre_hangao_fix_1130_test.gd`
- 更新记录：[2026-11-30-pre-hangao-fix](../../xiaojianghu-godot/docs/updates/2026-11-30-pre-hangao-fix.md) 末尾“第二轮”
- 留给接手的人：截路拖后的根因是 `gy_m05` 收尾就推期，读档落点的根因是返回首页时没发“离开培养”信号、主线 resume 的运行中标记不放。待 codex 按原步骤手动复验这两条；“运行中再读档”目前只有一份存档夹具能走到

### 2026-11-30 · 素材白边处理（先 Q 版，再全量排查）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（桌面，素材白边会话）
- 状态：本地完成（未提交）；已重新导入，虚拟屏截图核对过
- 范围：新增 `tools/defringe.py`；改写 `game/assets/` 下 199 张透明图的像素（Q 版立绘 household-v1 119 张、hero-empty 20 张、对话立绘 portraits 32 张及根目录副本 24 张，另 4 张），原图在项目根 `_attic/2026-11-30-defringe/`（manifest.json、restore.sh）。没动脚本和数据
- 更新记录：[2026-11-30-defringe](../../xiaojianghu-godot/docs/updates/2026-11-30-defringe.md)
- 留给接手的人：对照图在 `xiaojianghu-godot/docs/review/2026-11-30-defringe/`。像素精灵、图标描边、特效、地图没处理（浅色像素是画出来的）。用户已批准：新图入库前跑 `defringe.py scan` 已写进 R-生图-04（rules.json 指纹已登记，art-pipeline.md 补了操作说明）

### 2026-11-30 · 修汉皋前试玩问题；写新台词导入程序（两件同时做）
- 工作区：xiaojianghu-godot
- 谁：两位命令行 Claude（`claude_task.py`，走命令行登录额度）；Claude Code（桌面）拆任务、验收
- 状态：修问题两轮、导入程序均本地完成（未提交）。桌面会话重跑全套自测两次全过（单元测试 223）；codex 四次复验（`xiaojianghu-godot/build/codex-playtest-20261129/notes-4～6*.md`）确认五条都修好，并把四月到汉皋城门连着走通
- 范围：甲（修问题）会改 `game/scripts/cultivation/`、对白排版、江湖菜单相关脚本，可能动事件登记，任务说明 `docs/review/2026-11-30-pre-hangao-fix/brief-fix.md`；乙（导入程序）只新增 `tools/import_script_drafts.py`、`build/script-import/`、`docs/review/2026-11-30-script-import/`，不动 `game/`
- 更新记录：甲：[2026-11-30-pre-hangao-fix](../../xiaojianghu-godot/docs/updates/2026-11-30-pre-hangao-fix.md)
- 乙（导入程序）结果：本地完成（未提交）。新增 `xiaojianghu-godot/tools/import_script_drafts.py`（解析 15 批草稿、口径映射、暂存数据；`--check` 只校验、`--coverage` 对照游戏现状、`--apply` 只留接口）、`import_script_drafts_report.py`、`tools/tests/test_import_script_drafts.py`（34 个单元测试）；产物在 `build/script-import/`；接入清单见 [report.md](../../xiaojianghu-godot/docs/review/2026-11-30-script-import/report.md)（附录 [appendix.md](../../xiaojianghu-godot/docs/review/2026-11-30-script-import/appendix.md)）。解析 106 场、3996 句、240 选项、24 处战斗，格式错误 0 条、警告 3 条；没动 `game/`、草稿，没跑游戏和自测
- 留给接手的人：用户 11-30 对“先修问题还是先接台词”答“都同步去做”。两边不碰对方的文件；乙不跑游戏和自测，免得和甲抢虚拟屏。新台词真正接进游戏是乙交付之后的下一步。乙留下的待拍板：13 月要不要改成整月外出月、16 月夏疫算不算整月外出（草稿与 `D.journeyMonths` 不一致）；地点编号归并；徐令仪等表情补图；先接哪一段（建议 6～9＋11～12 月谷内段）见报告 §7～§9
- 试玩后还剩的小问题（未修）：城门结束页“查看行记”打开的是队伍页；首页“继续进度”标签仍写“归云谷·山居客院”（实际读回是对的），读回时闪一下探索键位和旧地图题签；四月到出发没见到独立的捆行李场，排期待核；培养页左侧“调试·谷中日程”有时伸出窗口；立绘与台词不搭（江采薇交代干粮时端热碗、方迟临别抱书、钟拙邀切磋时举木鸟）；山路和南门底图没有台词里说的车马行人；探索地图里的对白还没接新排版层；具名存档读回和部分选项分支 codex 没验到；历练中存的档读回留在地图上，要不要改待用户定。导入程序交付见 `xiaojianghu-godot/docs/review/2026-11-30-script-import/report.md`，待用户定 13／16 月哪个是整月外出、先接哪一段

### 2026-11-29 · 汉皋前已实装剧本清理（台词第一批 T1-01 接入）
- 工作区：xiaojianghu-godot
- 谁：Gemini 出改动条目；Claude Code（桌面）接入和测试
- 状态：本地完成（未提交）；全套自测全过，虚拟屏全程测试一遍问题 0 条
- 范围：`game/data/cultivation/scripts.json`、`game/data/runtime/globals.json`、`game/data/js/qh-pre-hangao-data.json` 里 6 场 10 句（清旧寿宴和端阳引子、陈伯伤腿台词、“周掌门”称呼）
- 更新记录：[2026-11-29-t1-01-patch](../../xiaojianghu-godot/docs/updates/2026-11-29-t1-01-patch.md)
- 留给接手的人：codex 11-29 夜分三段试玩验收（记录和截图在 `xiaojianghu-godot/build/codex-playtest-20261129/notes-1～3.md`）：改过的 6 场新句都在、连得上；查出待修——三月中旬走了旧版“同行送药”而跳过新版“雨后这段路”（截路到下旬才补播）、读档后画面落在山居客院探索地图、`--cultivation=month3` 快进入口 17 条谷中消息撑出窗口关不掉（`cu_hub_views.gd:180`、`cu_hub.gd:506`）、句尾单字和选项标点单独换行、行记“继续当前行程”被图标压住、人物图鉴关联说明裁切。均未修。`gy_m02` 的 `rest` 分支只改了台词、没从结构里删（牵连 `cu_household.gd` 和旧存档）；`globals.json` 的旧句对照表和 `qh-pre-hangao-data.json` 里 `gy_m07` 的“候选修订”旧开场没清，不是实际播的台词

### 2026-11-28 · 落定事实表，开始排培养部分台词（Gemini 起草并自查）
- 工作区：xiaojianghu（事实表、设计稿、台词草稿）；接入游戏时再动 xiaojianghu-godot
- 谁：Gemini（直连 Antigravity）落定事实表、排分批表、写台词、自查；Claude Code（桌面）派活、机械核对、转述，之后做程序接入
- 状态：事实表落定、培养部分 16 批台词草稿（112 场，约 15.6 万汉字）、Gemini 总复查均本地完成（未提交）；T1-01 已接进游戏（见 11-29 条目），其余 15 批还是草稿，未接入
- 范围：`bible/定稿事实.md`（锁 F-0077，新增 F-0080／0081／0082／0084，F-0083 作废）；`docs/design/romance-rework-rules-20261127.md` 同步；`docs/design/script-drafts/`（分批表 README、batches.json、各批台词草稿）；`docs/design/story-rework-briefs/plot-dialogue14.md`（任务说明）和各批 `dialogue-*-result.md`
- 更新记录：台词草稿就是结果，入口是 `docs/design/script-drafts/README.md`
- 留给接手的人：用户 11-28 对 Gemini 总复查的四件待定事项说“按建议定，开始”。台词草稿还没有接进游戏（`scripts.json` 未动）；已实装场次要改的地方写成“改动”条目，等程序侧执行并跑自测。改事实表之前的版本在项目根 `_attic/2026-11-28-story-pre-enrich/pre-dialogue/`。暂停时的全量备份在 `_attic/2026-11-29-before-gemini-account-switch/`（另有同名 tar.gz），里面 `tools/dialogue_drive.py` 是按 `batches.json` 逐批派活的驱动（已完成的批靠同目录 `<批次>.done` 标记跳过；Gemini 额度用完会自己停）

### 2026-11-28 · 全作总策划：舞台放大、任务分路线、文本超 70 万字
- 工作区：xiaojianghu（只动设计稿）
- 谁：Gemini（直连 Antigravity）调研、策划、九批丰满、自评；Claude Code（桌面）派活、机械核对、四路独立评审、汇成报告
- 状态：总策划、九批情节丰满、Gemini 自评、桌面 Claude 评审、双评报告、第二轮改稿（R1～R10，含朝廷线只锚樊城榷场）、Gemini 总复查均本地完成（未提交）；Gemini 的结论是可以先开培养前段台词，另有 4 件事等用户定（见 `design/story-review2-gemini-20261128.md` 开头）
- 范围：`docs/design/story-rework-briefs/plot-plan9.md`、`plot-enrich10.md`、`plot-selfreview11.md`（任务说明）与九份 `enrich-P*-result.md`；新出 `docs/design/story-master-plan-20261128.md`、`world-expansion-20261128.md`、`side-quests-master-20261128.md`、`story-self-review-gemini-20261128.md`、`story-claude-review-20261128.md`、`story-review-report-20261128.md`；改写 `hangao-rework-m5／m13`、`cultivation-y1-late／y2-y3`、`companions-deep-4a／4b／4c`、`companions-men`、`companions-cross-arcs`、`travel-rework`、`endgame-baishi-rework`（均为 20261127／28 稿）。游戏数据、定稿事实表、已实装剧本没动
- 更新记录：只出设计稿；入口是 [双评报告](design/story-review-report-20261128.md)
- 留给接手的人：用户 11-28：“舞台不够大，朝廷相当于只有一个小部门参与了就有点小打小闹了，你可以参考下大侠立志传……任务的剧情我希望是可以曲折离奇一点，会随着主角的不同抉择而导致不同的路线……剧情起码是比这个（侠客风云传 40～70 万字）丰富……Gemini 完成后先自己评审……然后再让 claudedesktop 去评审一遍，把两个结果做成报告给我”。改稿前的版本在项目根 `_attic/2026-11-28-story-pre-enrich/`（七位女同伴的结缘场、4a 培养期感情戏眼在这轮被压掉，补回要用它）。`F-0080～F-0084` 和锁定 `F-0077` 只是提议，未进事实表。大纲评审稿那 9 项改动已并进总策划，不单独同步。用户看过双评报告后：“其他的都按照你建议的改，不要特别在意体量的问题，先把内容捋顺，尽可能地多路线，以及流畅……感情线还是要丰满一点点的”；“同伴反转去掉一半幕后黑手、两条大型奇遇改掉一条”这一项用户在问理由，尚未定，第二轮不动。第二轮改稿前的版本在 `_attic/2026-11-28-story-pre-enrich/pre-revise/`。用户 11-28 续定：此后剧情评审都交 Gemini，桌面 Claude 不再评，只做机械核对和转述；朝廷线只靠樊城榷场一件史实，其余为剧情服务，具体设计归 Gemini（任务说明 `plot-revise12.md` 的 R10、总复查 `plot-review13.md`）。各批结果在 `story-rework-briefs/revise-R*-result.md`；R10 前、总复查前的版本也在同一 `_attic` 目录（`pre-R10`、`pre-review2`）。定稿事实表、游戏数据仍未动；`romance-rework-rules-20261127.md` 还没同步到新口径

### 2026-11-28 · 故事大纲总评审：讲什么故事、每个人和主线的联系
- 工作区：xiaojianghu（只新增一份评审稿）
- 谁：Gemini（直连 Antigravity）评审；Claude Code（桌面）派活、机械核对、汇报
- 状态：评审稿本地完成（未提交），机械核对通过；文末 9 项改动未同步回各稿，等用户点头
- 范围：`docs/design/story-rework-briefs/plot-review8.md`（任务说明）；`docs/design/story-outline-review-20261128.md`（Gemini 交付）。不改已有 14 份情节稿
- 更新记录：只出评审稿，结果就是上面那份文档
- 留给接手的人：用户 11-28：“先让 gemini 评审所有的故事大纲，具体要讲一个什么样的故事，然后尽量每个人的故事都和主线有联系，不至于太脱离主线”。评审稿末尾的改动清单要等用户点头后再同步回各稿

### 2026-11-27 · 剧情定稿先行：Gemini 逐批定情节，台词和素材后排
- 工作区：xiaojianghu（只新增设计稿）
- 谁：Gemini（直连 Antigravity，不经中转站）定情节；Claude Code（桌面）派活、机械核对、汇报
- 状态：情节设计稿 14 份本地完成（未提交），机械核对通过；台词和素材未开始，等用户点头
- 范围：`docs/design/story-rework-briefs/`（任务说明）；`docs/design/hangao-rework-m5-20261127.md`、`hangao-rework-m13-20261127.md`、`story-canon-sync-20261127.md`、`cultivation-y1-late-`、`cultivation-y2-y3-`、`romance-rework-rules-`、`companions-deep-4a／4b／4c-`、`companions-cross-arcs-`、`travel-rework-`、`endgame-baishi-rework-20261127.md`（Gemini 交付，共 12 份）；11-28 按用户“男性伙伴也要有方向……角色的强度和入队难度一致”另出 `companions-men-20261128.md`、`companions-recruit-balance-20261128.md`（后者第四节列的 9 处已由 Gemini 同步回前面各稿，逐条说明见 `story-rework-briefs/sync7-result.md`；`companions.md`、`companion-power.md`、`companion-men.md` 开头加了以新稿为准的说明）
- 更新记录：只出设计稿，结果就是上面几份文档；总览在 [白石终局稿](design/endgame-baishi-rework-20261127.md) 第九节
- 留给接手的人：用户 11-27 晚定“先让 Gemini 把现有剧情都调整好，然后再安排台词以及对应素材”。所以情节全部定完之前不写新台词、不出新素材；归云谷立绘手绘化停在现状（两张定稿未入库、方迟卢小豆草稿未定）。终局稿第九节列了 7 处对不上的地方和裁定，其中第 2 条说《山道截路》没做战斗是错的（已做，见剧情接入记录）；定稿事实表和游戏数据都还没按这些稿改。Gemini 运行中途可能因服务端报错中断而脚本不报，派出几分钟后要看一眼对话库还在不在动

### 2026-11-27 · 萧白开场改为 18 岁（文档、台词、数据、代码）
- 工作区：两边
- 谁：Gemini（中转站 t1127-194708-f215）定方案和改动清单；Claude Code（桌面）照清单落实
- 状态：本地完成（未提交）；全套自测除三项与年龄无关的失败外都过
- 范围：`bible/定稿事实.md` 的 F-0001、`story-atlas.json` 等二十余份设计文档；`xiaojianghu-godot/game/data/cultivation/scripts.json`、`data/runtime/globals.json`、`data/npc/banter.json`、`scripts/cultivation/cu_core.gd`／`cu_household.gd`／`cu_coverage.gd`、`scripts/flow/side_banter.gd`、`docs/specs/` 5 份；`tools_docs/story_lint.py`、`tools_story/build_atlas.py` 和两个起草脚本
- 更新记录：[萧白开场改为 18 岁](../../xiaojianghu-godot/docs/updates/2026-11-27-hero-age-18.md)
- 留给接手的人：用户 11-27 定；结缘不再有年龄门槛，第 13 月短谈改名《入谷一年》（编号 `gy_new_year_dawn` 不变）；殷红缨两场个人戏的窗口还是第 65 期起，等 Gemini 定新起始期；`build_atlas.py` 的“原稿引用存在”检查早就不过，派生文档这次是手工改的

### 2026-11-27 · Gemini 汉皋城前剧情整改的代码实现
- 工作区：xiaojianghu-godot；另改 xiaojianghu 的回扣登记表
- 谁：Claude Code（桌面）；剧情上改什么是 Gemini 定的（t1127-184208-4dea）
- 状态：本地完成（未提交）；单元测试 207 个全过，全程跑走到汉皋城门；选项小奖励、事件窗口、收药人显示名三样后来被另一路会话的改稿取代（见更新记录第五节）
- 范围：13 份剧本编进 `game/data/story/`；培养台词补丁写进 `game/data/cultivation/scripts.json` 和 `game/data/runtime/globals.json`；`cultivation/cu_pre_hangao.gd`（路线认师承功法）、`cu_household.gd`、`menu/quest.gd`（行记七条线索）、`flow/chapter.gd`（火场救人后果）、`flow/side_north.gd`、`side_hidden.gd`（《折锋剑法》改名《断锋剑法》）；新工具 `tools/apply_cultivation_patch.py`；新测试 `game/test/story_rework_1127_test.gd`；`xiaojianghu/docs/design/registry/story-hooks.json`
- 更新记录：[Gemini 汉皋城前剧情整改：代码实现](../../xiaojianghu-godot/docs/updates/2026-11-27-story-rework-neon-impl.md)
- 留给接手的人：没做的有培养对白界面改造（I-10）、《雨后这段路》的山道小冲突战、《带得走的本事》并进《六十年前的汉皋》、美术演出需求；更新记录第三节有四处台词和实际对不上的地方要转给 Gemini；北坡剑谱 11-30 起用回《折锋剑法》「卸锋」。**交接（用户 11-27 晚定）：两个会话撞过车，后续的剧情实现只留“汉皋前培养部分整改”那个会话做，本会话不再动剧本数据和培养脚本。**接手时注意三点：①选项小奖励、事件窗口、收药人显示名以那个会话的写法为准（更新记录第五节）；②路线判定 `cu_pre_hangao.gd` 的 `route_of`、五场针路版本、行记 `quest.gd` 的 `MOUNTAIN_LINES`、`chapter.gd` 的 `rescue_aftermath` 是本会话加的，再套台词补丁时别冲掉；③《折锋剑法》是用户 11-25 认可过的名字，Gemini 改成了《断锋剑法》，**用户 11-30 定用回《折锋剑法》「卸锋」，代码、剧本、测试、回扣登记表已改回；Gemini 的设计文档里还写“断锋”，要告诉它**

### 2026-11-27 · 周砚考校与方迟陪练补移植、三门功法封顶、竹匾节点
- 工作区：xiaojianghu-godot
- 谁：Claude Code（桌面）
- 状态：本地完成（未提交）
- 范围：`game/scripts/battle/rules.gd`、`battle.gd`、`stats.gd`、`flow/chapter.gd`、`game/data/runtime/globals.json`（四门功法的 `earlyCap`）、新增 `game/test/guiyun_training_test.gd`
- 更新记录：[周砚考校与方迟陪练补移植](../../xiaojianghu-godot/docs/updates/2026-11-27-guiyun-training-port-fixes.md)
- 留给接手的人：考校现在照原版按“叫停后收不收招”判稳、急、没出手，不再要打倒周砚；考校不认师承路线、师承线进行记两处等 Gemini 的台词（t1127-184208-4dea）

### 2026-11-27 · 汉皋前培养部分整改：对白排版、剧情改稿接入、归云谷立绘手绘化
- 工作区：xiaojianghu-godot
- 谁：Claude Code（桌面统筹）＋命令行 Claude（排版，走命令行登录额度）＋Gemini（剧情改稿，直连 Antigravity，不经中转站）
- 状态：排版、剧情接入、两轮改稿对齐本地完成（未提交）；立绘手绘化进行中
- 范围：`game/scripts/cultivation/cu_story.gd`、`cu_household.gd` 等培养对白演出（收起无关界面、三席位轮换、夜和傍晚色调、手绘立绘入口）；`game/data/cultivation/scripts.json` 和 `globals.json` 的培养事件登记（按 Gemini 的 `story_patch.json`、`story_changes.md` 改台词、窗口、新戏《山道截路》）；归云谷人物手绘立绘草稿在 `docs/review/2026-11-27-guiyun-handdrawn-v1/`
- 更新记录：[培养对白排版整改](../../xiaojianghu-godot/docs/updates/2026-11-27-cultivation-dialog-layout.md)、[汉皋前培养剧情改稿接入](../../xiaojianghu-godot/docs/updates/2026-11-27-pre-hangao-story-apply.md)
- 留给接手的人：用户 11-27 定“排版按桌面 Claude 的建议、立绘同步手绘化并经评审、剧情由 Gemini 全权改”。剧情补丁 64 条接成 46 条，另 18 条和针路版经 Gemini 对齐后以现状为主，另出 14 条（`story_patch_v2.json`，`tools/apply_story_patch_v2.py` 已接，全套自测全过）；另一轮的 `tools/apply_cultivation_patch.py` 不要再跑。`tools/apply_story_patch.py` 不带 `--dry-run` 就会真跑并重写 `_attic/2026-11-27-story-patch/*.prev`，查看请带 `--dry-run`。立绘：师母用 `raw_v5/shimu.png`，小师叔用户选方案 B；两张定稿在 `final/`，结构评审通过（`portrait-review/`），未入库；方迟、卢小豆草稿在 `raw_b3/` 等用户看，其余未出，手绘立绘总开关仍关

### 2026-11-27 · 剧情整改总体规划（Gemini 定方案，桌面 Claude 只做程序和汇报）
- 工作区：xiaojianghu（只新增一份规划文档）
- 谁：Gemini（中转站）规划和设计；Claude Code（桌面）派活、核对、汇报
- 状态：规划文档本地完成（未提交），中转站 t1127-185214-cc71 已机械核对通过；各批设计稿和程序都还没开始
- 范围：新增 `docs/design/story-rework-plan-20261127.md`；依据 `docs/design/story-pacing-review-20261127.md`
- 更新记录：规划阶段只读，结果就是这份文档：[全游戏剧情整改总体规划](design/story-rework-plan-20261127.md)
- 留给接手的人：用户 11-27 定“暂时不做 2 周目”和“15 位女同伴全部做深，江湖是个儿女情长的故事”（都记在规划文档开头）；规划已由 Gemini 按这两条修订完（t1127-191638-d684 通过）：15 人感情线各有核心矛盾、第 4 批拆成 4a／4b／4c；用户 11-27 又定“直接把年龄设成 18 岁，整体调节一下”（萧白开场 18 岁，要改 F-0001，Gemini 出调整方案和改动清单）；其余五项待用户表态；用户 11-27 定分工：规划和设计全部交 Gemini，桌面 Claude 只负责程序实现和汇报；暂时不经评审台，要用户定的事直接在会话里问

### 2026-11-27 · 汉皋城前剧情整体整改交 Gemini（桌面 Claude 只做代码实现）
- 工作区：xiaojianghu-godot（story/ 下的剧本）、xiaojianghu（bible/定稿事实.md）
- 谁：Gemini（中转站 t1127-184208-4dea）定和改；Claude Code（桌面）只做代码实现
- 状态：Gemini 已交回并通过机械核对（未提交）：改了 13 份 .ink、定稿事实新增 F-0078 和 F-0079；培养台词补丁和代码实现清单已由桌面 Claude 落实（见上一条）
- 范围：Gemini 可改 `xiaojianghu-godot/story/*.ink` 和 `bible/定稿事实.md`，交付放 `xiaojianghu-godot/docs/review/2026-11-27-pre-hangao-story-rework-neon/`；培养台词以补丁文件交回，由桌面 Claude 写进数据
- 更新记录：交付在 `xiaojianghu-godot/docs/review/2026-11-27-pre-hangao-story-rework-neon/`（通读记录、决定记录、台词补丁、实现清单、改动文件清单）；代码实现做完后补更新记录
- 留给接手的人：用户 11-27 原话“整体都让 Gemini 去改，你不要去干涉，你只负责代码实现，尽可能让 Gemini 认真看剧情”；Gemini 评审里“待用户拍板”的事这次按它自己的推荐定，记在交付的 decisions.md；别人不要同时改 story/ 下的剧本

### 2026-11-27 · 汉皋城前内容统筹表（各维度做到哪、缺什么）
- 工作区：xiaojianghu（只新增一份统筹文档，不改剧本、代码、素材和设定）
- 谁：Claude Code（桌面统筹，派只读子代理盘点）
- 状态：本地完成（未提交）
- 范围：新增 `docs/design/pre-hangao-status-20261127.md`；只读两个工作区的文档、剧本、数据和中转站
- 更新记录：只读盘点，结果就是[汉皋城前内容统筹表](design/pre-hangao-status-20261127.md)，没有另写更新记录
- 留给接手的人：“待核实”各项 11-27 晚已核查，结论在文档“一之二”：周砚考校判定、方迟只守不攻、三门功法封顶、考校认师承路线、师承线进行记、竹匾节点没反应六处确认是问题，都还没修；第十二节是等用户拍板的事。用户 11-27 定：暂时不经评审台，结果直接在会话里说

### 2026-11-27 · 全游戏剧情节奏评审（派 Gemini，对标侠客风云传的复杂度）
- 工作区：xiaojianghu（只新增一份评审文档，不改剧本和设定）
- 谁：Claude Code（桌面统筹）派活给 Gemini（中转站）
- 状态：评审文档本地完成（未提交）；桌面 Claude 已对照原文抽查；中转站 t1127-175152-dcc8
- 范围：新增 `docs/design/story-pacing-review-20261127.md`；只读 `xiaojianghu-godot/story/*.ink`、`bible/定稿事实.md`、`docs/design/` 下的剧情与日程文档；没有改剧本和设定
- 更新记录：评审是只读工作，结果就是这份文档：[全游戏剧情节奏与复杂度评审](design/story-pacing-review-20261127.md)
- 留给接手的人：用户 11-27 要求：剧情向侠客风云传的复杂程度靠，具体情节要更现代、更多元复杂；文档第六节七件事等用户拍板，拍板前不动剧本；同日另有一份汉皋前培养剧情复评在 `xiaojianghu-godot/docs/review/2026-11-27-pre-hangao-story-review-neon/`，两份结论要合着看

### 2026-11-27 · 汉皋城前培养剧情交 Gemini 复评（对照《侠客风云传》，看画面大方向和台词）
- 工作区：xiaojianghu-godot（只读剧本数据，新增评审材料）
- 谁：Claude Code（桌面统筹）派活，Gemini（Neon）评审
- 状态：评审报告已交回（report.md），只评未改；整改等用户定
- 范围：新增 `docs/review/2026-11-27-pre-hangao-story-review-neon/`（剧本导出 script.md、59 张对白画面、评审报告 report.md）；为拍画面改了两处测试代码：`game/scripts/tests/fullrun.gd`（带 `--shots` 时每场培养剧情拍一张）、`game/scripts/core/boot.gd`（带 `--walkthrough` 时 `--shots` 不再被当成批量截图清单）；不改剧本和事实表
- 更新记录：[材料说明](../../xiaojianghu-godot/docs/review/2026-11-27-pre-hangao-story-review-neon/README.md)，评审报告交回后补
- 留给接手的人：11-27 用户定暂时不经评审台，结论在会话里讲；报告里“回信用了旁白”是误报（那三句是署名信件），《手上的口子》那条没算上“点绛针法三重”的门槛；拍画面那趟全程测试报了一条“旁观演出意外改动了玩家状态：qiheSave”（第 3 场教学战拦路帮众），没查

### 2026-11-27 · 中转站自动把调研、文案、剧情交给 Antigravity 里的 Gemini 4 Neon
- 工作区：xiaojianghu（tools_docs/review_hub）
- 谁：Claude Code（中转站接 Antigravity）
- 状态：本地完成（未提交），正式中转站已重启生效
- 范围：新增 review_hub/antigravity_runner.py；dispatch.py 的 Gemini 登记、领活进程、派活分工说明；docs/design/story-writing.md 第六节和 story-writing 技能的起草默认改为派给 gemini
- 更新记录：[2026-11-27-review-hub-antigravity-neon](updates/2026-11-27-review-hub-antigravity-neon.md)
- 留给接手的人：正式库自检活 t1127-152347-f210 通过；Antigravity 要开着才领活；用户 11-27 定：调研、文案、剧情归 Gemini（Neon），生图和做素材由桌面 Claude 发起

### 2026-11-27 · 第二批配角与女主头像实机验收
- 工作区：xiaojianghu-godot
- 谁：Codex（中转站 t1127-134901-e187）
- 状态：62 张截图与核对记录本地完成（未提交）；中转站等待前置任务
- 范围：`docs/review/2026-11-27-cast-ui-shots/` 的实机截图与核对记录
- 更新记录：[实机截图索引与问题清单](../../xiaojianghu-godot/docs/review/2026-11-27-cast-ui-shots/README.md)
- 留给接手的人：程铎、乌魁缺观页入口；程铎、药商无关系卡，乌魁关系卡为字印。另有观页发顶裁切和阿栓、小禾关系头像裁脸，见记录。

### 2026-11-27 · 后山两张图：前景大树、野草药采集点、阻尼镜头（t…ae94）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（桌面主导）＋命令行 Claude（命令行登录额度）
- 状态：本地完成，未提交
- 范围：`game/scripts/flow/side_north.gd`、`world/world.gd`（deco 节点、camSoft 镜头分支）、`tests/sweep_npc.gd`、`game/assets/production/maps/backhill-props-20261127/`、`game/test/backhill_scenery_test.gd`
- 更新记录：[后山前景树、采集点、镜头](../../xiaojianghu-godot/docs/updates/2026-11-27-backhill-trees-herbs-camera.md)
- 留给接手的人：镜头推近、光影落叶等用户拍板；采药路现在共 4 处能采野草药；被夹的狼和药田拱痕仍是占位

### 2026-11-27 · 旧战斗精灵归档、“敌”印、北坡底图分区重出、过场 CG 六张入库；头目放大、三线站位与招援
- 工作区：xiaojianghu-godot
- 谁：Claude Code（桌面统筹）＋命令行 Claude（命令行登录额度，官方接口额度 12-01 才恢复）
- 状态：本地完成，未提交
- 范围：`game/data/runtime/globals.json` 的 BART、`battle/` 下 motion／rules／summon／boar／stats、`flow/side_north.gd`、`north_enc.gd`、`side_hidden.gd`、`ui/beast_seal.gd`、`flow/chapter.gd` 的 SHOTS、`prologue.gd`、北坡两张底图和掩码（世界 2040×1360）、`data/battle/defs.json` 的 BOSS_REST；旧图在 `xiaojianghu-godot/archive/`
- 更新记录：[旧战斗精灵、敌印、北坡底图、过场 CG](../../xiaojianghu-godot/docs/updates/2026-11-27-legacy-sprites-seal-cliff-cg.md)、[头目放大与招援](../../xiaojianghu-godot/docs/updates/2026-11-27-boss-size-summon.md)
- 规则：新增 R-画风-07（过场 CG、剧情插画尽量不出现文字，用户 11-27 要求），指纹已登记
- 留给接手的人：后山地图由桌面 Claude 主导（t1127-150709-ae94 在做：前景树、采集点、镜头；镜头推近和光影落叶等用户拍板）；证物桌用户定不做、火场救人未表态，两张 CG 都只入库未接线；北坡坐标都按 2040×1360 的新世界

### 2026-11-26 · 第二批过审美术入库（t…9340：十四位配角立绘、五张水墨头像、北坡整套画面；过场 CG 待定）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（桌面统筹）＋命令行 Claude（先官方接口，额度用完后改命令行登录额度）
- 状态：三项本地完成（未提交），已交付待验收；过场 CG 一项没做，等用户说明用哪批定稿
- 范围：十四位配角手绘立绘入库并标对话眼线（ui/dialog.gd、menu/model.gd、battle/screen.gd、menu/page_rep.gd 和各份素材登记、qihe-npc-data.json）；五张专属水墨头像换进 assets/ui/jianghu-v4/rail/（tools/make_rail_avatar.sh 那两行已停用）；北坡林地和采药路北口底图、洞内插画、野猪王地图与战斗精灵、山猪战斗图、六枚图标换掉占位（flow/side_north.gd、north_enc.gd、north_cave_ui.gd、battle/ 战斗图表、sc／nav／occ 场景数据、截图基准 scene-north）
- 更新记录：[第二批过审美术入库](../../xiaojianghu-godot/docs/updates/2026-11-26-art-import-batch2.md)
- 留给接手的人：过场 CG（flow/chapter.gd 的 SHOTS）没动；北坡还欠窝棚、被夹的狼、药田拱痕、兽印三态、战斗背景、「卸锋」特效；“管事”仍没有立绘；周婶、陈伯、阿七、算命先生在观／礼／易／关系页里还是旧图键；生锈铁兽夹图标入库了但游戏里没有这件物品；官方接口额度 12-01 才恢复

### 2026-11-26 · 协作中转站：codex 自动领活（测试和电脑操作）
- 工作区：xiaojianghu（tools_docs/review_hub/、docs/review-hub.md）
- 谁：Claude Code（桌面）
- 状态：本地完成（未提交），正式服务已重启生效
- 范围：新增 codex_runner.py（走 codex 常驻协议，按白名单放行电脑操作和沙箱外命令）；dispatch.py 的 codex 登记、领活进程、打回重做、分派规则；hub.py 自动起领活进程；flow_view.py 在线状态；新增 codex_jobs.py 和 MCP 工具 codex_run、codex_result（别的工具直接调 codex，共 41 个工具）
- 更新记录：[2026-11-26-review-hub-codex-runner.md](updates/2026-11-26-review-hub-codex-runner.md)
- 留给接手的人：派给 codex 的活会被自动叫起来做，会花它的额度；放行名单在“工具”登记里 codex 的 allow 字段；程序活不写验收人时默认由 codex 验收（登记里 verifies），明确写了验收人的照写的来

### 2026-11-26 · 协作中转站：换项目、跨项目总览、页面与交互打磨
- 工作区：xiaojianghu（tools_docs/review_hub/、docs/review-hub.md）
- 谁：Claude Code（桌面统筹）＋命令行 Claude（官方接口）
- 状态：本地完成（未提交）
- 范围：活和评审模块可以换到别的项目（move_task、move_module）；跨项目概况（/api/flow/all、all_projects_overview、my_tasks 的 everywhere）；五个页面统一版式、加共用样式表 hub.css，协作图、看板、链路页、项目页、窄屏和抽屉交互打磨。MCP 工具共 39 个
- 更新记录：[2026-11-26-review-hub-move-overview-polish.md](updates/2026-11-26-review-hub-move-overview-polish.md)
- 留给接手的人：各工具要重连 MCP 才有新工具；正式库只有一个项目，换项目入口和项目卡要登记第二个项目后才出现

### 2026-11-26 · 评审中转站改成多项目、去掉旧评审台页面
- 工作区：xiaojianghu（tools_docs/review_hub/、docs/review-hub.md、.claude/skills/review-desk/）
- 谁：Claude Code（桌面统筹）＋命令行 Claude（官方接口）
- 状态：本地完成（未提交）；正式服务已重启，现有数据已迁移（迁移前备份 review/hub/hub.db.bak-20261126-multiproject）
- 范围：新增项目登记（按目录归属，/projects 页），任务、评审、归属模块、规则摘录、文件读取都分项目，界面加项目切换；去掉 /review 旧评审台页面（review_hub/index.html 已删），把来龙去脉、模块意见、“我提的意见”并进工作台和评审抽屉；MCP 工具按所在目录认项目，新增 list_projects、register_project；站名改“协作中转站”。改了 hub.py、dispatch.py、flow_view.py、index_view.py、mcp_stdio.py、五个页面、nav.js／taskview.js／reviewview.js、两套自测，以及 docs/review-hub.md、docs/review-desk.md、review-desk skill、两个检查脚本的文件头说明
- 更新记录：[2026-11-26-review-hub-multi-project.md](updates/2026-11-26-review-hub-multi-project.md)
- 留给接手的人：各工具的 MCP 配置没动。重启后工作目录不在 /Users/wuxiuxiang/project/luotuozhuan 下面的工具（桌面应用、Gemini）要在 MCP 配置里加 REVIEW_HUB_PROJECT=luotuozhuan，否则工具调用会报“这个目录还没登记成项目”。tools_docs/review_desk/index.html（claude.ai 网页版源码）已停用、没删，等用户定

### 2026-11-25 · 评审中转站第二批程序活（Gemini 派，桌面 Claude 统筹、命令行 Claude 依次做）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（桌面统筹）＋命令行 Claude
- 状态：五件本地完成（未提交）；t…9340 等美术过审
- 范围：t…502c 落实用户三项拍板（守路战修为 +100、傍晚光影重做、头像按规定裁切）；t…28cb 第一批美术入库（主角与叶蘅精灵表、培养 Q 版、配角立绘）；t…2ec8 补缺音频与序章配乐接入；t…305a 后山北坡遇敌与野猪王（前三件交掉一件后再领）。会动 flow/chapter.gd、ui/dialog.gd、menu/kit.gd、battle/、音频与素材登记
- 更新记录：各件写在 xiaojianghu-godot/docs/updates/2026-11-25-*.md（完成后补链接）
  - t…502c 已交付待验收（本地，未提交）：[落实用户三项拍板：守路战修为 +100、傍晚的光重做、头像按规定裁切](../../xiaojianghu-godot/docs/updates/2026-11-25-user-decisions-dusk-xp-avatar.md)；新增 shaders/dusk.gdshader、tools/make_rail_avatar.sh、test/avatar_spec_test.gd，改了 flow/chapter.gd、world/lights.gd、core/boot.gd、menu/model.gd、kit.gd、page_rep.gd、ui/qihe_hud.gd、npc/gift_kit.gd，截图基准重出。三位女主还没有专属头像文件
  - t…28cb 已交付待验收（本地，未提交）：[第一批过审美术入库：萧白和叶蘅的地图与战斗精灵、培养 Q 版与心情头像、配角立绘](../../xiaojianghu-godot/docs/updates/2026-11-25-art-import-batch1.md)；34 个新素材入库、键不变只换文件，旧图留在原处；改了 ui/dialog.gd、menu/model.gd、battle/screen.gd、cultivation/cu_household.gd、cu_hub.gd、core/boot.gd 和 img／bounds／reg／art／globals／dlg／production-assets／asset_manifest 八份登记，新增截图工具 tests/art_snap.gd，“培养·主界面”截图基准重拍。叶蘅两张新表情已接通但剧本里还没有台词用到；周砚、陆衡旧表情暂时停用；16:50 后补：叶蘅 9 句台词加表情标记（story/ 六份剧本只加标记不改字，flow/chapter.gd、prologue.gd 补标记传递）；补画表情另派 Gemini（t…6007 等用户批准）
  - t…305a 已交付待验收（本地，未提交）：[后山北坡遇敌、野猪王头目战与石洞探索](../../xiaojianghu-godot/docs/updates/2026-11-25-north-slope-boar-king.md)；新增 flow/side_north.gd、north_enc.gd、north_cave_ui.gd、ui/beast_seal.gd、battle/boar.gd、sim.gd、test/north_slope_test.gd，改了 battle/rules.gd、battle.gd、stats.gd、ui/ui.gd、world/world.gd、flow/side.gd、side_hidden.gd、core/boot.gd；画面全是占位，等北坡正式美术。功法改名的同名比对还欠着
  - 古井处扫荡卡住已查清修好（本地，未提交）：[全人物扫荡在古井卡住：是扫荡工具的问题](../../xiaojianghu-godot/docs/updates/2026-11-25-aqi-call-well-stuck.md)；只改 scripts/tests/sweep_npc.gd、harness.gd 和 test/chapter1_flow_test.gd，游戏逻辑没动；修后整套自测 16 项全过
  - 傍晚按用户拍板调整（本地，未提交）：野猪王 4 级胜率压到约九成（battle/boar.gd）；狼战切回战斗曲、序章第三场改回日常档响度（core/audio.gd、bgm_qh_prologue_s3.mp3）；破势只留新破势声（battle/screen.gd）。写在 north-slope 和 audio-p0 两份更新记录末尾
  - t…fe51 已交付待验收（本地，未提交）：[江湖菜单 5 处质感精修](../../xiaojianghu-godot/docs/updates/2026-11-25-menu-polish.md)；大骨架没动，改了 menu/kit.gd（栏题、外框、按钮、进度条）、menu.gd（页脚加高、切页切人动效和声音）、page_party.gd（去重、立绘左右化开、获得状态空态收成一行）、page_skill.gd、page_sys.gd、page_rep.gd，新增 test/menu_polish_test.gd；9 张带菜单的截图基准重拍。声音没法实听要人听；“获得状态收成一行”与 11-10 旧意见相反，按这次派活说明做
    - 18:45 按用户拍板整改（本地，未提交）：d1“获得状态”改回固定高度的框（淡线小圆角，page_party.gd、test/menu_polish_test.gd），d2 画上只留名章现状已满足；重拍 menu-party 基准和四张改后图、两张拼图；顺带修 test/audio_cues_test.gd 收尾连报脚本错误。写在同一份更新记录末尾
    - 2026-11-26 落实拍板 d3（本地，未提交）：按“太吵，去掉页内点选那一声”去掉 `menu.gd` `click()` 页内点选木扣声，切人声统一收敛到 `_switch_fx()` 避免 Z/C 重复播；同步更新 `test/menu_polish_test.gd`（[更新记录](../../xiaojianghu-godot/docs/updates/2026-11-25-menu-polish.md)）
  - t…2ec8 已交付待验收（本地，未提交）：[接入 P0 补缺音频与序章六场配乐](../../xiaojianghu-godot/docs/updates/2026-11-25-audio-p0-prologue-bgm.md)；23 个音频入库（序章五首、危急、安顿、火场环境声、15 个战斗音效），响度全部达标；改了 core/audio.gd（序章分曲、危急与安顿、环境声通道）、flow/prologue.gd、battle/rules.gd、battle.gd、clash.gd、四份登记和 tools/export.py，新增 tools/audio_ingest.py、test/audio_cues_test.gd。没法实听：音色、循环、三个限幅压得多的文件要人听；狼战放第三场不放战斗曲待确认
    - 2026-11-26 落实拍板 d1（本地，未提交）：对 `amb_qh_fire_v1`、`bt_hit_sword_2`、`bt_hit_fist_2` 取消 12～23 dB 重度限幅，改用 `tools/audio_ingest.py` 纯线性峰值归一化（真峰值 ≤ -1.0 dBTP、不限幅）重制并重导，`--check` 全量 23 项通过（[更新记录](../../xiaojianghu-godot/docs/updates/2026-11-25-audio-p0-prologue-bgm.md)）
- 留给接手的人：四件串行跑，别同时改；t…9340 第二批美术入库等 Gemini 的美术活过审

### 2026-11-24 · 评审中转站交互重做：工作台首页、协作流向、待拍板、共用任务详情
- 工作区：xiaojianghu（tools_docs/review_hub/、docs/review-hub.md）
- 谁：Claude Code（桌面会话直接写）
- 状态：本地完成（未提交）
- 范围：首页改成工作台（等你处理、流向图、各工具一栏、每件活的四步进度条、最近动态）；评审台挪到 /review；任务详情做成各页共用（步骤条、等谁、前后关系、截图缩略图、文档查看）；新增“待拍板”（raise_decision／decide／decision_done）；MCP 共 32 个工具
- 更新记录：[评审中转站交互重做](updates/2026-11-24-review-hub-workbench.md)；开发文档 [review-hub.md](review-hub.md) 的“工作台与协作流程”一节
- 11-25 补：评审题也在工作台里答（新增 reviewview.js 评审题抽屉，工具代评标在选项旁；评审台 /review 留作查历史），本地完成（未提交），写在同一份更新记录末尾
- 留给接手的人：改了服务端代码要 `launchctl kickstart -k gui/$(id -u)/com.xiaojianghu.reviewhub`；页面和 taskview.js、reviewview.js 现读不用重启

### 2026-11-24 · 评审中转站派来的 5 件程序活（Gemini 派，桌面 Claude 统筹、命令行 Claude 依次做）
- 工作区：xiaojianghu-godot（game/scripts/flow、battle、cultivation、ui 及测试；各件见更新记录）
- 谁：Claude Code（桌面统筹）＋命令行 Claude
- 状态：五件本地完成（未提交）；t…28cb 等 Gemini 美术活
- 范围：t…4751 培养战斗图回退原型；t…24e9 第一章卡点 1/3/6；t…ac96 卡点 5 与 6 处守卫；t…c1f3 叶蘅与三女主立绘入库；t…697d 全套导入编译自测。t…28cb 等 Gemini 的美术活交付后再做
- 更新记录：各件写在 xiaojianghu-godot/docs/updates/2026-11-24-*.md（完成后补链接）
  - t…4751 已完成（本地，未提交）：[培养部分战斗接上归云战斗图](../../xiaojianghu-godot/docs/updates/2026-11-24-guiyun-hero-battle-art.md)
  - t…24e9 已完成（本地，未提交）：[第一章卡点 1／3／6：过夜直进次日、小耗子改支线、傍晚色罩](../../xiaojianghu-godot/docs/updates/2026-11-24-chapter1-chokepoints-136.md)；改了 flow/prologue.gd、chapter.gd、side_aqi.gd，新增 test/chapter1_flow_test.gd。傍晚色罩按给定值偏淡，要不要调浓待用户定
  - t…ac96 已完成（本地，未提交）：[第一章卡点 5：守路战胜利结算修为，及六处配套守卫](../../xiaojianghu-godot/docs/updates/2026-11-24-chapter1-chokepoint5-guards.md)；改了 flow/chapter.gd、side_hidden.gd、side_outsiders.gd、side_lamp.gd，测试加在 test/chapter1_flow_test.gd。入门心法只评估未落地；修为 50 是否合适、邻村差役要不要同样收紧待用户定
  - t…c1f3 已完成（本地，未提交）：[叶蘅和三位女主的全身手绘立绘进游戏](../../xiaojianghu-godot/docs/updates/2026-11-24-heroines-ye-portraits-ingame.md)；四张图入库、键不变只换文件，改了 ui/dialog.gd、battle/screen.gd、battle/clash.gd、menu/model.gd、kit.gd、page_party.gd、page_rep.gd、npc/gift_kit.gd 和六份登记，新增截图工具 tests/portrait_snap.gd。这四人的表情差分暂时停用（旧表情是旧画法半身像）；培养部分的书信头像和送礼对象还是旧图
  - t…697d 已完成（本地，未提交）：[主角改形象与第一章整改：全套导入、编译、自测跑通](../../xiaojianghu-godot/docs/updates/2026-11-24-verify-import-selftest.md)；导入、编译检查、ink 编译、单元测试 82 个、全套自测 16 项全过。只改了测试侧：scripts/tests/walkthrough.gd（过夜后不再多调一次次日开场）、scripts/tests/shots.gd（两张之间复位主角朝向；标题页不读本机存档）、tools/cast_schedule.py 一处列名、walkthrough-web-lines.txt 台词预期、30 张截图基准、cast-schedule.md 重新生成
- 留给接手的人：依次串行跑，别同时改 chapter.gd

### 2026-11-24 · 评审台换成本地评审中转站（8793：评审台、全部链路、派活、索引，网页＋HTTP＋MCP）
- 工作区：xiaojianghu（tools_docs/review_hub/、review/hub/、docs/design/review-hub-dispatch.md）；项目根 .mcp.json、.claude/launch.json
- 谁：Claude Code（栖河试玩二轮整改会话；服务和链路页派命令行 Claude，派活模块桌面会话直接写）
- 状态：本地完成（未提交）
- 范围：本地服务存评审数据；评审台页面沿用旧页面；全部链路页；派活模块（工具互相派活、验收标准、批准门槛）；索引页（归属模块、时间线等分类查看）；MCP 共 29 个工具；迁移 10 个未归档模块
- 更新记录：[2026-11-24-review-hub-local](updates/2026-11-24-review-hub-local.md)
- 留给接手的人：旧 claude.ai 评审台停写只留查历史；Gemini、codex 的 MCP 要用户在各自设置里加；服务已设开机自启（launchd com.xiaojianghu.reviewhub），改服务代码后要 kickstart 重启；Claude 绑定桌面 Claude，命令行只由桌面分配

### 2026-11-24 · 立绘提示词精简、结构评审路线收窄
- 工作区：两边（.claude/skills/portrait-review/SKILL.md；xiaojianghu-godot/docs/review/handdrawn-cast-test/hero_slim_v1）
- 谁：Claude Code（主角立绘重设计会话）
- 状态：本地完成，未提交；等用户看精简版的效果
- 范围：新出图模板 hero_slim_v1/gen.py（提示词 750～900 字）；portrait-review 改成只评用户挑中的定稿，草稿不跑
- 更新记录：[2026-11-24-hero-change-audit](../../xiaojianghu-godot/docs/updates/2026-11-24-hero-change-audit.md)
- 留给接手的人：出立绘草稿用精简模板，不要再把评审意见逐条写回提示词；portrait_review.py 本身没改

### 2026-11-24 · 主角新发型的其他动作和进谷之后的衣服（对比稿）
- 工作区：xiaojianghu-godot（只出对比稿，不动定稿和游戏内素材）
- 谁：Claude Code（主角立绘重设计会话）
- 状态：用户定了进谷后用归云水墨长衫，定稿存 handdrawn-cast-test/chapter1/final_hero/hero_guiyun.png（本地完成，未提交、未进游戏）
- 范围：xiaojianghu-godot/docs/review/handdrawn-cast-test/hero_poses_v3、hero_guiyun_v2、hero_guiyun_final
- 更新记录：[2026-11-24-hero-change-audit](../../xiaojianghu-godot/docs/updates/2026-11-24-hero-change-audit.md)
- 留给接手的人：归云谷练衣两份文档写法不一致（游戏里现有的是“归云水墨”白底云雾晕染；faction-styles.md 写竹青、米白、旧木棕），各出一张等用户挑

### 2026-11-24 · 主角发型对比：正的高马尾、略偏的高马尾
- 工作区：xiaojianghu-godot（只出对比稿，不动定稿和游戏内素材）
- 谁：Claude Code（主角立绘重设计会话）
- 状态：用户选了乙并确认替换；定稿 chapter1/final_hero/hero_opening.png 已换成新发型，旧图改名保留（本地完成，未提交）
- 范围：xiaojianghu-godot/docs/review/handdrawn-cast-test/hero_hair_v1、hero_final_v2
- 更新记录：[2026-11-24-hero-change-audit](../../xiaojianghu-godot/docs/updates/2026-11-24-hero-change-audit.md)
- 留给接手的人：主角发型 11-24 定为乙（略偏的高马尾，发带缠几圈不垂带子）；定稿已换；开篇那身的其他动作在 hero_poses_v3（对比稿），进谷后的衣服还没定

### 2026-11-24 · 主角改形象后的连带整改：排查、方案和第一轮整改
- 工作区：两边（xiaojianghu-godot 的 story、game/data、game/scripts、game/assets、tests/shots、_attic；xiaojianghu 的 bible、docs/design、tools_story/faction_attire.py）
- 谁：Claude Code（主角立绘重设计会话）＋命令行 Claude Code 两路排查
- 状态：第一轮本地完成，未提交、未发布：剧情台词和文档已改、主角三张定稿已入库、现代装分支已去掉、测试已跑（见更新记录）。没做：过场图 4 张、地图精灵、战斗图、培养 Q 版、三位女主和叶蘅入库（等表情）、规则修改（等用户批准）
- 范围：主角取消现代装、换新造型、改手绘全身像之后，剧情、台词、流程、文档和人物素材里哪些要改；给出整改方案供用户审批。审批前不改剧情和素材
- 更新记录：xiaojianghu-godot/docs/updates/2026-11-24-hero-change-audit.md
- 留给接手的人：自测“默认走法”台词对照不一致不是这次改的，是同日另一路（剧本文件头标 [neon]）润色了 25 份剧本而对照文件没更新；递水过场图仍是现代 T 恤；归云造型的一致性规则报 1 条待用户定

### 2026-11-24 · 叶蘅立绘改形象：丰满一些、装饰多一点、朴素但秀丽
- 工作区：xiaojianghu-godot（docs/review/handdrawn-cast-test/ye_v1，只出试验稿）
- 谁：Claude Code（主角立绘重设计会话）
- 状态：用户选定第五稿甲（挽袖子）；定稿已存 handdrawn-cast-test/chapter1/final_ye/ye_opening.png，人物登记已改身材；未进游戏、未提交
- 范围：用户说叶蘅现在的身材太瘦小，要丰满点，装饰稍微多一点，朴素但秀丽。按主角和三位女主定稿的同一套流程出全身手绘稿
- 更新记录：xiaojianghu-godot/docs/updates/2026-11-24-ye-redesign.md
- 留给接手的人：人物登记表里叶蘅写的是“清秀、轻巧、偏瘦，不再套用增丰满修改”，和这次用户的要求相反；定稿后要改登记表

### 2026-11-23 · 主角立绘按女主定稿的手绘流程重出
- 工作区：xiaojianghu-godot（docs/review/handdrawn-cast-test/hero_v1，只出试验稿）
- 谁：Claude Code（主角立绘重设计会话）
- 状态：本地完成（用户已定稿；没进游戏；未提交）
- 范围：用户要求回到主角立绘，按三位女主定稿的优化流程再走一遍。以用户定下的主角设计稿（hero-final-v17）为底，模板用 heroines_v11/gen.py，出全身手绘稿
- 更新记录：[2026-11-19-hero-face-drafts](../../xiaojianghu-godot/docs/updates/2026-11-19-hero-face-drafts.md)
- 留给接手的人：主角定稿在 handdrawn-cast-test/chapter1/final_hero/hero_opening.png（来自 hero_v1），开篇造型已写进 story-atlas.json 萧白的外貌字段；登记表衣装栏仍写“现代／乡村借衣”，序章换装节点、台词、cast-visuals.md、modern 系列素材登记都还没改（清单见 hero-redesign-v4/README.md）；绑腿和黑布鞋是这次新定的；右小臂偏粗没修；常态站立、戒备两个动作还没按新流程重出

### 2026-11-23 · 三位女主立绘第九到第十三稿：全身取景、头发收小、画法用原来那版、细节照原立绘
- 工作区：xiaojianghu-godot（docs/review/handdrawn-cast-test/heroines_v9，只出试验稿）
- 谁：Claude Code（主角立绘重设计会话）
- 状态：本地完成（三张用户已定稿，登记为第一章现行稿；没进游戏；未提交）
- 范围：用户看了岑霜、沈雁回、徐令仪现行稿后定三点整改：取景统一、沈雁回头发太大、手绘感要强但要清新（现在偏浓）。按 handpaint_v3 的模板写三人的设定重出，不动正式立绘
- 更新记录：[2026-11-23-heroines-v9](../../xiaojianghu-godot/docs/updates/2026-11-23-heroines-v9.md)
- 留给接手的人：三张定稿在 handdrawn-cast-test/chapter1/final_heroines（岑霜、徐令仪来自 heroines_v11，沈雁回来自 heroines_v13），chapter1/picks.json 已指向它们；沈雁回的皮束胸和铜哨已写进 xiaojianghu/docs/design/story-atlas.json 的外貌字段，但 tools_story/build_atlas.py 缺一个归档文件跑不起来（原有问题），cast-visuals.md 等派生文档没更新；其余 22 个角色还没按这套做法（模板 heroines_v11/gen.py）重出；都没裁切入库、没出表情

### 2026-11-23 · 村口老人立绘的脸：画风和别人不一路，局部重绘
- 工作区：xiaojianghu-godot（docs/review/handdrawn-cast-test/chapter1，只动试验稿）
- 谁：Claude Code（主角立绘重设计会话）
- 状态：本地完成（第二次重画的结果待用户定；未提交）
- 范围：用户指出第一章手绘稿里村口老人画风和其他人格格不入、AI 感强、看着渗人。用蒙版局部重绘（R-生图-05）只重画脸，改成和同批路人一样的手绘画法
- 更新记录：[2026-11-23-imgpatch](updates/2026-11-23-imgpatch.md)
- 留给接手的人：只动了 chapter1/raw/p_qh_elder_hd_20261027.png 的脸，改前的图在 chapter1/raw/premask/，第一次不采用的在 raw_facefix_try1/；同一处已试两次，再改先问用户；衣服偏绿、多出的布条、人偏壮都没处理（chapter1/README.md 末尾）

### 2026-11-23 · 局部调整改用蒙版局部重绘（R-生图-05）
- 工作区：两边（xiaojianghu/tools_common/imgpatch.py、docs/rules/rules.json、docs/art-pipeline.md；CLAUDE.md；.claude/skills/portrait-review/SKILL.md）
- 谁：Claude Code（主角立绘重设计会话，接手命令行那边的叶蘅发缝修复）
- 状态：本地完成（未提交）
- 范围：用户定“把这种调整方式记到文档里面，后面就不要整体生成了”。新增规则 R-生图-05 并登记指纹；新增通用工具 imgpatch.py（当前源 images/edits 带 mask，只换框内像素，记生成账本）；美术流程文档加一节；项目入口和立绘评审 skill 同步
- 更新记录：[2026-11-23-imgpatch](updates/2026-11-23-imgpatch.md)
- 留给接手的人：今后修图上的小毛病一律用 imgpatch.py，不整张重出；它改不了外轮廓；只在叶蘅发缝一处试过；flatrouter 订阅已失效（403），别再走它

### 2026-11-23 · 女角色立绘脸部同质化：调研武侠游戏做法，按例重出草稿
- 工作区：xiaojianghu-godot（docs/review/handdrawn-cast-test，只出草稿）
- 谁：Claude Code（女角色立绘脸部区分）
- 状态：五件本地完成（未提交）；t…28cb 等 Gemini 美术活
- 范围：用户指出女角色立绘脸部过于同质化。先调研几款武侠游戏怎么把女角色的脸区分开，再取其中几种做法重出一份草稿；身材、人设、手绘画法保持不变，只改脸的区分。不动正式立绘、精灵、剧情和代码
- 更新记录：完成时补
- 留给接手的人：和上一条“主角立绘整体重设计”里的 heroines_v5 是同一批人物，动这批图前先看本条；11-23 下午这条线做到 handpaint_v3（提示词模板第三版，叶蘅一张），桌面会话接手后用官方接口蒙版重绘修掉了叶蘅头顶的发缝（handpaint_v3/README.md 末尾）；flatrouter 订阅已失效，蒙版重绘改走 OpenAI 官方 images/edits（handpaint_v3/maskfix.py）

### 2026-11-19 · 立绘结构评审 skill（portrait-review）
- 工作区：两边（.claude/skills/portrait-review/、xiaojianghu/tools_common/portrait_review.py）
- 谁：Claude Code（主角立绘重设计）
- 状态：本地完成（未提交）
- 范围：新增 skill、清单和派发脚本：出图前评提示词有没有把每处细节写清，出图后把立绘切成整图加放大局部派给命令行 Claude Code，交回问题表、四肢清点、带子和结的实物检验。试跑了主角候选稿 v9 和殷红缨旧立绘
- 更新记录：[2026-11-19-portrait-review-skill](updates/2026-11-19-portrait-review-skill.md)
- 留给接手的人：今后立绘、表情差分给用户看之前先跑这个 skill；命令行的结论要主会话自己看图验收；“只有一条腿”的原图没找到，四肢清点没在真正缺腿的图上验证过；主角候选稿 v9 评出布结没有来路等问题，已在 v10 重出；11-20 用户指出评得太细（v16 修图把马尾和脸改坏），已收窄：只报结构问题，不报尺寸和头发神情，报出来的只修阻断项和用户点名的

### 2026-11-19 · 后山二稿（野猪王洞窟与北坡旧事）发评审台；评审台支持模块折叠评审
- 工作区：xiaojianghu-godot（规划文档）、xiaojianghu（tools_docs/review_desk/index.html、check_review_batch.py、docs/review-desk.md）
- 谁：Claude Code（遇敌地图方案，侧会话）
- 状态：本地完成；评审台页面已发布（artifact 版本 1795085084-ebca）；源码与文档未提交
- 范围：按用户第五十三轮意见派命令行 claude-fable-5-2 出二稿 `2026-11-19-north-encounter-plan/overall-plan-v2.md`（任务说明 brief-overall-plan-v2.txt）；回答先合进五个模块日志；第五十四轮五道题按新格式发出（卡顶总述＋整体结论＋分条折叠），剧情题按授权代评（条 5 不新增温行舟到村时间的事实，条 3 给罗绣娘、杜敬山添旧事，骸骨略写记特例）；页面加 summary／items 支持，自查脚本同步
- 更新记录：[2026-11-19-north-encounter-plan](../../xiaojianghu-godot/docs/updates/2026-11-19-north-encounter-plan.md)、[2026-11-19-review-desk-confirm](updates/2026-11-19-review-desk-confirm.md)
- 留给接手的人：罗绣娘、杜敬山的旧事还没写进人物登记；骸骨特例没写进规则；野猪王胜率没跑模拟；《折锋剑法》命名比对没做；用户评审通过后才派命令行实现

### 2026-11-19 · 主角立绘整体重设计：取消现代装，古装设计草稿
- 工作区：xiaojianghu-godot（docs/review/hero-face-drafts-v1～v3、hero-redesign-v4，只出草稿）
- 谁：Claude Code（主角立绘重设计）
- 状态：进行中（handdrawn-cast-test/heroines_v5：四位女主由 Claude 重新设计衣装和姿态；未提交）
- 范围：用户嫌主角立绘脸谱化。v1～v3 是挑脸和定位违和感的草稿（都未采用）；随后用户改定：取消现代装，主角开场就是古装，主角立绘整体重设计，地图形象和战斗精灵可重出，参考逸剑风云决、去 AI 感。v4 出了三个古装方向各两张，用户说受旧立绘影响；v5（hero-redesign-v5）不带参考图只出两张，偏厚涂；v6（hero-redesign-v6）按逸剑画法重写，偏赛璐璐动画；用户改定参考侠客风云传，v7（hero-redesign-v7）下载逍遥谷三人立绘当画风参考出两张，用户认可画法但嫌面谱化；v8（hero-redesign-v8）加个人特征再出两张，用户选 2 号并要求去掉现代物件和册子；v9（hero-redesign-v9）出透明底候选稿一张。用户指出布结奇怪，结构评审判“结没有来路”；v10（hero-redesign-v10）提示词按部位重写、先评提示词再出一张，布结有来路了，右眉高低、布巾一股偏宽、额发过眉、细碎纹理还没改对。用户指出 v10 画风和其他立绘不一样；v11（hero-redesign-v11）画风参考改用现有正式立绘（陆衡、阿七）重出一张，画法靠近了，视线和眉毛画反、布巾一股像两条等还没改对。11-20 用户要求重新设计服装；v12（hero-redesign-v12）按序章剧情出两个方向各一张：甲旧短褐加小包袱、乙半臂加围腰加汗巾。用户说刚穿越的人没有职业、不要带角色色彩，只设计有特色的平民装；v13（hero-redesign-v13）出两张：甲翻领圆领短袍、乙外衣只穿一只袖。用户说还是奇怪，要参考逸剑风云决和侠客风云传的服装；v14（hero-redesign-v14）按两作的共同做法出两张：甲大围巾、乙无袖短褂加臂带，都配宽腰封和缠腕。用户改定在 v12 那套上修改、去掉肩上挂的东西、加别的设计；v15（hero-redesign-v15）以 v12 两张为底稿各改一张：甲加宽腰封、赭红细带、缠腕，乙加衣缘贴边、赭红腰封、土黄细带。用户选定甲；v16（hero-redesign-v16）以它为底图修图一张，身体部分改对了，头部（马尾过细、脸变沉）不如 v15 甲。用户指出评审评得太细，v16 不采用，定 v15 甲不修直接用；hero-final-v17 以它为底图拉远镜头补出下半身，裁成 960×1280、眼线 222 的对话立绘本体候选，还没入库、没出表情。11-21 按用户要求先出动作差分两张（常态站立、戒备）放在 hero-final-v17/poses，还没裁切入库。11-22 用户嫌脸生硬、表情呆，两张按“脸要活”重出（常态叉腰带笑、戒备不服气），第一版存 poses/raw_v1。用户问为什么还有 AI 味，出一张对照试验放在 hero-final-v17/handdrawn-test（画法参考换回侠客风云传手绘图、参考图先抹掉细纹），手绘感强了但脸更偏漫画、和现有立绘不是一路，走不走待用户定。用户说好了点，要求开始部分角色都重试：handdrawn-cast-test 用同一份提示词把 25 个角色的立绘本体各重画一张（没含主角、表情、路人版），只是试验，没进游戏。用户指出应该用原本的提示词重出：第二轮派命令行找出各角色原始提示词、换成手绘画法（prompts_v2/、mapping.json），不喂现有立绘重出 25 张（raw_v2/、sheets_v2/）。用户再提三条（可入队女性身材更丰满并量化、统一全身像、路边 NPC 画得简单普通）：第三轮 build_v3.py 改提示词重出 25 张（raw_v3/、sheets_v3/），叶蘅没套身材标准待确认，R-画风-03 和 female-visual-v5 都还没改。之后又做了徐令仪换黑丝两方案（xulingyi_stockings/），以及按图鉴第五版设计稿和登记表重写四位女主、身材逐人量化（heroines_v4/，数值是试验值待确认）。没动任何正式立绘、精灵、剧情和代码
- 更新记录：[2026-11-19-hero-face-drafts](../../xiaojianghu-godot/docs/updates/2026-11-19-hero-face-drafts.md)
- 留给接手的人：方向定下来前别动主角立绘、表情、菜单人物底图和精灵；取消现代装牵涉序章换装节点（prologue.arrival.borrowed）、modern 系列素材登记、cast-visuals.md 萧白条目，清单见 hero-redesign-v4/README.md；hero-redesign-v7/ref、ref_download 里是侠客风云传的立绘，只作画风参考，不进游戏素材；用户要求每轮草稿最多两张、重设计不拿旧立绘当参考；v5 的厚涂画法和现有其他角色不是一路，11-19 用户定按现有立绘画风出，v7～v10 的侠客风云传画法不再用；“只取消形象、穿越剧情和短发不动”是我的理解，待用户确认

### 2026-11-19 · 评审规则：同一模块分条折叠、卡顶整体结论
- 工作区：xiaojianghu（docs/rules/rules.json R-评审-01、docs/review-desk.md、.claude/skills/review-desk/SKILL.md）
- 谁：Claude Code（栖河试玩二轮整改会话）
- 状态：本地完成（规则修订经用户 11-19 指示批准，指纹已登记；未提交）
- 范围：同一模块的分问、图、方案、整改收在一张卡里分条折叠；卡顶写总述和整体结论（整体可以／整体有大问题要返工／逐条看）加整体意见，答了整体不逐条重复
- 更新记录：无单独记录，原话和做法写在 [review-desk.md](review-desk.md)“同一模块折叠评审”
- 留给接手的人：评审台页面还没有卡顶整体结论和分条折叠，页面跟上之前按 review-desk.md 里的过渡写法出题

### 2026-11-19 · 评审台：回答改成确认后提交、可撤回
- 工作区：xiaojianghu（tools_docs/review_desk/index.html，已发布到评审台 artifact）
- 谁：Claude Code（遇敌地图方案，侧会话）
- 状态：已发布（artifact 版本 1795081180-bd8f）；源码未提交
- 范围：选项和意见只存本机草稿，点提交后确认才写入；已提交的可撤回；“整改满意”加确认
- 更新记录：[2026-11-19-review-desk-confirm](updates/2026-11-19-review-desk-confirm.md)
- 留给接手的人：撤回是删掉 answers 文档；整理脚本照旧按“有没有回答文档”判断

### 2026-11-19 · 方案：栖河北面后山采药路改成遇敌地图（山猪、野狼）；删 Q 版小狼图
- 工作区：xiaojianghu-godot
- 谁：Claude Code（遇敌地图方案，侧会话）
- 状态：本地完成（整体规划待用户评审；未提交）
- 范围：新增方案记录（11-19 用户改定暗雷、Boss 和剧情才用明雷；调研八方旅人、逸剑风云决后出二版，一版存档在同名目录 plan-v1-visible.md）；用户中途要求删 Q 版小狼地图图：s_wolf／s_wolf_bright 四张移入 `_attic/2026-11-19-q-wolf-sprite/`，去掉 production-assets、img、bounds、art 的 wolf 行、dlg／globals 路径表、packs、export_presets、asset_manifest 里的登记；prologue.gd 序章狼不再兜底 Q 版图。全套自测通过
- 更新记录：[2026-11-19-north-encounter-plan](../../xiaojianghu-godot/docs/updates/2026-11-19-north-encounter-plan.md)
- 留给接手的人：world.gd 的 update_roamers 没碰；globals.json、art.json 别的会话也有未提交改动，本次只做了字串级删除；同日用户要求地图重做（加大或分块）并做北坡石洞剧情（化用金蛇郎君处境），派命令行 claude-fable-5-2 出整体规划 `2026-11-19-north-encounter-plan/overall-plan.md`（任务说明 brief-overall-plan.txt），主会话验收改了四处；评审台第五十三轮五道题（剧情、玩法、美术、界面、数值）等用户评审，第五十二轮第 2、4 题已并入；用户评审通过后才派命令行实现（规划第四节 T1～T6）

### 2026-11-18 · 算命先生、货郎改成移动式一体 NPC（人连道具出行走、待机、待机动作）
- 工作区：xiaojianghu-godot（另在 xiaojianghu 补记生成台账）
- 谁：Claude Code（主会话）
- 状态：本地完成（未提交；等用户试玩）
- 范围：wan3.0-video 720P 出两人行走、待机、待机动作六条视频，后期成两张精灵表入库（`assets/production/characters/*_mobile_20261119.webp`），登记 img/bounds/reg/art.json；world.gd 新增 `update_roamers`，两人按设计稿路线在村心走动；删算命摊、货郎担节点和把算命先生钉朝右的站位规则；按用户“烂担子的人物直接删了”删断扁担支线（村中-货郎.ink、side_town.gd 等，删一条测试）；十次视频调用补记 `tools_common/gen-ledger.jsonl`
- 更新记录：[2026-11-17-playtest-round2](../../xiaojianghu-godot/docs/updates/2026-11-17-playtest-round2.md)（“补：改成移动式一体 NPC”一节；设计稿 design_mobile_npc.md）
- 留给接手的人：R-动作-01 补移动式一体 NPC 做法的修订稿待用户批准，批准前不改 rules.json；脚步尘土没加；只验证了村心白天

### 2026-11-18 · 技术对比：南村口做成 HD-2D（三维场景加像素人物）
- 工作区：都不改；只在试验目录 `luotuozhuan/godot-poc-hd2d/`（不接入游戏，不代表决定换路线）
- 谁：Claude Code（HD-2D 对比）
- 状态：本地完成（试验目录不在 git 里；未采用任何方案）
- 范围：新建试验工程，装第三方插件 Jeff Studio Scene 0.4.7.1（MIT，用户同意下载）；从 xiaojianghu-godot 复制南村口地图图和萧白、叶蘅待机像素图到试验工程，游戏文件未改；出七张截图和对照图 compare.png
- 更新记录：[2026-11-18-hd2d-compare](updates/2026-11-18-hd2d-compare.md)
- 留给接手的人：试验目录里的建筑、地表是插件自带素材，不是本作正式素材，不得当参考图或入库；导出、行走、网页帧率都没测；是否换路线或做折中待用户定

### 2026-11-17 · 试玩反馈第二轮：同行交互、队友随身、装备页、客栈酒钱、送药演出、摊位预览
- 工作区：xiaojianghu-godot
- 谁：Claude Code（主会话拆任务与验收；命令行 claude -p 三路并行执行；预览图主会话出）
- 状态：本地完成（全套自测通过，截图基准 scene-west、menu-equip 已重拍；未提交）
- 范围：world/world.gd、flow/chapter.gd、side.gd、side_aqi.gd、side_town.gd；menu/page_equip.gd、page_party.gd、page_bag.gd、menu.gd；npc/take.gd（新）、core.gd、rep.gd；story/风起-小耗子-二版.ink、村中-客栈酒钱.ink（新）；data/js/qihe-staging-data.json、data/runtime/globals.json；tests 下 sweep_npc.gd、menu_sweep.gd、stage_run.gd
- 更新记录：[2026-11-17-playtest-round2](../../xiaojianghu-godot/docs/updates/2026-11-17-playtest-round2.md)
- 留给接手的人：新台词没冷读；globals.json 站位表是手改的，勿重跑 dump_runtime.cjs；摊位只出了预览图，未进游戏；拿队友东西的门槛与扣分待用户确认

### 2026-11-17 · 试玩反馈：空气墙、学棍提前有招、集市二选一
- 工作区：xiaojianghu-godot
- 谁：Claude Code（主会话直接改）
- 状态：本地完成（全套自测通过，未提交）
- 范围：game/data/runtime/sc.json（清 23 处看不见的阻挡：西田埂、村心、避难处）与 nav.json；story/风起-日常活动-行踪版.ink（学棍先学会再对练；集市两件都能办，新句 C1-A-market-03）；flow/chapter.gd；menu/quest.gd
- 更新记录：[2026-11-17-playtest-airwall-lesson-market](../../xiaojianghu-godot/docs/updates/2026-11-17-playtest-airwall-lesson-market.md)
- 留给接手的人：新句没冷读；没进游戏实走

### 2026-11-17 · 登记 MiniMax、OpenAI 官方生图源并测知古 Q 版
- 工作区：xiaojianghu
- 谁：Claude Code（MiniMax key 测试）
- 状态：本地完成
- 范围：`tools_common/imgsources.json` 新增源 `minimax-image01`、`openai-sunburst-2.6`、`openai-flare-2.6`；同日用户定把 current 切到 `openai-sunburst-2.6`（记入 history，CLAUDE.md 同步）；经用户批准改 R-生图-01 正文为“当前源以 imgsources.json 的 current 为准”；密钥写入 `tools_por/.env` 的 `MINIMAX_API_KEY`、`OPENAI_API_KEY`。测试图只在会话临时目录，未入库。
- 更新记录：无（仅登记源与一次测试）
- 留给接手的人：imggen.py 未接 minimax 这个 kind；该源只出 JPEG、无透明背景，人物入库需抠图。

### 2026-11-13 · 试玩反馈三条：战斗指令样式与位置、交谈为空与闪屏、叶蘅瞬移
- 工作区：xiaojianghu-godot
- 谁：Claude Code（Fable 5.2 主会话拆任务与验收；命令行 claude -p 执行）
- 状态：已提交并推送（xiaojianghu-godot godot 分支，2026-11-17；含追加的第四项：交谈前和散场的黑场改成人物走位，world/world.gd 走位函数、world_draw.gd、tests/stage_run.gd）
- 范围：battle/panel.gd（指令菜单缩小、贴出手人、避让）；flow/chapter.gd、prologue.gd、world/world.gd（搭话先开口、已在跟前不黑场、叶蘅同路跟随与先走一步、主线大事散场黑场）；menu/quest.gd；新剧本 风起-搭话先开口.ink、风起-同路.ink，风起-次日药摊.ink 加一句；tests 下 battle_snap.gd、sweep_npc.gd（--talk-audit、--cast-audit、--cast-run）、walkthrough.gd；基准图 scene-west、battle-ye 和通关台词基准
- 更新记录：[2026-11-13-playtest-fixes](../../xiaojianghu-godot/docs/updates/2026-11-13-playtest-fixes.md)
- 留给接手的人：新台词没冷读；新检查没接进 selftest.py；四人队第二位的指令菜单偏远；其余见更新记录“没做的”

### 2026-11-12 · 审读清单留给用户定的几件按建议改，新台词补检查和冷读
- 工作区：xiaojianghu-godot、xiaojianghu
- 谁：Claude Code（Fable 5.2 主会话拆任务与验收；命令行 claude -p 执行）
- 状态：已完成（整套自测通过，已提交并推送）
- 范围：算命先生的喜好换成现有类别；定稿事实加年代条目；《袋底的木屑》戏眼卡按现行事实重定；文档里剩下的旧台词 id 和两处残余代码；昨天新写台词跑 story_lint 和冷读并修问题。对证不加“说出来”的选项、小耗子“铜板”不动（按建议保持现状）
- 更新记录：[2026-11-12 审读清单留给用户定的几件按建议改，新台词补检查和冷读](../../xiaojianghu-godot/docs/updates/2026-11-12-story-followups.md)
- 留给接手的人：用户原话“按照你的建议去改就行了”；没做的几项列在更新记录里

### 2026-11-11 · 开始部分剧情审读清单余项全部做完（派命令行 Claude Code 做，主会话验收）
- 工作区：xiaojianghu-godot、xiaojianghu
- 谁：Claude Code（Fable 5.2 主会话拆任务与验收；命令行 claude -p 执行九个任务）
- 状态：已完成（整套自测通过，已提交并推送；新台词没跑 story_lint 和冷读）
- 范围：审读清单“可改可不改”各条、“未核实” 8 条、《三方-对证》余项和后续问题；培养部分仍按“陈伯伤了腿”写的 12 处台词；清掉管事／乌魁／采办使三段播不到的闲话；界面文字缩小丢笔画（Paint.crisp）并更新 30 张截图基准；旧戏眼卡同步；R-子任务-03 登记；26 个没有入口的旧剧本数据归档；build_story.cjs 会删登记里的旧入口；默认走法台词基准更新
- 更新记录：[2026-11-11 开始部分剧情审读清单余项全部处理](../../xiaojianghu-godot/docs/updates/2026-11-11-story-review-rest.md)
- 留给接手的人：留给用户定的 6 件和没做的事项都列在更新记录里；剧本一律改 xiaojianghu-godot/story/ 里的 ink 再跑 build_story.cjs；代理 20:15 后不通，任务八的核查和更新记录是主会话自己做的

### 2026-11-11 · 开发文档：实质工作尽量交给命令行 Claude Code
- 工作区：xiaojianghu
- 谁：Claude Code（Fable 5.2 会话）
- 状态：已完成（已提交 git）
- 范围：docs/model-router.md 重写“优先用命令行 Claude Code”一节（分工表、验收要求、只读与可写两种写法），docs/ai-onboarding.md 同步一句
- 更新记录：[2026-11-11 实质工作尽量交给命令行 Claude Code](updates/2026-11-11-prefer-cli.md)
- 留给接手的人：用户原话“尽可能节省你自身的额度，去使用 cil，但是不能影响质量”；没写进规则登记表

### 2026-11-11 · 开始部分剧情按审读清单改 13 处
- 工作区：xiaojianghu-godot
- 谁：Claude Code（Fable 5.2 会话）
- 状态：已完成（整套自测全过，12 张截图看过，已提交 git、未推送）
- 范围：把要改的原版 ink 搬到 xiaojianghu-godot/story/ 再改（对证、随口一句、算命先生、后山回话一、找人交谈、商量去处），改小耗子二版和日常活动行踪版，chapter.gd 的送老人行踪与对证参数，定稿事实 F-0029
- 更新记录：[2026-11-11 开始部分剧情按审读清单改 13 处](../../xiaojianghu-godot/docs/updates/2026-11-11-story-fixes-13.md)
- 另：model-router.md、ai-onboarding.md 写入“要另外调模型时优先用命令行 Claude Code”（用户 11-11 定）；默认走法台词基准 docs/review/walkthrough-web-lines.txt 已更新
- 留给接手的人：这七本剧本此后改 xiaojianghu-godot/story/ 里的 ink 再跑 build_story.cjs，不要再改原版或直接改 json

### 2026-11-11 · 开始部分剧情用 Fable 5.2 重新审读（只读，不改剧本）
- 工作区：xiaojianghu-godot（读 xiaojianghu-legacy-prologue/story 与 xiaojianghu-godot/story）
- 谁：Claude Code（Fable 5.2 审读会话）
- 状态：已完成（只出问题清单，剧本没改）
- 范围：只读审读开始部分全部 ink 剧本，列出此前评审没发现的问题；不改剧本、数据和素材
- 结果：Fable 5.2 初筛 9 条成立、146 条存疑；复核后建议改 13 处（含《三方-对证》1 处），可改可不改约 20 处，未核实或待定 8 处
- 更新记录：[2026-11-11 开始部分剧情用 Fable 5.2 重新审读](../../xiaojianghu-godot/docs/updates/2026-11-11-story-review-fable52.md)
- 留给接手的人：哪些要改等用户定；初筛带的代码是原版 JS，动手前先在 Godot 版里再对一遍

### 2026-11-10 · Godot 版首次入 git、三个工作区提交推送、Windows 试玩包
- 工作区：两边（xiaojianghu-godot、xiaojianghu、xiaojianghu-legacy-prologue）
- 谁：Claude Code（队伍页背景会话）
- 状态：已提交；已推送（GitHub donglin999/-：godot、claude/desk-finish-20261031、codex/legacy-prologue-map）；Windows 包已上传 GitHub 发布版
- 范围：xiaojianghu-godot 新建 git 并加 .gitignore（不入 build、_attic、.godot、docs/review 图片）；export_presets.cfg 加 Windows 导出
- 更新记录：[2026-11-10 Godot 版入 git 与 Windows 包](../../xiaojianghu-godot/docs/updates/2026-11-10-git-and-windows.md)
- 留给接手的人：
  - Godot 版以后在 godot 分支提交；
  - 评审图片只在本机，不在仓库；
  - Windows 包没在真 Windows 上跑过，用户试玩后看反馈

### 2026-11-10 · 遗留收尾：底图局部重画、陈伯坐姿小人、Q 版动作差分、伏虎拳／横杆护身特效成品、敌人弱点正式值（用户授权按文档自评）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（队伍页背景会话）
- 状态：本地完成；未提交
- 范围：
  - 底图：村心、后山、西田埂、药棚、叶家、陈家（含前景层）；
  - 数据：sc.json 陈家可走格，nav/occ 重算；
  - 小人：s_npc_qh_chen_rest_story（覆盖原文件）；
  - 调试入口：battle.gd `--battle=skills`；
  - 评审素材：docs/review/r51-patch、r51-chen-rest、r51-q-actions、vfx-skill-concepts-batch2-v1；
  - 设计草案：docs/design/enemy-weakness.md
- 更新记录：[2026-11-10 遗留问题收尾](../../xiaojianghu-godot/docs/updates/2026-11-10-leftovers.md)
- 后续（同日）：
  - 用户说“你直接按照文档去自我评审，我后面直接去试玩测试就行”，第五十、五十一轮按文档自评定稿；
  - 动作差分（含朝左版）接进 6 场戏；两招特效烘焙进 fx_skills.json；敌人弱点改进 defs、globals、lesson、side_hidden、core（相克表在 stats.gd）
- 留给接手的人：
  - 用户接下来直接试玩，有意见在对话里提；
  - 殷红缨缺战斗形象，有组队战时要补；
  - 改了底图要先跑 godot --import 再截图

### 2026-11-10 · 队伍页 B 版第二版：照预览图对齐纸底与装裱；叶蘅行程说法
- 工作区：xiaojianghu-godot
- 谁：Claude Code（队伍页背景会话）
- 状态：本地完成；未提交
- 范围：menu.gd（整页旧册页纸 album、页眉页脚金边、头像列细线与竹石、返回键）、page_party（册页布局、装裱、题签、字色字号、获得状态）、kit（album_band／album_strip、实底朱印、淡墨横扫加深）、素材 qj-kit-v1/album_*（纸底生图，金边与锦边裁自预览图 B）；quest.gd、chapter.gd 行程说法
- 更新记录：[2026-11-10 队伍页 B 版第二版](../../xiaojianghu-godot/docs/updates/2026-11-10-party-b-v2.md)
- 留给接手的人：贴在评审台第五十轮第 1 题下等用户验收（第二版）；整页纸底七页一起变了，用户要是只想队伍页变，把 menu.gd 的 PAGE_BG 按页分开；截图基准已更新

### 2026-11-10 · 队伍页 B 版（册页题跋）与全页面扫查
- 工作区：xiaojianghu-godot
- 谁：Claude Code（队伍页背景会话）
- 状态：本地完成；未提交
- 范围：page_party（B 版布局）、kit（朱印题签、木签、锦纹带、修为条）、生图素材 qj-kit-v1（锦纹、远山、梅、竹）；新增 tests/menu_sweep.gd 并接进 selftest；设置页撤掉无效的“战斗界面”项；试玩审查 16 处（qihe_hud 导航与淡出、ui.gd 宋体微调加粗、world 气泡、sc.json 门口动词与站位、gift_kit、ring_ui、cu_story 立绘渐隐、cu_hub 锁定原因、page_skill／page_rep 字号与样式、page_sys 键位表、side／chapter 追踪说明）；截图基准已更新
- 更新记录：[2026-11-10 队伍页 B 版与全页面扫查](../../xiaojianghu-godot/docs/updates/2026-11-10-party-b.md)
- 留给接手的人：B 版和扫查整改贴在评审台第五十轮第 1 题下等用户验收；画在底图里的碎石、小溪等排进下一批局部重画；叶蘅“在队伍里却要去东埠找她”的剧情说法待理顺

### 2026-11-10 · 人物行踪表与第四十九轮界面整改、队伍页第四版
- 工作区：xiaojianghu-godot
- 谁：Claude Code（队伍页背景会话）
- 状态：本地完成；未提交
- 范围：新增 docs/cast-schedule.md（自动生成）、tools/cast_schedule.py、selftest 接入；flow/chapter.gd 站位规则（FIRST_NIGHT_ONLY、DAILY、_gathering）；story/风起-日常活动-行踪版.ink；tests/harness.gd、sweep_npc.gd 新检查；界面 19 项（qihe_hud、menu 各页、gift、profile、ring、cultivation）；kit 分隔线、竹简签、墨扫标题（生图素材 qj-kit-v1）；银两图标
- 更新记录：[2026-11-10 人物行踪表与界面整改](../../xiaojianghu-godot/docs/updates/2026-11-10-cast-schedule.md)
- 留给接手的人：改剧情、站位、出没条件后跑全套自测看“人物行踪表”；规矩已登记为 R-剧情-09（用户批准）。队伍页改版方向待用户在评审台第五十轮第 1 题选

### 2026-11-10 · 试玩审查第二轮整改（剩余摆放、站位、底图局部重画）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（队伍页背景会话）
- 状态：本地完成；未提交
- 范围：sc.json（村心老树、十处人物站位、旧木桶交互点、村心地名、接应院可走格）；东埠道具图集、接应院底图、客栈底图与前景层局部重画；cu_hub 灰项短签位置；队伍页第三版（kit 题签改卷轴、page_party 圆印式武学图标与固定布局）
- 更新记录：[2026-11-10 试玩审查第二轮整改](../../xiaojianghu-godot/docs/updates/2026-11-10-playtest-round2.md)
- 留给接手的人：界面 19 项在评审台第四十九轮第 1 题等用户定；陈家门框、叶家脸盆架等低优先级未动

### 2026-11-09 · 第四十八轮评审整改（队伍页名字与装备、界面 11 处、底图 7 处局部重画）
- 工作区：xiaojianghu-godot
- 谁：Claude Code（队伍页背景会话）
- 状态：本地完成；未提交
- 范围：page_party（名字改宋体、装备挪进人物栏）、qihe_hud（导航边距、追踪栏、时段、地名与提示条底色、交互时收起）、page_quest／page_rep／page_sys／menu 人物列、profile_ui 装备标注、cu_hub 灰项原因与技艺六图标；客栈、叶家、陈家底图和前景层，村心与后山道具图集，南村口底图；新工具 tools/patch_region.py
- 更新记录：[2026-11-09 第四十八轮评审整改](../../xiaojianghu-godot/docs/updates/2026-11-09-r48-fixes.md)
- 留给接手的人：第 8 处（山上三间客房同一张素材）按用户选择往后排；改室内底图要同步清前景层

### 2026-11-09 · 用户试玩七条整改与自动试玩检查
- 工作区：xiaojianghu-godot
- 谁：Claude Code（队伍页背景会话）
- 状态：本地完成；未提交
- 范围：墨印点标签、采集距离、叶家门、追踪框样式、村心酒缸与老树石凳、货郎位置与断扁担图与行记、小耗子的一课二版（story/风起-小耗子-二版.ink、side_aqi、窃印）；扫荡加“没反馈”“一人两处”检查；新增 test/aqi_lesson_test.gd
- 更新记录：[2026-11-09 试玩整改](../../xiaojianghu-godot/docs/updates/2026-11-09-playtest-fixes.md)
- 留给接手的人：小耗子剧本由主会话代评；断扁担新图、老树去石凳为生图修改，待用户看实机

### 2026-11-09 · 四款游戏参考知识库候选评审站
- 工作区：xiaojianghu（文档库）
- 谁：Codex（游戏参考知识库会话）
- 状态：本地完成，候选资料待用户评审；未提交、未推送、未线上发布
- 范围：review/game-reference-20261109/ 按当前 Godot 游戏板块组织的候选资料与评审网站；只读核对现行代码，不接入正式知识库，不改正式导航、游戏设定和实现
- 更新记录：[2026-11-09 游戏参考候选评审站](updates/2026-11-09-game-reference-review.md)
- 留给接手的人：用户要求先评审后入库，并结合现在的游戏板块筛选，禁止做全量百科；八方一、二代都收录并注明差异；外部事实、分析及项目采用状态分开记录

### 2026-11-09 · 队伍页背景跟人物走的试样、殷红缨立绘重画
- 工作区：xiaojianghu-godot（docs/review/menu-figure-trial-v1、yin-portrait-new-v1、yin-legs-fix-v1；game/assets/ui/jianghu-v4/portraits/bgtest/trA1～trB2 试样）
- 谁：Claude Code（菜单重设计会话）
- 状态：本地完成；未提交；11-09 用户选 A 分层；又按用户意见改成带人物意象的版本，八人各两张（叶蘅错用旧立绘，已换回现用立绘重出），第四十五轮用户点满意（未逐人选）；殷红缨新立绘和表情已验收；八张意象背景按推荐换进游戏；队伍页按第四十七轮 A 重排（立绘撑满、右栏武学与状态、身法归轻功），等用户验收
- 范围：殷红缨、裴知古按人物卡与立绘出背景，分层与整张两种做法各两张；殷红缨立绘整张重画四张；按 A 给萧白三套、叶蘅、苏芷、岑霜各出两张
- 更新记录：[2026-11-09 背景跟人物走的试样](../../xiaojianghu-godot/docs/updates/2026-11-09-figure-bg-trial.md)
- 留给接手的人：正式 figplate/、portraits/ 没动；殷红缨现行高清原图在 legacy 的 guiyun-inkcloud-cn-20261008/yin/p_gy_yinhongying_cn.png（别用 guiyun-inkcloud-20261008 的旧图）；选定后要重出五个表情

### 2026-11-08 · 接住评审台回答：背景板中档、八种命中成品、序章候选
- 工作区：xiaojianghu-godot（figplate/ 八张、portraits/yinhongying.webp、menu.gd；assets/fx/hits/、data/battle/fx_hits.json、battle/vfx.gd、view.gd、battle.gd 调试入口；docs/review/menu-figure-plate-v2～v4、vfx-hit-final-v1、prologue-staff-water-v1；_attic/2026-11-08-figplate-test、figplate-v3）
- 谁：Claude Code（菜单重设计会话）
- 状态：本地完成；未提交；背景板和命中特效等验收，持棍与递水 CG 等选
- 范围：第三十六、三十九、四十一轮的回答落实；第三十七、三十八轮缺具体选择，等用户补
- 更新记录：[2026-11-08 接住评审台回答](../../xiaojianghu-godot/docs/updates/2026-11-08-desk-r41-followup.md)
- 留给接手的人：命中特效第一批已验收，第二批（招式专属）还没做；持棍甲、递水 CG 甲已接进序章；背景板第四版只用菜单底图的颜色（`docs/review/menu-figure-plate-v4/`，新角色要加规格、tone.py 目标并跑 measure.py），等验收；第三十七、三十八轮配乐还缺具体选择


### 2026-11-08 · 培养部分剧情分支覆盖测试（设计＋开发）
- 工作区：xiaojianghu-godot（docs/branch-coverage.md、dev-conventions.md；game/test/branch_static_test.gd、branch_cases_test.gd、pre_hangao_finish_test.gd；game/scripts/cultivation/cu_coverage.gd、cultivation.gd；game/scripts/battle/rules.gd、stats.gd、turn.gd；game/data/cultivation/coverage_exempt.json；tools/selftest.py）
- 谁：Claude Code（菜单重设计会话）
- 状态：本地完成，已进全套自测；未提交、未发布
- 范围：五层分支覆盖测试设计并实现前四层；顺带把师承招式战斗效果改为照原版移植
- 更新记录：[2026-11-08 培养部分剧情分支覆盖测试](../../xiaojianghu-godot/docs/updates/2026-11-08-branch-coverage.md)
- 留给接手的人：新剧情不用写测试，自动纳入；有意走不到或可重来的登记进 coverage_exempt.json；开始部分×培养的组合维度目前只有“带不带秘籍”


### 2026-11-08 · 汉皋前能做的收尾（旧场下架、针路台词、内功与师承招式战斗效果）
- 工作区：xiaojianghu-godot（game/data/runtime/globals.json、data/cultivation/scripts.json、data/battle/defs.json；scripts/battle/stats.gd、rules.gd、battle.gd、auto.gd、turn.gd；scripts/cultivation/cu_pre_hangao.gd；test/pre_hangao_finish_test.gd；_attic/2026-11-08-gy_m09/）＋ xiaojianghu（设计稿 pre-hangao-timeline.md、qihe-mojiao-observer-sideline.md、cultivation-mentor-lines.md）
- 谁：Claude Code（菜单重设计会话）
- 状态：本地完成；未提交、未发布；数值待评审
- 范围：时间线第三节能做的几项＋内功主动招与特殊被动＋扬灰目眩；排查中发现师承招式在战斗里认不出类型和效果，一并接上
- 更新记录：[2026-11-08 汉皋前能做的收尾](../../xiaojianghu-godot/docs/updates/2026-11-08-pre-hangao-finish.md)
- 留给接手的人：新招专属特效等第三十九轮第一批画法定了再出；万壑归元诀二选一固定为加伤；薪火功三层说法不清没接；新增全程测试 `--walkthrough --fullrun`（战斗真打、培养点按钮推进到汉皋城门），三种选法都走通


### 2026-11-07 · 招式、内功图标换成新画风
- 工作区：xiaojianghu-godot（game/assets/ui/skill-icons-v5/ 新增 55 张；game/scripts/menu/kit.gd；docs/review/skill-icons-v5/）
- 谁：Claude Code（菜单重设计）
- 状态：本地完成；未提交、未发布
- 范围：旧菜单图集的招式、心法图标停用，换成逸剑式手绘新图标；修护路棍法笔记仍显示旧图
- 更新记录：[2026-11-07 招式、内功图标换成新画风](../../xiaojianghu-godot/docs/updates/2026-11-07-skill-icons-v5.md)
- 留给接手的人：新学得的招式、内功要按 skill-icons-v5 的提示词补图，否则显示墨迹字；R-画风-02 已扩到招式、内功图标


### 2026-11-06 · 江湖菜单七页按新预览图做进 Godot
- 工作区：xiaojianghu-godot（game/scripts/menu/ 的 menu.gd、kit.gd、page_party/skill/bag/equip/quest/sys.gd；不碰 model.gd；tests/shots/baseline/ 菜单 9 张基准重拍）
- 谁：Claude Code（菜单重设计）
- 状态：七页和存档弹窗本地完成，自测全过；未提交、未发布
- 范围：用户通过第四十轮第 2 题的七页预览图（含整改：行记、关系、设置无队员列，存档管理改弹窗），按 v3 预览图改菜单外壳和各页排版；自测除菜单截图外全过，菜单截图基准已重拍（行囊那张未重拍）
- 更新记录：[2026-11-06 江湖菜单按新预览图做进游戏](../../xiaojianghu-godot/docs/updates/2026-11-06-menu-redesign.md)
- 留给接手的人：关系页沿用原版式；培养模式设置页项目多，要滚动；左列已改切角印框＋6 张专属头像（game/assets/ui/jianghu-v4/rail/），新的可入队角色要补同规格头像；队伍页定稿为去框大立绘＋背景板（figplate/），加深版背景板与脚影／背光／虚化效果在 figplate-test/ 和 FIG_FX 开关下试样，待用户选；殷红缨立绘有未抠净的白块

### 2026-11-06 · 汉皋前时间线问题整改（秘籍参悟、过渡戏后挪、外出月份、遗产线索戏）
- 工作区：xiaojianghu-godot（数据 globals.json、scripts.json；menu/model.gd、page_bag.gd；cultivation/cu_balance.gd、cu_core.gd；flow/side_hidden.gd、side_lamp.gd）＋ xiaojianghu（设计稿 pre-hangao-timeline.md、bible 定稿事实）
- 谁：Claude Code（汉皋前时间线，子会话）
- 状态：本地完成；未提交；新功法数值与新剧情待评审
- 范围：用户 11-06 对时间线问题的答复：开始部分五本秘籍背包里满足条件可参悟；培养开头“两个月后”按日历后挪；整月外出第 16 月改第 13 月；补一场三件遗产的线索戏
- 更新记录：[2026-11-06-pre-hangao-fixes.md](../../xiaojianghu-godot/docs/updates/2026-11-06-pre-hangao-fixes.md)
- 留给接手的人：陆衡推荐信、阿七借名、第 6 月以后的安排按用户意思暂不动；page_bag.gd 已改完，菜单重设计会话可以动了；内功主动招与暴露类被动战斗里还没接

### 2026-11-06 · 江湖菜单重设计预览图（gpt-image-2.6）
- 工作区：xiaojianghu-godot（docs/review/menu-redesign-preview-v1/、v2/、v3/，只出预览图，不改游戏代码）
- 谁：Claude Code（生图源升级后续）
- 状态：用户选甲后七页（v3）已出，发评审台第四十轮第 2 题等验收；未提交
- 范围：第一版（插画式）用户说像广告，作废；对照逸剑风云决、大侠立志传、歧路旅人真实菜单截图出第二版甲乙丙，各含队伍页、设置页
- 更新记录：[2026-11-06 江湖菜单重设计预览图](../../xiaojianghu-godot/docs/updates/2026-11-06-menu-redesign-preview.md)
- 留给接手的人：用别家截图当参考图会被抄人物和数值，提示词要写死；评审台页面显示没验收（浏览器未登录）

### 2026-11-06 · 生图源升级到 gpt-image-2.6
- 工作区：xiaojianghu（tools_common/imgsources.json、imggen.py；规则 R-生图-01/02；CLAUDE.md、AGENTS.md、ai-onboarding、art-pipeline 等的模型说法）；测试图放在 xiaojianghu-legacy-prologue/art_sources/imagegen-302-26-test-20261106/
- 谁：Claude Code（生图源升级）
- 状态：本地完成，未提交
- 范围：登记 gpt-image-2.6-sunburst（当前源）和 gpt-image-2.6-flare，旧源保留；实测两档出图
- 更新记录：[2026-11-06 生图源升级到 gpt-image-2.6](updates/2026-11-06-imggen-2.6.md)
- 留给接手的人：Complexity 参数没接；带参考图编辑没单独实测；2.6 出图比 2.5 慢（196 秒／88 秒）

### 2026-11-05 · 现有特效分四批重做：第一批通用命中概念图
- 工作区：xiaojianghu-godot（docs/review/vfx-hit-concepts-batch1-v1/ 概念图与提示词；不改游戏代码）
- 谁：Claude Code（特效路线比对，子会话）
- 状态：本地完成；拳、剑、暗器、啄、毒概念图已并进评审台第三十九轮第 2 题，等用户选；未接进游戏；未提交 git
- 范围：用户要求“用 opus 或者 fable 去整改现有的所有技能特效”，且两个模型“用 cli 自带的，不要走 desktop 或者 302”；第一批＝拳、暗器、啄、毒、剑五种通用命中（音律没有角色用，不做）；文字模型写动作分析与提示词，出图仍用当前生图源；claude 命令行按用户指示重装过
- 留给接手的人：用户选完后，棍击烘焙进 Godot，其余按选定版做关键帧条成品；第二批（16 个招式）由 Fable 起草提示词、Opus 复核，一招一题
- 更新记录：[2026-11-05-vfx-route-compare.md](../../xiaojianghu-godot/docs/updates/2026-11-05-vfx-route-compare.md)（四轮一节）

### 2026-11-05 · 特效流程改为优化路线＋棍击命中概念图（等用户选）
- 工作区：xiaojianghu（rules.json R-特效-01 改写、新增 R-特效-03；docs/design/skill-vfx-pipeline.md 第 1、4～7 步）／xiaojianghu-godot（docs/review/vfx-staff-hit-concepts-v1/ 三版概念图）
- 谁：Claude Code（特效路线比对，子会话）
- 状态：规则已批准登记；棍击丙版成品与刀、咬概念图已发评审台第三十九轮第 2 题，等验收和选择；未接进游戏；未提交 git
- 范围：用户定“采用优化路线”并要求“设计要符合实际”；棍击按木杵砸中重设计，甲乙丙三版
- 更新记录：[2026-11-05-vfx-route-compare.md](../../xiaojianghu-godot/docs/updates/2026-11-05-vfx-route-compare.md)（二轮一节）
- 留给接手的人：棍击验收后烘焙精灵表接进 Godot（vfx.gd 的「棍」命中）；刀、咬按选定版做成品；其余按评审台附件“现有特效重做清单”逐批来，每批先过概念图

### 2026-11-05 · 特效路线比对：现有／pixelfx／优化 × 低中高三档（评审用，不接线）
- 工作区：xiaojianghu-godot（vfx.gd、clash.gd、battle.gd 各加一个只在命令行参数下生效的调试开关；新增评审目录 docs/review/vfx-route-compare-20261105/）
- 谁：Claude Code（特效路线比对，子会话）
- 状态：本地完成；评审页已发（私有 artifact https://claude.ai/artifact/LrzeaT9r1iBDkTEPDimFJB），待用户确认；未提交 git；未发布；未替换任何现有素材
- 范围：研究 patch-gg/pixelfx（代码只在 scratchpad）；低＝狼战木杵普通命中、中＝短锋相照、高＝明约合锋，各做现有／pixelfx／优化三版；优化路线 6 次生图（302ai，含 1 次重生）
- 更新记录：[2026-11-05-vfx-route-compare.md](../../xiaojianghu-godot/docs/updates/2026-11-05-vfx-route-compare.md)
- 留给接手的人：用户确认前不要把 pixelfx 版或优化版接进游戏；若采用优化流程，需按 R-文档-02 请用户批准后改 R-特效-01 与 skill-vfx-pipeline.md；调试开关 --fx-off／--fx-log／--auto 只供截图用

### 2026-11-05 · 汉皋前剧情时间线（梳理，只读）
- 工作区：xiaojianghu（只新增设计稿一份；剧本、代码未动）
- 谁：Claude Code（时间线梳理，子会话）
- 状态：本地完成；未提交 git；泳道图页面已发（私有 artifact https://claude.ai/artifact/ReY4Ggw5ft37eGKCjXwtyr）
- 范围：新增 docs/design/pre-hangao-timeline.md：开始部分半日表、培养第 1～5 月日历、独立事件线（三位前辈师承功法、三方代表、宋先生、蔺管事、小耗子、隐藏奇遇等）、矛盾与断档清单；另发泳道图页面
- 更新记录：[pre-hangao-timeline.md](design/pre-hangao-timeline.md)
- 留给接手的人：只列问题，没改；第三节 13 条矛盾与断档待用户拍板（重点：开始部分秘籍学不了、“两个月后”在一月月初、外出月份表仍是 16、陆衡推荐信无入口）

### 2026-11-05 · 舍弃子任务路由器（codex-router）
- 工作区：xiaojianghu（入口 CLAUDE.md、Godot 版 plan.md 各改一句）
- 谁：Claude Code（Godot 重做，子会话）
- 状态：本地完成；未提交 git
- 范围：R-子任务-02 废止（已登记批准）；codex-router.sh 与 .router-tasks/ 移到 _attic/2026-11-05-codex-router/；router-subtasks.md、router-api-for-agents.md 移到 docs/archive/ 并改链接；tools_por/.env 删掉失效的 ENTERPRISE_API_KEY
- 更新记录：[2026-11-05-drop-codex-router.md](updates/2026-11-05-drop-codex-router.md)
- 留给接手的人：不要再用 codex-router 派子任务；小任务主会话做或派 Claude 子代理（附 R-子任务-01 规则）

### 2026-11-05 · 剧情工具的 Opus 改走公司路由
- 工作区：xiaojianghu
- 谁：Claude Code（Godot 重做，子会话）
- 状态：本地完成；实测通过（公司路由、302 备用、演员法端到端）；未提交 git
- 范围：tools_story/minimax_logic_review.py（call 分通道、router_call）、minimax_actors.py／minimax_draft.py 注释；R-剧情-01（已登记批准）、story-writing.md 第七节、story-writing skill、新 docs/model-router.md、router-subtasks.md 加不通提示
- 更新记录：[2026-11-05-opus-company-router.md](updates/2026-11-05-opus-company-router.md)
- 留给接手的人：Token路由 要切在「zleap · Claude Code」，否则剧情工具报“公司路由没就绪”，可临时 --provider 302；codex-router.sh 的 ENTERPRISE_API_KEY 已失效（401），等新 Key

### 2026-11-05 · 开始部分与培养模式的 Esc 菜单统一
- 工作区：xiaojianghu-godot（设计稿 xiaojianghu/docs/design/cultivation-implementation.md 同步一句）
- 谁：Claude Code（Godot 重做，子会话）
- 状态：本地完成；全套自测 13/13 通过；未提交 git；未发布
- 范围：培养模式 Esc／齿轮改开江湖菜单设置页，原“养成设置”并入设置页（培养专有三项）；修培养模式菜单里返回首页后培养界面盖回来、bool() 收空值报错（12 处）；自测加 Esc 检查与两张截图
- 更新记录：[2026-11-05-esc-menu.md](../../xiaojianghu-godot/docs/updates/2026-11-05-esc-menu.md)
- 留给接手的人：两部分里同一功能的界面要用同一套；新加培养专有设置项放进 page_sys.gd 的 from_cultivation 分支

### 2026-11-05 · Godot 版全套自动测试（六项）＋ 查出的 4 个问题
- 工作区：xiaojianghu-godot
- 谁：Claude Code（Godot 重做，子会话）
- 状态：本地完成；全套自测 13/13 通过；未提交 git；未发布
- 范围：新增 tools/selftest.py、ink_sweep.cjs、shot_regress.py，game/scripts/tests/harness.gd、sweep_npc.gd、savecheck.gd，tests/saves、tests/shots；改 walkthrough.gd、gd_bg.sh（窗口改放 BetterDisplay 虚拟屏 QingheTest）、export.py（导出前先自测）、boot.gd；修 prologue.gd（借宿榻条件、旧存档缺字段）、chapter.gd（回叶家那步、药棚叶蘅“谈”）、game_state.gd（测试存档不改“最近一次”）
- 更新记录：[2026-11-05-selftest.md](../../xiaojianghu-godot/docs/updates/2026-11-05-selftest.md)
- 留给接手的人：改完跑 `python3 tools/selftest.py`；画面有意改动后用 `tools/shot_regress.py --update` 重拍基准；需要窗口的测试一律走 gd_bg.sh（虚拟屏），不要放实际屏幕

### 2026-11-05 · Godot 版装上 GdUnit4 自动测试
- 工作区：xiaojianghu-godot
- 谁：Claude Code（Godot 重做，子会话）
- 状态：本地完成；11 个测试全过；未提交 git；未发布
- 范围：game/addons/gdUnit4（6.2.3）、project.godot 启用、export_presets.cfg 排除插件和测试、tools/gd_test.sh、game/test/*_test.gd；同步 globals.json 里的旧副本 QiheNpc.data（还留着“托”和站岗不能交谈）
- 更新记录：[2026-11-05-gdunit4.md](../../xiaojianghu-godot/docs/updates/2026-11-05-gdunit4.md)
- 留给接手的人：新测试放 game/test/，用 tools/gd_test.sh 跑；同一文件里一个测试失败后，后面的测试不再跑

### 2026-11-03 · 线上载入卡死整改
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改）
- 状态：本地完成；测试预览 loadfix 已验证；未提交，main、qihe 未发布
- 范围：js/core.js 开场预载（排队、超时重试、立绘后台下、看门狗、进场地图优先）
- 更新记录：[2026-11-03-load-stall.md](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-03-load-stall.md)
- 留给接手的人：根子是到 Cloudflare 的线路慢，换国内托管要用户定

### 2026-11-03 · Godot 版一比一重做（新目录 xiaojianghu-godot）
- 工作区：新目录 xiaojianghu-godot（只读参照 xiaojianghu-legacy-prologue，不改原版）
- 谁：Claude Code（Godot 重做，子会话）
- 状态：本地完成（序章→开始部分→进入培养模式可完整游玩；Web 与 macOS 已导出并实测）；未提交 git；未发布
- 范围：新建 xiaojianghu-godot/（Godot 4.7 工程、素材打包脚本、docs/plan 与 docs/review）；不碰原版 js/、assets/、story/
- 更新记录：[2026-11-03-godot-remake.md](../../xiaojianghu-godot/docs/updates/2026-11-03-godot-remake.md)
- 续做（11-03 第二轮，本地完成，未提交、未发布）：已补存档管理（新建、重命名、回收站、载入）、培养八个面板对照（4.2–6.0）、系统楷体／宋体／魏碑；三方冲突特效已移植接线并截图对照（scripts/battle/fx_*.gd）；关系页带数据对照；重导 Web/macOS 并验证；测试改为后台批量（tools/gd_bg.sh、--shots）
- 续做（11-03 第三轮“完成还差的地方”，本地完成，未提交、未发布）：交锋辉光补上 1/4 分辨率离屏层＋8px 模糊；苹果宋体／楷体按字重从系统字体集合取（缓存在用户目录，不打包）；小数字号（12.5、13.5、14.5、18.5、20.5px 等）照原版大小显示；交锋连拍对照对齐（以第一句喊话为零点、连拍改后台编码），十帧招式一一对上；新增 `--checkall` 编译检查、`--clash-timeline` 节奏打印
- 续做（11-03 第四轮“量化比对”，本地完成，未提交、未发布）：两边全部重跑，记录在 xiaojianghu-godot/docs/review/quant-2026-11-03.md；剧情、剧本数据、交锋规则全一致，地图差不超过压缩底数；更正交锋节奏（Godot 快约 1.8%）与旧帧耗说法；修批量截图工具标题页暗角残留
- 续做（11-04 第五轮“修交锋节奏”，本地完成，未提交、未发布）：查明“快 1.8%”是 Godot 无头不限帧（约 144 帧）的测量偏差，原版浏览器 60 帧下每次等待也多等约 10ms，两边逻辑一致；`--clash-timeline` 改为按 60 帧测，结果落在原版自身波动内（17.76–17.81 秒对 17.76–17.91 秒）；游戏代码未改，120Hz 高刷待查
- 续做（11-04 试玩修卡关，本地完成，未提交、未发布）：用户试玩卡在“进村第一夜”周婶留饭一句后。原因是剧本外部函数传的参数比 Godot 接的函数多（go_scene 传场景和入口），Godot 的 callv 会静默不执行，整段戏留在后山演完，演完出不去；`xiaojianghu-godot/game/scripts/core/story_runtime.gd` 改为截掉多的参数，所有剧本外部函数一并受益。自动通关复跑：序章结束在药棚，298 句与原版逐句一致；用户那份存档已改到药棚门口（原档备份在会话临时目录）
- 续做（11-04 墨印“互”与“谈”人人都有，本地完成，未提交、未发布）：用户定今后只更新 Godot 版（规则 R-工作区-01 已改）；“托／回”改名“互”，接应院护院、差役补上“谈”和新台词（xiaojianghu-godot/story/），R-交互-01 与设计稿 npc-interaction-v2 第 2.2 节同步；插件只推荐未安装。决策记录：xiaojianghu-godot/docs/decisions/2026-11-04-interaction-hu-tan.md
- 留给接手的人：已知差异见更新记录“未完成”一节；原版 js/core.js 另有会话在修，本目录不依赖它；序章配乐用原版现有配乐

### 2026-11-02 · 删掉配音文件和登记
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改）
- 状态：已提交（`61fc805`，未推送）并发布（main、qihe，11-02）
- 范围：删 assets/audio/voices、battle-voices（269 个文件）；index.html 去掉两份登记脚本；素材表去掉 267 条配音
- 更新记录：[2026-11-02-voice-off.md](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-02-voice-off.md)
- 留给接手的人：播放代码留着；art_sources 里的生成原件没删；用户说配音以后再处理

### 2026-11-02 · 去掉起火时的救人二选一
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改）
- 状态：已提交（`61fc805`，未推送）并发布（main、qihe，11-02）
- 范围：风起-起火、三方-侧口对峙、风起-随口一句三份剧本；js/qihe-chapter.js、qihe-staging-data.js；旗标登记；三份测试
- 更新记录：[2026-11-02-remove-rescue-choice.md](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-02-remove-rescue-choice.md)
- 留给接手的人：R3-R10 台词改了，旧配音对不上，重开配音时要重录

### 2026-11-02 · 路由器接入说明（给其他 agent）
- 工作区：xiaojianghu
- 谁：Claude Code（骆驼传美术方法评估）
- 状态：本地完成（未提交）
- 范围：新增 `docs/archive/router-api-for-agents.md`；`docs/archive/router-subtasks.md` 加一句链接。实测 `/v1/models` 和三种请求格式（haiku 各一次，极少量计费）。
- 更新记录：本条内容少，没有另写，说明见 [router-api-for-agents](archive/router-api-for-agents.md)。
- 留给接手的人：Python SDK 写法未实测。

### 2026-11-02 · 暂时关掉所有配音
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（汉皋前培养补充，同一会话）
- 状态：已提交（`61fc805`，未推送）并发布（main、qihe，11-02）
- 范围：`js/voice.js`（总开关 ENABLED=false）、`js/battle-voice.js`、`tools_scene/qihe/verify_battle_voice.cjs`、`tests/qihe-clash-voice-browser.cjs`
- 更新记录：[2026-11-02-voice-off](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-02-voice-off.md)
- 留给接手的人：配音文件和登记都在，改回 true 即恢复；重新开时要查起火夜战收场少播一句的问题
### 2026-11-02 · 接应院缩小成小农舍；第一部分全量测试复查
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（汉皋前培养补充，同一会话）
- 状态：已提交（`61fc805`，未推送）并发布（main、qihe，11-02）；接应院仍待用户验收
- 范围：接应院底图和遮挡件、`js/qihe-expansion-data.js`（接应院碰撞、锚点）、`js/qihe-staging-data.js`（对证站位）、`js/qihe-treasure.js`（东埠铁箍箱挪到 1130,805，避开芦苇采集点）、`tests/qihe-finale-browser.cjs`（选项文字跟上 10-20 改写、等到达对话后再对证、点击容错）
- 更新记录：[2026-11-02-refuge-shrink](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-02-refuge-shrink.md)
- 留给接手的人：接应院战斗背景没重出；起火夜战收场岑霜那句配音测试只播出 4/5 句，没查清
### 2026-11-03 · 序章配乐按情景分场出候选
- 工作区：xiaojianghu-legacy-prologue（素材）；规划记在 xiaojianghu
- 谁：Claude Code（音频规划，子会话）
- 状态：本地完成（未提交、未发布）；评审台第三十八轮“序章配乐”已出题，等用户挑
- 范围：legacy `art_sources/audio-20261103-prologue/`：六场（后山相遇、递水、遇狼、进村收留、第一夜走动、入睡），每场 Suno v5 两首、MiniMax 作曲一首，共 18 首；试听页 https://claude.ai/artifact/NzY8AUxvVrVbMPAAZ1XFjm 最上面一节；没改游戏代码、没接线
- 更新记录：见 [audio-plan-20261102](design/audio-plan-20261102.md)“序章配乐按情景分场”一节
- 留给接手的人：试听拷贝已统一响度，原件没动；接线时改 `qiheSoundscape` 按地图和剧情分曲，并一起改 verify_audio 的“first-night silence”断言

### 2026-11-02 · 音乐、音效、配音重新规划（302 新入口：Suno、Gemini 语音、MiniMax 作曲和语音）
- 工作区：xiaojianghu（规划文档）；盘点的是 xiaojianghu-legacy-prologue 现状
- 谁：Claude Code（音频规划，子会话）
- 状态：本地完成（未提交、未发布）；试听题已发评审台，等用户挑
- 范围：新增 `docs/design/audio-plan-20261102.md`、`tools_audio/try302_audio.py`；按用户“都去尝试下”给村中白天出了试样（legacy `art_sources/audio-20261102/village-day/` 和 `ui-click/`，每家只用最好模型：配乐 3、环境声 2、吆喝 6、点击音效 9 类各 2 版），试听页 https://claude.ai/artifact/NzY8AUxvVrVbMPAAZ1XFjm ；用户随后说“现有版本挺好的，帮我补充没有的就行”，现用的都保留，补出 P0 缺口候选（legacy `art_sources/audio-20261102/p0/`：危急、安顿配乐各 3 首，火场环境声 2，战斗音效 15），并入同一试听页；没改游戏代码、没接线
- 更新记录：规划正文即记录，见 [audio-plan-20261102](design/audio-plan-20261102.md)
- 留给接手的人：四个新入口都做不了音效；ElevenLabs 直连密钥已失效，音效走 302 转接的 ElevenLabs；配乐 Suno 和 MiniMax 作曲要同题试样再定；302 上的 MiniMax 语音只有系统音色，现有角色音色能不能搬过去要先查；用户批准前不批量生成、不接线

### 2026-11-02 · 去掉西田晒谷竹席和谷堆
- 工作区：两边（代码在 xiaojianghu-legacy-prologue，设计稿注在 xiaojianghu）
- 谁：Claude Code（汉皋前培养补充，同一会话）
- 状态：已提交（`61fc805`，未推送）并发布（main、qihe，11-02）
- 范围：`js/qihe-town.js`、`story/01-开始/村中-景物.ink`（已重新登记批准）、`tools_scene/qihe/verify_town.cjs`、`shot_spots.cjs`、`docs/design/qihe-map-interactables.md`
- 更新记录：[2026-11-02-remove-grain-mat](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-02-remove-grain-mat.md)
- 留给接手的人：翻谷领炒米的小活随之删掉；竹席、谷堆素材文件留着
### 2026-11-02 · 栖河物资点去掉钥匙
- 工作区：两边（设计稿在 xiaojianghu，代码在 xiaojianghu-legacy-prologue）
- 谁：Claude Code（汉皋前培养补充，同一会话）
- 状态：已提交（`61fc805`，未推送）并发布（main、qihe，11-02）
- 范围：`js/qihe-treasure.js`、`story/01-开始/村中-宝箱.ink`、`tools_scene/qihe/verify_treasure.cjs`、`docs/design/qihe-treasure-points.md` 及其戏眼卡
- 更新记录：[2026-11-02-treasure-points](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-02-treasure-points.md)（文末“追加：去掉钥匙”）
- 留给接手的人：用户定了宝箱一律不用钥匙；以后别处加箱子也照此
- 追加：货币单位统一写“两”（10-23 定），物资点台词和 6 页仍写“统一显示文”的设计页已改；旧更新记录和归档不改；野外行囊界面（`js/qihe-resources.js`）也已改成两
### 2026-11-02 · 栖河地图补宝箱和隐藏物资点（参考八方旅人）
- 工作区：两边（设计稿在 xiaojianghu，代码和素材在 xiaojianghu-legacy-prologue）
- 谁：Claude Code（汉皋前培养补充，同一会话）
- 状态：已提交（`61fc805`，未推送）并发布（main、qihe，11-02）
- 范围：新增 `js/qihe-treasure.js`、`story/01-开始/村中-宝箱.ink`、`docs/design/qihe-treasure-points.md`、`assets/production/maps/town-props-20261102/`、`tools_scene/qihe/verify_treasure.cjs`；两只旧木桶改成淡蓝提示
- 更新记录：[2026-11-02-treasure-points](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-02-treasure-points.md)
- 留给接手的人：箱子素材状态是候选；只有北坡铁箍箱亲手按键开过，其余靠 verify_treasure
### 2026-11-02 · 序章重新排查（后山、遇狼、进村第一夜）
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（汉皋前培养补充，同一会话）
- 状态：已提交（`61fc805`，未推送）并发布（main、qihe，11-02）
- 范围：`js/prologue-backhill.js`、`js/prologue-arrival.js`、`story/_共用/externals.ink`，代批了 6 份序章和第一夜剧本
- 更新记录：[2026-11-02-prologue-audit](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-02-prologue-audit.md)
- 留给接手的人：递水 CG 和地图对不上，在评审台第三十六轮等用户定；第一夜跑腿和过夜改的台词没手动走过

### 2026-11-02 · 汉皋前培养排查：师承功法线与闲逛补充
- 工作区：xiaojianghu-legacy-prologue（代码、剧情）；xiaojianghu（设计文档、登记）
- 谁：Claude Code（汉皋前培养补充，子会话）
- 状态：已提交（`61fc805`，未推送）并发布（main、qihe，11-02）
- 范围：新增 `js/qh-mode-cultivation-mentors.js`、`tests/cultivation-mentors.test.cjs`、`docs/design/cultivation-mentor-lines.md`；改 `js/qh-mode-cultivation-library.js`（追加 9 门功法）、`-balance.js`、`-core.js`、`-growth.js`、`-household.js`、`-martial.js`、`-relations.js`、`-side.js`（注释）、`js/qh-mode-cultivation.js`、`index.html`、`tools_scene/qihe/verify_household.cjs`、回扣登记表、定稿事实；只动第 1～4 月的闲逛，固定剧情只在《出门的家伙》加一句回扣，没动 ink
- 更新记录：[2026-11-02-mentor-lines](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-02-mentor-lines.md)
- 留给接手的人：排查和缺口表在 `docs/design/cultivation-mentor-lines.md`；徐令仪、岑霜、沈雁回的立绘已采用、当面戏已开；评审台第三十五轮两题已收，学艺额度和丙级提前按现方案跑，九招用通用特效；用户批准后登记了 R-命名-01、R-画风-06；留到汉皋的三段草稿在 `art_sources/qihe-reps-q-20261102/held-scenes/`；302 主密钥 401，这次走的备用密钥；`guiyun-performance-browser` 里的 `hg_aftercare` 未查根因

### 2026-11-01 · 开发方法总结（给别的游戏参考）
- 工作区：xiaojianghu
- 谁：Claude Code（开发方法总结，子会话）
- 状态：本地完成（游戏仓库未提交）；脱敏副本已推送到 donglin999/gameArchitecture（main，541902d，私有）
- 范围：新增 `docs/dev-methods-summary.md`；改 R-剧情-01、新增 R-动作-01（用户批准）；重写 `docs/anim-pipeline.md`，白模管线归档到 `docs/archive/anim-pipeline-rig.md`（两个工作区）；更新相关引用；不碰场景重画的改动
- 更新记录：[2026-11-01-dev-methods-summary](updates/2026-11-01-dev-methods-summary.md)
- 留给接手的人：线上是脱敏改写过的副本，不和本地脚本同步；要调模型的脚本、`build_ink.cjs`、后期脚本在副本里没实际跑过

### 2026-11-01 · 开始部分场景重画（客栈甲接入起）
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改评审）
- 状态：已提交（`1a1feab`）并发布（main、qihe）；中央村落、接应院、叶家、后山采药路（撤掉草药丛后）、接应院战斗背景用户都已验收通过；后山相遇、药棚室内按排查表不改
- 范围：客栈甲接入（`rooms.json`、`assets/production/maps/m_qihe_inn_interior*_20261101.webp`、`js/qihe-rooms-data.js`、`js/qihe-town.js`、`js/qihe-staging-data.js`）、客栈战斗背景重出、南村口改名和菜牌挪位、东埠库棚和货物（`assets/production/maps/town-props-20261101/`）、3 份剧本改说法并代批。
- 更新记录：[2026-11-01-scene-audit](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-01-scene-audit.md)
- 留给接手的人：中央、接应院重跑用 `art_sources/qihe-scene-rebuild-20261101/adopt.py`；收尾批重跑顺序见更新记录；换房间图后要同步 `assets/production/maps/`，`build_rooms.py` 只写 `assets/`。发布前全量 68/80：11 个是老问题，`verify_expansion` 并发超时、单跑通过。

### 2026-11-01 · 全场站位与旧素材排查
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改评审）
- 状态：已提交（`1a1feab`）并发布（main、qihe）
- 范围：新增站位表 `js/qihe-staging-data.js`、`js/qihe-staging.js`，对话框立绘 `js/qihe-dialogue-portraits.js`，小人重画 `art_sources/npc-sprites-20261101/`；改 `js/scene.js`、`js/qihe-chapter.js`、`js/qihe-expansion.js`、`js/dialogue-stage.js`。
- 更新记录：[2026-11-01-staging](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-01-staging.md)
- 排查记录：[2026-11-01-scene-audit](../../xiaojianghu-legacy-prologue/docs/updates/2026-11-01-scene-audit.md)
- 留给接手的人：站位以站位表为准，不要回到按主角位置自动摆人。

### 2026-10-31 · 结局 3 正式 CG「以书酬功」
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改评审）
- 状态：已提交 `0cb6a84`（未推送），已发布到 main、qihe
- 范围：`art_sources/faces-redesign-20261030/adopted/cg/`、`assets/production/shared/cg_qh_lamp_blade_20261031.webp`、素材登记、`story/01-开始/支线-蔺管事-赏书.ink`（只加 CG 调用，台词未改，已按代评授权登记批准）、`js/qihe-fire-cinematic.js`。
- 更新记录：[2026-10-30-desk-finish](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-30-desk-finish.md)
- 留给接手的人：第三十二轮第 1 题新脸已通过；CG 正式版贴在同题等用户看。全量 80 个还有 11 个没过，和上一轮同一批。

### 2026-10-31 · 新脸定稿接入（宋甲＋蔺甲＋程甲）
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改评审）
- 状态：已提交 `0cb6a84`（未推送），已发布到 main、qihe
- 范围：`assets/production/portraits`、`characters` 的宋先生、程铎、蔺管事新素材，`js/production-assets.js`、`js/qihe-cast-art.js`，素材登记和镂空白名单。
- 更新记录：[2026-10-30-desk-finish](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-30-desk-finish.md)
- 留给接手的人：等第三十二轮第 1 题验收；结局 3 正式 CG 等构图确认。

### 2026-10-31 · 查清剩余测试失败，提交并发布栖河
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改评审）
- 状态：已提交（xiaojianghu-legacy-prologue `5821e84`；xiaojianghu 分支 `claude/desk-finish-20261031` 的 `d9fe0e9`，都没推送）；已发布（main、qihe 两个分支，10-31）
- 范围：补品阶与特效登记（`js/pei-companion-runtime.js`、`js/qh-mode-cultivation-martial.js`、`js/guiyun-combat-runtime.js`）；更新过时测试；按 R-发布-01 提交并发布（用户已许可）。
- 更新记录：[2026-10-30-desk-finish](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-30-desk-finish.md)
- 留给接手的人：全量还有 11 个没过，分类见更新记录；`verify_chapter_battle_art` 的素材缺失防护和 `qihe-journal-notices-browser` 没有结论。

### 2026-10-30 · 生成账本：生图和视频调用记账
- 工作区：两边
- 谁：Claude Code（骆驼传美术方法评估）
- 状态：本地完成（未提交、未发布）
- 范围：xiaojianghu：新增 `tools_common/genledger.py`，改 `tools_common/imggen.py`，加测试和文档。xiaojianghu-legacy-prologue：`art_sources` 下 3 份视频生成脚本接账本。没有调用计费接口。
- 更新记录：[2026-10-30-gen-ledger](updates/2026-10-30-gen-ledger.md)
- 留给接手的人：直接调 `flatimg.py` 和直接跑 `codex exec` 的路径没有入账；没用真实接口跑过；费用未换算。

### 2026-10-30 · 宋先生、蔺管事第三版；开始部分复查修两个真问题
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成（未提交、未发布）
- 范围：
  - `art_sources/faces-redesign-20261030/` 重出四张候选，评审台第三十一轮第 1 题换图。
  - 修红绳 CG 预算（答应过宋先生的存档进不了培养）：`js/qihe-fire-cinematic.js`。
  - 修行囊图标回归：`js/qihe-jianghu-ui.js`。
  - 新增 `verify_route_sweep.cjs`；修 `verify_stranger`、`verify_representatives`、`verify_jianghu_ui` 的过时断言。
- 更新记录：[2026-10-30-desk-finish](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-30-desk-finish.md)
- 留给接手的人：
  - 全量 80 个测试还有 24 个没过，分类见更新记录；其中 4 个可能是真问题，没查。
  - 候选未入库，等用户挑。

### 2026-10-30 · 评审台剩余事项收尾
- 工作区：两边
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成（未提交、未发布）
- 范围：
  - 失手台词补了阿炭、小禾，加了测试；小耗子保底由我代批。
  - 粮仓清掉。
  - 9 个没有立绘的人改用 8 张身份通用立绘，查看页和商店已换上。
  - 物品图标 62 件按逸剑风云决式重画，已接进游戏，R-画风-02 已改。
  - 客栈店家可花钱压偷窃风声；培养部分 5 件实物和三场回扣台词。
  - 宋先生、蔺管事新脸第二版（候选），发第三十一轮。
  - check_review_batch 改为归档模块里的题也跳过。
- 更新记录：[2026-10-30-desk-finish](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-30-desk-finish.md)
- 留给接手的人：
  - 三张脸等第三十一轮第 1 题选定后再后期、补表情、补小指、重画结局 3 的 CG。
  - 查看页通用立绘等用户验收。

### 2026-10-29 · 帮众挑衅新版（新人阿炭）
- 工作区：两边
- 谁：Claude Code（栖河整改评审，从主会话接手的分会话）
- 状态：本地完成（未提交、未发布）
- 范围：
  - xiaojianghu-legacy-prologue：
    - 剧本 `奇遇-帮众挑衅.ink` 整份重写，已代批。
    - 出图 `art_sources/atan-20261029/`，立绘、地图小人已登记采用。
    - 代码：`qihe-hidden`、`qihe-npc-data`、`qihe-gift`、`qihe-jianghu-data`、`qihe-characters`、`qihe-chapter`、`index.html`。
    - 验证：`verify_hidden` 已改，新增 `shot_atan.cjs`。
  - xiaojianghu：
    - 设定：`story-atlas` 加 a-tan，人物卡 `阿炭.md`，定稿事实 F-0071。
    - 剧本相关：戏眼卡、回扣登记表。
- 更新记录：[2026-10-29-atan](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-29-atan.md)
- 留给接手的人：
  - 阿炭的战斗动作表没做，现在用帮众的战斗图。
  - `qh_recruit_returned` 的回扣，等游历部分设计时再定。

### 2026-10-29 · 培养部分去汉皋前剧情：Opus 排查与整改
- 工作区：两边
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成（未提交、未发布）
- 范围：
  - 进城前 40 场＋来客 3 段＋闲逛 W02～W07 逐场交 302 Opus 初筛，复核后改约二十处台词。
  - 两个场名改了：二师叔试手、送到城门。
  - 源头：chapter-two-dialogue.json、pre-xiangyang.json、household.js、data.js。
  - 生成物：qh-pre-hangao-data、scripts、dialogue。
  - 工具：新增 dump_precity_scenes.cjs；minimax_logic_review.py 加了 --background、--glob 两个参数。
- 更新记录：[2026-10-29-precity-logic-review](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-29-precity-logic-review.md)
- 留给接手的人：
  - 低档存疑约 50 条没复核。
  - 护腕、木鸟、镜片等后果要等汉皋城内剧情重新设计。
  - 还没在浏览器里实机点过。

### 2026-10-29 · 剧情逻辑排查改法落实
- 工作区：两边
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成（未提交、未发布）
- 范围：
  - xiaojianghu-legacy-prologue：
    - 改了 21 份剧本，其中 17 份已批准、按授权重新登记批准；另有 7 份由我代审后新登记批准。
    - 代码改了 qihe-map-trial、qihe-town、qihe-hidden、qihe-gift、qihe-gift-ui 五个文件，同时更新了 index.html 的版本号和送礼测试。
  - xiaojianghu：
    - 定稿事实改了 F-0009、F-0026、F-0028，废止 F-0031。
    - 剧情写作规范加了第九节；规则登记表加了 R-剧情-08。
- 更新记录：[2026-10-29-story-logic-fixes](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-29-story-logic-fixes.md)
- 留给接手的人：
  - 阿炭（帮众挑衅新版）、三张脸重设计、关系页方案还没做。
  - verify_representatives 是旧失败，不是这次引入的。

### 2026-10-29 · 剧情题改由我代评
- 工作区：xiaojianghu
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成（评审台数据已写；剧本和代码还没改）
- 范围：
  - 评审台五道剧情题代评：第一夜、三方、风起、村中、隐藏奇遇。
  - 接住商店、跑步动画、蔺管事新脸、关系页四条回答。
  - review-desk skill 加了一节。
- 更新记录：[2026-10-29-story-review-delegated](updates/2026-10-29-story-review-delegated.md)
- 留给接手的人：
  - 各模块“等我做”里的改法都还没落实。
  - 其中改锁定事实 F-0009、F-0028，改已批准的《序章-进村第一夜》，都是按用户授权代批的。

### 2026-10-29 · 商店改回挂轴式界面
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成，评审台“商店界面”模块待用户验收；未提交、未发布
- 范围：`js/qihe-gift-ui.js`（shop 重写）、`js/qihe-gift-ui.css`（挂轴样式）、`index.html`（版本号）、`tools_scene/qihe/shot_shop.cjs`（新）
- 更新记录：[2026-10-29-shop-scroll](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-29-shop-scroll.md)
- 留给接手的人：照 10-09 确认的 docs/design/shop-ui-standard.md 做；店家、药商没立绘先放地图小人，等查看页那题定了再改

### 2026-10-29 · 评审台整理＋评审台管理 skill
- 工作区：xiaojianghu（脚本、skill、文档）；评审台 artifact
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成；评审台已更新（页面第 6 版、数据 64 条）；未提交
- 范围：新增 `tools_docs/review_desk_tidy.py`、`tools_docs/review_desk/index.html`（页面源码）、`.claude/skills/review-desk/SKILL.md`；改 `tools_docs/check_review_batch.py`、`docs/review-desk.md`、`docs/ai-onboarding.md`
- 更新记录：[2026-10-29-review-desk-tidy](updates/2026-10-29-review-desk-tidy.md)
- 留给接手的人：碰评审台先按 skill review-desk 跑 `review_desk_tidy.py --report`；欠用户的：新脸定后重画结局 3 CG、登记两份已通过剧本（商店界面已在下一条做完）

### 2026-10-29 · 开始部分全部剧本逻辑排查
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成（只排查，没改剧本和代码）
- 范围：`story/01-开始/` 除北坡石洞（停用）、帮众挑衅（待改版）外的 63 个剧本，302 Opus 初筛＋复核
- 更新记录：[2026-10-29-logic-review-all](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-29-logic-review-all.md)
- 留给接手的人：改法已发评审台（第二十七轮补充、第二十八轮三题），等用户定了再改剧本和代码；评审台页面改为模块卡内可作答；低档存疑约 80 条未复核

### 2026-10-28 · 剧情逻辑初筛交给 MiniMax（新工具）
- 工作区：xiaojianghu
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成；确认的问题已拟改法发评审台第二十七轮第 1～4 题（帮众挑衅归第二十六轮第 2 题），待用户审
- 范围：新增 `tools_story/minimax_logic_review.py`。每个剧本连同逐分支路线、钩子登记上下游、相关定稿事实、人物卡、调用代码、人工审读清单原文、`--rules` 原则文件一起送 MiniMax 挑逻辑问题，主会话只复核；对 10-26 后改过的 64 个剧本跑了两轮
- 更新记录：[2026-10-28 隐藏奇遇](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-28-hidden.md)
- 留给接手的人：这是初筛，误报不少（多半是缺上下文）；主线按播放先后的前后场还没有导出，暂时靠文件头时点和定稿事实来接

### 2026-10-28 · 隐藏奇遇改为“化用不联动”：石洞先关，帮众挑衅改版待审
- 工作区：两边
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成（石洞关闭、评审题已发）；帮众挑衅新版与原则入规范等用户评审
- 范围：`js/qihe-hidden.js`（`CAVE_ON=false`）、`index.html`（hid4）、`tools_scene/qihe/verify_hidden.cjs`、设计稿第 10 节、剧情钩子登记备注；评审台第二十五轮第 2 题回答、第二十六轮第 1、2 题
- 更新记录：[2026-10-28 隐藏奇遇](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-28-hidden.md)
- 留给接手的人：石洞台词与素材都保留，别删；帮众挑衅旧版仍在游戏里，新版认了再换；全村平安符不改

### 2026-10-28 · 老更夫改写：暗合《连城诀》狄云，功法改《南窗心法》
- 工作区：两边
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成（剧本未经审批；未提交、未上线）
- 范围：设计稿 [qihe-hidden-rewards.md](design/qihe-hidden-rewards.md) 第 9 节；评审台第二十五轮第 1 题（甲 连城诀狄云／乙 射雕郭靖／丙 楚留香）
- 更新记录：[2026-10-28-hidden.md](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-28-hidden.md)
- 留给接手的人：用户第二十五轮第 1 题选甲；第二、三回已重写（梆子刀痕、屋脊人影），物品换成 `qh_nanchuang_xf`；《南窗心法》数值是提案，要平衡后登 catalog.json

### 2026-10-28 · 落实评审台第二十三轮第 3、4、5、8 题的通过
- 工作区：两边
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成；未发布、未提交
- 范围：story/01-开始/三方-对证.ink（散场三句回扣）、支线-蔺管事-灯四.ink（转述）、人物-算命先生.ink（铜板）、approved.json 登记 6 份；js/qihe-representatives.js；xiaojianghu：bible/人物 六张卡、qihe-mojiao-observer-sideline.md 第十二节、faction-reputation.md
- 更新记录：[2026-10-28-review23](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-28-review23.md)
- 留给接手的人：“他追上来”短版要等邻村有渡口再接

### 2026-10-28 · 隐藏奇遇 H1 北坡石洞、H2 老更夫、H3 帮众挑衅、H7 全村平安符接进游戏
- 工作区：两边（代码、剧本、素材在 xiaojianghu-legacy-prologue；设计稿第 8 节、回扣登记表在 xiaojianghu）
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成，剧本四份与新图两张待用户评审；未发布、未提交
- 范围：js/qihe-hidden.js（新）、story/01-开始/奇遇-*.ink（新四份）、js/story-data/qh_hid_*.js（生成）、js/qihe-fire-cinematic.js、js/qihe-acc-fx.js、index.html、art_sources/qihe-hidden-cave-20261028/（新）、assets/production/shared/cg_qh_north_cave_20261028.webp、assets/production/maps/hidden-cave-20261028/、素材三处登记、tools_scene/qihe/verify_hidden.cjs（新）；xiaojianghu：qihe-hidden-rewards.md 第 8 节、registry/story-hooks.json、bible/人物/村口老人.md
- 更新记录：[2026-10-28-hidden](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-28-hidden.md)
- 留给接手的人：《守更吐纳》已被《南窗心法》替换（见上一条）；叶蘅事后两句、行记线索、回访点、图标没做

### 2026-10-28 · 功能类佩饰、行诊药囊与走镖手札接上效果；改动清单条目移出格式样例
- 工作区：两边（代码在 xiaojianghu-legacy-prologue；xiaojianghu 只改本页）
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成；未发布、未提交
- 范围：js/qihe-acc-fx.js（新）、js/qihe-steal-data.js、js/qihe-npc-items.js、js/battle.js、js/bui.js、js/menu.js、js/shared-insight-pool.js、js/qihe-town.js、js/bfx.js、js/qihe-characters.js、index.html、tests/qihe-acc-fx.test.cjs（新）；本页之前有 6 条误写在“条目格式”样例代码块里，已移到条目区
- 更新记录：[2026-10-28-acc-fx](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-28-acc-fx.md)
- 留给接手的人：《寒魄符》参悟在开始部分没有入口；10-28 补：实战验证、行诊药囊（医具兵器）已做

### 2026-10-27 · 补做漏掉的模块卡意见（送礼不限次数、蔺管事重设计）＋叶蘅跑步上评审台
- 工作区：两边
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成，待用户评审（评审台第二十四轮第 4、6 题）；未发布、未提交
- 范围：js/qihe-gift.js、js/qihe-gift-ui.js、js/qihe-npc-core.js、index.html、tests/qihe-gift-no-slot-limit.test.cjs（新）、art_sources/qihe-lin-redesign-20261027/（新）；xiaojianghu：rules.json（R-画风-05）、art-pipeline.md、review-desk.md、tools_docs/check_review_batch.py、npc-gifts-and-inventory.md、npc-interaction-v2.md
- 更新记录：[2026-10-27-rectify-missed-notes](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-27-rectify-missed-notes.md)
- 留给接手的人：蔺管事新脸定了再改人物卡长相、补表情与地图小人、重画结局 3 CG

### 2026-10-28 · 叶蘅重设计地图形象＋叶蘅、主角的 Wan 走路／站立／闲置小动作
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code（叶蘅动作）
- 状态：本地完成，待用户看；未提交、未发布
- 范围：art_sources/ye-motion-video-20261028/、7 张新动作素材与登记（10-27 补叶蘅跑步 s_qh_ye_run_20261028）、js/core.js（ART.fidget）、js/scene.js（站久了播小动作）、js/qihe-ye-motion-art.js（新）、index.html
- 更新记录：[2026-10-28-ye-motion](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-28-ye-motion.md)
- 留给接手的人：其他人物要加闲置小动作，照 js/qihe-ye-motion-art.js 写 ART.fidget 即可

### 2026-10-27 · 第二轮评审意见整改（偷窃、商店、图标、粮仓、查看页、CG、隐藏奇遇）
- 工作区：两边
- 谁：Claude Code（栖河整改评审，接手会话）
- 状态：已并入下一条“评审台第二轮整改”（用户同时开了两个会话做同一批，由那条继续）；本会话写的商店交易面板被沿用，其余重复素材已由那条撤掉
- 范围：同下一条
- 更新记录：[2026-10-27-rectify-round2](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-27-rectify-round2.md)
- 留给接手的人：无，以下一条为准

### 2026-10-27 · 评审台第二轮整改
- 工作区：两边（实现在 xiaojianghu-legacy-prologue；偷窃、赠礼、交互、隐藏奇遇设计稿在 xiaojianghu）
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成，待用户评审（评审台第二十四轮 5 题）；未发布、未提交
- 范围：偷窃 5% 下限与戒心、武侠部件；删 19 件无用任务物品；商店交易面板（沿用另一会话所写）；像素版图标；粮仓预览；查看页紧凑版式；结局 3 CG 正式图；隐藏奇遇设计第 7 节
- 更新记录：[2026-10-27-rectify-round2](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-27-rectify-round2.md)
- 留给接手的人：用户同时开过两个会话做同一批整改，已停；js/scene.js 的“站久了的小动作”有一行被注释吞掉，属叶蘅动作视频那条线

### 2026-10-27 · 按模块整改：其余十个模块
- 工作区：两边（实现在 xiaojianghu-legacy-prologue；设计稿、检查脚本在 xiaojianghu）
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成，待用户评审（评审台第二十三轮 8 题）；未发布、未提交
- 范围：能偷谁与好感底线、吉兆删除、关系页纸签与头顶小签、查看页无立绘方案与门派一栏、采集物手绘图标、9 张交互地点战斗背景、货币“两”与物品改名、宋先生偷窃 1%、结局 3 CG 草图、新人物收礼台词（新剧本）、门人拒绝台词（新剧本）
- 更新记录：[2026-10-27-rectify-all-modules](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-27-rectify-all-modules.md)
- 留给接手的人：查看页两方案开关 QIHE_NPC_DATA.INSPECT_STYLE，用户选定后删另一种；补充剧本《人物-收礼与易物-补》与《人物-门派不睦》未批准

### 2026-10-27 · 按模块整改：偷窃小游戏、新素材融入场景
- 工作区：两边（实现在 xiaojianghu-legacy-prologue；偷窃设计稿、评审流程文档、检查脚本在 xiaojianghu）
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成，待用户评审；未发布、未提交
- 范围：js/qihe-steal*.js、qihe-steal-ui.css、js/qihe-town.js、8 件道具压色版与素材登记、tools_scene/qihe/shot_steal.cjs、shot_spots.cjs、npc-steal.md、review-desk.md、check_review_batch.py
- 更新记录：[2026-10-27-rectify-steal-props](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-27-rectify-steal-props.md)
- 留给接手的人：其余 9 个模块未动；宋先生成功率实机 9%、设计稿 1%，待查

### 2026-10-27 · 评审前自查流程与本轮评审合并
- 工作区：xiaojianghu
- 谁：Claude Code（栖河整改评审）
- 状态：本地完成；未提交
- 范围：新规则 R-评审-01、docs/review-desk.md、tools_docs/check_review_batch.py、导入引导与 CLAUDE.md 入口；评审台写入 12 个合并模块
- 更新记录：[2026-10-27-review-selfcheck](updates/2026-10-27-review-selfcheck.md)
- 留给接手的人：发评审前必须跑 check_review_batch.py；各模块整改未开始

### 2026-10-27 · 试玩反馈整改：Esc、旧精灵、站位、查看页立绘、物品体系与易物买卖分开、偷窃小游戏与保底、素材、多路自我评审
- 工作区：xiaojianghu-legacy-prologue（代码、素材）；xiaojianghu（设计稿）
- 谁：Claude Code（整改清单接手会话）＋会话内子代理 A～F
- 状态：本地完成，待用户评审（评审台第十九轮补 4 题、第二十一轮试玩整改 10 题、第二十二轮拍板 14 题）；未发布、未提交
- 范围：用户 2026-10-27 试玩反馈 10 条（墨印菜单 Esc、老人门口、查看页无立绘、圆簸箕、船家站位、粮仓太抽象、客栈旧精灵、以物易物与买卖分开并重设计 NPC 随身物品、偷窃小游戏简陋卡住要保底、多 agent 自我评审）
- 文件分工：子代理 A 偷窃小游戏（`js/qihe-steal-ui.js/.css`、`js/qihe-steal.js`）；B 物品体系（设计稿 `npc-gifts-and-inventory.md`、`js/qihe-npc-data.js`、`js/qihe-gift*.js`、`js/qihe-steal-data.js` 的物品难度）；C 查看页立绘（`js/qihe-npc-ui.js/.css`、新立绘素材）；D 素材（`art_sources/`、`assets/production/maps/`、三处登记）；E、F 只读评审；主会话其余文件（`js/qihe-aqi.js`、`js/qihe-town.js`、`js/qihe-lamp-watcher.js`、`js/qihe-chapter.js`、`index.html`、`story/`）
- 更新记录：[2026-10-27-dev](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-27-dev.md) 第四节；复查报告在 `docs/updates/evidence/2026-10-27-dev/review-visual/`、`review-flow/`

### 2026-10-27 · 开发：蔺管事支线、偷窃与小耗子、地图可交互物上图、门派关系页
- 工作区：xiaojianghu-legacy-prologue（运行代码、地图）；xiaojianghu（设计稿注记）
- 谁：Claude Code（整改清单接手会话）
- 状态：本地完成，待用户统一评审（评审台第十九轮剧情 8 份、第二十轮系统与界面 24 条）；已发布（用户「上线吧，我边玩边评审」）：main https://25a0e522.luotuo-36x.pages.dev 、qihe https://qihe.luotuo-36x.pages.dev ，curl 核对一致；未提交
- 范围：用户 2026-10-27：「完成所有的开发先吧，把遇到的问题先 mark，然后完成之后我再统一评审」。新 `js/qihe-lamp-watcher.js`、`js/qihe-town.js`、`js/qihe-aqi.js`、`js/qihe-steal*.js`、`js/qihe-jianghu-data.js`、`js/qihe-jianghu-rep*.js`；改 `js/qihe-chapter.js`、`js/qihe-representatives.js`、`js/qihe-npc-core.js`、`js/qihe-npc-data.js`、`js/qihe-gift.js`、`js/qihe-journal.js`、`js/qihe-jianghu-ui.js`、`js/qihe-resources.js`、`index.html`；新剧本 8 份（未批）；新道具七件 `assets/production/maps/town-props-20261027/`（三处登记，候选待评审）；新测试 `verify_lamp`、`verify_town`、`verify_aqi`、`verify_steal_real` 与偷窃、关系表驱动测试
- 更新记录：[2026-10-27-dev](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-27-dev.md)
- 留给接手的人：本条分三路同时改，文件分工——偷窃子任务（路由器 steal-20261027）：新 `js/qihe-steal*.js`，可改 `js/qihe-npc-core.js`、`js/qihe-npc-ui.js`、`js/qihe-npc-data.js`、`index.html`；关系页子任务（路由器 faction-20261027）：新 `js/qihe-jianghu-rep*.js`、`js/qihe-jianghu-data.js`，可改 `js/qihe-jianghu-ui.js/.css`；主会话：`js/qihe-chapter.js`、`js/qihe-representatives.js`、`js/qihe-expansion*.js`、`js/qihe-map-*.js`、新 `js/qihe-lamp-watcher.js`、`story/`。三路以外的人先别动这些文件

### 2026-10-27 · 第十八轮剧本 25 场由 Claude 代审代批
- 工作区：xiaojianghu-legacy-prologue（剧本、构建）
- 谁：Claude Code（整改清单接手会话）
- 状态：本地完成；已发布（用户本轮「上线我去游玩评审一下」）：main https://9484d9f7.luotuo-36x.pages.dev 、qihe https://qihe.luotuo-36x.pages.dev ，curl 核对一致；已提交并推送：xiaojianghu-legacy-prologue `codex/legacy-prologue-map` `cbe7f29`，xiaojianghu `main`（本条所在提交）
- 范围：`story/01-开始/` 下 15 场改过的已批准剧本＋10 场新写（人物-收礼与易物、支线-蔺管事 8 场、风起-小耗子），冷读后改 9 场，49 份全部 --approve；用户 2026-10-27：「这一版你自己去审批吧，符合之前说的文档开发流程就行」。`tools_story/build_ink.cjs` 支持字符串参数遍历；枣木短棍改由门厅陈伯当面给（`js/qihe-chapter.js`、`js/qihe-expansion.js`，新测试 `tools_scene/qihe/verify_club_gift.cjs`）；`verify_starter_equipment`、`verify_prologue` 跟新流程更新；反例库补一节
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第二十轮”一节）
- 留给接手的人：小耗子、蔺管事 8 场已批准但 JS 未接；红绳 `broken`、对证 `has_roster` 调用处未传（走基线）；冷读“建议改”里还有 R4-17／18、L7、L8、C1-08-05 没改

### 2026-10-27 · 评审台迁到新账号
- 工作区：两边（评审台为 claude.ai Artifact；只改了交接页一行）
- 谁：Claude Code（整改清单接手会话）
- 状态：完成；交接页改动随 `cbe7f29` 提交
- 范围：新评审台 https://claude.ai/artifact/7R9dsj6v3v5P2yp1qkFV6U （页面同旧台第 9 版，写入第十八轮及其 25 题）；交接页“不在仓库里”表格的评审台一行
- 更新记录：[换电脑交接](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-26-handover.md)
- 留给接手的人：新电脑登的是另一个 claude.ai 账号，旧台只拿到查看权限，Claude Code 读写不了它的数据；之后拍板题都发新台。第一～十七轮的回答、整改、截图只在旧台

### 2026-10-26 · 第十九轮：待过目剧本 25 场上评审台；换电脑交接
- 工作区：两边
- 谁：Claude Code（整改清单会话）
- 状态：已提交并推送（用户要求换电脑）：xiaojianghu `main` `a5770d1`、xiaojianghu-legacy-prologue `codex/legacy-prologue-map` `504c167`，含两个工作区里其他会话的未提交改动；剧本 25 场等用户在评审台第十八轮逐场批；未发布
- 范围：评审台第十八轮（15 场改过的已批准剧本＋10 场新写），评审台第 9 版（文字参考占满整行）；交接页 `xiaojianghu-legacy-prologue/docs/updates/2026-10-26-handover.md`
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十九轮”一节）；[换电脑交接](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-26-handover.md)
- 留给接手的人：**先看交接页**。新电脑 `git pull` 两个分支；`art_sources/`、`review/` 不在 git 里，要的话整目录拷；剧本批完前构建不出包；生图密钥、共用笔记、记忆不在仓库里

### 2026-10-26 · 第十八轮：赠礼、赔礼、易物接进游戏
- 工作区：两边
- 谁：Claude Code（整改清单会话）
- 状态：本地完成，8792 实测，用户验收通过；台词剧本待用户过目；未提交；未发布
- 范围：`xiaojianghu-legacy-prologue`：新 `js/qihe-gift.js`、`js/qihe-gift-ui.js/.css`、`story/01-开始/人物-收礼与易物.ink`，改 `js/qihe-npc-core.js`、`js/qihe-npc-ui.js`、`index.html`，新素材 `assets/production/ui/trade-scale-20261026/`（三处登记）；`xiaojianghu`：`npc-gifts-and-inventory.md` 3.6.1 实装说明、戏眼卡 `scripts/briefs/qihe-gift-trade-lines-brief.json`
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十八轮”一节）
- 留给接手的人：构建被已批准剧本的改动挡着不出包，面板气泡暂空，批准后构建即生效并补跑 story_lint；熟络回礼待接逐人表“回 ✓”。用户已验收（「可以」）；商店不改（「商店还是不变」）

### 2026-10-26 · 第十七轮：评审结果落地（红绳 CG 定稿入库、R-交互-01、对话框小头像、买卖统一挂轴商店、非地图镂空复核）
- 工作区：两边
- 谁：Claude Code（整改清单会话；镂空复核交子代理）
- 状态：本地完成，用户已验收（红绳定稿、R-交互-01、对话框小头像、镂空复核、修理台晾衣架重画）；“买卖统一挂轴商店”后来改为“商店还是不变”（见第十八轮条目）；未提交；未发布
- 范围：`xiaojianghu-legacy-prologue`：`assets/production/shared/cg_qh_backhill_rope_v4_20261026.webp` 与三处登记、`js/qihe-fire-cinematic.js`、`js/dialogue-stage.js`、`story/01-开始/风起-红绳.ink`（06k，待用户过目）；`xiaojianghu`：`docs/rules/rules.json`（R-交互-01，用户批准）、`npc-interaction-v2.md`、`song-red-cord-foreshadow.md`、改写稿草稿与演员简报、`review/batch2-ui/03`
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十七轮”一节）
- 续（同日）：孩子小头像（`js/qihe-npc-pixel-art.js`、`js/qihe-characters.js`、`js/ui.js`、`index.html`）；修理台、晾衣架 302 重画写成新图集 `m_qh_central_props_regen_20261026`；易物秤可交互原型 `xiaojianghu/review/batch2-ui/trade-physics/`
- 续二：非地图镂空复核完成；33 张 Q 版立绘按用户批准原位替换（例外于 R-素材-01），旧图备份 `xiaojianghu-legacy-prologue/art_sources/asset-holes-backup-20261026/`；易物秤天平换四种预览待选（评审台第十六轮第 1 题）
- 留给接手的人：赠礼界面运行代码待做；易物秤天平待用户选样式后拆件进原型；镂空拿不准的 10 张待看；ink 改动待用户过目后 --approve

### 2026-10-26 · 第十六轮：赠礼、赔礼、交易照大侠立志传重做；评审台合并的题只在模块里出现
- 工作区：两边（设计稿、渲染图、素材候选；评审台为 claude.ai Artifact）
- 谁：Claude Code（整改清单会话）
- 状态：本地完成，第三版用户验收通过（之后易物改回大侠立志传做法并接进游戏，见第十八轮）；未提交；未发布
- 范围：`npc-gifts-and-inventory.md` 3.6、3.6.1、10.12；`npc-interaction-v2.md` 2.2、2.3；`review/batch2-ui/`（01、01b、02、03，旧图移 `_v3/`）；`xiaojianghu-legacy-prologue/art_sources/gift-trade-ui-20261026/`（新增 `scale_line` 秤纹候选，礼盘与 302 天平停用）；评审台第 8 版
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十六轮”一节）
- 留给接手的人：秤纹、界面均未采用、未入库；第十五轮第 4～9 题仍待用户重答

### 2026-10-26 · 第十五轮整改：赠礼交易器物 302 生图与交互、红绳 CG 第四版、评审台归档与链路
- 工作区：两边（设计稿、渲染图、素材候选；评审台为 claude.ai Artifact）
- 谁：Claude Code（整改清单会话，多 agent）
- 状态：本地完成；礼盘天平方案被第十六轮取代，红绳 CG 第四版用户验收（甲 1）；未提交；未发布
- 范围：`npc-gifts-and-inventory.md` 3.6.1、`npc-interaction-v2.md` 2.3、`review/batch2-ui/`（01、01b、02、03）、`xiaojianghu-legacy-prologue/art_sources/gift-trade-ui-20261026/`；`song-red-cord-foreshadow.md` 第九节、`review/red-cord-cg-v4/`；评审台 https://claude.ai/artifact/Na9nuGC8efHNqeR2YxTNyr
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十五轮整改”一节）
- 留给接手的人：第十五轮第 4～9 题用户的回答没存上，待重答；倒木心里话 C1-10-06k 改哪句待定

### 2026-10-25 · 第十四轮整改（评审台）：交互统一进“谈”、赠礼赔礼交易界面重做、道具镂空修复与检查、红绳 CG 重新设计、新人物素材采用
- 工作区：两边
- 谁：Claude Code（整改清单会话，多 agent；登记类同步经 codex-router 分派）
- 状态：本地完成；整改已贴回评审台；红绳 CG 与新界面待用户在第十五轮选；未提交；未发布
- 范围：`npc-interaction-v2.md`、`npc-gifts-and-inventory.md`、`qihe-map-interactables.md`、`review/batch2-ui/`；道具镂空（`assets/production/` 新文件、`tools_assets/check_production.py` 加检查）；红绳 CG；新人物立绘与精灵登记；`docs/archive/router-subtasks.md` 调用场景
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十四轮整改”一节）
- 留给接手的人：用户回答在评审台 https://claude.ai/artifact/Na9nuGC8efHNqeR2YxTNyr 的 answers 集合

### 2026-10-25 · Godot 技术验证：复现绝招「云开见山」特效
- 工作区：新建独立目录 `godot-poc/`（不属于两个工作区，不接入游戏）；更新记录放 xiaojianghu
- 谁：Claude Code（Godot 迁移评估会话）
- 状态：本地完成；未提交；未发布
- 范围：只读引用 `_attic/2026-10-20-prototype/xiaojianghu` 的 `js/wuxia-fx.js`、`js/fx/fx-gy.js`；`sword_v1`、`gy_v1` 素材复制到 `godot-poc/project/`；两个工作区的运行代码与素材未改
- 更新记录：[2026-10-25-godot-yunkai-poc](updates/2026-10-25-godot-yunkai-poc.md)
- 留给接手的人：仅技术验证，不算特效评审通过，也不代表决定迁移；Web 导出未测（本机无导出模板）

### 2026-10-23 · 第十三轮第二批：ink 三道关改写、人物交互框架开发、新界面渲染图、新人物美术候选
- 工作区：两边
- 谁：Claude Code（整改清单会话，多 agent；过时测试修正经 codex-router 分派）
- 状态：本地完成；ink 改写 16 份待用户过目与批准（未 --approve）；人物交互框架已接入 8792 并截图验证；未提交；未发布
- 范围：分工与文件归属见共用笔记 `39-第二批分工.md`：《风起-小耗子》新写、《风起-赠物》、周婶三件与四处穿帮（第一夜五份、拜帖、旧货账）、对证断线版与蔺管事线；`js/qihe-npc-*`、`qihe-representatives.js`、`qihe-outsiders.js`、`qihe-expansion.js`；`review/batch2-ui/`、`review/batch2-cast/`；`tests/qihe-faction-clash-story.cjs`
- 更新记录：[2026-10-23-red-cord-script](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-23-red-cord-script.md)、[2026-10-23-xiaohaozi-script](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-23-xiaohaozi-script.md)、[2026-10-23-zhoushen-errands](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-23-zhoushen-errands.md)、[2026-10-23-lin-sideline-script](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-23-lin-sideline-script.md)；总记录 [2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十三轮第二批”一节）
- 留给接手的人：ink 改完未 --approve，等用户过目；`xiaojianghu/tools_story/minimax_actors.py` 默认 MiniMax-M2 已下线（本批用 --model MiniMax-M3），默认值待改

### 2026-10-23 · 第十三轮：汇总清单答完后的落实（设计、设定、数据同步、引擎半透明、差役采用、美术候选）
- 工作区：两边
- 谁：Claude Code（整改清单会话，多 agent；数据同步经 codex-router 分派）
- 状态：第一批本地完成（设计稿、设定、数据同步、引擎半透明、差役接线、周砚立绘修复、美术候选）；ink 与系统开发待下一批；未提交；未发布
- 范围：分工与文件归属见会话共用笔记 `32-第十三轮落实分工.md`；F-0027 等用户确认后再改；ink 改写与系统开发分批进行
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十三轮第一批”一节）
- 留给接手的人：用户只让动作会话提交其氛围版；本条不提交、不发布

### 2026-10-23 · 第十二轮：宋先生红绳伏笔重设计
- 工作区：xiaojianghu（设计稿与改写稿草稿），不改 ink、不改 bible
- 谁：Claude Code（整改清单会话）
- 状态：设计稿与改写稿草稿完成；用户 2026-10-23 已答 7 问（F-0027 待确认）；未改 ink 与 bible；未提交；未发布
- 范围：新稿 `docs/design/song-red-cord-foreshadow.md`；F-0027 拟改文；改写稿草稿 `docs/design/scripts/drafts/红绳伏笔-改写稿-草稿.md`
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十二轮”一节）
- 留给接手的人：F-0027 是锁定条目，拟文须用户确认后才改

### 2026-10-23 · 开始部分战斗氛围版接入：生图氛围背景＋脚下柔影、暗角、人物受光
- 工作区：xiaojianghu-legacy-prologue（战斗背景素材、bstage.js/bfx.js/battle.js、production-assets 登记、index.html 缓存号）
- 谁：Claude Code（动作做法对比子会话）
- 状态：已提交（xiaojianghu-legacy-prologue `1d19b53`，分支 codex/legacy-prologue-map，未推送；只含本条涉及文件，共用文件里他人未提交改动未带入）；未发布
- 范围：四张战斗背景（练武场、撤离路、交锋、后山）氛围版 `bb_*_atmo_20261023` 新文件并登记，旧背景保留；战斗渲染加脚下柔影、暗角、迎光面受光；练武场与后山两键也被归云切磋、竹径狼战共用，一并换上
- 更新记录：[2026-10-23-battle-atmosphere](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-23-battle-atmosphere.md)（“续：接入战斗”一节）
- 留给接手的人：`tests/character-grounding.test.cjs` 原本就失败（drawImageAsset 未定义，与本次无关）；飘动火星／光尘若要加强另走特效流程
### 2026-10-23 · 第十一轮：货币单位统一为两、指南鱼坠换效果、说和人定为牙郎邵和
- 工作区：xiaojianghu（设计稿），不改运行代码
- 谁：Claude Code（整改清单会话；货币单位统一经 codex-router 分派）
- 状态：设计稿已改；未提交；未发布
- 范围：`docs/design/npc-steal.md`、`npc-gifts-and-inventory.md`、`faction-reputation.md`、`qihe-map-interactables.md`、`npc-spar-and-insight.md` 中的货币单位；指南鱼坠效果；各稿拍板记录
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十一轮”一节）
- 留给接手的人：运行代码里的币名（铜钱／文）未改，开发时再统一；装备目录里指南鱼坠仍写行走速度，要改源头 `tools_docs/build_armor_acc.py` 的数据后重生成

### 2026-10-23 · 战斗场景氛围概念：景深虚化、光斑、光束托出人物（保留 95 像素精灵）
- 工作区：xiaojianghu-legacy-prologue（art_sources/battle-atmosphere-20261023/）＋ xiaojianghu（review/battle-atmosphere/）
- 谁：Claude Code（动作做法对比子会话）
- 状态：概念图完成，用户已确认“生图氛围背景＋人物受光”，已接入（见上一条“开始部分战斗氛围版接入”）；未提交；未发布
- 范围：只出概念图，不改运行代码、不登记素材
- 更新记录：[2026-10-23-battle-atmosphere](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-23-battle-atmosphere.md)
- 留给接手的人：用户已定精灵保留 95 像素（清晰度方案 B/D 不采用）

### 2026-10-23 · 第十轮：删回火救孩子伏笔、宋先生可偷物升甲级
- 工作区：xiaojianghu（设计稿），不改运行代码
- 谁：Claude Code（整改清单会话）
- 状态：设计稿已改；遗留四问 2026-10-23 用户交由我们定（见第十三轮）；未提交；未发布
- 范围：`docs/design/npc-steal.md` 第 3.4 节、第 8.4 节；`npc-gifts-and-inventory.md` 宋先生一行
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第十轮”一节）
- 留给接手的人：宋先生甲级物是开始部分丙级上限的例外，用户第十轮定

### 2026-10-23 · 战斗精灵清晰度方案试验（向八方旅人 / 逸剑风云决靠）
- 工作区：xiaojianghu-legacy-prologue（_attic/2026-10-23-motion-candidates/files/xiaojianghu-legacy-prologue/art_sources/clarity-spec-trial-20261023/）＋ xiaojianghu（_attic/2026-10-23-motion-candidates/files/xiaojianghu/review/clarity-spec-trial/）
- 谁：Claude Code（动作做法对比子会话）
- 状态：已结：用户决定不采用（“还是用我们的原方案，95 像素”，改走背景氛围路线），候选移入 `_attic/2026-10-23-motion-candidates/`；不提交
- 范围：只出候选与模拟图，不改运行代码、不改 docs/battle-sprite-spec.md、不登记素材
- 更新记录：[2026-10-23-battle-clarity-spec](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-23-battle-clarity-spec.md)
- 留给接手的人：B、D 两档与整数倍渲染均不做，精灵规格不变；原作对照页 refs.html 只引用 Steam 官方截图地址，未下载

### 2026-10-23 · 子任务经路由器分流（Codex 外壳＋Claude 5.5）
- 工作区：两边（脚本与文档在 xiaojianghu）
- 谁：Claude Code
- 状态：本地完成；未提交
- 范围：新脚本 `tools_common/codex-router.sh`；`tools_por/.env` 加 `ENTERPRISE_API_KEY`；新文档 `docs/archive/router-subtasks.md`；规则 R-子任务-02（用户 2026-10-23：“这边也需要同样的分流”）；`ai-onboarding.md`、根目录 `CLAUDE.md` 引用
- 更新记录：[2026-10-23-router-subtasks](updates/2026-10-23-router-subtasks.md)
- 留给接手的人：脚本须在沙箱外运行；子任务汇报不算证据，主会话要重跑检查

### 2026-10-23 · 战斗动作两种做法对比：生图逐帧 vs Wan 视频抽帧（萧白钢剑普攻）
- 工作区：xiaojianghu-legacy-prologue（来源批次 _attic/2026-10-23-motion-candidates/files/xiaojianghu-legacy-prologue/art_sources/motion-method-compare-20261023/）＋ xiaojianghu（评审页 _attic/2026-10-23-motion-candidates/files/xiaojianghu/review/motion-method-compare/）
- 谁：Claude Code（动作做法对比子会话）
- 状态：已结：复杂技能与复杂招式用户定“弃用”，候选移入 `_attic/2026-10-23-motion-candidates/`；战斗精灵生图源用户定“优先用 302”（与 R-生图-01 当前源一致，不换 codex）；未提交（候选已归档，不提交）
- 范围：只出候选与对比页，不登记素材、不接线、不改运行代码；新增 `docs/updates/2026-10-23-motion-method-compare.md`；续做复杂技能混合做法（批次 _attic/2026-10-23-motion-candidates/files/xiaojianghu-legacy-prologue/art_sources/skill-hybrid-motion-20261023/、评审页 _attic/2026-10-23-motion-candidates/files/xiaojianghu/review/skill-hybrid-motion/）；画风偏离定位（art_sources/style-drift-check-20261023/、review/style-drift-check/）
- 更新记录：[2026-10-23-motion-method-compare](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-23-motion-method-compare.md)
- 留给接手的人：结论是普攻用生图整组、慢的连续动作用视频；复杂技能混合做法已弃用，《战斗表现边界》不放开；画风偏离定位（style-drift-check）保留作诊断记录
### 2026-10-23 · 第九轮拍板：定稿事实加三条、小耗子第一单重设计、宋先生可偷物、「关系」页签
- 工作区：xiaojianghu（bible 与设计稿、渲染图），不改运行代码
- 谁：Claude Code（整改清单会话，多 agent）
- 状态：设计稿完成；问题已在第十、十一轮答完（村镇关系照现稿）；未提交；未发布
- 范围：`bible/定稿事实.md` 新增 F-0060～F-0062（用户第九轮“都加”）、`bible/人物/阿七.md` 第一单改为方向性描述；`npc-steal.md`（第一单、三条小剧情精简、宋先生可偷物）；`faction-reputation.md` 与 `review/faction-reputation/`（页签改「关系」、汉皋说和新人物、官府不收钱）；`npc-gifts-and-inventory.md`（周砚传心法暂缓）
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第九轮”一节）
- 留给接手的人：村镇关系用户说“要改”未说改哪；第 17～20 项未答

### 2026-10-22 · 第八轮拍板：「声名」页仿大侠立志传、小耗子并阿七落设定、周砚另传绝级心法、差役战斗形象
- 工作区：两边（设计稿、bible、atlas 在 xiaojianghu；差役美术候选在 xiaojianghu-legacy-prologue/art_sources），不改运行代码
- 谁：Claude Code（整改清单会话，多 agent）
- 状态：设计稿、设定文件、渲染图完成；新问题已在第九轮答完；差役候选 2026-10-23 用户定为正式采用（落实中）；未提交；未发布
- 范围：`faction-reputation.md` 与 `review/faction-reputation/`；`npc-steal.md`、`story-atlas.json`（a-qi）、新建 `bible/人物/阿七.md`、全流程人物页（用户 12 项批准合并）；`npc-gifts-and-inventory.md`、`npc-spar-and-insight.md`；差役战斗形象候选 `xiaojianghu-legacy-prologue/art_sources/bailiff-battle-20261022/`、对照图 `review/bailiff-battle/`；`review/faction-reputation/` v3、`review/npc-steal/03` 重出
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第八轮”一节）
- 留给接手的人：小耗子与阿七名字关系为主会话理解，待用户确认

### 2026-10-22 · 第七轮拍板：声誉改单轴、「声名」页重做、小耗子并入阿七、兵器熟练分类
- 工作区：xiaojianghu（设计稿与渲染图），不改运行代码
- 谁：Claude Code（整改清单会话，多 agent）
- 状态：设计稿与渲染图完成；22 个新问题已在第八轮答完；未提交；未发布
- 范围：`docs/design/faction-reputation.md` 与 `review/faction-reputation/`；`npc-steal.md`（小耗子并入阿七、宋先生可偷物改为剧情道具／实用物、数据驱动架构）；`npc-gifts-and-inventory.md`、`npc-spar-and-insight.md`（周砚剑诀、兵器熟练、叶蘅请教、对证断线改写稿草稿 `docs/design/scripts/drafts/三方-对证-断线版-草稿.md`）
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第七轮”一节）
- 留给接手的人：F-0027 不改了（用户：藏的东西不是用来说明身份的）

### 2026-10-22 · 第六轮拍板：门派关系与声誉系统、偷窃难度曲线、邻村站位
- 工作区：xiaojianghu（设计稿与渲染图），不改运行代码
- 谁：Claude Code（整改清单会话，多 agent）
- 状态：设计稿与渲染图完成；28 个新问题已在第七轮答完；未提交；未发布
- 范围：新稿 `docs/design/faction-reputation.md`（门派关系＋声誉，含界面渲染图）；修订 `npc-steal.md`、`npc-gifts-and-inventory.md`、`npc-spar-and-insight.md`；`review/faction-reputation/`；`review/npc-steal/` 01、01b 重出（旧图 `_v2/`）；`review/qihe-map-interactables/layout-refuge-v2.png`
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第六轮”一节）
- 留给接手的人：第 13 项宋先生可偷物会触及定稿事实 F-0027，须用户明确同意

### 2026-10-22 · 偷窃、赠礼、切磋三稿逐项拍板与修订
- 工作区：xiaojianghu（设计稿与渲染图），不改运行代码
- 谁：Claude Code（整改清单会话，多 agent）
- 状态：三稿修订完成；问题已在第六轮答完；未提交；未发布
- 范围：`docs/design/npc-steal.md`、`npc-gifts-and-inventory.md`、`npc-spar-and-insight.md`、`npc-interaction-v2.md`（菜单第八枚印“窃”）；`review/npc-steal/` 重出（旧图在 `_v1/`）
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第五轮”一节）
- 留给接手的人：用户拍板原话见各稿待拍板节；G9（新提四件物品）用户未答

### 2026-10-22 · NPC 交互第 10 节拍板与细化：偷窃、赠礼与随身物品、切磋
- 工作区：xiaojianghu（设计稿与渲染图），不改运行代码
- 谁：Claude Code（整改清单会话，多 agent）
- 状态：三份子文档完成；问题已在第五～六轮答完；未提交；未发布
- 范围：`docs/design/npc-interaction-v2.md` 第 10 节改为拍板记录；新子文档 `docs/design/npc-steal.md`、`npc-gifts-and-inventory.md`、`npc-spar-and-insight.md`；渲染图 `review/npc-steal/`、`review/npc-spar/`；概念素材 `xiaojianghu-legacy-prologue/art_sources/npc-steal-concept-20261022/`
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第四轮”一节）
- 留给接手的人：用户拍板原话在主稿第 10 节表里；“亲眼见过的招式”例外已定不要（严格按等级差分档），两份稿已同步

### 2026-10-22 · 整改清单第三轮：环形交互菜单重新设计、魔教新人物改为与岑霜同级
- 工作区：xiaojianghu（设计稿与渲染图），不改运行代码
- 谁：Claude Code（整改清单会话）
- 状态：完成；环形菜单定甲「金石朱印」，新人物与岑霜同级；未提交；未发布
- 范围：`review/npc-interaction-v2/` 新增 05b、06～09 与 `xiaojianghu-legacy-prologue/art_sources/npc-ring-menu-concept-20261022/`；与 `docs/design/npc-interaction-v2.md` 相关段；`docs/design/qihe-mojiao-observer-sideline.md` 人物位阶
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第三轮”一节）
- 留给接手的人：用户认可半圈墨印的形式，嫌样式丑；新人物与岑霜同级，“岑地位高只是因为身份和背景问题，后面会提及”

### 2026-10-22 · 整改清单第二轮：NPC 交互界面重做、归烬堂支线重写、小孩支线改猜字谜
- 工作区：xiaojianghu（设计稿与渲染图），不改运行代码
- 谁：Claude Code（整改清单会话，多 agent）
- 状态：完成；后续各轮已拍板；未提交；未发布
- 范围：`docs/design/npc-interaction-v2.md` 与 `review/npc-interaction-v2/`（按用户反馈重做，第一版图移到 `_v1-被否/`）；`docs/design/qihe-mojiao-observer-sideline.md`（按用户给的三结局重写）；`docs/design/qihe-map-interactables.md` 第 5.3 节（小孩支线改猜字谜）
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)（“第二轮”一节）
- 留给接手的人：裴嵩在 bible 里是正道盟的人，不是魔教，支线人设要用户确认；第一版支线稿移入 `docs/archive/design/`；布置图 west、north 两张还画着撤掉的小孩点

### 2026-10-21 · 栖河开始部分整改清单（六项，用户微信清单 1.md）
- 工作区：两边（实现在 xiaojianghu-legacy-prologue，新人物与支线设计在 xiaojianghu）
- 谁：Claude Code（整改清单会话，多 agent）
- 状态：第 1、3 项本地完成；第 4 项设计已定待开发；第 2、5、6 项 2026-10-23 用户已答完，落实中；未提交；未发布
- 范围：①碰撞与遮挡：`js/qihe-expansion-data.js`、`js/qihe-rooms-data.js`、`js/scene.js`、`js/qihe-map-trial.js`、6 个 `art_sources/qihe-modular-*/out/hd/scene.json`、`tools_scene/qihe/occlusion_fixes_20261021.json` 与 `fix_occlusion_20261021.py` ③立绘路径与下沿渐隐：`js/qihe-journal.js`、`js/ui.js`、`js/qihe-ui-model.js`、`js/dialogue-stage.js` ②④⑤⑥设计稿：`xiaojianghu/docs/design/opening-errands-rework.md`、`npc-interaction-v2.md`、`qihe-map-interactables.md`、`qihe-mojiao-observer-sideline.md`；渲染图在 `xiaojianghu/review/npc-interaction-v2/`、`review/qihe-map-interactables/`
- 更新记录：[2026-10-21-rectify](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-rectify.md)
- 留给接手的人：用户截图读不到，位置是自己找的，等用户核对；重跑地图编译脚本后要再跑 `fix_occlusion_20261021.py`；ink 没改、没 `--approve`；第 2 项和第 6 项对“监督三派”的理解不一致，等用户定

### 2026-10-21 · 发布栖河试玩版到线上
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code
- 状态：已发布（main、qihe）；未提交 git
- 范围：`node scripts/build-pages.cjs` 构建，wrangler 部署 main 与 qihe（用户本轮许可：“上传到线上”）；包含本地已完成未发布的全部改动
- 更新记录：[2026-10-21-deploy](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-deploy.md)
- 留给接手的人：此前各条“未发布”的内容都已随这次上线

### 2026-10-21 · 302.AI 备用密钥（额度不够时自动换用）
- 工作区：xiaojianghu
- 谁：Claude Code
- 状态：本地完成；未提交
- 范围：`tools_common/imggen.py`、`tools_common/imgsources.json`（302ai-sunburst 加 `key_env_backup`）；密钥写入 `tools_por/.env`（R-生图-03）
- 更新记录：[2026-10-21-302-backup-key](updates/2026-10-21-302-backup-key.md)
- 留给接手的人：没能联网验证备用密钥；302 额度不足的真实报错若不是 402 也不含余额／额度字样，要补进 `QUOTA_WORDS`

### 2026-10-21 · 开始部分：收拾药箱冷读三处原有问题
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code
- 状态：本地完成；未提交；未发布
- 范围：`story/01-开始/风起-收拾药箱.ink`（C1-03-05、C1-03-07、C1-03-B1）
- 更新记录：[2026-10-21-packing-coldread](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-packing-coldread.md)
- 留给接手的人：用户 2026-10-21 要求改并批准，已登记指纹；C1-03-07 仍有超 40 字提示（原有）

### 2026-10-21 · 开始部分：药棚小纸包、告诉周先生两处补下文
- 工作区：xiaojianghu-legacy-prologue（定稿事实在 xiaojianghu）
- 谁：Claude Code
- 状态：本地完成；未提交；未发布
- 范围：`story/01-开始/风起-药棚帮忙.ink`、`风起-商量去处.ink`、`风起-山居.ink`；`story/_共用/flags-风起主线.json`；`registry/story-hooks.json`；`bible/定稿事实.md`
- 更新记录：[2026-10-21-clinic-seeds-zhou](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-clinic-seeds-zhou.md)
- 留给接手的人：用户定：小纸包是母亲留的药圃种子；周砚认得温行舟的字、不懂「归元」；三场已批准登记指纹；收拾药箱冷读挑出的原有问题未改

### 2026-10-21 · 去掉“一年串门至少 10 段”的门槛
- 工作区：xiaojianghu-legacy-prologue
- 谁：Claude Code
- 状态：本地完成；未提交；未发布
- 范围：`tools_scene/qihe/verify_household.cjs` 删去 `strollPace.visits>=10`（用户定：串门不设段数，闲逛地点多、剧情还要陆续补）；“每段串门都能遇到”的检查保留
- 更新记录：[2026-10-21-pei-redo](updates/2026-10-21-pei-redo.md)（末尾补记）
- 留给接手的人：`verify_household` 33 项全过；裴知古条目里“待拍板”的段数一项已了结

### 2026-10-21 · 改动清单 changelist.md 与规则 R-文档-03
- 工作区：两边
- 谁：Claude Code（开始部分评审会话）
- 状态：本地完成；未提交；未发布
- 范围：新建本页；`docs/rules/rules.json` 加 R-文档-03（已按用户要求 `--approve-rules`）；`tools_docs/check_docs.py` 加第 5 项检查；导入引导第 6 节、根目录与两个工作区的 AGENTS.md、根目录 CLAUDE.md 加上这一步；补登当天已有的 7 份更新记录
- 更新记录：[2026-10-21-changelist](updates/2026-10-21-changelist.md)
- 留给接手的人：今天之前的更新记录没有补登（检查从 2026-10-21 起算）

### 2026-10-21 · 开始部分：宋先生线改可选、删两项划水活动、主线到地点确认、任务时限
- 工作区：xiaojianghu-legacy-prologue（设计文档在 xiaojianghu）
- 谁：Claude Code（开始部分评审会话）
- 状态：本地完成；未提交；未发布；用户正在 8792 实际试玩
- 范围：`story/01-开始/` 下竹匾、后山回话一二、宋先生闲话、次日药摊、主线找人、随口一句、装卸路、对证（已批准）；`js/qihe-chapter.js`、`qihe-representatives.js`、`qihe-outsiders.js`、`qihe-menu.js`、`qihe-navigation.js`、`qihe-expansion.js`、`qihe-journal.js`、`index.html`；`tools_scene/qihe/verify_*`；设计 `opening-pei-disguise.md`、`opening-state.md`（2a 节时限表）、`registry/story-hooks.json`；归档 `luotuozhuan/_attic/2026-10-21-opening-trim/`
- 更新记录：[2026-10-21-opening-optional-song](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-opening-optional-song.md)
- 留给接手的人：时限表是设计方案，等用户试玩反馈；走进主线地点会弹确认，新写测试切场景前要先接这个选择或记 `mainDismissed`；`verify_interactions` 原本就会挂起；`verify_relationships` 失败与本条无关

### 2026-10-21 · 裴知古人设与进城前剧情推倒重来
- 工作区：两边（设计在 xiaojianghu，运行接入在 xiaojianghu-legacy-prologue）
- 谁：（补登，原作者未写明）
- 状态：本地完成；未提交；未发布
- 范围：人物卡 `companions/pei-zhigu-valley.md`；`js/qh-mode-cultivation-neighbors.js`、`js/qh-pre-hangao.js`
- 更新记录：[文档库](updates/2026-10-21-pei-redo.md)、[运行接入](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-pei-redo.md)
- 留给接手的人：`verify_household` 的“一年串门至少 10 段”现为 8 段，待用户拍板；第二、三批未做

### 2026-10-21 · 进城前培养阶段剧情全面评审
- 工作区：两边
- 谁：（补登，原作者未写明）
- 状态：本地完成；未提交；未发布
- 范围：第 0～20 期 40 场；知古“认识”门槛改为 `met_pei`
- 更新记录：[2026-10-21-precity-review](updates/2026-10-21-precity-review.md)
- 留给接手的人：第五节有待用户拍板的项

### 2026-10-21 · 进城前剧情素材：白边与大小统一
- 工作区：xiaojianghu-legacy-prologue
- 谁：（补登，原作者未写明）
- 状态：本地完成；未提交；未发布
- 范围：进城前 40 场用到的 Q 版立绘与背景；新脚本 `tools_scene/qihe/audit_story_actors.py`、`register_faces.py` 等
- 更新记录：[2026-10-21-actor-fringe-size](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-actor-fringe-size.md)
- 留给接手的人：与 R-素材-01 的关系待拍板；`duo_gn_lamp_ladder_trial.png` 是否改名待定

### 2026-10-21 · 培养 Q 版剧场：人物朝向（朝左立绘入库与接入）
- 工作区：xiaojianghu-legacy-prologue
- 谁：（补登，原作者未写明）
- 状态：本地完成；未提交；未发布
- 范围：43 张朝左立绘入库（`household-v1/*_left.png` 等）；培养剧场运行时；评审入口加 `&phase=`
- 更新记录：[2026-10-21-facing-left](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-facing-left.md)
- 留给接手的人：见该记录“未做与待拍板”

### 2026-10-21 · 岑霜四向走跑（视频后期版）入库
- 工作区：xiaojianghu-legacy-prologue
- 谁：（补登，原作者未写明）
- 状态：本地完成；未提交；未发布
- 范围：`s_qh_censhuang_walk/run_20261021`；`js/qihe-censhuang-motion-art.js`；`art_sources/censhuang-motion-video-20261021/`
- 更新记录：[2026-10-21-censhuang-video-motion](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-censhuang-video-motion.md)
- 留给接手的人：线上发布须用户另行许可

### 2026-10-21 · 萧白蓝衣走跑换成视频后期版
- 工作区：xiaojianghu-legacy-prologue
- 谁：（补登，原作者未写明）
- 状态：本地完成；未提交；未发布
- 范围：`s_qh_hero_blue_walk/run_20261021`；`js/qihe-hero-blue-art.js`；评审入口 `js/qihe-hero-motion-review.js`（`?journey=hero-anim-test&play=1`）
- 更新记录：[2026-10-21-hero-video-motion](../../xiaojianghu-legacy-prologue/docs/updates/2026-10-21-hero-video-motion.md)
- 留给接手的人：线上发布须用户另行许可
