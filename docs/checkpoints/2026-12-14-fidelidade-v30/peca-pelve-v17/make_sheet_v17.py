#!/usr/bin/env python3
"""Folhas v13 canal interno/abertura: normativo+DIAG+V30 lado a lado.
Hide normativo dress_001*+panties_001* (panties ausente declarado),
body_010* mantido; DIAG rotulado, nunca normativo."""
from PIL import Image, ImageDraw, ImageFont
import os, json, subprocess, sys
ROOT = os.path.expanduser("~/workspace/scratch/peca-pelve-v17-2026-12-14")
OUT = f"{ROOT}/out_v17"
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
                "   LOCAL distal dentro %d/4 cruza %d alem %d | bend verts %d delta %.1f rmax %.1f@u%.0f" % (
                    cnt("distal", "dentro_canal_sem_clip", "state_local"), cnt("distal", "cruza_parede_canal", "state_local"),
                    cnt("distal", "alem_da_capacidade", "state_local"), rs[k].get("v17_bend", {}).get("verts_deformados", 0),
                    rs[k].get("v17_bend", {}).get("max_delta_mm", 0), rs[k].get("v17_bend", {}).get("r_local_max_mm", 0),
                    rs[k].get("v17_bend", {}).get("r_local_max_u_mm", 0)),
                "   VERTS distal dentro %d/%d cruza %d alem %d min_clear %+.1f glande_s_max %.0f/170" % (
                    rs[k].get("v17_bend", {}).get("vert_metric", {}).get("distal", {}).get("dentro", 0),
                    rs[k].get("v17_bend", {}).get("vert_metric", {}).get("distal", {}).get("n", 0),
                    rs[k].get("v17_bend", {}).get("vert_metric", {}).get("distal", {}).get("cruza", 0),
                    rs[k].get("v17_bend", {}).get("vert_metric", {}).get("distal", {}).get("alem", 0),
                    rs[k].get("v17_bend", {}).get("vert_metric", {}).get("distal", {}).get("min_clear_mm", 0),
                    rs[k].get("v17_bend", {}).get("glande_s_max_mm", 0)),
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

SUB = ["Hide normativo SOMENTE dress_001*+panties_001* (panties_001* AUSENTE nesta fonte, declarado; body_010* mantido); DIAG separado/rotulado, nunca normativo.",
       "v17: bend_w proporcional dot eixo/inward, bend centroide bin arco skinado, writeback calibrado sem x3; patch cap8 sem cratera; dose decisao Lucas; sem GLB empilhado."]

def main():
    subprocess.run([sys.executable, f"{ROOT}/analyze_v17.py"], check=True, stdout=subprocess.DEVNULL)
    sheet("FOLHA v17 CENTROIDE/WRITEBACK - AMAZON alpha 0 x 1", SUB, [
        (img_cell(f"{OUT}/amazon_v17A_a0_g1185_diagT_k3_side.png", "DIAG-T amazon alpha0 k3 perfil (regressao)"),
         img_cell(f"{OUT}/amazon_v17A_a1_g1185_diagT_k3_side.png", "DIAG-T amazon alpha1 k3 perfil"),
         canal_card("AMAZON alpha1 gap1,185 DIAG-T", "amazon_v17A_a1_g1185_diagT",
                    ["Distal alinhado a centerline no pivo .002;",
                     "raiz/ponta fixos (conexao dele intacta).",
                     "Amazon SEM equivalente direto V30 neste",
                     "enquadramento, declarado."])),
        (img_cell(f"{OUT}/amazon_v17A_a1_g1185_diagT_k1_side.png", "DIAG-T amazon alpha1 k1 perfil"),
         img_cell(f"{OUT}/amazon_v17A_a1_g1185_k3_close.png", "NORMATIVO amazon alpha1 k3 close"),
         canal_card("AMAZON alpha1 NORMATIVO", "amazon_v17A_a1_g1185",
                    ["Tubo ocluso; leitura = peca/patch na boca.",
                     "alpha dose NAO decidida, Lucas julga."])),
        (img_cell(f"{OUT}/amazon_v17A_a1_g110_diagT_k3_side.png", "DIAG-T alpha1 gap1,10 k3 (dose fina)"),
         img_cell(f"{OUT}/amazon_v17A_a1_g125_diagT_k3_side.png", "DIAG-T alpha1 gap1,25 k3 (dose fina)"),
         canal_card("DOSE FINA gap pos-caminho (cartao 1,25)", "amazon_v17A_a1_g125_diagT",
                    ["So depois do caminho a dose gap importa.",
                     "1,185 base. Dose fina NAO decidida."])),
    ], "folha_v17_centroide_amazon_v30.png")
    sheet("FOLHA v17 RADIAL RIDE k0/k2 + ASS - V30 lado a lado", SUB, [
        (img_cell(f"{V30}/f_001.png", "V30 f_001 ass/cadeira"),
         img_cell(f"{OUT}/ass_v17adv_a1_g1185_k2_full.png", "JOGO ass alpha1 NORMATIVO k2"),
         canal_card("ASS alpha1 NORMATIVO", "ass_v17adv_a1_g1185",
                    ["V30 f_001 sem enquadramento exato, declarado.",
                     "Ass sem patch na fonte, declarado."])),
        (img_cell(f"{OUT}/ass_v17adv_a1_g1185_diagT_k0_side.png", "DIAG-T ass alpha1 k0 perfil"),
         img_cell(f"{OUT}/ass_v17adv_a1_g1185_diagT_k2_side.png", "DIAG-T ass alpha1 k2 perfil"),
         canal_card("ASS alpha1 DIAG-T", "ass_v17adv_a1_g1185_diagT", ["Canal ass reto inalterado (dot<0)."])),
        (img_cell(f"{V30}/f_018.png", "V30 f_018 ride"),
         img_cell(f"{OUT}/ride_v17_a1_g1185_k2_full.png", "JOGO ride alpha1 NORMATIVO k2"),
         canal_card("RIDE alpha1 NORMATIVO", "ride_v17_a1_g1185",
                    ["Familia igual V30 f_018, jogo mais aberto;",
                     "sem mesmo enquadramento, declarado."])),
        (img_cell(f"{OUT}/ride_v17_a0_g1185_diagT_k2_side.png", "DIAG-T ride alpha0 k2 perfil"),
         img_cell(f"{OUT}/ride_v17_a1_g1185_diagT_k2_side.png", "DIAG-T ride alpha1 k2 perfil"),
         canal_card("RIDE alpha1 DIAG-T", "ride_v17_a1_g1185_diagT",
                    ["Patch Plane_001 offset da ancora no resumo;",
                     "normativo disp honesto, receita reancora."])),
        (img_cell(f"{OUT}/ride_v17_a075_g1185_diagT_k2_side.png", "DIAG-T ride alpha0,75 k2 (dose fina)"),
         img_cell(f"{OUT}/ride_v17_a1_g1185_diagT_k0_side.png", "DIAG-T ride alpha1 k0 perfil"),
         canal_card("RIDE alpha0,75 DOSE FINA DIAG-T", "ride_v17_a075_g1185_diagT",
                    ["Comparacao pos-caminho, nao presumida;",
                     "alpha dose NAO decidida, Lucas julga."])),
        (img_cell(f"{OUT}/ride_v17_a1_g1185_reanc_diagT_k2_side.png", "DIAG-T ride REANCORA SIMULADA k2 (nunca normativo)"),
         img_cell(f"{OUT}/ride_v17_a1_g1185_k2_close.png", "NORMATIVO ride alpha1 k2 close (sem reancora)"),
         canal_card("RIDE REANCORA DIAG-SIMULADA", "ride_v17_a1_g1185_reanc_diagT",
                    ["Translacao simulada so DIAG p/ provar receita;",
                     "pelve aplica reancora+densidade de verdade; DIAG!=aplicado."])),
    ], "folha_v17_radial_ass_ride_v30.png")
if __name__ == "__main__":
    main()
