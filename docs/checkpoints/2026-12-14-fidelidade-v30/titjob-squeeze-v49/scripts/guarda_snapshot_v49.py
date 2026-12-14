#!/usr/bin/env python3
"""Guarda anti-TOCTOU de SNAPSHOT UNICO v49 (offline, somente leitura).

Furos REAIS da v48 fechados (provados importando a guarda v48 no
mesmo sintetico/descritor, onde ela LIBERAVA): validar_vistas_
legiveis da v48 so exigia presenca dos padroes de hide (extra
"body*"/"body.011*" escondendo o corpo/pele e variante "body_010"
sem * passavam), rotulo de excecao contendo Lucas+17:25 mesmo
negado, distancia_m qualquer >0 (0,001 m e 100 m passavam),
margem ate 0,5 (parte minuscula), vista 640x100000 (aspecto
ilegivel), referencia V30 sem pose_id/hash/lado-a-lado e
sem-equivalente sem motivo, campo contraditorio desconhecido
(roupa_visivel) ignorado, zoom livre, descritor solto da folha
(sem arquivo/folha_sha256/painel: mesmo painel reusado p/ 4
vistas), e versao mais nova com sufixo/sem data/maiuscula fora
do padrao exato de _versoes_mais_novas. v49: hide normativo
conjunto EXATO {dress_001*,panties_001*} e excecao EXATA
{body_010*} (nunca body_010* normativo; casaco oculto somente
excecao Lucas 17:25 rotulada canonica sem negacao), distancia
0,3-5,0 m e margem 0,05-0,35 e vista 640x480..7680x4320 aspecto
0,4-2,5 (limiares PROPOSTOS pendentes de adocao, nao dose/Q18/
tdose/h/peso), referencia amarrada (pose_id+referencia_sha256+
lado_a_lado ou sem-equivalente com motivo), whitelist de campos,
zoom so x=0/+-h/2, arquivo .png canonico+folha_sha256 hex64+
painel distinto por vista, vista conta_como_evidencia=false e
diagnostico honesto (nao conta e nao bloqueia: falso positivo da
v48 removido), versao mais nova com sufixo/sem data/caixa alta
bloqueia (mesma/mais velha com sufixo nao bloqueia). Correcao
Lucas 2026-12-14 17:22-17:26 mantida: render que nao mostra a
parte nao conta; sem roupa, body_010 oculto, afastado peito/
titjob frontal+perfil, referencia/sem equivalente. Descritor e
do contrato de entrega squeeze; NAO exigido das dependencias
trio/barriga (sem falso positivo sobre frente fechada pelo kit).
Herda v48 integral: GLB area/matrix/quat/node/NaN/sparse/stride/
alinhamento/indices/imagem/asset, folha duplicata pixels
normalizados, entrega ext/dirs/listado, relatorio intra, mtime
futuro, checkpoint amarrado ao front.json, GLB triangulos/
POSITION, folha pixels crus, extra recursivo, JSON finito,
O_NOFOLLOW, MANIFESTO.json+RELATORIO.md, fila 3x, GLB unico
autocontido no unificado, folha >=320x240 PNG spec estrito,
tetos, manifesto canonico, anti-symlink/hardlink, duplicata
intra+entre, leitura unica+dupla, digest vinculado ao codigo e
as versoes mais novas, exit 0/2, bloqueado nao autoriza depois,
liberado so com verificar(digest) identico antes de cada Godot.
Trio v49 = bracos v7/maos v16/unificado v11 + barriga-umbigo v25
(mais novas no nascimento; squeeze v48 fechada por hash etapa
01). Limites: descritor e declaracao conferida, nao prova pixels
(julgamento visual manual/Lucas continua); limiares propostos;
proj/renders/scripts/testes fora; folha >4MP sem hash
normalizado; area quase-zero passa; extensionsRequired nao
conferido; checkpoint kit-consistente forjavel; folha de outra
pose com descritor coerente passa; leitura dupla nao ve ABA;
fila /proc e fotografia; GLB estrutural nao prova malha/pose.
Nao compila/renderiza/escreve.
"""
import argparse, base64, binascii, hashlib, json, math, os
import posixpath, re, stat, struct, sys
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
        ("barriga_v25", "barriga-umbigo-v25-2026-12-14", "v25", False)]
ESPERADO_PROPRIO = {
    "squeeze_v49.gdshader":
        "d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06",
    "squeeze_v49_blend.gdshader":
        "939b4b7d562fe5e791fe5d5a6d2927893b041022162cd7bfe6d9de34df1ce30d",
    "squeeze_v49_quintico.gdshader":
        "b957797cb6bbb4ed6b9f3634d60dae69f70db1f59beadf6a3a026a359d86cd90",
    "squeeze_v49_centroplano.gdshader":
        "d723a64094bcb6efc03f76f26f74d5ab928f20ca38d8eacd59a543f8780fd551",
    "receita_base_v30.json":
        "9f10982e778b6030b4758d6d367f680c59cc610f1c6695b7477d7b3bf856167b"}
PNG_SIG = b"\x89PNG\r\n\x1a\n"
FOLHA_MIN = {"largura": 320, "altura": 240}
PNG_TETOS = {"dim_max": 16384, "pixels_max": 67108864,
             "raw_max": 268435456, "arquivo_max": 134217728}
GLB_MAX = 536870912
TETO_TEXTO = 16777216  # relatorio/manifesto/checkpoint/DONE, pre-leitura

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

def ler_regular(alvo, teto=None):
    """(bytes, None) se arquivo regular nao-symlink nlink==1, senao
    (None, motivo). Leitura unica: hash e parse usam estes bytes.
    v44: teto por stat ANTES de ler (anti-bomba de memoria)."""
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
    if teto is not None and st.st_size > teto:
        return None, f"acima do teto pre-leitura {st.st_size}>{teto}B"
    # v44: O_NOFOLLOW + fstat no fd (sem janela lstat->open) e
    # leitura limitada a teto+1 (crescimento pos-stat nao estoura)
    try:
        fd = os.open(alvo, os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0))
    except OSError as e:
        return None, f"leitura falhou: {e}"
    try:
        st2 = os.fstat(fd)
        if not stat.S_ISREG(st2.st_mode) or st2.st_nlink != 1:
            return None, "nao-regular/hardlink no fd"
        if (st2.st_dev, st2.st_ino) != (st.st_dev, st.st_ino):
            return None, "arquivo trocado entre lstat e open"
        limite = teto + 1 if teto is not None else None
        partes, total = [], 0
        while limite is None or total < limite:
            bloco = os.read(fd, 1048576 if limite is None
                            else min(1048576, limite - total))
            if not bloco:
                break
            partes.append(bloco); total += len(bloco)
        dados = b"".join(partes)
        if teto is not None and len(dados) > teto:
            return None, f"acima do teto na leitura {len(dados)}>{teto}B"
        return dados, None
    except OSError as e:
        return None, f"leitura falhou: {e}"
    finally:
        os.close(fd)

def _json_estrito(dados):
    """JSON sem chave duplicada em nenhum nivel, ou None."""
    def hook(pares):
        obj = {}
        for k, v in pares:
            if k in obj:
                raise ValueError(f"chave duplicada: {k}")
            obj[k] = v
        return obj
    try:
        return json.loads(
            dados.decode("utf-8"), object_pairs_hook=hook,
            parse_constant=lambda c: (_ for _ in ()).throw(
                ValueError(f"constante nao finita: {c}")))
    except (ValueError, UnicodeDecodeError):
        return None

def _componente_symlink(raiz, rel):
    """True se algum componente intermediario de raiz/rel e symlink
    (alias p/ dentro tambem invalida, v44)."""
    atual = Path(raiz)
    for parte in rel.split("/")[:-1]:
        atual = atual / parte
        if atual.is_symlink():
            return True
    return False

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
                       "desvio_lum_min": 2.0, "opacos_min": 0.5,
                       "alfa255_min": 0.5}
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

def _stats_de_contagem(contagem, opacos, n, total, trns, amostragem,
                       estritos=None):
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
             "alfa255_frac": round(estritos / n, 6)
             if n and estritos is not None else None,
             "trns": trns is not None}
    stats["nao_branca"] = bool(
        n and len(contagem) >= LIMIARES_NAO_BRANCA["cores_unicas_min"]
        and dominante <= LIMIARES_NAO_BRANCA["dominante_max"]
        and desvio >= LIMIARES_NAO_BRANCA["desvio_lum_min"]
        and opacos / n >= LIMIARES_NAO_BRANCA["opacos_min"]
        and estritos is not None
        and estritos / n >= LIMIARES_NAO_BRANCA["alfa255_min"])
    return stats

def _stats_exatas_bit8(linhas, color_type, plte, trns):
    """Contagem exata (todos os pixels) p/ bit_depth 8, so opacos.
    None se indice PLTE fora da paleta."""
    contagem, opacos, n, estritos = Counter(), 0, 0, 0
    for pw, linha in linhas:
        n += pw
        if color_type == 2:
            for rgb, c in Counter(zip(linha[0::3], linha[1::3],
                                      linha[2::3])).items():
                if trns is None or rgb != trns:
                    contagem[rgb] += c
                    opacos += c
                    estritos += c
        elif color_type == 6:
            for (r, g, b, a), c in Counter(zip(
                    linha[0::4], linha[1::4], linha[2::4],
                    linha[3::4])).items():
                if a == 255:
                    estritos += c
                if a >= 128:
                    contagem[(r, g, b)] += c
                    opacos += c
        elif color_type == 0:
            for v, c in Counter(linha[:pw]).items():
                if trns is None or v != trns[0]:
                    contagem[(v, v, v)] += c
                    opacos += c
                    estritos += c
        elif color_type == 3:
            for idx, c in Counter(linha[:pw]).items():
                if plte is None or idx * 3 + 2 >= len(plte):
                    return None
                alfa = trns[idx] if trns is not None \
                    and idx < len(trns) else 255
                if alfa == 255:
                    estritos += c
                if alfa >= 128:
                    contagem[(plte[idx * 3], plte[idx * 3 + 1],
                              plte[idx * 3 + 2])] += c
                    opacos += c
        else:  # 4 cinza+alfa
            for (v, a), c in Counter(zip(linha[0::2],
                                         linha[1::2])).items():
                if a == 255:
                    estritos += c
                if a >= 128:
                    contagem[(v, v, v)] += c
                    opacos += c
    total = sum(pw for pw, _ in linhas)
    return _stats_de_contagem(contagem, opacos, n, total, trns,
                              "exata", estritos)

def _stats_nao_branca(linhas, bit_depth, color_type, plte, trns=None):
    """Estatisticas so sobre OPACOS (alfa>=128, v41). v42: exatas ate
    EXATO_MAX pixels; acima, amostra deterministica passo fixo (limite
    declarado). None se invalido."""
    total = sum(pw for pw, _ in linhas)
    if total <= EXATO_MAX and bit_depth == 8:
        return _stats_exatas_bit8(linhas, color_type, plte, trns)
    passo = 1 if total <= EXATO_MAX else \
        (total + AMOSTRA_MAX - 1) // AMOSTRA_MAX
    contagem, n, opacos, idx, estritos = Counter(), 0, 0, 0, 0
    for pw, linha in linhas:
        px = _pixels(linha, pw, bit_depth, color_type, plte, trns)
        if px is None:
            return None
        for p in px:
            if idx % passo == 0:
                n += 1
                if p[3] == 255:
                    estritos += 1
                if p[3] >= 128:
                    opacos += 1
                    contagem[p[:3]] += 1
            idx += 1
    return _stats_de_contagem(
        contagem, opacos, n, total, trns,
        "exata" if passo == 1 else f"passo{passo}", estritos)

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
    # paleta/tRNS entram: indices iguais com PLTE diferente nao
    # sao a mesma folha (falso positivo provado no sintetico)
    pixels_sha = sha_bytes(
        f"{w}x{h}x{bit_depth}x{color_type}".encode()
        + (plte or b"") + (trns_raw or b"")
        + b"".join(linha for _pw, linha in recon))
    # v47: pixels EXIBIDOS normalizados RGBA desinterlacados:
    # RGB x RGBA255, cinza x RGB, paleta, interlace duplicavam
    pixels_norm_sha = None
    if w * h <= EXATO_MAX:
        rgba = bytearray(w * h * 4)
        passes = [(0, 0, 1, 1)] if interlace == 0 else ADAM7
        li = 0
        for x0, y0, dx, dy in passes:
            pw = (w - x0 + dx - 1) // dx if w > x0 else 0
            ph = (h - y0 + dy - 1) // dy if h > y0 else 0
            if not pw or not ph:
                continue
            for j in range(ph):
                _pw, linha = recon[li]; li += 1
                px = _pixels(linha, pw, bit_depth, color_type,
                             plte, trns)
                if px is None:
                    return None
                y = y0 + j * dy
                for i, p in enumerate(px):
                    off = (y * w + x0 + i * dx) * 4
                    rgba[off:off + 4] = bytes(p)
        pixels_norm_sha = sha_bytes(
            f"{w}x{h}".encode() + bytes(rgba))
    return {"largura": w, "altura": h, "bit_depth": bit_depth,
            "pixels_sha256": pixels_sha,
            "pixels_norm_sha256": pixels_norm_sha,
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
    bin_corpo = b""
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
            doc = _json_estrito(corpo)
            if not isinstance(doc, dict):
                return None
            asset = doc.get("asset")
            asset_version = asset.get("version") \
                if isinstance(asset, dict) else None
            if asset_version != "2.0":
                return None  # v47: 2.9 nao e glTF conhecido
            min_v = asset.get("minVersion") \
                if isinstance(asset, dict) else None
            if min_v is not None and min_v != "2.0" \
                    and not (isinstance(min_v, str)
                             and re.fullmatch(r"1\.\d+", min_v)):
                return None
            chunks.append("JSON")
        elif ctipo == 0x004E4942:  # BIN, no maximo 1
            if "BIN" in chunks:
                return None
            bin_bytes = clen
            bin_corpo = corpo
            chunks.append("BIN")
        else:
            chunks.append(f"0x{ctipo:08x}")
        pos += 8 + clen
    if pos != total or not chunks:
        return None
    # v44 autocontido: nenhuma uri externa (dependencia fora do
    # manifesto/hash), buffers cabem no BIN
    for chave in ("buffers", "images"):
        itens = doc.get(chave, [])
        if not isinstance(itens, list):
            return None
        for item in itens:
            if not isinstance(item, dict):
                return None
            uri = item.get("uri")
            if uri is not None and not (
                    isinstance(uri, str)
                    and uri.startswith("data:")):
                return None
    buffers = doc.get("buffers", [])
    for i, buf in enumerate(buffers):
        blen = buf.get("byteLength")
        if not isinstance(blen, int) or isinstance(blen, bool) \
                or blen < 0:
            return None
        if i == 0 and "uri" not in buf:
            if "BIN" not in chunks or blen > bin_bytes:
                return None
        elif "uri" not in buf:
            return None  # so o buffer 0 pode ser o BIN
    # v45: conteudo real (herdado v44) + data-URI conferido (GLB vazio e base64
    # invalido/divergente passavam na v43)
    def _data_uri(uri):
        if not isinstance(uri, str) or not uri.startswith("data:"):
            return None
        cab, sep, corpo64 = uri.partition(",")
        if not sep or not cab.endswith(";base64"):
            return None
        try:
            return base64.b64decode(corpo64, validate=True)
        except (binascii.Error, ValueError):
            return None
    tam_buffers, dados_buffers = [], []
    for buf in buffers:
        if "uri" in buf:
            dec = _data_uri(buf["uri"])
            if dec is None or len(dec) != buf["byteLength"]:
                return None
            tam_buffers.append(len(dec))
            dados_buffers.append(dec)
        else:
            tam_buffers.append(buf["byteLength"])  # BIN, ja <= bin
            dados_buffers.append(bin_corpo[:buf["byteLength"]])
    for img in doc.get("images", []):
        mime = img.get("mimeType")
        if mime is not None and mime not in ("image/png",
                                             "image/jpeg"):
            return None  # v47: formato embutido nao conferivel
        img_dados = None
        if "uri" in img:
            img_dados = _data_uri(img["uri"])
            if img_dados is None:
                return None
        elif "bufferView" in img:
            bvi = img["bufferView"]
            if mime is None or not isinstance(bvi, int) \
                    or isinstance(bvi, bool) \
                    or not 0 <= bvi < len(doc.get("bufferViews")
                                                 or []):
                return None
            bv_img = doc["bufferViews"][bvi]
            if not isinstance(bv_img, dict):
                return None
            # fatia conferida depois (bufferViews validados abaixo
            # seria tarde: valida faixa aqui contra os buffers)
            bi = bv_img.get("buffer")
            bo = bv_img.get("byteOffset", 0)
            bl = bv_img.get("byteLength")
            if not all(isinstance(x, int)
                       and not isinstance(x, bool)
                       for x in (bi, bo, bl)) or bi < 0 \
                    or bi >= len(dados_buffers) or bo < 0 \
                    or bl <= 0 or bo + bl > len(dados_buffers[bi]):
                return None
            img_dados = dados_buffers[bi][bo:bo + bl]
        if img_dados is not None:
            eh_png = img_dados[:8] == PNG_SIG
            eh_jpg = img_dados[:3] == b"\xff\xd8\xff"
            if not (eh_png or eh_jpg) \
                    or (mime == "image/png" and not eh_png) \
                    or (mime == "image/jpeg" and not eh_jpg):
                return None  # v47: magic nao confere com mime
    bviews = doc.get("bufferViews")
    accessors = doc.get("accessors")
    meshes = doc.get("meshes")
    if not (isinstance(bviews, list) and bviews
            and isinstance(accessors, list) and accessors
            and isinstance(meshes, list) and meshes):
        return None
    for bv in bviews:
        if not isinstance(bv, dict):
            return None
        bi, bl = bv.get("buffer"), bv.get("byteLength")
        bo = bv.get("byteOffset", 0)
        stride = bv.get("byteStride")
        if stride is not None and (not isinstance(stride, int)
                or isinstance(stride, bool) or stride < 4
                or stride > 252 or stride % 4):
            return None  # v45: byteStride spec glTF
        if not all(isinstance(x, int) and not isinstance(x, bool)
                   for x in (bi, bl, bo)) or bi < 0 \
                or bi >= len(tam_buffers) or bl <= 0 or bo < 0 \
                or bo + bl > tam_buffers[bi]:
            return None
    comp_bytes = {5120: 1, 5121: 1, 5122: 2, 5123: 2, 5125: 4,
                  5126: 4}
    tipo_n = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4,
              "MAT2": 4, "MAT3": 9, "MAT4": 16}
    for ac in accessors:
        if not isinstance(ac, dict):
            return None
        bvi, ct, cnt, tp = (ac.get("bufferView"),
                            ac.get("componentType"),
                            ac.get("count"), ac.get("type"))
        ao = ac.get("byteOffset", 0)
        if not all(isinstance(x, int) and not isinstance(x, bool)
                   for x in (bvi, ct, cnt, ao)) or bvi < 0 \
                or bvi >= len(bviews) or ct not in comp_bytes \
                or tp not in tipo_n or cnt <= 0 or ao < 0:
            return None
        elem = comp_bytes[ct] * tipo_n[tp]
        stride = bviews[bvi].get("byteStride")
        # v45: extent com stride (tight subestimava e liberava)
        extent = ao + (cnt - 1) * (stride if stride else elem) + elem
        if extent > bviews[bvi]["byteLength"]:
            return None
        # v47: alinhamento do tipo, stride >= elemento,
        # normalized so p/ inteiro, float finito em TODO acessor
        if (bviews[bvi].get("byteOffset", 0) + ao) \
                % comp_bytes[ct]:
            return None
        if stride is not None and stride < elem:
            return None
        if ct == 5126 and ac.get("normalized"):
            return None
    # v46: decodificar POSITION/indices e conferir nos dados
    def _acessor_bytes(ac):
        bv = bviews[ac["bufferView"]]
        dados = dados_buffers[bv["buffer"]]
        base = bv.get("byteOffset", 0) + ac.get("byteOffset", 0)
        elem = comp_bytes[ac["componentType"]] * tipo_n[ac["type"]]
        stride = bv.get("byteStride") or elem
        return [dados[base + i * stride: base + i * stride + elem]
                for i in range(ac["count"])]
    for ac in accessors:
        if ac.get("componentType") == 5126:
            for bruto in _acessor_bytes(ac):
                vals = struct.unpack(
                    "<%df" % tipo_n[ac["type"]], bruto)
                if not all(math.isfinite(v) for v in vals):
                    return None  # v47: NaN/Inf fora do POSITION
    def _position_ok(ac):
        if ac.get("type") != "VEC3" or ac.get("componentType") != 5126 \
                or ac.get("normalized") \
                or not isinstance(ac.get("count"), int) \
                or ac["count"] < 3:
            return False
        mn, mx = ac.get("min"), ac.get("max")
        if not (isinstance(mn, list) and len(mn) == 3
                and isinstance(mx, list) and len(mx) == 3
                and all(isinstance(v, (int, float))
                        and not isinstance(v, bool)
                        and math.isfinite(v) for v in mn + mx)
                and all(a <= b for a, b in zip(mn, mx))):
            return False
        if all(a == b for a, b in zip(mn, mx)):
            return False  # degenerado: volume zero nos 3 eixos
        reais_min, reais_max = [math.inf] * 3, [-math.inf] * 3
        for bruto in _acessor_bytes(ac):
            vals = struct.unpack("<3f", bruto)
            if not all(math.isfinite(v) for v in vals):
                return False  # NaN/Inf nos dados
            for k in range(3):
                reais_min[k] = min(reais_min[k], vals[k])
                reais_max[k] = max(reais_max[k], vals[k])
        tol = lambda a, b: abs(a - b) <= 1e-6 * max(1.0, abs(a), abs(b))
        return all(tol(a, b) for a, b in zip(mn, reais_min)) \
            and all(tol(a, b) for a, b in zip(mx, reais_max))
    def _indices_ok(prim, pos_count):
        if "indices" not in prim:
            return pos_count % 3 == 0
        ii = prim["indices"]
        if not isinstance(ii, int) or isinstance(ii, bool) \
                or not 0 <= ii < len(accessors):
            return False
        ac = accessors[ii]
        if "sparse" in ac or bviews[ac["bufferView"]].get(
                "byteStride") is not None:
            return None  # v47: sparse/stride em indices
        fmt = {5121: "B", 5123: "H", 5125: "I"}.get(
            ac.get("componentType"))
        if fmt is None or ac.get("type") != "SCALAR" \
                or ac["count"] < 3 or ac["count"] % 3:
            return False
        return all(struct.unpack("<" + fmt, bruto)[0] < pos_count
                   for bruto in _acessor_bytes(ac))
    for mesh in meshes:
        if not isinstance(mesh, dict) \
                or not isinstance(mesh.get("primitives"), list) \
                or not mesh["primitives"]:
            return None
        for prim in mesh["primitives"]:
            if not isinstance(prim, dict) \
                    or not isinstance(prim.get("attributes"), dict):
                return None
    # v46: cena -> hierarquia de nodes (children) -> mesh; primitiva
    # TRIANGLES (mode 4/ausente) com POSITION/indices validos; node
    # com scale zero nao renderiza
    scenes, nodes, scene_i = (doc.get("scenes"), doc.get("nodes"),
                              doc.get("scene", 0))
    if not (isinstance(scenes, list) and scenes
            and isinstance(nodes, list) and nodes
            and isinstance(scene_i, int)
            and not isinstance(scene_i, bool)
            and 0 <= scene_i < len(scenes)
            and isinstance(scenes[scene_i], dict)
            and isinstance(scenes[scene_i].get("nodes"), list)
            and scenes[scene_i]["nodes"]):
        return None
    meshes_ref, pilha, vistos_nodes = set(), list(
        scenes[scene_i]["nodes"]), set()
    while pilha:
        ni = pilha.pop()
        if not isinstance(ni, int) or isinstance(ni, bool) \
                or not 0 <= ni < len(nodes) \
                or not isinstance(nodes[ni], dict):
            return None
        if ni in vistos_nodes:
            return None  # v47: node repetido/ciclo nao e arvore
        vistos_nodes.add(ni)
        node = nodes[ni]
        def _vec(v, n):
            return isinstance(v, list) and len(v) == n and all(
                isinstance(x, (int, float))
                and not isinstance(x, bool) and math.isfinite(x)
                for x in v)
        if "matrix" in node:
            if any(k in node for k in ("translation", "rotation",
                                       "scale")):
                return None  # v47: matrix+TRS coexistentes
            m = node["matrix"]
            if not _vec(m, 16):
                return None
            col = [(m[0], m[1], m[2]), (m[4], m[5], m[6]),
                   (m[8], m[9], m[10])]
            normas = [math.sqrt(sum(c * c for c in v)) for v in col]
            det = (col[0][0] * (col[1][1] * col[2][2]
                                - col[1][2] * col[2][1])
                   - col[0][1] * (col[1][0] * col[2][2]
                                  - col[1][2] * col[2][0])
                   + col[0][2] * (col[1][0] * col[2][1]
                                  - col[1][1] * col[2][0]))
            if not all(normas) or abs(det) / (normas[0] * normas[1]
                                              * normas[2]) < 1e-9:
                return None  # v47: matrix singular (nao renderiza)
        if "rotation" in node:
            q = node["rotation"]
            if not _vec(q, 4) or abs(
                    math.sqrt(sum(c * c for c in q)) - 1) > 1e-3:
                return None  # v47: quat zero/nao-unitario
        if "translation" in node and not _vec(
                node["translation"], 3):
            return None
        if "weights" in node and not (
                isinstance(node["weights"], list)
                and node["weights"]
                and all(isinstance(x, (int, float))
                        and not isinstance(x, bool)
                        and math.isfinite(x)
                        for x in node["weights"])):
            return None
        for chave, lista in (("skin", doc.get("skins")),
                             ("camera", doc.get("cameras"))):
            if chave in node and not (
                    isinstance(node[chave], int)
                    and not isinstance(node[chave], bool)
                    and isinstance(lista, list)
                    and 0 <= node[chave] < len(lista)):
                return None  # v47: indice fora do intervalo
        escala = node.get("scale")
        if escala is not None and not (
                isinstance(escala, list) and len(escala) == 3
                and all(isinstance(v, (int, float))
                        and not isinstance(v, bool)
                        and math.isfinite(v) and v != 0
                        for v in escala)):
            return None
        filhos = node.get("children", [])
        if not isinstance(filhos, list):
            return None
        pilha += filhos
        mi = node.get("mesh")
        if mi is not None:
            if not isinstance(mi, int) or isinstance(mi, bool) \
                    or not 0 <= mi < len(meshes):
                return None
            meshes_ref.add(mi)
    if not meshes_ref:
        return None
    materiais = doc.get("materials")
    for mi in meshes_ref:
        for prim in meshes[mi]["primitives"]:
            if prim.get("mode", 4) != 4:
                return None  # POINTS/LINES nao e superficie
            if "material" in prim and not (
                    isinstance(prim["material"], int)
                    and not isinstance(prim["material"], bool)
                    and isinstance(materiais, list)
                    and 0 <= prim["material"] < len(materiais)):
                return None  # v47: material fora do intervalo
            for _nome_atr, ai in prim["attributes"].items():
                if not isinstance(ai, int) or isinstance(ai, bool) \
                        or not 0 <= ai < len(accessors) \
                        or "sparse" in accessors[ai]:
                    return None  # v47: atributo fora/sparse
            for alvo_morph in prim.get("targets", []):
                if not isinstance(alvo_morph, dict):
                    return None
                for _nome_atr, ai in alvo_morph.items():
                    if not isinstance(ai, int) \
                            or isinstance(ai, bool) \
                            or not 0 <= ai < len(accessors) \
                            or "sparse" in accessors[ai]:
                        return None
            pos_i = prim["attributes"].get("POSITION")
            if not isinstance(pos_i, int) \
                    or isinstance(pos_i, bool) \
                    or not 0 <= pos_i < len(accessors) \
                    or not _position_ok(accessors[pos_i]) \
                    or not _indices_ok(prim,
                                       accessors[pos_i]["count"]):
                return None
            # v47: area total zero (indices repetidos/colineares)
            verts = [struct.unpack("<3f", b) for b in
                     _acessor_bytes(accessors[pos_i])]
            if "indices" in prim:
                ac_i = accessors[prim["indices"]]
                fmt_i = {5121: "B", 5123: "H",
                         5125: "I"}[ac_i["componentType"]]
                ordem = [struct.unpack("<" + fmt_i, b)[0]
                         for b in _acessor_bytes(ac_i)]
            else:
                ordem = list(range(len(verts)))
            area2 = 0.0
            for k in range(0, len(ordem), 3):
                a, b, c = (verts[ordem[k]], verts[ordem[k + 1]],
                           verts[ordem[k + 2]])
                u = [b[i] - a[i] for i in range(3)]
                v = [c[i] - a[i] for i in range(3)]
                cruz = (u[1] * v[2] - u[2] * v[1],
                        u[2] * v[0] - u[0] * v[2],
                        u[0] * v[1] - u[1] * v[0])
                area2 += math.sqrt(sum(x * x for x in cruz))
            if area2 == 0.0:
                return None  # superficie degenerada
    for tex in doc.get("textures", []) or []:
        if not isinstance(tex, dict):
            return None
        for chave, lista in (("source", doc.get("images")),
                             ("sampler", doc.get("samplers"))):
            if chave in tex and not (
                    isinstance(tex[chave], int)
                    and not isinstance(tex[chave], bool)
                    and isinstance(lista, list)
                    and 0 <= tex[chave] < len(lista)):
                return None
    for pele in doc.get("skins", []) or []:
        if not isinstance(pele, dict) \
                or not isinstance(pele.get("joints"), list) \
                or not pele["joints"] or any(
                    not isinstance(j, int) or isinstance(j, bool)
                    or not 0 <= j < len(nodes)
                    for j in pele["joints"]):
            return None
    return {"bytes": total, "versao": versao, "chunks": chunks,
            "asset_version": asset_version, "bin_bytes": bin_bytes,
            "meshes": len(meshes), "accessors": len(accessors)}

def _canonico_rel(rel):
    return bool(rel) and "\\" not in rel \
        and not posixpath.isabs(rel) \
        and posixpath.normpath(rel) == rel \
        and all(parte not in ("", ".", "..")
                for parte in rel.split("/"))

def _entradas_manifesto(nome, dados_man, dir_nome):
    """(entradas [(rel, sha256, bytes|None)], erros, formato).
    txt sha256sum OU MANIFESTO.json estrito (decisao v44)."""
    if nome.endswith(".json"):
        doc = _json_estrito(dados_man)
        if not isinstance(doc, dict):
            return [], ["MANIFESTO.json nao e objeto JSON estrito "
                        "(chave duplicada invalida)"], "json"
        erros = []
        for chave in ("frente", "scratch"):
            if chave in doc:
                v = doc[chave]
                if not isinstance(v, str) or not (
                        v == dir_nome or v.endswith("/" + dir_nome)):
                    erros.append(f"MANIFESTO.json {chave} divergente "
                                 f"do diretorio: {v!r}")
        arqs = doc.get("arquivos")
        brutas = []
        if isinstance(arqs, list):
            for e in arqs:
                if not isinstance(e, dict) \
                        or set(e) != {"path", "sha256", "bytes"}:
                    erros.append("entrada MANIFESTO.json lista sem "
                                 "exatamente path/sha256/bytes")
                    continue
                brutas.append((e["path"], e["sha256"], e["bytes"]))
        elif isinstance(arqs, dict):
            for rel, e in arqs.items():
                if not isinstance(e, dict) \
                        or set(e) != {"sha256", "bytes"}:
                    erros.append("entrada MANIFESTO.json dict sem "
                                 "exatamente sha256/bytes")
                    continue
                brutas.append((rel, e["sha256"], e["bytes"]))
        else:
            erros.append("MANIFESTO.json sem arquivos lista/dict")
        if "total_arquivos" in doc and (
                not isinstance(doc["total_arquivos"], int)
                or isinstance(doc["total_arquivos"], bool)
                or doc["total_arquivos"] != len(brutas)):
            erros.append("MANIFESTO.json total_arquivos divergente")
        entradas, vistos = [], set()
        for rel, h, b in brutas:
            if not isinstance(rel, str) or not rel:
                erros.append("path nao-string no MANIFESTO.json")
                continue
            if rel in vistos:
                erros.append(f"path duplicado no manifesto: {rel}")
                continue
            vistos.add(rel)
            if not isinstance(h, str) \
                    or not re.fullmatch(r"[0-9a-f]{64}", h):
                erros.append(f"sha256 nao-hex64-minusculo: {rel}")
                continue
            if not isinstance(b, int) or isinstance(b, bool) or b < 0:
                erros.append(f"bytes nao-inteiro>=0: {rel}")
                continue
            entradas.append((rel, h, b))
        if not entradas and not erros:
            erros.append("manifesto vazio")
        return entradas, erros, "json"
    linhas = [l for l in dados_man.decode(errors="replace")
              .splitlines() if l.strip()]
    entradas, erros, vistos = [], [], set()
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
        entradas.append((rel, m.group(1), None))
    return entradas, erros, "txt"

def _sha_stream(alvo):
    """sha256 de arquivo regular (segue symlink como o kit nos
    inputs; outputs sao conferidos tambem pelo manifesto)."""
    try:
        fd = os.open(alvo, os.O_RDONLY)
    except OSError:
        return None
    try:
        if not stat.S_ISREG(os.fstat(fd).st_mode):
            return None
        h = hashlib.sha256()
        while True:
            bloco = os.read(fd, 1048576)
            if not bloco:
                break
            h.update(bloco)
        return h.hexdigest()
    except OSError:
        return None
    finally:
        os.close(fd)

def _amarra_checkpoint(p, ck, motivos):
    """v46: checkpoint conferido contra o front.json como o kit
    (_done_ok/_verify). spec_hash/steps/params/key/inputs/outputs
    inventados liberavam na v45."""
    dados_spec, erro_spec = ler_regular(p / "front.json",
                                        teto=TETO_TEXTO)
    if erro_spec:
        motivos.append(f"front.json {erro_spec} "
                       "(checkpoint sem spec p/ amarrar)")
        return
    spec = _json_estrito(dados_spec)
    if not isinstance(spec, dict) \
            or spec.get("front_id") != p.name \
            or not isinstance(spec.get("steps"), list) \
            or not spec["steps"]:
        motivos.append("front.json invalido/front_id != diretorio")
        return
    if ck.get("spec_hash") != sha_bytes(canonico(spec).encode()):
        motivos.append("checkpoint spec_hash != sha256(canon"
                       "(front.json))")
    if ck.get("params", {}) != spec.get("params", {}):
        motivos.append("checkpoint params != front.json params")
    nomes = []
    for etapa in spec["steps"]:
        if not isinstance(etapa, dict) \
                or not isinstance(etapa.get("name"), str) \
                or not isinstance(etapa.get("fn"), str) \
                or not isinstance(etapa.get("inputs", []), list) \
                or not isinstance(etapa.get("outputs", []), list) \
                or not all(isinstance(x, str) for x in
                           etapa.get("inputs", [])
                           + etapa.get("outputs", [])):
            motivos.append("front.json steps invalido")
            return
        nomes.append(etapa["name"])
    if ck.get("steps_declared") != nomes:
        motivos.append("checkpoint steps_declared != front.json "
                       "steps")
    completed = ck.get("completed")
    if not isinstance(completed, dict):
        return
    params = spec.get("params", {})
    for etapa in spec["steps"]:
        reg = completed.get(etapa["name"])
        if not isinstance(reg, dict):
            continue  # completed != steps ja nomeado
        for rotulo in ("inputs", "outputs"):
            declarados = etapa.get(rotulo, [])
            registrados = reg.get(rotulo)
            if not isinstance(registrados, dict) \
                    or set(registrados) != set(declarados):
                motivos.append(
                    f"checkpoint {etapa['name']} {rotulo} != "
                    "declarados no front.json")
                continue
            for rel in declarados:
                alvo = Path(rel) if os.path.isabs(rel) else p / rel
                if registrados.get(rel) != _sha_stream(alvo):
                    motivos.append(
                        f"checkpoint {etapa['name']} {rotulo} "
                        f"hash nao confere com arquivo: {rel}")
        ih = {}
        for rel in etapa.get("inputs", []):
            alvo = Path(rel) if os.path.isabs(rel) else p / rel
            ih[rel] = _sha_stream(alvo)
        chave = sha_bytes(canonico({
            "name": etapa["name"], "fn": etapa["fn"],
            "v": etapa.get("version", 1),
            "params": {**params, **etapa.get("params", {})},
            "inputs": ih}).encode())
        if reg.get("key") != chave:
            motivos.append(f"checkpoint {etapa['name']} key != "
                           "step_key recomputada")

def frente_estado(p, versao, glb_exigido=False):
    motivos = []
    if p.is_symlink():
        return {"existe": True, "fechou_hash_folha_glb": False,
                "motivos": ["diretorio da frente e symlink"]}
    if not p.is_dir():
        return {"existe": False, "fechou_hash_folha_glb": False,
                "motivos": ["diretorio ausente"]}
    dir_versionado = bool(re.search(r"-v\d+-", p.name))
    # candidatos: RELATORIO*<versao>*.md + RELATORIO.md exato (v44,
    # so em diretorio ja versionado); TODO candidato fecha no manifesto
    rels = sorted(x.name for x in p.glob("RELATORIO*.md")
                  if versao in x.name.lower()
                  or (x.name == "RELATORIO.md" and dir_versionado))
    rel_detalhe = []
    for r in rels:
        dados, erro = ler_regular(p / r, teto=TETO_TEXTO)
        if erro:
            motivos.append(f"RELATORIO {erro}: {r}")
            rel_detalhe.append({"nome": r, "sha256": None, "bytes": None,
                                "erro": erro})
        else:
            rel_detalhe.append({"nome": r, "sha256": sha_bytes(dados),
                                "bytes": len(dados), "erro": None})
    rel_ok = [d["nome"] for d in rel_detalhe
              if d["bytes"] is not None and d["bytes"] >= 200]
    _vistos_rel = {}
    for d in rel_detalhe:
        if d["sha256"] and d["sha256"] in _vistos_rel:
            motivos.append(
                "RELATORIO duplicado intra-frente: "
                f"{_vistos_rel[d['sha256']]} e {d['nome']}")
        if d["sha256"]:
            _vistos_rel[d["sha256"]] = d["nome"]
    def _mtime_futuro(alvo, rotulo):
        try:
            if alvo.stat().st_mtime > time.time() + 300:
                motivos.append(f"mtime futuro (>agora+300): {rotulo}")
        except OSError:
            pass
    for r in rels:
        _mtime_futuro(p / r, r)
    _mtime_futuro(p / "DONE", "DONE")
    _mtime_futuro(p / "checkpoint.json", "checkpoint.json")
    _mtime_futuro(p / "front.json", "front.json")
    if not rels:
        motivos.append("sem RELATORIO da versao")
    elif not rel_ok and not any("RELATORIO" in m for m in motivos):
        motivos.append("RELATORIO da versao vazio/curto (<200B)")
    elif len(rel_ok) != len(rels):
        motivos.append("RELATORIO candidato vazio/curto (<200B)")
    done_dados, done_erro = ler_regular(p / "DONE", teto=TETO_TEXTO)
    ck_dados, ck_erro = ler_regular(p / "checkpoint.json",
                                    teto=TETO_TEXTO)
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
        ck = _json_estrito(ck_dados)
        if not isinstance(ck, dict):
            motivos.append("checkpoint.json nao e objeto JSON estrito "
                           "(chave duplicada invalida)")
        else:
            ck_det["status"] = ck.get("status")
            ck_det["front_id"] = ck.get("front_id")
            if ck.get("status") != "done":
                motivos.append(
                    f"checkpoint status != done: {ck.get('status')!r}")
            if ck.get("front_id") != p.name:
                motivos.append(
                    f"checkpoint front_id != diretorio: "
                    f"{ck.get('front_id')!r} != {p.name!r}")
            # checkpoint REAL do kit (v44), nao minimo forjado
            if ck.get("schema") != "ckpt-frentes/1":
                motivos.append("checkpoint schema != ckpt-frentes/1")
            steps = ck.get("steps_declared")
            completed = ck.get("completed")
            if not isinstance(steps, list) or not steps \
                    or not all(isinstance(x, str) and x for x in steps) \
                    or len(set(steps)) != len(steps):
                motivos.append("checkpoint steps_declared invalido")
            elif not isinstance(completed, dict) \
                    or set(completed) != set(steps):
                motivos.append("checkpoint completed != steps_declared")
            if ck.get("current_step") is not None \
                    or ck.get("next_step") is not None:
                motivos.append("checkpoint current/next_step != None "
                               "com status done")
            if not isinstance(ck.get("seq"), int) \
                    or isinstance(ck.get("seq"), bool) \
                    or ck.get("seq", 0) <= 0:
                motivos.append("checkpoint seq invalido")
            if not isinstance(ck.get("spec_hash"), str) \
                    or not re.fullmatch(r"[0-9a-f]{64}",
                                        ck.get("spec_hash", "")):
                motivos.append("checkpoint spec_hash invalido")
            if not isinstance(ck.get("updated_at"), (int, float)) \
                    or isinstance(ck.get("updated_at"), bool) \
                    or not math.isfinite(ck["updated_at"]) \
                    or ck["updated_at"] <= 0:
                motivos.append("checkpoint updated_at invalido")
            # v44: completed valores reais do kit (null passava)
            if isinstance(completed, dict):
                for etapa, reg in completed.items():
                    def _mapa_hash(m):
                        return isinstance(m, dict) and all(
                            isinstance(k, str) and isinstance(v, str)
                            and re.fullmatch(r"[0-9a-f]{64}", v)
                            for k, v in m.items())
                    if not isinstance(reg, dict) \
                            or not isinstance(reg.get("key"), str) \
                            or not re.fullmatch(r"[0-9a-f]{64}",
                                                reg.get("key", "")) \
                            or not _mapa_hash(reg.get("inputs")) \
                            or not _mapa_hash(reg.get("outputs")) \
                            or not isinstance(reg.get("finished_at"),
                                              (int, float)) \
                            or isinstance(reg.get("finished_at"), bool) \
                            or not math.isfinite(reg["finished_at"]) \
                            or not isinstance(reg.get("duration_s"),
                                              (int, float)) \
                            or isinstance(reg.get("duration_s"), bool) \
                            or not math.isfinite(reg["duration_s"]) \
                            or reg["duration_s"] < 0 \
                            or not reg.get("outputs") \
                            or not 0 < reg["finished_at"] \
                            or (isinstance(ck.get("updated_at"),
                                           (int, float))
                                and reg["finished_at"]
                                > ck["updated_at"] + 300):
                        motivos.append(
                            "checkpoint completed invalido: "
                            f"{etapa}")
        if isinstance(ck, dict):
            _amarra_checkpoint(p, ck, motivos)
        agora = time.time()
        if isinstance(ck, dict) \
                and isinstance(ck.get("updated_at"), (int, float)) \
                and ck["updated_at"] > agora + 300:
            motivos.append("checkpoint updated_at futuro "
                           "(>agora+300)")
        if isinstance(ck, dict) and isinstance(
                ck.get("completed"), dict) and any(
                isinstance(r, dict)
                and isinstance(r.get("finished_at"), (int, float))
                and r["finished_at"] > agora + 300
                for r in ck["completed"].values()):
            motivos.append("checkpoint finished_at futuro "
                           "(>agora+300)")
    ck_ok = None
    if ck_dados is not None and done_dados:
        # token isolado de verdade (v44): fronteira nao-alfanumerica
        # v46: DONE exato do kit (strip == sha do checkpoint);
        # token isolado com lixo extra liberava na v45
        ck_ok = done_dados.decode(errors="replace").strip() \
            == ck_det["sha256"]
        if not ck_ok:
            motivos.append("DONE nao e exatamente o sha256 do "
                           "checkpoint.json (token isolado com "
                           "lixo extra nao vale)")
    mans = sorted(x.name for x in p.iterdir()
                  if x.name.startswith("MANIFESTO")
                  and (x.is_file() or x.is_symlink()))
    man_detalhe, folhas_fechadas, glbs_fechados = [], [], []
    glb_linhas = 0
    conjuntos = []
    if not mans:
        motivos.append("sem MANIFESTO")
    for mn in mans:
        _mtime_futuro(p / mn, mn)
        dados_man, erro_man = ler_regular(p / mn, teto=TETO_TEXTO)
        if erro_man:
            motivos.append(f"{mn} {erro_man}")
            man_detalhe.append({"nome": mn, "sha256": None, "linhas": 0,
                                "erros": [erro_man], "formato": None,
                                "inclui_relatorio": False})
            continue
        entradas, erros, formato = _entradas_manifesto(
            mn, dados_man, p.name)
        conjuntos.append({rel: (h, b) for rel, h, b in entradas})
        inclui_rel = bool(rel_ok) and all(
            r in conjuntos[-1] for r in rel_ok)
        for rel, h_esp, b_esp in entradas:
            if rel == mn:
                erros.append("manifesto lista a si mesmo")
                continue
            if rel.lower().endswith(".glb"):
                glb_linhas += 1
            if not _canonico_rel(rel):
                erros.append(f"path nao-canonico no manifesto: {rel}")
                continue
            if _componente_symlink(p, rel):
                erros.append(f"componente symlink no path: {rel}")
                continue
            alvo = p / rel
            teto = GLB_MAX if rel.lower().endswith(".glb") else \
                PNG_TETOS["arquivo_max"] \
                if rel.lower().endswith(".png") else None
            dados, erro = ler_regular(alvo, teto=teto)
            if erro:
                erros.append(f"arquivo do manifesto {erro}: {rel}")
            elif not dentro(alvo, p):
                erros.append(f"symlink/escape para fora: {rel}")
            elif sha_bytes(dados) != h_esp:
                erros.append(f"hash nao confere: {rel}")
            elif b_esp is not None and len(dados) != b_esp:
                erros.append(f"bytes nao confere: {rel} "
                             f"{len(dados)} != {b_esp}")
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
                        f"alfa255={info['alfa255_frac']} "
                        f"trns={info['trns']}): {rel}")
                elif not info["folha_tamanho_ok"]:
                    erros.append(
                        f"folha abaixo do tamanho minimo "
                        f"{FOLHA_MIN['largura']}x{FOLHA_MIN['altura']}: "
                        f"{info['largura']}x{info['altura']} {rel}")
                else:
                    folhas_fechadas.append(
                        {"path": rel, "sha256": h_esp, **info})
            elif rel.lower().endswith(".gltf"):
                erros.append(f".gltf no manifesto nao e GLB "
                             f"autocontido conferivel: {rel}")
            elif rel.lower().endswith(
                    (".jpg", ".jpeg", ".webp", ".bmp", ".gif",
                     ".tif", ".tiff", ".avif", ".exr", ".hdr",
                     ".obj", ".fbx", ".blend", ".dae", ".stl",
                     ".ply", ".usdz", ".usd", ".3ds")) and (
                    rel.split("/")[0].lower() in
                    {"out", "sheets", "folhas", "entrega",
                     "delivery", "output", "outputs", "sheet",
                     "folha", "print", "prints", "screenshot",
                     "screenshots", "captura", "capturas"}
                    or "folha" in Path(rel).name.lower()):
                erros.append(
                    f"entrega nao-PNG/GLB listada no manifesto "
                    f"em diretorio de entrega: {rel}")
            elif rel.lower().endswith(".png") and not (
                    "folha" in Path(rel).name.lower()
                    or rel.startswith("sheets/")):
                if png_info_bytes(dados) is None:
                    erros.append(f"PNG do manifesto nao e PNG "
                                 f"completa decodificavel: {rel}")
            elif rel.lower().endswith(".glb"):
                info = glb_info_bytes(dados)  # mesmos bytes do hash
                if info is None:
                    erros.append(
                        f"GLB invalido/autocontido (magic/versao/"
                        f"length/chunks/JSON asset.version/uri "
                        f"externa/buffers): {rel}")
                else:
                    glbs_fechados.append(
                        {"path": rel, "sha256": h_esp, **info})
        if entradas and not inclui_rel:
            erros.append("manifesto nao inclui todo RELATORIO "
                         "candidato fechado")
        man_detalhe.append({"nome": mn, "sha256": sha_bytes(dados_man),
                            "linhas": len(entradas), "erros": erros,
                            "formato": formato,
                            "inclui_relatorio": inclui_rel})
        motivos += [f"{mn}: {e}" for e in erros]
    def _conj_igual(a, b):
        return set(a) == set(b) and all(
            a[r][0] == b[r][0]
            and (a[r][1] is None or b[r][1] is None
                 or a[r][1] == b[r][1]) for r in a)
    if len(conjuntos) > 1 and any(not _conj_igual(c, conjuntos[0])
                                   for c in conjuntos[1:]):
        motivos.append("manifestos divergentes entre si "
                       "(conjuntos path/sha256/bytes distintos)")
    # glb_linhas conta por manifesto; com conjuntos identicos, normaliza
    if conjuntos:
        glb_linhas = sum(1 for rel in conjuntos[0]
                         if rel.lower().endswith(".glb"))
    # duplicata intra-frente folha/GLB (mesmo hash, paths distintos)
    for rotulo, itens in (("folha", folhas_fechadas),
                          ("GLB", glbs_fechados)):
        vistos_h = {}
        for item in itens:
            if item["sha256"] in vistos_h \
                    and vistos_h[item["sha256"]] != item["path"]:
                motivos.append(
                    f"{rotulo} duplicada intra-frente: "
                    f"{vistos_h[item['sha256']]} e {item['path']} "
                    f"sha256 {item['sha256']}")
            vistos_h[item["sha256"]] = item["path"]
    vistos_px = {}
    for f in folhas_fechadas:
        px = f.get("pixels_sha256")
        if px and px in vistos_px and vistos_px[px] != f["path"]:
            motivos.append(
                f"folha duplicada intra-frente por pixels "
                f"(re-codificada): {vistos_px[px]} e {f['path']} "
                f"pixels_sha256 {px}")
        if px:
            vistos_px[px] = f["path"]
    vistos_norm = {}
    for f in folhas_fechadas:
        px = f.get("pixels_norm_sha256")
        if px and px in vistos_norm \
                and vistos_norm[px] != f["path"]:
            motivos.append(
                f"folha duplicada intra-frente por pixels "
                f"normalizados RGBA (formato/interlace): "
                f"{vistos_norm[px]} e {f['path']} "
                f"pixels_norm_sha256 {px}")
        if px:
            vistos_norm[px] = f["path"]
    for item in folhas_fechadas + glbs_fechados:
        _mtime_futuro(p / item["path"], item["path"])
    # dedup folhas/glbs identicos vindos de manifestos identicos
    folhas_fechadas = list({f["path"]: f
                            for f in folhas_fechadas}.values())
    glbs_fechados = list({g["path"]: g
                          for g in glbs_fechados}.values())
    if glb_exigido and glb_linhas != 1:
        motivos.append(f"GLB unico exigido no manifesto: "
                       f"{glb_linhas} linha(s) .glb")
    elif not glb_exigido and glb_linhas > 1:
        motivos.append(f"GLB ambiguo no manifesto: "
                       f"{glb_linhas} linhas .glb (maximo 1)")
    # v46: entrega extra fora do manifesto: dirs de entrega
    # (out/sheets + caixa/nomes variantes) RECURSIVO qualquer
    # .glb/.gltf/.png/.jpg/.jpeg/.webp; raiz nivel superior
    # .glb/.gltf qualquer e .png folha* (PNG/JPG de referencia na
    # raiz e legitimo). proj/renders/scripts/testes fora:
    # trabalho/fixtures (falso positivo permanente, limite).
    listados = set()
    for c in conjuntos:
        listados |= set(c)
    for x in sorted(p.iterdir()):
        if not (x.is_file() or x.is_symlink()):
            continue
        nome_l = x.name.lower()
        eh_modelo = nome_l.endswith((".glb", ".gltf"))
        eh_folha = nome_l.endswith(".png") and "folha" in nome_l
        if (eh_modelo or eh_folha) and x.name not in listados:
            motivos.append(
                f"{'GLB' if eh_modelo else 'folha'} extra fora do "
                f"manifesto: {x.name}")
    entrega_dirs = {"out", "sheets", "folhas", "entrega",
                    "delivery", "output", "outputs", "sheet",
                    "folha", "print", "prints", "screenshot",
                    "screenshots", "captura", "capturas"}
    for d in sorted(p.iterdir()):
        if d.name.lower() not in entrega_dirs:
            continue
        if d.is_symlink():
            motivos.append(f"diretorio de entrega symlink: {d.name}")
            continue
        if not d.is_dir():
            continue
        for x in sorted(d.rglob("*")):
            if x.is_symlink() and x.is_dir():
                motivos.append(
                    "subdiretorio de entrega symlink: "
                    + x.relative_to(p).as_posix())
                continue
            if not (x.is_file() or x.is_symlink()):
                continue
            rel_x = x.relative_to(p).as_posix()
            nome_l = x.name.lower()
            eh_modelo = nome_l.endswith(
                (".glb", ".gltf", ".obj", ".fbx", ".blend",
                 ".dae", ".stl", ".ply", ".usdz", ".usd", ".3ds"))
            eh_imagem = nome_l.endswith(
                (".png", ".jpg", ".jpeg", ".webp", ".bmp",
                 ".gif", ".tif", ".tiff", ".avif", ".exr",
                 ".hdr"))
            if (eh_modelo or eh_imagem) and rel_x not in listados:
                motivos.append(
                    f"{'GLB' if eh_modelo else 'folha'} extra fora "
                    f"do manifesto: {rel_x}")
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
    # digest vincula o codigo da guarda (v44)
    guarda_dados, guarda_erro = ler_regular(Path(__file__))
    proprio["scripts/guarda_snapshot_v49.py"] = \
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
    por_px = {}
    for nome, estado in trio.items():
        for item in estado.get("folhas_fechadas", []):
            if item.get("pixels_sha256"):
                por_px.setdefault(item["pixels_sha256"],
                                  []).append(nome)
    for h, nomes in sorted(por_px.items()):
        if len(set(nomes)) > 1:
            motivos.append(
                f"folha identica entre frentes por pixels "
                f"(re-codificada) {sorted(set(nomes))}: "
                f"pixels_sha256 {h}")
    por_norm = {}
    for nome, estado in trio.items():
        for item in estado.get("folhas_fechadas", []):
            if item.get("pixels_norm_sha256"):
                por_norm.setdefault(
                    item["pixels_norm_sha256"], []).append(nome)
    for h, nomes in sorted(por_norm.items()):
        if len(set(nomes)) > 1:
            motivos.append(
                f"folha identica entre frentes por pixels "
                f"normalizados RGBA (formato/interlace) "
                f"{sorted(set(nomes))}: pixels_norm_sha256 {h}")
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

FAMILIAS = [("bracos", "titjob-bracos", 7),
            ("maos", "maos", 16),
            ("unificado", "corpo-unificado", 11),
            ("barriga", "barriga-umbigo", 25),
            ("squeeze", "titjob-squeeze", 49)]

def _versoes_mais_novas(scr):
    novas = []
    try:
        nomes = [x.name for x in Path(scr).iterdir()]
    except OSError:
        return ["scratch ilegivel p/ varrer versoes mais novas"]
    for familia, prefixo, versao in FAMILIAS:
        for nome in nomes:
            # v49: sufixo livre, sem data ou caixa alta tambem e
            # versao mais nova (v48 so via o padrao exato com data)
            m = re.fullmatch(
                re.escape(prefixo)
                + r"-v(\d+)(?:-(\d{4}-\d{2}-\d{2}))?(?:-.*)?",
                nome, re.IGNORECASE)
            if m and (int(m.group(1)), m.group(2) or "2026-12-14") > \
                    (versao, "2026-12-14"):
                novas.append(
                    f"versao mais nova nao avaliada: {nome} "
                    f"(snapshot hardcoded {familia} v{versao}); "
                    "exige snapshot novo/frente nova")
    return sorted(novas)

# --- Vistas legiveis (correcao Lucas 2026-12-14 17:22-17:26) ---
# Limiares PROPOSTOS pendentes de adocao (nao dose/Q18/tdose/h/peso)
VISTA_MIN = {"largura_px": 640, "altura_px": 480}
VISTA_MAX = {"largura_px": 7680, "altura_px": 4320}
ASPECTO_FAIXA = (0.4, 2.5)
MARGEM_FAIXA = (0.05, 0.35)  # afastado sem parte minuscula
DISTANCIA_FAIXA_M = (0.3, 5.0)
ZOOMS_OK = (None, "x=0", "x=+h/2", "x=-h/2")
CAMPOS_VISTA = {"parte", "camera", "zoom", "sem_roupa",
                "hide_normativo", "casaco_oculto",
                "hide_excecao_lucas", "excecao_lucas_rotulo",
                "distancia_m", "margem_min_frac",
                "parte_inteira_visivel", "parte_cortada",
                "largura_px", "altura_px", "referencia",
                "conta_como_evidencia", "arquivo", "folha_sha256",
                "painel"}
ROTULO_EXCECAO = ("excecao Lucas 2026-12-14 17:25 casaco oculto "
                  "p/ vista legivel sem roupa (nunca normativo)")
def _vista_template(parte, camera):
    return {"parte": parte, "camera": camera, "zoom": None,
            "sem_roupa": True,
            "hide_normativo": ["dress_001*", "panties_001*"],
            "casaco_oculto": True,
            "hide_excecao_lucas": ["body_010*"],
            "excecao_lucas_rotulo": ROTULO_EXCECAO,
            "distancia_m": None,  # preencher no render real
            "margem_min_frac": None,
            "parte_inteira_visivel": True, "parte_cortada": False,
            "largura_px": None, "altura_px": None,
            "arquivo": None, "folha_sha256": None,
            "painel": f"{parte}_{camera}",
            "referencia": {"tipo": "v30_lado_a_lado",
                           "mesma_pose": True, "lado_a_lado": True,
                           "pose_id": None,
                           "referencia_sha256": None},
            "conta_como_evidencia": True}
VISTAS_LEGIVEIS_TEMPLATE = {"vistas": [
    _vista_template(p, c) for p in ("peito", "titjob")
    for c in ("frontal", "perfil")],
    "nota": "template do contrato: distancia/margem/resolucao/"
            "arquivo/folha_sha256/pose_id/referencia_sha256 reais "
            "preenchidos no render; template com None NAO passa "
            "em validar_vistas_legiveis"}
def _hex64(v):
    return isinstance(v, str) and re.fullmatch(r"[0-9a-f]{64}", v)
def validar_vistas_legiveis(desc):
    """Motivos [] = folha legivel Lucas 17:22-17:26. Descritor
    declarado conferido; nao prova pixels (julgamento continua).
    Vista conta_como_evidencia=false e diagnostico: nao conta e
    nao bloqueia (render que nao mostra a parte nao conta)."""
    motivos = []
    if not isinstance(desc, dict) or not isinstance(
            desc.get("vistas"), list) or not desc["vistas"]:
        return ["vistas legiveis: descritor sem lista de vistas"]
    extras_desc = set(desc) - {"vistas", "nota"}
    if extras_desc:
        motivos.append(f"vistas legiveis: campos desconhecidos "
                       f"no descritor {sorted(extras_desc)}")
    if "nota" in desc and not isinstance(desc["nota"], str):
        motivos.append("vistas legiveis: nota nao-texto")
    combos, vistos, paineis = set(), set(), set()
    for i, v in enumerate(desc["vistas"]):
        rot = f"vista[{i}]"
        if not isinstance(v, dict):
            motivos.append(f"{rot}: nao e objeto"); continue
        conta = v.get("conta_como_evidencia")
        if type(conta) is not bool:
            motivos.append(f"{rot}: conta_como_evidencia nao-bool")
            continue
        if conta is False:
            continue  # diagnostico honesto: nao conta, nao bloqueia
        parte, camera = v.get("parte"), v.get("camera")
        if parte not in ("peito", "titjob"):
            motivos.append(f"{rot}: parte invalida {parte!r} "
                           "(peito/titjob)"); continue
        if camera not in ("frontal", "perfil"):
            motivos.append(f"{rot}: camera invalida {camera!r} "
                           "(frontal/perfil)"); continue
        rot = f"vista {parte}/{camera}"
        chave = (parte, camera, v.get("zoom"))
        if chave in vistos:
            motivos.append(f"{rot}: duplicata (mesma parte/camera/"
                           "zoom nao cobre outra vista)")
        vistos.add(chave)
        ok = True
        def falha(msg):
            nonlocal ok; ok = False; motivos.append(f"{rot}: {msg}")
        desconhecidos = set(v) - CAMPOS_VISTA
        if desconhecidos:
            falha(f"campos desconhecidos/contraditorios "
                  f"{sorted(desconhecidos)} (whitelist v49)")
        if v.get("zoom") not in ZOOMS_OK:
            falha(f"zoom invalido {v.get('zoom')!r} "
                  "(x=0/+-h/2 ou None)")
        if v.get("sem_roupa") is not True:
            falha("sem_roupa != true (validacao sem roupa)")
        hide = v.get("hide_normativo")
        if not isinstance(hide, list) or len(hide) != 2 \
                or set(hide) != {"dress_001*", "panties_001*"}:
            falha("hide_normativo nao e exatamente "
                  "dress_001*+panties_001* (extra esconde corpo/"
                  "pele ou variante body_010; nunca normativo)")
        if v.get("casaco_oculto") is not True:
            falha("casaco visivel cobrindo (Lucas 17:25: casaco "
                  "oculto p/ vista legivel)")
        exc = v.get("hide_excecao_lucas")
        if exc != ["body_010*"]:
            falha("hide_excecao_lucas nao e exatamente [body_010*] "
                  "(extra esconde pele/corpo)")
        rotulo = v.get("excecao_lucas_rotulo")
        if not isinstance(rotulo, str) or not re.match(
                r"excecao Lucas 2026-12-14 17:25(\s|:|$)", rotulo) \
                or re.search(r"\b(nao|não|proibido|sem autorizacao)\b",
                             rotulo, re.IGNORECASE):
            falha("excecao casaco sem rotulo canonico Lucas "
                  "2026-12-14 17:25 (negado/ausente nao vale)")
        dist = v.get("distancia_m")
        if type(dist) not in (int, float) or not math.isfinite(dist) \
                or not DISTANCIA_FAIXA_M[0] <= dist \
                <= DISTANCIA_FAIXA_M[1]:
            falha(f"distancia_m {dist!r} fora da faixa legivel "
                  f"proposta {DISTANCIA_FAIXA_M} m (perto/longe "
                  "demais nao e afastado legivel)")
        margem = v.get("margem_min_frac")
        if type(margem) not in (int, float) \
                or not math.isfinite(margem) \
                or not MARGEM_FAIXA[0] <= margem <= MARGEM_FAIXA[1]:
            falha(f"margem_min_frac {margem!r} fora da faixa "
                  f"proposta {MARGEM_FAIXA} (cortado ou parte "
                  "minuscula)")
        inteira = v.get("parte_inteira_visivel") is True
        cortada = v.get("parte_cortada") is True
        if cortada:
            falha("parte cortada no enquadramento")
        if not inteira:
            falha("parte nao mostrada inteira")
        if cortada or not inteira:
            falha("render que nao mostra a parte contando como "
                  "evidencia (nao conta, Lucas 17:25)")
        larg, alt = v.get("largura_px"), v.get("altura_px")
        for campo, val in (("largura_px", larg), ("altura_px", alt)):
            if type(val) is not int \
                    or not VISTA_MIN[campo] <= val <= VISTA_MAX[campo]:
                falha(f"{campo} {val!r} fora de "
                      f"{VISTA_MIN[campo]}..{VISTA_MAX[campo]} "
                      "(vista nao legivel; limiar proposto)")
        if type(larg) is int and type(alt) is int and alt > 0 \
                and not ASPECTO_FAIXA[0] <= larg / alt \
                <= ASPECTO_FAIXA[1]:
            falha(f"aspecto {larg}x{alt} fora da faixa legivel "
                  f"proposta {ASPECTO_FAIXA}")
        arq = v.get("arquivo")
        if not isinstance(arq, str) or not arq.endswith(".png") \
                or arq.startswith("/") or "\\" in arq \
                or posixpath.normpath(arq) != arq \
                or arq.startswith("../") or "/../" in arq:
            falha(f"arquivo {arq!r} nao e .png relativo canonico "
                  "(descritor solto da folha)")
        if not _hex64(v.get("folha_sha256")):
            falha("folha_sha256 ausente/nao-hex64 (descritor nao "
                  "amarrado aos bytes da folha)")
        painel = v.get("painel")
        if not isinstance(painel, str) or not painel \
                or painel.strip() != painel:
            falha("painel ausente/invalido")
        elif painel in paineis:
            falha(f"painel {painel!r} reusado p/ outra vista "
                  "(mesmo painel nao cobre 2 vistas)")
        else:
            paineis.add(painel)
        ref = v.get("referencia")
        if not isinstance(ref, dict):
            falha("sem referencia nem sem-equivalente declarado")
        elif ref.get("tipo") == "v30_lado_a_lado":
            if set(ref) != {"tipo", "mesma_pose", "lado_a_lado",
                            "pose_id", "referencia_sha256"} \
                    or ref.get("mesma_pose") is not True \
                    or ref.get("lado_a_lado") is not True \
                    or not isinstance(ref.get("pose_id"), str) \
                    or not ref["pose_id"].strip() \
                    or not _hex64(ref.get("referencia_sha256")):
                falha("referencia V30 nao amarrada (mesma_pose + "
                      "lado_a_lado + pose_id + referencia_sha256 "
                      "hex64 exigidos)")
        elif ref.get("tipo") == "sem_equivalente_direto":
            if set(ref) != {"tipo", "declarado", "motivo"} \
                    or ref.get("declarado") is not True \
                    or not isinstance(ref.get("motivo"), str) \
                    or len(ref["motivo"].strip()) < 10:
                falha("sem_equivalente_direto nao declarado com "
                      "motivo (>=10 chars)")
        else:
            falha(f"referencia tipo invalido {ref.get('tipo')!r}")
        if ok:
            combos.add((parte, camera))
    for parte in ("peito", "titjob"):
        for camera in ("frontal", "perfil"):
            if (parte, camera) not in combos:
                motivos.append(f"vistas legiveis: falta {parte}/"
                               f"{camera} valida contando como "
                               "evidencia")
    return motivos


def capturar(scr=SCR, base=BASE, proc_fn=godot_procs, hook=None):
    """Um snapshot. hook (so testes) roda entre a fila e a passa 2.
    v44: fila lida antes/entre/depois (Godot surgindo apos a leitura
    do meio liberava na v42); qualquer leitura ocupada bloqueia."""
    fila1 = proc_fn()
    passa1 = _passa(scr, base)
    fila2 = proc_fn()
    if hook is not None:
        hook()
    passa2 = _passa(scr, base)
    fila3 = proc_fn()
    leituras = [fila1, fila2, fila3]
    n = max(x[0] for x in leituras)
    scripts = sorted({t for _, ss in leituras for t in ss})
    consistente = canonico(passa1) == canonico(passa2)
    mais_novas = _versoes_mais_novas(scr)
    material = {"trio": passa2["trio"],
                "versoes_mais_novas": mais_novas,
                "proprio_sha256": passa2["proprio_sha256"],
                "proprio_escape_symlink": passa2["proprio_escape_symlink"],
                "fila": {"godot_procs": n, "godot_scripts": scripts,
                         "leituras": [x[0] for x in leituras]}}
    digest = hashlib.sha256(canonico(material).encode()).hexdigest()
    trio = passa2["trio"]
    duplicatas = _duplicatas_entre_frentes(trio)
    fechou = all(v["fechou_hash_folha_glb"] for v in trio.values()) \
        and not duplicatas
    proprio_ok = (all(passa2["proprio_sha256"].get(k) == v
                      for k, v in ESPERADO_PROPRIO.items())
                  and passa2["proprio_sha256"].get(
                      "scripts/guarda_snapshot_v49.py") is not None
                  and not passa2["proprio_escape_symlink"])
    motivos = [f"{k}: {m}" for k, v in trio.items() for m in v["motivos"]]
    motivos += duplicatas
    motivos += mais_novas
    if not consistente:
        motivos.append("leitura rasgada: estado mudou durante a captura "
                       "(passa1 != passa2), snapshot invalido")
    if not proprio_ok:
        motivos.append(f"proprio (shader/receita/guarda) hash/escape: "
                       f"{passa2['proprio_sha256']} "
                       f"{passa2['proprio_escape_symlink']}")
    if n:
        motivos.append(f"fila ocupada: {n} processo(s) Godot em /proc")
    liberado = bool(consistente and fechou and proprio_ok and n == 0
                    and not mais_novas)
    return {"guarda": "v49 snapshot unico anti-TOCTOU (versao mais nova "
                      "no scratch bloqueia incl. sufixo/sem-data/caixa; vistas legiveis Lucas 17:25 amarradas (hide exato, faixas propostas, folha_sha256/painel, referencia com pose/hash); GLB area/matrix/quat/"
                      "node-repetido/float-NaN/sparse/stride/"
                      "alinhamento/indices/imagem/asset; folha "
                      "duplicata pixels normalizados RGBA; "
                      "entrega ext/dirs/listado; relatorio intra; "
                      "mtime futuro; herda v46 checkpoint amarrado "
                      "ao front.json, GLB triangulos/POSITION nos "
                      "dados, folha pixels crus; decisao: "
                      "MANIFESTO.json conferivel lista/dict + "
                      "RELATORIO.md exato em diretorio versionado, "
                      "sem afrouxar conteudo v42; leitura dupla+"
                      "unica, fila antes/entre/depois, digest "
                      "canonico vinculado ao codigo da guarda, PNG "
                      "spec-estrito alfa-correto+alfa255+folha-"
                      "minima+tetos pre-leitura, GLB unico "
                      "autocontido no unificado, checkpoint real "
                      "kit done/front_id/steps, manifesto canonico "
                      "conjuntos identicos, anti-symlink/hardlink/"
                      "alias, anti-duplicata intra+entre frentes, "
                      "DONE-token isolado)",
            "capturado_em_utc": datetime.now(timezone.utc).isoformat(),
            "capturado_em_epoch": time.time(),
            "leitura_consistente": consistente,
            "trio": trio, "trio_fechou_hash_folha_glb": fechou,
            "duplicatas_entre_frentes": duplicatas,
            "versoes_mais_novas": mais_novas,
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
