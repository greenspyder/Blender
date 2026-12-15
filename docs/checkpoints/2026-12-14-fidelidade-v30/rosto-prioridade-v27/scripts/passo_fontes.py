#!/usr/bin/env python3
"""Fontes FECHADAS v26 (hash esperado, confere ou para) + snapshot unico do
fechamento de cabelo-depois17 e corpo-unificado-v11 (DONE contendo hash do
checkpoint, manifesto conferivel, GLB unico de origem declarada, folha
propria; so metadados, nunca empilhar nem ler GLB vivo) + snapshot da fila
Godot via /proc/*/exe (sem pkill, sem tocar processo alheio)."""
import hashlib, json, os
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = Path.home() / "workspace/scratch"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
V26 = SCR / "rosto-prioridade-v26-2026-12-14"
ESPERADO = {
 "v26/RELATORIO.md": (V26/"RELATORIO.md",
   "e9f2d62d56540d99006a6dda7a38d6c019c0a8ef53b364f6a6695484ae6b8242"),
 "v26/MANIFESTO.json": (V26/"MANIFESTO.json",
   "96c972f101fea59266e8358ee87a5e92925482abbb5266ea45071d68977ffe26"),
 "v26/checkpoint.json": (V26/"checkpoint.json",
   "00b0eb129af75c83321f66b46df134211d2fa98156c21258b60c1e2f8ba96a81"),
 "v26/DONE": (V26/"DONE",
   "7bb16c240cd91a8190f07a17787f785f9cb1244a2eb37c50b2f975e1c64854e3"),
 "v26/build.py": (V26/"build.py",
   "ee00fcde5fe53b87e80cafac4448e149fe97f4b9b1510b9709ba68c1ff12f517"),
 "v26/out/receita_v26.json": (V26/"out/receita_v26.json",
   "f143be2c4bf090d7aa921804750715a321d926717b81d94e3ef6947902b1d2eb"),
 "v26/out/preflight.json": (V26/"out/preflight.json",
   "716d4c8397fbee4dec84a598ace689135de6d15474c3447bfedc40259d9c1606"),
 "v26/out/fontes.json": (V26/"out/fontes.json",
   "360c30964e171c2732af3a09d72797f497cde0ba0a93894bd670433101212c93"),
 "v26/out/metricas.json": (V26/"out/metricas.json",
   "9c9a21fbe58415cab73ae370e59516b8aab117b8cb20a88f9dbd87b8cb811a3f"),
 "v26/out/julgamento.md": (V26/"out/julgamento.md",
   "7e28a178e23b5d6dc1f6aeb7afd6d9f214abe4960be2bca79a995ec2afca9163"),
 "v3/out/rosto_E_split.glb": (SCR/"rosto-prioridade-v3-2026-12-14/out/rosto_E_split.glb",
   "6e35fd80e57937910c4d8773fb3685b0f8cfcd707d6b930f82a9f393f1610531"),
}
fontes = {"BRIEF.json": sha(BASE/"BRIEF.json")}
for nome, (p, esperado) in ESPERADO.items():
    h = sha(p); assert h == esperado, (nome, h, esperado); fontes[nome] = h

coord = {}
for chave, nome_dir, arq in [
        ("cabelo-depois17", "cabelo-depois17-2026-12-14", "out/fontes.json"),
        ("corpo-unificado-v11", "corpo-unificado-v11-2026-12-14", "receita.json")]:
    d = SCR / nome_dir
    folhas = sorted(str(p.relative_to(d)) for p in (d/"sheets").glob("*.png")) \
        if (d/"sheets").is_dir() else []
    done = (d/"DONE").read_text().strip() if (d/"DONE").exists() else None
    ckpt_sha = sha(d/"checkpoint.json") if (d/"checkpoint.json").exists() else None
    man_sha = sha(d/"MANIFESTO.json") if (d/"MANIFESTO.json").exists() else None
    # GLBs declarados no manifesto (se houver); sem manifesto, origem nao declarada
    glbs_manifesto = []
    if (d/"MANIFESTO.json").exists():
        try:
            man = json.loads((d/"MANIFESTO.json").read_text())
            arquivos = man.get("arquivos_sha256") or man.get("arquivos") or {}
            if isinstance(arquivos, dict):
                glbs_manifesto = sorted(k for k in arquivos if k.endswith(".glb"))
        except Exception:
            glbs_manifesto = []
    coord[chave] = {"pasta": nome_dir,
                    "fechado_DONE": bool(done),
                    "done_conteudo": done,
                    "checkpoint_sha256": ckpt_sha,
                    "done_igual_hash_checkpoint": bool(done and done == ckpt_sha),
                    "manifesto": bool(man_sha),
                    "manifesto_sha256": man_sha,
                    "folhas_proprias_sheets": folhas,
                    "glbs_no_manifesto": glbs_manifesto,
                    "registro_arquivo": arq,
                    "registro_sha256": sha(d/arq) if (d/arq).exists() else None,
                    "checkpoint_status": None}
    if (d/"checkpoint.json").exists():
        try:
            c = json.loads((d/"checkpoint.json").read_text())
            coord[chave]["checkpoint_status"] = c.get("status")
            coord[chave]["checkpoint_current_step"] = c.get("current_step")
        except Exception as e:
            coord[chave]["checkpoint_status"] = f"ilegivel:{e}"
godots = []
for p in Path("/proc").glob("[0-9]*/exe"):
    try: alvo = os.readlink(p)
    except OSError: continue
    if "godot" in alvo.lower():
        godots.append({"pid": int(p.parent.name), "exe": alvo})
fechados = all(v["done_igual_hash_checkpoint"] and v["manifesto"]
               and v["folhas_proprias_sheets"]
               and len(v["glbs_no_manifesto"]) == 1
               for v in coord.values())
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/fontes.json").write_text(json.dumps(
  {"fontes_sha256": fontes, "coordenacao_por_hash": coord,
   "godot_processos_no_snapshot": len(godots),
   "godot_pids_no_snapshot": godots,
   "pacote_fechado_compativel": fechados,
   "fila_godot_livre": len(godots) == 0,
   "nota": "snapshot unico: re-render so se cabelo-depois17 e "
           "corpo-unificado-v11 fecharem DONE contendo hash do checkpoint "
           "+ manifesto conferivel + GLB unico de origem declarada + folha "
           "propria E fila Godot livre; faltando qualquer condicao: "
           "offline, nenhum Godot, sem avanco visual, sem reutilizar folha "
           "antiga como entrega nova, 0 folhas, nenhum GLB vivo "
           "empilhado/lido; re-render: rosto inteiro afastado legivel "
           "frontal/perfil/3-4 com contexto do tronco, sem roupa de "
           "verdade para julgamento (body_010 oculto somente excecao "
           "declarada/rotulada; hide normativo dress_001*+panties_001*, "
           "body_010* nunca normativo), V30 mesma pose/enquadramento ou "
           "sem equivalente direto declarado, render que nao mostra o "
           "rosto inteiro em angulo legivel nao conta; H16 disp0/olhos/"
           "cabelo intocados"},
  indent=1, ensure_ascii=False)+"\n")
print("fontes ok", len(fontes), "coord", coord, "godots", len(godots))
