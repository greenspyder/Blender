#!/usr/bin/env python3
from PIL import Image, ImageDraw, ImageFont
import os
B = "/home/hatch/workspace/scratch/maos-v22-2026-12-14"; R = f"{B}/renders"
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
F = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 15)
FS = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 13)
def sheet(name, rows, cell=(360, 480), title=""):
    cols = max(len(p) for _, p in rows); W = max(cols * cell[0], 1700)
    H = len(rows) * (cell[1] + 30) + 74
    im = Image.new("RGB", (W, H), (24, 24, 28)); dr = ImageDraw.Draw(im)
    dr.text((8, 6), title, fill=(255, 255, 120), font=F)
    dr.text((8, 30), CLAUSE, fill=(180, 220, 255), font=FS)
    y = 58
    for label, paths in rows:
        dr.text((8, y + 6), label, fill=(255, 255, 255), font=FS); y += 30
        for i, p in enumerate(paths):
            if os.path.exists(p):
                t = Image.open(p).convert("RGB"); t.thumbnail(cell)
                im.paste(t, (i * cell[0] + (cell[0] - t.width) // 2, y))
            else:
                dr.text((i * cell[0] + 8, y + 8), "FALTA " + os.path.basename(p), fill=(255, 80, 80), font=FS)
        y += cell[1]
    im.save(f"{B}/sheets/{name}"); print(name, im.size)
os.makedirs(f"{B}/sheets", exist_ok=True)
S = "_semroupa"; V = ["controle_prop", "retopoA", "banda_blow", "formaA", "formaB", "thumbA75", "thumbA", "thumbB"]
sheet("folha_principal_titjob_semroupa_v22.png", [
 ("titjob frontal afastada SEM ROUPA VERDADE (dress_001*+panties_001*+body_010* ocultos, excecao rotulada): prop|retopoA|banda_blow|formaA|formaB|thumbA75|thumbA|thumbB",
  [f"{R}/titjob_{v}_cascataA{S}_frontafastada.png" for v in V]),
 ("titjob close maos herhandR (polegar R corrigido): prop|retopoA|banda_blow|formaA|formaB|thumbA75|thumbA|thumbB",
  [f"{R}/titjob_{v}_cascataA{S}_herhandR.png" for v in V]),
 ("titjob close herhandL controle (L intocado): formaA|thumbA75|thumbA|thumbB|retopoA",
  [f"{R}/titjob_{v}_cascataA{S}_herhandL.png" for v in ["formaA", "thumbA75", "thumbA", "thumbB", "retopoA"]]),
 ("base palmaL SEM ROUPA VERDADE: formaA|formaB|thumbA75|thumbA|thumbB",
  [f"{R}/base_{v}_cascataA{S}_palmaL.png" for v in ["formaA", "formaB", "thumbA75", "thumbA", "thumbB"]]),
 ("base dorsoL: formaA|formaB|thumbA75|thumbA|thumbB",
  [f"{R}/base_{v}_cascataA{S}_dorsoL.png" for v in ["formaA", "formaB", "thumbA75", "thumbA", "thumbB"]]),
 ("base polegarL + titjob dorsoL: thumbA polegarL|formaA polegarL|thumbA titjob dorsoL|formaA titjob dorsoL|thumbB titjob dorsoL",
  [f"{R}/base_thumbA_cascataA{S}_polegarL.png", f"{R}/base_formaA_cascataA{S}_polegarL.png",
   f"{R}/titjob_thumbA_cascataA{S}_dorsoL.png", f"{R}/titjob_formaA_cascataA{S}_dorsoL.png",
   f"{R}/titjob_thumbB_cascataA{S}_dorsoL.png"]),
], title="Maos v22 polegar R dominancia corrigida (geometria forma intacta) SEM ROUPA VERDADE body_010 oculto (excecao rotulada)")
sheet("folha_v30_lado_a_lado_v22.png", [
 ("V30 f080 equivalencia PARCIAL | titjob thumbA frontafastada semroupa | titjob formaA frontafastada | titjob thumbA close | COMPLEMENTO mangaC visivel rotulado",
  [f"{B}/v30_f080.png", f"{R}/titjob_thumbA_cascataA{S}_frontafastada.png",
   f"{R}/titjob_formaA_cascataA{S}_frontafastada.png", f"{R}/titjob_thumbA_cascataA{S}_close.png",
   f"{R}/titjob_thumbA_mangaC_COMPLEMENTO_manga_visivel_bracos.png"]),
], cell=(420, 560), title="V30 lado a lado: f080 equivalencia parcial; SEM equivalente direto p/ titjob sem roupa verdade/idle")
sheet("folha_interface_opcoes_v22.png", [
 ("interface bracos20 AY/AZ/BA controles sem empilhar bracos semroupa formaA: AY|AZ|BA",
  [f"{R}/titjob_formaA_bracos20{op}{S}_bracos.png" for op in ["AY", "AZ", "BA"]]),
 ("interface bracos20 BB/BC/BD juntaY empilhado bracos formaA: BB|BC|BD (candidata NAO presumida)",
  [f"{R}/titjob_formaA_bracos20{op}{S}_bracos.png" for op in ["BB", "BC", "BD"]]),
 ("interface bracos20 AY/AZ/BA herhandR thumbA: AY|AZ|BA",
  [f"{R}/titjob_thumbA_bracos20{op}{S}_herhandR.png" for op in ["AY", "AZ", "BA"]]),
 ("interface bracos20 BB/BC/BD herhandR thumbA: BB|BC|BD",
  [f"{R}/titjob_thumbA_bracos20{op}{S}_herhandR.png" for op in ["BB", "BC", "BD"]]),
 ("posicao/orientacao dicts separados formaA bracos: cascataA controle|empilhaY|rollX15|rollXm15|rollZ15",
  [f"{R}/titjob_formaA_cascataA{S}_bracos.png"] +
  [f"{R}/titjob_formaA_{dn}{S}_bracos.png" for dn in ["empilhaY", "rollX15", "rollXm15", "rollZ15"]]),
 ("posicao/orientacao herhandR formaA: cascataA|empilhaY|rollX15|rollXm15|rollZ15 + cascataB thumbA herhandR",
  [f"{R}/titjob_formaA_cascataA{S}_herhandR.png"] +
  [f"{R}/titjob_formaA_{dn}{S}_herhandR.png" for dn in ["empilhaY", "rollX15", "rollXm15", "rollZ15"]] +
  [f"{R}/titjob_thumbA_cascataB{S}_herhandR.png"]),
], title="Interface bracos20 AY/AZ/BA x BB/BC/BD sem empilhar (bracos21 sem DONE nao usada); orientacao/empilhamento separados")
