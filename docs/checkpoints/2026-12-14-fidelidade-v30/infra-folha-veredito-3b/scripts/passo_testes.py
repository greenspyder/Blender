#!/usr/bin/env python3
"""05_testes: negativos do manifesto estrito + conferidor de ID sintetico +
veredito/2 + sanidade da estratificacao por largura. Offline, sem Godot."""
import copy, json, os, sys, tempfile
from pathlib import Path
os.nice(19)
import numpy as np
from PIL import Image
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "scripts"))
sys.path.insert(0, "/home/hatch/workspace/scratch/infra-folha-veredito-id-2026-12-14/codigo")
import folha_veredito as fv  # noqa: E402
from conferir_passe_id import conferir  # noqa: E402
from validar_manifesto_estrito import validar_estrito  # noqa: E402

checks = {}
def recusa(nome, fn):
    try: fn(); checks[nome] = False
    except (ValueError, AssertionError): checks[nome] = True

exemplo = json.loads((BASE / "out/manifesto_exemplo.json").read_text())
checks["exemplo_adocao_valida_estrito"] = validar_estrito(copy.deepcopy(exemplo)) is True
for nome, mut in [
    ("neg_hide_body_010", lambda m: m.update(hide=["body_010*", "panties_001*"])),
    ("neg_hide_incompleto", lambda m: m.update(hide=["dress_001*"])),
    ("neg_com_roupa", lambda m: m.update(sem_roupa=False)),
    ("neg_diag", lambda m: m.update(diag=True)),
    ("neg_sem_v30_nem_declaracao", lambda m: m["referencia"]["frente"].pop("v30_frame")),
    ("neg_sem_equivalente_sem_motivo", lambda m: m["referencia"]["costas"].pop("motivo_sem_equivalente")),
    ("neg_celula_sem_id", lambda m: m["variantes"]["depois"]["frente"].pop("id")),
    ("neg_celula_ausente", lambda m: m["variantes"]["depois"].pop("costas")),
    ("neg_vistas_vazio", lambda m: m.update(vistas=[])),
]:
    m = copy.deepcopy(exemplo); mut(m)
    recusa(nome, lambda m=m: validar_estrito(m))

# conferidor de ID: sintetico positivo/negativos
with tempfile.TemporaryDirectory() as td:
    td = Path(td)
    lab = np.zeros((60, 40), np.uint8); lab[10:50, 10:30] = 5; lab[10:25, 10:20] = 4; lab[10:25, 20:30] = 3
    cor = np.zeros((60, 40, 4), np.uint8); cor[..., :3] = 30; cor[lab > 0] = (220, 180, 160, 255)
    Image.fromarray(cor).save(td / "v.png")
    Image.fromarray((lab.astype(np.uint16) * 16).astype(np.uint8)).save(td / "v.id.png")
    r = conferir(td / "v.png", td / "v.id.png", espera=[3, 4, 5])
    checks["id_x16_positivo"] = r["passa"] and r["codificacao"] == "x16" and r["iou_silhueta_cor_id"] == 1.0
    Image.fromarray(lab).save(td / "cru.id.png")
    checks["id_cru_positivo"] = conferir(td / "v.png", td / "cru.id.png")["passa"]
    mau = lab.copy(); mau[0, 0] = 13
    Image.fromarray((mau.astype(np.uint16) * 16).astype(np.uint8)).save(td / "mau.id.png")
    checks["neg_id_rotulo_13"] = not conferir(td / "v.png", td / "mau.id.png")["passa"]
    Image.fromarray(np.zeros((30, 40), np.uint8)).save(td / "shape.id.png")
    checks["neg_id_shape"] = not conferir(td / "v.png", td / "shape.id.png")["passa"]
    checks["neg_id_regiao_esperada_ausente"] = not conferir(td / "v.png", td / "v.id.png", espera=[9])["passa"]
    vazio = np.zeros((60, 40), np.uint8)
    Image.fromarray(vazio).save(td / "vazio.id.png")
    checks["neg_id_vazio_body_oculto"] = not conferir(td / "v.png", td / "vazio.id.png")["passa"]

# veredito/2: aprovado sem ID nem declaracao recusado; hash de ID mudou revisa
v = {"schema": "veredito/2", "package_id": "t", "autor": "x", "comparador": "c",
     "sem_roupa": True, "hide": ["dress_001*", "panties_001*"], "proxima_acao": "",
     "vistas": {"frente": {"depois": {"status": "aprovado", "discrepancias": [],
        "imagem_sha256": "a" * 64, "id_sha256": None, "referencia_sha256": "b" * 64,
        "passe_id": False, "sem_equivalente_declarado": False}}}}
recusa("neg_veredito_aprovado_sem_id", lambda: fv.validate_veredito(copy.deepcopy(v)))
v["vistas"]["frente"]["depois"]["passe_id"] = True
checks["veredito_aprovado_com_id_valida"] = fv.validate_veredito(copy.deepcopy(v)) is True
rep = {"pares": {"depois/frente": {"variante": "depois", "vista": "frente",
       "imagem_sha256": "a" * 64, "id_sha256": "c" * 64, "referencia_sha256": "b" * 64}}}
checks["to_review_hash_id_mudou"] = fv.to_review(v, rep) != []

# largura: sanidade (soma = validas; entregue total = infra3 17)
cal = json.loads((BASE / "out/calibracao_largura.json").read_text())
checks["largura_soma_validas"] = sum(e["n"] for e in cal["por_largura"].values()) == cal["validas"] == 28
checks["largura_entregue_total_17"] = sum(e["entregue"] for e in cal["por_largura"].values()) == 17
checks["largura_cruzado_soma"] = sum(e["n"] for e in cal["cruzado_d_vis_x_largura"].values()) == 28

out = {"checks": checks, "todos_passam": all(checks.values()),
       "nota": "offline sintetico; passe ID real e C2 seguem pendentes (janela exclusiva)"}
(BASE / "resultados").mkdir(exist_ok=True)
(BASE / "resultados/testes.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
print(json.dumps(out, indent=1, ensure_ascii=False))
sys.exit(0 if out["todos_passam"] else 1)
