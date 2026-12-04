#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""知识图谱工具的自测：python3 xiaojianghu/tools_graph/test_graph.py

覆盖：路径、母图唯一性、版本血缘、剧情／战斗引用、规则映射、别名查询、
brief.py 与 check_graph.py 的命令行行为、imggen.py 的旧图拦截。
"""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent / 'tools_common'))
import graph as G  # noqa: E402

PNG_1x1 = bytes.fromhex(
    '89504e470d0a1a0a0000000d494844520000000100000001080600000'
    '01f15c4890000000a49444154789c63000100000500010d0a2db40000'
    '000049454e44ae426082')


def base_graph():
    return {
        'schema': 'xiaojianghu-graph/1',
        'version': 'test',
        'path_base': '../../..',
        'rules': {'by_slot': {'portrait': ['R-x-01']}},
        'characters': {
            'char:a': {'name': '甲', 'aliases': ['a', 'jia'], 'looks': ['look:a:opening']},
            'char:b': {'name': '乙', 'aliases': ['b'], 'looks': []},
        },
        'looks': {
            'look:a:opening': {
                'character': 'char:a', 'stage': 'opening',
                'canon_master': 'asset:a.opening.v1',
                'expressions': ['normal', 'smile'],
                'features': {'height_cm': 160, 'measurements': {'bust': 90, 'waist': 60, 'hip': 90},
                             'hair': '黑发', 'outfit': '灰衣'},
            },
        },
        'assets': {
            'asset:a.opening.v1': {
                'path': 'xiaojianghu-godot/a.png', 'kind': 'portrait', 'slot': 'portrait',
                'role': 'master', 'status': 'active', 'character': 'char:a',
                'look': 'look:a:opening', 'version': 'v1',
            },
            'asset:a.opening.old': {
                'path': 'xiaojianghu-godot/old.png', 'kind': 'portrait', 'slot': 'portrait',
                'role': 'reference', 'status': 'archived', 'character': 'char:a',
                'look': 'look:a:opening', 'version': 'v0',
            },
        },
        'scenes': {},
        'combat': {},
    }


class Fixture(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        (self.root / 'xiaojianghu/docs/graph').mkdir(parents=True)
        (self.root / 'xiaojianghu-godot').mkdir()
        for n in ('a.png', 'b.png', 'old.png', 'new.png'):
            (self.root / 'xiaojianghu-godot' / n).write_bytes(PNG_1x1)
        self.graph_path = self.root / 'xiaojianghu/docs/graph/graph.json'
        self.write(base_graph())

    def tearDown(self):
        self.tmp.cleanup()

    def write(self, g):
        self.graph_path.write_text(json.dumps(g, ensure_ascii=False), encoding='utf-8')
        return g

    def codes(self, g=None, rules=None):
        g = g or json.loads(self.graph_path.read_text(encoding='utf-8'))
        return [(i.code, i.level) for i in G.validate(g, self.root, rules)]

    def assertOnlyErrors(self, codes, allowed):
        bad = [c for c in codes if c[0] not in allowed]
        self.assertEqual(bad, [], f'出现了意料之外的问题：{bad}')


class TestValidate(Fixture):
    def test_valid_graph_passes(self):
        self.assertEqual([c for c in self.codes() if c[1] == '错误'], [])

    def test_missing_file(self):
        g = base_graph()
        g['assets']['asset:a.opening.v1']['path'] = 'xiaojianghu-godot/没有这张.png'
        self.write(g)
        self.assertIn(('E-PATH', '错误'), self.codes(g))

    def test_two_masters(self):
        g = base_graph()
        g['assets']['asset:a.opening.v2'] = dict(g['assets']['asset:a.opening.v1'],
                                                 path='xiaojianghu-godot/b.png', version='v2')
        self.write(g)
        self.assertIn(('E-CANON-MULTI', '错误'), self.codes(g))

    def test_no_master(self):
        g = base_graph()
        g['assets']['asset:a.opening.v1']['role'] = 'reference'
        self.write(g)
        self.assertIn(('E-CANON-NONE', '错误'), self.codes(g))

    def test_canon_not_active(self):
        g = base_graph()
        g['assets']['asset:a.opening.v1']['status'] = 'stale'
        self.write(g)
        codes = self.codes(g)
        self.assertIn(('E-CANON-STATUS', '错误'), codes)

    def test_active_derived_from_archived(self):
        g = base_graph()
        g['assets']['asset:a.expr.v1'] = {
            'path': 'xiaojianghu-godot/new.png', 'kind': 'expression', 'slot': 'expression',
            'role': 'derived', 'status': 'active', 'character': 'char:a',
            'look': 'look:a:opening', 'version': 'v1', 'derived_from': 'asset:a.opening.old',
        }
        self.write(g)
        self.assertIn(('E-DERIVED-STALE', '错误'), self.codes(g))

    def test_derived_from_master_ok(self):
        g = base_graph()
        g['assets']['asset:a.expr.v1'] = {
            'path': 'xiaojianghu-godot/new.png', 'kind': 'expression', 'slot': 'expression',
            'role': 'derived', 'status': 'active', 'character': 'char:a',
            'look': 'look:a:opening', 'version': 'v1', 'derived_from': 'asset:a.opening.v1',
        }
        self.write(g)
        self.assertEqual([c for c in self.codes(g) if c[1] == '错误'], [])

    def test_character_look_missing(self):
        g = base_graph()
        g['characters']['char:a']['looks'].append('look:a:none')
        self.write(g)
        self.assertIn(('E-CHAR-LOOK', '错误'), self.codes(g))

    def test_alias_collision_is_warning(self):
        g = base_graph()
        g['characters']['char:b']['aliases'] = ['jia']
        self.write(g)
        codes = self.codes(g)
        self.assertIn(('W-ALIAS-DUP', '警告'), codes)
        self.assertNotIn('错误', [lvl for _, lvl in codes])

    def test_bad_id(self):
        g = base_graph()
        g['characters']['甲'] = {'name': '甲二', 'looks': []}
        self.write(g)
        self.assertIn(('E-ID', '错误'), self.codes(g))

    def test_scene_refs(self):
        g = base_graph()
        g['scenes']['scene:s1'] = {'cast': [
            {'character': 'char:a', 'look': 'look:a:opening', 'expr': ['normal', '生气']},
            {'character': 'char:不存在', 'look': 'look:a:opening'},
        ]}
        self.write(g)
        codes = self.codes(g)
        self.assertIn(('E-SCENE-CHAR', '错误'), codes)
        self.assertIn(('E-SCENE-EXPR', '错误'), codes)

    def test_combat_refs(self):
        g = base_graph()
        g['combat'] = {'skills': {'skill:a.hit': {
            'character': 'char:a', 'icon_sheet': 'asset:没有', 'vfx': 'asset:a.opening.v1',
            'owners': ['char:没有'], 'unlock_scene': 'scene:没有'}}}
        self.write(g)
        codes = self.codes(g)
        self.assertIn(('E-COMBAT-ICON', '错误'), codes)
        self.assertIn(('E-COMBAT-OWNER', '错误'), codes)
        self.assertIn(('E-COMBAT-SCENE', '错误'), codes)

    def test_character_combat_skill_missing(self):
        g = base_graph()
        g['characters']['char:a']['combat'] = {'skills': ['skill:没有']}
        self.write(g)
        self.assertIn(('E-COMBAT-SKILL', '错误'), self.codes(g))

    def test_scene_place_and_flags(self):
        g = base_graph()
        g['world'] = {'locations': {'place:kitchen': {'label': '灶房'}},
                      'flags': {'flag:seen': {'used_in': ['scene:s1']}}}
        g['scenes']['scene:s1'] = {'place': 'place:porch', 'cast': [{'actor': 'goose'}],
                                   'requires': ['flag:没登记']}
        self.write(g)
        codes = self.codes(g)
        self.assertIn(('E-SCENE-PLACE', '错误'), codes)
        self.assertIn(('E-SCENE-FLAG', '错误'), codes)
        # 只有 actor 的 cast（鹅这类不是人物）不算错
        self.assertNotIn(('E-SCENE-CAST', '错误'), codes)
        g['scenes']['scene:s1']['place'] = 'place:kitchen'
        g['scenes']['scene:s1']['requires'] = ['flag:seen']
        self.write(g)
        self.assertEqual([c for c in self.codes(g) if c[1] == '错误'], [])

    def test_rule_refs(self):
        g = base_graph()
        g['rules']['by_slot']['portrait'] = ['R-x-01', 'R-不存在']
        self.write(g)
        rules = {'R-x-01': {'id': 'R-x-01', 'status': '现行'}}
        self.assertIn(('E-RULE-REF', '错误'), self.codes(g, rules))
        g['rules']['by_slot']['portrait'] = ['R-x-01']
        self.write(g)
        self.assertEqual([c for c in self.codes(g, rules) if c[1] == '错误'], [])


class TestQuery(Fixture):
    def test_find_by_alias_and_id(self):
        g, _ = G.load(self.graph_path)
        for key in ('甲', 'a', 'jia', 'char:a', 'A'):
            cid, c = G.find_character(g, key)
            self.assertEqual(cid, 'char:a', key)
        self.assertEqual(G.find_character(g, '查无此人'), (None, None))

    def test_pick_look_and_master(self):
        g, _ = G.load(self.graph_path)
        lid = G.pick_look(g, 'char:a')
        self.assertEqual(lid, 'look:a:opening')
        aid, a = G.master_of(g, lid)
        self.assertEqual(aid, 'asset:a.opening.v1')
        self.assertEqual(a['status'], 'active')

    def test_png_size(self):
        self.assertEqual(G.png_size(self.root / 'xiaojianghu-godot/a.png'), (1, 1))

    def test_brief_cli(self):
        r = subprocess.run([sys.executable, str(HERE / 'brief.py'), 'jia', '--graph', str(self.graph_path)],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn('现行母图', r.stdout)
        self.assertIn('xiaojianghu-godot/a.png', r.stdout)
        self.assertIn('160', r.stdout)
        self.assertIn('R-x-01', r.stdout)
        self.assertIn('旧图', r.stdout)

    def test_brief_cli_unknown(self):
        r = subprocess.run([sys.executable, str(HERE / 'brief.py'), '查无此人', '--graph', str(self.graph_path)],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 2)
        self.assertIn('没有', r.stderr)

    def test_check_cli(self):
        r = subprocess.run([sys.executable, str(HERE / 'check_graph.py'), '--graph', str(self.graph_path), '--json'],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertTrue(json.loads(r.stdout)['ok'])

    def test_check_cli_fails_on_error(self):
        g = base_graph()
        g['assets']['asset:a.opening.v1']['path'] = 'xiaojianghu-godot/没有.png'
        self.write(g)
        r = subprocess.run([sys.executable, str(HERE / 'check_graph.py'), '--graph', str(self.graph_path)],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 1)
        self.assertIn('E-PATH', r.stdout)


class TestImggenGate(Fixture):
    def violations(self, ref):
        import imggen
        return imggen.graph_ref_violations([ref], str(self.graph_path))

    def test_stale_ref_blocked(self):
        bad = self.violations(str(self.root / 'xiaojianghu-godot/old.png'))
        self.assertEqual(len(bad), 1)
        self.assertEqual(bad[0][1], 'asset:a.opening.old')
        self.assertEqual(bad[0][3], 'xiaojianghu-godot/a.png')   # 给出现行母图

    def test_active_ref_allowed(self):
        self.assertEqual(self.violations(str(self.root / 'xiaojianghu-godot/a.png')), [])

    def test_unregistered_ref_allowed(self):
        (self.root / 'xiaojianghu-godot/other.png').write_bytes(PNG_1x1)
        self.assertEqual(self.violations(str(self.root / 'xiaojianghu-godot/other.png')), [])


class TestRealGraph(unittest.TestCase):
    """真图谱本身要过校验，主角色都要能查到母图。"""

    def test_repo_graph_passes(self):
        g, base = G.load(HERE.parent / 'docs/graph/graph.json')
        issues = G.validate(g, base, G.load_rules())
        self.assertEqual([str(i) for i in issues if i.level == '错误'], [])

    def test_main_cast_has_master(self):
        g, base = G.load(HERE.parent / 'docs/graph/graph.json')
        for key in ('萧白', '叶蘅', '岑霜', '沈雁回', '徐令仪', 'peizhigu'):
            cid, _ = G.find_character(g, key)
            self.assertTrue(cid, key)
            lid = G.pick_look(g, cid)
            if key == 'peizhigu':
                continue  # 裴知古还没有登记外观
            aid, a = G.master_of(g, lid)
            self.assertTrue(aid, key)
            self.assertTrue((base / a['path']).exists(), a['path'])

    def test_story_and_combat_layers_loaded(self):
        g, base = G.load(HERE.parent / 'docs/graph/graph.json')
        self.assertGreaterEqual(len(g.get('scenes') or {}), 100)
        self.assertGreaterEqual(len(g.get('facts') or {}), 50)
        self.assertGreaterEqual(len((g.get('combat') or {}).get('skills') or {}), 20)
        self.assertGreaterEqual(len((g.get('combat') or {}).get('foes') or {}), 4)
        # 场次里出现过的地点都要登记
        locs = set((g.get('world') or {}).get('locations') or {})
        for sid, sc in g['scenes'].items():
            if sc.get('place'):
                self.assertIn(sc['place'], locs, sid)


if __name__ == '__main__':
    unittest.main(verbosity=2)
