#!/usr/bin/env python3
"""Guarda anti-TOCTOU de SNAPSHOT UNICO v37 (offline, somente leitura).

Diferenca para a guarda v32 (checagem sequencial, re-rodada no inicio e
apos o offline nas frentes v33-v36): aqui a decisao nasce de UM snapshot
e fica vinculada ao digest dele.

Snapshot = trio (bracos v7/maos v16/unificado v11) fechado por hash E
folha + fila Godot + shaders/receita proprios, capturados em leitura
DUPLA: passa 1 (trio+proprio), fila /proc, passa 2 (trio+proprio).
Passa1 != passa2 => leitura rasgada (estado mudou durante a captura)
=> snapshot invalido/bloqueado, nunca liberado com estado misto.

Digest canonico (sha256 do JSON ordenado) cobre CONTEUDO: hashes e
tamanhos de RELATORIO/DONE/checkpoint/manifestos, linhas/erros de cada
manifesto, folhas fechadas, motivos, fila (n+scripts) e hashes
proprios. Nao cobre mtime nem pid: touch sem mudanca de conteudo nao
invalida; qualquer mudanca de conteudo, de fila ou de motivo muda o
digest. capturado_em fica fora do digest (auditoria, nao identidade).

Semantica anti-TOCTOU:
- snapshot bloqueado NAO autoriza nada, mesmo se o trio fechar depois:
  liberacao posterior exige snapshot novo (frente nova), nao polling
  nem re-checagem nesta frente para "pegar" a liberacao;
- snapshot liberado so autoriza Godot se, imediatamente antes de CADA
  chamada, verificar(digest) recapturar e o digest for IDENTICO e
  ainda liberado; divergiu (trio mexeu, fila ocupou, shader mudou)
  => abortar, sem nova autorizacao implicita.

Criterio trio por frente (v32 endurecido + folha da tarefa v37):
RELATORIO da versao >=200B; DONE nao-vazio contendo sha256 do
checkpoint.json se ele existe; >=1 MANIFESTO* com toda linha
'<sha256>  <path>' relativa sem escape, hash conferindo linha a
linha, incluindo o RELATORIO da versao E >=1 folha .png (nome com
'folha' ou sob sheets/) nao-vazia com hash conferindo.
Fila livre: zero processo Godot em /proc (exe basename
case-insensitive). Proprios: 4 shaders + receita com hash esperado.

Limites honestos: hash prova integridade/consistencia, nao autoria
(trio falso auto-consistente passa); leitura dupla detecta mudanca
ENTRE as passas, nao mutacao-e-restauracao (ABA) dentro da janela;
fila e fotografia de /proc, um Godot pode nascer apos verificar() --
por isso verificar() e imediatamente antes de cada Godot e mesmo
assim resta janela residual (sem lock do projeto, nao ha exclusao
mutua real). Exit CLI: 0 liberado (e digest confere, se --esperado),
2 bloqueado/divergente. Nao compila/renderiza/escreve nada."""
import argparse, hashlib, json, os, re, sys, time
from datetime import datetime, timezone
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
TRIO = [("bracos_v7", "titjob-bracos-v7-2026-12-14", "v7"),
        ("maos_v16", "maos-v16-2026-12-14", "v16"),
        ("unificado_v11", "corpo-unificado-v11-2026-12-14", "v11")]
ESPERADO_PROPRIO = {
    "squeeze_v37.gdshader":
        "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v37_blend.gdshader":
        "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v37_quintico.gdshader":
        "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v37_centroplano.gdshader":
        "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json":
        "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b"}

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def canonico(obj):
    return json.dumps(obj, sort_keys=True, ensure_ascii=False,
                      separators=(",", ":"))

def frente_estado(p, versao):
    motivos = []
    if not p.is_dir():
        return {"existe": False, "fechou_hash_folha": False,
                "motivos": ["diretorio ausente"]}
    rels = sorted(x.name for x in p.glob("RELATORIO*.md")
                  if versao in x.name.lower())
    rel_detalhe = [{"nome": r, "sha256": sha(p / r),
                    "bytes": (p / r).stat().st_size} for r in rels]
    rel_ok = [d["nome"] for d in rel_detalhe if d["bytes"] >= 200]
    if not rels:
        motivos.append("sem RELATORIO da versao")
    elif not rel_ok:
        motivos.append("RELATORIO da versao vazio/curto (<200B)")
    done, ck = p / "DONE", p / "checkpoint.json"
    done_det = {"existe": done.exists(),
                "sha256": sha(done) if done.exists() else None,
                "bytes": done.stat().st_size if done.exists() else None}
    ck_det = {"existe": ck.exists(),
              "sha256": sha(ck) if ck.exists() else None}
    if not done.exists():
        motivos.append("sem DONE")
    elif done_det["bytes"] == 0:
        motivos.append("DONE vazio")
    ck_ok = None
    if ck.exists():
        ck_ok = bool(done_det["bytes"] and
                     ck_det["sha256"] in done.read_text(errors="replace"))
        if done_det["bytes"] and not ck_ok:
            motivos.append("DONE nao contem sha256 do checkpoint.json")
    mans = sorted(x.name for x in p.glob("MANIFESTO*") if x.is_file())
    man_detalhe, folhas_fechadas = [], []
    if not mans:
        motivos.append("sem MANIFESTO")
    for mn in mans:
        linhas = [l for l in (p / mn).read_text(errors="replace").splitlines()
                  if l.strip()]
        erros, inclui_rel = [], False
        if not linhas:
            erros.append("manifesto vazio")
        for ln in linhas:
            m = re.fullmatch(r"([0-9a-f]{64})  (.+)", ln)
            if not m:
                erros.append(f"linha malformada: {ln[:60]!r}")
                continue
            rel, alvo = m.group(2), p / m.group(2)
            if rel in rel_ok:
                inclui_rel = True
            if Path(rel).is_absolute() or ".." in Path(rel).parts:
                erros.append(f"path com escape: {rel}")
            elif not alvo.is_file():
                erros.append(f"arquivo do manifesto ausente: {rel}")
            elif sha(alvo) != m.group(1):
                erros.append(f"hash nao confere: {rel}")
            elif (rel.lower().endswith(".png") and alvo.stat().st_size > 0
                  and ("folha" in Path(rel).name.lower()
                       or rel.startswith("sheets/"))):
                folhas_fechadas.append(rel)
        if linhas and not inclui_rel:
            erros.append("manifesto nao inclui o RELATORIO da versao")
        man_detalhe.append({"nome": mn, "sha256": sha(p / mn),
                            "linhas": len(linhas), "erros": erros,
                            "inclui_relatorio": inclui_rel})
        motivos += [f"{mn}: {e}" for e in erros]
    if not folhas_fechadas:
        motivos.append("sem folha .png fechada no manifesto "
                       "(folha/sheets, hash conferindo, nao-vazia)")
    return {"existe": True, "relatorios": rel_detalhe,
            "relatorio_ok": rel_ok, "done": done_det,
            "checkpoint": ck_det, "checkpoint_done_confere": ck_ok,
            "manifestos": man_detalhe,
            "folhas_fechadas": sorted(set(folhas_fechadas)),
            "fechou_hash_folha": not motivos, "motivos": motivos}

def godot_procs():
    n, scripts = 0, set()
    for pid in os.listdir("/proc"):
        if not pid.isdigit():
            continue
        try:
            exe = os.readlink(f"/proc/{pid}/exe")
            if "godot" not in Path(exe).name.lower():
                continue
            cmd = Path(f"/proc/{pid}/cmdline").read_bytes() \
                .replace(b"\0", b" ").decode(errors="replace")
        except OSError:
            continue
        n += 1
        for tok in cmd.split():
            if tok.endswith(".gd") or tok == "--import":
                scripts.add(tok)
    return n, sorted(scripts)

def _passa(scr, base):
    trio = {nome: frente_estado(Path(scr) / d, v) for nome, d, v in TRIO}
    proprio = {k: (sha(Path(base) / k) if (Path(base) / k).exists() else None)
               for k in ESPERADO_PROPRIO}
    return {"trio": trio, "proprio_sha256": proprio}

def capturar(scr=SCR, base=BASE, proc_fn=godot_procs, hook=None):
    """Um snapshot. hook (so testes) roda entre a fila e a passa 2."""
    passa1 = _passa(scr, base)
    n, scripts = proc_fn()
    if hook is not None:
        hook()
    passa2 = _passa(scr, base)
    consistente = canonico(passa1) == canonico(passa2)
    material = {"trio": passa2["trio"],
                "proprio_sha256": passa2["proprio_sha256"],
                "fila": {"godot_procs": n, "godot_scripts": scripts}}
    digest = hashlib.sha256(canonico(material).encode()).hexdigest()
    trio = passa2["trio"]
    fechou = all(v["fechou_hash_folha"] for v in trio.values())
    proprio_ok = passa2["proprio_sha256"] == ESPERADO_PROPRIO
    motivos = [f"{k}: {m}" for k, v in trio.items() for m in v["motivos"]]
    if not consistente:
        motivos.append("leitura rasgada: estado mudou durante a captura "
                       "(passa1 != passa2), snapshot invalido")
    if not proprio_ok:
        motivos.append(f"shader/receita hash != esperado: "
                       f"{passa2['proprio_sha256']}")
    if n:
        motivos.append(f"fila ocupada: {n} processo(s) Godot em /proc")
    return {"guarda": "v37 snapshot unico anti-TOCTOU (leitura dupla, "
                      "digest canonico de conteudo, decisao vinculada)",
            "capturado_em_utc": datetime.now(timezone.utc).isoformat(),
            "capturado_em_epoch": time.time(),
            "leitura_consistente": consistente,
            "trio": trio, "trio_fechou_hash_folha": fechou,
            "proprio_sha256": passa2["proprio_sha256"],
            "proprio_ok": proprio_ok,
            "fila": material["fila"], "fila_livre": n == 0,
            "digest": digest,
            "liberado_compilar_renderizar":
                bool(consistente and fechou and proprio_ok and n == 0),
            "motivos_bloqueio": motivos,
            "anti_toctou": "bloqueado nao autoriza mesmo se fechar depois "
                           "(snapshot novo/frente nova, sem polling); "
                           "liberado so com verificar(digest) identico "
                           "imediatamente antes de cada Godot"}

def verificar(digest_esperado, scr=SCR, base=BASE, proc_fn=godot_procs):
    """Recaptura e exige liberado E digest identico ao snapshot unico."""
    snap = capturar(scr=scr, base=base, proc_fn=proc_fn)
    snap["digest_esperado"] = digest_esperado
    snap["digest_confere"] = snap["digest"] == digest_esperado
    snap["autoriza_godot_agora"] = bool(
        snap["liberado_compilar_renderizar"] and snap["digest_confere"])
    return snap

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--scr", default=str(SCR))
    ap.add_argument("--base", default=str(BASE))
    ap.add_argument("--esperado", default=None,
                    help="digest do snapshot unico a conferir")
    a = ap.parse_args()
    if a.esperado:
        s = verificar(a.esperado, scr=Path(a.scr), base=Path(a.base))
        print(json.dumps(s, indent=1, ensure_ascii=False))
        sys.exit(0 if s["autoriza_godot_agora"] else 2)
    s = capturar(scr=Path(a.scr), base=Path(a.base))
    print(json.dumps(s, indent=1, ensure_ascii=False))
    sys.exit(0 if s["liberado_compilar_renderizar"] else 2)
