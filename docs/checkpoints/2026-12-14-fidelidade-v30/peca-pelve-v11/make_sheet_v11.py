#!/usr/bin/env python3
"""Folha de DECISAO v11 legivel: variantes-chave normativo+DIAG lado a lado,
preco na propria folha (fonte grande), amazon A-N, V30/sem equivalente.
Normativo hide dress_001*/panties_001*, body_010* mantido; DIAG rotulado."""
from PIL import Image, ImageDraw, ImageFont
import os, hashlib, json, statistics
ROOT = os.path.expanduser("~/workspace/scratch/peca-pelve-v11-2026-12-14")
OUT = f"{ROOT}/out_v11"
V30 = os.path.expanduser("~/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main")
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
FD = "/usr/share/fonts/truetype/dejavu/"
def F(sz, bold=False): return ImageFont.truetype(FD + ("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"), sz)
IW, IH, LAB, CARDW = 760, 570, 46, 960
W = IW * 2 + CARDW
BG, CARD, TXT, MUT, ACC, DIAGC = (16, 16, 20), (28, 28, 34), (245, 245, 245), (190, 190, 200), (255, 220, 120), (255, 180, 120)

def rows_of(name):
    try: return json.load(open(f"{OUT}/{name}.json"))["rows"]
    except Exception: return None

def canal(rs, k):
    if not rs: return "canal: sem JSON"
    prof = rs[k].get("pseudo_actual_profile", [])
    if not prof: return "canal: sem perfil"
    sh = [p for p in prof if p["seg"] == "shaft"]; di = [p for p in prof if p["seg"] == "distal"]
    signs = [1 if p["signed_mm"] >= 0 else -1 for p in prof]
    flips = sum(1 for a, b in zip(signs, signs[1:]) if a != b)
    negd = [p["dist_mm"] for p in prof if p["signed_mm"] < 0]
    return "canal k%d: haste neg %d/5 distal neg %d/4 flips %d parede %smm" % (
        k, sum(1 for p in sh if p["signed_mm"] < 0), sum(1 for p in di if p["signed_mm"] < 0),
        flips, ("%.0f" % statistics.median(negd)) if negd else "-")

def segprice(rs):
    mm = pct = 0.0; name = ""
    for r in rs or []:
        for k, v in r["male_seg_dev_mm"].items():
            if abs(v) > mm:
                mm = abs(v); name = k
            ln = r.get("male_seg_len_mm", {}).get(k, 0)
            if ln: pct = max(pct, abs(v) / ln * 100)
    return mm, pct, name

def ass_card(title, name, leitura):
    rs = rows_of(name)
    if not rs: return [title, "SEM JSON " + name]
    tip = "/".join("%+.0f" % r["pseudo_actual_tip_mm"] for r in rs)
    end = "/".join("%+.0f" % r["pseudo_actual_end_mm"] for r in rs)
    return [title,
        f"tipA k0..k3: {tip}   endA: {end}",
        "max_local %.2f mm | axial_orig %s" % (max(r["lateral_mm"] for r in rs),
            "/".join("%+.0f" % r["axial_orig_mm"] for r in rs)),
        "male max %.0f | cabeca %.0f | base %.1f mm" % (
            max(r["male_disp_mm"] for r in rs),
            max(r["male_disp_by_bone_mm"].get("DEF-spine.006", 0) for r in rs),
            max(r["base_rel_male_disp_mm"] for r in rs)),
        canal(rs, 2), canal(rs, 3)] + leitura

def amz_card(title, name, leitura):
    rs = rows_of(name)
    if not rs: return [title, "SEM JSON " + name]
    mm, pct, sname = segprice(rs)
    return [title,
        "max_local %.2f | axial k1 %+.1f k3 %+.1f | base %.1f" % (
            max(r["lateral_mm"] for r in rs), rs[1]["axial_mm"], rs[3]["axial_mm"],
            max(r["base_rel_male_disp_mm"] for r in rs)),
        "male k1 %.0f k3 %.0f | cabeca %.1f | seg %.2f mm / %.2f%%" % (
            rs[1]["male_disp_mm"], rs[3]["male_disp_mm"],
            max(r["male_disp_by_bone_mm"].get("DEF-spine.006", 0) for r in rs), mm, pct),
        "pior %s scale %.3f bend %.0f curl %.0f" % (
            sname.replace("DEF-", ""), rs[3]["spine_scale"], rs[3]["bend_deg"], rs[3]["curl_deg"]),
        "tipA k3 %+.0f endA k3 %+.0f | slide k1/k3 %+.1f/%+.1f stretch k1 %.1f" % (
            rs[3]["pseudo_actual_tip_mm"], rs[3]["pseudo_actual_end_mm"],
            rs[1]["slide_mm"], rs[3]["slide_mm"], rs[1]["stretch_mm"]),
        canal(rs, 3)] + leitura

def img_cell(path, label, color=TXT):
    c = Image.new("RGB", (IW, IH + LAB), BG); d = ImageDraw.Draw(c)
    d.text((10, 8), label, font=F(27, True), fill=color)
    if os.path.exists(path):
        c.paste(Image.open(path).convert("RGB").resize((IW, IH)), (0, LAB))
    else:
        d.text((10, LAB + 60), "SEM PRINT\n" + os.path.basename(path), font=F(30), fill=ACC)
    return c

def card(lines):
    c = Image.new("RGB", (CARDW, IH + LAB), CARD); d = ImageDraw.Draw(c)
    y = 14
    for i, ln in enumerate(lines):
        d.text((16, y), ln, font=F(29 if i == 0 else 27, i == 0), fill=ACC if i == 0 else TXT)
        y += 44 if i == 0 else 40
    return c

def row(c1, c2, lines):
    r = Image.new("RGB", (W, IH + LAB), BG)
    r.paste(c1, (0, 0)); r.paste(c2, (IW, 0)); r.paste(card(lines), (IW * 2, 0))
    return r

def header(title, sub):
    h = Image.new("RGB", (W, 196), (10, 10, 14)); d = ImageDraw.Draw(h)
    d.text((14, 10), title, font=F(40, True), fill=TXT)
    sz = 23
    while d.textlength(CLAUSE, font=F(sz)) > W - 28 and sz > 12: sz -= 1
    d.text((14, 66), CLAUSE, font=F(sz), fill=ACC)
    print("clause font", sz, "width", d.textlength(CLAUSE, font=F(sz)), "sheet", W)
    y = 112
    for ln in sub:
        d.text((14, y), ln, font=F(26), fill=MUT); y += 36
    return h

def save(part_rows, head, path):
    H = head.height + sum(r.height for r in part_rows)
    sh = Image.new("RGB", (W, H), BG); sh.paste(head, (0, 0)); y = head.height
    for r in part_rows: sh.paste(r, (0, y)); y += r.height
    sh.save(path)
    print("sheet", sh.size, path, hashlib.sha256(open(path, "rb").read()).hexdigest())

ASS = [
    ("v11ass85", "ASS baseline curl85", ["Ponta no centro do sulco (+22), distal ~0/-6.", "Normativo ocluso: quem prova e DIAG-T."]),
    ("v11ass70", "ASS baseline curl70", ["Distal fecha, ponta segue +22 no sulco.", "Dose de curl NAO decidida."]),
    ("v11advP15", "ASS avanco+15 curl85", ["Ponta vira negativa; endA piora no k2.", "Preco: axial_orig alem da ancora."]),
    ("v11advP15c100", "ASS avanco+15 curl100", ["tipA+endA negativos todo k, max_local 0,34.", "Curl100 = dobra forte, nao canal autorado."]),
    ("v11lat100", "ASS lat/ax 1,0 curl85", ["max_local 0,00 e base 0,0; ponta segue +22.", "Preco: male/cabeca maiores."]),
    ("v11lat100advP15", "ASS lat/ax 1,0 + avanco+15", ["tipA+endA negativos, max_local 0,00, base 0,0.", "Preco: male/cabeca + axial_orig -15."]),
]
AMZ = [
    ("v11A", "AMAZON A (v10, budget1,03 cap118/92)", ["Referencia Pareto. Preco so no k3 fundo."]),
    ("v11B", "AMAZON B budget1,02", ["Seg cai, cabeca sobe. Pareto nao decidido."]),
    ("v11C", "AMAZON C cap fundo100", ["Axial/base/max_local caem, cabeca sobe."]),
    ("v11D", "AMAZON D = B+C", ["Combinacao nova v11."]),
    ("v11E", "AMAZON E = A + coluna even_mm", ["Mesmo alongamento total, outra distribuicao.", "Comparar seg mm E %."]),
    ("v11F", "AMAZON F = D + even_mm", ["Combinacao nova v11."]),
    ("v11G", "AMAZON G cap raso130", ["Cap raso NAO e gargalo: male k1 118->118,8,", "axial k1 12,1->11,6. Gargalo e ganho/slide."]),
    ("v11H", "AMAZON H combo cap130/100+bud1,02+even", ["Tentativa de dominar A/B/C; Lucas julga."]),
    ("v11I", "AMAZON I bend_gain1,5 REJEITADO", ["max_local 2,44->7,32 (overshoot k1/k2)."]),
    ("v11J", "AMAZON J male_lat0,6", ["max_local 1,92, mas axial k3 -20,7 e cabeca 26,8."]),
    ("v11K", "AMAZON K slide_gain0,25", ["Axial [-8,0,+10,9] melhor, base 8,0 (cap)."]),
    ("v11L", "AMAZON L = A + coluna sqrt", ["Distribuicao sqrt(len): meio-termo mm/%."]),
    ("v11M", "AMAZON M coluna lumbar REJEITADO", ["seg 11,76mm/7,54%: concentrar piora."]),
    ("v11N", "AMAZON N head_w0,12 REJEITADO", ["Cabeca 20,8 > A 19,7, seg igual. Fronteira."]),
    ("v11O", "AMAZON O bud1,025+cap100+even", ["Meio-termo F: seg x cabeca."]),
    ("v11P", "AMAZON P male_ax1,0", ["Ataca axial pelo ganho axial dele."]),
    ("v11Q", "AMAZON Q = P+O", ["Combo ganho axial + meio-termo coluna."]),
    ("v11R", "AMAZON R = slide0,25+O", ["Combo slide + meio-termo coluna."]),
]
SUB = ["Hide normativo SOMENTE dress_001*+panties_001* (body_010* mantido, cobre tronco/pelve); DIAG separado e rotulado, nunca normativo.",
       "Peca penis.001 forma/diametro/cor da animacao, haste escura, sem pulso/contracao; conexao=base x pelve dele, engajamento=ponta x ancora dela. Nenhuma dose/Pareto decidido."]
# ass em 2 partes de 3
for pi in range(2):
    part = []
    for mode, title, leitura in ASS[pi * 3:(pi + 1) * 3]:
        part.append(row(
            img_cell(f"{OUT}/ass_{mode}_k2_close.png", f"{title} | NORMATIVO k2"),
            img_cell(f"{OUT}/ass_{mode}_diagT_k2_side.png", "DIAG-T k2 lado (pele translucida)", DIAGC),
            ass_card(title + " - PRECO", f"ass_{mode}", leitura)))
    save(part, header(f"FOLHA DECISAO v11 ASS parte {pi+1}/2 - normativo x DIAG-T mesmo k2", SUB),
         f"{OUT}/folha_decisao_ass_parte{pi+1}.png")
# diagC + V30
part = [
    row(img_cell(f"{OUT}/ass_v11ass85_diagC_k2_side.png", "DIAG-CORTE ass85 k2 lado", DIAGC),
        img_cell(f"{OUT}/ass_v11advP15c100_diagC_k2_side.png", "DIAG-CORTE adv+15c100 k2 lado", DIAGC),
        ass_card("DIAG-CORTE - prova, nao normativo", "ass_v11ass85",
                 ["Corte sagital: body_010 roxo + pele azul cortados,", "masculino oculto, marcadores sem depth test.",
                  "Vermelho .002, magenta .001, ciano ancora,", "amarelo/laranja pele mais proxima."])),
    row(img_cell(f"{V30}/f_001.png", "V30 f_001 ass/cadeira"),
        img_cell(f"{OUT}/ass_v11ass85_k0_full.png", "JOGO ass85 k0 WIDE normativo"),
        ["V30 ASS - sem enquadramento exato",
         "V30 f_001 nao tem o mesmo enquadramento do jogo;",
         "declarado, nao forcado. Print isolado nao basta.",
         "Amazon/boner: sem equivalente direto V30",
         "neste enquadramento (declarado).",
         canal(rows_of("ass_v11ass85"), 0)]),
    row(img_cell(f"{V30}/f_018.png", "V30 f_018 ride"),
        img_cell(f"{OUT}/ride_v11_k1_full.png", "JOGO ride v11 k1 WIDE normativo"),
        ["RIDE regressao v11",
         "Familia igual ao V30 f_018, jogo mais aberto.",
         "max_local %.2f | axial %s" % (
             max(r["lateral_mm"] for r in rows_of("ride_v11")) if rows_of("ride_v11") else -1,
             "/".join("%+.1f" % r["axial_mm"] for r in rows_of("ride_v11")) if rows_of("ride_v11") else "?"),
         canal(rows_of("ride_v11"), 1)]),
]
save(part, header("FOLHA DECISAO v11 - DIAG-CORTE + V30 lado a lado", SUB), f"{OUT}/folha_decisao_diagc_v30.png")
# amazon partes de 4,4,4,2 + diagT
for pi in range(5):
    chunk = AMZ[pi * 4:(pi + 1) * 4]
    if not chunk: break
    part = []
    for mode, title, leitura in chunk:
        part.append(row(
            img_cell(f"{OUT}/amazon_{mode}_k3_close.png", f"AMAZON {mode[3:]} NORMATIVO k3 fundo"),
            img_cell(f"{OUT}/amazon_{mode}_k1_close.png", "NORMATIVO k1 raso"),
            amz_card(title + " - PRECO", f"amazon_{mode}", leitura)))
    save(part, header(f"FOLHA DECISAO v11 AMAZON parte {pi+1} - preco k3/k1", SUB),
         f"{OUT}/folha_decisao_amazon_parte{pi+1}.png")
part = [row(img_cell(f"{OUT}/amazon_v11A_diagT_k3_side.png", "DIAG-T amazon A k3 lado", DIAGC),
            img_cell(f"{OUT}/amazon_v11H_diagT_k3_side.png", "DIAG-T amazon H k3 lado", DIAGC),
            amz_card("AMAZON DIAG-T A x H - canal local", "amazon_v11A",
                     ["Sinal local em pele aberta, sem canal autorado;",
                      "flips de sinal = leitura nao e dentro/fora global.",
                      "Raio da haste NAO subtraido (sem raio medido)."]))]
save(part, header("FOLHA DECISAO v11 AMAZON DIAG-T - canal local", SUB), f"{OUT}/folha_decisao_amazon_diagT.png")
print("folhas ok")
