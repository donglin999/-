# 知识图谱（形象、剧情、战斗的唯一真相库）

状态：现行（第 1～3 期都已落地）　最后核对：2026-12-04

这个目录解决一件事：**同一个角色到底该用哪张图、哪张已经过时、下游素材是从哪一版派生的；一场戏里谁出场、穿哪套、用了什么事实；一个招式绑的是哪张图标和哪套特效**。以前全靠人翻目录和 grep，才会出现“一换立绘、下游全乱、接手的人拿错旧图”。

- 真相库：`graph.json`（单一文件，手工可改；改完必须过校验）
- 校验：`python3 xiaojianghu/tools_graph/check_graph.py`
- 开工查询：`python3 xiaojianghu/tools_graph/brief.py <角色> [--for 槽位] [--scenes]`
- 工具自测：`python3 xiaojianghu/tools_graph/test_graph.py`；游戏全套自测 `xiaojianghu-godot/tools/selftest.py` 也会跑校验和自测

## 五层结构

| 层 | 在 graph.json 里 | 现状 |
| --- | --- | --- |
| 规则层 | `rules.by_slot` 按槽位挂 `rules.json` 的规则编号 | 已有（画像／表情／参考图槽位） |
| 角色层 | `characters` | 57 人，从 `docs/design/story-atlas.json` 导入，带别名、人物卡链接；有战斗数据的带 `combat`（武器、攻击名、会的招式、基础属性） |
| 外观层 | `looks` | 6 个外观（萧白开篇／归云、叶蘅、岑霜、沈雁回、徐令仪） |
| 素材血缘层 | `assets` | 32 张（现用 21、过时 4、归档 7），含技能图标图集和命中特效图集 |
| 剧情与世界层 | `scenes`、`world`（locations／factions／flags）、`facts` | 112 个场次（汉皋前培养事件 24、培养剧本 88），11 个地点，84 条锁定事实，9 个前置标记 |
| 战斗与数值层 | `combat`（weapon_types／skills／foes） | 28 个招式（5 个有角色归属），4 个敌人，招式图标注到图标格子 |

## id 约定

- 角色 `char:<登记表 id>`，如 `char:ye-heng`
- 外观 `look:<角色>:<阶段>`，如 `look:xiao-bai:guiyun`
- 素材 `asset:<角色>.<阶段>.<版本>`，如 `asset:ye-heng.opening.v6-20261204`
- 场次 `scene:<id>`、事实 `fact:F-0001`、标记 `flag:<id>`、地点 `place:<id>`、门派 `faction:<id>`
- 招式 `skill:<id>`、敌人 `foe:<id>`

id 只用字母、数字和 `. _ : -`。

## 素材的三个状态与角色

- `role`：`master` 母图（每个外观只能有一张，必须 active）／`derived` 派生件（表情、Q 版、行走图、战斗图、菜单图）／`reference` 参考图（原立绘、旧版留档、图标图集、特效图集）
- `status`：
  - `active` 现用：与现行母图同版本，可以当参考；
  - `stale` 过时：母图升过级、它还是旧版派生的，**不准当参考**，要同步或归档；
  - `archived` 归档：移到备档/废稿，**不准当参考**，只留证。
- `derived_from`：派生件指向它据以生成的那张素材。**active 的派生件不能挂在 stale／archived 的父级上**，校验会报 `E-DERIVED-STALE`。

版本换代（v5 → v6）不用 `derived_from`，旧版直接改成 `status: archived`，写清 `notes` 即可。

## 场次、事实、标记

- `scenes` 每条写：`place`（必须在地点表里）、`time`、`cast`（角色＋外观；对不上登记表的群演只写 `actor`）、`requires`／`fact_requires`／`skill_requires`（必须都在标记表里）、`gain`、`source`。
- `world.locations` 是场次用到的地方；`world.factions` 是人物登记表里的门派；`world.flags` 是所有被引用的前置条件；`world.unmapped_actors` 是还没对上角色的场次简称（目前 8 个）。
- `facts` 从 `bible/定稿事实.md` 解析，`retired: true` 的是已作废条目。

## 战斗与数值

- `combat.weapon_types`：WTYPES（刀、剑、拳、棍、暗器、音律、阳、阴、毒、雷）。
- `combat.skills` 每条写：`name`、`type`、`target`、`mp`、`fx_tier`、`icon_sheet`＋`icon_cell`（图标在图集里的格子）、`vfx`（专属命中成品或通用命中图集）、`owners`（会这招的角色，来自 PARTY_DEF）。
- `combat.foes`：护盾、弱点、掉落。
- `characters[].combat`：武器、攻击名、会的招式、基础属性；招式必须在 `combat.skills` 里有定义。

## 命令行

```bash
python3 xiaojianghu/tools_graph/brief.py 叶蘅            # 母图＋外观＋战斗＋出场场次数
python3 xiaojianghu/tools_graph/brief.py 叶蘅 --scenes   # 连场次清单一起列
python3 xiaojianghu/tools_graph/brief.py cen --for expression
python3 xiaojianghu/tools_graph/brief.py --list
python3 xiaojianghu/tools_graph/check_graph.py --strict --json
```

`imggen.py` 在出图前会查 `--ref`：**一旦传入 stale／archived 的素材就直接拒绝**，并打印现行母图路径（R-生图-05）。没登记过的参考图放行，不会被拦。

## 数据从哪来、怎么刷新

| 层 | 导入脚本 | 来源文件 |
| --- | --- | --- |
| 角色 | `seed_graph.py` | `docs/design/story-atlas.json`、`bible/人物/` |
| 剧情与世界 | `import_story.py --write` | `game/data/js/qh-pre-hangao-data.json`、`game/data/cultivation/scripts.json`、`bible/定稿事实.md` |
| 战斗与数值 | `import_combat.py --write` | `game/data/battle/defs.json`、`fx_skills.json`、`fx_hits.json`、`game/data/js/menu-icons.json`、`game/data/menu/grades.json`、`game/data/runtime/globals.json`（PARTY_DEF） |

导入只覆盖自己那几层（角色和素材不会被剧情导入冲掉），每次导完都要跑 `check_graph.py`。

## 怎么加一张新图

1. 改 `looks[].features`（如果外观变了）或加新 `look`
2. 在 `assets` 里加一条：`role: master`（母图）或 `derived`（派生件，带 `derived_from`）、`status: active`、`path` 按 `path_base` 写
3. 旧母图改成 `status: archived`
4. `python3 xiaojianghu/tools_graph/check_graph.py` 过一遍
5. 如果换了外观版本，把下游派生件逐个标 `stale`，别悄悄留着

## 还没做

- 8 个场次简称没对上角色（`dou`、`man`、`shimu`、`zhong`、`peishu`、`neighbor`、`zhaochuan_courier`，以及不算人物的 `goose`），名单在 `world.unmapped_actors`。
- 角色的表情差分还没登记成素材（`game/data/runtime/dlg.json` 的 `faces` 里有 300 多张旧表情图，等重新对齐后按 `derived` 登记）。
- 汉皋前以外的人物目前只有角色条目，没有外观和素材。
- `story-hooks.json` 的回扣关键词还没接进 `scenes`，接进来就能查“改这段会回扣到哪几场”。
