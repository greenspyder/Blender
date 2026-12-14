#!/usr/bin/env python3
"""02_snapshot_offline v41: (1) UM snapshot real NOVO (decisao da frente,
sem polling/re-checagem para liberar; bloqueado = exit2 da guarda);
(2) testes sinteticos do endurecimento v41 em tmp (alfa correto:
tRNS paleta/cinza/RGB/16-bit-cru, tRNS malformado invalida,
estatisticas nao-branca so sobre opacos -- transparente nao infla;
+ regressao v40 nao-branca e v39/v38/v37) -- nao toca no trio real
nem em Godot. Saidas: out/snapshot_v41.json,
out/testes_snapshot_v41.json, out/contrato_render_v41.json."""
import hashlib, json, os, struct, sys, tempfile, zlib
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "scripts"))
import guarda_snapshot_v41 as G

CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
            "pose/enquadramento do vídeo ou declarar sem equivalente "
            "direto; print isolado não basta; portão `max_local`; "
            "Lucas/PC/S25 portão final.")
LIVRE = lambda: (0, [])

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def chunk(tipo, dados):
    return (struct.pack(">I", len(dados)) + tipo + dados
            + struct.pack(">I", zlib.crc32(tipo + dados) & 0xFFFFFFFF))

def _monta(w, h, bit_depth, color_type, raw, interlace=0, plte=None,
           trns=None, trns_apos_idat=False, trns_duplicado=False,
           trns_antes_plte=False):
    ihdr = struct.pack(">IIBBBBB", w, h, bit_depth, color_type,
                       0, 0, interlace)
    partes = [G.PNG_SIG, chunk(b"IHDR", ihdr)]
    if trns is not None and trns_antes_plte:
        partes.append(chunk(b"tRNS", trns))
    if plte is not None:
        partes.append(chunk(b"PLTE", plte))
    if trns is not None and not trns_antes_plte and not trns_apos_idat:
        partes.append(chunk(b"tRNS", trns))
        if trns_duplicado:
            partes.append(chunk(b"tRNS", trns))
    partes.append(chunk(b"IDAT", zlib.compress(raw)))
    if trns is not None and trns_apos_idat:
        partes.append(chunk(b"tRNS", trns))
    partes.append(chunk(b"IEND", b""))
    return b"".join(partes)

def _grad(x, y):
    return (x * 4 % 256, y * 5 % 256, (x + y) * 3 % 256)

def png_minimo(w=64, h=48):
    """Folha sintetica NAO-branca (gradiente RGB8); a solida 4x3 da
    v39 agora bloqueia -- ver testes novos v40."""
    raw = b"".join(b"\x00" + b"".join(bytes(_grad(x, y))
                                      for x in range(w))
                   for y in range(h))
    return _monta(w, h, 8, 2, raw)

def png_raw(raw, w=4, h=3):
    return _monta(w, h, 8, 2, raw)

def png_solida(w=64, h=48, cor=(0, 0, 0), um_pixel=False):
    linhas = []
    for y in range(h):
        linha = b"".join(bytes(cor) for _ in range(w))
        if um_pixel and y == 0:
            linha = bytes((255, 255, 255)) + linha[3:]
        linhas.append(b"\x00" + linha)
    return _monta(w, h, 8, 2, b"".join(linhas))

def png_transparente(w=64, h=48):
    raw = b"".join(b"\x00" + b"".join(bytes(_grad(x, y) + (0,))
                                      for x in range(w))
                   for y in range(h))
    return _monta(w, h, 8, 6, raw)

def _filtrar(filtro, cur, prev, bpp=3):
    out = bytearray(len(cur))
    for i, v in enumerate(cur):
        esq = cur[i - bpp] if i >= bpp else 0
        sup, sup_esq = prev[i], (prev[i - bpp] if i >= bpp else 0)
        pred = (0, esq, sup, (esq + sup) >> 1,
                G._paeth(esq, sup, sup_esq))[filtro]
        out[i] = (v - pred) & 0xFF
    return bytes([filtro]) + bytes(out)

def png_filtrada(filtro, w=64, h=48):
    raw, prev = [], bytes(w * 3)
    for y in range(h):
        cur = b"".join(bytes(_grad(x, y)) for x in range(w))
        raw.append(_filtrar(filtro, cur, prev))
        prev = cur
    return _monta(w, h, 8, 2, b"".join(raw))

def png_adam7(solida=False, w=64, h=48):
    raw = []
    for x0, y0, dx, dy in G.ADAM7:
        for y in range(y0, h, dy):
            px = [(0, 0, 0) if solida else _grad(x, y)
                  for x in range(x0, w, dx)]
            if px:
                raw.append(b"\x00" + b"".join(bytes(p) for p in px))
    return _monta(w, h, 8, 2, b"".join(raw), interlace=1)

def png_paleta(solida=False, w=64, h=48):
    plte = b"".join(bytes(_grad(i, i)) for i in range(64))
    raw = b"".join(b"\x00" + bytes([0] * w if solida
                                   else [x % 64 for x in range(w)])
                   for _ in range(h))
    return _monta(w, h, 8, 3, raw, plte=plte)

def png_16bit(w=64, h=48):
    linhas = []
    for y in range(h):
        linha = b""
        for x in range(w):
            for v in _grad(x, y):
                linha += struct.pack(">H", v << 8)
        linhas.append(b"\x00" + linha)
    return _monta(w, h, 16, 2, b"".join(linhas))

def png_paleta_trns(alfa, w=64, h=48, trns_len=64, **kw):
    plte = b"".join(bytes(_grad(i, i)) for i in range(64))
    raw = b"".join(b"\x00" + bytes([x % 64 for x in range(w)])
                   for _ in range(h))
    return _monta(w, h, 8, 3, raw, plte=plte,
                  trns=bytes([alfa] * trns_len), **kw)

def png_rgb_trns(cor=(10, 20, 30), linhas_transp=29, w=64, h=48, **kw):
    raw = b""
    for y in range(h):
        if y < linhas_transp:
            raw += b"\x00" + bytes(cor) * w
        else:
            raw += b"\x00" + b"".join(bytes(_grad(x, y))
                                       for x in range(w))
    trns = kw.pop("trns", struct.pack(">HHH", *cor))
    return _monta(w, h, 8, 2, raw, trns=trns, **kw)

def png_cinza_trns(w=64, h=48):
    raw = b""
    for y in range(h):
        if y < 29:
            raw += b"\x00" + bytes([77]) * w
        else:
            raw += b"\x00" + bytes([(x * 4 + y * 5) % 256
                                     for x in range(w)])
    return _monta(w, h, 8, 0, raw, trns=struct.pack(">H", 77))

def png_cinza16_trns(valor, w=64, h=48):
    raw = b"".join(b"\x00" + b"".join(struct.pack(">H", valor)
                                       for _ in range(w))
                   for _ in range(h))
    return _monta(w, h, 16, 0, raw, trns=struct.pack(">H", 0x1234))

def png_rgba_misto(opaco_gradiente, w=64, h=48):
    """~52-60% opaco (gradiente ou solido) + resto transparente."""
    corte = 29 if opaco_gradiente else 25
    raw = b""
    for y in range(h):
        if y < corte:
            px = [(_grad(x, y) + (255,)) if opaco_gradiente
                  else (255, 255, 255, 255) for x in range(w)]
        else:
            px = [((0, 0, 0, 0)) if opaco_gradiente
                  else (_grad(x, y) + (0,)) for x in range(w)]
        raw += b"\x00" + b"".join(bytes(p) for p in px)
    return _monta(w, h, 8, 6, raw)

def png_rgba_trns(w=64, h=48):
    raw = b"".join(b"\x00" + b"".join(bytes(_grad(x, y) + (255,))
                                       for x in range(w))
                   for y in range(h))
    return _monta(w, h, 8, 6, raw, trns=struct.pack(">HHH", 1, 2, 3))


def build_fake(root, folha=b"png", folha_no_manifesto=True, fechar=True,
               duplicar=False, done_token=True, symlink_folha=False):
    scr = Path(root) / "scr"
    for _, d, v in G.TRIO:
        p = scr / d
        (p / "sheets").mkdir(parents=True)
        (p / f"RELATORIO_{v.upper()}.md").write_text(
            f"# relatorio sintetico {v}\n" + "x" * 300 + "\n")
        folha_p = p / "sheets" / "folha_v30_lado_a_lado.png"
        conteudo = png_minimo() if folha == b"png" else folha
        if symlink_folha:
            fora = Path(root) / f"fora_{v}.png"
            fora.write_bytes(conteudo)
            folha_p.symlink_to(fora)
        else:
            folha_p.write_bytes(conteudo)
        (p / "checkpoint.json").write_text(
            json.dumps({"front": d, "status": "done"}) + "\n")
        if fechar:
            ck = sha(p / "checkpoint.json")
            (p / "DONE").write_text((ck if done_token else "a" + ck + "b")
                                    + "\n")
            linhas = [f"{sha(p / f'RELATORIO_{v.upper()}.md')}  "
                      f"RELATORIO_{v.upper()}.md"]
            if folha_no_manifesto:
                linhas.append(f"{sha(folha_p)}  "
                              "sheets/folha_v30_lado_a_lado.png")
            if duplicar:
                linhas.append(linhas[0])
            (p / f"MANIFESTO_{v.upper()}.txt").write_text(
                "\n".join(linhas) + "\n")
    return scr

def testes():
    res = []
    def reg(nome, ok, detalhe):
        res.append({"teste": nome, "ok": bool(ok), "detalhe": detalhe})
    with tempfile.TemporaryDirectory(prefix="v41-snap-") as td:
        scr = build_fake(Path(td) / "t1")
        s1 = G.capturar(scr=scr, proc_fn=LIVRE)
        s2 = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("liberado_sintetico_png_valida_nao_branca",
            s1["liberado_compilar_renderizar"] and s1["exit_code_guarda"] == 0
            and all(f["folhas_fechadas"][0]["largura"] == 64
                    and f["folhas_fechadas"][0]["nao_branca"]
                    and f["folhas_fechadas"][0]["cores_unicas_opacas"] >= 16
                    for f in s1["trio"].values()),
            f"digest={s1['digest']}")
        reg("determinismo_digest", s1["digest"] == s2["digest"],
            "mesmo conteudo, mesmo digest")
        # NOVO v40 (9): folha nao-branca, pixels reconstruidos
        for nome, folha, libera in [
                ("folha_solida_branca_bloqueia", png_solida(), False),
                ("folha_quase_branca_1px_bloqueia",
                 png_solida(um_pixel=True), False),
                ("folha_transparente_rgb_variado_bloqueia",
                 png_transparente(), False),
                ("folha_sub_gradiente_libera_unfilter",
                 png_filtrada(1), True),
                ("folha_adam7_gradiente_libera", png_adam7(), True),
                ("folha_adam7_solida_bloqueia",
                 png_adam7(solida=True), False),
                ("folha_paleta_gradiente_libera", png_paleta(), True),
                ("folha_paleta_solida_bloqueia",
                 png_paleta(solida=True), False),
                ("folha_16bit_gradiente_libera", png_16bit(), True)]:
            scr = build_fake(Path(td) / nome, folha=folha)
            s = G.capturar(scr=scr, proc_fn=LIVRE)
            ok = s["liberado_compilar_renderizar"] == libera
            if not libera:
                ok = ok and any("em branco/quase vazia" in m
                                for m in s["motivos_bloqueio"])
            reg(nome, ok, f"liberado={s['liberado_compilar_renderizar']} "
                          f"motivos={s['motivos_bloqueio'][:1]}")
        ok_filtros = True
        for filtro in (2, 3, 4):  # Up/Average/Paeth reconstruidos
            scr = build_fake(Path(td) / f"filtro{filtro}",
                             folha=png_filtrada(filtro))
            ok_filtros = ok_filtros and G.capturar(
                scr=scr, proc_fn=LIVRE)["liberado_compilar_renderizar"]
        reg("folha_up_average_paeth_gradiente_libera", ok_filtros,
            "filtros 2/3/4 aplicados na reconstrucao")
        # NOVO v41 (15): alfa correto (tRNS + stats so opacos)
        for nome, folha, libera, trecho in [
                ("paleta_trns_alfa0_bloqueia", png_paleta_trns(0),
                 False, "em branco/quase vazia"),
                ("paleta_trns_alfa255_libera", png_paleta_trns(255),
                 True, None),
                ("rgb_trns_60pct_transparente_bloqueia", png_rgb_trns(),
                 False, "em branco/quase vazia"),
                ("rgb_trns_cor_ausente_libera",
                 png_rgb_trns(cor=(1, 2, 3), linhas_transp=0),
                 True, None),
                ("cinza_trns_60pct_transparente_bloqueia",
                 png_cinza_trns(), False, "em branco/quase vazia"),
                ("rgba_opaco_solido_transp_gradiente_bloqueia",
                 png_rgba_misto(False), False, "em branco/quase vazia"),
                ("rgba_opaco_gradiente_transp_solido_libera",
                 png_rgba_misto(True), True, None),
                ("trns_color_type6_bloqueia", png_rgba_trns(),
                 False, "PNG completa"),
                ("trns_rgb_comprimento_errado_bloqueia",
                 png_rgb_trns(trns=b"\x00\x01\x00\x02"),
                 False, "PNG completa"),
                ("trns_apos_idat_bloqueia",
                 png_rgb_trns(trns_apos_idat=True),
                 False, "PNG completa"),
                ("trns_duplicado_bloqueia",
                 png_rgb_trns(trns_duplicado=True),
                 False, "PNG completa"),
                ("trns_antes_plte_bloqueia",
                 png_paleta_trns(255, trns_antes_plte=True),
                 False, "PNG completa"),
                ("trns_maior_que_paleta_bloqueia",
                 png_paleta_trns(255, trns_len=65),
                 False, "PNG completa"),
                ("trns_valor_fora_faixa_bloqueia",
                 png_rgb_trns(trns=struct.pack(">HHH", 256, 0, 0)),
                 False, "PNG completa")]:
            scr = build_fake(Path(td) / nome, folha=folha)
            s = G.capturar(scr=scr, proc_fn=LIVRE)
            ok = s["liberado_compilar_renderizar"] == libera
            if trecho:
                ok = ok and any(trecho in m
                                for m in s["motivos_bloqueio"])
            reg(nome, ok, f"liberado={s['liberado_compilar_renderizar']} "
                          f"motivos={s['motivos_bloqueio'][:1]}")
        # tRNS 16-bit compara amostra CRUA: 0x1235 (mesmo byte alto
        # 0x12) nao e transparente; 0x1234 e. Direto em png_info.
        infos = {}
        for rotulo, valor in (("igual", 0x1234), ("vizinho", 0x1235)):
            alvo = Path(td) / f"cinza16_{rotulo}.png"
            alvo.write_bytes(png_cinza16_trns(valor))
            infos[rotulo] = G.png_info(alvo)
        reg("cinza16_trns_compara_amostra_crua",
            infos["igual"]["opacos_frac"] == 0.0
            and infos["vizinho"]["opacos_frac"] == 1.0
            and infos["igual"]["trns"] and infos["vizinho"]["trns"],
            f"opacos igual={infos['igual']['opacos_frac']} "
            f"vizinho={infos['vizinho']['opacos_frac']}")
        # regressao v40/v39: truncada apos IHDR bloqueia
        scr = build_fake(Path(td) / "n1", folha=png_minimo()[:33])
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_truncada_apos_ihdr_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("PNG completa" in m for m in s["motivos_bloqueio"]),
            "sem IDAT/IEND nao fecha (limite v38 fechado)")
        # NOVO: CRC do IDAT errado bloqueia
        ruim = bytearray(png_minimo()); ruim[-16] ^= 0xFF
        scr = build_fake(Path(td) / "n2", folha=bytes(ruim))
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_idat_crc_errado_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("PNG completa" in m for m in s["motivos_bloqueio"]),
            "CRC de todo chunk confere")
        # NOVO: zlib corrompido mas CRC do chunk recalculado bloqueia
        ihdr = struct.pack(">IIBBBBB", 4, 3, 8, 2, 0, 0, 0)
        folha = (G.PNG_SIG + chunk(b"IHDR", ihdr)
                 + chunk(b"IDAT", b"\x78\x9c" + b"\xff" * 20)
                 + chunk(b"IEND", b""))
        scr = build_fake(Path(td) / "n3", folha=folha)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_zlib_corrompido_crc_ok_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("PNG completa" in m for m in s["motivos_bloqueio"]),
            "IDAT tem de descomprimir")
        # NOVO: scanline faltando (raw curto, CRC ok) bloqueia
        raw_curto = b"".join(b"\x00" + b"\x80\x40\x20" * 4
                             for _ in range(2))
        scr = build_fake(Path(td) / "n4", folha=png_raw(raw_curto))
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_scanline_curta_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("PNG completa" in m for m in s["motivos_bloqueio"]),
            "raw != h*(1+row) nao fecha")
        # NOVO: byte apos o IEND bloqueia
        scr = build_fake(Path(td) / "n5", folha=png_minimo() + b"X")
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_trailing_apos_iend_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("PNG completa" in m for m in s["motivos_bloqueio"]),
            "trailing apos IEND nao fecha")
        # NOVO: byte de filtro invalido (>4) bloqueia
        raw_filtro = b"".join(b"\x09" + b"\x80\x40\x20" * 4
                              for _ in range(3))
        scr = build_fake(Path(td) / "n6", folha=png_raw(raw_filtro))
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_filtro_invalido_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("PNG completa" in m for m in s["motivos_bloqueio"]),
            "filtro de scanline 0-4")
        # regressao v39/v38: folha falsa (texto .png, hash confere) bloqueia
        scr = build_fake(Path(td) / "t3", folha=b"nao sou png " * 10)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_png_falsa_bloqueia",
            not s["liberado_compilar_renderizar"]
            and s["exit_code_guarda"] == 2
            and any("PNG completa" in m for m in s["motivos_bloqueio"]),
            f"motivos={s['motivos_bloqueio'][:2]}")
        # regressao v39/v38: IHDR com CRC errado bloqueia
        ruim = bytearray(png_minimo()); ruim[20] ^= 0xFF
        scr = build_fake(Path(td) / "t4", folha=bytes(ruim))
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_ihdr_crc_errado_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("PNG completa" in m for m in s["motivos_bloqueio"]),
            "CRC IHDR nao confere")
        # regressao v39/v38: symlink da folha para fora (hash confere) bloqueia
        scr = build_fake(Path(td) / "t5", symlink_folha=True)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_symlink_escape_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("symlink/escape" in m for m in s["motivos_bloqueio"]),
            f"motivos={s['motivos_bloqueio'][:2]}")
        # regressao v39/v38: path duplicado no manifesto bloqueia
        scr = build_fake(Path(td) / "t6", duplicar=True)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("manifesto_duplicata_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("duplicado" in m for m in s["motivos_bloqueio"]),
            "duas linhas mesmo path")
        # regressao v39/v38: DONE com hash embutido em hex mais longo bloqueia
        scr = build_fake(Path(td) / "t7", done_token=False)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("done_substring_nao_token_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("token isolado" in m for m in s["motivos_bloqueio"]),
            "substring de hex longo nao e token")
        # herdados v37/v38/v39 (regressao)
        scr = build_fake(Path(td) / "t8")
        d0 = G.capturar(scr=scr, proc_fn=LIVRE)["digest"]
        alvo = scr / G.TRIO[0][1] / "RELATORIO_V7.md"
        alvo.write_text(alvo.read_text() + "mutacao TOCTOU\n")
        v = G.verificar(d0, scr=scr, proc_fn=LIVRE)
        reg("mutacao_relatorio_rejeitada",
            not v["autoriza_godot_agora"] and not v["digest_confere"],
            f"motivos={v['motivos_bloqueio'][:2]}")
        scr = build_fake(Path(td) / "t9")
        so = G.capturar(scr=scr, proc_fn=lambda: (1, ["render.gd"]))
        reg("fila_ocupada_bloqueia_exit2",
            not so["liberado_compilar_renderizar"]
            and so["exit_code_guarda"] == 2,
            f"motivos={so['motivos_bloqueio']}")
        scr = build_fake(Path(td) / "t10")
        alvo = scr / G.TRIO[0][1] / "RELATORIO_V7.md"
        s = G.capturar(scr=scr, proc_fn=LIVRE,
                       hook=lambda: alvo.write_text(
                           alvo.read_text() + "durante\n"))
        reg("leitura_rasgada_invalida",
            not s["leitura_consistente"]
            and not s["liberado_compilar_renderizar"], "passa1 != passa2")
        scr = build_fake(Path(td) / "t11", folha_no_manifesto=False)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_fora_manifesto_bloqueia",
            not s["liberado_compilar_renderizar"], "hash+folha exige manifesto")
        scr = build_fake(Path(td) / "t12", fechar=False)
        sb = G.capturar(scr=scr, proc_fn=LIVRE)
        for _, d, v_ in G.TRIO:
            p = scr / d
            (p / "DONE").write_text(sha(p / "checkpoint.json") + "\n")
            (p / f"MANIFESTO_{v_.upper()}.txt").write_text(
                f"{sha(p / f'RELATORIO_{v_.upper()}.md')}  "
                f"RELATORIO_{v_.upper()}.md\n"
                f"{sha(p / 'sheets' / 'folha_v30_lado_a_lado.png')}  "
                "sheets/folha_v30_lado_a_lado.png\n")
        v = G.verificar(sb["digest"], scr=scr, proc_fn=LIVRE)
        reg("snapshot_velho_nao_autoriza_apos_fechar",
            not sb["liberado_compilar_renderizar"]
            and v["liberado_compilar_renderizar"]
            and not v["autoriza_godot_agora"],
            "exige snapshot novo/frente nova, sem polling")
    return res

def main():
    snap = G.capturar()  # snapshot UNICO real NOVO: a decisao desta frente
    (BASE / "out").mkdir(exist_ok=True)
    (BASE / "out/snapshot_v41.json").write_text(
        json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
    res = testes()
    (BASE / "out/testes_snapshot_v41.json").write_text(json.dumps(
        {"testes": res, "ok": sum(r["ok"] for r in res),
         "total": len(res),
         "nota": "sintetico em tmp; trio real so no snapshot unico"},
        indent=1, ensure_ascii=False) + "\n")
    contrato = {
        "clausula": CLAUSULA,
        "snapshot_digest": snap["digest"],
        "snapshot_capturado_em_utc": snap["capturado_em_utc"],
        "liberado": snap["liberado_compilar_renderizar"],
        "exit_code_guarda": snap["exit_code_guarda"],
        "motivos_bloqueio": snap["motivos_bloqueio"],
        "dose": [0, 0.5, 1], "h_m": [0.01, 0.02],
        "zoom": ["x=0", "x=+h/2", "x=-h/2"],
        "candidatos": "cubico padrao; cp50 so se zoom x=0 mostrar vinco "
                      "e x=-h/2 limpo; quintico ref; centro-plano puro "
                      "nao (vinco desloca, v36)",
        "hide_somente": ["dress_001*", "panties_001*"],
        "nunca_hide": ["body_010*"],
        "reimport_mtime": "reimportar; conferir mtime render x GLB x .scn",
        "folha": "V30 lado a lado sem roupa mesma pose/enquadramento "
                 "ou sem equivalente direto declarado; olhar a folha",
        "max_local": "remedido (nao reusar provisorio dose1 9,69/dose0,5 4,85)",
        "anti_toctou": "verificar(snapshot_digest) identico "
                       "imediatamente antes de cada Godot; divergiu, "
                       "abortar sem nova autorizacao",
        "dose_q18_tdose_h_peso": "abertos, nao presumidos/adotados",
        "decisao": ("executar contrato" if snap["liberado_compilar_renderizar"]
                    else "BLOQUEADO exit2 no snapshot unico novo: offline, "
                         "sem compilar/renderizar/adotar, sem polling/"
                         "re-checagem")}
    (BASE / "out/contrato_render_v41.json").write_text(
        json.dumps(contrato, indent=1, ensure_ascii=False) + "\n")
    print(f"snapshot liberado={snap['liberado_compilar_renderizar']} "
          f"exit_guarda={snap['exit_code_guarda']} "
          f"digest={snap['digest']} consistente={snap['leitura_consistente']}")
    for m in snap["motivos_bloqueio"]:
        print(" bloqueio:", m)
    print(f"testes sinteticos {sum(r['ok'] for r in res)}/{len(res)} ok")
    for r in res:
        print((" OK " if r["ok"] else "FAIL"), r["teste"])
    raise SystemExit(0 if all(r["ok"] for r in res) else 1)

if __name__ == "__main__":
    main()
