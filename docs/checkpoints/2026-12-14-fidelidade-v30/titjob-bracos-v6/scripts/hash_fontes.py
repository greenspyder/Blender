import hashlib, json, os
files = ['../titjob-bracos-v5-2026-12-14/RELATORIO.md',
         '../titjob-bracos-v5-2026-12-14/sheets/folha_v30_bracos_v5.png',
         '../titjob-bracos-v5-2026-12-14/MANIFESTO.sha256',
         'proj/cage_O20_taper.glb', 'proj/penis_hibana.glb', 'REFERENCIAS.md']
out = {f: hashlib.sha256(open(f, 'rb').read()).hexdigest() for f in files}
out['esperado_v5_relatorio'] = '18c7c5069155e55c80603bd9b23124fdc112484fe77b52d974b2477263417639'
out['esperado_v5_folha_v30'] = '6c7e53a04c0f81c255f57762e6976a0dccd7b0cd2e8a127d019068d7cbade488'
assert out[files[0]] == out['esperado_v5_relatorio'], 'RELATORIO v5 divergiu'
assert out[files[1]] == out['esperado_v5_folha_v30'], 'folha v5 divergiu'
os.makedirs('out', exist_ok=True)
json.dump(out, open('out/fontes.json', 'w'), indent=1)
print(json.dumps(out, indent=1))
