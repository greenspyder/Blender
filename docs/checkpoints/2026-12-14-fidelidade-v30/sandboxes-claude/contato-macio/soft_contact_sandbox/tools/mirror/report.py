"""Gera results/mirror/REPORT.md + gráficos PNG a partir dos resumos do espelho."""
import json, os
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
OUT = os.path.join(ROOT, 'results', 'mirror')
CRIT = json.load(open(os.path.join(ROOT, 'criteria', 'criteria.json')))
COL = {'B0': '#9c9c9c', 'B1': '#f47230', 'B2': '#f2a600', 'M_nb': '#00b894', 'M': '#257de0', 'M_ph': '#ee7fac',
       'LBS': '#f47230', 'DQS': '#f2a600', 'IMP': '#00b894', 'IMP_V': '#257de0', 'PSD': '#ee7fac'}
plt.rcParams.update({'font.size': 10, 'axes.spines.top': False, 'axes.spines.right': False, 'axes.grid': True,
                     'grid.color': '#e6e6e6', 'axes.edgecolor': '#9c9c9c', 'lines.linewidth': 2})


def contact():
    d = json.load(open(os.path.join(OUT, 'contact_L3_summary.json')))
    ph = json.load(open(os.path.join(OUT, 'contact_L3_posthoc_summary.json')))
    l4 = json.load(open(os.path.join(OUT, 'contact_L4_summary.json')))
    runs = d['runs']
    lines = ['## Contato (nível de malha 3, 642 vértices por massa)\n', f"criteria sha256 `{d['criteria_sha256']}`\n",
             '| método | D | reprovações (pela letra) | clearance mín/r | cratera máx/r | canal mín/D | vol. máx | interpen./R0 | recuperação máx (s) |',
             '|---|---|---|---|---|---|---|---|---|']
    for r in runs + l4['runs'] + ph['runs']:
        s = r['summary']; g = [s[k] for k in s if k.startswith('v')]
        cl = min(x['clearance_min_over_r'] for x in g); cr = max(x['crater_max_over_r'] for x in g)
        cn = min(x['canal_open_min_over_D'] for x in g); vo = max(x['volume_rel_err_max'] for x in g + [s['free']])
        ip = max(x['interpen_max_over_R0'] for x in g + [s['free']])
        tag = r['method'] + (' (L4)' if r in l4['runs'] else '') + (' (pós-hoc, Le=1w)' if r in ph['runs'] else '')
        lines.append(f"| {tag} | {r['D']} | {len(r['fails'])}: {'; '.join(r['fails'][:5])}{' …' if len(r['fails'])>5 else ''} | {cl:.3f} | {cr:.3f} | {cn:.3f} | {vo:.4f} | {ip:.4f} | {s['recovery_max_s']:.3f} |")
    # C5 proporcionalidade
    lines.append('\n### C5 — largura do canal (fase de segurar, raio y=0 z=0.07) vs diâmetro\n')
    c5 = CRIT['contact']
    fig, ax = plt.subplots(figsize=(6, 3.6))
    for m in ('M_nb', 'M'):
        Ds = np.array([r['D'] for r in runs if r['method'] == m]); G = np.array([r['summary']['gap_hold_mid_mean'] for r in runs if r['method'] == m])
        a, b = np.polyfit(Ds, G, 1); pred = a * Ds + b; r2 = 1 - ((G - pred) ** 2).sum() / ((G - G.mean()) ** 2).sum()
        ok = r2 >= c5['C5_proportionality_r2_min'] and c5['C5_proportionality_slope_range'][0] <= a <= c5['C5_proportionality_slope_range'][1]
        lines.append(f"- {m}: largura = {a:.3f}·D + {b:.4f}, R² = {r2:.4f} → C5 {'PASSA' if ok else 'REPROVA'} (exige R² ≥ {c5['C5_proportionality_r2_min']} e inclinação em {c5['C5_proportionality_slope_range']})")
        ax.plot(Ds, G, 'o-', color=COL[m], label=m + (' (sob M: idênticas)' if m == 'M_nb' else ''), markersize=6)
    ax.plot([0.02, 0.12], [0.02, 0.12], '--', color='#9c9c9c', linewidth=1, label='largura = D')
    ax.set_xlabel('diâmetro do objeto D'); ax.set_ylabel('largura do canal'); ax.legend(frameon=False)
    ax.set_title('Abertura lateral proporcional ao diâmetro', loc='left')
    fig.tight_layout(); fig.savefig(os.path.join(OUT, 'fig_canal_vs_D.png'), dpi=130); plt.close(fig)
    # cratera
    fig, ax = plt.subplots(figsize=(6, 3.6))
    for m in ('B1', 'B2', 'M_nb', 'M'):
        Ds = [r['D'] for r in runs if r['method'] == m]
        C = [max(r['summary'][k]['crater_max_over_r'] for k in r['summary'] if k.startswith('v')) for r in runs if r['method'] == m]
        ax.plot(Ds, C, 'o-', color=COL[m], label=m, markersize=6)
    ax.axhline(c5['C2_crater_depth_max_over_r'], color='#191919', linewidth=1, linestyle=':', label='limiar C2')
    ax.set_xlabel('diâmetro do objeto D'); ax.set_ylabel('afundamento máx / r'); ax.legend(frameon=False, ncol=3, loc='center left', bbox_to_anchor=(0.0, 0.62))
    ax.set_title('Afundamento ao longo da direção de avanço', loc='left')
    fig.tight_layout(); fig.savefig(os.path.join(OUT, 'fig_cratera.png'), dpi=130); plt.close(fig)
    # volume
    fig, ax = plt.subplots(figsize=(6, 3.6))
    for m in ('M_nb', 'M'):
        Ds = [r['D'] for r in runs if r['method'] == m]
        V = [100 * max(r['summary'][k]['volume_rel_err_max'] for k in r['summary'] if k.startswith('v') or k == 'free') for r in runs if r['method'] == m]
        ax.plot(Ds, V, 'o-', color=COL[m], label=m, markersize=6)
    ax.axhline(100 * c5['C7_volume_rel_err_max'], color='#191919', linewidth=1, linestyle=':', label='limiar C7')
    ax.set_xlabel('diâmetro do objeto D'); ax.set_ylabel('erro de volume máx (%)'); ax.legend(frameon=False)
    ax.set_title('Volume por massa: com e sem bojo', loc='left')
    fig.tight_layout(); fig.savefig(os.path.join(OUT, 'fig_volume.png'), dpi=130); plt.close(fig)
    return lines


def joint():
    d = json.load(open(os.path.join(OUT, 'joint_summary.json')))
    lines = ['\n## Silhueta (membro, 0→150→0°, 240 amostras)\n',
             '| topologia | método | reprovações | dev máx/R | 1º ângulo S1 | 1º ângulo S6 | dev/R 0-60° | 60-90° | 90-120° | 120-150° | flips máx | vol máx |',
             '|---|---|---|---|---|---|---|---|---|---|---|---|']
    for r in d['runs']:
        s = r['summary']; bt = s['by_theta']; ff = bt['first_fail_theta']
        fmt = lambda x: '—' if x is None else f'{x:.0f}°'
        lines.append(f"| {r['topo']} | {r['method']} | {len(r['fails'])} | {s['dev_max']:.3f} | {fmt(ff['S1'])} | {fmt(ff['S6'])} | "
                     + ' | '.join(f"{bt[k]['dev']:.3f}" for k in ('0-60', '60-90', '90-120', '120-150')) + f" | {s['flipped_max']} | {s['vol_max']:.3f} |")
    for topo in ('T4', 'T8'):
        fig, ax = plt.subplots(figsize=(6, 3.6))
        for m in ('LBS', 'DQS', 'PSD', 'IMP', 'IMP_V'):
            rec = np.load(os.path.join(OUT, f'joint_{m}_{topo}.npz'))
            th = rec['theta'][:41]; dv = rec['dev'][:41]  # primeiro meio-ciclo de subida 0->150 (t 0..5 s)
            o = np.argsort(th); ax.plot(th[o], dv[o], color=COL[m], label=m)
        ax.axhline(CRIT['silhouette']['S1_dev_max_over_R'], color='#191919', linewidth=1, linestyle=':', label='limiar S1')
        ax.set_yscale('log'); ax.set_xlabel('ângulo de dobra (graus)'); ax.set_ylabel('desvio máx da silhueta / R')
        ax.legend(frameon=False, ncol=3, fontsize=8); ax.set_title(f'Desvio da silhueta vs referência redonda ({topo})', loc='left')
        fig.tight_layout(); fig.savefig(os.path.join(OUT, f'fig_silhueta_{topo}.png'), dpi=130); plt.close(fig)
    return lines


def main():
    b = [json.loads(l) for l in open(os.path.join(OUT, 'bench_x86.jsonl'))]
    med = {k: float(np.median([x[k] for x in b])) for k in b[0] if k != 'sink'}
    L = ['# Relatório do espelho Python/C (NÃO é medição do Godot)\n'] + contact() + joint()
    L += ['\n## Custo (C escalar -O2, Xeon 2.1 GHz; mediana de 3)\n', '| laço | ns/vértice | 642 vért. (µs) | estimativa celular ×6 (ms) |', '|---|---|---|---|']
    for k, v in med.items():
        n = 407 if 'seam' in k else 642
        L.append(f'| {k} | {v:.1f} | {v*n/1000:.1f} | {6*v*n/1e6:.3f} |')
    open(os.path.join(OUT, 'REPORT.md'), 'w').write('\n'.join(L) + '\n')
    print('ok')


if __name__ == '__main__':
    main()
