#!/usr/bin/env python3
"""Gera metricas.json + manifesto.json (sha256 integrais conferidos)."""
import json, hashlib
from pathlib import Path
HERE = Path(__file__).resolve().parent
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
build = json.loads((HERE/'metricas_build_v7.json').read_text())
maxloc = json.loads((HERE/'max_local.json').read_text()) if (HERE/'max_local.json').exists() else {}
probe = json.loads((HERE/'probe_godot.json').read_text()) if (HERE/'probe_godot.json').exists() else {}
probe_resumo = {}
for var, poses in probe.items():
    probe_resumo[var] = {}
    for pose, e in poses.items():
        hidden = e.get('hidden', [])
        probe_resumo[var][pose] = {
            'hidden_total': len(hidden),
            'hidden_body_010': [h for h in hidden if h.startswith('body_010')],
            'hidden_dress_panties': [h for h in hidden if h.startswith(('dress_001','panties_001'))],
        }
metricas = {
 'clausula': CLAUSE,
 'base_v6_relatorio_sha256': sha(HERE.parent/'barriga-umbigo-v6-2026-12-14'/'RELATORIO.md'),
 'variantes_v7': build,
 'max_local': maxloc,
 'probe_resumo': probe_resumo,
 'renders_png': len(list((HERE/'renders').glob('*.png'))),
 'renders_y_diagy_png': len(list((HERE/'renders').glob('y*.png')))+len(list((HERE/'renders').glob('diag_y*.png'))),
 'sheets': sorted(p.name for p in (HERE/'sheets').glob('*.png')),
}
(HERE/'metricas.json').write_text(json.dumps(metricas, indent=1, ensure_ascii=False))
files = []
for rel in ['RELATORIO.md','metricas.json','metricas_build_v7.json','max_local.json',
            'probe_godot.json','build_v7.py','make_sheets.py','finalizar.py','glblib.py',
            'run_godot.sh','run_resume.sh','proj/render.gd','proj/yD.glb','proj/yE.glb']:
    p = HERE/rel
    if p.exists(): files.append({'path': str(p), 'bytes': p.stat().st_size, 'sha256': sha(p)})
for p in sorted((HERE/'sheets').glob('*.png')):
    files.append({'path': str(p), 'bytes': p.stat().st_size, 'sha256': sha(p)})
for p in sorted((HERE/'renders').glob('*.png')):
    files.append({'path': str(p), 'bytes': p.stat().st_size, 'sha256': sha(p)})
manifesto = {'clausula': CLAUSE, 'scratch': str(HERE), 'arquivos': files,
             'nota': 'sha256 integrais conferidos em disco na geracao; checkpoint commitavel, nao commitado'}
(HERE/'manifesto.json').write_text(json.dumps(manifesto, indent=1, ensure_ascii=False))
bad = [f['path'] for f in files if sha(f['path']) != f['sha256']]
print('arquivos', len(files), 'divergentes', bad)
print('renders', metricas['renders_png'], 'y/diag_y', metricas['renders_y_diagy_png'], 'sheets', metricas['sheets'])
