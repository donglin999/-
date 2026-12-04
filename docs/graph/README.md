# 知识图谱（形象与素材的唯一真相库）

状态：现行（第 1 期已落地，剧情层和战斗层是空架子）　最后核对：2026-12-04

这个目录解决一件事：**同一个角色到底该用哪张图、哪张已经过时、下游素材是从哪一版派生的**。以前全靠人翻目录，才会出现“一换立绘、下游全乱、接手的人拿错旧图”。

- 真相库：`graph.json`（单一文件，手工可改；改完必须过校验）
- 校验：`python3 xiaojianghu/tools_graph/check_graph.py`
- 开工查询：`python3 xiaojianghu/tools_graph/brief.py <角色> [--for 槽位]`
- 自测：`python3 xiaojianghu/tools_graph/test_graph.py`；游戏全套自测 `xiaojianghu-godot/tools/selftest.py` 也会跑校验

## 五层结构

| 层 | 在 graph.json 里 | 现状 |
| --- | --- | --- |
| 规则层 | 不重复存正文，`rules.by_slot` 按槽位挂 `rules.json` 的规则编号 | 已有（画像／表情槽位） |
| 角色层 | `characters` | 57 人（从 `docs/design/story-atlas.json` 导入，含别名） |
| 外观层 | `looks` | 6 个外观（萧白开篇／归云、叶蘅、岑霜、沈雁回、徐令仪） |
| 素材血缘层 | `assets` | 21 张（现用 10、过时 4、归档 7） |
| 剧情层 | `scenes` | 空，字段和校验已就位（第 2 期） |
| 战斗层 | `combat` | 空，字段和校验已就位（第 3 期） |

## id 约定

- 角色 `char:<登记表 id>`，如 `char:ye-heng`
- 外观 `look:<角色>:<阶段>`，如 `look:xiao-bai:guiyun`
- 素材 `asset:<角色>.<阶段>.<版本>`，如 `asset:ye-heng.opening.v6-20261204`
- 场次 `scene:<id>`、招式 `skill:<id>`、事实 `fact:F-0001`

id 只用字母、数字和 `. _ : -`。

## 素材的三个状态与角色

- `role`：`master` 母图（每个外观只能有一张，必须 active）／`derived` 派生件（表情、Q 版、行走图、战斗图、菜单图）／`reference` 参考图（原立绘、旧版留档）
- `status`：
  - `active` 现用：与现行母图同版本，可以当参考；
  - `stale` 过时：母图升过级、它还是旧版派生的，**不准当参考**，要同步或归档；
  - `archived` 归档：移到备档/废稿，**不准当参考**，只留证。
- `derived_from`：派生件指向它据以生成的那张素材。**active 的派生件不能挂在 stale／archived 的父级上**，校验会报 `E-DERIVED-STALE`。

版本换代（v5 → v6）不用 `derived_from`，旧版直接改成 `status: archived`，写清 `notes` 即可。

## 硬特征

每个外观在 `looks[].features` 里写死“画出来必须长这样”的东西：身高、三围、长相、发型、衣装、标志物。`brief.py` 会原样吐给画图的人；改设定就是改这里，不是改提示词。

## 命令行

```bash
python3 xiaojianghu/tools_graph/brief.py 叶蘅          # 名字、别名、id 都行
python3 xiaojianghu/tools_graph/brief.py cen --for expression
python3 xiaojianghu/tools_graph/brief.py --list
python3 xiaojianghu/tools_graph/check_graph.py --strict --json
```

`imggen.py` 在出图前会查 `--ref`：**一旦传入 stale／archived 的素材就直接拒绝**，并打印现行母图路径（R-生图-05）。没登记过的参考图放行，不会被拦。

## 怎么加一张新图

1. 改 `looks[].features`（如果外观变了）或加新 `look`
2. 在 `assets` 里加一条：`role: master`（母图）或 `derived`（派生件，带 `derived_from`）、`status: active`、`path` 按 `path_base` 写
3. 旧母图改成 `status: archived`
4. `python3 xiaojianghu/tools_graph/check_graph.py` 过一遍
5. 如果换了外观版本，把下游派生件逐个标 `stale`，别悄悄留着

## 还没做

- 第 2 期：把 `bible/定稿事实.md`、`registry/story-hooks.json`、场次剧本接进 `scenes`，做场次 ↔ 人物／装束／表情／事实的一致性检查。
- 第 3 期：把战斗招式、图标、特效接进 `combat`。
- 汉皋城前的其余 20 来个 NPC 目前只有角色条目，没有外观和素材；等入库时补。
