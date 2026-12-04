#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""小江湖知识图谱核心：读 graph.json、解析路径、查角色、校验。

真相库在 `docs/graph/graph.json`（单一文件，手工可改），这里只做读和查，
不改数据。字段说明见 `docs/graph/README.md`。

路径约定：graph.json 里所有 `path` 都相对 `path_base`（相对 graph.json 所在目录），
默认 `../../..`，也就是两个工作区（xiaojianghu、xiaojianghu-godot）的上一级。
所以写成 `xiaojianghu-godot/docs/...`、`xiaojianghu/bible/...`。
"""
from __future__ import annotations

import json
import os
import re
import struct
import sys
from pathlib import Path

GRAPH_REL = 'docs/graph/graph.json'
ID_RE = re.compile(r'^(char|look|asset|scene|skill|fact|flag|place|faction|foe):[A-Za-z0-9][A-Za-z0-9._:-]*$')
PREFIX = {'characters': 'char', 'looks': 'look', 'assets': 'asset', 'scenes': 'scene',
          'skills': 'skill', 'foes': 'foe', 'facts': 'fact',
          'locations': 'place', 'factions': 'faction', 'flags': 'flag'}
STATUSES = ('active', 'stale', 'archived')
ROLES = ('master', 'derived', 'reference')
KINDS = ('portrait', 'expression', 'chibi', 'walk', 'battle', 'menu', 'title',
         'icon', 'vfx', 'reference', 'other')
SLOTS = ('portrait', 'expression', 'menu', 'battle', 'walk', 'chibi', 'title',
         'icon', 'vfx', 'reference')


class Issue:
    """一条校验结果。level：错误／警告。"""

    __slots__ = ('level', 'code', 'target', 'msg')

    def __init__(self, level, code, target, msg):
        self.level, self.code, self.target, self.msg = level, code, target, msg

    def as_dict(self):
        return {'level': self.level, 'code': self.code, 'target': self.target, 'msg': self.msg}

    def __str__(self):
        tag = '错误' if self.level == '错误' else '警告'
        return f'[{tag}] {self.code}　{self.target}：{self.msg}'


def find_graph(start=None):
    """从 start（默认本文件）往上找 docs/graph/graph.json。"""
    p = Path(start or __file__).resolve()
    for parent in [p] + list(p.parents):
        cand = parent / GRAPH_REL
        if cand.exists():
            return cand
    raise FileNotFoundError('找不到 docs/graph/graph.json（从 ' + str(start or __file__) + ' 往上找）')


def load(path=None):
    """返回 (graph, base_dir)。base_dir 是 path_base 解析出来的绝对目录。"""
    gp = Path(path).resolve() if path else find_graph()
    with open(gp, encoding='utf-8') as f:
        graph = json.load(f)
    base = (gp.parent / graph.get('path_base', '../../..')).resolve()
    return graph, base


def load_rules(graph_path=None):
    """读规则库（rules.json）；读不到就返回 None。"""
    gp = Path(graph_path).resolve() if graph_path else find_graph()
    rules_json = gp.parent.parent / 'rules' / 'rules.json'
    if not rules_json.exists():
        return None
    with open(rules_json, encoding='utf-8') as f:
        d = json.load(f)
    return {r['id']: r for r in d.get('rules', [])}


def abspath(base, rel):
    return (Path(base) / rel).resolve()


def png_size(path):
    """读 PNG 头拿宽高；不是 PNG 或读不出返回 None。"""
    try:
        with open(path, 'rb') as f:
            head = f.read(24)
        if head[:8] == b'\x89PNG\r\n\x1a\n':
            return struct.unpack('>II', head[16:24])
    except OSError:
        pass
    return None


def _norm(s):
    return (s or '').strip().lower().replace('_', '-')


def find_character(graph, key):
    """按 id（带不带 char: 都行）、名字、别名找一个角色，返回 (char_id, char) 或 (None, None)。"""
    if not key:
        return None, None
    k = _norm(key)
    chars = graph.get('characters', {})
    if k.startswith('char:') and key in chars:
        return key, chars[key]
    for cid, c in chars.items():
        short = cid.split(':', 1)[1]
        if k in (_norm(cid), _norm(short), _norm(c.get('name'))):
            return cid, c
        if k in {_norm(a) for a in c.get('aliases', [])}:
            return cid, c
    return None, None


def looks_of(graph, char_id):
    return [lid for lid in graph.get('characters', {}).get(char_id, {}).get('looks', [])
            if lid in graph.get('looks', {})]


def assets_of_look(graph, look_id, status=None):
    out = []
    for aid, a in graph.get('assets', {}).items():
        if a.get('look') != look_id:
            continue
        if status and a.get('status') != status:
            continue
        out.append((aid, a))
    return out


def master_of(graph, look_id):
    """look 的权威母图（role=master 的素材）；没有就 None。"""
    for aid, a in assets_of_look(graph, look_id):
        if a.get('role') == 'master':
            return aid, a
    return None, None


def resolve_asset_by_path(graph, base, path):
    """给一个图片路径（绝对/相对都行），返回命中的素材 id 列表。"""
    target = Path(path).resolve()
    hits = []
    for aid, a in graph.get('assets', {}).items():
        p = a.get('path')
        if p and abspath(base, p) == target:
            hits.append(aid)
    return hits


def pick_look(graph, char_id, slot='portrait'):
    """给一个角色挑当前该用哪个外观阶段：优先 canon 母图槽位等于 slot 的。"""
    looks = looks_of(graph, char_id)
    if not looks:
        return None
    for lid in looks:
        _, a = master_of(graph, lid)
        a = a or {}
        if a.get('slot', 'portrait') == slot:
            return lid
    return looks[0]


def validate(graph, base, rules=None):
    """全量校验，返回 Issue 列表（错误在前）。"""
    issues = []
    chars = graph.get('characters', {})
    looks = graph.get('looks', {})
    assets = graph.get('assets', {})
    scenes = graph.get('scenes', {})
    facts = graph.get('facts', {})
    world = graph.get('world') or {}
    combat = graph.get('combat') or {}
    skills = combat.get('skills') or {}
    foes = combat.get('foes') or {}
    locations = world.get('locations') or {}
    flags = world.get('flags') or {}
    wtypes = set(combat.get('weapon_types') or [])

    def err(code, target, msg):
        issues.append(Issue('错误', code, target, msg))

    def warn(code, target, msg):
        issues.append(Issue('警告', code, target, msg))

    # ---- id 格式 ----
    for coll, prefix, label in (
            (chars, 'char', 'characters'), (looks, 'look', 'looks'), (assets, 'asset', 'assets'),
            (scenes, 'scene', 'scenes'), (facts, 'fact', 'facts'), (skills, 'skill', 'combat.skills'),
            (foes, 'foe', 'combat.foes'), (locations, 'place', 'world.locations'),
            (world.get('factions') or {}, 'faction', 'world.factions'),
            (flags, 'flag', 'world.flags')):
        for k in coll:
            if not k.startswith(prefix + ':') or not ID_RE.match(k):
                err('E-ID', k, f'{label} 的 id 要以 "{prefix}:" 开头，只用字母、数字和 . _ : -（例：{prefix}:ye-heng）')

    # ---- 角色 ----
    alias_owner = {}
    for cid, c in chars.items():
        if not c.get('name'):
            err('E-CHAR-NAME', cid, '缺 name')
        bible = c.get('bible')
        if bible and not abspath(base, bible).exists():
            err('E-BIBLE-PATH', cid, f'bible 指向的文件不存在：{bible}')
        for lid in c.get('looks', []):
            if lid not in looks:
                err('E-CHAR-LOOK', cid, f'looks 里列的 {lid} 在 looks 里没有定义')
        keys = [c.get('name', '')] + list(c.get('aliases', []))
        for k in keys:
            nk = _norm(k)
            if not nk:
                continue
            if nk in alias_owner and alias_owner[nk] != cid:
                warn('W-ALIAS-DUP', cid, f'名字或别名“{k}”和 {alias_owner[nk]} 撞了')
            else:
                alias_owner[nk] = cid

    # ---- 外观与母图 ----
    for lid, l in looks.items():
        cid = l.get('character')
        if cid not in chars:
            err('E-LOOK-CHAR', lid, f'character 指向不存在的角色 {cid}')
        elif lid not in chars[cid].get('looks', []):
            warn('W-LOOK-UNLISTED', lid, f'没写进 {cid} 的 looks 列表，查角色时会漏掉')
        masters = [aid for aid, a in assets_of_look(graph, lid) if a.get('role') == 'master']
        if not masters:
            err('E-CANON-NONE', lid, '这个外观没有 role=master 的母图')
        elif len(masters) > 1:
            err('E-CANON-MULTI', lid, '这个外观有不止一张母图：' + '、'.join(masters))
        cm = l.get('canon_master')
        if not cm:
            err('E-CANON-REF', lid, '缺 canon_master')
        elif cm not in assets:
            err('E-CANON-REF', lid, f'canon_master 指向不存在的素材 {cm}')
        else:
            a = assets[cm]
            if a.get('status') != 'active':
                err('E-CANON-STATUS', lid, f'母图 {cm} 的状态是 {a.get("status")}，不是 active')
            if a.get('look') != lid:
                err('E-CANON-MISMATCH', lid, f'母图 {cm} 的 look 写的是 {a.get("look")}')
        feats = l.get('features')
        if not feats:
            warn('W-LOOK-FEATURES', lid, '没写硬特征（身高、三围、发型、衣装、标志），brief 会缺内容')

    # ---- 素材 ----
    seen_paths = {}
    for aid, a in assets.items():
        st = a.get('status')
        if st not in STATUSES:
            err('E-STATUS', aid, f'status 只能是 {"／".join(STATUSES)}，现在是 {st!r}')
        role = a.get('role')
        if role not in ROLES:
            err('E-ROLE', aid, f'role 只能是 {"／".join(ROLES)}，现在是 {role!r}')
        if a.get('kind') and a['kind'] not in KINDS:
            err('E-KIND', aid, f'kind 不认识的 {a["kind"]}')
        if a.get('slot') and a['slot'] not in SLOTS:
            err('E-SLOT', aid, f'slot 不认识的 {a["slot"]}')
        cid = a.get('character')
        if cid and cid not in chars:
            err('E-ASSET-CHAR', aid, f'character 指向不存在的角色 {cid}')
        lid = a.get('look')
        if lid and lid not in looks:
            err('E-ASSET-LOOK', aid, f'look 指向不存在的外观 {lid}')
        if lid and cid and lid in looks and looks[lid].get('character') != cid:
            err('E-ASSET-LOOK', aid, f'look {lid} 属于 {looks[lid].get("character")}，不是 {cid}')
        p = a.get('path')
        if not p:
            err('E-PATH', aid, '缺 path')
        else:
            full = abspath(base, p)
            if not full.exists():
                err('E-PATH', aid, f'文件不存在：{p}')
            key = str(full)
            if key in seen_paths:
                warn('W-PATH-DUP', aid, f'和 {seen_paths[key]} 指向同一个文件：{p}')
            else:
                seen_paths[key] = aid
        df = a.get('derived_from')
        if df:
            if df not in assets:
                err('E-DERIVED-REF', aid, f'derived_from 指向不存在的素材 {df}')
            else:
                parent = assets[df]
                if parent.get('status') != 'active' and st == 'active':
                    err('E-DERIVED-STALE', aid,
                        f'是 active，但派生自 {df}（状态 {parent.get("status")}）——要么把它标成 stale，要么重新从现行母图派生')
        # 现行派生件必须能一路追到母图
        if st == 'active' and role == 'derived' and lid:
            master_id, _ = master_of(graph, lid)
            seen, cur = set(), df
            ok = False
            while cur and cur in assets and cur not in seen:
                seen.add(cur)
                if cur == master_id:
                    ok = True
                    break
                cur = assets[cur].get('derived_from')
            if not ok:
                warn('W-DERIVED-CHAIN', aid, f'是 active 的派生件，但追不到母图 {master_id}')

    # ---- 剧情与世界（第 2 期） ----
    for sid, sc in scenes.items():
        p = sc.get('place')
        if p and locations and p not in locations:
            err('E-SCENE-PLACE', sid, f'地点 {p} 没在 world.locations 登记')
        for p2 in sc.get('places') or []:
            if locations and p2 not in locations:
                err('E-SCENE-PLACE', sid, f'地点 {p2} 没在 world.locations 登记')
        for f in (sc.get('requires') or []) + (sc.get('fact_requires') or []) + (sc.get('skill_requires') or []):
            if flags and f not in flags:
                err('E-SCENE-FLAG', sid, f'前置标记 {f} 没在 world.flags 登记')
        for entry in sc.get('cast', []):
            cid, lid = entry.get('character'), entry.get('look')
            if not cid and not entry.get('actor'):
                err('E-SCENE-CAST', sid, 'cast 条目既没有 character 也没有 actor')
            if cid and cid not in chars:
                err('E-SCENE-CHAR', sid, f'cast 里的角色 {cid} 不存在')
            if lid and lid not in looks:
                err('E-SCENE-LOOK', sid, f'cast 里的外观 {lid} 不存在')
            elif lid and cid in chars and lid not in chars[cid].get('looks', []):
                err('E-SCENE-LOOK', sid, f'外观 {lid} 不属于 {cid}')
            exprs = entry.get('expr') or []
            if lid and lid in looks and exprs:
                allowed = set(looks[lid].get('expressions', []))
                if allowed:
                    bad = [e for e in exprs if e not in allowed]
                    if bad:
                        err('E-SCENE-EXPR', sid, f'{lid} 没有这些表情：' + '、'.join(bad))
        for f in sc.get('facts', []) or []:
            if facts and f not in facts:
                err('E-SCENE-FACT', sid, f'引用了不存在的事实 {f}')

    # ---- 战斗与数值（第 3 期） ----
    for kid, k in skills.items():
        for o in k.get('owners') or []:
            if o not in chars:
                err('E-COMBAT-OWNER', kid, f'owners 里的角色 {o} 不存在')
        icon = k.get('icon_sheet')
        if icon and icon not in assets:
            err('E-COMBAT-ICON', kid, f'icon_sheet 指向不存在的素材 {icon}')
        vfx = k.get('vfx')
        if vfx and vfx not in assets:
            err('E-COMBAT-VFX', kid, f'vfx 指向不存在的素材 {vfx}')
        if wtypes and k.get('type') and k['type'] not in wtypes:
            warn('W-COMBAT-TYPE', kid, f'招式类型 {k["type"]} 不在 WTYPES 里')
        sref = k.get('unlock_scene')
        if sref and sref not in scenes:
            err('E-COMBAT-SCENE', kid, f'unlock_scene 指向不存在的场次 {sref}')
        cid = k.get('character')
        if cid and cid not in chars:
            err('E-COMBAT-CHAR', kid, f'character 指向不存在的角色 {cid}')
    for fid, f in foes.items():
        for w in f.get('weak') or []:
            if wtypes and w not in wtypes:
                warn('W-FOE-TYPE', fid, f'弱点 {w} 不在 WTYPES 里')
    for cid, c in chars.items():
        for s in (c.get('combat') or {}).get('skills') or []:
            if s not in skills:
                err('E-COMBAT-SKILL', cid, f'角色武学里的 {s} 在 combat.skills 里没有定义')

    # ---- 规则映射 ----
    if rules is not None:
        for slot, ids in (graph.get('rules') or {}).get('by_slot', {}).items():
            for rid in ids:
                if rid not in rules:
                    err('E-RULE-REF', f'rules.by_slot.{slot}', f'规则 {rid} 在 rules.json 里不存在')
                elif rules[rid].get('status') not in (None, '现行'):
                    warn('W-RULE-STATUS', rid, f'规则状态是 {rules[rid].get("status")}，不是现行')

    issues.sort(key=lambda i: (i.level != '错误', i.code, i.target))
    return issues


def summary(graph):
    st = {'active': 0, 'stale': 0, 'archived': 0}
    for a in graph.get('assets', {}).values():
        st[a.get('status')] = st.get(a.get('status'), 0) + 1
    combat = graph.get('combat') or {}
    world = graph.get('world') or {}
    return {
        'characters': len(graph.get('characters', {})),
        'looks': len(graph.get('looks', {})),
        'assets': len(graph.get('assets', {})),
        'assets_by_status': st,
        'scenes': len(graph.get('scenes', {})),
        'facts': len(graph.get('facts', {})),
        'flags': len(world.get('flags', {})),
        'locations': len(world.get('locations', {})),
        'skills': len(combat.get('skills', {})),
        'foes': len(combat.get('foes', {})),
    }
