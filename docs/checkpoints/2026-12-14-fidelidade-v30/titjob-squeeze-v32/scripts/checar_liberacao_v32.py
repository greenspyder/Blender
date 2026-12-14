#!/usr/bin/env python3
"""Guarda de liberacao v32 ENDURECIDA (offline, somente leitura).

v31 so conferia EXISTENCIA de RELATORIO/DONE/MANIFESTO: arquivos vazios
ou manifesto com hash errado dariam falso exit0. v32 exige, por frente
do trio (bracos v7/maos v16/unificado v11):
 - RELATORIO da versao nao-vazio (>=200 bytes);
 - DONE nao-vazio; se checkpoint.json existe, DONE contem o sha256
   dele (semantica kit v3);
 - >=1 MANIFESTO*, toda linha nao-vazia no formato '<sha256>  <path>',
   path relativo sem escape (sem '..', sem absoluto), arquivo existe e
   hash confere linha a linha, e o manifesto inclui o RELATORIO da
   versao;
 - shader/receita proprios com hash esperado (d9a60262/9f10982e).
E fila livre: zero processo Godot em /proc, exe basename
case-insensitive (v31 era case-sensitive: 'godot' minusculo escapava).
Exit 0 liberado, 2 bloqueado. Nao compila/renderiza/escreve nada.

Limite honesto: hash prova integridade/consistencia, nao autoria --
um trio falso auto-consistente passa no criterio trio (teste declara).
Anti-TOCTOU: quem compila DEVE re-rodar esta guarda imediatamente
antes de cada chamada Godot (contrato_v32); exit0 velho nao vale."""
import hashlib, json, os, re, sys
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
TRIO = [("bracos_v7", "titjob-bracos-v7-2026-12-14", "v7"),
        ("maos_v16", "maos-v16-2026-12-14", "v16"),
        ("unificado_v11", "corpo-unificado-v11-2026-12-14", "v11")]
ESPERADO_PROPRIO = {
    "squeeze_v32.gdshader":
        "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "receita_base_v30.json":
        "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b"}
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def frente_estado(p, versao):
    motivos = []
    if not p.is_dir():
        return {"existe": False, "fechou_por_hash": False,
                "motivos": ["diretorio ausente"]}
    rels = sorted(x.name for x in p.glob("RELATORIO*.md")
                  if versao in x.name.lower())
    rel_ok = [r for r in rels if (p/r).stat().st_size >= 200]
    if not rels: motivos.append("sem RELATORIO da versao")
    elif not rel_ok: motivos.append("RELATORIO da versao vazio/curto (<200B)")
    done = p/"DONE"
    done_ok = done.exists() and done.stat().st_size > 0
    if not done.exists(): motivos.append("sem DONE")
    elif not done_ok: motivos.append("DONE vazio")
    ck = p/"checkpoint.json"
    ck_ok = None
    if ck.exists():
        ck_ok = bool(done_ok and sha(ck) in done.read_text(errors="replace"))
        if done_ok and not ck_ok: motivos.append("DONE nao contem sha256 do checkpoint.json")
    mans = sorted(x.name for x in p.glob("MANIFESTO*") if x.is_file())
    man_detalhe = {}
    if not mans: motivos.append("sem MANIFESTO")
    for mn in mans:
        linhas = [l for l in (p/mn).read_text(errors="replace").splitlines()
                  if l.strip()]
        erros, inclui_rel = [], False
        if not linhas: erros.append("manifesto vazio")
        for ln in linhas:
            m = re.fullmatch(r"([0-9a-f]{64})  (.+)", ln)
            if not m:
                erros.append(f"linha malformada: {ln[:60]!r}"); continue
            rel = m.group(2)
            if rel in rel_ok: inclui_rel = True
            alvo = (p/rel)
            if Path(rel).is_absolute() or ".." in Path(rel).parts:
                erros.append(f"path com escape: {rel}")
            elif not alvo.is_file():
                erros.append(f"arquivo do manifesto ausente: {rel}")
            elif sha(alvo) != m.group(1):
                erros.append(f"hash nao confere: {rel}")
        if linhas and not inclui_rel:
            erros.append("manifesto nao inclui o RELATORIO da versao")
        man_detalhe[mn] = {"linhas": len(linhas), "erros": erros}
        motivos += [f"{mn}: {e}" for e in erros]
    return {"existe": True, "relatorio_da_versao": rels,
            "relatorio_ok": rel_ok, "done": done.exists(),
            "done_nao_vazio": done_ok, "checkpoint_done_confere": ck_ok,
            "manifestos": man_detalhe,
            "fechou_por_hash": not motivos, "motivos": motivos}
def trio_estado(scr=SCR):
    return {nome: frente_estado(Path(scr)/d, v) for nome, d, v in TRIO}
def eh_godot(exe):
    return "godot" in Path(exe).name.lower()
def godot_procs():
    n, scripts = 0, set()
    for pid in os.listdir("/proc"):
        if not pid.isdigit(): continue
        try:
            exe = os.readlink(f"/proc/{pid}/exe")
            if not eh_godot(exe): continue
            cmd = Path(f"/proc/{pid}/cmdline").read_bytes() \
                .replace(b"\0", b" ").decode(errors="replace")
        except OSError:
            continue
        n += 1
        for tok in cmd.split():
            if tok.endswith(".gd") or tok == "--import": scripts.add(tok)
    return n, sorted(scripts)
def estado():
    trio = trio_estado()
    fechou = all(v["fechou_por_hash"] for v in trio.values())
    proprio = {k: (sha(BASE/k) if (BASE/k).exists() else None)
               for k in ESPERADO_PROPRIO}
    proprio_ok = proprio == ESPERADO_PROPRIO
    n, scripts = godot_procs()
    liberado = fechou and proprio_ok and n == 0
    motivos = [f"{k}: {m}" for k, v in trio.items() for m in v["motivos"]]
    if not proprio_ok: motivos.append(f"shader/receita hash != esperado: {proprio}")
    if n: motivos.append(f"fila ocupada: {n} processo(s) Godot em /proc")
    return {"guarda": "v32 endurecida (manifesto linha a linha, DONE/checkpoint, "
                      "relatorio>=200B, godot case-insensitive)",
            "trio": trio, "trio_fechou_por_hash": fechou,
            "proprio_sha256": proprio, "proprio_ok": proprio_ok,
            "godot_procs": n, "godot_scripts": scripts,
            "fila_livre": n == 0,
            "liberado_compilar_renderizar": liberado,
            "motivos_bloqueio": motivos,
            "anti_toctou": "re-rodar imediatamente antes de cada chamada Godot; "
                           "exit0 antigo nao autoriza"}
if __name__ == "__main__":
    e = estado()
    print(json.dumps(e, indent=1, ensure_ascii=False))
    sys.exit(0 if e["liberado_compilar_renderizar"] else 2)
