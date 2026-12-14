#!/usr/bin/env python3
"""Teste da guarda v32 com fixtures em tempdir (nao toca o trio real):
prova que os falsos exit0 da v31 (existencia) agora bloqueiam, e declara
o limite (trio falso auto-consistente passa: hash != autoria)."""
import hashlib, importlib.util, json, tempfile
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
spec = importlib.util.spec_from_file_location(
    "guarda", BASE/"scripts/checar_liberacao_v32.py")
G = importlib.util.module_from_spec(spec); spec.loader.exec_module(G)
def sha_b(b): return hashlib.sha256(b).hexdigest()
def monta(p, rel=b"# relatorio v7\n" + b"x"*300, done=b"ok\n",
          manifesto="auto", checkpoint=None):
    p.mkdir(parents=True, exist_ok=True)
    (p/"RELATORIO_V7.md").write_bytes(rel)
    (p/"DONE").write_bytes(done)
    if checkpoint is not None:
        (p/"checkpoint.json").write_bytes(checkpoint)
    if manifesto == "auto":
        manifesto = f"{sha_b(rel)}  RELATORIO_V7.md\n".encode()
    if manifesto is not None:
        (p/"MANIFESTO_V7.txt").write_bytes(manifesto)
    return p
casos = {}
with tempfile.TemporaryDirectory() as td:
    td = Path(td)
    # 1: vazio total -> v31 passaria (existencia); v32 bloqueia
    e = G.frente_estado(monta(td/"vazio", rel=b"", done=b"",
                              manifesto=b""), "v7")
    casos["vazio_bloqueia"] = {"fechou": e["fechou_por_hash"],
                               "motivos": e["motivos"]}
    # 2: hash do manifesto errado
    e = G.frente_estado(monta(td/"hasherrado",
        manifesto=b"0"*64 + b"  RELATORIO_V7.md\n"), "v7")
    casos["hash_errado_bloqueia"] = {"fechou": e["fechou_por_hash"],
                                     "motivos": e["motivos"]}
    # 3: manifesto sem o relatorio
    outro = b"conteudo\n"
    p = monta(td/"semrel", manifesto=f"{sha_b(outro)}  outro.txt\n".encode())
    (p/"outro.txt").write_bytes(outro)
    e = G.frente_estado(p, "v7")
    casos["sem_relatorio_no_manifesto_bloqueia"] = {
        "fechou": e["fechou_por_hash"], "motivos": e["motivos"]}
    # 4: path com escape
    e = G.frente_estado(monta(td/"escape",
        manifesto=b"a"*64 + b"  ../fora.txt\n"), "v7")
    casos["escape_bloqueia"] = {"fechou": e["fechou_por_hash"],
                                "motivos": e["motivos"]}
    # 5: checkpoint presente mas DONE nao contem o hash dele
    e = G.frente_estado(monta(td/"ckerrado", checkpoint=b"{}"), "v7")
    casos["done_checkpoint_divergente_bloqueia"] = {
        "fechou": e["fechou_por_hash"], "motivos": e["motivos"]}
    # 6: consistente completo (com checkpoint/DONE kit) -> fecha
    ck = b'{"steps":[]}'
    e = G.frente_estado(monta(td/"ok", checkpoint=ck,
                              done=(sha_b(ck)+"\n").encode()), "v7")
    casos["consistente_fecha"] = {"fechou": e["fechou_por_hash"],
                                  "motivos": e["motivos"]}
    # 7: linha malformada (cabecalho) -> bloqueia (v29 tinha 3 assim)
    rel = b"# relatorio v7\n" + b"x"*300
    e = G.frente_estado(monta(td/"malformado",
        manifesto=b"cabecalho qualquer\n" +
                  f"{sha_b(rel)}  RELATORIO_V7.md\n".encode()), "v7")
    casos["linha_malformada_bloqueia"] = {"fechou": e["fechou_por_hash"],
                                          "motivos": e["motivos"]}
casos["godot_case_insensitive"] = {
    "Godot_v4": G.eh_godot("/usr/bin/Godot_v4.7.2"),
    "godot_minusculo": G.eh_godot("/opt/godot"),
    "python3": G.eh_godot("/usr/bin/python3")}
esperado = {"vazio_bloqueia": False, "hash_errado_bloqueia": False,
            "sem_relatorio_no_manifesto_bloqueia": False,
            "escape_bloqueia": False,
            "done_checkpoint_divergente_bloqueia": False,
            "consistente_fecha": True, "linha_malformada_bloqueia": False}
ok = all(casos[k]["fechou"] == v for k, v in esperado.items()) and \
    casos["godot_case_insensitive"] == {"Godot_v4": True,
                                        "godot_minusculo": True,
                                        "python3": False}
out = {"casos": casos, "todos_como_esperado": ok,
       "limite_declarado": "trio falso AUTO-CONSISTENTE fecha no criterio "
       "hash (integridade != autoria); a protecao real e o coordenador "
       "conferir hashes publicados no relatorio da frente, como na v31"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/teste_guarda_v32.json").write_text(
    json.dumps(out, indent=1, ensure_ascii=False)+"\n")
print("teste guarda v32 ok:", ok)
assert ok
