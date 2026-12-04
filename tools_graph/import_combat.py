#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""第 3 期：把战斗与数值数据灌进图谱（招式、敌人、图标、特效、角色武学归属）。

数据来源（都是现行文件，只读）：
  xiaojianghu-godot/game/data/battle/defs.json          BSK 招式表、FXDEF 特效档位、FOE_DEF 敌人、WTYPES 武器类型
  xiaojianghu-godot/game/data/battle/fx_skills.json     招式命中成品（烤好的图集）
  xiaojianghu-godot/game/data/battle/fx_hits.json       通用命中图集
  xiaojianghu-godot/game/data/js/menu-icons.json        技能图标在图标图集里的格子
  xiaojianghu-godot/game/data/menu/grades.json          招式中文说明
  xiaojianghu-godot/game/data/runtime/globals.json      PARTY_DEF（同伴的武器、攻击名、会的招式）

写回 docs/graph/graph.json 的 combat、characters[].combat、assets（图标与特效图集）。

用法：
  python3 xiaojianghu/tools_graph/import_combat.py           # 只看统计
  python3 xiaojianghu/tools_graph/import_combat.py --write   # 写回 graph.json
"""
import argparse
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
ROOT = REPO.parent
GAME = ROOT / 'xiaojianghu-godot'
DEFS = GAME / 'game/data/battle/defs.json'
FXS = GAME / 'game/data/battle/fx_skills.json'
FXH = GAME / 'game/data/battle/fx_hits.json'
ICONS = GAME / 'game/data/js/menu-icons.json'
GRADES = GAME / 'game/data/menu/grades.json'
GLOBALS = GAME / 'game/data/runtime/globals.json'
GRAPH = REPO / 'docs/graph/graph.json'
GAME_REL = 'xiaojianghu-godot/game/'

# PARTY_DEF 的键 → 角色 id（大黄是宠物，不算人物）
PARTY_MAP = {'suzhi': 'char:su-zhi', 'ye': 'char:ye-heng',
             'yinhongying': 'char:yin-hongying', 'peizhigu': 'char:pei-zhigu'}

# 招式用专属成品图集的，登记成 asset 并在招式里指过去
SKILL_SHEET_ASSET = {'fuhu': 'asset:fx.skill.fuhu', 'qh_hulu_staff': 'asset:fx.skill.hulu'}


def asset_id_for_sheet(rel_path):
    """assets/fx/hits/staff.png → asset:fx.hit.staff"""
    p = Path(rel_path)
    folder = 'hit' if 'hits' in p.parts else 'skill'
    return f'asset:fx.{folder}.{p.stem}'


def main():
    ap = argparse.ArgumentParser(description='灌入战斗与数值层')
    ap.add_argument('--write', action='store_true')
    a = ap.parse_args()

    from graph import load  # 同目录
    graph, _ = load(GRAPH)
    defs = json.load(open(DEFS, encoding='utf-8'))
    fxs = json.load(open(FXS, encoding='utf-8'))
    fxh = json.load(open(FXH, encoding='utf-8'))
    icons = json.load(open(ICONS, encoding='utf-8'))['MENU_ICONS']
    grades = json.load(open(GRADES, encoding='utf-8'))
    party = json.load(open(GLOBALS, encoding='utf-8')).get('PARTY_DEF', {})

    assets = graph.setdefault('assets', {})

    # 图标图集
    sheet_rel = 'assets/production/icons-and-props/i_qh_items_v4_20261030.webp'
    assets['asset:ui.skill-icons'] = {
        'path': GAME_REL + sheet_rel, 'kind': 'icon', 'slot': 'icon', 'role': 'reference',
        'status': 'active', 'version': 'icons-v4-20261030',
        'notes': '技能图标图集；格子见各招式的 icon_cell（menu-icons.json，cell=192）',
    }

    # 特效图集
    fx_assets = {}
    for key, v in list(fxs.items()):
        if key.startswith('_') or not isinstance(v, dict) or not v.get('sheet'):
            continue
        aid = SKILL_SHEET_ASSET.get(key) or asset_id_for_sheet(v['sheet'])
        fx_assets[key] = aid
        assets[aid] = {
            'path': GAME_REL + v['sheet'], 'kind': 'vfx', 'slot': 'vfx', 'role': 'reference',
            'status': 'active', 'version': 'baked-' + key,
            'notes': f"招式「{key}」命中成品图集，{v.get('n', '?')} 帧",
        }
    hit_assets = {}
    for key, v in list(fxh.items()):
        if key.startswith('_') or not isinstance(v, dict) or not v.get('sheet'):
            continue
        aid = asset_id_for_sheet(v['sheet'])
        hit_assets[key] = aid
        assets[aid] = {
            'path': GAME_REL + v['sheet'], 'kind': 'vfx', 'slot': 'vfx', 'role': 'reference',
            'status': 'active', 'version': 'hit-' + key,
            'notes': f'通用「{key}」命中图集，{v.get("n", "?")} 帧',
        }

    # 招式
    bsk = defs.get('BSK', {})
    defaults = defs.get('SKILL_DEFAULTS', {})
    fxdef = defs.get('FXDEF', {})
    skill_cells = icons.get('skill', {})
    descs = grades.get('desc', {})
    skills = {}
    for sid, s in bsk.items():
        d = defaults.get(sid, {})
        fx = fxdef.get(sid, {})
        cell = skill_cells.get(sid)
        entry = {
            'name': d.get('name') or sid,
            'type': s.get('t'),
            'target': s.get('tgt'),
            'mp': d.get('mp'),
            'fx_tier': fx.get('tier'),
            'icon_sheet': 'asset:ui.skill-icons' if cell else None,
            'icon_cell': cell,
            'vfx': fx_assets.get(sid) or (hit_assets.get(fx.get('hit') or s.get('t'))),
            'owners': [],
            'desc': descs.get(sid) or d.get('desc') or '',
            'source': 'game/data/battle/defs.json',
        }
        skills['skill:' + sid] = entry

    # 角色武学归属（PARTY_DEF）
    chars = graph.get('characters', {})
    for key, p in party.items():
        cid = PARTY_MAP.get(key)
        if not cid or cid not in chars:
            continue
        chars[cid]['combat'] = {
            'weapon': p.get('atkType'),
            'attack': p.get('atkName'),
            'skills': ['skill:' + s for s in p.get('skills', []) if 'skill:' + s in skills],
            'stats': p.get('st'),
        }
        for s in p.get('skills', []):
            if 'skill:' + s in skills:
                skills['skill:' + s]['owners'].append(cid)

    # 敌人
    foes = {}
    for k, v in defs.get('FOE_DEF', {}).items():
        foes['foe:' + k] = {
            'shield': v.get('shield'),
            'weak': v.get('weak', []),
            'drops': v.get('drops', {}),
            'source': 'game/data/battle/defs.json',
        }

    graph['combat'] = {
        'weapon_types': defs.get('WTYPES', []),
        'skills': dict(sorted(skills.items())),
        'foes': dict(sorted(foes.items())),
    }
    graph['version'] = 'graph-20261204.3'
    owned = sum(1 for s in skills.values() if s['owners'])
    no_vfx = [k for k, s in skills.items() if not s['vfx']]
    print(f'招式 {len(skills)}（有归属 {owned}、有成品特效 {len(skills) - len(no_vfx)}）、'
          f'敌人 {len(foes)}、图标/特效图集 {len(fx_assets) + len(hit_assets) + 1} 张')
    if no_vfx:
        print('没有专属命中图的（走通用命中或没有）：' + '、'.join(k.split(':', 1)[1] for k in no_vfx))
    if a.write:
        GRAPH.write_text(json.dumps(graph, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
        print(f'已写回 {GRAPH}')
    else:
        print('（没写文件；加 --write 写回）')


if __name__ == '__main__':
    sys.exit(main())
