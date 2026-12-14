#!/usr/bin/env python3
"""Guarda anti-TOCTOU de SNAPSHOT UNICO v41 (offline, somente leitura).

Base v40 (leitura dupla, digest canonico, PNG completa nao-branca com
pixels reconstruidos unfilter/Adam7/PLTE, anti-symlink, anti-duplicata,
DONE-token; bloqueado nao autoriza depois, liberado so com
verificar(digest) identico antes de cada Godot; exit 0/2).
Endurecimento NOVO v41 fecha dois limites de ALFA da v40:
(1) "tRNS ignorado" -- transparencia via tRNS (paleta: alfa por indice;
cinza/RGB: cor transparente, comparada na amostra crua incl. 16-bit)
agora entra nos opacos; tRNS malformado (duplicado, apos IDAT, antes
da PLTE, comprimento errado p/ o color_type, mais longo que a paleta,
valor fora da faixa do bit_depth, ou em color_type 4/6 que ja tem
alfa) invalida a folha. (2) Estatisticas nao-branca (cores/dominante/
desvio) eram sobre TODOS os pixels amostrados: 51% opaco solido + 49%
transparente variado inflava cores/desvio e liberava folha opaca em
branco; agora cores/dominante/desvio sao so sobre pixels OPACOS
(alfa>=128) e opacos_frac segue sobre o total. Limiares inalterados
(>=16 cores opacas, dominante opaca <=98%, desvio opaco >=2,0,
opacos >=50%). Limites restantes: folha variada de outra pose passa
(julgamento visual manual/Lucas); folha legitima quase monocromatica
bloquearia (limiar = decisao pendente, nao presumido); amostra de ate
262144 estima dominante/desvio; hash nao prova autoria; leitura dupla
nao ve ABA; fila /proc e fotografia. Nao compila/renderiza/escreve."""
import argparse, hashlib, json, os, re, struct, sys, time, zlib
from datetime import datetime, timezone
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
TRIO = [("bracos_v7", "titjob-bracos-v7-2026-12-14", "v7"),
        ("maos_v16", "maos-v16-2026-12-14", "v16"),
        ("unificado_v11", "corpo-unificado-v11-2026-12-14", "v11")]
ESPERADO_PROPRIO = {
    "squeeze_v41.gdshader":
        "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v41_blend.gdshader":
        "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v41_quintico.gdshader":
        "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v41_centroplano.gdshader":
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

LIMIARES_NAO_BRANCA = {"cores_unicas_min": 16, "dominante_max": 0.98,
                       "desvio_lum_min": 2.0, "opacos_min": 0.5}
AMOSTRA_MAX = 262144

def _passes(w, h, interlace):
    """[(largura_px, altura_px)] por passe, na ordem do raw."""
    if interlace == 0:
        return [(w, h)]
    out = []
    for x0, y0, dx, dy in ADAM7:
        pw = (w - x0 + dx - 1) // dx if w > x0 else 0
        ph = (h - y0 + dy - 1) // dy if h > y0 else 0
        if pw and ph:
            out.append((pw, ph))
    return out

def _paeth(a, b, c):
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    return a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)

def _reconstruir(raw, w, h, bit_depth, color_type, interlace):
    """[scanlines reconstruidas (bytes)] ou None se filtro invalido.
    Aplica unfilter 0-4 (None/Sub/Up/Average/Paeth), prev zera a
    cada passe Adam7; bpp = ceil(bits por pixel / 8) (spec PNG)."""
    bpp = max(1, (CANAIS[color_type] * bit_depth + 7) // 8)
    linhas, off = [], 0
    for pw, ph in _passes(w, h, interlace):
        n = (pw * CANAIS[color_type] * bit_depth + 7) // 8
        prev = bytearray(n)
        for _ in range(ph):
            filtro = raw[off]
            if filtro > 4:
                return None
            cur = bytearray(raw[off + 1:off + 1 + n])
            off += 1 + n
            if filtro == 1:
                for i in range(bpp, n):
                    cur[i] = (cur[i] + cur[i - bpp]) & 0xFF
            elif filtro == 2:
                for i in range(n):
                    cur[i] = (cur[i] + prev[i]) & 0xFF
            elif filtro == 3:
                for i in range(n):
                    esq = cur[i - bpp] if i >= bpp else 0
                    cur[i] = (cur[i] + ((esq + prev[i]) >> 1)) & 0xFF
            elif filtro == 4:
                for i in range(n):
                    esq = cur[i - bpp] if i >= bpp else 0
                    sup_esq = prev[i - bpp] if i >= bpp else 0
                    cur[i] = (cur[i] + _paeth(esq, prev[i], sup_esq)) & 0xFF
            linhas.append((pw, bytes(cur)))
            prev = cur
    return linhas

def _pixels(linha, pw, bit_depth, color_type, plte, trns=None):
    """Pixels (r,g,b,a) 0-255 de uma scanline reconstruida, ou None
    (indice PLTE fora da paleta). 16-bit usa o byte alto p/ exibir e
    a amostra crua p/ tRNS; <8-bit desembrulha MSB. trns: tupla de
    valores crus (cinza/RGB) ou bytes de alfa por indice (paleta)."""
    canais = CANAIS[color_type]
    if bit_depth == 16:  # cru 0-65535 (tRNS compara cru); disp = alto
        cru = [(linha[i] << 8) | linha[i + 1]
               for i in range(0, pw * canais * 2, 2)]
        amostras = [v >> 8 for v in cru]
    elif bit_depth == 8:
        cru = amostras = list(linha[:pw * canais])
    else:
        cru, mascara = [], (1 << bit_depth) - 1
        for byte in linha:
            for shift in range(8 - bit_depth, -1, -bit_depth):
                cru.append((byte >> shift) & mascara)
        cru = cru[:pw * canais]
        amostras = ([v * 255 // mascara for v in cru]
                    if color_type == 0 else cru)
    out = []
    for i in range(pw):
        s = amostras[i * canais:(i + 1) * canais]
        c = cru[i * canais:(i + 1) * canais]
        if color_type == 0:
            alfa = 0 if trns is not None and c[0] == trns[0] else 255
            out.append((s[0], s[0], s[0], alfa))
        elif color_type == 2:
            alfa = 0 if trns is not None and tuple(c) == trns else 255
            out.append((s[0], s[1], s[2], alfa))
        elif color_type == 3:
            if plte is None or s[0] * 3 + 2 >= len(plte):
                return None
            alfa = trns[s[0]] if trns is not None and s[0] < len(trns) \
                else 255
            out.append((plte[s[0] * 3], plte[s[0] * 3 + 1],
                        plte[s[0] * 3 + 2], alfa))
        elif color_type == 4:
            out.append((s[0], s[0], s[0], s[1]))
        else:
            out.append((s[0], s[1], s[2], s[3]))
    return out

def _stats_nao_branca(linhas, bit_depth, color_type, plte, trns=None):
    """Estatisticas sobre amostra deterministica (passo fixo) de
    ate AMOSTRA_MAX pixels reconstruidos; cores/dominante/desvio so
    sobre OPACOS (v41: transparente nao infla); None se invalido."""
    total = sum(pw for pw, _ in linhas)
    passo = max(1, (total + AMOSTRA_MAX - 1) // AMOSTRA_MAX)
    contagem, n, soma, soma2, opacos, idx = {}, 0, 0.0, 0.0, 0, 0
    for pw, linha in linhas:
        px = _pixels(linha, pw, bit_depth, color_type, plte, trns)
        if px is None:
            return None
        for p in px:
            if idx % passo == 0:
                n += 1
                if p[3] >= 128:  # so opaco conta p/ nao-branca
                    opacos += 1
                    contagem[p[:3]] = contagem.get(p[:3], 0) + 1
                    lum = 0.2126 * p[0] + 0.7152 * p[1] + 0.0722 * p[2]
                    soma += lum
                    soma2 += lum * lum
            idx += 1
    if opacos:
        media = soma / opacos
        desvio = max(0.0, soma2 / opacos - media * media) ** 0.5
        dominante = max(contagem.values()) / opacos
    else:
        desvio, dominante = 0.0, 1.0
    stats = {"pixels_total": total, "pixels_amostrados": n,
             "cores_unicas_opacas": len(contagem),
             "dominante_frac_opacos": round(dominante, 6),
             "desvio_luminancia_opacos": round(desvio, 4),
             "opacos_frac": round(opacos / n, 6),
             "trns": trns is not None}
    stats["nao_branca"] = bool(
        len(contagem) >= LIMIARES_NAO_BRANCA["cores_unicas_min"]
        and dominante <= LIMIARES_NAO_BRANCA["dominante_max"]
        and desvio >= LIMIARES_NAO_BRANCA["desvio_lum_min"]
        and opacos / n >= LIMIARES_NAO_BRANCA["opacos_min"])
    return stats

def png_info(p):
    """dict se PNG completa decodificavel (com stats nao-branca
    alfa-correto tRNS+opacos), senao None (v41)."""
    try:
        dados = Path(p).read_bytes()
    except OSError:
        return None
    if len(dados) < 8 or dados[:8] != PNG_SIG:
        return None
    pos, chunks, idat, ihdr, plte, viu_iend = 8, [], [], None, None, False
    trns_raw, trns_antes_plte = None, False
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
            if idat or plte is not None or clen % 3 or clen > 768:
                return None
            plte = corpo
        elif tipo == b"tRNS":
            if idat or trns_raw is not None:
                return None  # duplicado ou apos IDAT
            trns_antes_plte = plte is None
            trns_raw = corpo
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
            or (color_type == 3 and not plte)):
        return None
    trns = None
    if trns_raw is not None:
        teto = (1 << bit_depth) - 1
        if color_type == 3:  # alfa por indice; tRNS depois da PLTE
            if trns_antes_plte or not 1 <= len(trns_raw) <= len(plte) // 3:
                return None
            trns = trns_raw
        elif color_type == 0:
            if len(trns_raw) != 2:
                return None
            (v,) = struct.unpack(">H", trns_raw)
            if v > teto:
                return None
            trns = (v,)
        elif color_type == 2:
            if len(trns_raw) != 6:
                return None
            trns = struct.unpack(">HHH", trns_raw)
            if any(v > teto for v in trns):
                return None
        else:  # 4/6 ja tem alfa: tRNS proibido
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
    recon = _reconstruir(raw, w, h, bit_depth, color_type, interlace)
    if recon is None:  # byte de filtro invalido
        return None
    stats = _stats_nao_branca(recon, bit_depth, color_type, plte, trns)
    if stats is None:  # indice PLTE fora da paleta
        return None
    return {"largura": w, "altura": h, "bit_depth": bit_depth,
            "color_type": color_type, "interlace": interlace,
            "idat_bytes": len(bruto_idat), "raw_bytes": esperado,
            "chunks": chunks, **stats}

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
                elif not info["nao_branca"]:
                    erros.append(
                        f"folha PNG completa mas em branco/quase vazia/"
                        f"transparente (cores_opacas="
                        f"{info['cores_unicas_opacas']} dominante_opacos="
                        f"{info['dominante_frac_opacos']} desvio_lum_opacos="
                        f"{info['desvio_luminancia_opacos']} "
                        f"opacos={info['opacos_frac']} trns={info['trns']}"
                        f"): {rel}")
                else:
                    folhas_fechadas.append({"path": rel, **info})
        if linhas and not inclui_rel:
            erros.append("manifesto nao inclui o RELATORIO da versao")
        man_detalhe.append({"nome": mn, "sha256": sha(p / mn),
                            "linhas": len(linhas), "erros": erros,
                            "inclui_relatorio": inclui_rel})
        motivos += [f"{mn}: {e}" for e in erros]
    if not folhas_fechadas:
        motivos.append("sem folha .png PNG-completa nao-branca fechada "
                       "no manifesto (folha/sheets, hash conferindo, "
                       "IDAT decodifica, pixels reconstruidos variados)")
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
    return {"guarda": "v41 snapshot unico anti-TOCTOU (leitura dupla, "
                      "digest canonico, PNG-completa-nao-branca "
                      "pixels-reconstruidos+anti-symlink+"
                      "anti-duplicata+DONE-token)",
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
