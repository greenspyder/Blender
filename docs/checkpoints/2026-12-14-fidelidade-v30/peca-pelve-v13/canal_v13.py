#!/usr/bin/env python3
"""Canal interno v13 (espelho Python do harness GD): tubo de aneis a partir
da ancora (boca) ao longo do eixo da peca, raio guiado pela grossura:
R(s) = gap_k * r_peca * perfil(s); gap_k = diametro_canal/diametro_peca
(1,0 / 1,185 costura v13+R2C 1,17-1,20 / 1,35, dose NAO decidida).
Abertura: deslocamento tangencial (perp. ao eixo) dos verts do patch
para fora ate R_boca, falloff suave axial+radial; componente axial = 0
por construcao (sem cratera/afundamento). Deslize: vetor lateral
ponta->ancora com cap, so guia (peca nao movida: conexao dele intacta).
Estados por ponto do perfil: dentro_canal_sem_clip / cruza_parede_canal /
fora_da_boca / alem_da_capacidade. Clearance = R(s)-radial-r_peca
(capsula: distancia ao eixo menos raios)."""
import json, math, os, sys
RINGS = [(-10.0, 1.18), (0.0, 1.10), (15.0, 1.0), (35.0, 1.0),
         (60.0, 0.97), (90.0, 0.92), (120.0, 0.80)]  # s_mm, perfil
DEPTH_MM = 120.0
SEG = 24

def profile(s_mm):
    if s_mm <= RINGS[0][0]: return RINGS[0][1]
    for (s0, p0), (s1, p1) in zip(RINGS, RINGS[1:]):
        if s_mm <= s1: return p0 + (p1 - p0) * (s_mm - s0) / (s1 - s0)
    return RINGS[-1][1]

def canal_radius(s_mm, gap_k, r_piece_mm):
    return gap_k * r_piece_mm * profile(s_mm)

def smoothstep(a, b, x):
    t = min(1.0, max(0.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)

def opening_disp(s_mm, radial_mm, gap_k, r_piece_mm):
    """mm tangencial p/ fora; 0 fora da zona da boca."""
    r_mouth = canal_radius(0.0, gap_k, r_piece_mm)
    if radial_mm >= r_mouth: return 0.0
    axial_w = 1.0 - smoothstep(10.0, 45.0, abs(s_mm + 5.0))
    return (r_mouth - radial_mm) * axial_w

def point_state(s_mm, radial_mm, gap_k, r_piece_mm):
    if s_mm < -10.0: return "fora_da_boca", None
    if s_mm > DEPTH_MM: return "alem_da_capacidade", None
    clr = canal_radius(s_mm, gap_k, r_piece_mm) - radial_mm - r_piece_mm
    return ("dentro_canal_sem_clip" if clr >= 0 else "cruza_parede_canal"), clr

def selftest():
    checks = []
    def ck(name, cond): checks.append({"check": name, "ok": bool(cond)})
    ck("perfil_boca_flare", profile(0) > profile(35) > profile(120))
    ck("raio_1185_r16", abs(canal_radius(35, 1.185, 16.0) - 18.96) < 1e-9)
    ck("disp_centro_max", opening_disp(-5, 0, 1.185, 16.0) > 20)
    ck("disp_fora_zero", opening_disp(-5, 99, 1.185, 16.0) == 0)
    ck("disp_longe_axial_zero", opening_disp(80, 0, 1.185, 16.0) == 0)
    st, clr = point_state(35, 0, 1.185, 16.0)
    ck("centro_dentro_sem_clip", st == "dentro_canal_sem_clip" and clr > 0)
    st, clr = point_state(35, 0, 1.0, 16.0)
    ck("gap100_centro_contato_zero", abs(clr) < 1e-9)
    st, _ = point_state(-50, 0, 1.185, 16.0); ck("haste_fora_da_boca", st == "fora_da_boca")
    st, _ = point_state(150, 0, 1.185, 16.0); ck("alem_capacidade", st == "alem_da_capacidade")
    tris = (len(RINGS) - 1) * SEG * 2
    ck("tris_tubo_leve", tris == 288)
    out = {"checks": checks, "ok": all(c["ok"] for c in checks),
           "rings": RINGS, "depth_mm": DEPTH_MM, "seg": SEG, "tube_tris": tris,
           "gap_k_variantes": [1.0, 1.185, 1.35],
           "nota": "dose nao decidida; r_peca = r_med (sensibilidade) e r95 exportados no harness"}
    os.makedirs(os.path.join(os.path.dirname(os.path.abspath(__file__)), "out"), exist_ok=True)
    json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)),
              "out/canal_selftest.json"), "w"), indent=1)
    print("selftest", out["ok"], f"{sum(c['ok'] for c in checks)}/{len(checks)}")
    return 0 if out["ok"] else 1

if __name__ == "__main__":
    sys.exit(selftest() if "--selftest" in sys.argv else 0)
