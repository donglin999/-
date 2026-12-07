---
name: wuxia-godot-ui
description: "Design, generate, slice, and apply high-craft Chinese wuxia / ink-wash UI panels, 9-slice frames, badges, and dividers in Godot 4 for 小江湖 (xiaojianghu-godot). Use whenever building or polishing Godot UI panels, popups, summary sheets, cards, or HUD frames so they never regress to bare StyleBoxFlat rectangles."
---

# 小江湖 · 古风武侠 Godot UI 视觉升级与九宫格工作流

## 1. 核心设计铁律（防止再画出“简陋方框”或“旧表单套壳”）

1. **绝不能只换一个外框、内部照搬旧表单！** 真正的 UI 升级必须整页重构视觉层级与信息表达：
   - **拒绝单栏竖排空荡表单**：善用宋画册页式**双栏构图**（如左栏文辞＋图标、中缝 `divider_v.png` 云纹竖线、右栏数据可视化），消灭大块无效空白。
   - **数据可视化取代枯燥进度条**：五维/多维属性优先用**水墨五边形罗盘（雷达图）**展示偏向与加成顶点，而非干巴巴的小方块条。
   - **人物立绘必须有画卷背衬**：立绘背后叠一层极淡的**宋画团扇圆月环 + 远山暗纹 + 竖排古风画题与朱红闲章**，避免立绘像一张生硬贴纸。
2. **禁止用裸 `StyleBoxFlat`（纯色底 + 1px 直线框）做主面板或弹窗**。主面板一律使用九宫格纹理 `StyleBoxTexture`（大框 380~416px、小弹窗 212~232px，由同一张 2K 母图多尺度切出）。
3. **区块之间必须有手绘感视觉节奏**：
   - 题头区叠 `qj-kit-v1/wash.png` 水墨笔触底衬 + 大楷名号 + 紧贴朱红名章 + 右侧朱砂题签匾；
   - 大区块之间优先用真正的手绘云纹分割线 `qj-kit-v1/divider.png` 与 `divider_v.png`，而非生硬直线；
   - 底部留白区叠低透明度 `qj-kit-v1/landscape.png` 山水暗纹（alpha 0.18~0.30）。
4. **词条/状态标签用八角切角古风签牌，不用现代网页圆角矩形**：
   - 八角切角多边形 + 外框/内复线 + 左侧菱形印记 + 粗楷体字，宽度按文字自适应，正/中/负色分别对应 `#3f7d5a` / `#7a5a36` / `#7d3f63`。
5. **内边距必须避让角花与内边线**：
   - 素雅细框（如 `summary_frame_a.png`）：内容区水平内缩 `56px`、顶部 `38px`；
   - 厚重木框（如 `summary_frame_b.png`）：内容区水平内缩 `66px`、顶部 `46px`，右侧题签匾不叠溢出画框的 `wash.png`。

---

## 2. 标准资产生产流水线（AI 生图 → 自动九宫格切图 → Godot 接入）

### 第一步：生成适合九宫格拉伸的原始方图或角色立绘
调用企业 `zleap-connector`（**默认使用企业默认模型 `gpt-image-2.6-sunburst`**，与本项目现有工笔水墨立绘画风保持完全一致；不要随意切别的生图模型导致画风割裂）：

**提示词必须包含的 5 个关键约束**：
- `Flat 2D orthographic front-view Chinese wuxia RPG UI panel frame for 9-slice game asset`（严禁 3D 透视/倾斜）
- `strictly centered and perfectly symmetrical square frame`（严格居中对称，保证九宫格边距一致）
- `ornaments ONLY at the four corners, straight clean uninterrupted border lines along the middle of all four sides`（装饰只放四角，四边中段必须是干净直线）
- `completely blank empty center with no text and no illustrations`（中间留空，绝不带字）
- `isolated on a pure flat solid white (#FFFFFF) background with generous white margin around the outside, zero drop shadow outside`（纯白外底，方便精准泛洪去底）

**两种已验证的风格预设**：
- **风格 A（素雅宣纸册页风）**：`Delicate antique warm ivory rice paper (Xuan paper) interior with very subtle paper fiber grain... Refined double-line thin antique bronze-brown border with traditional Chinese Huiwen meander fretwork and tiny subtle cloud filigree ornaments ONLY at the four corners... Song dynasty gongbi album mounting aesthetic`
- **风格 B（胡桃木铜角名帖风）**：`Classic dark walnut wood and brushed antique brass outer frame with ornate carved Chinese auspicious cloud bronze corner brackets ONLY at the four corners, thin cinnabar red inner trim line, and aged warm parchment silk interior...`

### 第二步：用项目脚本自动去底、裁切、加微投影
使用 [prep_nine_slice.py](file:///Users/wuxiuxiang/project/luotuozhuan/xiaojianghu-godot/tools/prep_nine_slice.py)：

```bash
# 风格 A（镂空细框，内圈白缝自动染暖宣纸色）
python3 tools/prep_nine_slice.py <raw.png> game/assets/ui/<name>.png \
  --size 400 --white-thresh 238 --tint-inner-white 246,238,220,235 --shadow-pad 8

# 风格 B（实心木框，仅去外白底 + 加柔和外投影）
python3 tools/prep_nine_slice.py <raw.png> game/assets/ui/<name>.png \
  --size 360 --white-thresh 236 --shadow-pad 10
```

> 生成后**必须**用 `read_file` 肉眼检查切图：确认无白边毛刺、四角对称、中心无杂斑。

### 第三步：导入资源并接入 Godot `StyleBoxTexture`
```bash
godot --headless --path game --import --quit
```
在 GDScript 中构造九宫格（`margin` 取角花最内缘到图边缘的像素值，一般为最终边长的 `28%~30%`）：
```gdscript
var sb := StyleBoxTexture.new()
sb.texture = tex
sb.texture_margin_left = 124.0   # 416px 风格 A 框；380px 风格 B 框用 108.0
sb.texture_margin_top = 124.0
sb.texture_margin_right = 124.0
sb.texture_margin_bottom = 124.0
sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
```

### 第四步：虚拟屏实机截图对比验收
永远通过虚拟屏实机渲染核对最终观感，而不是盲猜像素坐标：
```bash
tools/gd_bg.sh --resolution 1280x720 -- --create-snap=<输出目录> --summary-compare
```
检查清单：
1. 四角花纹是否无拉伸变形？
2. 标题、朱红名章、列表首尾是否与内框保持足够呼吸感？
3. 标签宽度是否紧凑贴合文字？
4. 整体明暗与整页背景宣纸、人物立绘是否和谐？
