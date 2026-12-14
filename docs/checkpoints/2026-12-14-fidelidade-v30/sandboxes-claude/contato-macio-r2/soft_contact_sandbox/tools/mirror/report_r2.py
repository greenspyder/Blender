"""Relatório da rodada 2 (espelho): results/mirror/REPORT_R2.md + figuras."""
import json, os, hashlib
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')); OUT = os.path.join(ROOT, 'results', 'mirror')
crit = json.load(open(os.path.join(ROOT, 'criteria', 'criteria.json')))['contact']
sha2 = hashlib.sha256(open(os.path.join(ROOT, 'criteria', 'criteria_r2.json'), 'rb').read()).hexdigest()
plt.rcParams.update({'font.size': 10, 'axes.spines.top': False, 'axes.spines.right': False, 'axes.grid': True, 'grid.color': '#e6e6e6', 'lines.linewidth': 2})
COL = {'R2A': '#f47230', 'R2C': '#257de0', 'R2C_noact': '#00b894'}
def load(f): return json.load(open(os.path.join(OUT, f)))
sets = [('R2A (Le=2.0w)', 3, load('contact_L3_r2_Le2.00_summary.json'), 'R2A'),
        ('R2C', 3, load('contact_L3_r2C_summary.json'), 'R2C'), ('R2C_noact', 3, load('contact_L3_r2C_summary.json'), 'R2C_noact'),
        ('R2C (nível 4)', 4, load('contact_L4_r2C_summary.json'), 'R2C')]
L = ['# Rodada 2 — espelho Python/C (NÃO é medição do Godot)\n', f'criteria_r2.json sha256 `{sha2}` · limiares de criteria.json inalterados\n',
     '| config | D | reprovações (letra) | folga mín/r | afund. máx/r | canal mín/D | volume máx | interpen./R0 | recuperação máx (s) | limite jiggle |', '|---|---|---|---|---|---|---|---|---|---|']
c5rows = []; per = {}
for name, lvl, d, m in sets:
    rs = [r for r in d['runs'] if r['method'] == m]
    for r in rs:
        s = r['summary']; g = [s[k] for k in s if k.startswith('v')]
        row = dict(cl=min(x['clearance_min_over_r'] for x in g), cr=max(x['crater_max_over_r'] for x in g), cn=min(x['canal_open_min_over_D'] for x in g),
                   vo=max(x['volume_rel_err_max'] for x in g + [s['free']]), ip=max(x['interpen_max_over_R0'] for x in g + [s['free']]), rec=s['recovery_max_s'])
        per.setdefault(name, []).append((r['D'], row))
        L.append(f"| {name} | {r['D']} | {len(r['fails'])}: {'; '.join(r['fails'][:4])} | {row['cl']:.3f} | {row['cr']:.3f} | {row['cn']:.3f} | {row['vo']:.4f} | {row['ip']:.4f} | {row['rec']:.3f} | {s['clamp_hits']} |")
    Ds = np.array([r['D'] for r in rs]); G = np.array([r['summary']['gap_hold_mid_mean'] for r in rs])
    a, b = np.polyfit(Ds, G, 1); p = a * Ds + b; r2 = 1 - ((G - p) ** 2).sum() / ((G - G.mean()) ** 2).sum()
    ok = r2 >= crit['C5_proportionality_r2_min'] and crit['C5_proportionality_slope_range'][0] <= a <= crit['C5_proportionality_slope_range'][1]
    c5rows.append(f'- {name}: largura = {a:.3f}·D + {b:.4f}, R² = {r2:.4f} → C5 {"PASSA" if ok else "REPROVA (inclinação < 1.0)"}')
L += ['\n### C5 (proporcionalidade, avaliado entre diâmetros)\n'] + c5rows
sw = load('r2_sweep.json')
L += ['\n### R2S — varredura do alcance (pior caso sobre D e velocidade)\n', '| nível | Le/w | folga mín/r | afund. máx/r | score min(m1,m2) | recuperação máx (s) |', '|---|---|---|---|---|---|']
for r in sw['rows']:
    L.append(f"| {r['level']} | {r['Le_rel']:.2f} | {r['clearance_min']:.3f} | {r['crater_max']:.3f} | {r['score']:.3f} | {r['recovery_max']:.3f} |")
L.append(f"\nÓtimo pela regra pré-registrada (nível 3): **Le = {sw['optimum_L3']['Le_rel']:.2f}·w**")
# salto por quadro (diagnóstico, não critério)
L += ['\n### Diagnóstico (não é critério): maior salto por quadro do deslocamento máximo (unidades) vs passo do objeto\n', '| config | D | v=0.1 | v=0.5 | v=2.0 |', '|---|---|---|---|---|']
for m in ('R2C', 'R2C_noact'):
    for D in (0.02, 0.06, 0.12):
        z = np.load(os.path.join(OUT, f'contact_L3_r2C_{m}_D{D:.3f}.npz')); md = z['maxdisp'] * D / 2; sp = z['speed']; dd = np.abs(np.diff(md))
        L.append(f"| {m} | {D} | " + ' | '.join(f"{dd[sp[1:] == v].max():.4f} (obj {v/60:.4f})" for v in (0.1, 0.5, 2.0)) + ' |')
b = [json.loads(l) for l in open(os.path.join(OUT, 'bench_x86_r2.jsonl'))]
med = {k: float(np.median([x[k] for x in b])) for k in b[0] if k != 'sink'}
L += ['\n### Custo CPU (C escalar -O2, Xeon 2.1 GHz, mediana de 3)\n', '| laço | medido | por quadro e região | estimativa mobile ×6 |', '|---|---|---|---|']
L.append(f"| campo completo R2C por vértice (shader-equivalente) | {med['contact_full_ns_per_vertex']:.1f} ns | {med['contact_full_ns_per_vertex']*642/1000:.1f} µs (642 v) | {6*med['contact_full_ns_per_vertex']*642/1e6:.3f} ms |")
L.append(f"| estimativa de volume (costura, 407 v) | {med['volume_estimate_ns_per_seam_vertex']:.1f} ns/v | {med['volume_estimate_ns_per_seam_vertex']*407/1000:.1f} µs | {6*med['volume_estimate_ns_per_seam_vertex']*407/1e6:.3f} ms |")
L.append(f"| ativação por proximidade (costura, 407 v) | {med['activation_gap_ns_per_seam_vertex']:.1f} ns/v | {med['activation_gap_ns_per_seam_vertex']*407/1000:.1f} µs | {6*med['activation_gap_ns_per_seam_vertex']*407/1e6:.4f} ms |")
L.append(f"| amplitude cúbica (O(1)) | {med['cubic_amp_ns_per_region']:.1f} ns/região | — | desprezível |")
open(os.path.join(OUT, 'REPORT_R2.md'), 'w').write('\n'.join(L) + '\n')
fig, axs = plt.subplots(1, 2, figsize=(10, 3.6))
for name in ('R2A (Le=2.0w)', 'R2C', 'R2C_noact'):
    m = name.split(' ')[0]; xs = [d for d, _ in per[name]]
    axs[0].plot(xs, [100 * r['vo'] for _, r in per[name]], 'o-', color=COL[m], label=name, markersize=6)
    axs[1].plot(xs, [min(r['rec'], 1.5) for _, r in per[name]], 'o-', color=COL[m], label=name, markersize=6)
axs[0].axhline(2.0, color='#191919', lw=1, ls=':', label='limiar C7'); axs[0].set_ylabel('erro de volume máx (%)'); axs[0].set_title('Volume', loc='left')
axs[1].axhline(0.5, color='#191919', lw=1, ls=':', label='limiar C6'); axs[1].set_ylabel('recuperação máx (s; ∞ desenhado em 1.5)'); axs[1].set_title('Retorno ao repouso', loc='left')
for ax in axs: ax.set_xlabel('diâmetro do objeto D'); ax.legend(frameon=False, fontsize=8)
fig.tight_layout(); fig.savefig(os.path.join(OUT, 'fig_r2_volume_recuperacao.png'), dpi=130)
print('ok')
