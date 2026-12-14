#!/usr/bin/env python3
"""Gráfico de resumo da rodada (small multiples, um eixo por painel). Uso: python3 tools/plot_results.py [prefix]"""
import csv, sys, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
pre = sys.argv[1] if len(sys.argv) > 1 else "results/ref_"
S = list(csv.DictReader(open(pre + "ticks_smooth.csv"))); N = list(csv.DictReader(open(pre + "ticks_naive.csv")))
g = lambda R, k: [float(r[k]) for r in R]
t = g(S, "t"); C1, C2, INK, INK2 = "#257de0", "#e07b25", "#191919", "#666666"
fig, ax = plt.subplots(4, 1, figsize=(11, 10), sharex=True)
def style(a, title):
    a.set_title(title, loc="left", fontsize=10, color=INK); a.grid(axis="y", color="#e6e6e6", lw=0.8)
    for s in ("top", "right"): a.spines[s].set_visible(False)
    for s in ("left", "bottom"): a.spines[s].set_color("#bbbbbb")
    a.tick_params(colors=INK2, labelsize=8)
a = ax[0]; a.plot(t, g(S, "alpha"), color=C1, lw=2); style(a, "Balanço α (0 = A cede, 1 = B cede)")
a = ax[1]; a.plot(t, g(S, "err"), color=C1, lw=1.5); style(a, "Erro de posição relativa (px) — suave")
a = ax[2]; a.plot(t, g(S, "tier_naive"), color=C2, lw=1.5, label="limiar único")
a.plot(t, g(S, "tier"), color=C1, lw=2, label="com histerese"); style(a, "Nível de ritmo (0 calmo · 1 ativo · 2 intenso)")
a.legend(frameon=False, fontsize=8, loc="upper right"); a.axvspan(24, 34, color="#f2f2f2", zorder=0)
a = ax[3]; a.fill_between(t, g(S, "freq_lo"), g(S, "freq_hi"), color=C1, alpha=0.12, lw=0, label="envelope [min,max]")
a.plot(t, g(S, "freq_value"), color=INK2, lw=1, ls="--", label="valor (manual)")
a.plot(t, g(S, "freq"), color=C1, lw=2, label="saída do automático"); style(a, "Ritmo (Hz): valor + faixa")
a.legend(frameon=False, fontsize=8, loc="upper left"); a.set_xlabel("tempo simulado (s)", color=INK2)
fig.tight_layout(); fig.savefig(pre + "summary.png", dpi=110); print("ok", pre + "summary.png")
