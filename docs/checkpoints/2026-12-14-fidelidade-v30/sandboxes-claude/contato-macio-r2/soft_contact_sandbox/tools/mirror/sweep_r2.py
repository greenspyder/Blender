"""Fronteira afundamento x penetração da varredura R2S e ótimo pela regra pré-registrada (criteria_r2.json)."""
import json, os
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..')); OUT = os.path.join(ROOT, 'results', 'mirror')
rows = []
for lvl in (3, 4):
    for le in ('2.00', '1.75', '1.50', '1.25', '1.00', '0.75'):
        p = os.path.join(OUT, f'contact_L{lvl}_r2_Le{le}_summary.json')
        if not os.path.exists(p):
            continue
        d = json.load(open(p))
        cl = min(min(r['summary'][g]['clearance_min_over_r'] for g in r['summary'] if g.startswith('v')) for r in d['runs'])
        cr = max(max(r['summary'][g]['crater_max_over_r'] for g in r['summary'] if g.startswith('v')) for r in d['runs'])
        rec = max(r['summary']['recovery_max_s'] for r in d['runs'])
        m1 = cl + 0.05; m2 = 0.25 - cr
        rows.append(dict(level=lvl, Le_rel=float(le), clearance_min=cl, crater_max=cr, m1=m1, m2=m2, score=min(m1, m2), recovery_max=rec,
                         fails=sum(len(r['fails']) for r in d['runs'])))
l3 = [r for r in rows if r['level'] == 3]
best = max(l3, key=lambda r: (r['score'], r['Le_rel']))
json.dump(dict(rows=rows, optimum_L3=best), open(os.path.join(OUT, 'r2_sweep.json'), 'w'), indent=1)
fig, ax = plt.subplots(figsize=(6, 3.8))
for lvl, col in ((3, '#257de0'), (4, '#f47230')):
    rr = sorted([r for r in rows if r['level'] == lvl], key=lambda r: r['Le_rel'])
    ax.plot([r['crater_max'] for r in rr], [r['clearance_min'] for r in rr], 'o-', color=col, label=f'malha nível {lvl}', markersize=6)
    for r in rr:
        ax.annotate(f"Le={r['Le_rel']:.2f}w", (r['crater_max'], r['clearance_min']), textcoords='offset points', xytext=(6, -4), fontsize=8, color='#555555')
ax.axhline(-0.05, color='#191919', lw=1, ls=':', label='limiar C1 (folga)'); ax.axvline(0.25, color='#191919', lw=1, ls='--', label='limiar C2 (afundamento)')
ax.set_xlabel('afundamento máx / r (pior D e velocidade)'); ax.set_ylabel('folga mín / r (pior caso)')
ax.set_title('Fronteira afundamento × penetração (R2S)', loc='left'); ax.legend(frameon=False, fontsize=8, loc='lower right')
fig.tight_layout(); fig.savefig(os.path.join(OUT, 'fig_r2_fronteira.png'), dpi=130)
for r in rows: print(r)
print('OTIMO L3:', best['Le_rel'])
