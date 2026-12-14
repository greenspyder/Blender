#!/usr/bin/env python3
"""Guarda anti-TOCTOU de SNAPSHOT UNICO v39 (offline, somente leitura).

Base v38 (leitura dupla, digest canonico, PNG assinatura/IHDR/CRC,
anti-symlink realpath, anti-duplicata, DONE-token; bloqueado nao
autoriza depois, liberado so com verificar(digest) identico antes de
cada Godot; exit 0/2). Endurecimento NOVO v39 fecha o limite
declarado da v38 -- "IHDR checado, IDAT nao decodificado: PNG
truncada apos o IHDR passaria": folha tem de ser PNG COMPLETA
decodificavel: todos os chunks com CRC conferindo, IHDR primeiro e
valido (bit_depth/color_type/compressao/filtro/interlace), PLTE
antes do IDAT se color_type 3, IDAT presente cujo zlib descomprime
exatamente para as scanlines esperadas (largura/altura/bit_depth/
color_type, passes Adam7 se interlace=1) com byte de filtro 0-4 em
cada linha, IEND presente e NENHUM byte apos o IEND. Dimensoes,
bit_depth, color_type, interlace e tamanhos IDAT/raw entram no
digest. Descompressao limitada ao tamanho esperado+1 (anti-bomba).
Limites herdados: PNG completa prova formato/integridade, nao
conteudo (folha de outra pose passa; julgamento visual manual);
hash nao prova autoria; leitura dupla nao ve ABA; fila /proc e
fotografia. Nao compila/renderiza/escreve nada."""
import argparse, hashlib, json, os, re, struct, sys, time, zlib
from datetime import datetime, timezone
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
TRIO = [("bracos_v7", "titjob-bracos-v7-2026-12-14", "v7"),
        ("maos_v16", "maos-v16-2026-12-14", "v16"),
        ("unificado_v11", "corpo-unificado-v11-2026-12-14", "v11")]
ESPERADO_PROPRIO = {
    "squeeze_v39.gdshader":
        "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v39_blend.gdshader":
        "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v39_quintico.gdshader":
        "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v39_centroplano.gdshader":
        "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json":
        "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b"}
PNG_SIG = b"\x89PNG\r\n\x1a\n"

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def canonico(obj):
    return json.dumps(obj, sort_keys=True, ensure_ascii=False,
                      separators=(",", ":"))

def dentro(alvo, raiz):
    """realpath do alvo dentro da raiz resolvida (anti-symlink)."""
    try:
        Path(alvo).resolve().relative_to(Path(raiz).resolve())
        return True
    except (ValueError, OSError):
        return False

CANAIS = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}
BIT_DEPTHS = {0: (1, 2, 4, 8, 16), 2: (8, 16), 3: (1, 2, 4, 8),
              4: (8, 16), 6: (8, 16)}
ADAM7 = [(0, 0, 8, 8), (4, 0, 8, 8), (0, 4, 4, 8), (2, 0, 4, 4),
         (0, 2, 2, 4), (1, 0, 2, 2), (0, 1, 1, 2)]

def _linhas_esperadas(w, h, bit_depth, color_type, interlace):
    """[bytes por scanline sem filtro] na ordem de descompressao."""
    bpp_bits = CANAIS[color_type] * bit_depth
    def row(pw):
        return (pw * bpp_bits + 7) // 8
    if interlace == 0:
        return [row(w)] * h
    linhas = []
    for x0, y0, dx, dy in ADAM7:
        pw = (w - x0 + dx - 1) // dx if w > x0 else 0
        ph = (h - y0 + dy - 1) // dy if h > y0 else 0
        if pw and ph:
            linhas += [row(pw)] * ph
    return linhas

def png_info(p):
    """dict se PNG completa decodificavel, senao None (v39)."""
    try:
        dados = Path(p).read_bytes()
    except OSError:
        return None
    if len(dados) < 8 or dados[:8] != PNG_SIG:
        return None
    pos, chunks, idat, ihdr, viu_plte, viu_iend = 8, [], [], None, False, False
    while pos < len(dados):
        if viu_iend:
            return None  # byte(s) apos o IEND
        if pos + 12 > len(dados):
            return None  # chunk truncado
        (clen,) = struct.unpack(">I", dados[pos:pos + 4])
        tipo = dados[pos + 4:pos + 8]
        fim = pos + 12 + clen
        if fim > len(dados):
            return None
        corpo = dados[pos + 8:pos + 8 + clen]
        (crc,) = struct.unpack(">I", dados[pos + 8 + clen:fim])
        if zlib.crc32(tipo + corpo) & 0xFFFFFFFF != crc:
            return None
        if not chunks and tipo != b"IHDR":
            return None
        if tipo == b"IHDR":
            if chunks or clen != 13:
                return None
            ihdr = corpo
        elif tipo == b"PLTE":
            if idat:
                return None
            viu_plte = True
        elif tipo == b"IDAT":
            idat.append(corpo)
        elif tipo == b"IEND":
            if clen != 0:
                return None
            viu_iend = True
        chunks.append(tipo.decode("latin1"))
        pos = fim
    if ihdr is None or not idat or not viu_iend:
        return None
    w, h = struct.unpack(">II", ihdr[:8])
    bit_depth, color_type = ihdr[8], ihdr[9]
    compressao, filtro, interlace = ihdr[10], ihdr[11], ihdr[12]
    if (w == 0 or h == 0 or color_type not in CANAIS
            or bit_depth not in BIT_DEPTHS[color_type]
            or compressao != 0 or filtro != 0 or interlace not in (0, 1)
            or (color_type == 3 and not viu_plte)):
        return None
    linhas = _linhas_esperadas(w, h, bit_depth, color_type, interlace)
    esperado = sum(1 + n for n in linhas)
    bruto_idat = b"".join(idat)
    try:
        d = zlib.decompressobj()
        raw = d.decompress(bruto_idat, esperado + 1)
    except zlib.error:
        return None
    if (len(raw) != esperado or not d.eof or d.unused_data
            or d.unconsumed_tail):
        return None
    off = 0
    for n in linhas:
        if raw[off] > 4:  # byte de filtro invalido
            return None
        off += 1 + n
    return {"largura": w, "altura": h, "bit_depth": bit_depth,
            "color_type": color_type, "interlace": interlace,
            "idat_bytes": len(bruto_idat), "raw_bytes": esperado,
            "chunks": chunks}

def frente_estado(p, versao):
    motivos = []
    if not p.is_dir():
        return {"existe": False, "fechou_hash_folha": False,
                "motivos": ["diretorio ausente"]}
    rels = sorted(x.name for x in p.glob("RELATORIO*.md")
                  if versao in x.name.lower())
    rel_detalhe = []
    for r in rels:
        escapa = not dentro(p / r, p)
        if escapa:
            motivos.append(f"RELATORIO symlink/escape para fora: {r}")
        rel_detalhe.append({"nome": r, "sha256": sha(p / r),
                            "bytes": (p / r).stat().st_size,
                            "escape_symlink": escapa})
    rel_ok = [d["nome"] for d in rel_detalhe
              if d["bytes"] >= 200 and not d["escape_symlink"]]
    if not rels:
        motivos.append("sem RELATORIO da versao")
    elif not rel_ok and not any("escape" in m for m in motivos):
        motivos.append("RELATORIO da versao vazio/curto (<200B)")
    done, ck = p / "DONE", p / "checkpoint.json"
    for nome, alvo in (("DONE", done), ("checkpoint.json", ck)):
        if alvo.exists() and not dentro(alvo, p):
            motivos.append(f"{nome} symlink/escape para fora")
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
        tokens = re.findall(r"[0-9a-fA-F]+",
                            done.read_text(errors="replace")) \
            if done_det["bytes"] else []
        ck_ok = bool(done_det["bytes"] and
                     ck_det["sha256"] in [t.lower() for t in tokens])
        if done_det["bytes"] and not ck_ok:
            motivos.append("DONE nao contem sha256 do checkpoint.json "
                           "como token isolado")
    mans = sorted(x.name for x in p.glob("MANIFESTO*") if x.is_file())
    man_detalhe, folhas_fechadas = [], []
    if not mans:
        motivos.append("sem MANIFESTO")
    for mn in mans:
        if not dentro(p / mn, p):
            motivos.append(f"{mn} symlink/escape para fora")
        linhas = [l for l in (p / mn).read_text(errors="replace").splitlines()
                  if l.strip()]
        erros, inclui_rel, vistos = [], False, set()
        if not linhas:
            erros.append("manifesto vazio")
        for ln in linhas:
            m = re.fullmatch(r"([0-9a-f]{64})  (.+)", ln)
            if not m:
                erros.append(f"linha malformada: {ln[:60]!r}")
                continue
            rel, alvo = m.group(2), p / m.group(2)
            if rel in vistos:
                erros.append(f"path duplicado no manifesto: {rel}")
                continue
            vistos.add(rel)
            if rel in rel_ok:
                inclui_rel = True
            if Path(rel).is_absolute() or ".." in Path(rel).parts:
                erros.append(f"path com escape: {rel}")
            elif not alvo.is_file():
                erros.append(f"arquivo do manifesto ausente: {rel}")
            elif not dentro(alvo, p):
                erros.append(f"symlink/escape para fora: {rel}")
            elif sha(alvo) != m.group(1):
                erros.append(f"hash nao confere: {rel}")
            elif (rel.lower().endswith(".png")
                  and ("folha" in Path(rel).name.lower()
                       or rel.startswith("sheets/"))):
                info = png_info(alvo)
                if info is None:
                    erros.append(f"folha nao e PNG completa decodificavel "
                                 f"(chunks/CRC/IDAT/scanlines/IEND): {rel}")
                else:
                    folhas_fechadas.append({"path": rel, **info})
        if linhas and not inclui_rel:
            erros.append("manifesto nao inclui o RELATORIO da versao")
        man_detalhe.append({"nome": mn, "sha256": sha(p / mn),
                            "linhas": len(linhas), "erros": erros,
                            "inclui_relatorio": inclui_rel})
        motivos += [f"{mn}: {e}" for e in erros]
    if not folhas_fechadas:
        motivos.append("sem folha .png PNG-completa fechada no manifesto "
                       "(folha/sheets, hash conferindo, IDAT decodifica)")
    return {"existe": True, "relatorios": rel_detalhe,
            "relatorio_ok": rel_ok, "done": done_det,
            "checkpoint": ck_det, "checkpoint_done_confere": ck_ok,
            "manifestos": man_detalhe,
            "folhas_fechadas": sorted(folhas_fechadas,
                                      key=lambda f: f["path"]),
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
    proprio, proprio_escape = {}, []
    for k in ESPERADO_PROPRIO:
        alvo = Path(base) / k
        proprio[k] = sha(alvo) if alvo.exists() else None
        if alvo.exists() and not dentro(alvo, base):
            proprio_escape.append(k)
    return {"trio": trio, "proprio_sha256": proprio,
            "proprio_escape_symlink": sorted(proprio_escape)}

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
                "proprio_escape_symlink": passa2["proprio_escape_symlink"],
                "fila": {"godot_procs": n, "godot_scripts": scripts}}
    digest = hashlib.sha256(canonico(material).encode()).hexdigest()
    trio = passa2["trio"]
    fechou = all(v["fechou_hash_folha"] for v in trio.values())
    proprio_ok = (passa2["proprio_sha256"] == ESPERADO_PROPRIO
                  and not passa2["proprio_escape_symlink"])
    motivos = [f"{k}: {m}" for k, v in trio.items() for m in v["motivos"]]
    if not consistente:
        motivos.append("leitura rasgada: estado mudou durante a captura "
                       "(passa1 != passa2), snapshot invalido")
    if passa2["proprio_sha256"] != ESPERADO_PROPRIO:
        motivos.append(f"shader/receita hash != esperado: "
                       f"{passa2['proprio_sha256']}")
    if passa2["proprio_escape_symlink"]:
        motivos.append(f"proprio symlink/escape para fora: "
                       f"{passa2['proprio_escape_symlink']}")
    if n:
        motivos.append(f"fila ocupada: {n} processo(s) Godot em /proc")
    liberado = bool(consistente and fechou and proprio_ok and n == 0)
    return {"guarda": "v39 snapshot unico anti-TOCTOU (leitura dupla, "
                      "digest canonico, PNG-completa-decodificavel+"
                      "anti-symlink+anti-duplicata+DONE-token)",
            "capturado_em_utc": datetime.now(timezone.utc).isoformat(),
            "capturado_em_epoch": time.time(),
            "leitura_consistente": consistente,
            "trio": trio, "trio_fechou_hash_folha": fechou,
            "proprio_sha256": passa2["proprio_sha256"],
            "proprio_ok": proprio_ok,
            "fila": material["fila"], "fila_livre": n == 0,
            "digest": digest,
            "liberado_compilar_renderizar": liberado,
            "exit_code_guarda": 0 if liberado else 2,
            "motivos_bloqueio": motivos,
            "anti_toctou": "bloqueado (exit2) nao autoriza mesmo se "
                           "fechar depois (snapshot novo/frente nova, "
                           "sem polling/re-checagem); liberado so com "
                           "verificar(digest) identico imediatamente "
                           "antes de cada Godot"}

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
