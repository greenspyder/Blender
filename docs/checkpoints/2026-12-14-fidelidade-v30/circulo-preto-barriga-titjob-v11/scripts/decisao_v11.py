#!/usr/bin/env python3
"""decidir_v11 + validar_aplicacao_v11 (offline, sem Godot) — furos da v10.

Furo A (caixa sem piso): validar_aplicacao_v10 exige y<=0,50 mas nenhum piso —
centro=remedido em y=0,10 (pelve) ou y=-1,0 PASSA, pico da mascara fora da
barriga. v11: caixa y em [0,330; 0,500] (cy=0,415 +- 0,085, mesmo offset do
gate g0 do snippet) para centro E remedido; resto da v10 intacto.
Furo B (bools soltos restantes): decidir_v10 amarrou hide_lista+glb_sha256,
mas trio_fechado/fila_livre/glb_unico/hide_ok_v30_ok (parte V30) seguem bools
soltos e a metrica nao se amarra a folha — bool True com fila ocupada, 2 GLBs,
print isolado sem V30 lado a lado ou metrica da folha velha decidia igual.
v11 exige guarda_evidencia consistente com os bools (trio/godot_n/glbs_n),
v30_evidencia (lado a lado, pose titjob, equivalente direto com frame_ref XOR
sem equivalente declarado) e folha_sha256 == folha declarada. Semantica v10
preservada no resto. Snippet copia byte-identica, doses nascem 0."""
import copy, hashlib, itertools, json, math, re, shutil
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent; S = BASE.parent
guarda = json.loads((BASE / "out/guarda.json").read_text())
assert guarda["decisao"].startswith("OFFLINE"), "guarda liberou render: redesenhar plano p/ render, nao rodar offline"
src = S / "circulo-preto-barriga-titjob-v10-2026-12-14/out/navel_mask_uniforms.gdshaderinc"
sha = hashlib.sha256(src.read_bytes()).hexdigest()
assert sha == "5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
txt = src.read_text()
def uni(nome):
    m = re.search(rf"uniform \w+ {nome} = ([^;]+);", txt); assert m, nome; return m.group(1)
assert uni("navel_fill") == "0.0" and uni("navel_flat") == "0.0"
assert uni("navel_center") == "vec3(0.0, 0.415, 0.093)" and uni("navel_sigma") == "vec2(0.042, 0.050)"
assert "clamp(navel_flat * nm, 0.0, 0.92)" in txt and "min(navel_center.y + 0.085, 0.50)" in txt
CX, CY, CZ = 0.0, 0.415, 0.093; SX, SY = 0.042, 0.050
Y_PISO, Y_TETO = 0.330, 0.500  # CY -/+ 0,085 (offset do gate g0)
BOOLS = ["trio_fechado", "fila_livre", "glb_unico", "antes_liso_visual", "hide_ok_v30_ok"]

def validar_hide_normativo(lista):  # identico v10
    if not isinstance(lista, (list, tuple)) or not lista:
        return {"ok": False, "motivo": f"hide_lista ausente/vazia {lista!r}; bool solto nao prova hide"}
    if any(not isinstance(n, str) for n in lista):
        return {"ok": False, "motivo": "hide_lista com nao-string"}
    proibidos = [n for n in lista if n.startswith("body_010")]
    if proibidos:
        return {"ok": False, "motivo": f"body_010* oculto {proibidos}: nunca normativo (so dress_001*+panties_001*); DIAG rotulado nao valida"}
    fora = [n for n in lista if not (n.startswith("dress_001") or n.startswith("panties_001"))]
    if fora:
        return {"ok": False, "motivo": f"hide fora do normativo {fora}; so dress_001*+panties_001*"}
    if not any(n.startswith("dress_001") for n in lista) or not any(n.startswith("panties_001") for n in lista):
        return {"ok": False, "motivo": "hide incompleto: dress_001* E panties_001* obrigatorios p/ SEM ROUPA"}
    return {"ok": True, "motivo": f"hide normativo {sorted(lista)}"}

def decidir_v10_replica(m, glb_candidato_sha256):  # semantica v10, so p/ provar furo B
    if m.get("glb_sha256") != glb_candidato_sha256:
        return {"decisao": "BLOQUEADO_IDENTIDADE"}
    hide = validar_hide_normativo(m.get("hide_lista"))
    if m["hide_ok_v30_ok"] and not hide["ok"]:
        return {"decisao": "BLOQUEADO_INCONSISTENTE"}
    if (m["antes_px_escuros"] == 0) != m["antes_liso_visual"]:
        return {"decisao": "BLOQUEADO_INCONSISTENTE"}
    if not (m["trio_fechado"] and m["fila_livre"] and m["glb_unico"]):
        return {"decisao": "BLOQUEADO_GUARDA"}
    if not m["hide_ok_v30_ok"] or not hide["ok"]:
        return {"decisao": "BLOQUEADO_GUARDA"}
    if m["antes_px_escuros"] == 0:
        return {"decisao": "NENHUMA_DOSE"}
    if m["max_local_fill10_flat05"] > 0.30 or abs(m["peito_disp_mm"]) > 0.5:
        return {"decisao": "REJEITAR_DOSE"}
    return {"decisao": "FILL10_FLAT05"}

def validar_v30_evidencia(ev):
    if not isinstance(ev, dict):
        return {"ok": False, "motivo": f"v30_evidencia ausente/nao-dict {ev!r}; bool solto nao prova V30 lado a lado"}
    for k in ("lado_a_lado", "equivalente_direto", "sem_equivalente_declarado"):
        if not isinstance(ev.get(k), bool):
            return {"ok": False, "motivo": f"v30_evidencia.{k} nao-bool {ev.get(k)!r}"}
    if ev.get("pose") != "titjob":
        return {"ok": False, "motivo": f"v30_evidencia.pose {ev.get('pose')!r} != 'titjob'; mesma pose do video"}
    if not ev["lado_a_lado"]:
        return {"ok": False, "motivo": "V30 nao lado a lado com o jogo; print isolado nao basta"}
    if ev["equivalente_direto"] == ev["sem_equivalente_declarado"]:
        return {"ok": False, "motivo": "equivalente_direto XOR sem_equivalente_declarado: declarar um dos dois, nao ambos/nenhum"}
    if ev["equivalente_direto"] and not (isinstance(ev.get("frame_ref"), str) and ev["frame_ref"].strip()):
        return {"ok": False, "motivo": "equivalente direto sem frame_ref do V30; enquadramento nao provado"}
    return {"ok": True, "motivo": "V30 lado a lado titjob, enquadramento declarado"}

def decidir_v11(m, glb_candidato_sha256, folha_declarada_sha256):
    if not isinstance(m, dict):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": "metricas nao e dict"}
    faltam = [k for k in BOOLS + ["antes_px_escuros", "max_local_fill10_flat05", "peito_disp_mm",
                                  "hide_lista", "glb_sha256", "folha_sha256",
                                  "guarda_evidencia", "v30_evidencia"] if k not in m]
    if faltam:
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"chaves ausentes {faltam}; nao presumir (v11 exige guarda/v30_evidencia+folha_sha256)"}
    for k in BOOLS:
        if not isinstance(m[k], bool):
            return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"{k} nao-bool {m[k]!r}"}
    px, ml, pe = m["antes_px_escuros"], m["max_local_fill10_flat05"], m["peito_disp_mm"]
    if isinstance(px, bool) or not isinstance(px, int) or px < 0:
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"antes_px_escuros invalido {px!r}"}
    for nome, v in [("max_local", ml), ("peito_disp_mm", pe)]:
        if isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v):
            return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"{nome} nao-finito/nao-numerico {v!r}; fail-closed"}
    if ml < 0:
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"max_local negativo {ml}"}
    for nome, declarado, medido in [("GLB candidato", glb_candidato_sha256, m["glb_sha256"]),
                                    ("folha declarada", folha_declarada_sha256, m["folha_sha256"])]:
        if not (isinstance(declarado, str) and re.fullmatch(r"[0-9a-f]{64}", declarado or "")):
            return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": f"{nome} sem sha256 declarado; metrica sem identidade nao vale"}
        if medido != declarado:
            return {"decisao": "BLOQUEADO_IDENTIDADE", "motivo": f"metrica de outro/a {nome} ({str(medido)[:12]}… != declarado {declarado[:12]}…); re-medir no candidato/folha atual"}
    # guarda_evidencia consistente com os bools (furo B)
    ev = m["guarda_evidencia"]
    if not isinstance(ev, dict) or not isinstance(ev.get("trio_fechado"), bool) \
            or any(isinstance(ev.get(k), bool) or not isinstance(ev.get(k), int) or ev.get(k, -1) < 0
                   for k in ("godot_rodando_n", "glbs_n")):
        return {"decisao": "BLOQUEADO_ENTRADA", "motivo": f"guarda_evidencia invalida {ev!r}; exige trio_fechado bool + godot_rodando_n/glbs_n int>=0"}
    if ev["trio_fechado"] != m["trio_fechado"] or (ev["godot_rodando_n"] == 0) != m["fila_livre"] \
            or (ev["glbs_n"] == 1) != m["glb_unico"]:
        return {"decisao": "BLOQUEADO_INCONSISTENTE",
                "motivo": f"bools trio/fila/glb ({m['trio_fechado']}/{m['fila_livre']}/{m['glb_unico']}) contradizem guarda_evidencia {ev}; bool solto nao libera"}
    hide = validar_hide_normativo(m["hide_lista"])
    if m["hide_ok_v30_ok"] and not hide["ok"]:
        return {"decisao": "BLOQUEADO_INCONSISTENTE", "motivo": f"hide_ok_v30_ok=True mas {hide['motivo']}"}
    v30 = validar_v30_evidencia(m["v30_evidencia"])
    if m["hide_ok_v30_ok"] and not v30["ok"]:
        return {"decisao": "BLOQUEADO_INCONSISTENTE", "motivo": f"hide_ok_v30_ok=True mas {v30['motivo']}"}
    if (px == 0) != m["antes_liso_visual"]:
        return {"decisao": "BLOQUEADO_INCONSISTENTE",
                "motivo": f"antes_px={px} x liso_visual={m['antes_liso_visual']} divergem; re-medir limiar/folha, sem dose nem dispensa"}
    if not (m["trio_fechado"] and m["fila_livre"] and m["glb_unico"]):
        return {"decisao": "BLOQUEADO_GUARDA", "motivo": "trio/fila/GLB unico nao liberados; offline, sem render nem dose"}
    if not m["hide_ok_v30_ok"] or not hide["ok"] or not v30["ok"]:
        return {"decisao": "BLOQUEADO_GUARDA",
                "motivo": f"hide normativo/V30 nao conferidos ({hide['motivo']}; {v30['motivo']}); 'antes liso' sem isso nao dispensa nem doseia"}
    if px == 0:
        return {"decisao": "NENHUMA_DOSE", "motivo": "antes 0px e barriga lisa na folha sem roupa (hide normativo, GLB candidato, folha declarada) com V30 lado a lado conferido; nao presumir dose"}
    if ml > 0.30:
        return {"decisao": "REJEITAR_DOSE", "motivo": f"max_local {ml} > 0,30"}
    if abs(pe) > 0.5:
        return {"decisao": "REJEITAR_DOSE", "motivo": f"peito disp {pe}mm != ~0 (H16 perfeito nao iterar)"}
    return {"decisao": "FILL10_FLAT05", "motivo": "circulo reapareceu medido no GLB candidato/folha declarada; fill10+flat0,5 recentrado, composto no shader final, nunca override; flat0,7 sem ganho; aplicar so via validar_aplicacao_v11"}

def validar_aplicacao_v10_replica(fill_m, flat, centro, centro_remedido, sigma=(SX, SY)):
    # semantica v10 (caixa so com teto), so p/ provar furo A
    if abs(fill_m - 0.010) > 1e-9 or abs(flat - 0.5) > 1e-9 or tuple(sigma) != (SX, SY):
        return {"ok": False}
    for c in (centro, centro_remedido):
        if c[1] > 0.50 or abs(c[0]) > SX or not (0.03 <= c[2] <= CZ + SX):
            return {"ok": False}
    dx = (centro[0] - centro_remedido[0]) * 1000; dy = (centro[1] - centro_remedido[1]) * 1000
    dz = (centro[2] - centro_remedido[2]) * 1000
    return {"ok": (dx / 13.63) ** 2 + (dy / 16.23) ** 2 + (dz / 13.63) ** 2 <= 1.0}

def validar_aplicacao_v11(fill_m, flat, centro, centro_remedido, sigma=(SX, SY)):
    for nome, v in [("fill_m", fill_m), ("flat", flat)]:
        if isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v):
            return {"ok": False, "motivo": f"{nome} nao-finito/nao-numerico {v!r}"}
    if abs(fill_m - 0.010) > 1e-9:
        return {"ok": False, "motivo": f"fill {fill_m}m != 0,010m testado (fill10); dose nao testada nao aplica"}
    if abs(flat - 0.5) > 1e-9:
        return {"ok": False, "motivo": f"flat {flat} != 0,5 testado (0,7 sem ganho); dose nao testada nao aplica"}
    for nome, c in [("centro", centro), ("centro_remedido", centro_remedido), ("sigma", sigma)]:
        if (not isinstance(c, (list, tuple)) or len(c) != (2 if nome == "sigma" else 3)
                or any(isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v) for v in c)):
            return {"ok": False, "motivo": f"{nome} invalido {c!r}"}
    if tuple(sigma) != (SX, SY):
        return {"ok": False, "motivo": f"sigma {sigma} != snippet {(SX, SY)}; mudar sigma e dose nova nao testada"}
    for nome, c in [("centro", centro), ("centro_remedido", centro_remedido)]:
        if not (Y_PISO <= c[1] <= Y_TETO):
            return {"ok": False, "motivo": f"{nome} y={c[1]} fora de [{Y_PISO};{Y_TETO}] (cy+-0,085, offset g0; teto barra apice H16, piso barra pelve/abaixo); ancora errada, re-medir"}
        if abs(c[0]) > SX:
            return {"ok": False, "motivo": f"{nome} |x|={abs(c[0])} > sigma_x {SX}: fora da linha media da barriga; ancora errada, re-medir"}
        if not (0.03 <= c[2] <= CZ + SX):
            return {"ok": False, "motivo": f"{nome} z={c[2]} fora de [0,03;{CZ+SX:.3f}] (smoothstep z do snippet/snippet+sigma); ancora errada, re-medir"}
    dx = (centro[0] - centro_remedido[0]) * 1000; dy = (centro[1] - centro_remedido[1]) * 1000
    dz = (centro[2] - centro_remedido[2]) * 1000
    elip = (dx / 13.63) ** 2 + (dy / 16.23) ** 2 + (dz / 13.63) ** 2
    if elip > 1.0:
        return {"ok": False, "motivo": f"centro fora do orcamento mask>=0,90: dx={dx:.2f} dy={dy:.2f} dz={dz:.2f}mm elipsoide={elip:.3f}>1"}
    g1 = min(centro[1] + 0.125, 0.54)
    return {"ok": True, "motivo": f"fill10+flat0,5 exatos, sigma snippet, caixa absoluta com piso ok, dx={dx:.2f} dy={dy:.2f} dz={dz:.2f}mm elipsoide={elip:.3f}<=1, gate g1={g1:.3f}<0,65 apice H16 intacto"}

# --- provas dos furos v10 ---
rem = [0.0, 0.415, 0.093]
furoA = {"pelve_y0,10": [0.0, 0.10, 0.093], "abaixo_y-1": [0.0, -1.0, 0.093], "y0,329": [0.0, 0.329, 0.093]}
for k, c in furoA.items():
    assert validar_aplicacao_v10_replica(0.010, 0.5, c, c)["ok"], k
    assert not validar_aplicacao_v11(0.010, 0.5, c, c)["ok"], k
CAND, FOLHA = "a" * 64, "c" * 64
HIDE_OK = ["dress_001", "panties_001"]
EV_OK = {"trio_fechado": True, "godot_rodando_n": 0, "glbs_n": 1}
V30_OK = {"lado_a_lado": True, "pose": "titjob", "equivalente_direto": True,
          "sem_equivalente_declarado": False, "frame_ref": "V30 f_080"}
base = {"trio_fechado": True, "fila_livre": True, "glb_unico": True, "antes_px_escuros": 0,
        "antes_liso_visual": True, "max_local_fill10_flat05": 0.0185, "peito_disp_mm": 0.0,
        "hide_ok_v30_ok": True, "hide_lista": HIDE_OK, "glb_sha256": CAND,
        "folha_sha256": FOLHA, "guarda_evidencia": copy.deepcopy(EV_OK), "v30_evidencia": copy.deepcopy(V30_OK)}
reap = dict(base, antes_px_escuros=120, antes_liso_visual=False)
# furo B: bools True mas evidencia contradiz / folha velha — v10 decide, v11 bloqueia
furoB = {"fila_ocupada": dict(reap, guarda_evidencia=dict(EV_OK, godot_rodando_n=12)),
 "dois_glbs": dict(reap, guarda_evidencia=dict(EV_OK, glbs_n=2)),
 "trio_aberto": dict(reap, guarda_evidencia=dict(EV_OK, trio_fechado=False)),
 "print_isolado": dict(reap, v30_evidencia=dict(V30_OK, lado_a_lado=False)),
 "folha_velha": dict(reap, folha_sha256="b" * 64)}
for k, m in furoB.items():
    assert decidir_v10_replica(m, CAND)["decisao"] == "FILL10_FLAT05", k
    assert decidir_v11(m, CAND, FOLHA)["decisao"].startswith("BLOQUEADO"), (k, decidir_v11(m, CAND, FOLHA))
assert decidir_v10_replica(dict(base, folha_sha256="b" * 64), CAND)["decisao"] == "NENHUMA_DOSE"
assert decidir_v11(dict(base, folha_sha256="b" * 64), CAND, FOLHA)["decisao"] == "BLOQUEADO_IDENTIDADE"
casos = {"liso_0px": (dict(base), "NENHUMA_DOSE"), "reaparece": (dict(reap), "FILL10_FLAT05"),
 "max_local_alto": (dict(reap, max_local_fill10_flat05=0.41), "REJEITAR_DOSE"),
 "peito_move": (dict(reap, peito_disp_mm=2.0), "REJEITAR_DOSE"),
 "guarda_fechada": (dict(reap, trio_fechado=False, guarda_evidencia=dict(EV_OK, trio_fechado=False)), "BLOQUEADO_GUARDA"),
 "reap_sem_hide": (dict(reap, hide_ok_v30_ok=False), "BLOQUEADO_GUARDA"),
 "liso_sem_hide": (dict(base, hide_ok_v30_ok=False), "BLOQUEADO_GUARDA"),
 "nan": (dict(reap, max_local_fill10_flat05=float("nan")), "BLOQUEADO_ENTRADA"),
 "inconsistente": (dict(base, antes_liso_visual=False), "BLOQUEADO_INCONSISTENTE"),
 "hide_body010": (dict(reap, hide_lista=["dress_001", "panties_001", "body_010"]), "BLOQUEADO_INCONSISTENTE"),
 "glb_velho": (dict(reap, glb_sha256="b" * 64), "BLOQUEADO_IDENTIDADE"),
 "folha_velha": (dict(reap, folha_sha256="b" * 64), "BLOQUEADO_IDENTIDADE"),
 "fila_bool_mente": (dict(reap, guarda_evidencia=dict(EV_OK, godot_rodando_n=3)), "BLOQUEADO_INCONSISTENTE"),
 "print_isolado": (dict(reap, v30_evidencia=dict(V30_OK, lado_a_lado=False)), "BLOQUEADO_INCONSISTENTE"),
 "v30_pose_errada": (dict(reap, v30_evidencia=dict(V30_OK, pose="amazon")), "BLOQUEADO_INCONSISTENTE"),
 "v30_sem_declarar": (dict(reap, v30_evidencia=dict(V30_OK, equivalente_direto=False)), "BLOQUEADO_INCONSISTENTE"),
 "v30_sem_equivalente_ok": (dict(reap, v30_evidencia=dict(V30_OK, equivalente_direto=False, sem_equivalente_declarado=True, frame_ref=None)), "FILL10_FLAT05"),
 "evidencia_ausente": ({k: v for k, v in reap.items() if k != "guarda_evidencia"}, "BLOQUEADO_ENTRADA")}
for k, (m, esp) in casos.items():
    assert decidir_v11(m, CAND, FOLHA)["decisao"] == esp, (k, decidir_v11(m, CAND, FOLHA))
assert decidir_v11(reap, CAND, None)["decisao"] == "BLOQUEADO_IDENTIDADE"
front = {"max_local_0,30": decidir_v11(dict(reap, max_local_fill10_flat05=0.30), CAND, FOLHA)["decisao"],
 "max_local_0,300001": decidir_v11(dict(reap, max_local_fill10_flat05=0.300001), CAND, FOLHA)["decisao"],
 "peito_+0,5": decidir_v11(dict(reap, peito_disp_mm=0.5), CAND, FOLHA)["decisao"],
 "peito_0,500001": decidir_v11(dict(reap, peito_disp_mm=0.500001), CAND, FOLHA)["decisao"]}
assert front == {"max_local_0,30": "FILL10_FLAT05", "max_local_0,300001": "REJEITAR_DOSE",
 "peito_+0,5": "FILL10_FLAT05", "peito_0,500001": "REJEITAR_DOSE"}, front
# grade 768 evidencia consistente = distribuicao v10; variantes com evidencia
# contraditoria/folha velha/V30 invalido nunca dispensam/doseiam/rejeitam
cont = {}; cont_bad = {}; n = 0
for trio, fila, glb, hide in itertools.product([True, False], repeat=4):
    for px, liso in [(0, True), (120, False), (0, False), (120, True)]:
        for ml in (0.0185, 0.30, 0.300001):
            for pe in (0.0, 0.5, -0.5, 0.500001):
                m = {"trio_fechado": trio, "fila_livre": fila, "glb_unico": glb,
                     "antes_px_escuros": px, "antes_liso_visual": liso,
                     "max_local_fill10_flat05": ml, "peito_disp_mm": pe, "hide_ok_v30_ok": hide,
                     "hide_lista": HIDE_OK, "glb_sha256": CAND, "folha_sha256": FOLHA,
                     "guarda_evidencia": {"trio_fechado": trio, "godot_rodando_n": 0 if fila else 3,
                                          "glbs_n": 1 if glb else 2},
                     "v30_evidencia": copy.deepcopy(V30_OK)}
                d = decidir_v11(m, CAND, FOLHA)["decisao"]; n += 1; cont[d] = cont.get(d, 0) + 1
                if d in ("FILL10_FLAT05", "NENHUMA_DOSE"):
                    assert trio and fila and glb and hide
                ruins = [dict(m, guarda_evidencia=dict(m["guarda_evidencia"], godot_rodando_n=12)),
                         dict(m, guarda_evidencia=dict(m["guarda_evidencia"], glbs_n=2)),
                         dict(m, folha_sha256="b" * 64),
                         dict(m, v30_evidencia=dict(V30_OK, lado_a_lado=False)),
                         dict(m, v30_evidencia=dict(V30_OK, equivalente_direto=False))]
                for bad in ruins:
                    db = decidir_v11(bad, CAND, FOLHA)["decisao"]; cont_bad[db] = cont_bad.get(db, 0) + 1
                    assert db not in ("FILL10_FLAT05", "NENHUMA_DOSE", "REJEITAR_DOSE"), db
assert n == 768 and cont == {"NENHUMA_DOSE": 12, "FILL10_FLAT05": 6, "REJEITAR_DOSE": 6,
 "BLOQUEADO_INCONSISTENTE": 384, "BLOQUEADO_GUARDA": 360}, cont
apl = {"exata": validar_aplicacao_v11(0.010, 0.5, rem, rem),
 "flat07": validar_aplicacao_v11(0.010, 0.7, rem, rem),
 "centro_10mm_x": validar_aplicacao_v11(0.010, 0.5, [0.010, 0.415, 0.093], rem),
 "centro_14mm_x": validar_aplicacao_v11(0.010, 0.5, [0.014, 0.415, 0.093], rem),
 "centro_16mm_y": validar_aplicacao_v11(0.010, 0.5, [0.0, 0.431, 0.093], rem),
 "apice_h16": validar_aplicacao_v11(0.010, 0.5, [0.0, 0.65, 0.093], [0.0, 0.65, 0.093]),
 "pelve_y0,10": validar_aplicacao_v11(0.010, 0.5, furoA["pelve_y0,10"], furoA["pelve_y0,10"]),
 "abaixo_y-1": validar_aplicacao_v11(0.010, 0.5, furoA["abaixo_y-1"], furoA["abaixo_y-1"]),
 "y_0,330_fronteira": validar_aplicacao_v11(0.010, 0.5, [0.0, 0.330, 0.093], [0.0, 0.330, 0.093]),
 "y_0,50_fronteira": validar_aplicacao_v11(0.010, 0.5, [0.0, 0.50, 0.093], [0.0, 0.50, 0.093])}
assert apl["exata"]["ok"] and apl["centro_10mm_x"]["ok"] and apl["centro_16mm_y"]["ok"] \
    and apl["y_0,330_fronteira"]["ok"] and apl["y_0,50_fronteira"]["ok"]
assert not any(apl[k]["ok"] for k in ("flat07", "centro_14mm_x", "apice_h16", "pelve_y0,10", "abaixo_y-1"))
checks = {"casos": f"{len(casos)}/{len(casos)}", "fronteiras_inclusivas": front, "grade_exaustiva_n": n,
 "grade_distribuicao_v11": cont, "grade_evidencia_ruim": cont_bad,
 "furoA_v10_aceita_v11_rejeita": list(furoA), "furoB_v10_decide_v11_bloqueia": list(furoB),
 "aplicacao_casos": {k: v["ok"] for k, v in apl.items()},
 "snippet_parse_defaults_zero": True, "guarda_offline": True}
out = {"snippet_sha256": sha, "centro": [CX, CY, CZ], "sigma": [SX, SY], "doses_nascem": [0.0, 0.0],
 "caixa_y": [Y_PISO, Y_TETO],
 "furos_v10": {"A_caixa_sem_piso": "validar_aplicacao_v10 aceita centro=remedido y=0,10 (pelve), y=-1,0 e y=0,329; v11 caixa y[0,330;0,500] rejeita os tres, fronteiras inclusivas",
              "B_bools_soltos": "decidir_v10 decide FILL/NENHUMA com bools True mesmo com fila ocupada (godot_n=12), 2 GLBs, trio aberto na evidencia, print isolado sem V30 ou folha velha; v11 exige guarda/v30_evidencia consistentes + folha_sha256 declarada"},
 "validar_aplicacao_v11": apl, "checks": checks,
 "preflight_base_final": "trio fechado RELATORIO/MANIFESTO/DONE hash integral+folha+fila livre+GLB unico (sha declarado) -> reimport/mtime -> hide so dress_001*+panties_001* nunca body_010* -> centro re-medido ancora triangulo+baricentricas -> variantes antes/fill10/fill10+flat0,5 frontal/zoom/perfil sem roupa V30 lado a lado mesma pose/enquadramento ou sem equivalente declarado -> metricas finitas/consistentes com hide_lista+glb_sha256+folha_sha256+guarda/v30_evidencia -> decidir_v11(metricas, sha_glb, sha_folha) -> se FILL validar_aplicacao_v11 -> olhar folha -> Lucas/PC/S25",
 "veredito": "Offline: decidir_v11 amarra bools a evidencia da guarda, V30 lado a lado/enquadramento e identidade da folha (print isolado/folha velha nao decide); validar_aplicacao_v11 fecha o piso y que a v10 aceitava ate na pelve; grade/casos/fronteiras v10 preservados; nenhuma dose/render/compilacao com guarda offline."}
(BASE / "out").mkdir(exist_ok=True)
(BASE / "out/decisao_v11.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
shutil.copyfile(src, BASE / "out/navel_mask_uniforms.gdshaderinc")
contrato = f"""# Contrato v11 — circulo preto barriga titjob: evidencia guarda/V30 + folha + piso y (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
corpo-unificado/barriga/squeeze fechado RELATORIO/MANIFESTO/DONE hash integral
+ folha + fila livre + GLB unico; senao offline declarar sem render.
Hide normativo: so `dress_001*`+`panties_001*`, nunca `body_010*` (DIAG com
body_010 oculto nao e validacao normativa).

## decidir_v11 / validar_aplicacao_v11 (scripts/decisao_v11.py, out/decisao_v11.json)
Furo A da v10: caixa absoluta so com teto — centro=remedido y=0,10 (pelve),
y=-1,0 e y=0,329 passavam. v11: caixa y em [0,330; 0,500] (cy+-0,085) p/
centro e remedido; fronteiras inclusivas; fill10/flat0,5/sigma exatos mantidos.
Furo B da v10: trio/fila/glb/hide_ok_v30_ok bools soltos + metrica sem folha —
bool True com fila ocupada, 2 GLBs, print isolado ou folha velha decidia.
v11 exige `guarda_evidencia` consistente (trio/godot_rodando_n/glbs_n),
`v30_evidencia` (lado a lado, pose titjob, equivalente+frame_ref XOR sem
equivalente declarado) e `folha_sha256` == folha declarada; na grade 768 as
3840 variantes com evidencia ruim nao dispensam/doseiam/rejeitam — tudo
BLOQUEADO. Grade valida = distribuicao v10 {cont};
fronteiras max_local==0,30 / |peito|==0,5mm inclusivas preservadas.
Snippet `{sha[:8]}…` copia byte-identica, defaults fill/flat=0; doses nascem 0.
Decisao Lucas inalterada: nenhuma dose se fechar liso com hide/V30;
fill10+flat0,5 seguro se reaparecer; flat0,7 sem ganho.

## Preflight base final
Trio fechado hash integral+folha+fila livre+GLB unico (sha declarado);
reimport/mtime; hide so `dress_001*`+`panties_001*`, nunca `body_010*`; centro
re-medido; variantes antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30
lado a lado ou sem equivalente declarado; metricas com
hide_lista+glb_sha256+folha_sha256+guarda/v30_evidencia; `decidir_v11()`;
se FILL, `validar_aplicacao_v11()`; OLHAR folha; Lucas/PC/S25.
"""
(BASE / "out/contrato_v11.md").write_text(contrato)
print(json.dumps(checks)); print("furos A/B fechados:", list(furoA), list(furoB))
