#!/usr/bin/env python3
"""Conferidor do passe de ID REAL (preparado offline; rodar no 1o render real).

Uso: conferir_passe_id.py --cor vista.png --id vista.id.png
     [--codificacao auto|x16|cru] [--espera-regioes 3,4,5,8,9]
     [--iou-min 0.90] [--saida conferencia.json]
Sai 0 se passa, 1 se reprova (motivos no JSON). Nao abre Godot, nao compara
com V30: so prova que o .id.png e um passe semantico utilizavel pelo
comparador (valores 0..12, mesma resolucao da cor, silhueta compativel,
regioes esperadas presentes). E/D: reporta centroides, NAO reprova por lado
(convencao de camera varia; conferir com pose assimetrica conhecida, receita).
Codificacao: x16 = R=rotulo*16 (recomendado, absorve sRGB); cru = R=rotulo.
auto decide pelo conjunto de valores e DECLARA a decisao no JSON.
"""
import argparse, hashlib, json, sys
from pathlib import Path
import numpy as np
from PIL import Image
LABELS = {0:"fundo",1:"cabeca",2:"cabelo",3:"peito_E",4:"peito_D",5:"barriga",
          6:"nadega_E",7:"nadega_D",8:"coxa_E",9:"coxa_D",10:"braco_E",11:"braco_D",12:"outros"}

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def decodificar(id_img, cod):
    r = id_img[..., 0].astype(np.int64) if id_img.ndim == 3 else id_img.astype(np.int64)
    unicos = sorted(set(r.flatten().tolist()))
    if cod == "auto":
        cod = "x16" if any(v > 12 for v in unicos) else "cru"
    lab = np.round(r / 16).astype(np.int64) if cod == "x16" else r
    return lab, cod, unicos

def conferir(cor_path, id_path, cod="auto", espera=(), iou_min=0.90):
    cor = np.asarray(Image.open(cor_path))
    id_img = np.asarray(Image.open(id_path))
    erros, avisos = [], []
    if cor.shape[:2] != id_img.shape[:2]:
        erros.append(f"resolucao ID {id_img.shape[:2]} != cor {cor.shape[:2]}")
        return {"passa": False, "erros": erros, "avisos": avisos}
    lab, cod_usada, unicos_crus = decodificar(id_img, cod)
    unicos = sorted(set(lab.flatten().tolist()))
    fora = [v for v in unicos if v < 0 or v > 12]
    if fora: erros.append(f"rotulos fora de 0..12 apos decodificar ({cod_usada}): {fora}")
    if cod_usada == "x16" and any(v % 16 not in (0, 1, 15) for v in unicos_crus):
        avisos.append("valores crus nao multiplos de 16: AA/tonemap no passe de ID? (MSAA deve estar OFF)")
    areas = {LABELS.get(v, str(v)): int((lab == v).sum()) for v in unicos}
    if areas.get("fundo", 0) == 0: avisos.append("sem fundo (0): enquadramento fecha no corpo ou fundo errado")
    for v in espera:
        if areas.get(LABELS[v], 0) == 0:
            erros.append(f"regiao esperada ausente: {LABELS[v]} ({v}) — oclusao precisa ser explicada, nao assumida")
    # silhueta: alfa da cor se houver; senao cor != cor do canto (fundo declarado)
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
        erros.append(f"IoU silhueta cor x ID {iou:.3f} < {iou_min}: body_010 oculto, hide errado ou camera diferente entre passes")
    centroides = {}
    for v in unicos:
        if v == 0: continue
        ys, xs = np.nonzero(lab == v)
        centroides[LABELS.get(v, str(v))] = [round(float(xs.mean()), 1), round(float(ys.mean()), 1)]
    return {"passa": not erros, "erros": erros, "avisos": avisos,
            "codificacao": cod_usada, "valores_crus_unicos": unicos_crus,
            "rotulos_unicos": unicos, "areas_px": areas, "centroides_xy": centroides,
            "iou_silhueta_cor_id": round(iou, 4),
            "cor_sha256": sha(cor_path), "id_sha256": sha(id_path),
            "nota_ed": "E/D anatomicos: conferir centroides peito/coxa/braco E vs D com pose "
                       "assimetrica conhecida; nome _l/_r do jogo e espelhado vs esqueleto"}

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--cor", required=True); ap.add_argument("--id", required=True)
    ap.add_argument("--codificacao", default="auto", choices=["auto", "x16", "cru"])
    ap.add_argument("--espera-regioes", default="")
    ap.add_argument("--iou-min", type=float, default=0.90)
    ap.add_argument("--saida", default="")
    a = ap.parse_args()
    espera = [int(x) for x in a.espera_regioes.split(",") if x.strip()]
    r = conferir(a.cor, a.id, a.codificacao, espera, a.iou_min)
    txt = json.dumps(r, indent=1, ensure_ascii=False)
    print(txt)
    if a.saida: Path(a.saida).write_text(txt + "\n")
    sys.exit(0 if r["passa"] else 1)
