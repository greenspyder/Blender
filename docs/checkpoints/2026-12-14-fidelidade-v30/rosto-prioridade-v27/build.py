#!/usr/bin/env python3
"""Rosto v27: residuos REAIS da guarda v26 provados executando a v26
(fonte fatiada antes dos casos, hash conferido, sem escrever na v26;
sonda previa direta nos validadores de imagem v26..v21 descartou os ja
fechados pela subjacente -- ASCII sem NUL, tag duplicada/ordem, ciclo
IFD, ICC size/tag duplicada/offset no cabecalho, JFIF/JFXX/Adobe
interior, sRGB+iCCP, oFFs/sCAL/sPLT/pCAL, chunks ancilares duplicados,
DHT classe, XMP sem RDF; rdf:Description com about duplicado segue
nao-furo, RDF legitimo): TIFF com count zero, FLOAT/DOUBLE nao-finito,
enums semanticos fora do conhecido (Compression/Photometric/
Orientation/ResolutionUnit/ColorSpace/SensingMethod e demais da
tabela), ExifVersion desconhecida, ComponentsConfiguration invalida,
DateTime fora de formato/calendario, valores parcialmente sobrepostos
entre si; ICC com flags/atributos reservados, mntr sem tags
obrigatorias, tipo incompativel com a assinatura (wtpt text), interior
desc/text/curv/XYZ incoerente (count lixo, text sem NUL, curv count
que nao cabe, gamma zero, XYZ truncado/negativo); XMP com extensao
GUID/total/offset incoerentes com o HasExtendedXMP, declarado sem
extensao ou nao-GUID; JPEG com DQT id duplicado. Guarda v27 fecha sem
afrouxar limite + preservar_folhas27 por elemento exata (a folha v26
tem de vir vazia e a v27 deriva a folha v26 para a subjacente).
Apertos declarados com positivo legitimo atualizado: perfil ICC
legitimo virou mntr completo (desc/cprt com interior valido, wtpt/
rXYZ/gXYZ/bXYZ XYZ, rTRC/gTRC/bTRC curv -- desc/cprt sozinhos nao sao
mais positivo) e o JPEG legitimo ganhou extensao XMP coerente
(GUID/total/offset). Offline, sem Godot (snapshot unico em
out/fontes.json; sem folha antiga reusada como entrega, 0 folhas).
Dose NAO presumida (0/0); Lucas decide A/B/C/D/E e pesos L/P Q13-Q15;
H16 perfeito disp0/olhos/cabelo intocados, cap/bico tL rejeitado fora,
vestido ok.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."""
import base64, binascii, copy, hashlib, json, math, re, struct, zlib
import xml.etree.ElementTree as ET
from pathlib import Path
import numpy as np
BASE = Path(__file__).resolve().parent
SCR = Path.home()/"workspace/scratch"
V26 = SCR/"rosto-prioridade-v26-2026-12-14"
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
assert sha(V26/"build.py") == \
    "ee00fcde5fe53b87e80cafac4448e149fe97f4b9b1510b9709ba68c1ff12f517"
assert sha(V26/"out/receita_v26.json") == \
    "f143be2c4bf090d7aa921804750715a321d926717b81d94e3ef6947902b1d2eb"
fontes = json.loads((BASE/"out/fontes.json").read_text())
v26sub = {"__file__": str(V26/"build.py")}
exec((V26/"build.py").read_text().split("\npositivo(\"positivo_limpo\"")[0], v26sub)
receita, head_i = v26sub["receita"], v26sub["head_i"]
alvo_v16, aplicar_v26sub = v26sub["alvo_v16"], v26sub["aplicar_v26"]
decl26sub_padrao = v26sub["declaracao_padrao"]
decl23_padrao = v26sub["decl23_padrao"]
decl22_padrao = v26sub["decl22_padrao"]
decl21_padrao, decl19_padrao = v26sub["decl21_padrao"], v26sub["decl19_padrao"]
decl18_padrao, decl17_padrao = v26sub["decl18_padrao"], v26sub["decl17_padrao"]
decl16_padrao, decl15_padrao = v26sub["decl16_padrao"], v26sub["decl15_padrao"]
decl14_padrao, decl13_padrao = v26sub["decl14_padrao"], v26sub["decl13_padrao"]
decl12_padrao, decl11_padrao = v26sub["decl12_padrao"], v26sub["decl11_padrao"]
decl10_padrao, decl9_padrao = v26sub["decl10_padrao"], v26sub["decl9_padrao"]
decl8_padrao = v26sub["decl8_padrao"]
CENA16_ESP, CENA15_ESP = v26sub["CENA16_ESP"], v26sub["CENA15_ESP"]
CENA14_ESP, CENA13_ESP, CENA12_ESP = (v26sub["CENA14_ESP"], v26sub["CENA13_ESP"],
                                      v26sub["CENA12_ESP"])
MATS, ESP_TEX, ESP_RESTO, ESP_NO = (v26sub["MATS"], v26sub["ESP_TEX"],
                                    v26sub["ESP_RESTO"], v26sub["ESP_NO"])
ESP_NAO_HEAD, NORMAL_MAX = v26sub["ESP_NAO_HEAD"], v26sub["NORMAL_MAX"]
CAMPOS12, CAMPOS13 = v26sub["CAMPOS12"], v26sub["CAMPOS13"]
AbortoV26, AbortoV23 = v26sub["Aborto"], v26sub["AbortoV23"]
AbortoV22, AbortoV21 = v26sub["AbortoV22"], v26sub["AbortoV21"]
AbortoV19, AbortoV18 = v26sub["AbortoV19"], v26sub["AbortoV18"]
AbortoV17, AbortoV16 = v26sub["AbortoV17"], v26sub["AbortoV16"]
AbortoV15, AbortoV14 = v26sub["AbortoV15"], v26sub["AbortoV14"]
AbortoV13, AbortoV12 = v26sub["AbortoV13"], v26sub["AbortoV12"]
AbortoV11, AbortoV10 = v26sub["AbortoV11"], v26sub["AbortoV10"]
AbortoV9, AbortoV8 = v26sub["AbortoV9"], v26sub["AbortoV8"]
AbortoV7, AbortoV6 = v26sub["AbortoV7"], v26sub["AbortoV6"]
prim, estado = v26sub["prim"], v26sub["estado"]

class Aborto(Exception):
    def __init__(self, codigo, detalhe):
        super().__init__(codigo); self.codigo, self.detalhe = codigo, detalhe

def declaracao_padrao(alvo):
    return {"preservar_folhas27": []}

def _invalida(msg):
    raise Aborto("DECLARACAO_INVALIDA_V27", msg)

# --- validadores v27 (somente checagens NOVAS; sonda direta nas
# camadas v26..v21 descartou os ja fechados pela subjacente: ASCII sem
# NUL/tag duplicada/ordem/ciclo IFD, ICC size/tag duplicada/offset no
# cabecalho, JFIF/JFXX/Adobe interior, sRGB+iCCP, oFFs/sCAL/sPLT/pCAL,
# chunks ancilares duplicados, DHT classe, XMP sem RDF) ---
_TIFF_TAM = {1: 1, 2: 1, 3: 2, 4: 4, 5: 8, 6: 1, 7: 1, 8: 2, 9: 4,
             10: 8, 11: 4, 12: 8, 13: 4}
_TIFF_PTR = {0x8769, 0x8825, 0xA005, 0x014A}
# Enums semanticos SHORT (TIFF/Exif): valor fora do conjunto conhecido.
_TIFF_ENUM = {
    0x0103: {1, 2, 3, 4, 5, 6, 7, 8, 9, 32766, 32771, 32773, 32809,
             32946, 34712, 34713, 34718, 34719, 34720, 34887, 34888,
             34892, 65000, 65001, 65002},          # Compression
    0x0106: {0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 32803, 32844, 32845,
             34892},                                # Photometric
    0x0107: {1, 2, 3},                             # Thresholding
    0x010A: {1, 2},                                # FillOrder
    0x0112: {1, 2, 3, 4, 5, 6, 7, 8},              # Orientation
    0x011C: {1, 2},                                # PlanarConfiguration
    0x0128: {1, 2, 3},                             # ResolutionUnit
    0x0152: {0, 1, 2},                             # ExtraSamples
    0x0153: {1, 2, 3, 4, 5, 6},                    # SampleFormat
    0x0213: {1, 2},                                # YCbCrPositioning
    0x8822: {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},        # ExposureProgram
    0x9207: {0, 1, 2, 3, 4, 5, 6, 255},            # MeteringMode
    0x9208: {0, 1, 2, 3, 4, 9, 10, 11, 12, 13, 14, 15, 17, 18, 19,
             20, 21, 22, 23, 24, 255},              # LightSource
    0xA001: {1, 2, 65535},                         # ColorSpace
    0xA210: {1, 2, 3, 4, 5},                       # FocalPlaneResUnit
    0xA217: {1, 2, 3, 4, 5, 7, 8},                 # SensingMethod
    0xA401: {0, 1},                                # CustomRendered
    0xA402: {0, 1, 2},                             # ExposureMode
    0xA403: {0, 1},                                # WhiteBalance
    0xA406: {0, 1, 2, 3},                          # SceneCaptureType
    0xA407: {0, 1, 2, 3, 4},                       # GainControl
    0xA408: {0, 1, 2},                             # Contrast
    0xA409: {0, 1, 2},                             # Saturation
    0xA40A: {0, 1, 2},                             # Sharpness
    0xA40C: {0, 1, 2, 3},                          # SubjectDistanceRange
}
_TIFF_VERSAO = {0x9000: {b"0210", b"0220", b"0230", b"0231", b"0232",
                         b"0300"},                  # ExifVersion
                0xA000: {b"0100"}}                  # FlashPixVersion
_TIFF_DATETIME = {0x0132, 0x9003, 0x9004}

def _tiff_v27(dados, onde, rotulo):
    """TIFF alem da v26: count zero, FLOAT/DOUBLE nao-finito, enums
    semanticos e versoes Exif/FlashPix fora do conhecido, FileSource/
    SceneType/ComponentsConfiguration invalidos, DateTime fora do
    formato/calendario, valores parcialmente sobrepostos entre si
    (faixa identica compartilhada segue legitima)."""
    if len(dados) < 8 or dados[:2] not in (b"II", b"MM"):
        return
    e = "<" if dados[:2] == b"II" else ">"
    magic, ifd0 = struct.unpack(e + "HI", dados[2:8])
    if magic != 42:
        return
    valores, vistos = [], set()
    def visita(ifd):
        while ifd:
            if ifd in vistos or ifd < 8 or ifd + 2 > len(dados):
                return  # subjacente aborta ciclo/fora dos limites
            vistos.add(ifd)
            (count,) = struct.unpack(e + "H", dados[ifd:ifd+2])
            fim = ifd + 2 + 12 * count
            if fim + 4 > len(dados):
                return
            for k in range(count):
                ent = dados[ifd+2+12*k:ifd+14+12*k]
                tag, tipo, n = struct.unpack(e + "HHI", ent[:8])
                if n == 0:
                    _invalida(f"{onde}: {rotulo} tag {tag:#x} count 0 "
                              "(a v26 aplicava)")
                if tipo not in _TIFF_TAM:
                    continue
                total = _TIFF_TAM[tipo] * n
                if total > 4:
                    (off,) = struct.unpack(e + "I", ent[8:12])
                    if off + total > len(dados):
                        continue
                    valores.append((tag, off, off + total))
                    bruto = dados[off:off+total]
                else:
                    bruto = ent[8:8+total]
                if tipo in (11, 12):
                    fmt, tam = ("f", 4) if tipo == 11 else ("d", 8)
                    for j in range(n):
                        (val,) = struct.unpack(
                            e + fmt, bruto[tam*j:tam*j+tam])
                        if not math.isfinite(val):
                            _invalida(f"{onde}: {rotulo} tag {tag:#x} "
                                      f"float nao-finito {val} "
                                      "(a v26 aplicava)")
                if tag in _TIFF_ENUM and tipo == 3:
                    for val in struct.unpack(e + "H" * n, bruto[:2*n]):
                        if val not in _TIFF_ENUM[tag]:
                            _invalida(f"{onde}: {rotulo} tag {tag:#x} "
                                      f"valor semantico {val} "
                                      "desconhecido (a v26 aplicava)")
                if tag in _TIFF_VERSAO and tipo == 7 and n == 4 \
                        and bruto not in _TIFF_VERSAO[tag]:
                    _invalida(f"{onde}: {rotulo} tag {tag:#x} versao "
                              f"{bruto!r} desconhecida (a v26 aplicava)")
                if tag == 0xA300 and tipo == 7 and bruto[:1] != b"\x03":
                    _invalida(f"{onde}: {rotulo} FileSource "
                              f"{bruto[:1]!r} != 3 (a v26 aplicava)")
                if tag == 0xA301 and tipo == 7 and bruto[:1] != b"\x01":
                    _invalida(f"{onde}: {rotulo} SceneType "
                              f"{bruto[:1]!r} != 1 (a v26 aplicava)")
                if tag == 0x9101 and tipo == 7 and n == 4 and (
                        any(c > 6 for c in bruto) or not any(bruto)):
                    _invalida(f"{onde}: {rotulo} ComponentsConfiguration "
                              f"{list(bruto)} invalida (a v26 aplicava)")
                if tag in _TIFF_DATETIME and tipo == 2:
                    txt = bruto.rstrip(b"\x00").decode("ascii", "replace")
                    if txt.strip(" :"):
                        m = re.fullmatch(
                            r"(\d{4}):(\d{2}):(\d{2}) "
                            r"(\d{2}):(\d{2}):(\d{2})", txt)
                        ok = bool(m)
                        if ok:
                            ano, mes, dia, hh, mm, ss = (
                                int(x) for x in m.groups())
                            bissexto = ano % 4 == 0 and (
                                ano % 100 != 0 or ano % 400 == 0)
                            dias = [31, 29 if bissexto else 28, 31, 30,
                                    31, 30, 31, 31, 30, 31, 30, 31]
                            ok = 1 <= mes <= 12 \
                                and 1 <= dia <= dias[mes-1] \
                                and hh < 24 and mm < 60 and ss <= 60
                        if not ok:
                            _invalida(f"{onde}: {rotulo} tag {tag:#x} "
                                      f"DateTime {txt!r} invalida "
                                      "(a v26 aplicava)")
                if tag in _TIFF_PTR and tipo == 4 and n >= 1 \
                        and len(bruto) == 4 * n:
                    for alvo_ptr in struct.unpack(e + "I" * n, bruto):
                        if alvo_ptr:
                            visita(alvo_ptr)
            (ifd,) = struct.unpack(e + "I", dados[fim:fim+4])
    visita(ifd0)
    for i, (tag, a0, a1) in enumerate(valores):
        for tag2, b0, b1 in valores[i+1:]:
            if (a0, a1) != (b0, b1) and a0 < b1 and b0 < a1:
                _invalida(f"{onde}: {rotulo} valores das tags "
                          f"{tag:#x}/{tag2:#x} parcialmente sobrepostos "
                          f"[{a0},{a1}) x [{b0},{b1}) (a v26 aplicava)")

_ICC_OBRIGATORIAS_MNTR = {b"desc", b"cprt", b"wtpt", b"rXYZ", b"gXYZ",
                          b"bXYZ", b"rTRC", b"gTRC", b"bTRC"}
_ICC_TIPO_ESPERADO = {b"desc": {b"desc", b"mluc"},
                      b"cprt": {b"text", b"mluc"},
                      b"wtpt": {b"XYZ "}, b"rXYZ": {b"XYZ "},
                      b"gXYZ": {b"XYZ "}, b"bXYZ": {b"XYZ "},
                      b"rTRC": {b"curv", b"para"},
                      b"gTRC": {b"curv", b"para"},
                      b"bTRC": {b"curv", b"para"}}

def _icc_v27(perfil, onde):
    """ICC alem da v26: flags/atributos com bits reservados, classe
    mntr sem tags obrigatorias, tipo de tag incompativel com a
    assinatura, interior de desc/text/curv/XYZ incoerente (count,
    NUL/ASCII, gamma zero, XYZ truncado/negativo)."""
    if len(perfil) < 132 or perfil[36:40] != b"acsp":
        return
    (flags,) = struct.unpack(">I", perfil[44:48])
    if flags & ~0x3:
        _invalida(f"{onde}: perfil ICC flags {flags:#x} com bits "
                  "reservados (a v26 aplicava)")
    (atributos,) = struct.unpack(">I", perfil[56:60])
    if atributos & ~0xF:
        _invalida(f"{onde}: perfil ICC atributos {atributos:#x} com "
                  "bits reservados (a v26 aplicava)")
    (ntags,) = struct.unpack(">I", perfil[128:132])
    if 132 + 12 * ntags > len(perfil):
        return
    sigs = []
    for k in range(ntags):
        sig, off, tam = struct.unpack(
            ">4sII", perfil[132+12*k:144+12*k])
        sigs.append(sig)
        if tam < 8 or off + tam > len(perfil):
            continue  # v26 aborta
        tipo, dados = perfil[off:off+4], perfil[off+8:off+tam]
        esperado = _ICC_TIPO_ESPERADO.get(sig)
        if esperado is not None and tipo not in esperado:
            _invalida(f"{onde}: perfil ICC tag {sig!r} tipo {tipo!r} "
                      f"incompativel (esperado {sorted(esperado)}; "
                      "a v26 aplicava)")
        if tipo == b"desc":
            if tam < 12:
                _invalida(f"{onde}: perfil ICC tag {sig!r} desc sem "
                          "count ASCII (a v26 aplicava)")
            (conta,) = struct.unpack(">I", perfil[off+8:off+12])
            if conta < 1 or 12 + conta > tam \
                    or perfil[off+12+conta-1] != 0 \
                    or any(c > 0x7F or c == 0 for c in
                           perfil[off+12:off+11+conta]):
                _invalida(f"{onde}: perfil ICC tag {sig!r} desc ASCII "
                          f"count {conta} incoerente/sem NUL final "
                          "(a v26 aplicava)")
        elif tipo == b"text":
            if not dados or dados[-1] != 0 \
                    or any(c > 0x7F for c in dados) \
                    or any(c != 0 for c in dados[dados.find(b"\x00"):]):
                _invalida(f"{onde}: perfil ICC tag {sig!r} text sem "
                          "NUL final/ASCII ou lixo apos NUL "
                          "(a v26 aplicava)")
        elif tipo == b"curv":
            if tam < 12:
                _invalida(f"{onde}: perfil ICC tag {sig!r} curv sem "
                          "count (a v26 aplicava)")
            (conta,) = struct.unpack(">I", perfil[off+8:off+12])
            if 12 + 2 * conta > tam:
                _invalida(f"{onde}: perfil ICC tag {sig!r} curv count "
                          f"{conta} nao cabe em {tam} (a v26 aplicava)")
            if conta == 1 and struct.unpack(
                    ">H", perfil[off+12:off+14])[0] == 0:
                _invalida(f"{onde}: perfil ICC tag {sig!r} curv gamma "
                          "zero (a v26 aplicava)")
        elif tipo == b"XYZ ":
            if tam < 20:
                _invalida(f"{onde}: perfil ICC tag {sig!r} XYZ "
                          f"truncado {tam} < 20 (a v26 aplicava)")
            if any(v < 0 for v in struct.unpack(
                    ">iii", perfil[off+8:off+20])):
                _invalida(f"{onde}: perfil ICC tag {sig!r} XYZ com "
                          "componente negativa (a v26 aplicava)")
    if perfil[12:16] == b"mntr":
        faltam = _ICC_OBRIGATORIAS_MNTR - set(sigs)
        if faltam:
            _invalida(f"{onde}: perfil ICC mntr sem tags obrigatorias "
                      f"{sorted(faltam)} (a v26 aplicava)")

def _png_v27(bruto, onde):
    if not bruto.startswith(b"\x89PNG\r\n\x1a\n"):
        return
    pos, chunks = 8, []
    while pos + 12 <= len(bruto):
        (tam,) = struct.unpack(">I", bruto[pos:pos+4])
        tipo, dados = bruto[pos+4:pos+8], bruto[pos+8:pos+8+tam]
        if pos + 12 + tam > len(bruto):
            return
        chunks.append((tipo, dados)); pos += 12 + tam
        if tipo == b"IEND":
            break
    for tipo, dados in chunks:
        if tipo == b"eXIf":
            _tiff_v27(dados, onde, "eXIf")
        elif tipo == b"iCCP":
            sep = dados.find(b"\x00")
            if sep < 0 or sep + 1 >= len(dados) or dados[sep+1] != 0:
                continue
            try:
                perfil = zlib.decompress(dados[sep+2:])
            except Exception:
                continue
            _icc_v27(perfil, onde + " iCCP")

def _jpeg_v27(bruto, onde):
    """JPEG alem da v26: DQT com id duplicado, extensao XMP com
    GUID/total/offset incoerentes com o HasExtendedXMP declarado,
    HasExtendedXMP nao-GUID ou declarado sem extensao."""
    if not bruto.startswith(b"\xff\xd8"):
        return
    pos, icc, dqt_ids = 2, [], []
    xmp_guid_declarado = None
    extensoes = []
    while pos < len(bruto):
        if bruto[pos] != 0xFF:
            return
        while pos < len(bruto) and bruto[pos] == 0xFF:
            pos += 1
        if pos >= len(bruto):
            return
        marcador = bruto[pos]; pos += 1
        if marcador == 0xDA:
            break
        if marcador == 0x01 or 0xD0 <= marcador <= 0xD9:
            continue
        if pos + 2 > len(bruto):
            return
        (tam,) = struct.unpack(">H", bruto[pos:pos+2])
        if tam < 2 or pos + tam > len(bruto):
            return
        dados = bruto[pos+2:pos+tam]
        if marcador == 0xDB:  # DQT: tabelas Pq/Tq + 64 ou 128 valores
            p = 0
            while p < len(dados):
                pq, tq = dados[p] >> 4, dados[p] & 0x0F
                if tq in dqt_ids:
                    _invalida(f"{onde}: DQT id {tq} duplicado "
                              "(a v26 aplicava)")
                dqt_ids.append(tq)
                p += 1 + (64 if pq == 0 else 128)
        elif marcador == 0xE1 and dados.startswith(b"Exif\x00\x00"):
            _tiff_v27(dados[6:], onde, "APP1 Exif")
        elif marcador == 0xE1 and dados.startswith(
                b"http://ns.adobe.com/xap/1.0/\x00"):
            try:
                raiz = ET.fromstring(dados[29:])
            except ET.ParseError:
                raiz = None
            if raiz is not None:
                for el in raiz.iter():
                    for chave, valor in el.attrib.items():
                        if chave.endswith("HasExtendedXMP"):
                            xmp_guid_declarado = valor
        elif marcador == 0xE1 and dados.startswith(
                b"http://ns.adobe.com/xmp/extension/\x00") \
                and len(dados) >= 75:
            guid = dados[35:67]
            total, offset = struct.unpack(">II", dados[67:75])
            extensoes.append((guid, total, offset, len(dados) - 75))
        elif marcador == 0xE2 and dados.startswith(b"ICC_PROFILE\x00") \
                and len(dados) >= 14:
            icc.append((dados[12], dados[13], dados[14:]))
        pos += tam
    if xmp_guid_declarado is not None:
        if not re.fullmatch(r"[0-9A-Fa-f]{32}", xmp_guid_declarado):
            _invalida(f"{onde}: HasExtendedXMP "
                      f"{xmp_guid_declarado!r} nao e GUID de 32 hex "
                      "(a v26 aplicava)")
        if not extensoes:
            _invalida(f"{onde}: HasExtendedXMP declarado sem segmento "
                      "de extensao XMP (a v26 aplicava)")
    esperado_offset = 0
    for guid, total, offset, carga in extensoes:
        if xmp_guid_declarado is None \
                or guid.decode("ascii", "replace").upper() \
                != xmp_guid_declarado.upper() \
                or offset != esperado_offset \
                or total != sum(c for _, _, _, c in extensoes):
            _invalida(f"{onde}: extensao XMP guid {guid!r}/total "
                      f"{total}/offset {offset} incoerente com "
                      f"HasExtendedXMP {xmp_guid_declarado!r} "
                      "(a v26 aplicava)")
        esperado_offset += carga
    if icc:
        totais = {t for _, t, _ in icc}
        seqs = [s for s, _, _ in icc]
        if len(totais) == 1 and sorted(seqs) == list(
                range(1, next(iter(totais)) + 1)):
            perfil = b"".join(d for _, _, d in sorted(icc))
            _icc_v27(perfil, onde + " ICC_PROFILE")

def validar_v27(alvo, d13, d16, d26, d27):
    if not isinstance(d27, dict):
        raise Aborto("DECLARACAO_AUSENTE_V27",
                     "declarar preservar_folhas27 por elemento exatas")
    if set(d27) != {"preservar_folhas27"}:
        _invalida(f"declaracao_v27 chaves {sorted(d27)} (extra nao ignorada)")
    folhas = d27["preservar_folhas27"]
    if not isinstance(folhas, list) or not all(
            isinstance(x, str) for x in folhas) \
            or len(folhas) != len(set(folhas)):
        _invalida(f"preservar_folhas27: lista de strings sem duplicar: {folhas!r}")
    if isinstance(d26, dict) and d26.get("preservar_folhas26"):
        _invalida("preservar_folhas26 tem de vir vazia: migrar para "
                  "preservar_folhas27 por elemento (a v27 deriva a folha "
                  "v26 para a guarda subjacente)")
    for decl, chave, campo in ((d13, "cena13_esperada", "imagens_todas"),
                               (d16, "cena16_esperada", "images_todas")):
        if not (isinstance(decl, dict)
                and isinstance(decl.get(chave), dict)):
            continue
        for i, im in enumerate(decl[chave].get(campo) or []):
            if not isinstance(im, dict) or im.get("uri") is None:
                continue
            m = re.fullmatch(
                r"data:(image/(?:png|jpeg));base64,([A-Za-z0-9+/=]+)",
                im["uri"]) if isinstance(im["uri"], str) else None
            if not m:
                continue
            try:
                bruto = base64.b64decode(m.group(2), validate=True)
            except Exception:
                continue
            onde = f"{chave} {campo}[{i}].uri"
            if m.group(1) == "image/png":
                _png_v27(bruto, onde)
            else:
                _jpeg_v27(bruto, onde)

def _decls_padrao(alvo, d8, d9, d10, d11, d12, d13, d14, d15, d16, d17,
                  d18, d19, d21, d22, d23, d26):
    if d8 is None: d8 = decl8_padrao(alvo)
    if d9 is None: d9 = decl9_padrao(alvo)
    if d10 is None: d10 = decl10_padrao(alvo)
    if d11 is None: d11 = decl11_padrao(alvo)
    if d12 is None: d12 = decl12_padrao(alvo)
    if d13 is None: d13 = decl13_padrao(alvo)
    if d14 is None: d14 = decl14_padrao(alvo)
    if d15 is None: d15 = decl15_padrao(alvo)
    if d16 is None: d16 = decl16_padrao(alvo)
    if d17 is None: d17 = decl17_padrao(alvo)
    if d18 is None: d18 = decl18_padrao(alvo)
    if d19 is None: d19 = decl19_padrao(alvo)
    if d21 is None: d21 = decl21_padrao(alvo)
    if d22 is None: d22 = decl22_padrao(alvo)
    if d23 is None: d23 = decl23_padrao(alvo)
    if d26 is None: d26 = decl26sub_padrao(alvo)
    return (d8, d9, d10, d11, d12, d13, d14, d15, d16, d17, d18, d19,
            d21, d22, d23, d26)

def _folhas27_auto(a, d8, d9, d10, d11, d12, d13, d14, d15, d16, kw):
    return v26sub["_folhas26_auto"](a, d8, d9, d10, d11, d12, d13, d14, d15,
                                 d16, kw)

def preflight_v27(alvo, declaracao_v8=None, declaracao_v9=None,
                  declaracao_v10=None, declaracao_v11=None,
                  declaracao_v12=None, declaracao_v13=None,
                  declaracao_v14=None, declaracao_v15=None,
                  declaracao_v16=None, declaracao_v17=None,
                  declaracao_v18=None, declaracao_v19=None,
                  declaracao_v21=None, declaracao_v22=None,
                  declaracao_v23=None, declaracao_v26=None,
                  declaracao_v27=None, **kw):
    """Puro, fail-closed. TIFF count/float/enums/versao/DateTime/
    sobreposicao de valores, ICC flags/atributos/obrigatorias mntr/
    tipo/interior, XMP extensao coerente e DQT unico v27 + preservar
    por folha de elemento exata v27; depois a guarda v26 inteira com
    a folha v26 derivada."""
    (d8, d9, d10, d11, d12, d13, d14, d15, d16, d17, d18, d19, d21,
     d22, d23, d26) = _decls_padrao(
        alvo, declaracao_v8, declaracao_v9, declaracao_v10,
        declaracao_v11, declaracao_v12, declaracao_v13, declaracao_v14,
        declaracao_v15, declaracao_v16, declaracao_v17, declaracao_v18,
        declaracao_v19, declaracao_v21, declaracao_v22, declaracao_v23,
        declaracao_v26)
    validar_v27(alvo, d13, d16, d26, declaracao_v27)
    divergentes = set(_folhas27_auto(alvo, d8, d9, d10, d11, d12, d13,
                                     d14, d15, d16, kw))
    declaradas = set(declaracao_v27["preservar_folhas27"])
    if divergentes - declaradas:
        raise Aborto("DIVERGENCIA_SEM_PRESERVAR_FOLHA_V27",
                     f"folhas de elemento divergentes sem "
                     f"preservar_folhas27 exata: "
                     f"{sorted(divergentes-declaradas)}")
    if declaradas - divergentes:
        _invalida(f"preservar_folhas27 sem divergencia correspondente: "
                  f"{sorted(declaradas-divergentes)} (preservar em branco "
                  "nao autoriza folha futura)")
    d26_sub = copy.deepcopy(d26)
    d26_sub["preservar_folhas26"] = sorted(divergentes)
    return v26sub["preflight_v26"](
        alvo, declaracao_v8=d8, declaracao_v9=d9, declaracao_v10=d10,
        declaracao_v11=d11, declaracao_v12=d12, declaracao_v13=d13,
        declaracao_v14=d14, declaracao_v15=d15, declaracao_v16=d16,
        declaracao_v17=d17, declaracao_v18=d18, declaracao_v19=d19,
        declaracao_v21=d21, declaracao_v22=d22, declaracao_v23=d23,
        declaracao_v26=d26_sub, **kw)

def aplicar_v27(alvo, declaracao_v8=None, declaracao_v9=None,
                declaracao_v10=None, declaracao_v11=None,
                declaracao_v12=None, declaracao_v13=None,
                declaracao_v14=None, declaracao_v15=None,
                declaracao_v16=None, declaracao_v17=None,
                declaracao_v18=None, declaracao_v19=None,
                declaracao_v21=None, declaracao_v22=None,
                declaracao_v23=None, declaracao_v26=None,
                declaracao_v27=None, **kw):
    preflight_v27(alvo, declaracao_v8=declaracao_v8,
                  declaracao_v9=declaracao_v9, declaracao_v10=declaracao_v10,
                  declaracao_v11=declaracao_v11,
                  declaracao_v12=declaracao_v12,
                  declaracao_v13=declaracao_v13,
                  declaracao_v14=declaracao_v14,
                  declaracao_v15=declaracao_v15,
                  declaracao_v16=declaracao_v16,
                  declaracao_v17=declaracao_v17,
                  declaracao_v18=declaracao_v18,
                  declaracao_v19=declaracao_v19,
                  declaracao_v21=declaracao_v21,
                  declaracao_v22=declaracao_v22,
                  declaracao_v23=declaracao_v23,
                  declaracao_v26=declaracao_v26,
                  declaracao_v27=declaracao_v27, **kw)
    (d8, d9, d10, d11, d12, d13, d14, d15, d16, d17, d18, d19, d21,
     d22, d23, d26) = _decls_padrao(
        alvo, declaracao_v8, declaracao_v9, declaracao_v10,
        declaracao_v11, declaracao_v12, declaracao_v13, declaracao_v14,
        declaracao_v15, declaracao_v16, declaracao_v17, declaracao_v18,
        declaracao_v19, declaracao_v21, declaracao_v22, declaracao_v23,
        declaracao_v26)
    d26_sub = copy.deepcopy(d26)
    d26_sub["preservar_folhas26"] = _folhas27_auto(
        alvo, d8, d9, d10, d11, d12, d13, d14, d15, d16, kw)
    return aplicar_v26sub(alvo, declaracao_v8=d8, declaracao_v9=d9,
                       declaracao_v10=d10, declaracao_v11=d11,
                       declaracao_v12=d12, declaracao_v13=d13,
                       declaracao_v14=d14, declaracao_v15=d15,
                       declaracao_v16=d16, declaracao_v17=d17,
                       declaracao_v18=d18, declaracao_v19=d19,
                       declaracao_v21=d21, declaracao_v22=d22,
                       declaracao_v23=d23, declaracao_v26=d26_sub, **kw)

casos = []
def positivo(nome, alvo, decl8=None, decl9=None, decl10=None, decl11=None,
             decl12=None, decl13=None, decl14=None, decl15=None,
             decl16=None, decl17=None, decl18=None, decl19=None,
             decl21=None, decl22=None, decl23=None, decl26=None, decl27=None, kw=None):
    kw = kw or {}
    (d8, d9, d10, d11, d12, d13, d14, d15, d16, d17, d18, d19, d21,
     d22, d23, d26) = _decls_padrao(alvo, decl8, decl9, decl10, decl11,
                               decl12, decl13, decl14, decl15, decl16,
                               decl17, decl18, decl19, decl21, decl22,
                               decl23, decl26)
    decl27 = decl27 if decl27 is not None else declaracao_padrao(alvo)
    if not decl27["preservar_folhas27"]:
        decl27["preservar_folhas27"] = _folhas27_auto(
            alvo, d8, d9, d10, d11, d12, d13, d14, d15, d16, kw)
    antes = estado(alvo)
    novo = aplicar_v27(alvo, declaracao_v8=d8, declaracao_v9=d9,
                       declaracao_v10=d10, declaracao_v11=d11,
                       declaracao_v12=d12, declaracao_v13=d13,
                       declaracao_v14=d14, declaracao_v15=d15,
                       declaracao_v16=d16, declaracao_v17=d17,
                       declaracao_v18=d18, declaracao_v19=d19,
                       declaracao_v21=d21, declaracao_v22=d22,
                       declaracao_v23=d23, declaracao_v26=d26,
                       declaracao_v27=decl27, **kw)
    head = novo["meshes"][0]; ml = {}
    for rp in receita["prims"]:
        p = prim(novo, rp["material"])
        t = {x["name"]: x for x in p["targets"]}
        ml[rp["material"]] = [round(float(np.linalg.norm(
            t["expr_labios_M"]["pos_delta"], axis=1).max())*1000, 3),
            round(float(np.linalg.norm(
            t["expr_perfil_M"]["pos_delta"], axis=1).max())*1000, 3)]
        assert ml[rp["material"]] == [rp["max_local_mm_labios_w100"],
                                      rp["max_local_mm_perfil_w100"]]
        q = prim(alvo, rp["material"])
        for k in ("textura", "material_resto", "slots_textura",
                  "extensions_material", "extras_material",
                  "extensions_textura_base", "accessor_meta", "pos_minmax") \
                + CAMPOS12 + CAMPOS13:
            assert p[k] == q[k], (rp["material"], k)
    for cena in ("cena12", "cena13", "cena14", "cena15", "cena16"):
        assert novo[cena] == alvo[cena], cena
    assert novo["nao_head_sha256"] == alvo["nao_head_sha256"]
    assert head["weights"][-2:] == [0.0, 0.0] and estado(alvo) == antes
    casos.append({"caso": nome, "tipo": "positivo_v27",
                  "resultado": "APLICADO_SIMULADO",
                  "targetNames": head["targetNames"],
                  "weights": head["weights"],
                  "max_local_mm_por_material": ml,
                  "olhos_delta_mm": ml["eyes.002"],
                  "cabelo_head_delta_mm": ml["hair.topo16b.unico"],
                  "campos_v27_preservados": True,
                  "nao_head_intocado": True, "alvo_original_intocado": True})
    return novo

def furo(nome, mut, codigo_v27, folha_a_menos=False):
    """Mesma mutacao/declaracao: v26 tem de APLICAR (melhor declarante:
    preservar todos os subcampos + folha v26 exata derivada) = furo
    provado; v27 aborta limpo com alvo intocado."""
    a = alvo_v16()
    d8, d9, d10, d11, d12, d13, d14, d15, d16, d17, d18, d19, d21, d22, \
        d23, d26, d27, kw = (
        decl8_padrao(a), decl9_padrao(a), decl10_padrao(a),
        decl11_padrao(a), decl12_padrao(a), decl13_padrao(a),
        decl14_padrao(a), decl15_padrao(a), decl16_padrao(a),
        decl17_padrao(a), decl18_padrao(a), decl19_padrao(a),
        decl21_padrao(a), decl22_padrao(a), decl23_padrao(a),
        decl26sub_padrao(a), declaracao_padrao(a), {})
    mut(a, d8, d9, d10, d11, d12, d13, d14, d15, d16, d17, d18, d19, d21,
        d22, d23, d26, d27, kw)
    for mat in MATS:
        d12["preservar_campos12"][mat] = list(CAMPOS12)
        d13["preservar_campos13"][mat] = list(CAMPOS13)
    d12["preservar_cena12"] = list(CENA12_ESP)
    d13["preservar_cena13"] = list(CENA13_ESP)
    d14["preservar_cena14"] = list(CENA14_ESP)
    d15["preservar_cena15"] = list(CENA15_ESP)
    d16["preservar_cena16"] = list(CENA16_ESP)
    d26["preservar_folhas26"] = _folhas27_auto(
        a, d8, d9, d10, d11, d12, d13, d14, d15, d16, kw)
    try:
        aplicar_v26sub(a, declaracao_v8=copy.deepcopy(d8),
                    declaracao_v9=copy.deepcopy(d9),
                    declaracao_v10=copy.deepcopy(d10),
                    declaracao_v11=copy.deepcopy(d11),
                    declaracao_v12=copy.deepcopy(d12),
                    declaracao_v13=copy.deepcopy(d13),
                    declaracao_v14=copy.deepcopy(d14),
                    declaracao_v15=copy.deepcopy(d15),
                    declaracao_v16=copy.deepcopy(d16),
                    declaracao_v17=copy.deepcopy(d17),
                    declaracao_v18=copy.deepcopy(d18),
                    declaracao_v19=copy.deepcopy(d19),
                    declaracao_v21=copy.deepcopy(d21),
                    declaracao_v22=copy.deepcopy(d22),
                    declaracao_v23=copy.deepcopy(d23),
                    declaracao_v26=copy.deepcopy(d26), **kw)
        v26r = "APLICADO_SIMULADO"
    except Exception as e:
        v26r = f"EXCECAO_CRUA:{type(e).__name__}:{e}"
    assert v26r == "APLICADO_SIMULADO", (nome, v26r)
    d27["preservar_folhas27"] = list(d26["preservar_folhas26"])
    d26["preservar_folhas26"] = []
    if folha_a_menos and d27["preservar_folhas27"]:
        d27["preservar_folhas27"] = d27["preservar_folhas27"][:-1]
    antes = estado(a)
    try:
        aplicar_v27(a, declaracao_v8=d8, declaracao_v9=d9,
                    declaracao_v10=d10, declaracao_v11=d11,
                    declaracao_v12=d12, declaracao_v13=d13,
                    declaracao_v14=d14, declaracao_v15=d15,
                    declaracao_v16=d16, declaracao_v17=d17,
                    declaracao_v18=d18, declaracao_v19=d19,
                    declaracao_v21=d21, declaracao_v22=d22,
                    declaracao_v23=d23, declaracao_v26=d26,
                    declaracao_v27=d27, **kw)
        raise AssertionError(f"{nome}: v27 devia abortar {codigo_v27}")
    except Aborto as e:
        assert e.codigo == codigo_v27, (nome, e.codigo, codigo_v27)
        assert estado(a) == antes, nome
        casos.append({"caso": nome, "tipo": "furo_v26_fechado_v27",
                      "v26_resultado": v26r,
                      "v27_resultado": "ABORTO", "v27_codigo": e.codigo,
                      "detalhe": e.detalhe, "alvo_intocado": True})

positivo("positivo_limpo", alvo_v16())
positivo("positivo_anexar_target_existente",
         alvo_v16(com_target_existente=True))
PNG1 = ("data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJ"
        "AAAAC0lEQVR4nGNgAAIAAAUAAXpeqz8AAAAASUVORK5CYII=")
JPG1 = "data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/2wBDAQkJCQwLDBgNDRgyIRwhMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjIyMjL/wAARCAABAAEDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD5/ooooA//2Q=="
def _chunk(tipo, dados):
    c = struct.pack(">I", len(dados)) + tipo + dados
    return c + struct.pack(">I", binascii.crc32(tipo + dados) & 0xFFFFFFFF)
def _seg(marcador, dados):
    return b"\xff" + bytes([marcador]) + struct.pack(">H", len(dados) + 2) \
        + dados
_png = base64.b64decode(PNG1.split(",", 1)[1])
_jpg = base64.b64decode(JPG1.split(",", 1)[1])
def _tiff_entry(tag, tipo, n, valor4):
    return struct.pack("<HHI", tag, tipo, n) + valor4
# TIFF legitimo recursivo: IFD0 3 entradas ordenadas (SHORT inline +
# ASCII offset cabendo terminada em NUL + ponteiro Exif 0x8769 LONG)
# + next-IFD com 1 entrada + sub-IFD Exif com ExifVersion, sem ciclo.
# Layout: IFD0@8 (42B) IFD1@50 (18B) sub@68 (18B) desc@86.
_desc = b"Hibana\x00\x00"
_ifd0 = struct.pack("<H", 3) \
    + _tiff_entry(0x0100, 3, 1, struct.pack("<H", 1) + b"\x00\x00") \
    + _tiff_entry(0x010e, 2, 8, struct.pack("<I", 86)) \
    + _tiff_entry(0x8769, 4, 1, struct.pack("<I", 68)) \
    + struct.pack("<I", 50)
_ifd1 = struct.pack("<H", 1) \
    + _tiff_entry(0x0100, 3, 1, struct.pack("<H", 1) + b"\x00\x00") \
    + struct.pack("<I", 0)
_sub = struct.pack("<H", 1) \
    + _tiff_entry(0x9000, 7, 4, b"0232") + struct.pack("<I", 0)
_TIFF_LEGIT = b"II*\x00\x08\x00\x00\x00" + _ifd0 + _ifd1 + _sub + _desc
_png_legit = _png[:33] + _chunk(b"gAMA", struct.pack(">I", 45455)) \
    + _chunk(b"sRGB", b"\x00") \
    + _chunk(b"pHYs", struct.pack(">IIB", 2835, 2835, 1)) \
    + _chunk(b"eXIf", _TIFF_LEGIT) \
    + _chunk(b"oFFs", struct.pack(">iiB", 0, 0, 0)) \
    + _chunk(b"sCAL", b"\x011.5\x002") \
    + _chunk(b"pCAL", b"cal\x00" + struct.pack(">iiBB", 0, 255, 0, 2)
             + b"unit\x001.0\x000.0") \
    + _chunk(b"tIME", struct.pack(">HBBBBB", 2024, 2, 29, 0, 0, 0)) \
    + _chunk(b"sPLT", b"pal\x00\x08"
             + bytes([0, 0, 0, 255, 0, 9, 255, 255, 255, 255, 0, 1])) \
    + _chunk(b"tEXt", b"Comment\x00legitimo") \
    + _chunk(b"abCd", b"xx") + _png[33:]
def _actl(n=2, plays=0):
    return _chunk(b"acTL", struct.pack(">II", n, plays))
def _fctl(seq=0, w=1, h=1, x=0, y=0, dn=1, dd=30, disp=0, blend=0):
    return _chunk(b"fcTL", struct.pack(">IIIIIHHBB", seq, w, h, x, y,
                                       dn, dd, disp, blend))
def _fdat(seq=0, cru=b"\x00\x00\x00\x00\x00"):
    return _chunk(b"fdAT", struct.pack(">I", seq) + zlib.compress(cru))
_SIG = b"\x89PNG\r\n\x1a\n"
_IEND = _chunk(b"IEND", b"")
def _ihdr(w, h, bd, ct, inter=0):
    return _chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, bd, ct, 0, 0, inter))
def _idat(cru):
    return _chunk(b"IDAT", zlib.compress(cru))
def _png_custom(w=1, h=1, bd=8, ct=6, pre=b"", cru=None, inter=0, post=b""):
    if cru is None:
        canais = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ct]
        linha = 1 + (w * canais * bd + 7) // 8
        cru = b"".join(b"\x00" + b"\x00" * (linha - 1) for _ in range(h))
    return _SIG + _ihdr(w, h, bd, ct, inter) + pre + _idat(cru) + post + _IEND
_mdcv = _chunk(b"mDCV", struct.pack(
    ">8H2I", 34000, 16000, 13250, 34500, 7500, 3000, 15635, 16450,
    10000000, 50))
_png_apng_legit = _png_custom(
    pre=_chunk(b"cICP", bytes([1, 13, 0, 1])) + _mdcv
    + _chunk(b"cLLI", struct.pack(">II", 10000000, 4000000))
    + _actl(2) + _fctl(0),
    post=_fctl(1) + _fdat(2))
# Perfil ICC legitimo mntr completo: cabecalho mntr/RGB/XYZ intent0
# D50, tags obrigatorias com interior valido (desc/cprt/wtpt/rXYZ/
# gXYZ/bXYZ/rTRC/gTRC/bTRC), em 2 segmentos no JPEG legitimo.
def _xyz(x, y, z):
    return b"XYZ \x00\x00\x00\x00" + struct.pack(
        ">III", int(x*65536), int(y*65536), int(z*65536))
_CURV = b"curv\x00\x00\x00\x00" + struct.pack(">IHH", 2, 0, 65535)
_DESC_OK = (b"desc\x00\x00\x00\x00" + struct.pack(">I", 7)
            + b"Hibana\x00" + struct.pack(">II", 0, 0)
            + struct.pack(">HB", 0, 0) + b"\x00" * 70)
_TEXT_OK = b"text\x00\x00\x00\x00Hibana\x00\x00"
def _icc_tags(desc=_DESC_OK, cprt=_TEXT_OK, wtpt=None, rtrc=_CURV):
    if wtpt is None:
        wtpt = _xyz(0.9642, 1.0, 0.8249)
    return ((b"desc", desc), (b"cprt", cprt), (b"wtpt", wtpt),
            (b"rXYZ", _xyz(0.436065, 0.222488, 0.013916)),
            (b"gXYZ", _xyz(0.385147, 0.716873, 0.097076)),
            (b"bXYZ", _xyz(0.143066, 0.060608, 0.714096)),
            (b"rTRC", rtrc), (b"gTRC", _CURV), (b"bTRC", _CURV))
def _icc_legit(tags=None):
    if tags is None:
        tags = _icc_tags()
    hdr = bytearray(128)
    hdr[8:12] = bytes([4, 0x30, 0, 0]); hdr[12:16] = b"mntr"
    hdr[16:20] = b"RGB "; hdr[20:24] = b"XYZ "
    struct.pack_into(">6H", hdr, 24, 2024, 1, 1, 0, 0, 0)
    hdr[36:40] = b"acsp"
    struct.pack_into(">III", hdr, 68, 0x0000F6D6, 0x00010000, 0x0000D32D)
    body = struct.pack(">I", len(tags))
    off = 128 + 4 + 12 * len(tags); datas = b""
    for sig, data in tags:
        body += sig + struct.pack(">II", off, len(data))
        datas += data; off += len(data)
    struct.pack_into(">I", hdr, 0, 128 + len(body) + len(datas))
    return bytes(hdr) + body + datas
_icc = _icc_legit()
_icc_incompleto = _icc_legit(((b"desc", _DESC_OK), (b"cprt", _TEXT_OK)))
_app0_tam = struct.unpack(">H", _jpg[4:6])[0]
_fim_app0 = 2 + 2 + _app0_tam
_XMP_GUID = b"0123456789ABCDEF0123456789ABCDEF"
_XMP_EXT_PAYLOAD = b"<x:xmpmeta xmlns:x='adobe:ns:meta/'/>"
_jpg_legit = _jpg[:2] + _seg(0xFE, b"comentario legitimo") \
    + _seg(0xEE, b"Adobe" + bytes([0, 100, 0, 0, 0, 0, 1])) \
    + _seg(0xE2, b"ICC_PROFILE\x00\x01\x02" + _icc[:len(_icc)//2]) \
    + _seg(0xE2, b"ICC_PROFILE\x00\x02\x02" + _icc[len(_icc)//2:]) \
    + _seg(0xE1, b"Exif\x00\x00" + _TIFF_LEGIT) \
    + _seg(0xE1, b"http://ns.adobe.com/xap/1.0/\x00"
           b"<x:xmpmeta xmlns:x='adobe:ns:meta/'>"
           b"<rdf:RDF xmlns:rdf='http://www.w3.org/1999/02/22-rdf-syntax-ns#' "
           b"xmlns:xmpNote='http://ns.adobe.com/xmp/note/'>"
           b"<rdf:Description rdf:about='' xmpNote:HasExtendedXMP='"
           + _XMP_GUID + b"'/></rdf:RDF></x:xmpmeta>") \
    + _seg(0xE1, b"http://ns.adobe.com/xmp/extension/\x00" + _XMP_GUID
           + struct.pack(">II", len(_XMP_EXT_PAYLOAD), 0)
           + _XMP_EXT_PAYLOAD) \
    + _jpg[2:_fim_app0] \
    + _seg(0xE0, b"JFXX\x00\x10" + _jpg) \
    + _jpg[_fim_app0:]
def _img_both(a, d13, d16, uri, mime):
    for cena, campo, decl, chave in (
            (a["cena13"], "imagens_todas", d13, "cena13_esperada"),
            (a["cena16"], "images_todas", d16, "cena16_esperada")):
        for tgt in (cena, decl[chave]):
            tgt[campo][0].update(uri=uri, bufferView=None, mimeType=mime)
_png_iccp_legit = _png_custom(
    pre=_chunk(b"gAMA", struct.pack(">I", 45455))
    + _chunk(b"iCCP", b"icc\x00\x00" + zlib.compress(_icc)))
for rotulo, bruto, mime in (("png_ancilares_legitimos", _png_legit,
                             "image/png"),
                            ("png_apng_cicp_legitimo", _png_apng_legit,
                             "image/png"),
                            ("png_iccp_legitimo", _png_iccp_legit,
                             "image/png"),
                            ("jpeg_app_legitimo", _jpg_legit, "image/jpeg")):
    uri = f"data:{mime};base64," + base64.b64encode(bruto).decode()
    a = alvo_v16()
    for cena, campo in (("cena13", "imagens_todas"),
                        ("cena16", "images_todas")):
        a[cena][campo][0].update(uri=uri, bufferView=None, mimeType=mime)
    d13 = decl13_padrao(a)
    d13["cena13_esperada"]["imagens_todas"][0].update(
        uri=uri, bufferView=None, mimeType=mime)
    d13["preservar_cena13"] = ["imagens_todas"]
    d16 = decl16_padrao(a)
    d16["cena16_esperada"]["images_todas"][0].update(
        uri=uri, bufferView=None, mimeType=mime)
    d16["preservar_cena16"] = ["images_todas"]
    positivo(f"positivo_imagem_{rotulo}", a, decl13=d13, decl16=d16)
# Textura/resto/no divergentes legitimos com folhas de elemento.
a = alvo_v16()
prim(a, "eyes.002")["textura"]["imagem_sha256"] = "a"*64
prim(a, "skin.lips")["material_resto"]["roughnessFactor"] = 0.72
a["meshes"][0]["no"]["transform"]["scale"] = [1.02, 1.02, 1.02]
tex = copy.deepcopy(ESP_TEX); tex["eyes.002"]["imagem_sha256"] = "a"*64
resto = copy.deepcopy(ESP_RESTO); resto["skin.lips"]["roughnessFactor"] = 0.72
no = copy.deepcopy(ESP_NO); no["transform"]["scale"] = [1.02, 1.02, 1.02]
d27 = declaracao_padrao(a)
d27["preservar_folhas27"] = ["textura:eyes.002.imagem_sha256",
                             "resto:skin.lips.roughnessFactor"] + \
    [f"no.transform.scale[{i}]" for i in range(3)]
positivo("positivo_textura_resto_no_folhas_elemento", a, decl27=d27,
         kw=dict(texturas_esperadas=tex, resto_esperado=resto,
                 no_esperado=no))
a = alvo_v16(); a["nao_head_sha256"]["body.006"] = "c"*64
nh = copy.deepcopy(ESP_NAO_HEAD); nh["body.006"] = "c"*64
d27 = declaracao_padrao(a)
d27["preservar_folhas27"] = ["nao_head.body.006"]
positivo("positivo_nao_head_folha_exata", a, decl27=d27,
         kw=dict(nao_head_esperado=nh))
a = alvo_v16()
a["cena14"]["nos_todos"][0]["extras"] = {}
a["cena16"]["images_todas"][0]["extras"] = {}
d14 = decl14_padrao(a)
d14["cena14_esperada"]["nos_todos"][0]["extras"] = {}
d16 = decl16_padrao(a)
d16["cena16_esperada"]["images_todas"][0]["extras"] = {}
positivo("positivo_extras_vazios_iguais_ausentes", a, decl14=d14, decl16=d16)
a = alvo_v16()
a["cena14"]["meshes_todos"][head_i]["name"] = "cabeca_declarada"
a["cena13"]["meshes_nomes_todos"][head_i] = "cabeca_declarada"
a["cena9"]["mesh_nome"] = "cabeca_declarada"
d9 = decl9_padrao(a); d9["cena9_esperada"]["mesh_nome"] = "cabeca_declarada"
d10 = decl10_padrao(a); d10["preservar_cena9"] = ["mesh_nome"]
d13 = decl13_padrao(a)
d13["cena13_esperada"]["meshes_nomes_todos"][head_i] = "cabeca_declarada"
d13["preservar_cena13"] = ["meshes_nomes_todos"]
d14 = decl14_padrao(a)
d14["cena14_esperada"]["meshes_todos"][head_i]["name"] = "cabeca_declarada"
d14["preservar_cena14"] = ["meshes_todos"]
positivo("positivo_head_renomeada_dose_zero", a, decl9=d9, decl10=d10,
         decl13=d13, decl14=d14)
a = alvo_v16()
a["cena14"]["meshes_todos"][head_i]["extras"]["x"] = 1
a["cena9"]["mesh_extras_alem_targetNames"] = {"x": 1}
d9 = decl9_padrao(a)
d9["cena9_esperada"]["mesh_extras_alem_targetNames"] = {"x": 1}
d10 = decl10_padrao(a); d10["preservar_cena9"] = ["mesh_extras_alem_targetNames"]
d14 = decl14_padrao(a)
d14["cena14_esperada"]["meshes_todos"][head_i]["extras"]["x"] = 1
d14["preservar_cena14"] = ["meshes_todos"]
positivo("positivo_head_extras_alem_consistente_cena9_cena14", a, decl9=d9,
         decl10=d10, decl14=d14)
a = alvo_v16()
pai = a["cena12"]["nos_indices"]["ArmatureHibana"]
a["cena14"]["nos_todos"][pai]["children"] = \
    a["cena14"]["nos_todos"][pai]["children"][:-1]
a["cena12"]["children_head_pai"]["ArmatureHibana"] = \
    a["cena12"]["children_head_pai"]["ArmatureHibana"][:-1]
d12 = decl12_padrao(a)
d12["cena12_esperada"]["children_head_pai"]["ArmatureHibana"] = \
    d12["cena12_esperada"]["children_head_pai"]["ArmatureHibana"][:-1]
d12["preservar_cena12"] = ["children_head_pai"]
d14 = decl14_padrao(a)
d14["cena14_esperada"]["nos_todos"][pai]["children"] = \
    d14["cena14_esperada"]["nos_todos"][pai]["children"][:-1]
d14["preservar_cena14"] = ["nos_todos"]
positivo("positivo_children_pai_consistente_cena12_cena14", a, decl12=d12,
         decl14=d14)
a = alvo_v16()
a["cena14"]["skins_todas"][0]["name"] = "skin_declarada"
a["cena9"]["skin_nome"] = "skin_declarada"
d9 = decl9_padrao(a); d9["cena9_esperada"]["skin_nome"] = "skin_declarada"
d10 = decl10_padrao(a); d10["preservar_cena9"] = ["skin_nome"]
d14 = decl14_padrao(a)
d14["cena14_esperada"]["skins_todas"][0]["name"] = "skin_declarada"
d14["preservar_cena14"] = ["skins_todas"]
positivo("positivo_skin_nome_consistente_cena9_cena14", a, decl9=d9,
         decl10=d10, decl14=d14)

# Furos: TIFF count/float/enums/versao/DateTime/sobreposicao, ICC
# flags/atributos/obrigatorias/tipo/interior, XMP extensao e DQT
# duplicado alem da v26 (sonda previa descartou os ja fechados).
def _tiff1(entry, extra=b""):
    return b"II*\x00\x08\x00\x00\x00\x01\x00" + entry \
        + struct.pack("<I", 0) + extra
def _tiffN(entries, extra=b""):
    return (b"II*\x00\x08\x00\x00\x00" + struct.pack("<H", len(entries))
            + b"".join(entries) + struct.pack("<I", 0) + extra)
def _tiff_exif(sub_entries, extra=b""):
    sub = struct.pack("<H", len(sub_entries)) + b"".join(sub_entries) \
        + struct.pack("<I", 0)
    return _tiff1(_tiff_entry(0x8769, 4, 1, struct.pack("<I", 26)),
                  sub + extra)
def _icc_mut(off, val):
    p = bytearray(_icc); p[off:off+len(val)] = val; return bytes(p)
def _jpg_icc(perfil):
    return _jpg[:2] + _seg(0xE2, b"ICC_PROFILE\x00\x01\x01" + perfil) \
        + _jpg[2:]
def _xmp(corpo, extra=b""):
    return _jpg[:2] + _seg(
        0xE1, b"http://ns.adobe.com/xap/1.0/\x00" + corpo) + extra + _jpg[2:]
_XMP_EXT_MAIN = (b"<x:xmpmeta xmlns:x='adobe:ns:meta/'>"
    b"<rdf:RDF xmlns:rdf='http://www.w3.org/1999/02/22-rdf-syntax-ns#' "
    b"xmlns:xmpNote='http://ns.adobe.com/xmp/note/'>"
    b"<rdf:Description rdf:about='' xmpNote:HasExtendedXMP='"
    + b"A" * 32 + b"'/></rdf:RDF></x:xmpmeta>")
def _xmp_ext(guid, total, offset, corpo=b"<foo/>"):
    return _seg(0xE1, b"http://ns.adobe.com/xmp/extension/\x00" + guid
                + struct.pack(">II", total, offset) + corpo)
def _short(tag, val):
    return _tiff_entry(tag, 3, 1, struct.pack("<H", val) + b"\x00\x00")
for nome, bruto, mime in (
        ("png_tiff_float_nan",
         _png_custom(pre=_chunk(b"eXIf", _tiff1(
             _tiff_entry(0xC001, 11, 1,
                         struct.pack("<f", float("nan")))))), "image/png"),
        ("png_tiff_double_inf",
         _png_custom(pre=_chunk(b"eXIf", _tiff1(
             _tiff_entry(0xC001, 12, 1, struct.pack("<I", 26)),
             struct.pack("<d", float("inf"))))), "image/png"),
        ("png_tiff_count_zero",
         _png_custom(pre=_chunk(b"eXIf", _tiff1(
             _tiff_entry(0x0100, 3, 0, b"\x00\x00\x00\x00")))),
         "image/png"),
        ("png_tiff_valores_sobrepostos_parciais",
         _png_custom(pre=_chunk(b"eXIf", _tiffN(
             [_tiff_entry(0x010e, 2, 8, struct.pack("<I", 38)),
              _tiff_entry(0x010f, 2, 8, struct.pack("<I", 42))],
             b"abcd\x00\x00\x00\x00efg\x00"))), "image/png"),
        ("png_tiff_exifversion_9999",
         _png_custom(pre=_chunk(b"eXIf", _tiff_exif([
             _tiff_entry(0x9000, 7, 4, b"9999")]))), "image/png"),
        ("png_tiff_colorspace_999",
         _png_custom(pre=_chunk(b"eXIf", _tiff_exif([
             _short(0xA001, 999)]))), "image/png"),
        ("png_tiff_photometric_999",
         _png_custom(pre=_chunk(b"eXIf", _tiff1(_short(0x0106, 999)))),
         "image/png"),
        ("png_tiff_compression_9999",
         _png_custom(pre=_chunk(b"eXIf", _tiff1(_short(0x0103, 9999)))),
         "image/png"),
        ("png_tiff_orientation_9",
         _png_custom(pre=_chunk(b"eXIf", _tiff1(_short(0x0112, 9)))),
         "image/png"),
        ("png_tiff_resolutionunit_9",
         _png_custom(pre=_chunk(b"eXIf", _tiff1(_short(0x0128, 9)))),
         "image/png"),
        ("png_tiff_exif_sensingmethod_999",
         _png_custom(pre=_chunk(b"eXIf", _tiff_exif([
             _short(0xA217, 999)]))), "image/png"),
        ("png_tiff_exif_componentsconfig_lixo",
         _png_custom(pre=_chunk(b"eXIf", _tiff_exif([
             _tiff_entry(0x9101, 7, 4, b"\x09\x09\x09\x09")]))),
         "image/png"),
        ("png_tiff_datetime_lixo",
         _png_custom(pre=_chunk(b"eXIf", _tiff1(
             _tiff_entry(0x0132, 2, 20, struct.pack("<I", 26)),
             b"9999:99:99 99:99:99\x00"))), "image/png"),
        ("png_tiff_exif_datetimeoriginal_lixo",
         _png_custom(pre=_chunk(b"eXIf", _tiff_exif(
             [_tiff_entry(0x9003, 2, 20, struct.pack("<I", 44))],
             b"9999:99:99 99:99:99\x00"))), "image/png"),
        ("jpeg_icc_flags_reservados",
         _jpg_icc(_icc_mut(44, b"\xff\xff\xff\xff")), "image/jpeg"),
        ("jpeg_icc_atributos_reservados",
         _jpg_icc(_icc_mut(56, b"\xff\xff\xff\xff")), "image/jpeg"),
        ("jpeg_icc_mntr_sem_obrigatorias",
         _jpg_icc(_icc_incompleto), "image/jpeg"),
        ("jpeg_icc_desc_interior_lixo",
         _jpg_icc(_icc_legit(_icc_tags(
             desc=b"desc\x00\x00\x00\x00XXXX"))), "image/jpeg"),
        ("jpeg_icc_text_sem_nul",
         _jpg_icc(_icc_legit(_icc_tags(
             cprt=b"text\x00\x00\x00\x00abcd"))), "image/jpeg"),
        ("jpeg_icc_curv_count_lixo",
         _jpg_icc(_icc_legit(_icc_tags(
             rtrc=b"curv\x00\x00\x00\x00" + struct.pack(">I", 999)))),
         "image/jpeg"),
        ("jpeg_icc_curv_gamma_zero",
         _jpg_icc(_icc_legit(_icc_tags(
             rtrc=b"curv\x00\x00\x00\x00"
             + struct.pack(">IH", 1, 0) + b"\x00\x00"))), "image/jpeg"),
        ("jpeg_icc_xyz_truncado",
         _jpg_icc(_icc_legit(_icc_tags(
             wtpt=b"XYZ \x00\x00\x00\x00\x00\x00\x00\x00"))),
         "image/jpeg"),
        ("jpeg_icc_xyz_negativo",
         _jpg_icc(_icc_legit(_icc_tags(
             wtpt=b"XYZ \x00\x00\x00\x00"
             + struct.pack(">iii", -65536, 65536, 0)))), "image/jpeg"),
        ("jpeg_icc_wtpt_tipo_text",
         _jpg_icc(_icc_legit(_icc_tags(
             wtpt=b"text\x00\x00\x00\x00abcd"))), "image/jpeg"),
        ("jpeg_xmp_ext_guid_divergente",
         _xmp(_XMP_EXT_MAIN, _xmp_ext(b"B" * 32, 6, 0)), "image/jpeg"),
        ("jpeg_xmp_ext_total_errado",
         _xmp(_XMP_EXT_MAIN, _xmp_ext(b"A" * 32, 9999, 0)), "image/jpeg"),
        ("jpeg_xmp_ext_offset_errado",
         _xmp(_XMP_EXT_MAIN, _xmp_ext(b"A" * 32, 6, 500)), "image/jpeg"),
        ("jpeg_xmp_main_declara_sem_extensao",
         _xmp(_XMP_EXT_MAIN), "image/jpeg"),
        ("jpeg_xmp_hasextended_naohex",
         _xmp(b"<x:xmpmeta xmlns:x='adobe:ns:meta/'>"
              b"<rdf:RDF xmlns:rdf='http://www.w3.org/1999/02/22-rdf-syntax-ns#' "
              b"xmlns:xmpNote='http://ns.adobe.com/xmp/note/'>"
              b"<rdf:Description rdf:about='' "
              b"xmpNote:HasExtendedXMP='ZZZ'/>"
              b"</rdf:RDF></x:xmpmeta>"), "image/jpeg"),
        ("jpeg_dqt_id_duplicado",
         _jpg[:20] + _seg(0xDB, b"\x00" + bytes([16] * 64)) + _jpg[20:],
         "image/jpeg"),
):
    uri = f"data:{mime};base64," + base64.b64encode(bruto).decode()
    def mut(a, d8, d9, d10, d11, d12, d13, d14, d15, d16, d17, d18, d19,
            d21, d22, d23, d26, d27, kw, uri=uri, mime=mime):
        _img_both(a, d13, d16, uri, mime)
    furo(nome, mut, "DECLARACAO_INVALIDA_V27")
def b_folha(a, d8, d9, d10, d11, d12, d13, d14, d15, d16, d17, d18, d19,
            d21, d22, d23, d26, d27, kw):
    a["cena16"]["images_todas"][0]["name"] = "imagem_declarada"
    a["cena13"]["imagens_todas"][0]["name"] = "imagem_declarada"
    d16["cena16_esperada"]["images_todas"][0]["name"] = "imagem_declarada"
    d13["cena13_esperada"]["imagens_todas"][0]["name"] = "imagem_declarada"
furo("folha27_elemento_a_menos", b_folha,
     "DIVERGENCIA_SEM_PRESERVAR_FOLHA_V27", folha_a_menos=True)
aplicar_v26sub(alvo_v16(), declaracao_v26=decl26sub_padrao(alvo_v16()))
a26 = alvo_v16()
a26["cena16"]["images_todas"][0]["name"] = "trocada"
a26["cena13"]["imagens_todas"][0]["name"] = "trocada"
antes = estado(a26)
try:
    aplicar_v27(a26, declaracao_v26=decl26sub_padrao(a26), declaracao_v27=None)
    raise AssertionError("sem declaracao v27 devia abortar")
except Aborto as e:
    assert e.codigo == "DECLARACAO_AUSENTE_V27" and estado(a26) == antes
    casos.append({"caso": "sem_declaracao_v27",
                  "tipo": "furo_v26_fechado_v27",
                  "v26_resultado": "APLICADO_SIMULADO",
                  "v27_resultado": "ABORTO", "v27_codigo": e.codigo,
                  "detalhe": e.detalhe, "alvo_intocado": True})

def regressao(nome, mut, codigo):
    a26 = alvo_v16(); mut(a26); antes = estado(a26)
    try:
        aplicar_v27(a26, declaracao_v26=decl26sub_padrao(a26),
                    declaracao_v27=declaracao_padrao(a26))
        raise AssertionError(f"{nome}: devia abortar {codigo}")
    except (Aborto, AbortoV26, AbortoV23, AbortoV22, AbortoV21, AbortoV19,
            AbortoV18, AbortoV17, AbortoV16, AbortoV15, AbortoV14, AbortoV13,
            AbortoV12, AbortoV11, AbortoV10, AbortoV9, AbortoV8, AbortoV7,
            AbortoV6) as e:
        assert e.codigo == codigo and estado(a26) == antes, (nome, e.codigo)
        casos.append({"caso": nome, "tipo": "regressao_aborto_herdado",
                      "v27_resultado": "ABORTO", "v27_codigo": e.codigo,
                      "detalhe": e.detalhe, "alvo_intocado": True})
regressao("alvo_nao_fechado_depois_unificado",
          lambda a: a.update(fechado=False), "ALVO_NAO_FECHADO")
regressao("dose_weights_no_head_v8",
          lambda a: a["cena"].update(head_node_weights=[0.75, 0.5]),
          "DOSE_NO_HEAD")
regressao("normal_texture_sem_declaracao_v8",
          lambda a: prim(a, "eyes.002")["slots_textura"].update(
              normalTexture={"index": 3, "texCoord": 0, "scale": 2.0}),
          "SLOT_TEXTURA_DIVERGENTE")
regressao("cor_tintada_sem_declaracao_v8",
          lambda a: prim(a, "skin.face.003.vc").update(
              color=prim(a, "skin.face.003.vc")["color"]
              * np.array([0.8, 0.7, 0.6, 1.0])),
          "COLOR_DIVERGENTE")

coord = fontes["coordenacao_por_hash"]
resumo = {"positivos_v27": sum(c["tipo"] == "positivo_v27" for c in casos),
          "furos_v26_provados_e_fechados": sum(
              c["tipo"] == "furo_v26_fechado_v27" for c in casos),
          "abortos_regressao_herdados": sum(
              c["tipo"] == "regressao_aborto_herdado" for c in casos),
          "combos_max_local_mm": {k: v["max_local_mm"] for k, v in
                                  receita["combos_previsao"].items()}}
CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
            "pose/enquadramento do vídeo ou declarar sem equivalente "
            "direto; print isolado não basta; portão `max_local`; "
            "Lucas/PC/S25 portão final.")
pre = {"schema": "preflight-receita-rosto/23",
       "produto": "ROSE/Hibana 0.0.10 (nao 0.1 anunciado, nao 0.2)",
       "estado": "scratch, sem integracao/commit/push, dose NAO presumida; "
                 "Lucas decide A/B/C/D/E e pesos L/P (Q13-Q15)",
       "clausula_validacao": CLAUSULA,
       "receita_v26_sha256": sha(V26/"out/receita_v26.json"),
       "build_v26_sha256": sha(V26/"build.py"),
       "fonte_E_sha256": receita["fonte_E"]["sha256"],
       "coordenacao_por_hash": coord,
       "godot_processos_no_snapshot": fontes["godot_processos_no_snapshot"],
       "pacote_fechado_compativel": fontes["pacote_fechado_compativel"],
       "fila_godot_livre": fontes["fila_godot_livre"],
       "re_render_frontal_perfil_tresquartos": "NAO nesta rodada: snapshot "
         "unico cabelo-depois17/corpo-unificado-v11 sem DONE com hash do "
         "checkpoint+manifesto conferivel+GLB unico de origem declarada+"
         "folha propria e/ou fila Godot ocupada; nenhum Godot, sem avanco "
         "visual, sem folha antiga reusada como entrega nova, 0 folhas; "
         "re-render futuro: rosto inteiro afastado legivel frontal/perfil/"
         "3-4 com contexto do tronco, sem roupa de verdade para julgamento "
         "com body_010 oculto somente excecao declarada/rotulada (hide "
         "normativo dress_001*+panties_001*, body_010* nunca normativo), "
         "V30 mesma pose/enquadramento ou sem equivalente direto "
         "declarado, render que nao mostra o rosto inteiro em angulo "
         "legivel nao conta, close apenas complemento",
       "cena16_esperada": CENA16_ESP,
       "casos": casos, "resumo": resumo}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/preflight.json").write_text(
    json.dumps(pre, indent=1, ensure_ascii=False)+"\n")
rec27 = json.loads((V26/"out/receita_v26.json").read_text())
rec27["schema"] = "receita-transplante-rosto/24-preflight-v27"
rec27["preflight_v27"] = {
  "guarda": "build.py desta frente: preflight_v27() = preflight_v26() "
            "inteiro (folha v26 derivada das declaracoes para a "
            "subjacente; preservar_folhas26 tem de vir vazia) + "
            "preservar por FOLHA DE ELEMENTO exata v27 (elemento a "
            "menos aborta, a mais aborta) + residuos de imagem data uri "
            "nas duas representacoes cena13/cena16: TIFF eXIf/Exif "
            "count nao-zero, FLOAT/DOUBLE finito, enums semanticos e "
            "versoes Exif/FlashPix conhecidos, FileSource/SceneType/"
            "ComponentsConfiguration validos, DateTime formato/"
            "calendario, valores sem sobreposicao parcial entre si; "
            "ICC no APP2 JPEG e no iCCP PNG flags/atributos sem bits "
            "reservados, mntr com tags obrigatorias, tipo compativel "
            "com a assinatura, interior desc/text/curv/XYZ coerente; "
            "XMP extensao GUID/total/offset coerentes com o "
            "HasExtendedXMP (GUID 32 hex, declarado exige extensao); "
            "JPEG DQT id unico; declaracao_v27 obrigatoria e completa; "
            "aborto nao muta o alvo",
  "clausula_validacao": CLAUSULA,
  "furos_v26_fechados": [c["caso"] for c in casos
                         if c["tipo"] == "furo_v26_fechado_v27"],
  "cena16_esperada": CENA16_ESP,
  "contrato_integrador": "mapear do GLB real para o modelo TODOS os campos "
    "v6-v27 (incl. cena14/cena15/cena16 todos, semantica interior "
    "completa e representacoes redundantes concordando entre cenas "
    "antigas e novas) ou abortar, nunca presumir; divergencia declarada "
    "so com preservar por subcampo E preservar_folhas27 nomeando cada "
    "folha de elemento divergente exatamente, nos dois lados de cada "
    "representacao redundante; imagem data uri so PNG/JPEG "
    "semanticamente decodificavel (spec completa incl. APNG/cICP/mDCV/"
    "cLLI, interior de chunks/tabelas/TIFF recursivo/ICC/XMP semantico, "
    "referencias resolvidas e entropia JPEG baseline decodificavel MCU "
    "a MCU, nao so estrutura); limites fail-closed: iTXt aborta na "
    "subjacente v21 (parser dela), entropia progressiva fora do modelo, "
    "altura JPEG 0/DNL aborta, cLLI zero e desconhecido valido (nao "
    "abortar); weights da mesh/no head (pelo indice) sempre zero no "
    "declarado, qualquer que seja o nome da mesh; declaracao com "
    "interior malformado/semantica invalida aborta; tol_pos_mm fixo "
    "0,05; so aplicar sobre pacote FECHADO compativel por hash; pesos "
    "novos 0/0; verificar max_local da tabela, olhos/cabelo 0,0, H16 "
    "disp0, campos v8-v27 e nao-head byte-iguais; render "
    "frontal/perfil/3-4 afastado rosto inteiro sem roupa body_010 "
    "oculto somente excecao declarada/rotulada, V30 mesma pose/sem "
    "equivalente, close apenas complemento",
  "coordenacao_por_hash": coord}
(BASE/"out/receita_v27.json").write_text(
    json.dumps(rec27, indent=1, ensure_ascii=False)+"\n")
(BASE/"out/metricas.json").write_text(json.dumps(
  {"combos": receita["combos_previsao"], "prims": receita["prims"],
   "normal_max_por_material": NORMAL_MAX, "cena16_esperada": CENA16_ESP,
   "olhos_delta_mm": [0.0, 0.0], "cabelo_head_delta_mm": [0.0, 0.0],
   "h16_disp_mm": 0.0, "casos_resumo": resumo},
  indent=1, ensure_ascii=False)+"\n")
print("preflight v27 ok:", resumo, flush=True)
for c in casos:
    print(" ", c["caso"], c["tipo"], c.get("v27_codigo") or c.get("resultado"))
