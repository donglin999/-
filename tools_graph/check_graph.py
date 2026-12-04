#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""校验知识图谱：路径、母图、版本血缘、剧情与战斗引用、规则映射。

用法：
  python3 xiaojianghu/tools_graph/check_graph.py [--graph 路径] [--strict] [--json] [--quiet]

退出码：0 = 通过（--strict 时警告也算不通过）；1 = 有错误；2 = 图谱读不出来。
接入自测：xiaojianghu-godot/tools/selftest.py 每次全套自测会跑本脚本。
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import graph as G  # noqa: E402


def main():
    ap = argparse.ArgumentParser(description='校验知识图谱')
    ap.add_argument('--graph', help='graph.json 路径（默认从本文件往上找）')
    ap.add_argument('--strict', action='store_true', help='警告也算不通过')
    ap.add_argument('--json', action='store_true', help='输出 JSON')
    ap.add_argument('--quiet', action='store_true', help='只报问题，不报统计')
    a = ap.parse_args()

    try:
        g, base = G.load(a.graph)
    except (FileNotFoundError, json.JSONDecodeError) as e:
        print(f'读不出图谱：{e}', file=sys.stderr)
        return 2

    rules = G.load_rules(a.graph)
    issues = G.validate(g, base, rules)
    errors = [i for i in issues if i.level == '错误']
    warns = [i for i in issues if i.level == '警告']
    ok = not errors and (not warns or not a.strict)

    if a.json:
        print(json.dumps({'ok': ok, 'summary': G.summary(g),
                          'issues': [i.as_dict() for i in issues]}, ensure_ascii=False, indent=1))
    else:
        for i in issues:
            print(str(i))
        if not a.quiet:
            s = G.summary(g)
            st = s['assets_by_status']
            print(f"图谱：角色 {s['characters']}、外观 {s['looks']}、素材 {s['assets']}"
                  f"（现用 {st.get('active', 0)}／过时 {st.get('stale', 0)}／归档 {st.get('archived', 0)}）、"
                  f"场次 {s['scenes']}、地点 {s['locations']}、事实 {s['facts']}、标记 {s['flags']}、"
                  f"招式 {s['skills']}、敌人 {s['foes']}")
            if rules is None:
                print('（没读到 rules.json，规则映射这一项没查）')
        print('通过' if ok else ('有警告（--strict 下不算通过）' if not errors else f'不通过：{len(errors)} 条错误、{len(warns)} 条警告'))
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main())
