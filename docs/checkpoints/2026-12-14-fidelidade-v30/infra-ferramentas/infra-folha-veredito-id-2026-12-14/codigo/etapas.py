"""Etapas da frente infra-3 (checkpoint desde o nascimento). Offline primeiro:
nenhuma etapa abre Godot — renders reais entram depois pelo manifesto, em
janela livre/um Godot via /proc. Calibração proporcional, nice, 1 processo,
retomável por tentativa dentro da etapa (tentativas.json incremental atômico).
"""
import hashlib
import json
import math
import os
import random
import sys
import time
from pathlib import Path

import numpy as np
from PIL import Image

COD = Path(__file__).resolve().parent
SCRATCH = COD.parent
sys.path.insert(0, str(COD))
sys.path.insert(0, "/home/hatch/workspace/claude-sandbox/pipeline-iteracao/pipeline_sandbox")

SPEC = {
    "schema": "folha-veredito-id/1",
    "decisao": "Lucas 2026-12-14 12:51, ROSE/Hibana 0.0.10, frente infraestrutura 3",
    "fonte": "RELATORIO_VERIFICACAO.md sha256 a5bd2c0345902c472313355b16b3781805aea81fa08a2a317053556a2305d70b",
    "c2_redefinido_antes_de_recalibrar": {
        "criterio_antigo": "REPROVADO como escrito: tamanho = diâmetro NOMINAL da esfera injetada (d_min borda 12px, pele 16px; meta ≤6px). Defeito quase todo oculto/enterrado contava como falha de detecção.",
        "tamanho": "pegada VISÍVEL na vista: foot_px = pixels do defeito no passe de ID do candidato (antes do remapeamento semântico); d_vis = 2*sqrt(foot_px/pi) (diâmetro equivalente do disco visível).",
        "categoria": "borda = pegada encosta no fundo (altera silhueta); pele = pegada inteira sobre o corpo. Definida pelo passe de ID, não pela intenção.",
        "entregue_c3": "discrepância VISÍVEL (peak max_local > tau 0,04) sobrepondo a pegada (±2px), top-5 do par, com recorte na folha.",
        "confiavel": "taxa entregue ≥95% com n≥20 por faixa de d_vis × categoria. A calibração desta frente é PROPORCIONAL (n menor, sem travar render do corpo): relata taxa+IC por faixa e NÃO fecha o C2 — fechamento exige n≥20/faixa em janela exclusiva.",
        "faixas_d_vis": [[0, 4], [4, 6], [6, 8], [8, 10], [10, 13], [13, 999]],
        "meta": "d_vis ≤6px na borda (herdada, agora sobre pegada visível)",
    },
    "passe_id": {
        "taxonomia": "figure.LABELS 0..12 (fundo,cabeca,cabelo,peito_E,peito_D,barriga,nadega_E,nadega_D,coxa_E,coxa_D,braco_E,braco_D,outros); E/D anatômicos da personagem — atenção: nomeação _l/_r do jogo é espelhada vs esqueleto ('l' do jogo = mão anatômica direita), mapear pelo osso, não pelo nome.",
        "regra_defeito": "defeito/calombo herda o ID da região hospedeira (mesma malha). ID próprio do defeito invalida a evidência de rótulo.",
        "sem_id": "rótulo NÃO vale: tudo lê 'sombreamento' (medido: 6px borda peak 0,091 e pele 0,070, ambos 'sombreamento'). Modo degradado declarado passe_id=false; veredito não aprova sem ID nem declaração.",
        "godot": "ver codigo/PASSE_ID_GODOT.md (não executado nesta frente: Godot ocupado, offline primeiro)",
    },
    "normativo": {
        "sem_roupa": True,
        "hide": ["dress_001*", "panties_001*"],
        "nunca_ocultar": ["body_010*"],
        "diag": "separado/rotulado, fora da folha normativa (build recusa diag=True)",
        "v30": "lado a lado com o jogo na mesma pose/enquadramento do vídeo, ou sem_equivalente_declarado+motivo por vista; print isolado recusado no manifesto",
        "gate": "max_local (ew 5x5) tau_vis=0,04 por par; Lucas/PC/S25 portão final",
        "render": "só janela livre / um Godot via /proc; calibração não trava render do corpo (nice, 1 processo)",
    },
    "friccoes_corrigidas": [
        "colisão módulo compare -> importlib nome único (figure no sys.path, declarado)",
        "volume_delta_pct ausente -> global completo sempre presente",
        "centroid ausente p/ recortes -> emitido; bbox fim-exclusivo declarado",
    ],
}


def _atomic_json(path, obj):
    path = Path(path)
    tmp = path.with_name(f".{path.name}.tmp{os.getpid()}")
    tmp.write_text(json.dumps(obj, indent=1, ensure_ascii=False))
    os.replace(tmp, path)


def etapa_spec(ctx):
    _atomic_json(ctx.path("out/spec_c2_id.json"), SPEC)
    md = ["# Spec folha/veredito + passe de ID (C2 redefinido ANTES de recalibrar)", "",
          f"Decisão: {SPEC['decisao']}", f"Fonte: {SPEC['fonte']}", "",
          "## C2 redefinido por pegada visível", ""]
    for k, v in SPEC["c2_redefinido_antes_de_recalibrar"].items():
        md.append(f"- **{k}**: {v}")
    md += ["", "## Passe de ID", ""]
    for k, v in SPEC["passe_id"].items():
        md.append(f"- **{k}**: {v}")
    md += ["", "## Normativo", ""]
    for k, v in SPEC["normativo"].items():
        md.append(f"- **{k}**: {v}")
    md += ["", "## Fricções corrigidas no embrulho v2", ""] + [f"- {f}" for f in SPEC["friccoes_corrigidas"]]
    ctx.write("out/spec_c2_id.md", ("\n".join(md) + "\n").encode())


# ---------------------------------------------------------------- calibração
PRIMS = ["tronco", "cabeca", "braco_d", "braco_e", "coxa_d", "coxa_e", "quadril"]
NOMINAIS = [4, 6, 8, 10, 12, 16]
N_PER = 5  # proporcional: 6 tamanhos x 2 categorias x 5 = 60 tentativas com ID


def _overlap(a, b, pad=2):
    return not (a[2] + pad < b[0] or b[2] + pad < a[0] or a[3] + pad < b[1] or b[3] + pad < a[1])


def _trial(M, comparador, size, cat, seed, com_id=True):
    rng = random.Random(seed)
    for _ in range(80):
        pose = rng.choice(list(M.POSES))
        view = rng.choice(list(M.VIEWS))
        prim = rng.choice(PRIMS)
        yaw, el = M.VIEWS[view]
        scene = {"pose": M.POSES[pose]}
        t = rng.uniform(0.15, 0.85)
        around = rng.uniform(0, 360)
        c, nrm = M.surface_point(scene, prim, t, around)
        cam = -np.array([math.sin(math.radians(yaw)), 0.0, math.cos(math.radians(yaw))])
        facing = float(nrm @ -cam)
        if cat == "pele" and facing < 0.5:
            continue
        if cat == "borda" and abs(facing) > 0.35:
            continue
        r = size * M.pixel_size() / 2
        cand_scene = {**scene, "defects": [{"center": c.tolist(), "radius": r}]}
        rgb_c, id_c, names = M.render(cand_scene, {"yaw": yaw, "elev": el})
        did = max(names)
        foot = id_c == did
        if not foot.any():
            continue
        dil = np.zeros_like(foot)
        dil[1:, :] |= foot[:-1, :]; dil[:-1, :] |= foot[1:, :]
        dil[:, 1:] |= foot[:, :-1]; dil[:, :-1] |= foot[:, 1:]
        got = "borda" if (dil & (id_c == 0)).any() else "pele"
        if got != cat:
            continue
        rgb_r, id_r, names_r = M.render(scene, {"yaw": yaw, "elev": el})
        foot_px = int(foot.sum())
        ys, xs = np.nonzero(foot)
        fb = [int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1]
        if com_id:
            id_pair = (comparador.id_semantico(id_c, names, hospedeiro=prim),
                       comparador.id_semantico(id_r, names_r))
            out = comparador.compare_id(rgb_c, rgb_r, id_pair=id_pair)
        else:
            out = comparador.compare_id(rgb_c, rgb_r, id_pair=None)
        hits = [(i, d) for i, d in enumerate(out["discrepancies"]) if _overlap(d["bbox"], fb)]
        delivered = any(d["visibilidade"] == "visivel" and i < 5 for i, d in hits)
        return {"chave": f"{size}|{cat}|{seed}|{'id' if com_id else 'semid'}",
                "nominal_px": size, "cat": cat, "pose": pose, "view": view, "prim": prim,
                "foot_px": foot_px, "d_vis": round(2 * math.sqrt(foot_px / math.pi), 2),
                "entregue": delivered, "qualquer_regiao": bool(hits),
                "peak": max((d["peak_max_local"] for _, d in hits), default=0.0),
                "tipos": [d["tipo"] for _, d in hits],
                "regioes": [d["regiao"] for _, d in hits],
                "regiao_esperada": comparador.LABELS[comparador.PRIM_PARA_ROTULO[prim]],
                "extras": len(out["discrepancies"]) - len(hits)}
    return {"chave": f"{size}|{cat}|{seed}|{'id' if com_id else 'semid'}",
            "nominal_px": size, "cat": cat, "invalida": True}


def _wilson(k, n):
    if n == 0:
        return [None, None]
    z, p = 1.96, k / n
    den = 1 + z * z / n
    cen = (p + z * z / (2 * n)) / den
    half = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / den
    return [round(max(0.0, cen - half), 3), round(min(1.0, cen + half), 3)]


def _fig_rgb(Y, al):
    g = np.clip(Y, 0, 1)
    bg = np.array([0.10, 0.12, 0.16])
    rgb = g[..., None] * np.array([1.0, 0.92, 0.85]) + (1 - al[..., None]) * bg
    return np.clip(rgb * 255, 0, 255).astype(np.uint8)


def etapa_calibracao(ctx):
    """Proporcional sob contenção extrema (medido: analyze ~20s, render figura ~8s):
    figura procedural do próprio refcompare, ID semântico verdadeiro, defeito
    'massa' na MESMA região (como na malha real). Pegada visível = pixels onde
    rótulo ou silhueta mudam vs referência. Não fecha C2 (n/faixa < 20)."""
    import comparador_id as comparador
    sys.path.insert(0, "/home/hatch/workspace/claude-sandbox/refcompare-r4/tools/refcompare/python_mirror")
    import figure
    t0 = time.time()
    parcial_path = ctx.path("out/tentativas.json")
    feitas = {}
    if parcial_path.exists():
        try:
            feitas = {t["chave"]: t for t in json.loads(parcial_path.read_text())}
        except Exception:
            feitas = {}
    refs = {}

    def ref(view):
        if view not in refs:
            refs[view] = figure.render(view)
        return refs[view]

    jobs = []
    for view in ("frente", "costas"):
        for label in (9, 4, 5, 11):
            for sx in (1.03, 1.06, 1.10, 1.16):
                jobs.append((view, label, sx, True))
    for label in (9, 4, 5, 11):  # subconjunto sem ID: rótulo não vale
        jobs.append(("frente", label, 1.10, False))
    for view, label, sx, com_id in jobs:
        chave = f"fig|{view}|{label}|{sx}|{'id' if com_id else 'semid'}"
        if chave in feitas:
            continue
        yr, ar, lab_r = ref(view)
        yc, ac, lab_c = figure.render(view, defects=[{"kind": "massa", "label": label,
                                                      "sx": sx, "sy": 1.0, "sz": 1.0}])
        foot = (lab_c != lab_r) | ((ac >= 0.5) != (ar >= 0.5))
        foot_px = int(foot.sum())
        if foot_px == 0:
            feitas[chave] = {"chave": chave, "invalida": True}
            _atomic_json(parcial_path, list(feitas.values()))
            continue
        ys, xs = np.nonzero(foot)
        fb = [int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1]
        dil = np.zeros_like(foot)
        dil[1:, :] |= foot[:-1, :]; dil[:-1, :] |= foot[1:, :]
        dil[:, 1:] |= foot[:, :-1]; dil[:, :-1] |= foot[:, 1:]
        cat = "borda" if (dil & (lab_r == 0)).any() else "pele"
        if com_id:
            out = comparador.compare_id(_fig_rgb(yc, ac), _fig_rgb(yr, ar),
                                        id_pair=(lab_c.astype(np.int64), lab_r.astype(np.int64)))
        else:
            out = comparador.compare_id(_fig_rgb(yc, ac), _fig_rgb(yr, ar), id_pair=None)
        hits = [(i, d) for i, d in enumerate(out["discrepancies"]) if _overlap(d["bbox"], fb)]
        feitas[chave] = {
            "chave": chave, "view": view, "label": label, "sx": sx, "cat": cat,
            "foot_px": foot_px, "d_vis": round(2 * math.sqrt(foot_px / math.pi), 2),
            "entregue": any(d["visibilidade"] == "visivel" and i < 5 for i, d in hits),
            "qualquer_regiao": bool(hits),
            "peak": max((d["peak_max_local"] for _, d in hits), default=0.0),
            "tipos": [d["tipo"] for _, d in hits],
            "regioes": [d["regiao"] for _, d in hits],
            "regiao_esperada": comparador.LABELS[label],
            "extras": len(out["discrepancies"]) - len(hits)}
        _atomic_json(parcial_path, list(feitas.values()))  # retomável por tentativa
    tent = list(feitas.values())
    c1 = []
    for view in ("frente", "costas"):
        yr, ar, lab_r = ref(view)
        out = comparador.compare_id(_fig_rgb(yr, ar), _fig_rgb(yr, ar),
                                    id_pair=(lab_r.astype(np.int64), lab_r.astype(np.int64)))
        c1.append({"view": view, "discrepancias": len(out["discrepancies"]),
                   "max_local": out["global"]["max_local"]})
    faixas = SPEC["c2_redefinido_antes_de_recalibrar"]["faixas_d_vis"]
    tabela = {}
    for cat in ("borda", "pele"):
        tabela[cat] = {}
        for lo, hi in faixas:
            v = [t for t in tent if t.get("cat") == cat and not t.get("invalida")
                 and t["chave"].endswith("|id") and lo <= t["d_vis"] < hi]
            k = sum(t["entregue"] for t in v)
            tabela[cat][f"{lo}-{hi if hi < 999 else 'inf'}"] = {
                "n": len(v), "entregue": k, "taxa": round(k / len(v), 3) if v else None,
                "ic95_wilson": _wilson(k, len(v)),
                "peak_mediano": round(float(np.median([t["peak"] for t in v])), 4) if v else None}
    com = [t for t in tent if t["chave"].endswith("|id") and not t.get("invalida") and t["tipos"]]
    sem = [t for t in tent if t["chave"].endswith("semid") and not t.get("invalida") and t["tipos"]]

    def dist(ts):
        d = {}
        for t in ts:
            for tp in t["tipos"]:
                d[tp] = d.get(tp, 0) + 1
        return d

    regiao_ok = sum(1 for t in com if t["regiao_esperada"] in t["regioes"])
    cal = {
        "desenho": "proporcional sob contenção: figura procedural refcompare (ID verdadeiro), "
                   "massa sx 1.03-1.16 em coxa_D/peito_D/barriga/braco_D x frente/costas com ID "
                   "(32) + sem ID sx1.10 frente (4) + C1 idênticos (2); 1 processo nice; "
                   "NÃO fecha C2 (exige n>=20/faixa, janela exclusiva)",
        "duracao_s": round(time.time() - t0, 1),
        "tentativas": len(tent), "invalidas": sum(1 for t in tent if t.get("invalida")),
        "C1_identicos": {"pares": len(c1), "discrepancias_total": sum(c["discrepancias"] for c in c1),
                         "detalhe": c1},
        "C2_por_pegada_visivel": tabela,
        "rotulos_com_id": dist(com), "rotulos_sem_id": dist(sem),
        "regiao_correta_com_id": f"{regiao_ok}/{len(com)}",
        "leitura": "preencher no relatório a partir da tabela; d_min confiável só com n>=20/faixa",
    }
    _atomic_json(ctx.path("out/calibracao.json"), cal)
    _atomic_json(parcial_path, tent)


# ---------------------------------------------------------------- folha demo
def etapa_folha(ctx):
    import comparador_id as comparador
    import folha_veredito as fv
    sys.path.insert(0, "/home/hatch/workspace/claude-sandbox/refcompare-r4/tools/refcompare/python_mirror")
    import figure
    imgs = ctx.path("imgs")
    imgs.mkdir(exist_ok=True)
    man = {"package_id": "infra3-demo-sintetica", "sem_roupa": True,
           "hide": ["dress_001*", "panties_001*"], "vistas": ["frente", "costas"],
           "titulo": "FOLHA DEMO SINTÉTICA — figura procedural, NÃO é print do jogo",
           "subtitulo": "sem equivalente direto no V30 (declarado): demonstra folha/veredito/ID; "
                        "uso real exige V30 lado a lado na mesma pose/enquadramento",
           "referencia": {}, "variantes": {"antes": {}, "depois": {}}, "top_k": 3,
           "sem_referencia_declarado": {"costas": "vista sem equivalente na referência desta demo (C4)"}}
    for view in ("frente", "costas"):
        yr, ar, lab_r = figure.render(view)
        if view != "costas":
            Image.fromarray(_fig_rgb(yr, ar)).save(imgs / f"ref_{view}.png")
            Image.fromarray(lab_r.astype(np.uint8)).save(imgs / f"ref_{view}.id.png")
            man["referencia"][view] = {"image": str(imgs / f"ref_{view}.png"),
                                       "id": str(imgs / f"ref_{view}.id.png"),
                                       "sem_equivalente_declarado": True,
                                       "motivo_sem_equivalente": "demo sintética: sem frame V30 equivalente"}
        for vn, sx in (("antes", 1.16), ("depois", 1.05)):
            yc, ac, lab_c = figure.render(view, defects=[{"kind": "massa", "label": 9,
                                                          "sx": sx, "sy": 1.0, "sz": 1.0}])
            Image.fromarray(_fig_rgb(yc, ac)).save(imgs / f"{vn}_{view}.png")
            Image.fromarray(lab_c.astype(np.uint8)).save(imgs / f"{vn}_{view}.id.png")
            man["variantes"][vn][view] = {"image": str(imgs / f"{vn}_{view}.png"),
                                          "id": str(imgs / f"{vn}_{view}.id.png")}
    rep = fv.build(man, ctx.path("out"), comparador.compare_id)
    _atomic_json(ctx.path("out/manifesto_demo.json"), man)
    return rep


# ---------------------------------------------------------------- validação
def etapa_validacao(ctx):
    import folha_veredito as fv
    rep = json.loads(ctx.path("out/relatorio.json").read_text())
    cal = json.loads(ctx.path("out/calibracao.json").read_text())
    v = fv.load_veredito(ctx.path("out/veredito.json"))
    checks = {}
    checks["C1_identicos_zero"] = cal["C1_identicos"]["discrepancias_total"] == 0
    checks["C4_sem_referencia_declaradas"] = sorted(rep["sem_referencia"]) == ["antes/costas", "depois/costas"]
    checks["C5_escala_unica"] = len(rep["escala_celulas"]) == 1
    checks["folha_existe"] = ctx.path("out/folha_demo.png").stat().st_size > 10000
    checks["veredito_valida"] = fv.validate_veredito(v)
    checks["veredito_nasce_pendente"] = all(e["status"] == "pendente"
                                            for per in v["vistas"].values() for e in per.values())
    # C6: aprovar frente/depois em cópia, mudar hash de lado/depois -> só ele volta
    import copy
    v2 = copy.deepcopy(v)
    v2["vistas"]["frente"]["depois"]["status"] = "aprovado"
    rep2 = copy.deepcopy(rep)
    rep2["pares"]["depois/costas"]["imagem_sha256"] = "0" * 64
    todo = fv.to_review(v2, rep2)
    checks["C6_herda_aprovado_hash_igual"] = ("depois", "frente") not in [(a, b) for a, b, _ in todo]
    checks["C6_hash_mudado_revisa"] = ("depois", "costas") in [(a, b) for a, b, _ in todo]
    # testes negativos do manifesto normativo
    base = json.loads(ctx.path("out/manifesto_demo.json").read_text())
    neg = {}
    for nome, mut in [
            ("hide_body_010_recusado", lambda m: m.update(hide=["body_010*"])),
            ("hide_fora_normativo_recusado", lambda m: m.update(hide=["hair_001*"])),
            ("com_roupa_recusado", lambda m: m.update(sem_roupa=False)),
            ("diag_na_normativa_recusado", lambda m: m.update(diag=True)),
            ("sem_v30_nem_declaracao_recusado",
             lambda m: m["referencia"]["frente"].pop("sem_equivalente_declarado"))]:
        m = copy.deepcopy(base)
        mut(m)
        try:
            fv.validar_manifesto(m)
            neg[nome] = False
        except ValueError:
            neg[nome] = True
    checks.update(neg)
    checks["max_local_presente_todos_pares"] = all(
        "max_local" in e.get("global", {}) for e in rep["pares"].values() if not e.get("sem_referencia"))
    checks["rotulo_vale_com_id"] = all(
        d["rotulo_vale"] for e in rep["pares"].values() for d in e["discrepancies"])
    out = {"checks": checks, "todos_passam": all(checks.values()),
           "nota": "validação offline sintética; corpo real/V30/S25 fora do alcance desta frente"}
    _atomic_json(ctx.path("out/validacao.json"), out)


# ---------------------------------------------------------------- relatório
def etapa_relatorio(ctx):
    cal = json.loads(ctx.path("out/calibracao.json").read_text())
    rep = json.loads(ctx.path("out/relatorio.json").read_text())
    val = json.loads(ctx.path("out/validacao.json").read_text())
    linhas = ["# Relatório — infra 3: folha/veredito sobre comparador real com passe de ID", "",
              "Scratch, sem commit/push/integração. Offline (Godot ocupado por outras frentes; "
              "nenhum render do corpo foi travado nem executado). Demo sintética ≠ print do jogo; "
              "Lucas/PC/S25 segue portão final.", "",
              "## O que foi padronizado", "",
              "- `codigo/comparador_id.py`: embrulho v2 do refcompare-r4 com passe de ID semântico "
              "(fricções `compare`/`volume_delta_pct`/`centroid` corrigidas; sem ID o rótulo é "
              "declarado inválido).",
              "- `codigo/folha_veredito.py`: folha REF|ANTES|DEPOIS com discrepância ao lado do "
              "avanço (rodapé + recortes mesma janela, peak antes→depois), veredito/2, manifesto "
              "normativo validado (sem roupa, hide só dress_001*+panties_001*, nunca body_010*, "
              "DIAG fora, V30 ou sem-equivalente declarado, gate max_local).",
              "- `codigo/PASSE_ID_GODOT.md`: como gerar o passe de ID nos renders reais (não executado).",
              "- Checkpoint por frente desde o nascimento (`frente/front.json` + `checkpoint.json`); "
              "calibração retomável por tentativa.", "",
              "## C2 redefinido (antes de recalibrar)", "",
              "Tamanho = pegada visível (d_vis do passe de ID), categoria pelo ID, entregue = C3. "
              "Critério antigo segue REPROVADO como escrito; o novo não é afrouxamento retroativo, "
              "é a redefinição registrada pelo autor/verificação.", "",
              "## Calibração proporcional (medida aqui)", "",
              f"- Desenho: {cal['desenho']}",
              f"- Tentativas: {cal['tentativas']} (inválidas {cal['invalidas']}), duração da última execução {cal['duracao_s']}s (retomada por tentativa; 1ª passagem ~896s sob contenção, nice).",
              f"- C1 idênticos: {cal['C1_identicos']['pares']} pares, "
              f"{cal['C1_identicos']['discrepancias_total']} discrepâncias.",
              f"- Rótulos com ID: {cal['rotulos_com_id']}",
              f"- Rótulos sem ID (subconjunto): {cal['rotulos_sem_id']}",
              f"- Região correta com ID: {cal['regiao_correta_com_id']}", "",
              "| categoria | faixa d_vis | n | entregue | taxa | IC95 | peak mediano |",
              "|---|---|---|---|---|---|---|"]
    for cat, tab in cal["C2_por_pegada_visivel"].items():
        for faixa, t in tab.items():
            linhas.append(f"| {cat} | {faixa} | {t['n']} | {t['entregue']} | {t['taxa']} | "
                          f"{t['ic95_wilson']} | {t['peak_mediano']} |")
    linhas += ["", "## Folha demo + validação", "",
               f"- Sem referência declaradas: {rep['sem_referencia']}; escala células {rep['escala_celulas']}; "
               f"regressões/avanço: {json.dumps(rep['regressoes'], ensure_ascii=False)}",
               f"- Checks: {json.dumps(val['checks'], ensure_ascii=False)}",
               f"- Todos passam: {val['todos_passam']}", "",
               "## Limites honestos", "",
               "- Achado da calibração: d_vis sozinho mistura fita fina comprida com disco — as "
               "falhas concentram em sx=1,03 (pegada ~1px de largura, d_vis 6-13) e no braço fino; "
               "entrega sobe com a LARGURA da pegada, não só com a área. Próxima calibração deve "
               "estratificar também por largura visível (2×EDTmax da pegada) antes de declarar d_min.",
               "- Sem ID: região sempre 'outros' e pele-sobre-pele lê 'sombreamento'; com ID a "
               "região acertou em todas as tentativas entregues e o tipo dominante é massa_maior.",
               "- Calibração proporcional NÃO fecha o C2 (n/faixa < 20; IC largo). Fechar exige "
               "janela exclusiva, n≥20 por faixa×categoria, sem travar render do corpo.",
               "- Figura sintética: defeito herda ID do hospedeiro por construção; na Hibana o ID "
               "vem da malha real (PASSE_ID_GODOT.md) e precisa de um render real conferido "
               "(valores únicos 0..12, body_010 visível) antes de o rótulo valer no jogo.",
               "- Sem frame V30 nesta demo (declarado na folha); comparação real é V30 lado a lado "
               "na mesma pose/enquadramento ou declaração de sem-equivalente por vista.",
               "- Tempos sob contenção não são comparáveis; nenhum número de tempo é critério aqui.",
               "- Nada integrado: adoção = frentes passarem manifesto a folha_veredito.build + "
               "renders com .id.png; orquestrador continua fora.", ""]
    ctx.write("out/RELATORIO.md", ("\n".join(linhas) + "\n").encode())
    arquivos = {}
    for p in sorted(SCRATCH.rglob("*")):
        if p.is_file() and p.name not in ("manifesto.json", ".lock", "checkpoint.json", "DONE") and ".tmp" not in p.name:
            arquivos[str(p.relative_to(SCRATCH))] = hashlib.sha256(p.read_bytes()).hexdigest()
    _atomic_json(ctx.path("out/manifesto.json"),
                 {"schema": "manifesto-infra3/1", "arquivos_sha256": arquivos,
                  "retomar": "nice -n 19 venv python codigo/run.py  (pula etapas com hash conferindo; "
                             "calibração retoma por tentativa)"})


REGISTRY = {"spec": etapa_spec, "calibracao": etapa_calibracao, "folha": etapa_folha,
            "validacao": etapa_validacao, "relatorio": etapa_relatorio}
