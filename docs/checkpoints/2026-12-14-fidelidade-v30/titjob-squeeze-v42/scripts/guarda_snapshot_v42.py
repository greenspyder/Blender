#!/usr/bin/env python3
"""Guarda anti-TOCTOU de SNAPSHOT UNICO v42 (offline, somente leitura).

Base v41 (leitura dupla, digest canonico, PNG completa nao-branca
alfa-correto tRNS+stats-opacos, pixels reconstruidos unfilter/Adam7/
PLTE, anti-symlink, anti-duplicata, DONE-token; bloqueado nao autoriza
depois, liberado so com verificar(digest) identico antes de cada Godot;
exit 0/2). Endurecimento NOVO v42 fecha furos REAIS da v41 (provados
em preparo_v42.py importando a guarda v41 sobre o mesmo sintetico):
(1) GLB: a v41 fechava o trio sem nenhum GLB, com varios GLBs ou com
.glb falso; a v42 exige GLB UNICO valido no manifesto do unificado
(magic glTF, versao 2, length==bytes, chunks ate EOF, 1o chunk JSON
asset.version 2.x, no maximo 1 BIN) e no maximo 1 GLB nas demais
frentes. (2) Folha thumbnail: 64x48 (ou 16x16) variada fechava; a v42
exige folha >=320x240. (3) Checkpoint: a v41 fechava sem
checkpoint.json (DONE qualquer nao-vazio) ou com checkpoint arbitrario;
a v42 exige checkpoint.json JSON com status=done e front_id==diretorio
e DONE token==sha256(checkpoint). (4) PNG spec: PLTE proibida em
color_type 0/4, PLTE <=2^bit_depth entradas no tipo 3, chunk critico
desconhecido invalida, tipo de chunk so letras com bit reservado
maiusculo, IDATs consecutivos, ancillary singleton nao duplica.
(5) Manifesto canonico: path nao-canonico (./, //, /./, backslash)
invalida -- a v41 aceitava o mesmo arquivo 2x sob grafias distintas.
(6) Arquivo regular de verdade: symlink (mesmo p/ dentro), hardlink
(nlink>1, folha ligada de fora passava) e diretorio do trio symlink
invalidam. (7) Duplicata ENTRE frentes: mesma folha/GLB/relatorio
(bytes identicos) em 2+ frentes invalida -- a v41 liberava o trio com
a mesma folha copiada nas tres. (8) Leitura UNICA por arquivo: hash e
parse (PNG/GLB) sobre os MESMOS bytes (a v41 relia p/ png_info depois
de hashear). (9) Digest vincula o codigo da guarda: sha256 deste
arquivo entra no proprio/material -- verificar com guarda editada
muda o digest (a v41 nao vinculava). (10) Estatisticas EXATAS ate
4MP (a v41 amostava passo fixo >262144px: padrao periodico alinhado
ao passo enviesava/bloqueava folha boa) e tetos anti-bomba antes de
descomprimir (dimensao/pixels/raw; IHDR gigante travava a v41 em
_linhas_esperadas). Trio v42 = bracos v7/maos v16/unificado v11 +
barriga-umbigo v15 (tarefa: trio unificado/barriga/squeeze; squeeze
v41 fechada conferida por hash na etapa 01). Limites restantes: folha
variada de outra pose passa (julgamento visual manual/Lucas); limiares
(tamanho minimo, nao-branca, tetos) sao decisao pendente de adocao,
nao presumidos; >4MP volta a amostra passo fixo; hash nao prova
autoria; leitura dupla nao ve ABA; fila /proc e fotografia (exe
renomeado escapa); GLB valido estrutural nao prova malha/pose certa.
Nao compila/renderiza/escreve."""
import argparse, hashlib, json, os, posixpath, re, stat, struct, sys
import time, zlib
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
# (nome, diretorio, versao, glb_unico_exigido)
TRIO = [("bracos_v7", "titjob-bracos-v7-2026-12-14", "v7", False),
        ("maos_v16", "maos-v16-2026-12-14", "v16", False),
        ("unificado_v11", "corpo-unificado-v11-2026-12-14", "v11", True),
        ("barriga_v15", "barriga-umbigo-v15-2026-12-14", "v15", False)]
ESPERADO_PROPRIO = {
    "squeeze_v42.gdshader":
        "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v42_blend.gdshader":
        "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v42_quintico.gdshader":
        "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v42_centroplano.gdshader":
        "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json":
        "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b"}
PNG_SIG = b"\x89PNG\r\n\x1a\n"
FOLHA_MIN = {"largura": 320, "altura": 240}
PNG_TETOS = {"dim_max": 16384, "pixels_max": 67108864,
             "raw_max": 268435456, "arquivo_max": 134217728}
GLB_MAX = 536870912

def sha_bytes(dados):
    return hashlib.sha256(dados).hexdigest()

def sha(p):
    return sha_bytes(Path(p).read_bytes())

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

def ler_regular(alvo):
    """(bytes, None) se arquivo regular nao-symlink nlink==1, senao
    (None, motivo). Leitura unica: hash e parse usam estes bytes."""
    try:
        st = os.lstat(alvo)
    except OSError:
        return None, "ausente"
    if stat.S_ISLNK(st.st_mode):
        return None, "symlink"
    if not stat.S_ISREG(st.st_mode):
        return None, "nao-regular"
    if st.st_nlink != 1:
        return None, f"hardlink nlink={st.st_nlink}"
    try:
        return Path(alvo).read_bytes(), None
    except OSError as e:
        return None, f"leitura falhou: {e}"

CANAIS = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}
BIT_DEPTHS = {0: (1, 2, 4, 8, 16), 2: (8, 16), 3: (1, 2, 4, 8),
              4: (8, 16), 6: (8, 16)}
ADAM7 = [(0, 0, 8, 8), (4, 0, 8, 8), (0, 4, 4, 8), (2, 0, 4, 4),
         (0, 2, 2, 4), (1, 0, 2, 2), (0, 1, 1, 2)]
CRITICOS = {b"IHDR", b"PLTE", b"IDAT", b"IEND"}
SINGLETONS = {b"gAMA", b"cHRM", b"sRGB", b"iCCP", b"sBIT", b"bKGD",
              b"hIST", b"pHYs", b"tIME", b"sTER"}

def _linhas_esperadas(w, h, bit_depth, color_type, interlace):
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
EXATO_MAX = 4194304

def _passes(w, h, interlace):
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
    a amostra crua p/ tRNS; <8-bit desembrulha MSB (herdado v41)."""
    canais = CANAIS[color_type]
    if bit_depth == 16:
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

def _stats_de_contagem(contagem, opacos, n, total, trns, amostragem):
    if opacos:
        soma = soma2 = 0.0
        for (r, g, b), c in contagem.items():
            lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
            soma += lum * c
            soma2 += lum * lum * c
        media = soma / opacos
        desvio = max(0.0, soma2 / opacos - media * media) ** 0.5
        dominante = max(contagem.values()) / opacos
    else:
        desvio, dominante = 0.0, 1.0
    stats = {"pixels_total": total, "pixels_amostrados": n,
             "amostragem": amostragem,
             "cores_unicas_opacas": len(contagem),
             "dominante_frac_opacos": round(dominante, 6),
             "desvio_luminancia_opacos": round(desvio, 4),
             "opacos_frac": round(opacos / n, 6) if n else 0.0,
             "trns": trns is not None}
    stats["nao_branca"] = bool(
        n and len(contagem) >= LIMIARES_NAO_BRANCA["cores_unicas_min"]
        and dominante <= LIMIARES_NAO_BRANCA["dominante_max"]
        and desvio >= LIMIARES_NAO_BRANCA["desvio_lum_min"]
        and opacos / n >= LIMIARES_NAO_BRANCA["opacos_min"])
    return stats

def _stats_exatas_bit8(linhas, color_type, plte, trns):
    """Contagem exata (todos os pixels) p/ bit_depth 8, so opacos.
    None se indice PLTE fora da paleta."""
    contagem, opacos, n = Counter(), 0, 0
    for pw, linha in linhas:
        n += pw
        if color_type == 2:
            for rgb, c in Counter(zip(linha[0::3], linha[1::3],
                                      linha[2::3])).items():
                if trns is None or rgb != trns:
                    contagem[rgb] += c
                    opacos += c
        elif color_type == 6:
            for (r, g, b, a), c in Counter(zip(
                    linha[0::4], linha[1::4], linha[2::4],
                    linha[3::4])).items():
                if a >= 128:
                    contagem[(r, g, b)] += c
                    opacos += c
        elif color_type == 0:
            for v, c in Counter(linha[:pw]).items():
                if trns is None or v != trns[0]:
                    contagem[(v, v, v)] += c
                    opacos += c
        elif color_type == 3:
            for idx, c in Counter(linha[:pw]).items():
                if plte is None or idx * 3 + 2 >= len(plte):
                    return None
                alfa = trns[idx] if trns is not None \
                    and idx < len(trns) else 255
                if alfa >= 128:
                    contagem[(plte[idx * 3], plte[idx * 3 + 1],
                              plte[idx * 3 + 2])] += c
                    opacos += c
        else:  # 4 cinza+alfa
            for (v, a), c in Counter(zip(linha[0::2],
                                         linha[1::2])).items():
                if a >= 128:
                    contagem[(v, v, v)] += c
                    opacos += c
    total = sum(pw for pw, _ in linhas)
    return _stats_de_contagem(contagem, opacos, n, total, trns, "exata")

def _stats_nao_branca(linhas, bit_depth, color_type, plte, trns=None):
    """Estatisticas so sobre OPACOS (alfa>=128, v41). v42: exatas ate
    EXATO_MAX pixels; acima, amostra deterministica passo fixo (limite
    declarado). None se invalido."""
    total = sum(pw for pw, _ in linhas)
    if total <= EXATO_MAX and bit_depth == 8:
        return _stats_exatas_bit8(linhas, color_type, plte, trns)
    passo = 1 if total <= EXATO_MAX else \
        (total + AMOSTRA_MAX - 1) // AMOSTRA_MAX
    contagem, n, opacos, idx = Counter(), 0, 0, 0
    for pw, linha in linhas:
        px = _pixels(linha, pw, bit_depth, color_type, plte, trns)
        if px is None:
            return None
        for p in px:
            if idx % passo == 0:
                n += 1
                if p[3] >= 128:
                    opacos += 1
                    contagem[p[:3]] += 1
            idx += 1
    return _stats_de_contagem(
        contagem, opacos, n, total, trns,
        "exata" if passo == 1 else f"passo{passo}")

_PNG_CACHE = {}
_GLB_CACHE = {}

def png_info_bytes(dados):
    """dict se PNG completa decodificavel (stats nao-branca alfa-
    correto), senao None. v42: spec estrito + tetos anti-bomba.
    Cache enderecado por conteudo (mesmos bytes, mesmo info)."""
    chave = sha_bytes(dados)
    if chave in _PNG_CACHE:
        return _PNG_CACHE[chave]
    info = _png_info_bytes(dados)
    if len(_PNG_CACHE) > 64:
        _PNG_CACHE.clear()
    _PNG_CACHE[chave] = info
    return info

def _png_info_bytes(dados):
    if len(dados) < 8 or len(dados) > PNG_TETOS["arquivo_max"] \
            or dados[:8] != PNG_SIG:
        return None
    pos, chunks, idat, ihdr, plte, viu_iend = 8, [], [], None, None, False
    trns_raw, trns_antes_plte, idat_fechado = None, False, False
    vistos_singleton = set()
    while pos < len(dados):
        if viu_iend:
            return None  # byte(s) apos o IEND
        if pos + 12 > len(dados):
            return None  # chunk truncado
        (clen,) = struct.unpack(">I", dados[pos:pos + 4])
        tipo = dados[pos + 4:pos + 8]
        fim = pos + 12 + clen
        if clen > 0x7FFFFFFF or fim > len(dados):
            return None
        # tipo: 4 letras ASCII, 3a maiuscula (bit reservado, spec)
        if not all(65 <= c <= 90 or 97 <= c <= 122 for c in tipo) \
                or not 65 <= tipo[2] <= 90:
            return None
        if 65 <= tipo[0] <= 90 and tipo not in CRITICOS:
            return None  # chunk critico desconhecido: nao decodificar
        if tipo in SINGLETONS:
            if tipo in vistos_singleton:
                return None
            vistos_singleton.add(tipo)
        corpo = dados[pos + 8:pos + 8 + clen]
        (crc,) = struct.unpack(">I", dados[pos + 8 + clen:fim])
        if zlib.crc32(tipo + corpo) & 0xFFFFFFFF != crc:
            return None
        if not chunks and tipo != b"IHDR":
            return None
        if tipo == b"IDAT":
            if idat_fechado:
                return None  # IDATs tem de ser consecutivos
            idat.append(corpo)
        elif idat:
            idat_fechado = True
        if tipo == b"IHDR":
            if chunks or clen != 13:
                return None
            ihdr = corpo
        elif tipo == b"PLTE":
            if idat or plte is not None or clen % 3 or clen > 768 \
                    or clen == 0:
                return None
            plte = corpo
        elif tipo == b"tRNS":
            if idat or trns_raw is not None:
                return None  # duplicado ou apos IDAT
            trns_antes_plte = plte is None
            trns_raw = corpo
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
            or (color_type == 3 and not plte)
            or (plte is not None and color_type in (0, 4))
            or (color_type == 3
                and len(plte) // 3 > (1 << bit_depth))
            or w > PNG_TETOS["dim_max"] or h > PNG_TETOS["dim_max"]
            or w * h > PNG_TETOS["pixels_max"]):
        return None
    trns = None
    if trns_raw is not None:
        teto = (1 << bit_depth) - 1
        if color_type == 3:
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
    if esperado > PNG_TETOS["raw_max"]:
        return None  # anti-bomba: nao descomprimir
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
    if recon is None:
        return None
    stats = _stats_nao_branca(recon, bit_depth, color_type, plte, trns)
    if stats is None:
        return None
    return {"largura": w, "altura": h, "bit_depth": bit_depth,
            "color_type": color_type, "interlace": interlace,
            "idat_bytes": len(bruto_idat), "raw_bytes": esperado,
            "chunks": chunks,
            "folha_tamanho_ok": bool(w >= FOLHA_MIN["largura"]
                                     and h >= FOLHA_MIN["altura"]),
            **stats}

def png_info(p):
    dados, erro = ler_regular(p)
    return None if erro else png_info_bytes(dados)

def glb_info_bytes(dados):
    """dict se GLB estruturalmente valido (glTF binario v2), senao
    None. Nao prova malha/pose: so estrutura + asset.version."""
    chave = sha_bytes(dados)
    if chave in _GLB_CACHE:
        return _GLB_CACHE[chave]
    info = _glb_info_bytes(dados)
    if len(_GLB_CACHE) > 64:
        _GLB_CACHE.clear()
    _GLB_CACHE[chave] = info
    return info

def _glb_info_bytes(dados):
    if len(dados) < 20 or len(dados) > GLB_MAX \
            or dados[:4] != b"glTF":
        return None
    versao, total = struct.unpack("<II", dados[4:12])
    if versao != 2 or total != len(dados):
        return None
    pos, chunks, asset_version, bin_bytes = 12, [], None, 0
    while pos < total:
        if pos + 8 > total:
            return None
        clen, ctipo = struct.unpack("<II", dados[pos:pos + 8])
        if clen % 4 or pos + 8 + clen > total:
            return None
        corpo = dados[pos + 8:pos + 8 + clen]
        if not chunks and ctipo != 0x4E4F534A:  # 1o chunk: JSON
            return None
        if ctipo == 0x4E4F534A:
            if chunks:
                return None  # JSON duplicado
            try:
                doc = json.loads(corpo.decode("utf-8"))
            except (ValueError, UnicodeDecodeError):
                return None
            asset = doc.get("asset") if isinstance(doc, dict) else None
            asset_version = asset.get("version") \
                if isinstance(asset, dict) else None
            if not isinstance(asset_version, str) \
                    or not asset_version.startswith("2."):
                return None
            chunks.append("JSON")
        elif ctipo == 0x004E4942:  # BIN, no maximo 1
            if "BIN" in chunks:
                return None
            bin_bytes = clen
            chunks.append("BIN")
        else:
            chunks.append(f"0x{ctipo:08x}")
        pos += 8 + clen
    if pos != total or not chunks:
        return None
    return {"bytes": total, "versao": versao, "chunks": chunks,
            "asset_version": asset_version, "bin_bytes": bin_bytes}

def _canonico_rel(rel):
    return bool(rel) and "\\" not in rel \
        and not posixpath.isabs(rel) \
        and posixpath.normpath(rel) == rel \
        and all(parte not in ("", ".", "..")
                for parte in rel.split("/"))

def frente_estado(p, versao, glb_exigido=False):
    motivos = []
    if p.is_symlink():
        return {"existe": True, "fechou_hash_folha_glb": False,
                "motivos": ["diretorio da frente e symlink"]}
    if not p.is_dir():
        return {"existe": False, "fechou_hash_folha_glb": False,
                "motivos": ["diretorio ausente"]}
    rels = sorted(x.name for x in p.glob("RELATORIO*.md")
                  if versao in x.name.lower())
    rel_detalhe = []
    for r in rels:
        dados, erro = ler_regular(p / r)
        if erro:
            motivos.append(f"RELATORIO {erro}: {r}")
            rel_detalhe.append({"nome": r, "sha256": None, "bytes": None,
                                "erro": erro})
        else:
            rel_detalhe.append({"nome": r, "sha256": sha_bytes(dados),
                                "bytes": len(dados), "erro": None})
    rel_ok = [d["nome"] for d in rel_detalhe
              if d["bytes"] is not None and d["bytes"] >= 200]
    if not rels:
        motivos.append("sem RELATORIO da versao")
    elif not rel_ok and not any("RELATORIO" in m for m in motivos):
        motivos.append("RELATORIO da versao vazio/curto (<200B)")
    done_dados, done_erro = ler_regular(p / "DONE")
    ck_dados, ck_erro = ler_regular(p / "checkpoint.json")
    done_det = {"existe": done_erro != "ausente", "erro": done_erro,
                "sha256": sha_bytes(done_dados) if done_dados else None,
                "bytes": len(done_dados) if done_dados is not None
                else None}
    ck_det = {"existe": ck_erro != "ausente", "erro": ck_erro,
              "sha256": sha_bytes(ck_dados) if ck_dados else None,
              "status": None, "front_id": None}
    if done_erro == "ausente":
        motivos.append("sem DONE")
    elif done_erro:
        motivos.append(f"DONE {done_erro}")
    elif not done_dados:
        motivos.append("DONE vazio")
    if ck_erro == "ausente":
        motivos.append("sem checkpoint.json")
    elif ck_erro:
        motivos.append(f"checkpoint.json {ck_erro}")
    else:
        try:
            ck = json.loads(ck_dados.decode("utf-8"))
        except (ValueError, UnicodeDecodeError):
            ck = None
            motivos.append("checkpoint.json nao e JSON valido")
        if isinstance(ck, dict):
            ck_det["status"] = ck.get("status")
            ck_det["front_id"] = ck.get("front_id")
            if ck.get("status") != "done":
                motivos.append(
                    f"checkpoint status != done: {ck.get('status')!r}")
            if ck.get("front_id") != p.name:
                motivos.append(
                    f"checkpoint front_id != diretorio: "
                    f"{ck.get('front_id')!r} != {p.name!r}")
        elif ck is not None:
            motivos.append("checkpoint.json nao e objeto JSON")
    ck_ok = None
    if ck_dados is not None and done_dados:
        tokens = re.findall(r"[0-9a-fA-F]+",
                            done_dados.decode(errors="replace"))
        ck_ok = ck_det["sha256"] in [t.lower() for t in tokens]
        if not ck_ok:
            motivos.append("DONE nao contem sha256 do checkpoint.json "
                           "como token isolado")
    mans = sorted(x.name for x in p.iterdir()
                  if x.name.startswith("MANIFESTO")
                  and (x.is_file() or x.is_symlink()))
    man_detalhe, folhas_fechadas, glbs_fechados = [], [], []
    glb_linhas = 0
    if not mans:
        motivos.append("sem MANIFESTO")
    for mn in mans:
        dados_man, erro_man = ler_regular(p / mn)
        if erro_man:
            motivos.append(f"{mn} {erro_man}")
            man_detalhe.append({"nome": mn, "sha256": None, "linhas": 0,
                                "erros": [erro_man],
                                "inclui_relatorio": False})
            continue
        linhas = [l for l in dados_man.decode(errors="replace")
                  .splitlines() if l.strip()]
        erros, inclui_rel, vistos = [], False, set()
        if not linhas:
            erros.append("manifesto vazio")
        for ln in linhas:
            m = re.fullmatch(r"([0-9a-f]{64})  (.+)", ln)
            if not m:
                erros.append(f"linha malformada: {ln[:60]!r}")
                continue
            rel = m.group(2)
            if rel in vistos:
                erros.append(f"path duplicado no manifesto: {rel}")
                continue
            vistos.add(rel)
            if rel.lower().endswith(".glb"):
                glb_linhas += 1
            if rel in rel_ok:
                inclui_rel = True
            if not _canonico_rel(rel):
                erros.append(f"path nao-canonico no manifesto: {rel}")
                continue
            alvo = p / rel
            dados, erro = ler_regular(alvo)
            if erro:
                erros.append(f"arquivo do manifesto {erro}: {rel}")
            elif not dentro(alvo, p):
                erros.append(f"symlink/escape para fora: {rel}")
            elif sha_bytes(dados) != m.group(1):
                erros.append(f"hash nao confere: {rel}")
            elif rel.lower().endswith(".png") and (
                    "folha" in Path(rel).name.lower()
                    or rel.startswith("sheets/")):
                info = png_info_bytes(dados)  # mesmos bytes do hash
                if info is None:
                    erros.append(
                        f"folha nao e PNG completa decodificavel "
                        f"(spec/chunks/CRC/IDAT/scanlines/IEND/tetos): "
                        f"{rel}")
                elif not info["nao_branca"]:
                    erros.append(
                        f"folha PNG completa mas em branco/quase vazia/"
                        f"transparente (cores_opacas="
                        f"{info['cores_unicas_opacas']} dominante_opacos="
                        f"{info['dominante_frac_opacos']} "
                        f"desvio_lum_opacos="
                        f"{info['desvio_luminancia_opacos']} "
                        f"opacos={info['opacos_frac']} "
                        f"trns={info['trns']}): {rel}")
                elif not info["folha_tamanho_ok"]:
                    erros.append(
                        f"folha abaixo do tamanho minimo "
                        f"{FOLHA_MIN['largura']}x{FOLHA_MIN['altura']}: "
                        f"{info['largura']}x{info['altura']} {rel}")
                else:
                    folhas_fechadas.append(
                        {"path": rel, "sha256": m.group(1), **info})
            elif rel.lower().endswith(".glb"):
                info = glb_info_bytes(dados)  # mesmos bytes do hash
                if info is None:
                    erros.append(
                        f"GLB invalido (magic/versao/length/chunks/"
                        f"JSON asset.version): {rel}")
                else:
                    glbs_fechados.append(
                        {"path": rel, "sha256": m.group(1), **info})
        if linhas and not inclui_rel:
            erros.append("manifesto nao inclui o RELATORIO da versao")
        man_detalhe.append({"nome": mn, "sha256": sha_bytes(dados_man),
                            "linhas": len(linhas), "erros": erros,
                            "inclui_relatorio": inclui_rel})
        motivos += [f"{mn}: {e}" for e in erros]
    if glb_exigido and glb_linhas != 1:
        motivos.append(f"GLB unico exigido no manifesto: "
                       f"{glb_linhas} linha(s) .glb")
    elif not glb_exigido and glb_linhas > 1:
        motivos.append(f"GLB ambiguo no manifesto: "
                       f"{glb_linhas} linhas .glb (maximo 1)")
    if not folhas_fechadas:
        motivos.append("sem folha .png PNG-completa nao-branca "
                       f">={FOLHA_MIN['largura']}x{FOLHA_MIN['altura']} "
                       "fechada no manifesto (folha/sheets, hash "
                       "conferindo, IDAT decodifica, pixels "
                       "reconstruidos variados alfa-correto)")
    return {"existe": True, "relatorios": rel_detalhe,
            "relatorio_ok": rel_ok, "done": done_det,
            "checkpoint": ck_det, "checkpoint_done_confere": ck_ok,
            "manifestos": man_detalhe,
            "folhas_fechadas": sorted(folhas_fechadas,
                                      key=lambda f: f["path"]),
            "glbs_fechados": sorted(glbs_fechados,
                                    key=lambda f: f["path"]),
            "glb_linhas_manifesto": glb_linhas,
            "glb_unico_exigido": glb_exigido,
            "fechou_hash_folha_glb": not motivos, "motivos": motivos}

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
    trio = {nome: frente_estado(Path(scr) / d, v, glb)
            for nome, d, v, glb in TRIO}
    proprio, proprio_escape = {}, []
    for k in ESPERADO_PROPRIO:
        alvo = Path(base) / k
        dados, erro = ler_regular(alvo)
        proprio[k] = sha_bytes(dados) if dados is not None else None
        if erro not in (None, "ausente"):
            proprio_escape.append(f"{k}:{erro}")
    # digest vincula o codigo da guarda (v42)
    guarda_dados, guarda_erro = ler_regular(Path(__file__))
    proprio["scripts/guarda_snapshot_v42.py"] = \
        sha_bytes(guarda_dados) if guarda_dados is not None else None
    if guarda_erro:
        proprio_escape.append(f"guarda:{guarda_erro}")
    return {"trio": trio, "proprio_sha256": proprio,
            "proprio_escape_symlink": sorted(proprio_escape)}

def _duplicatas_entre_frentes(trio):
    motivos = []
    for rotulo, chave in (("folha", "folhas_fechadas"),
                          ("GLB", "glbs_fechados")):
        por_hash = {}
        for nome, estado in trio.items():
            for item in estado.get(chave, []):
                por_hash.setdefault(item["sha256"], []).append(nome)
        for h, nomes in sorted(por_hash.items()):
            if len(set(nomes)) > 1:
                motivos.append(
                    f"{rotulo} identica entre frentes "
                    f"{sorted(set(nomes))}: sha256 {h}")
    por_hash = {}
    for nome, estado in trio.items():
        for rel in estado.get("relatorios", []):
            if rel.get("sha256"):
                por_hash.setdefault(rel["sha256"], []).append(nome)
    for h, nomes in sorted(por_hash.items()):
        if len(set(nomes)) > 1:
            motivos.append(
                f"RELATORIO identico entre frentes "
                f"{sorted(set(nomes))}: sha256 {h}")
    return motivos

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
    duplicatas = _duplicatas_entre_frentes(trio)
    fechou = all(v["fechou_hash_folha_glb"] for v in trio.values()) \
        and not duplicatas
    proprio_ok = (all(passa2["proprio_sha256"].get(k) == v
                      for k, v in ESPERADO_PROPRIO.items())
                  and passa2["proprio_sha256"].get(
                      "scripts/guarda_snapshot_v42.py") is not None
                  and not passa2["proprio_escape_symlink"])
    motivos = [f"{k}: {m}" for k, v in trio.items() for m in v["motivos"]]
    motivos += duplicatas
    if not consistente:
        motivos.append("leitura rasgada: estado mudou durante a captura "
                       "(passa1 != passa2), snapshot invalido")
    if not proprio_ok:
        motivos.append(f"proprio (shader/receita/guarda) hash/escape: "
                       f"{passa2['proprio_sha256']} "
                       f"{passa2['proprio_escape_symlink']}")
    if n:
        motivos.append(f"fila ocupada: {n} processo(s) Godot em /proc")
    liberado = bool(consistente and fechou and proprio_ok and n == 0)
    return {"guarda": "v42 snapshot unico anti-TOCTOU (leitura dupla+"
                      "unica, digest canonico vinculado ao codigo da "
                      "guarda, PNG-completa-nao-branca alfa-correto "
                      "spec-estrito+folha-minima+tetos, GLB unico "
                      "valido no unificado, checkpoint done/front_id, "
                      "manifesto canonico, anti-symlink/hardlink, "
                      "anti-duplicata intra+entre frentes, DONE-token)",
            "capturado_em_utc": datetime.now(timezone.utc).isoformat(),
            "capturado_em_epoch": time.time(),
            "leitura_consistente": consistente,
            "trio": trio, "trio_fechou_hash_folha_glb": fechou,
            "duplicatas_entre_frentes": duplicatas,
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
