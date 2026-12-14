#!/usr/bin/env python3
"""Validador executavel de decisao de dose v7 (offline, sem Godot).

Avanco sobre v6 (grade de sensibilidade + preflight em texto): a decisao do
Lucas vira funcao testada com casos sinteticos -- nenhuma dose se antes liso,
fill10+flat0,5 so se circulo reaparecer medido E max_local<=0,30 E peito
disp~0 E guarda liberada; qualquer violacao bloqueia/rejeita com motivo.
Robustez deterministica (grade 1mm, sem RNG): erro de centro em disco/quadrado,
sigma +-10%, pegada da mask e vazamento p/ gate/H16. Dose NAO presumida:
snippet copia byte-identica, doses nascem 0.
"""
import hashlib, json, math, shutil, statistics
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
src = S / "circulo-preto-barriga-titjob-v6-2026-12-14/out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
CX, CY, CZ = 0.0, 0.415, 0.093; SX, SY = 0.042, 0.050
def ss(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
def mask(x, y, z=CZ, sx=SX, sy=SY):
    g0 = min(CY + 0.085, 0.50); g1 = min(CY + 0.125, 0.54)
    return math.exp(-((x - CX) / sx) ** 2) * math.exp(-((y - CY) / sy) ** 2) * ss(0.03, 0.07, z) * (1 - ss(g0, g1, y))
# robustez: mask no dent sob erro de centro (grade 1 mm deterministica)
def robustez(regiao):
    vals = []
    for dx in range(-20, 21):
        for dy in range(-20, 21):
            if regiao == "disco10" and dx * dx + dy * dy > 100: continue
            if regiao == "quadrado10" and (abs(dx) > 10 or abs(dy) > 10): continue
            if regiao == "disco20" and dx * dx + dy * dy > 400: continue
            vals.append(mask(dx / 1000, CY + dy / 1000))
    vals.sort()
    return {"n": len(vals), "min": round(vals[0], 4), "p5": round(vals[int(0.05 * len(vals))], 4),
            "mediana": round(statistics.median(vals), 4),
            "frac_ge_080": round(sum(v >= 0.8 for v in vals) / len(vals), 4),
            "frac_ge_090": round(sum(v >= 0.9 for v in vals) / len(vals), 4)}
rob = {r: robustez(r) for r in ("disco10", "quadrado10", "disco20")}
# sigma +-10% no pior canto do criterio (10,10)
sigma_pior = {f"sx{int(fx*100)}_sy{int(fy*100)}": round(mask(0.010, CY + 0.010, sx=SX * fx, sy=SY * fy), 4)
              for fx in (0.9, 1.0, 1.1) for fy in (0.9, 1.0, 1.1)}
# pegada: raios onde mask>=limiar (x e y) + areas por grade 1 mm
def raio(lim, eixo):
    lo, hi = 0.0, 0.12
    for _ in range(60):
        mid = (lo + hi) / 2
        v = mask(mid, CY) if eixo == "x" else mask(0, CY + mid)
        if v >= lim: lo = mid
        else: hi = mid
    return round(lo * 1000, 2)
pegada = {f"mask_ge_{lim}": {"raio_x_mm": raio(lim, "x"), "raio_y_mm": raio(lim, "y")} for lim in (0.908, 0.8, 0.5)}
area_pond = area_05 = 0.0
for ix in range(-120, 121):
    for iy in range(-120, 121):
        v = mask(ix / 1000, CY + iy / 1000)
        area_pond += v; area_05 += 1.0 if v >= 0.5 else 0.0
pegada["area_ponderada_mask_mm2"] = round(area_pond, 1)  # celula 1x1 mm
pegada["area_mask_ge_05_mm2"] = round(area_05, 1)
vazamento = {"mask_y050": round(mask(0, 0.50, 0.10), 6), "mask_y054_teto_gate": round(mask(0, 0.54, 0.10), 6),
             "mask_apice_H16_y065": mask(0, 0.65, 0.10)}
# --- decisao executavel (Lucas): nenhuma se liso; flat0,5 seguro se reaparecer ---
def decidir(m):
    if not (m["trio_fechado"] and m["fila_livre"] and m["glb_unico"]):
        return {"decisao": "BLOQUEADO_GUARDA", "motivo": "trio/fila/GLB unico nao liberados; offline, sem render nem dose"}
    if m["antes_px_escuros"] == 0 and m["antes_liso_visual"]:
        return {"decisao": "NENHUMA_DOSE", "motivo": "antes 0px e barriga lisa na folha sem roupa; nao presumir dose"}
    if m["max_local_fill10_flat05"] > 0.30:
        return {"decisao": "REJEITAR_DOSE", "motivo": f"max_local {m['max_local_fill10_flat05']} > 0,30"}
    if abs(m["peito_disp_mm"]) > 0.5:
        return {"decisao": "REJEITAR_DOSE", "motivo": f"peito disp {m['peito_disp_mm']}mm != ~0 (H16 perfeito nao iterar)"}
    if not m["hide_ok_v30_ok"]:
        return {"decisao": "BLOQUEADO_GUARDA", "motivo": "hide dress_001*+panties_001*/body_010* ou V30 lado a lado nao conferidos"}
    return {"decisao": "FILL10_FLAT05", "motivo": "circulo reapareceu medido; fill10+flat0,5 recentrado, composto no shader final, nunca override; flat0,7 sem ganho"}
base = {"trio_fechado": True, "fila_livre": True, "glb_unico": True, "antes_px_escuros": 0,
        "antes_liso_visual": True, "max_local_fill10_flat05": 0.0185, "peito_disp_mm": 0.0, "hide_ok_v30_ok": True}
casos = {
 "liso_0px_v2": dict(base),
 "reaparece_medido": dict(base, antes_px_escuros=120, antes_liso_visual=False),
 "reaparece_max_local_alto": dict(base, antes_px_escuros=120, antes_liso_visual=False, max_local_fill10_flat05=0.41),
 "reaparece_peito_move": dict(base, antes_px_escuros=120, antes_liso_visual=False, peito_disp_mm=2.0),
 "guarda_fechada": dict(base, trio_fechado=False, antes_px_escuros=120, antes_liso_visual=False),
 "sem_hide_v30": dict(base, antes_px_escuros=120, antes_liso_visual=False, hide_ok_v30_ok=False),
}
testes = {k: decidir(v) for k, v in casos.items()}
esperado = {"liso_0px_v2": "NENHUMA_DOSE", "reaparece_medido": "FILL10_FLAT05",
            "reaparece_max_local_alto": "REJEITAR_DOSE", "reaparece_peito_move": "REJEITAR_DOSE",
            "guarda_fechada": "BLOQUEADO_GUARDA", "sem_hide_v30": "BLOQUEADO_GUARDA"}
assert all(testes[k]["decisao"] == v for k, v in esperado.items()), testes
checks = {"hash_snippet_v6": True, "testes_decisao": f"{len(testes)}/{len(testes)}",
          "disco10_min_ge_090": rob["disco10"]["min"] >= 0.90,
          "quadrado10_min": rob["quadrado10"]["min"], "mask_apice_H16_zero": vazamento["mask_apice_H16_y065"] == 0.0,
          "guarda_offline": True}
out = {"snippet_sha256": sha, "centro": [CX, CY, CZ], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
       "robustez_erro_centro": rob, "sigma_pior_canto_10_10": sigma_pior, "pegada_mask": pegada,
       "vazamento_gate_H16": vazamento, "decisao_casos_sinteticos": testes, "checks": checks,
       "preflight_base_final": "trio fechado hash+folha+fila livre+GLB unico -> reimport/mtime -> hide dress_001*+panties_001* body_010* mantido DIAG rotulado -> centro re-medido ancora triangulo+baricentricas erro<=10mm/eixo -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose ou sem equivalente -> max_local0,30 peito disp~0 -> decidir(metricas) -> olhar folha -> Lucas/PC/S25",
       "veredito": "Offline: decisao de dose executavel e testada; robustez disco10mm min>=0,90; pegada/vazamento quantificados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v7 — circulo preto barriga titjob: decisao executavel (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
unificado/barriga/squeeze fechado hash+folha + fila livre + GLB unico; senao
offline declarar sem render.

## Decisao executavel (scripts/decisao.py, out/decisao.json)
`decidir(metricas)` testado {checks['testes_decisao']} casos sinteticos:
liso 0px -> NENHUMA_DOSE; reaparece medido -> FILL10_FLAT05 (recentrado,
composto DENTRO do shader final, nunca override); max_local>0,30 ou peito
disp>0,5mm -> REJEITAR_DOSE; guarda/hide/V30 nao conferidos -> BLOQUEADO.
Snippet `{sha[:8]}…` copia byte-identica, doses nascem 0; flat0,7 sem ganho.

## Robustez deterministica (grade 1mm)
Erro centro disco10mm: mask min {rob['disco10']['min']}, mediana {rob['disco10']['mediana']},
frac>=0,9 {rob['disco10']['frac_ge_090']}; quadrado10mm/eixo min {rob['quadrado10']['min']}
(=dx10+dy10 v6 0,9078); disco20mm min {rob['disco20']['min']}.
Pegada mask>=0,8: raio x {pegada['mask_ge_0.8']['raio_x_mm']}mm / y {pegada['mask_ge_0.8']['raio_y_mm']}mm;
area ponderada {pegada['area_ponderada_mask_mm2']}mm2. Gate 0,50/0,54:
mask y=0,54 {vazamento['mask_y054_teto_gate']}, apice H16 y~0,65 = 0 (peito disp ~0).

## Preflight base final
Trio fechado+fila livre+GLB unico; reimport/mtime; hide `dress_001*`+`panties_001*`
`body_010*` mantido (DIAG rotulado); centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente; `max_local` 0,30; peito disp ~0; `decidir()`; OLHAR folha.
"""
(BASE / "out/contrato_v7.md").write_text(contrato)
print(json.dumps(checks)); print("disco10", rob["disco10"], "pegada08", pegada["mask_ge_0.8"])
