"""Gera results/*.png a partir dos CSVs de referência. Uso: python3 tools/plot.py"""
import csv, os
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
COL = ['#257de0', '#f47230', '#00b894', '#f2a600']   # paleta validada (dataviz), ordem fixa
STY = ['-', '--', '-.', ':']

def load(name):
    rows = list(csv.DictReader(open(os.path.join(ROOT, 'results', name))))
    return rows

def series(rows, cfg, key):
    pts = [(float(r['angle']), float(r[key])) for r in rows if r['config'] == cfg]
    return [p[0] for p in pts], [p[1] for p in pts]

def panel(ax, rows, cfgs, labels, key, ylabel, title, ylim=None):
    for i, (c, lab) in enumerate(zip(cfgs, labels)):
        x, y = series(rows, c, key)
        ax.plot(x, y, STY[i], color=COL[i], lw=2, label=lab)
    ax.set_title(title, fontsize=11, loc='left', color='#222')
    ax.set_xlabel('ângulo (°)'); ax.set_ylabel(ylabel)
    if ylim: ax.set_ylim(*ylim)
    ax.grid(color='#e6e6e6', lw=0.8); ax.set_axisbelow(True)
    for s in ('top', 'right'): ax.spines[s].set_visible(False)
    for s in ('left', 'bottom'): ax.spines[s].set_color('#999')
    ax.tick_params(colors='#555')

def figure(fname, rows, cfgs, labels, title):
    fig, axs = plt.subplots(1, 2, figsize=(11, 4.2), dpi=110)
    panel(axs[0], rows, cfgs, labels, 'vol_region', 'volume relativo da região (1,0 = repouso)', 'Volume', (0.45, 1.08))
    axs[0].axhspan(0.98, 1.02, color='#000', alpha=0.06, lw=0)
    axs[0].text(2, 1.025, 'tolerância ±2%', fontsize=8, color='#555')
    panel(axs[1], rows, cfgs, labels, 'dihedral_max', 'diedro máx. entre faces vizinhas (°)', 'Vinco (diedro máximo)', (0, 185))
    axs[0].legend(frameon=False, fontsize=9, loc='lower left')
    fig.suptitle(title, x=0.01, ha='left', fontsize=12)
    fig.tight_layout()
    fig.savefig(os.path.join(ROOT, 'results', fname))
    print('ok', fname)

figure('twist.png', load('reference_twist.csv'),
       ['lbs', 'dqs', 'twist_bones_3', 'twist_bones_3_scaled'],
       ['LBS puro', 'DQS', 'LBS + 3 twist bones', '3 twist bones + escala radial'],
       'Torção do punho — zona de torção do antebraço')
figure('bend.png', load('reference_bend.csv'),
       ['lbs', 'dqs', 'helper_rot_only', 'helper_curve'],
       ['LBS puro', 'DQS', 'helper só rotação 50%', 'helper (curva: rot+empurrão+escala)'],
       'Dobra do cotovelo — região do cotovelo')
