#!/usr/bin/env python3
"""Kit folha/veredito/ID v3 — BIBLIOTECA UNICA (um arquivo, sem fork por frente).

Consolida, sem importar codigo de outra frente:
 1. validar manifesto da folha (normativo infra3 + estrito 3b)  -> `validar --estrito`
 2. conferir passe de ID real offline (3b)                      -> `conferir-id`
 3. desenho C2 pre-registrado 3c: estratos largura exata x categoria x d_vis,
    poder/IC (Wilson + Clopper-Pearson), regras de decisao     -> `poder`, `desenho`
 4. gerador procedural deterministico de defeitos com largura EXATA medida
    (aceitacao so por geometria, antes de qualquer desfecho)    -> `plano`
 5. analise confirmatória do C2 (tabelas + decisao congelada)   -> `analisar`

Normativo (nao negociavel aqui): validacao SEM ROUPA, hide exatamente
dress_001*+panties_001*, nunca body_010*, DIAG fora da folha normativa,
V30 lado a lado ou sem-equivalente declarado COM MOTIVO por vista,
gate max_local tau=0,04, veredito nasce pendente, Lucas/PC/S25 portao final.
Nada aqui aprova corpo nem fecha C2 sozinho: C2 fecha com os dados do plano
executado em janela exclusiva + julgamento do Lucas.
"""
import argparse, hashlib, json, math, sys
from pathlib import Path

import numpy as np

LABELS = {0: "fundo", 1: "cabeca", 2: "cabelo", 3: "peito_E", 4: "peito_D",
          5: "barriga", 6: "nadega_E", 7: "nadega_D", 8: "coxa_E", 9: "coxa_D",
          10: "braco_E", 11: "braco_D", 12: "outros"}
TAU_VIS = 0.04
HIDE_NORMATIVO = ["dress_001*", "panties_001*"]

# ---------------------------------------------------------------- manifesto
def validar_manifesto(man, estrito=False):
    """Normativo infra3; estrito=True acrescenta o que a 3b cobrou a mais."""
    erros = []
    if man.get("diag"):
        erros.append("pacote DIAG nao entra na folha normativa (separado/rotulado)")
    if not man.get("sem_roupa"):
        erros.append("sem_roupa != true: validacao do corpo e sempre sem roupa")
    for h in man.get("hide", []):
        base = h.rstrip("*")
        if base.startswith("body_010"):
            erros.append(f"hide proibido no normativo: {h} (nunca body_010*)")
        elif not (base.startswith("dress_001") or base.startswith("panties_001")):
            erros.append(f"hide fora do normativo dress_001*+panties_001*: {h}")
    for view, ref in man.get("referencia", {}).items():
        if not ref.get("v30_frame") and not ref.get("sem_equivalente_declarado"):
            erros.append(f"vista {view}: sem v30_frame nem sem_equivalente_declarado"
                         " — print isolado nao basta")
    for view in man.get("vistas", []):
        if view not in man.get("referencia", {}) and \
                not man.get("sem_referencia_declarado", {}).get(view):
            erros.append(f"vista {view} sem referencia e sem declaracao de sem-equivalente")
    if estrito:
        if sorted(man.get("hide", [])) != sorted(HIDE_NORMATIVO):
            erros.append(f"hide deve ser exatamente {HIDE_NORMATIVO}, veio {man.get('hide')}")
        if not man.get("vistas"):
            erros.append("vistas vazio")
        if len(man.get("variantes", {})) < 1:
            erros.append("sem variantes")
        for view, ref in man.get("referencia", {}).items():
            if ref.get("sem_equivalente_declarado") and not ref.get("motivo_sem_equivalente"):
                erros.append(f"vista {view}: sem_equivalente_declarado sem motivo")
            if not ref.get("image"):
                erros.append(f"vista {view}: referencia sem image")
            if not ref.get("id"):
                erros.append(f"vista {view}: referencia sem id (.id.png)")
        for vn, per in man.get("variantes", {}).items():
            for view in man.get("vistas", []):
                cel = per.get(view)
                if cel is None:
                    erros.append(f"{vn}/{view}: celula ausente (declare a vista ou remova de vistas)")
                elif not cel.get("image") or not cel.get("id"):
                    erros.append(f"{vn}/{view}: exige image E id (.id.png) — sem ID o rotulo nao vale")
    if erros:
        raise ValueError("manifesto recusado: " + "; ".join(erros))
    return True

# ---------------------------------------------------------------- passe de ID
def _sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def decodificar_id(id_img, cod="auto"):
    r = id_img[..., 0].astype(np.int64) if id_img.ndim == 3 else id_img.astype(np.int64)
    unicos = sorted(set(r.flatten().tolist()))
    if cod == "auto":
        cod = "x16" if any(v > 12 for v in unicos) else "cru"
    lab = np.round(r / 16).astype(np.int64) if cod == "x16" else r
    return lab, cod, unicos

def conferir_passe_id(cor_path, id_path, cod="auto", espera=(), iou_min=0.90):
    """Prova que o .id.png e um passe semantico utilizavel (nao abre Godot)."""
    from PIL import Image
    cor = np.asarray(Image.open(cor_path))
    id_img = np.asarray(Image.open(id_path))
    erros, avisos = [], []
    if cor.shape[:2] != id_img.shape[:2]:
        return {"passa": False, "erros": [f"resolucao ID {id_img.shape[:2]} != cor {cor.shape[:2]}"],
                "avisos": []}
    lab, cod_usada, unicos_crus = decodificar_id(id_img, cod)
    unicos = sorted(set(lab.flatten().tolist()))
    fora = [v for v in unicos if v < 0 or v > 12]
    if fora:
        erros.append(f"rotulos fora de 0..12 apos decodificar ({cod_usada}): {fora}")
    if cod_usada == "x16" and any(v % 16 not in (0, 1, 15) for v in unicos_crus):
        avisos.append("valores crus nao multiplos de 16: AA/tonemap no passe de ID? (MSAA OFF)")
    areas = {LABELS.get(v, str(v)): int((lab == v).sum()) for v in unicos}
    if areas.get("fundo", 0) == 0:
        avisos.append("sem fundo (0): enquadramento fecha no corpo ou fundo errado")
    for v in espera:
        if areas.get(LABELS[v], 0) == 0:
            erros.append(f"regiao esperada ausente: {LABELS[v]} ({v}) — oclusao precisa ser explicada")
    if cor.ndim == 3 and cor.shape[2] == 4:
        sil_cor = cor[..., 3] >= 128
    else:
        bg = cor[0, 0].astype(int)
        sil_cor = np.abs(cor[..., :3].astype(int) - bg).max(axis=2) > 12
        avisos.append("cor sem alfa: silhueta estimada vs cor do canto; IoU e indicativo")
    sil_id = lab > 0
    inter, uniao = int((sil_cor & sil_id).sum()), int((sil_cor | sil_id).sum())
    iou = inter / uniao if uniao else 0.0
    if iou < iou_min:
        erros.append(f"IoU silhueta cor x ID {iou:.3f} < {iou_min}: body_010 oculto, "
                     "hide errado ou camera diferente entre passes")
    centroides = {}
    for v in unicos:
        if v == 0:
            continue
        ys, xs = np.nonzero(lab == v)
        centroides[LABELS.get(v, str(v))] = [round(float(xs.mean()), 1), round(float(ys.mean()), 1)]
    return {"passa": not erros, "erros": erros, "avisos": avisos, "codificacao": cod_usada,
            "valores_crus_unicos": unicos_crus, "rotulos_unicos": unicos, "areas_px": areas,
            "centroides_xy": centroides, "iou_silhueta_cor_id": round(iou, 4),
            "cor_sha256": _sha(cor_path), "id_sha256": _sha(id_path),
            "nota_ed": "E/D anatomicos: conferir centroides com pose assimetrica conhecida; "
                       "nome _l/_r do jogo e espelhado vs esqueleto"}

# ---------------------------------------------------------------- estatistica
def _binom_pmf(k, n, p):
    return math.comb(n, k) * p ** k * (1 - p) ** (n - k)

def binom_sf(k, n, p):
    """P(X >= k)."""
    return sum(_binom_pmf(i, n, p) for i in range(k, n + 1))

def binom_cdf(k, n, p):
    """P(X <= k)."""
    return sum(_binom_pmf(i, n, p) for i in range(0, k + 1))

def wilson(k, n, z=1.959964):
    if n == 0:
        return [None, None]
    p, den = k / n, 1 + z * z / n
    cen = (p + z * z / (2 * n)) / den
    half = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / den
    return [round(max(0.0, cen - half), 4), round(min(1.0, cen + half), 4)]

def clopper_pearson(k, n, alpha=0.05):
    """IC exato bilateral (conservador por construcao; Agresti-Coull 1998)."""
    if n == 0:
        return [None, None]
    def bisect(fn, alvo):
        lo, hi = 0.0, 1.0
        for _ in range(80):
            mid = (lo + hi) / 2
            if fn(mid) < alvo:
                lo = mid
            else:
                hi = mid
        return (lo + hi) / 2
    lower = 0.0 if k == 0 else bisect(lambda p: binom_sf(k, n, p), alpha / 2)
    # upper: P(X<=k|p) decresce em p -> inverte o sinal via 1-cdf
    upper = 1.0 if k == n else bisect(lambda p: 1 - binom_cdf(k, n, p), 1 - alpha / 2)
    return [round(lower, 4), round(upper, 4)]

def cp_lower_unilateral(k, n, conf=0.95):
    """Limite inferior unilateral exato: o numero do a90/95 (POD a conf)."""
    if k == 0:
        return 0.0
    lo, hi = 0.0, 1.0
    for _ in range(80):
        mid = (lo + hi) / 2
        if binom_sf(k, n, mid) < 1 - conf:
            lo = mid
        else:
            hi = mid
    return round((lo + hi) / 2, 4)

def n_minimo_forte(p_alvo, falhas, conf=0.95):
    """Menor n com <=falhas falhas demonstrando POD>=p_alvo a `conf` (success-run)."""
    n = falhas + 1
    while binom_cdf(falhas, n, 1 - p_alvo) > 1 - conf:
        n += 1
    return n

def poder_herdado(n, p, taxa_min=0.95):
    """P(observar taxa >= taxa_min) se a POD verdadeira for p. Criterio herdado C2."""
    k_min = math.ceil(taxa_min * n - 1e-9)
    return k_min, round(binom_sf(k_min, n, p), 4)

# ---------------------------------------------------------------- desenho C2 3c
# Pre-registrado ANTES de qualquer dado confirmatorio. Mudar qualquer numero
# daqui depois de ver desfecho = emenda datada + re-hash, nunca edicao silenciosa.
DESENHO_C2 = {
    "schema": "desenho-c2-3c/1",
    "pergunta": "qual a menor largura visivel exata em que o comparador entrega "
                "a discrepancia (peak max_local>tau sobrepondo a pegada, top-5) "
                "de forma confiavel, por categoria borda/pele?",
    "larguras_exatas": [2.0, 2.828, 4.0],   # 2*EDTmax; piso da definicao e 2.0
    "categorias": ["borda", "pele"],
    "faixas_d_vis": [[6, 10], [10, 14], [14, 999]],
    "n_por_estrato_primario": 30,           # largura x categoria (6 estratos)
    "n_por_celula_d_vis": 10,               # dentro do estrato: 10/10/10
    "total_confirmatorio": 180,
    "tau_vis": TAU_VIS,
    "entregue": "blob top-5 com peak>tau e bbox sobrepondo bbox da pegada +-2px "
                "(definicao entregue_c3 da spec infra3, congelada)",
    "criterio_herdado": "taxa observada >=0.95 no estrato (n=30 => >=29/30); "
                        "continuidade com o C2 infra3 (n>=20/faixa x categoria)",
    "criterio_forte90": "30/30 => limite inferior CP unilateral 95% >=0.90 "
                        "(analogo a90/95 do POD hit/miss, MIL-HDBK-1823A)",
    "limiar_confiavel": "menor largura em que borda E pele passam no herdado E a "
                        "largura seguinte nao reprova feio (taxa agrupada borda+pele "
                        ">=0.90; guarda de monotonicidade); nao-monotono => sem limiar, "
                        "anomalia reportada, modelo logistico vira leitura principal",
    "dose_pele_delta_y": [0.08, -0.08, 0.16, -0.16],  # 2x e 4x tau, balanceada
    "subfamilias": {"borda": ["fora", "dentro"], "pele": ["sombra", "fronteira"]},
    "familias_forma": ["capsula", "elipse", "arco"],
    "aceitacao_gerador": "SO geometria medida pre-desfecho: largura exata do alvo "
                         "(tol 0.01), d_vis na faixa, categoria pela pegada vs fundo, "
                         "1 componente, margem >=3px da borda do quadro; rejeitado "
                         "nunca chega ao comparador (sem selecao por desfecho)",
    "invalidos": "crash do comparador ou pegada divergente do plano: substituir pelo "
                 "proximo da stream de seeds do estrato, contar e reportar; exclusao "
                 "por desfecho proibida",
    "parada": "n fixo; sem olhar intermediario confirmatorio; checkpoint retoma sem refazer",
    "multiplicidade": "6 estratos; afirmacao forte reporta tambem CP com alpha/6 (Bonferroni)",
    "secundarios": ["logistica POD ~ largura + log(d_vis) + categoria + dose",
                    "peak (sinal, analogo a-vs-a) vs largura",
                    "celulas largura x categoria x d_vis descritivas (n=10, IC largo declarado)"],
    "piloto": "18 jobs (1/celula) em namespace de seed separado, EXCLUIDOS do "
              "confirmatorio; serve so para provar gerador+pipeline",
    "seed_confirmatorio": "c2-3c-confirmatorio-v1",
    "seed_piloto": "c2-3c-piloto-v1",
}

def tabela_poder_ic():
    linhas = []
    for n in (20, 30, 40, 59, 93):
        k_min, _ = poder_herdado(n, 0.95)
        linhas.append({
            "n": n, "k_min_herdado_95": k_min,
            "poder_se_pod_0.80": poder_herdado(n, 0.80)[1],
            "poder_se_pod_0.90": poder_herdado(n, 0.90)[1],
            "poder_se_pod_0.95": poder_herdado(n, 0.95)[1],
            "poder_se_pod_0.99": poder_herdado(n, 0.99)[1],
            "wilson95_em_k_min": wilson(k_min, n),
            "cp95_em_k_min": clopper_pearson(k_min, n),
            "cp_lower95_unilateral_em_k_min": cp_lower_unilateral(k_min, n),
            "cp_lower95_unilateral_sem_falha": cp_lower_unilateral(n, n),
            "wilson95_sem_falha": wilson(n, n)})
    forte = {f"pod>={p}_conf95_falhas<={f}": n_minimo_forte(p, f)
             for p in (0.90, 0.95) for f in (0, 1, 2)}
    return {"por_n": linhas, "n_minimo_forte": forte,
            "leitura": "n=20 herdado (19/20) tem CP inferior bilateral 0.751 / unilateral 0.784: NAO "
                       "demonstra POD 95% a 95% de confianca (isso pede 59/59 ou "
                       "93 com <=1 falha). n=30 sem falha demonstra POD>=0.90 a "
                       "95% (a90/95). O herdado e criterio de triagem com "
                       "continuidade; o forte e a afirmacao com confianca."}

def simular_decisao(cenarios, reps=4000, seed=20261214):
    """P(declarar limiar) sob POD verdadeiras por largura x categoria, n=30/estrato."""
    rng = np.random.default_rng(seed)
    larg = DESENHO_C2["larguras_exatas"]
    saida = {}
    for nome, pod in cenarios.items():  # pod[(largura, cat)] = p
        declara = {str(l): 0 for l in larg}
        sem_limiar = 0
        for _ in range(reps):
            passa, ks = {}, {}
            for l in larg:
                for cat in ("borda", "pele"):
                    k = rng.binomial(30, pod[(l, cat)])
                    ks[(l, cat)] = k
                    passa[(l, cat)] = k >= 29
            limiar = None
            for i, l in enumerate(larg):
                guarda = i == len(larg) - 1 or \
                    (ks[(larg[i + 1], "borda")] + ks[(larg[i + 1], "pele")]) / 60 >= 0.90
                if passa[(l, "borda")] and passa[(l, "pele")] and guarda:
                    limiar = l
                    break
            if limiar is None:
                sem_limiar += 1
            else:
                declara[str(limiar)] += 1
        saida[nome] = {"p_declara_limiar": {k: round(v / reps, 4) for k, v in declara.items()},
                       "p_sem_limiar": round(sem_limiar / reps, 4), "reps": reps}
    return saida

CENARIOS = {
    "A_salto_3b": {(2.0, "borda"): 0.35, (2.0, "pele"): 0.35,
                   (2.828, "borda"): 0.97, (2.828, "pele"): 0.97,
                   (4.0, "borda"): 0.99, (4.0, "pele"): 0.99},
    "B_gradual": {(2.0, "borda"): 0.80, (2.0, "pele"): 0.70,
                  (2.828, "borda"): 0.90, (2.828, "pele"): 0.85,
                  (4.0, "borda"): 0.97, (4.0, "pele"): 0.95},
    "C_pele_atrasada": {(2.0, "borda"): 0.50, (2.0, "pele"): 0.35,
                        (2.828, "borda"): 0.97, (2.828, "pele"): 0.80,
                        (4.0, "borda"): 0.99, (4.0, "pele"): 0.97},
    "D_tudo_fraco": {(l, c): 0.90 for l in (2.0, 2.828, 4.0) for c in ("borda", "pele")},
}

# ---------------------------------------------------------------- gerador C2
# Deterministico por seed textual: mesma seed+slot => mesmo job, byte a byte no
# plano. A figura hospedeira e a procedural do espelho refcompare (ID verdadeiro,
# nenhum asset do produto); o defeito e uma pegada plantada com geometria MEDIDA.
_MIRROR = "/home/hatch/workspace/claude-sandbox/refcompare-r4/tools/refcompare/python_mirror"
_HOSTS = {}
_CACHE_VISTA = {}

def hospedeiro(view):
    if view not in _HOSTS:
        if _MIRROR not in sys.path:
            sys.path.insert(0, _MIRROR)
        import figure  # espelho refcompare; declarado, nao forkado
        _HOSTS[view] = figure.render(view)  # (Y premultiplicado, alfa, rotulos)
    return _HOSTS[view]

def medir_pegada(mask, alfa_ref):
    """foot/d_vis/largura/categoria da pegada plantada (definicoes congeladas)."""
    from scipy.ndimage import distance_transform_edt, label as cc_label
    foot = int(mask.sum())
    if foot == 0:
        return None
    ys, xs = np.nonzero(mask)
    # recorte com margem: EDT/componentes so na bbox (quadro inteiro por
    # tentativa era o gargalo; resultado identico, margem >=2 basta p/ EDTmax
    # de pegada contida e p/ vizinhanca-4 da categoria)
    y0c, y1c = max(0, ys.min() - 2), min(mask.shape[0], ys.max() + 3)
    x0c, x1c = max(0, xs.min() - 2), min(mask.shape[1], xs.max() + 3)
    mc = mask[y0c:y1c, x0c:x1c]
    edt_max = float(distance_transform_edt(mc).max())
    fg = (alfa_ref >= 0.5)[y0c:y1c, x0c:x1c]
    # categoria: borda = pegada encosta no fundo (vizinhanca-4 toca alfa<0.5 ou
    # a propria pegada esta fora); pele = inteira sobre o corpo sem encostar
    dil = mc.copy()
    dil[1:, :] |= mc[:-1, :]; dil[:-1, :] |= mc[1:, :]
    dil[:, 1:] |= mc[:, :-1]; dil[:, :-1] |= mc[:, 1:]
    encosta_fundo = bool((dil & ~fg).any()) or bool((mc & ~fg).any())
    _, ncomp = cc_label(mc, structure=np.ones((3, 3), int))
    return {"foot_px": foot, "d_vis": round(2 * math.sqrt(foot / math.pi), 3),
            "edt_max": round(edt_max, 3), "largura": round(2 * edt_max, 3),
            "largura_menos1": round(2 * edt_max - 1, 3),
            "categoria": "borda" if encosta_fundo else "pele",
            "bbox_pegada": [int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1],
            "componentes": int(ncomp)}

def _medir_recorte(mc, mx0, my0, alfa_ref):
    """medir_pegada restrita ao recorte da forma (mesmas definicoes)."""
    from scipy.ndimage import distance_transform_edt, label as cc_label
    foot = int(mc.sum())
    if foot == 0:
        return None
    ys, xs = np.nonzero(mc)
    y0c, y1c = max(0, ys.min() - 2), min(mc.shape[0], ys.max() + 3)
    x0c, x1c = max(0, xs.min() - 2), min(mc.shape[1], xs.max() + 3)
    m = mc[y0c:y1c, x0c:x1c]
    edt_max = float(distance_transform_edt(m).max())
    fg = (alfa_ref >= 0.5)[my0 + y0c:my0 + y1c, mx0 + x0c:mx0 + x1c]
    dil = m.copy()
    dil[1:, :] |= m[:-1, :]; dil[:-1, :] |= m[1:, :]
    dil[:, 1:] |= m[:, :-1]; dil[:, :-1] |= m[:, 1:]
    encosta = bool((dil & ~fg).any()) or bool((m & ~fg).any())
    _, ncomp = cc_label(m, structure=np.ones((3, 3), int))
    return {"foot_px": foot, "d_vis": round(2 * math.sqrt(foot / math.pi), 3),
            "edt_max": round(edt_max, 3), "largura": round(2 * edt_max, 3),
            "largura_menos1": round(2 * edt_max - 1, 3),
            "categoria": "borda" if encosta else "pele",
            "bbox_pegada": [int(xs.min()) + mx0, int(ys.min()) + my0,
                            int(xs.max()) + mx0 + 1, int(ys.max()) + my0 + 1],
            "componentes": int(ncomp)}

def _mask_forma(forma, cx, cy, ang, comp, raio, curv, shape):
    """Mascara da forma centrada em (cx,cy); comp=comprimento, raio=meia-largura."""
    H, W = shape
    R = comp / 2 + raio + 3
    x0, x1 = max(0, int(cx - R)), min(W, int(cx + R) + 1)
    y0, y1 = max(0, int(cy - R)), min(H, int(cy + R) + 1)
    jj, ii = np.mgrid[y0:y1, x0:x1].astype(np.float64)
    X, Y = ii + 0.5 - cx, jj + 0.5 - cy
    ca, sa = math.cos(ang), math.sin(ang)
    u, v = ca * X + sa * Y, -sa * X + ca * Y
    if forma == "capsula":
        du = np.maximum(np.abs(u) - comp / 2, 0.0)
        m = np.hypot(du, v) <= raio
    elif forma == "elipse":
        m = (u / max(comp / 2, 1.0)) ** 2 + (v / max(raio, 0.3)) ** 2 <= 1.0
    else:  # arco: fita sobre circulo de raio curv, span pelo comprimento
        # centro do circulo em (0, curv) no referencial local; fita = |dist-curv|<=raio
        d = np.hypot(u, v - curv)
        span = (comp / 2) / max(curv, 1.0)
        theta = np.arctan2(u, curv - v)
        m = (np.abs(d - curv) <= raio) & (np.abs(theta) <= span)
    return m, x0, y0

def _seed_rng(texto):
    return np.random.default_rng(int(hashlib.sha256(texto.encode()).hexdigest()[:16], 16))

def gerar_job(seed_texto, largura_alvo, categoria, faixa_dvis, slot,
              max_tentativas=6000):
    """Busca deterministica de pegada com largura EXATA/categoria/faixa pedidas.

    Aceitacao SO por geometria (pre-desfecho). Subfamilia/dose/vista/forma sao
    balanceadas pelo slot; hospedeiro e o rotulo majoritario realizado.
    Retorna (job_dict, mask, view) ou (None, None, None) se esgotar tentativas.
    """
    rng = _seed_rng(f"{seed_texto}|{largura_alvo}|{categoria}|{faixa_dvis}|{slot}")
    view = ("frente", "costas")[slot % 2]
    forma = DESENHO_C2["familias_forma"][slot % 3]
    sub = DESENHO_C2["subfamilias"][categoria][(slot // 2) % 2]
    dose = DESENHO_C2["dose_pele_delta_y"][slot % 4] if categoria == "pele" else None
    Y, alfa, lab = hospedeiro(view)
    fg = alfa >= 0.5
    from scipy.ndimage import distance_transform_edt
    if view not in _CACHE_VISTA:
        dist_dentro = distance_transform_edt(fg)
        gy, gx = np.gradient(alfa.astype(np.float64))
        edge = fg & (dist_dentro <= 1.5)
        ys, xs = np.nonzero(edge)
        nx, ny = -gx[ys, xs], -gy[ys, xs]
        norm = np.hypot(nx, ny); ok = norm > 1e-6
        bx, by = nx[ok] / norm[ok], ny[ok] / norm[ok]
        lado = np.abs(bx) > 0.65   # bordas laterais (coxa/braco): fita longa cabe
        _CACHE_VISTA[view] = {"bordas": (ys[ok], xs[ok], bx, by),
                              "bordas_lado": (ys[ok][lado], xs[ok][lado], bx[lado], by[lado]),
                              "cand_pele": np.argwhere(fg & (dist_dentro >= 4)),
                              "cand_pele_fundo": np.argwhere(fg & (dist_dentro >= 7))}
    # ancoras: borda usa ponto de silhueta + normal externa (forma tangente a
    # borda, deslocada para fora/dentro); pele usa interior. Colocacao guiada
    # em vez de forca bruta: a aceitacao continua sendo so a geometria medida.
    eys, exs, enx, eny = _CACHE_VISTA[view]["bordas"]
    cand_pele = _CACHE_VISTA[view]["cand_pele"]
    # raio nominal por largura alvo (a MEDIDA decide; isto so concentra a busca)
    raio_base = {2.0: (0.55, 0.92), 2.828: (0.95, 1.35), 4.0: (1.45, 1.90)}[largura_alvo]
    area_alvo = math.pi * (rng.uniform(faixa_dvis[0], min(faixa_dvis[1], faixa_dvis[0] + 3)) / 2) ** 2
    for tentativa in range(max_tentativas):
        raio = rng.uniform(*raio_base) * (0.8 if forma == "elipse" else 1.0)
        if forma == "elipse":
            comp = 2 * area_alvo / (math.pi * max(raio, 0.3))
        elif forma == "capsula":
            comp = max(2.0, (area_alvo - math.pi * raio ** 2) / max(2 * raio, 0.8))
        else:
            comp = area_alvo / max(2 * raio, 0.8)
        comp = max(2.0, comp * rng.uniform(0.85, 1.18))
        # arco: curvatura compativel com o comprimento (span <= ~1 rad; sem
        # isso a fita enrola em si mesma e a area/EDT deixam de ser as pedidas)
        curv = max(rng.uniform(18, 70), comp * 0.55)
        longa = comp > 60   # fita longa: so cabe ao longo do corpo (vertical)
        if sub in ("fora", "dentro"):
            ys_, xs_, nx_, ny_ = _CACHE_VISTA[view]["bordas_lado"] if longa else (eys, exs, enx, eny)
            i = rng.integers(len(xs_))
            tang = math.atan2(ny_[i], nx_[i]) + math.pi / 2
            ang = (math.pi / 2 + rng.uniform(-0.2, 0.2)) if longa else tang + rng.uniform(-0.35, 0.35)
            off = (raio + rng.uniform(0.2, 2.2)) if sub == "fora" else -(raio * rng.uniform(0.5, 1.3))
            cx = float(xs_[i]) + 0.5 + nx_[i] * off + rng.uniform(-1, 1)
            cy = float(ys_[i]) + 0.5 + ny_[i] * off + rng.uniform(-1, 1)
        else:
            cand = _CACHE_VISTA[view]["cand_pele_fundo"] if longa else cand_pele
            cy, cx = cand[rng.integers(len(cand))]
            cx, cy = float(cx) + rng.uniform(-2, 2), float(cy) + rng.uniform(-2, 2)
            if longa:
                ang = math.pi / 2 + rng.uniform(-0.25, 0.25)
            else:
                base_ang = (math.pi / 2, 0.0, rng.uniform(0, math.pi))[rng.integers(3)]
                ang = base_ang + rng.uniform(-0.4, 0.4)
        mc, mx0, my0 = _mask_forma(forma, cx, cy, ang, comp, raio, curv, fg.shape)
        # pre-filtro barato: area/d_vis antes de EDT/componentes
        foot = int(mc.sum())
        if foot == 0 or not (faixa_dvis[0] <= 2 * math.sqrt(foot / math.pi) < faixa_dvis[1]):
            continue
        med = _medir_recorte(mc, mx0, my0, alfa)
        if med is None or med["componentes"] != 1:
            continue
        if abs(med["largura"] - largura_alvo) > 0.01 or med["categoria"] != categoria:
            continue
        if not (faixa_dvis[0] <= med["d_vis"] < faixa_dvis[1]):
            continue
        x0, y0, x1, y1 = med["bbox_pegada"]
        if x0 < 3 or y0 < 3 or x1 > fg.shape[1] - 3 or y1 > fg.shape[0] - 3:
            continue
        fg_rec = fg[my0:my0 + mc.shape[0], mx0:mx0 + mc.shape[1]]
        if sub == "fora" and (mc & fg_rec).any():
            continue
        if sub != "fora" and (mc & ~fg_rec).any():
            continue
        # hospedeiro: rotulo majoritario na pegada (dentro/pele) ou adjacente (fora)
        if sub != "fora":
            zona = mc
        else:
            zona = mc.copy()
            zona[1:, :] |= mc[:-1, :]; zona[:-1, :] |= mc[1:, :]
            zona[:, 1:] |= mc[:, :-1]; zona[:, :-1] |= mc[:, 1:]
            zona &= fg_rec
        labs = lab[my0:my0 + mc.shape[0], mx0:mx0 + mc.shape[1]][zona]
        labs = labs[labs > 0]
        if len(labs) == 0:
            continue
        hosp = int(np.bincount(labs, minlength=13).argmax())
        if hosp in (1, 2):   # cabeca/cabelo fora do desenho (frentes rosto/circulo)
            continue
        job = {"chave": f"c2|{seed_texto}|L{largura_alvo}|{categoria}|"
                        f"d{faixa_dvis[0]}-{faixa_dvis[1]}|s{slot}",
               "seed": seed_texto, "slot": slot, "view": view, "forma": forma,
               "subfamilia": sub, "dose_delta_y": dose,
               "centro": [round(cx, 2), round(cy, 2)], "ang_rad": round(float(ang), 4),
               "comprimento": round(float(comp), 2), "raio": round(float(raio), 3),
               "curvatura": round(float(curv), 2), "hospedeiro": hosp,
               "hospedeiro_nome": LABELS[hosp], "tentativas_aceitacao": tentativa + 1,
               **med}
        mask = np.zeros(fg.shape, bool)
        mask[my0:my0 + mc.shape[0], mx0:mx0 + mc.shape[1]] = mc
        return job, mask, view
    return None, None, None

def sintetizar_candidato(job, mask):
    """(Y, alfa, rotulos) do candidato com o defeito plantado; referencia intacta."""
    from scipy.ndimage import distance_transform_edt
    Y, alfa, lab = hospedeiro(job["view"])
    Yc, ac, lc = Y.copy(), alfa.copy(), lab.copy()
    sub = job["subfamilia"]
    if sub == "fora":      # massa maior: silhueta cresce, Y extrapola a borda
        _, idx = distance_transform_edt(alfa < 0.5, return_indices=True)
        Yc[mask] = Y[idx[0][mask], idx[1][mask]]
        ac[mask] = 1.0
        lc[mask] = job["hospedeiro"]
    elif sub == "dentro":  # massa menor: entalhe na silhueta
        Yc[mask] = 0.0; ac[mask] = 0.0; lc[mask] = 0
    elif sub == "sombra":  # pele: so sombreamento muda, ID do hospedeiro fica
        Yc[mask] = np.clip(Y[mask] + job["dose_delta_y"], 0.0, 1.0)
    else:                  # fronteira: rotulo vizinho invade + sombreamento
        Yc[mask] = np.clip(Y[mask] + job["dose_delta_y"], 0.0, 1.0)
        lc[mask] = 12 if job["hospedeiro"] != 12 else 5
    return Yc, ac, lc

def plano_c2(seed_texto, n_por_celula=10):
    """Plano completo (geometria apenas; nenhum desfecho). Deterministico."""
    jobs, falhas = [], []
    for largura in DESENHO_C2["larguras_exatas"]:
        for categoria in DESENHO_C2["categorias"]:
            for faixa in DESENHO_C2["faixas_d_vis"]:
                for slot in range(n_por_celula):
                    job, _, _ = gerar_job(seed_texto, largura, categoria, faixa, slot)
                    if job is None:
                        falhas.append({"largura": largura, "categoria": categoria,
                                       "faixa_d_vis": faixa, "slot": slot})
                    else:
                        jobs.append(job)
    return jobs, falhas

# ---------------------------------------------------------------- analise C2
def analisar_c2(resultados):
    """resultados: [{largura, categoria, d_vis, entregue, peak}] -> tabelas+decisao."""
    def estrato(ts):
        k = sum(1 for t in ts if t["entregue"])
        return {"n": len(ts), "entregue": k,
                "taxa": round(k / len(ts), 4) if ts else None,
                "wilson95": wilson(k, len(ts)), "cp95": clopper_pearson(k, len(ts)),
                "cp_lower95_unilateral": cp_lower_unilateral(k, len(ts)) if ts else None,
                "cp_lower_bonferroni6": cp_lower_unilateral(k, len(ts), conf=1 - 0.05 / 6) if ts else None,
                "peak_mediano": round(float(np.median([t["peak"] for t in ts])), 4) if ts else None}
    primarios, celulas = {}, {}
    for largura in DESENHO_C2["larguras_exatas"]:
        for categoria in DESENHO_C2["categorias"]:
            ts = [t for t in resultados if abs(t["largura"] - largura) < 0.01
                  and t["categoria"] == categoria]
            e = estrato(ts)
            e["passa_herdado"] = bool(ts) and e["taxa"] >= 0.95 and e["n"] >= 20
            e["passa_forte90"] = bool(ts) and e["cp_lower95_unilateral"] >= 0.90
            primarios[f"L{largura}|{categoria}"] = e
            for faixa in DESENHO_C2["faixas_d_vis"]:
                celulas[f"L{largura}|{categoria}|d{faixa[0]}-{faixa[1]}"] = estrato(
                    [t for t in ts if faixa[0] <= t["d_vis"] < faixa[1]])
    larg = DESENHO_C2["larguras_exatas"]
    limiar = None
    for i, l in enumerate(larg):
        aqui = all(primarios[f"L{l}|{c}"]["passa_herdado"] for c in DESENHO_C2["categorias"])
        if i == len(larg) - 1:
            seguinte = True
        else:
            prox = [primarios[f"L{larg[i + 1]}|{c}"] for c in DESENHO_C2["categorias"]]
            seguinte = sum(e["entregue"] for e in prox) / max(1, sum(e["n"] for e in prox)) >= 0.90
        if aqui and seguinte:
            limiar = l
            break
    return {"primarios": primarios, "celulas_d_vis": celulas,
            "limiar_confiavel_herdado": limiar,
            "nota": "limiar None = nao declarar; Lucas/PC/S25 segue portao final"}

# ---------------------------------------------------------------- CLI
def main(argv=None):
    ap = argparse.ArgumentParser(prog="kit_folha_id", description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("validar"); p.add_argument("manifesto")
    p.add_argument("--estrito", action="store_true")
    p = sub.add_parser("conferir-id"); p.add_argument("--cor", required=True)
    p.add_argument("--id", required=True); p.add_argument("--codificacao", default="auto",
                   choices=["auto", "x16", "cru"]); p.add_argument("--espera-regioes", default="")
    p.add_argument("--iou-min", type=float, default=0.90); p.add_argument("--saida", default="")
    sub.add_parser("desenho"); sub.add_parser("poder")
    p = sub.add_parser("plano"); p.add_argument("--seed", default=DESENHO_C2["seed_confirmatorio"])
    p.add_argument("--n-por-celula", type=int, default=10); p.add_argument("--saida", default="")
    p = sub.add_parser("analisar"); p.add_argument("resultados")
    a = ap.parse_args(argv)
    if a.cmd == "validar":
        validar_manifesto(json.loads(Path(a.manifesto).read_text()), estrito=a.estrito)
        print("manifesto", "estrito" if a.estrito else "normativo", ": ok")
        return 0
    if a.cmd == "conferir-id":
        espera = [int(x) for x in a.espera_regioes.split(",") if x.strip()]
        r = conferir_passe_id(a.cor, a.id, a.codificacao, espera, a.iou_min)
        txt = json.dumps(r, indent=1, ensure_ascii=False)
        print(txt)
        if a.saida:
            Path(a.saida).write_text(txt + "\n")
        return 0 if r["passa"] else 1
    if a.cmd == "desenho":
        print(json.dumps(DESENHO_C2, indent=1, ensure_ascii=False)); return 0
    if a.cmd == "poder":
        print(json.dumps({"tabela": tabela_poder_ic(),
                          "simulacao_decisao": simular_decisao(CENARIOS)},
                         indent=1, ensure_ascii=False)); return 0
    if a.cmd == "plano":
        jobs, falhas = plano_c2(a.seed, a.n_por_celula)
        out = {"seed": a.seed, "n_jobs": len(jobs), "falhas_aceitacao": falhas, "jobs": jobs}
        txt = json.dumps(out, indent=1, ensure_ascii=False)
        if a.saida:
            Path(a.saida).write_text(txt + "\n")
        print(f"plano: {len(jobs)} jobs, {len(falhas)} falhas de aceitacao")
        return 0 if not falhas else 1
    if a.cmd == "analisar":
        res = json.loads(Path(a.resultados).read_text())
        print(json.dumps(analisar_c2(res), indent=1, ensure_ascii=False)); return 0
    return 2

if __name__ == "__main__":
    sys.exit(main())
