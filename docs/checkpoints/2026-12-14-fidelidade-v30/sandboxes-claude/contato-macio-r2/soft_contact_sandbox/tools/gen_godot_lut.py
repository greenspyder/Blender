"""Regenera generated/joint_lut.gd a partir de results/mirror/joint_lut.json."""
import json, os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
d = json.load(open(os.path.join(ROOT, 'results', 'mirror', 'joint_lut.json')))
th = ', '.join(f'{x:.1f}' for x in d['theta_deg']); ep = ', '.join(f'{x:.9f}' for x in d['eps'])
src = open(os.path.join(ROOT, 'generated', 'joint_lut.gd')).read()
import re
src = re.sub(r'const THETA_DEG: Array = \[.*?\]', f'const THETA_DEG: Array = [{th}]', src)
src = re.sub(r'const EPS: Array = \[.*?\]', f'const EPS: Array = [{ep}]', src)
open(os.path.join(ROOT, 'generated', 'joint_lut.gd'), 'w').write(src)
print('ok')
