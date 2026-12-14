#!/usr/bin/env python3
"""Folhas v13 canal interno/abertura: normativo+DIAG+V30 lado a lado.
Hide normativo dress_001*+panties_001* (panties ausente declarado),
body_010* mantido; DIAG rotulado, nunca normativo."""
from PIL import Image, ImageDraw, ImageFont
import os, json, subprocess, sys
ROOT = os.path.expanduser("~/workspace/scratch/peca-pelve-v13-2026-12-14")
OUT = f"{ROOT}/out_v13"
V30 = os.path.expanduser("~/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main")
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
FD = "/usr/share/fonts/truetype/dejavu/"
def F(sz, bold=False): return ImageFont.truetype(FD + ("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"), sz)
IW, IH, LAB, CARDW = 880, 660, 50, 1040
W = IW * 2 + CARDW
BG, CARD, TXT, MUT, ACC = (16, 16, 20), (28, 28, 34), (245, 245, 245), (190, 190, 200), (255, 220, 120)

def rows_of(name):
    try: return json.load(open(f"{OUT}/{name}.json"))["rows"]
    except Exception: return None

def canal_card(title, name, leitura):
    rs = rows_of(name)
    if not rs: return [title, "SEM JSON " + name]
    out = [title, "max_local %.2f | base %.1f | axial k1 %+.1f k3 %+.1f" % (
        max(r["lateral_mm"] for r in rs), max(r["base_rel_male_disp_mm"] for r in rs),
        rs[1]["axial_mm"], rs[3]["axial_mm"])]
    for k in (1, 3):
        c = rs[k]["v13_canal"]; prof = c["profile"]
        def cnt(seg, st, key="state_med"):
            return sum(1 for p in prof if p["seg"] == seg and p[key] == st)
        pa = c["patch_abertura"]
        out += ["k%d gap %.3f r_med %.1f R_boca %.1f: haste dentro %d/5 cruza %d fora %d" % (
                    k, c["gap_k"], c["r_med_mm"], c["r_boca_mm"],
                    cnt("shaft", "dentro_canal_sem_clip"), cnt("shaft", "cruza_parede_canal"),
                    cnt("shaft", "fora_da_boca")),
                "   distal dentro %d/4 cruza %d fora %d | r95 haste dentro %d cruza %d" % (
                    cnt("distal", "dentro_canal_sem_clip"), cnt("distal", "cruza_parede_canal"),
                    cnt("distal", "fora_da_boca"), cnt("shaft", "dentro_canal_sem_clip", "state_r95"),
                    cnt("shaft", "cruza_parede_canal", "state_r95")),
                "   slide lat %.1f guia %.1f resid %.1f | patch %s disp %d/%d max %.1f axial %.3f" % (
                    c["slide_lat_mm"], c["slide_guia_mm"], c["slide_residual_mm"], pa["patch"],
                    pa["verts_deslocados"], pa["verts_total"], pa["max_disp_mm"], pa["max_comp_axial_mm"])]
    return out + leitura

def img_cell(path, label):
    cell = Image.new("RGB", (IW, IH + LAB), BG)
    d = ImageDraw.Draw(cell)
    d.text((10, 10), label, font=F(30, True), fill=TXT)
    if os.path.exists(path):
        im = Image.open(path).convert("RGB")
        im.thumbnail((IW, IH))
        cell.paste(im, ((IW - im.width) // 2, LAB + (IH - im.height) // 2))
    else:
        d.text((10, LAB + 40), "SEM PRINT " + os.path.basename(path), font=F(28), fill=(255, 120, 120))
    return cell

def card_cell(lines):
    cell = Image.new("RGB", (CARDW, IH + LAB), CARD)
    d = ImageDraw.Draw(cell)
    y = 14
    for i, ln in enumerate(lines):
        d.text((16, y), ln, font=F(29 if i == 0 else 23, i == 0),
               fill=ACC if i == 0 else TXT)
        y += 38 if i == 0 else 32
    return cell

def sheet(title, sub, rows, fname):
    H = 190 + len(rows) * (IH + LAB)
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    d.text((16, 12), title, font=F(44, True), fill=TXT)
    d.text((16, 72), CLAUSE, font=F(25), fill=ACC)
    for i, ln in enumerate(sub):
        d.text((16, 112 + i * 34), ln, font=F(26), fill=MUT)
    y = 190
    for left, right, card in rows:
        img.paste(left, (0, y)); img.paste(right, (IW, y)); img.paste(card_cell(card), (IW * 2, y))
        y += IH + LAB
    img.save(f"{OUT}/{fname}")
    print(fname, img.size)

SUB = ["Hide normativo SOMENTE dress_001*+panties_001* (panties_001* AUSENTE nesta fonte, declarado; body_010* mantido, cobre tronco/pelve); DIAG separado/rotulado, nunca normativo.",
       "Canal v13: tubo 288 tris boca->120mm, R=gap_k*r_med*perfil; abertura patch tangencial sem cratera; slide so guia; dose/Pareto NAO decididos; nenhum GLB pelve/costura/panties empilhado."]

def main():
    subprocess.run([sys.executable, f"{ROOT}/analyze_v13.py"], check=True,
                   stdout=subprocess.DEVNULL)
    sheet("FOLHA v13 CANAL AMAZON - abertura guiada grossura", SUB, [
        (img_cell(f"{OUT}/amazon_v13A_g1185_k3_close.png", "AMAZON A g1,185 NORMATIVO k3 fundo"),
         img_cell(f"{OUT}/amazon_v13A_g1185_k1_close.png", "NORMATIVO k1 raso"),
         canal_card("AMAZON A gap1,185 NORMATIVO", "amazon_v13A_g1185",
                    ["Tubo interno ocluso pelo corpo no normativo;",
                     "boca/flare e patch deslocado sao a leitura.",
                     "Amazon: SEM equivalente direto V30 neste",
                     "enquadramento, declarado (print isolado nao basta)."])),
        (img_cell(f"{OUT}/amazon_v13A_g1185_diagT_k3_side.png", "DIAG-T A g1,185 k3 perfil (canal rosa)"),
         img_cell(f"{OUT}/amazon_v13A_g1185_diagT_k3_close.png", "DIAG-T A g1,185 k3 close"),
         canal_card("AMAZON A gap1,185 DIAG-T", "amazon_v13A_g1185_diagT",
                    ["DIAG: pele translucida, masculino oculto,",
                     "canal rosa sem depth test, anel boca,",
                     "guia deslize verde/ciano. Nao normativo."])),
        (img_cell(f"{OUT}/amazon_v13A_g100_diagT_k3_side.png", "DIAG-T A g1,0 k3 perfil"),
         img_cell(f"{OUT}/amazon_v13A_g135_diagT_k3_side.png", "DIAG-T A g1,35 k3 perfil"),
         canal_card("DOSE gap: 1,0 x 1,35 (cartao 1,35)", "amazon_v13A_g135_diagT",
                    ["1,185 = costura v13/R2C; 1,0 contato justo;",
                     "1,35 folga. Dose NAO decidida, Lucas julga.",
                     "H g1,185 diag no resumo (Pareto nao decidido)."])),
    ], "folha_v13_canal_amazon_v30.png")
    sheet("FOLHA v13 CANAL ASS/RIDE + V30 lado a lado", SUB, [
        (img_cell(f"{V30}/f_001.png", "V30 f_001 ass/cadeira"),
         img_cell(f"{OUT}/ass_v13adv_g1185_k2_full.png", "JOGO ass adv+15 NORMATIVO k2 WIDE"),
         canal_card("ASS adv+15 c100 gap1,185 NORMATIVO", "ass_v13adv_g1185",
                    ["V30 f_001 SEM enquadramento exato do jogo,",
                     "declarado. Ass SEM patch na fonte: abertura",
                     "patch ausente, canal+anel apenas."])),
        (img_cell(f"{OUT}/ass_v13adv_g1185_diagT_k2_side.png", "DIAG-T ass adv k2 perfil"),
         img_cell(f"{OUT}/ass_v13adv_g1185_diagT_k2_close.png", "DIAG-T ass adv k2 close"),
         canal_card("ASS adv DIAG-T", "ass_v13adv_g1185_diagT",
                    ["Distal dentro do canal != haste dentro:",
                     "haste fora da boca/cruza parede = engajamento",
                     "parcial, nao canal da haste."])),
        (img_cell(f"{V30}/f_018.png", "V30 f_018 ride"),
         img_cell(f"{OUT}/ride_v13_g1185_k2_full.png", "JOGO ride NORMATIVO k2 WIDE"),
         canal_card("RIDE gap1,185 NORMATIVO", "ride_v13_g1185",
                    ["Familia igual ao V30 f_018, jogo mais aberto;",
                     "sem mesmo enquadramento, declarado.",
                     "Ride tip longe (v12 +31..+55): canal nao",
                     "cria engajamento, so o mede/mostra."])),
        (img_cell(f"{OUT}/ride_v13_g1185_diagT_k2_side.png", "DIAG-T ride k2 perfil"),
         img_cell(f"{OUT}/ride_v13_g1185_diagT_k3_side.png", "DIAG-T ride k3 perfil"),
         canal_card("RIDE gap1,185 DIAG-T", "ride_v13_g1185_diagT",
                    ["Patch Plane_001 1432/1432 na consulta v12;",
                     "abertura tangencial no patch, sem cratera",
                     "(componente axial ~0 no cartao)."])),
    ], "folha_v13_canal_ass_ride_v30.png")

if __name__ == "__main__":
    main()
