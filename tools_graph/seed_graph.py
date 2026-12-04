#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""初次生成 docs/graph/graph.json：角色从人物登记表导入，外观与素材按现有定稿登记。

只在建库、或者想从人物登记表重新同步角色名单时用；之后 graph.json 就是真相库，
直接手工改（改错会被 check_graph.py 拦下来）。素材和外观不会因为重跑而增加，
重跑会用本脚本里的登记覆盖同名条目，所以有手工改动时不要加 --force。

用法：
  python3 xiaojianghu/tools_graph/seed_graph.py            # 只写到临时文件看看
  python3 xiaojianghu/tools_graph/seed_graph.py --force    # 写回 docs/graph/graph.json
"""
import argparse
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent                     # xiaojianghu
ROOT = REPO.parent                     # 两个工作区的上一级
ATLAS = REPO / 'docs/design/story-atlas.json'
BIBLE = REPO / 'bible/人物'
OUT = REPO / 'docs/graph/graph.json'

EXTRA_ALIASES = {
    'pei-zhigu': ['pei', 'peizhigu'],
    'ye-heng': ['ye', 'yeheng'],
    'cen-shuang': ['cen'],
    'xu-lingyi': ['xu'],
    'shen-yanhui': ['shen'],
    'xiao-bai': ['xiaobai'],
}

GAME = 'xiaojianghu-godot/docs/review/handdrawn-cast-test/'

LOOKS = {
    'look:xiao-bai:opening': {
        'character': 'char:xiao-bai', 'stage': 'opening',
        'label': '开篇·栖河（青灰短褐、高马尾）',
        'canon_master': 'asset:xiao-bai.opening.v3-20261124',
        'expressions': ['normal', 'smile', 'think', 'worry'],
        'features': {
            'face': '十八岁清俊少年，浓眉、浅双眼皮、眼尾略垂，右脸颊颧骨下一颗小痣',
            'hair': '黑色长发在后脑偏高扎一条高马尾，扎得略偏，蓝色旧布发带缠几圈',
            'outfit': '米白里衣外穿大一号的青灰粗布交领短褐，袖子一高一低挽起；两小臂缠深褐旧布；深褐宽布腰封外系赭红细带；深灰褐长裤、浅灰布绑腿、黑色旧布鞋',
            'marks': ['右颊小痣', '高马尾略偏', '取消现代装，开场就是古装'],
            'note': '2026-11-24 定稿；开始部分不换装',
        },
    },
    'look:xiao-bai:guiyun': {
        'character': 'char:xiao-bai', 'stage': 'guiyun',
        'label': '归云谷·水墨长衫',
        'canon_master': 'asset:xiao-bai.guiyun.v1-20261124',
        'expressions': ['normal', 'smile', 'think'],
        'features': {
            'hair': '仍是高马尾',
            'outfit': '月白长衫，下摆和袖口水墨云纹，黑腰带，背剑',
            'note': '培养第一年正式入门后换这身；出谷行装另定',
        },
    },
    'look:ye-heng:opening': {
        'character': 'char:ye-heng', 'stage': 'opening',
        'label': '开篇·栖河（第五稿甲·挽袖子）',
        'canon_master': 'asset:ye-heng.opening.v6-20261204',
        'expressions': ['normal', 'smile', 'worry', 'firm'],
        'features': {
            'height_cm': 163,
            'measurements': {'bust': 94, 'waist': 63, 'hip': 92},
            'face': '初版稍窄成年清秀脸、轻圆下巴，清亮杏眼，朴素警醒',
            'hair': '深褐近黑，头顶松松盘一个发髻，米白旧布发带，两条带尾垂下',
            'outfit': '米白麻布交领外衣（宽袖挽到手肘）＋灰色交领中衣＋深灰蓝宽布腰带（长带尾垂到膝盖下）＋米白长裙＋浅灰薄裙片＋灰褐旧布鞋；裙子两层，宽褶，不要三四层碎褶',
            'marks': ['左肩外衣短袖', '斜挎皮带竹针筒（暗红绳、两只小流苏）', '左胯灰绿帆布药袋', '米白小布囊'],
            'note': '2026-11-24 定稿，2026-12-04 裙摆收层换版（R-生图-05 局部重绘）',
        },
    },
    'look:cen-shuang:opening': {
        'character': 'char:cen-shuang', 'stage': 'opening',
        'label': '初见（heroines 第十一稿定稿）',
        'canon_master': 'asset:cen-shuang.opening.v11-20261123',
        'expressions': ['normal', 'smile', 'cold', 'think'],
        'features': {
            'height_cm': 170,
            'measurements': {'bust': 104, 'waist': 64, 'hip': 100},
            'face': '成熟妩媚，眼尾上挑的狐狸眼，饱满红唇，似笑非笑，左眼下小痣',
            'hair': '乌黑长发，后脑小髻＋贴背长卷发，右肩前一缕，金簪垂两条红流苏',
            'outfit': '墨紫抹胸长裙（古金碎花）＋墨紫到暗红薄纱大袖披衫（领子滑到上臂）＋深褐宽腰封＋暗红细带＋浅绯衬裙；腰饰三串（金链、菱形金饰、红流苏）',
            'note': '2026-11-23 定稿；2026-12-04 的两版改姿势候选没有采用',
        },
    },
    'look:shen-yanhui:opening': {
        'character': 'char:shen-yanhui', 'stage': 'opening',
        'label': '初见（heroines 第十三稿定稿）',
        'canon_master': 'asset:shen-yanhui.opening.v13-20261123',
        'expressions': ['normal', 'smile', 'alert', 'cold'],
        'features': {
            'height_cm': 172,
            'measurements': {'bust': 100, 'waist': 61, 'hip': 95},
            'face': '明艳英气，大而亮的杏眼（暖褐），利落剑眉，抿嘴笑一侧嘴角提起',
            'hair': '深褐色全部向后梳，后脑偏高高马尾，靛蓝布发带，额前两三缕碎发',
            'outfit': '靛蓝交领短勤衣（深 V）＋深褐硬皮束胸（黄铜包边、铜铆钉、交叉皮绳）＋两条肩带交叉成 X＋褐皮护腕＋右臂皮臂环＋贴腿长裤＋右大腿皮腿环＋深褐高筒皮靴',
            'marks': ['深褐硬木长棍（三四圈黄铜箍）', '右胯褐色文书囊（素木牌、红流苏）', '颈间细皮绳挂旧铜小哨（2026-11-23 新增）'],
            'note': '2026-11-23 定稿',
        },
    },
    'look:xu-lingyi:opening': {
        'character': 'char:xu-lingyi', 'stage': 'opening',
        'label': '初见（heroines 第十一稿定稿）',
        'canon_master': 'asset:xu-lingyi.opening.v11-20261123',
        'expressions': ['normal', 'smile', 'think', 'firm'],
        'features': {
            'height_cm': 166,
            'measurements': {'bust': 98, 'waist': 60, 'hip': 94},
            'face': '清冷秀雅，细淡眉、沉静细长眼（灰褐）、秀气直鼻、小口闭着',
            'hair': '深褐近黑，头顶偏后圆髻（约脸一半大），青白玉长簪横插，垂小珠与青玉坠',
            'outfit': '白色交领长衫（大袖，袖口深蓝灰宽边）＋深蓝灰对襟无袖长背心（米褐细边）＋锈红布腰带（长带尾到膝盖）＋白色长下摆＋深蓝布鞋',
            'marks': ['腰牌一串（旧铜圆牌、白玉方牌、红穗）', '右肩单肩褐皮文书包（小袋插纸卷）', '深蓝布面线装书'],
            'note': '2026-11-23 定稿',
        },
    },
}

ASSETS = {
    # ---- 萧白 ----
    'asset:xiao-bai.opening.v3-20261124': {
        'path': GAME + 'chapter1/final_hero/hero_opening.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'master', 'status': 'active',
        'character': 'char:xiao-bai', 'look': 'look:xiao-bai:opening', 'version': 'v3-20261124',
        'notes': '新发型定稿（略偏的高马尾、发带不垂带子、头不歪），源文件 hero_final_v2/raw/hero.png',
    },
    'asset:xiao-bai.opening.v2-20261123': {
        'path': GAME + 'chapter1/final_hero/hero_opening_sidetail_20261123.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'reference', 'status': 'archived',
        'character': 'char:xiao-bai', 'look': 'look:xiao-bai:opening', 'version': 'v2-20261123',
        'notes': '换新发型之前的定稿',
    },
    'asset:xiao-bai.guiyun.v1-20261124': {
        'path': GAME + 'chapter1/final_hero/hero_guiyun.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'master', 'status': 'active',
        'character': 'char:xiao-bai', 'look': 'look:xiao-bai:guiyun', 'version': 'v1-20261124',
        'notes': '归云水墨长衫，用户 2026-11-24 选定配色',
    },
    # ---- 叶蘅 ----
    'asset:ye-heng.opening.v6-20261204': {
        'path': GAME + 'chapter1/final_ye/ye_opening.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'master', 'status': 'active',
        'character': 'char:ye-heng', 'look': 'look:ye-heng:opening', 'version': 'v6-20261204',
        'notes': 'v5 上对下半截裙摆做了一次蒙版局部重绘（框 170,1150–760,1415），收成两层宽褶；用户选“乙”',
    },
    'asset:ye-heng.opening.v5-20261124': {
        'path': GAME + 'chapter1/final_ye/ye_opening_before_skirt_patch.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'reference', 'status': 'archived',
        'character': 'char:ye-heng', 'look': 'look:ye-heng:opening', 'version': 'v5-20261124',
        'notes': '裙摆还是三四层细褶的定稿（换裙摆之前）',
    },
    'asset:ye-heng.opening.v4-20261124': {
        'path': GAME + 'chapter1/final_ye/ye_opening_before_sleeve_patch.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'reference', 'status': 'archived',
        'character': 'char:ye-heng', 'look': 'look:ye-heng:opening', 'version': 'v4-20261124',
        'notes': '用户选中时的原图，左肩外衣短袖还没补',
    },
    'asset:ye-heng.opening.draft-a-20261124': {
        'path': GAME + 'ye_v5/raw/a.png',
        'kind': 'reference', 'slot': 'reference', 'role': 'reference', 'status': 'archived',
        'character': 'char:ye-heng', 'look': 'look:ye-heng:opening', 'version': 'draft-a-20261124',
        'notes': '第五稿甲·挽袖子的原始出图（未补左肩）',
    },
    'asset:ye-heng.opening.draft-b-20261124': {
        'path': GAME + 'ye_v5/raw/b.png',
        'kind': 'reference', 'slot': 'reference', 'role': 'reference', 'status': 'archived',
        'character': 'char:ye-heng', 'look': 'look:ye-heng:opening', 'version': 'draft-b-20261124',
        'notes': '第五稿乙·走着回头，没采用',
    },
    'asset:ye-heng.src-20261017': {
        'path': GAME + 'heroines_v8/raw/p_ye_hd_20261017.png',
        'kind': 'reference', 'slot': 'reference', 'role': 'reference', 'status': 'active',
        'character': 'char:ye-heng', 'version': 'src-20261017',
        'notes': '原立绘（设计参考：衣服、发型、随身东西照它）',
    },
    # ---- 岑霜 ----
    'asset:cen-shuang.opening.v11-20261123': {
        'path': GAME + 'chapter1/final_heroines/p_qh_censhuang_story_hd_20261017.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'master', 'status': 'active',
        'character': 'char:cen-shuang', 'look': 'look:cen-shuang:opening', 'version': 'v11-20261123',
        'notes': '三女主定稿（heroines_v11）；和 heroines_v11/raw/cen.png 同一张',
    },
    'asset:cen-shuang.opening.raw11': {
        'path': GAME + 'heroines_v11/raw/cen.png',
        'kind': 'reference', 'slot': 'reference', 'role': 'reference', 'status': 'active',
        'character': 'char:cen-shuang', 'look': 'look:cen-shuang:opening', 'version': 'v11-20261123-raw',
        'notes': '定稿的原文件，内容与 final_heroines 里那张一致',
    },
    'asset:cen-shuang.opening.v7': {
        'path': GAME + 'heroines_v7/raw/p_qh_censhuang_story_hd_20261017.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'reference', 'status': 'stale',
        'character': 'char:cen-shuang', 'look': 'look:cen-shuang:opening', 'version': 'v7-20261017',
        'notes': '2026-11-23 定稿之前的版本，不要当参考',
    },
    'asset:cen-shuang.pose-v1': {
        'path': GAME + 'censhuang_pose_v1/raw/cen.png',
        'kind': 'reference', 'slot': 'reference', 'role': 'reference', 'status': 'archived',
        'character': 'char:cen-shuang', 'look': 'look:cen-shuang:opening', 'version': 'pose-v1',
        'notes': '2026-12-04 改姿势候选（高开衩），没有采用',
    },
    'asset:cen-shuang.pose-v2': {
        'path': GAME + 'censhuang_pose_v2/raw/cen.png',
        'kind': 'reference', 'slot': 'reference', 'role': 'reference', 'status': 'archived',
        'character': 'char:cen-shuang', 'look': 'look:cen-shuang:opening', 'version': 'pose-v2',
        'notes': '2026-12-04 改姿势候选（低开衩），没有采用',
    },
    # ---- 沈雁回 ----
    'asset:shen-yanhui.opening.v13-20261123': {
        'path': GAME + 'chapter1/final_heroines/p_qh_shenyanhui_story_hd_20261017.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'master', 'status': 'active',
        'character': 'char:shen-yanhui', 'look': 'look:shen-yanhui:opening', 'version': 'v13-20261123',
        'notes': '三女主定稿（heroines_v13）；和 heroines_v13/raw/shen.png 同一张',
    },
    'asset:shen-yanhui.opening.raw13': {
        'path': GAME + 'heroines_v13/raw/shen.png',
        'kind': 'reference', 'slot': 'reference', 'role': 'reference', 'status': 'active',
        'character': 'char:shen-yanhui', 'look': 'look:shen-yanhui:opening', 'version': 'v13-20261123-raw',
        'notes': '定稿的原文件，内容与 final_heroines 里那张一致',
    },
    'asset:shen-yanhui.opening.v8': {
        'path': GAME + 'heroines_v8/raw/p_qh_shenyanhui_story_hd_20261017.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'reference', 'status': 'stale',
        'character': 'char:shen-yanhui', 'look': 'look:shen-yanhui:opening', 'version': 'v8-20261017',
        'notes': '2026-11-23 定稿之前的版本，不要当参考',
    },
    'asset:shen-yanhui.opening.v7': {
        'path': GAME + 'heroines_v7/raw/p_qh_shenyanhui_story_hd_20261017.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'reference', 'status': 'stale',
        'character': 'char:shen-yanhui', 'look': 'look:shen-yanhui:opening', 'version': 'v7-20261017',
        'notes': '更早的版本，不要当参考',
    },
    # ---- 徐令仪 ----
    'asset:xu-lingyi.opening.v11-20261123': {
        'path': GAME + 'chapter1/final_heroines/p_qh_xulingyi_story_hd_20261017.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'master', 'status': 'active',
        'character': 'char:xu-lingyi', 'look': 'look:xu-lingyi:opening', 'version': 'v11-20261123',
        'notes': '三女主定稿（heroines_v11）；和 heroines_v11/raw/xu.png 同一张',
    },
    'asset:xu-lingyi.opening.raw11': {
        'path': GAME + 'heroines_v11/raw/xu.png',
        'kind': 'reference', 'slot': 'reference', 'role': 'reference', 'status': 'active',
        'character': 'char:xu-lingyi', 'look': 'look:xu-lingyi:opening', 'version': 'v11-20261123-raw',
        'notes': '定稿的原文件，内容与 final_heroines 里那张一致',
    },
    'asset:xu-lingyi.opening.v7': {
        'path': GAME + 'heroines_v7/raw/p_qh_xulingyi_story_hd_20261017.png',
        'kind': 'portrait', 'slot': 'portrait', 'role': 'reference', 'status': 'stale',
        'character': 'char:xu-lingyi', 'look': 'look:xu-lingyi:opening', 'version': 'v7-20261017',
        'notes': '2026-11-23 定稿之前的版本，不要当参考',
    },
}

RULES_BY_SLOT = {
    'portrait': ['R-生图-01', 'R-生图-02', 'R-生图-03', 'R-生图-04', 'R-生图-05'],
    'reference': ['R-生图-01', 'R-生图-02', 'R-生图-05'],
    'expression': ['R-生图-01', 'R-生图-02', 'R-生图-04', 'R-生图-05'],
}


def build():
    atlas = json.load(open(ATLAS, encoding='utf-8'))
    chars = {}
    for c in atlas['characters']:
        aid = c['id']
        cid = 'char:' + aid
        name = c.get('name') or aid
        aliases = [aid, name] + EXTRA_ALIASES.get(aid, [])
        bible = None
        rel = f'xiaojianghu/bible/人物/{name}.md'
        if (ROOT / rel).exists():
            bible = rel
        rec = {
            'name': name,
            'aliases': sorted({a for a in aliases if a}),
            'atlas': aid,
            'faction': c.get('faction'),
            'type': c.get('type'),
            'looks': [],
        }
        if bible:
            rec['bible'] = bible
        chars[cid] = rec
    for lid, look in LOOKS.items():
        chars[look['character']]['looks'].append(lid)
    return {
        'schema': 'xiaojianghu-graph/1',
        'version': 'graph-20261204.1',
        'updated': '2026-12-04',
        'path_base': '../../..',
        'about': ('小江湖知识图谱真相库。字段说明见 docs/graph/README.md；'
                  '校验：python3 xiaojianghu/tools_graph/check_graph.py；'
                  '开工查询：python3 xiaojianghu/tools_graph/brief.py <角色>。'),
        'rules': {'by_slot': RULES_BY_SLOT},
        'characters': dict(sorted(chars.items())),
        'looks': LOOKS,
        'assets': ASSETS,
        'scenes': {},
        'combat': {},
    }


def main():
    ap = argparse.ArgumentParser(description='生成知识图谱骨架')
    ap.add_argument('--force', action='store_true', help='写回 docs/graph/graph.json')
    ap.add_argument('--out', help='写到指定路径')
    a = ap.parse_args()
    g = build()
    text = json.dumps(g, ensure_ascii=False, indent=1) + '\n'
    if a.force or a.out:
        dest = Path(a.out) if a.out else OUT
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_text(text, encoding='utf-8')
        print(f'已写入 {dest}：角色 {len(g["characters"])}、外观 {len(g["looks"])}、素材 {len(g["assets"])}')
    else:
        print(text[:1200] + '\n…（没写文件；加 --force 写回 docs/graph/graph.json）')


if __name__ == '__main__':
    sys.exit(main())
