#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""第 2 期：把剧情与世界数据灌进图谱（场次、地点、门派、事实、标记）。

数据来源（都是现行文件，只读）：
  xiaojianghu-godot/game/data/js/qh-pre-hangao-data.json   汉皋前 24 个场次（带 cast／requires／factRequires）
  xiaojianghu-godot/game/data/cultivation/scripts.json     培养模式 108 段剧本（每句带 speaker／cast／place）
  xiaojianghu/bible/定稿事实.md                            锁定事实表 F-xxxx

写回 docs/graph/graph.json 的 scenes／world（characters、looks、assets 不动）。

用法：
  python3 xiaojianghu/tools_graph/import_story.py            # 只看统计
  python3 xiaojianghu/tools_graph/import_story.py --write    # 写回 graph.json
"""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
ROOT = REPO.parent
GAME = ROOT / 'xiaojianghu-godot'
PRE = GAME / 'game/data/js/qh-pre-hangao-data.json'
SCRIPTS = GAME / 'game/data/cultivation/scripts.json'
FACTS_MD = REPO / 'bible/定稿事实.md'
GRAPH = REPO / 'docs/graph/graph.json'
ATLAS = REPO / 'docs/design/story-atlas.json'

sys.path.insert(0, str(HERE))
import graph as G  # noqa: E402

# 场次里的简称 → 角色 id（只收能对上登记表的；对不上的留在 world.unmapped_actors）
CAST_MAP = {
    'hero': 'char:xiao-bai', 'hero_short': 'char:xiao-bai', 'hero_mid': 'char:xiao-bai',
    'hero_village': 'char:xiao-bai', 'hero_long': 'char:xiao-bai', 'gy_hero_long': 'char:xiao-bai',
    'opening_hero': 'char:xiao-bai', 'opening_hero_village': 'char:xiao-bai',
    'ye': 'char:ye-heng', 'ye_initial': 'char:ye-heng',
    'zhou': 'char:guiyun-npc-0', 'opening_zhouyan': 'char:guiyun-npc-0',
    'yin': 'char:yin-hongying', 'gy_yinhongying': 'char:yin-hongying',
    'pei': 'char:pei-zhigu', 'gy_peizhigu': 'char:pei-zhigu',
    'suzhi': 'char:su-zhi',
    'meng_zhiwei': 'char:white-heron-npc-1',
    'mo_songnian': 'char:songfeng-npc-2',
}
# 换了外观阶段的简称
LOOK_BY_ACTOR = {
    'hero_mid': 'look:xiao-bai:guiyun',
    'gy_hero_long': 'look:xiao-bai:guiyun',
    'hero_long': 'look:xiao-bai:guiyun',
}

# 地点简称 → 名字；没写的用简称本身
PLACES = {
    'bamboo_path': '竹径', 'bookhouse': '书楼', 'bookhouse_inside': '书楼内',
    'courtyard': '庭院', 'hangao_gate': '汉皋城门', 'herb_garden': '药圃',
    'kitchen': '灶房', 'market_town': '市镇', 'mountain_road': '山路',
    'porch': '廊下', 'reception': '接待处', 'study': '书房',
    'terraces': '梯田', 'training_ground': '演武场',
}
PLACE_CN = {'谷中接待廊': 'reception_corridor'}
PLACE_CN_LABEL = {'reception_corridor': '谷中接待廊'}


def place_id(token):
    if token in PLACE_CN:
        token = PLACE_CN[token]
    return 'place:' + token


def place_label(token):
    token = PLACE_CN.get(token, token)
    return PLACES.get(token) or PLACE_CN_LABEL.get(token) or token


def parse_facts():
    """从定稿事实表读 F-xxxx。"""
    facts = {}
    for line in FACTS_MD.read_text(encoding='utf-8').splitlines():
        if not line.startswith('| F-'):
            continue
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        if len(cells) < 6:
            continue
        fid, text, when, knowers, source, locked = cells[:6]
        facts['fact:' + fid] = {
            'id': fid,
            'text': text,
            'effective': when,
            'knowers': knowers,
            'source': source,
            'locked': locked,
            'retired': '作废' in text or '作废' in locked,
        }
    return facts


def scenes_from_pre():
    data = json.load(open(PRE, encoding='utf-8'))['PreHangaoData']
    out = {}
    for s in data['scenes']:
        sid = 'scene:' + s['id']
        out[sid] = {
            'name': s.get('name') or s['id'],
            'place': place_id(s.get('place', '')),
            'time': s.get('time'),
            'window': s.get('window'),
            'cast': s.get('cast', []),
            'requires': [('flag:' + x) for x in s.get('requires', [])],
            'fact_requires': [('flag:' + x) for x in s.get('factRequires', [])],
            'skill_requires': [('flag:' + x) for x in s.get('skillRequires', [])],
            'gain': s.get('gain'),
            'amount': s.get('amount'),
            'kind': '培养事件',
            'status': s.get('status'),
            'intent': (s.get('intent') or '')[:120] or None,
            'source': 'game/data/js/qh-pre-hangao-data.json',
        }
    return out


def scenes_from_scripts():
    data = json.load(open(SCRIPTS, encoding='utf-8'))
    out = {}
    for key, v in data.items():
        actors, places, first = [], [], None
        for grp in v.get('scripts', []):
            lines = grp if isinstance(grp, list) else [grp]
            for ln in lines:
                if not isinstance(ln, dict):
                    continue
                if first is None and ln.get('text'):
                    first = ln['text']
                for a in ln.get('cast', []):
                    if a not in actors:
                        actors.append(a)
                if ln.get('speaker') and ln['speaker'] not in actors:
                    actors.append(ln['speaker'])
                if ln.get('place') and ln['place'] not in places:
                    places.append(ln['place'])
        sid = 'scene:' + key
        out[sid] = {
            'name': key,
            'place': place_id(places[0]) if places else None,
            'places': [place_id(p) for p in places] or None,
            'time': 'day',
            'cast': actors,
            'kind': '剧本段',
            'first_line': (first or '')[:60] or None,
            'source': 'game/data/cultivation/scripts.json',
        }
    for s in out.values():
        if s.get('places') and len(s['places']) <= 1:
            del s['places']
    return out


def normalize_cast(graph, actors):
    """简称列表 → cast 条目（能对上的带 character／look，对不上的只留 actor）。"""
    out, seen = [], set()
    for a in actors:
        if not a or a in seen:
            continue
        seen.add(a)
        e = {'actor': a}
        cid = CAST_MAP.get(a)
        if cid:
            e['character'] = cid
            look = LOOK_BY_ACTOR.get(a) or G.pick_look(graph, cid)
            if look:
                e['look'] = look
        out.append(e)
    return out


def build(graph):
    facts = parse_facts()
    pre = scenes_from_pre()
    scr = scenes_from_scripts()
    scenes = {}
    for sid, s in {**scr, **pre}.items():
        if sid in scr and sid in pre:
            merged = dict(scr[sid])
            merged.update({k: v for k, v in pre[sid].items() if v is not None})
            merged['cast'] = list(dict.fromkeys(scr[sid]['cast'] + pre[sid]['cast']))
            if scr[sid].get('places'):
                merged['places'] = scr[sid]['places']
            scenes[sid] = merged
        else:
            scenes[sid] = s
    for sid, s in scenes.items():
        s['cast'] = normalize_cast(graph, s.pop('cast', []))

    # 地点：所有出现过的 place
    places = {}
    for s in scenes.values():
        for p in [s.get('place')] + (s.get('places') or []):
            if p and p not in places:
                token = p.split(':', 1)[1]
                places[p] = {'label': place_label(token), 'scenes': []}
        if s.get('place'):
            places[s['place']]['scenes'].append(sid)

    # 标记：场次前置条件
    flags = {}
    for sid, s in scenes.items():
        for key in ('requires', 'fact_requires', 'skill_requires'):
            for f in s.get(key) or []:
                rec = flags.setdefault(f, {'used_in': []})
                if sid not in rec['used_in']:
                    rec['used_in'].append(sid)

    # 门派：从人物登记表取
    atlas = json.load(open(ATLAS, encoding='utf-8'))
    factions = {}
    names = {'guiyun': '归云谷', 'white-heron': '白鹇谷', 'zhaochuan': '照川剑派',
             'hechuan': '河川帮', 'songfeng': '松风观', 'guijintang': '归烬堂',
             'alliance': '正道盟', 'patrol': '巡江司', 'independent': '散人',
             'xuanzhuhui': '玄珠会', 'court': '朝廷'}
    for code in sorted({c.get('faction') for c in atlas['characters'] if c.get('faction')}):
        factions['faction:' + code] = {'label': names.get(code, code)}

    unmapped = {}
    for s in scenes.values():
        for e in s['cast']:
            if 'character' not in e:
                unmapped[e['actor']] = unmapped.get(e['actor'], 0) + 1

    graph['facts'] = facts
    graph['scenes'] = dict(sorted(scenes.items()))
    graph['world'] = {
        'locations': dict(sorted(places.items())),
        'factions': factions,
        'flags': dict(sorted(flags.items())),
        'unmapped_actors': dict(sorted(unmapped.items())),
    }
    return graph


def main():
    ap = argparse.ArgumentParser(description='灌入剧情与世界层')
    ap.add_argument('--write', action='store_true')
    a = ap.parse_args()
    graph, base = G.load(GRAPH)
    graph = build(graph)
    s = graph['scenes']
    print(f"场次 {len(s)}（培养事件 {sum(1 for x in s.values() if x.get('kind') == '培养事件')}、"
          f"剧本段 {sum(1 for x in s.values() if x.get('kind') == '剧本段')}）、"
          f"地点 {len(graph['world']['locations'])}、事实 {len(graph['facts'])}、"
          f"标记 {len(graph['world']['flags'])}、没对上角色的简称 {len(graph['world']['unmapped_actors'])} 个")
    if graph['world']['unmapped_actors']:
        print('没对上角色的：' + '、'.join(f'{k}×{v}' for k, v in graph['world']['unmapped_actors'].items()))
    if a.write:
        graph['version'] = 'graph-20261204.2'
        GRAPH.write_text(json.dumps(graph, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
        print(f'已写回 {GRAPH}')
    else:
        print('（没写文件；加 --write 写回）')


if __name__ == '__main__':
    sys.exit(main())
