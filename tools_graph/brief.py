#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""开工查询：给一个人，吐出唯一准用的母图、外观硬特征和适用规则。

用法：
  python3 xiaojianghu/tools_graph/brief.py ye-heng [--for portrait] [--json]
  python3 xiaojianghu/tools_graph/brief.py --list [--json]

- 名字、id、别名都能查（叶蘅 / ye-heng / char:ye-heng）。
- --for 选槽位（portrait／expression／menu／battle／walk／chibi／title）；默认 portrait。
- 同时列出这个角色的过时／归档素材，提醒别拿它们当参考（R-生图-05）。
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import graph as G  # noqa: E402


def features_text(feats):
    if not feats:
        return ['（没写硬特征）']
    lines = []
    h = feats.get('height_cm')
    m = feats.get('measurements') or {}
    if h:
        lines.append(f'身高 {h} 厘米')
    if m:
        lines.append('三围 {bust}/{waist}/{hip} 厘米'.format(**{'bust': m.get('bust', '?'),
                                                             'waist': m.get('waist', '?'),
                                                             'hip': m.get('hip', '?')}))
    for key, label in (('hair', '发型'), ('outfit', '衣装'), ('face', '长相'), ('marks', '标志'), ('note', '备注')):
        v = feats.get(key)
        if not v:
            continue
        if isinstance(v, list):
            lines.append(f'{label}：' + '；'.join(v))
        else:
            lines.append(f'{label}：{v}')
    return lines


def main():
    ap = argparse.ArgumentParser(description='查一个人该用哪张母图、长什么样、守哪些规则')
    ap.add_argument('who', nargs='?', help='名字、id 或别名')
    ap.add_argument('--for', dest='slot', default='portrait', choices=G.SLOTS)
    ap.add_argument('--graph', help='graph.json 路径')
    ap.add_argument('--json', action='store_true')
    ap.add_argument('--scenes', action='store_true', help='列出这个角色出场的场次')
    ap.add_argument('--list', action='store_true', help='列出所有角色')
    a = ap.parse_args()

    try:
        g, base = G.load(a.graph)
    except (FileNotFoundError, json.JSONDecodeError) as e:
        print(f'读不出图谱：{e}', file=sys.stderr)
        return 2
    rules = G.load_rules(a.graph)

    if a.list:
        rows = [{'id': cid, 'name': c.get('name'), 'looks': len(c.get('looks', []))}
                for cid, c in sorted(g.get('characters', {}).items())]
        if a.json:
            print(json.dumps(rows, ensure_ascii=False, indent=1))
        else:
            for r in rows:
                print(f"{r['name']}　{r['id']}　外观 {r['looks']} 个")
        return 0

    if not a.who:
        ap.error('要给一个名字或 id（或者用 --list）')
    cid, c = G.find_character(g, a.who)
    if not cid:
        print(f'图谱里没有“{a.who}”。用 --list 看现有角色，或先在 docs/graph/graph.json 里登记。', file=sys.stderr)
        return 2

    lid = G.pick_look(g, cid, a.slot)
    look = g.get('looks', {}).get(lid, {}) if lid else {}
    master_id, master = G.master_of(g, lid) if lid else (None, None)
    master_path = G.abspath(base, master['path']) if master else None
    others = [(aid, x) for aid, x in G.assets_of_look(g, lid) if aid != master_id] if lid else []
    old = [(aid, x) for aid, x in g.get('assets', {}).items()
           if x.get('character') == cid and x.get('status') in ('stale', 'archived')]
    rule_ids = (g.get('rules') or {}).get('by_slot', {}).get(a.slot, [])
    skills = (g.get('combat') or {}).get('skills') or {}
    combat = c.get('combat') or {}
    my_skills = [(sid, skills[sid]) for sid in combat.get('skills') or [] if sid in skills]
    scenes = [(sid, sc) for sid, sc in (g.get('scenes') or {}).items()
              if any(e.get('character') == cid for e in sc.get('cast') or [])]

    if a.json:
        out = {
            'character': {'id': cid, 'name': c.get('name'), 'bible': c.get('bible')},
            'look': lid, 'label': look.get('label'),
            'canon_master': ({'id': master_id, 'path': str(master_path), 'version': master.get('version')}
                             if master else None),
            'features': look.get('features') or {},
            'rules': [{'id': r, 'rule': (rules or {}).get(r, {}).get('rule')} for r in rule_ids],
            'other_assets': [{'id': aid, 'status': x.get('status'), 'path': x.get('path')} for aid, x in others],
            'old_assets': [{'id': aid, 'status': x.get('status'), 'path': x.get('path')} for aid, x in old],
            'combat': {'weapon': combat.get('weapon'), 'attack': combat.get('attack'),
                       'skills': [{'id': sid, 'name': s.get('name')} for sid, s in my_skills]},
            'scenes': [{'id': sid, 'name': sc.get('name'), 'place': sc.get('place')} for sid, sc in scenes],
        }
        print(json.dumps(out, ensure_ascii=False, indent=1))
        return 0

    print(f"{c.get('name')}（{cid}）")
    if c.get('bible'):
        print(f"人物卡：{c['bible']}")
    if not lid:
        print('还没有登记外观。')
        return 0
    print(f"外观：{lid}　{look.get('label', '')}")
    if master:
        size = G.png_size(master_path) if master_path and master_path.exists() else None
        print(f"现行母图：{master['path']}")
        if master_path:
            print(f"  绝对路径：{master_path}")
        print(f"  版本 {master.get('version', '?')}　状态 {master.get('status')}"
              + (f'　尺寸 {size[0]}×{size[1]}' if size else ''))
    else:
        print('⚠ 这个外观还没有母图')
    print('硬特征：')
    for line in features_text(look.get('features')):
        print('  ' + line)
    if rule_ids:
        print('适用规则：')
        for rid in rule_ids:
            r = (rules or {}).get(rid) or {}
            text = (r.get('rule') or '').strip()
            if len(text) > 80:
                text = text[:78] + '…'
            print(f"  {rid}　{text}")
    if my_skills or combat.get('weapon'):
        bits = []
        if combat.get('weapon'):
            bits.append(f"武器 {combat['weapon']}" + (f"（{combat['attack']}）" if combat.get('attack') else ''))
        if my_skills:
            bits.append('招式 ' + '、'.join(f"{s.get('name')}（{sid.split(':', 1)[1]}）" for sid, s in my_skills))
        print('战斗：' + '；'.join(bits))
    if scenes:
        print(f"剧情：出场 {len(scenes)} 个场次" + ('' if a.scenes else '（加 --scenes 看清单）'))
        if a.scenes:
            for sid, sc in scenes:
                print(f"  {sid.split(':', 1)[1]}　{sc.get('name')}　{sc.get('place') or ''}")
    if others:
        print('同一外观的其他素材：')
        for aid, x in others:
            print(f"  {aid}（{x.get('status')}）")
    if old:
        print('旧图（不要当参考）：')
        for aid, x in old:
            print(f"  {aid}（{x.get('status')}）：{x.get('path')}")
    return 0


if __name__ == '__main__':
    sys.exit(main())
