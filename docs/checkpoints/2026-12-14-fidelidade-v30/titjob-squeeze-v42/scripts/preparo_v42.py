#!/usr/bin/env python3
"""02_snapshot_offline v42: (1) testes sinteticos PRIMEIRO (pre-checagem
p/ nao queimar o snapshot unico com bug): furos reais da v41 provados
importando a guarda v41 sobre o MESMO sintetico (v41 libera, v42
bloqueia: sem GLB/GLB falso/dois GLB no unificado, folha thumbnail
64x48, sem checkpoint/status/front_id, folha identica entre frentes,
manifesto nao-canonico, hardlink, diretorio symlink, barriga aberta,
PLTE em cinza, chunk critico desconhecido, IDAT nao-consecutivo,
amostragem passo enviesada) + regressao alfa-correto v41; trio real
intocado, sem Godot. (2) So com testes ok: UM snapshot real NOVO
(decisao da frente, sem polling/re-checagem; bloqueado = exit2).
Saidas: out/snapshot_v42.json, out/testes_snapshot_v42.json,
out/contrato_render_v42.json."""
import hashlib, importlib.util, json, os, struct, sys, tempfile, time
import zlib
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "scripts"))
import guarda_snapshot_v42 as G
_spec = importlib.util.spec_from_file_location(
    "guarda_snapshot_v41",
    BASE.parent / "titjob-squeeze-v41-2026-12-14" / "scripts"
    / "guarda_snapshot_v41.py")
G41 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(G41)

CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
            "pose/enquadramento do vídeo ou declarar sem equivalente "
            "direto; print isolado não basta; portão `max_local`; "
            "Lucas/PC/S25 portão final.")
LIVRE = lambda: (0, [])
W, H = 320, 240

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def chunk(tipo, dados):
    return (struct.pack(">I", len(dados)) + tipo + dados
            + struct.pack(">I", zlib.crc32(tipo + dados) & 0xFFFFFFFF))

def _monta(w, h, bit_depth, color_type, raw, interlace=0, plte=None,
           trns=None, trns_apos_idat=False, trns_duplicado=False,
           trns_antes_plte=False, extras=(), idat_texto_entre=False):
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
    for tipo, dados in extras:
        partes.append(chunk(tipo, dados))
    comp = zlib.compress(raw)
    if idat_texto_entre:
        meio = len(comp) // 2
        partes.append(chunk(b"IDAT", comp[:meio]))
        partes.append(chunk(b"tEXt", b"entre\x00idats"))
        partes.append(chunk(b"IDAT", comp[meio:]))
    else:
        partes.append(chunk(b"IDAT", comp))
    if trns is not None and trns_apos_idat:
        partes.append(chunk(b"tRNS", trns))
    partes.append(chunk(b"IEND", b""))
    return b"".join(partes)

def _grad(x, y, seed=0):
    return ((x * 4 + seed) % 256, (y * 5 + seed) % 256,
            ((x + y) * 3 + seed) % 256)

def _linha_grad(w, y, seed=0, alfa=None):
    canais = 4 if alfa is not None else 3
    linha = bytearray(w * canais)
    linha[0::canais] = bytes((x * 4 + seed) % 256 for x in range(w))
    linha[1::canais] = bytes([(y * 5 + seed) % 256]) * w
    base_b = bytes((x * 3) % 256 for x in range(w))
    tabela = bytes((i + y * 3 + seed) % 256 for i in range(256))
    linha[2::canais] = base_b.translate(tabela)
    if alfa is not None:
        linha[3::4] = bytes([alfa]) * w
    return bytes(linha)

def png_gradiente(w=W, h=H, seed=0):
    raw = b"".join(b"\x00" + _linha_grad(w, y, seed) for y in range(h))
    return _monta(w, h, 8, 2, raw)

def png_solida(w=W, h=H, cor=(255, 255, 255), um_pixel=False):
    linhas = []
    for y in range(h):
        linha = bytes(cor) * w
        if um_pixel and y == 0:
            linha = bytes((0, 0, 0)) + linha[3:]
        linhas.append(b"\x00" + linha)
    return _monta(w, h, 8, 2, b"".join(linhas))

def png_transparente(w=W, h=H, seed=0):
    raw = b"".join(b"\x00" + _linha_grad(w, y, seed, alfa=0)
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

def png_filtrada(filtro, w=64, h=48, seed=0):
    raw, prev = [], bytes(w * 3)
    for y in range(h):
        cur = _linha_grad(w, y, seed)
        raw.append(_filtrar(filtro, cur, prev))
        prev = cur
    return _monta(w, h, 8, 2, b"".join(raw))

def png_adam7(solida=False, w=W, h=H, seed=0):
    raw = []
    for x0, y0, dx, dy in G.ADAM7:
        for y in range(y0, h, dy):
            px = [(255, 255, 255) if solida else _grad(x, y, seed)
                  for x in range(x0, w, dx)]
            if px:
                raw.append(b"\x00" + b"".join(bytes(p) for p in px))
    return _monta(w, h, 8, 2, b"".join(raw), interlace=1)

def png_paleta(solida=False, w=W, h=H, seed=0):
    plte = b"".join(bytes(_grad(i, i, seed)) for i in range(64))
    linha = bytes([0] * w if solida else [x % 64 for x in range(w)])
    raw = b"".join(b"\x00" + linha for _ in range(h))
    return _monta(w, h, 8, 3, raw, plte=plte)

def png_paleta_trns(alfa, w=W, h=H, seed=0, trns_len=64, **kw):
    plte = b"".join(bytes(_grad(i, i, seed)) for i in range(64))
    linha = bytes([x % 64 for x in range(w)])
    raw = b"".join(b"\x00" + linha for _ in range(h))
    return _monta(w, h, 8, 3, raw, plte=plte,
                  trns=bytes([alfa] * trns_len), **kw)

def png_rgb_trns(cor=(10, 20, 30), frac_transp=0.6, w=W, h=H, seed=0,
                 **kw):
    corte = int(h * frac_transp)
    raw = b""
    for y in range(h):
        raw += b"\x00" + (bytes(cor) * w if y < corte
                          else _linha_grad(w, y, seed))
    trns = kw.pop("trns", struct.pack(">HHH", *cor))
    return _monta(w, h, 8, 2, raw, trns=trns, **kw)

def png_rgba_misto(opaco_gradiente, w=W, h=H, seed=0):
    corte = int(h * (0.6 if opaco_gradiente else 0.4))
    raw = b""
    for y in range(h):
        if y < corte:
            linha = _linha_grad(w, y, seed, alfa=255) \
                if opaco_gradiente else bytes((255, 255, 255, 255)) * w
        else:
            linha = bytes((0, 0, 0, 0)) * w if opaco_gradiente \
                else _linha_grad(w, y, seed, alfa=0)
        raw += b"\x00" + linha
    return _monta(w, h, 8, 6, raw)

def png_cinza_plte(w=W, h=H, seed=0):
    """Cinza (color_type 0) COM PLTE: proibido pela spec, v41 aceita."""
    plte = b"".join(bytes(_grad(i, i, seed)) for i in range(64))
    raw = b"".join(b"\x00" + bytes((x * 4 + y * 5 + seed) % 256
                                   for x in range(w))
                   for y in range(h))
    return _monta(w, h, 8, 0, raw, plte=plte)

def png_periodica(w=1024, h=512):
    """Pares (amostra passo2 da v41) brancos solidos, impares gradiente:
    folha metade variada que a amostragem da v41 lia como solida."""
    raw = []
    for y in range(h):
        linha = bytearray(w * 3)
        linha[0::6] = b"\xff" * (w // 2)
        linha[1::6] = b"\xff" * (w // 2)
        linha[2::6] = b"\xff" * (w // 2)
        linha[3::6] = bytes((x // 2) % 256 for x in range(1, w, 2))
        linha[4::6] = bytes([y % 256]) * (w // 2)
        linha[5::6] = bytes([128]) * (w // 2)
        raw.append(b"\x00" + bytes(linha))
    return _monta(w, h, 8, 2, b"".join(raw))

def glb_valido(nome):
    doc = {"asset": {"version": "2.0", "generator": nome},
           "scene": 0, "scenes": [{"nodes": []}]}
    corpo = json.dumps(doc).encode()
    corpo += b" " * (-len(corpo) % 4)
    total = 12 + 8 + len(corpo)
    return (b"glTF" + struct.pack("<II", 2, total)
            + struct.pack("<II", len(corpo), 0x4E4F534A) + corpo)

def build_fake(root, folha=None, glbs=None, checkpoint="ok",
               fechar=True, fechar_exceto=None, duplicar=False,
               done_token=True, symlink_folha=False,
               hardlink_folha=False, folha_identica=False,
               manifesto_extra=None, dir_symlink=None,
               folha_no_manifesto=True):
    """Trio+barriga sinteticos. folha: None=gradiente distinto/frente,
    bytes=mesma p/ todas, callable(i,nome)->bytes. glbs: dict
    nome->[bytes] (default 1 GLB valido distinto/frente)."""
    scr = Path(root) / "scr"
    for i, (nome, d, v, _glb) in enumerate(G.TRIO):
        p_real = (Path(root) / f"real_{nome}") \
            if dir_symlink == nome else (scr / d)
        p = p_real
        (p / "sheets").mkdir(parents=True)
        (p / "out").mkdir(exist_ok=True)
        (p / f"RELATORIO_{v.upper()}.md").write_text(
            f"# relatorio sintetico {nome} {v}\n" + "x" * 300 + "\n")
        if folha is None:
            conteudo = png_gradiente(seed=0 if folha_identica
                                     else i * 37)
        elif callable(folha):
            conteudo = folha(i, nome)
        else:
            conteudo = folha
        folha_p = p / "sheets" / "folha_v30_lado_a_lado.png"
        if symlink_folha:
            fora = Path(root) / f"fora_{nome}.png"
            fora.write_bytes(conteudo)
            folha_p.symlink_to(fora)
        elif hardlink_folha:
            fora = Path(root) / f"fora_{nome}.png"
            fora.write_bytes(conteudo)
            os.link(fora, folha_p)
        else:
            folha_p.write_bytes(conteudo)
        lista_glb = [glb_valido(nome)] if glbs is None \
            else glbs.get(nome, [glb_valido(nome)])
        glb_paths = []
        for j, conteudo_glb in enumerate(lista_glb):
            rel_glb = "out/modelo.glb" if j == 0 \
                else f"out/modelo{j + 1}.glb"
            (p / rel_glb).write_bytes(conteudo_glb)
            glb_paths.append(rel_glb)
        if checkpoint != "ausente":
            ck = {"front_id": d, "status": "done"}
            if checkpoint == "status":
                ck["status"] = "running"
            elif checkpoint == "front_id":
                ck["front_id"] = "outra-frente-2026-12-14"
            (p / "checkpoint.json").write_text(
                "nao-json\n" if checkpoint == "lixo"
                else json.dumps(ck) + "\n")
        if fechar and fechar_exceto != nome:
            if checkpoint == "ausente":
                (p / "DONE").write_text("fechado\n")
            else:
                ck_hash = sha(p / "checkpoint.json")
                (p / "DONE").write_text(
                    (ck_hash if done_token else "a" + ck_hash + "b")
                    + "\n")
            linhas = [f"{sha(p / f'RELATORIO_{v.upper()}.md')}  "
                      f"RELATORIO_{v.upper()}.md"]
            if folha_no_manifesto:
                linhas.append(f"{sha(folha_p)}  "
                              "sheets/folha_v30_lado_a_lado.png")
            for rel_glb in glb_paths:
                linhas.append(f"{sha(p / rel_glb)}  {rel_glb}")
            if manifesto_extra is not None:
                linhas += manifesto_extra(nome, p, folha_p)
            if duplicar:
                linhas.append(linhas[0])
            (p / f"MANIFESTO_{v.upper()}.txt").write_text(
                "\n".join(linhas) + "\n")
        if dir_symlink == nome:
            scr.mkdir(parents=True, exist_ok=True)
            (scr / d).symlink_to(p_real, target_is_directory=True)
    return scr

def testes():
    res = []
    def reg(nome, ok, detalhe):
        res.append({"teste": nome, "ok": bool(ok), "detalhe": detalhe})
    def furo(nome, scr, trecho):
        """Mesmo sintetico: v41 libera, v42 bloqueia pelo trecho."""
        s41 = G41.capturar(scr=scr, proc_fn=LIVRE)
        s42 = G.capturar(scr=scr, proc_fn=LIVRE)
        reg(nome, s41["liberado_compilar_renderizar"]
            and not s42["liberado_compilar_renderizar"]
            and s42["exit_code_guarda"] == 2
            and any(trecho in m for m in s42["motivos_bloqueio"]),
            f"v41_libera={s41['liberado_compilar_renderizar']} "
            f"v42_libera={s42['liberado_compilar_renderizar']} "
            f"motivos42={s42['motivos_bloqueio'][:2]}")
    with tempfile.TemporaryDirectory(prefix="v42-snap-") as td:
        td = Path(td)
        scr = build_fake(td / "t1")
        s1 = G.capturar(scr=scr, proc_fn=LIVRE)
        s2 = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("liberado_sintetico_glb_unico_folha_320x240",
            s1["liberado_compilar_renderizar"]
            and s1["exit_code_guarda"] == 0
            and all(f["folhas_fechadas"][0]["largura"] == W
                    and f["folhas_fechadas"][0]["amostragem"] == "exata"
                    for f in s1["trio"].values())
            and s1["trio"]["unificado_v11"]["glbs_fechados"][0]
            ["asset_version"] == "2.0",
            f"digest={s1['digest']}")
        reg("determinismo_digest", s1["digest"] == s2["digest"],
            "mesmo conteudo, mesmo digest")
        reg("digest_vincula_codigo_da_guarda",
            s1["proprio_sha256"]["scripts/guarda_snapshot_v42.py"]
            == sha(BASE / "scripts" / "guarda_snapshot_v42.py"),
            "sha256 da guarda no proprio/material do digest")
        # FUROS v41 (captura): v41 libera, v42 bloqueia
        furo("furo_sem_glb_unificado",
             build_fake(td / "f1", glbs={"unificado_v11": []}),
             "GLB unico exigido")
        furo("furo_glb_falso_unificado",
             build_fake(td / "f2", glbs={
                 "unificado_v11": [b"nao sou glb " * 10]}),
             "GLB invalido")
        furo("furo_dois_glb_unificado",
             build_fake(td / "f3", glbs={
                 "unificado_v11": [glb_valido("a"), glb_valido("b")]}),
             "GLB unico exigido")
        furo("furo_folha_thumbnail_64x48",
             build_fake(td / "f4",
                        folha=lambda i, n: png_gradiente(64, 48,
                                                         i * 37)),
             "abaixo do tamanho minimo")
        furo("furo_sem_checkpoint_done_qualquer",
             build_fake(td / "f5", checkpoint="ausente"),
             "sem checkpoint.json")
        furo("furo_checkpoint_status_running",
             build_fake(td / "f6", checkpoint="status"),
             "status != done")
        furo("furo_checkpoint_front_id_errado",
             build_fake(td / "f7", checkpoint="front_id"),
             "front_id != diretorio")
        furo("furo_folha_identica_entre_frentes",
             build_fake(td / "f8", folha_identica=True),
             "folha identica entre frentes")
        furo("furo_manifesto_path_nao_canonico_duplicata",
             build_fake(td / "f9", manifesto_extra=lambda n, p, fp: [
                 f"{sha(fp)}  ./sheets/folha_v30_lado_a_lado.png"]),
             "nao-canonico")
        furo("furo_hardlink_folha_de_fora",
             build_fake(td / "f10", hardlink_folha=True), "hardlink")
        furo("furo_diretorio_trio_symlink",
             build_fake(td / "f11", dir_symlink="unificado_v11"),
             "diretorio da frente e symlink")
        furo("furo_barriga_aberta_trio_v41_fechado",
             build_fake(td / "f12", fechar_exceto="barriga_v15"),
             "barriga_v15:")
        # GLB direto
        reg("glb_info_valido_e_variantes_invalidas",
            G.glb_info_bytes(glb_valido("x")) is not None
            and G.glb_info_bytes(b"glTF" + b"\x00" * 30) is None
            and G.glb_info_bytes(glb_valido("x")[:-4]) is None
            and G.glb_info_bytes(glb_valido("x") + b"XXXX") is None,
            "magic/versao/length/chunks/EOF")
        # FUROS v41 (PNG direto): v41 aceita, v42 invalida
        for nome, dados in [
                ("furo_plte_em_cinza_color_type0",
                 png_cinza_plte(seed=3)),
                ("furo_chunk_critico_desconhecido",
                 _monta(W, H, 8, 2,
                        b"".join(b"\x00" + _linha_grad(W, y, 5)
                                 for y in range(H)),
                        extras=[(b"ABCD", b"critico")])),
                ("furo_idat_nao_consecutivo_texto_entre",
                 _monta(W, H, 8, 2,
                        b"".join(b"\x00" + _linha_grad(W, y, 7)
                                 for y in range(H)),
                        idat_texto_entre=True))]:
            alvo = td / f"{nome}.png"
            alvo.write_bytes(dados)
            i41, i42 = G41.png_info(alvo), G.png_info_bytes(dados)
            reg(nome, i41 is not None and i41["nao_branca"]
                and i42 is None,
                f"v41_nao_branca={bool(i41 and i41['nao_branca'])} "
                f"v42_info={i42}")
        # amostragem: periodica enviesava a v41, exata na v42
        dados = png_periodica()
        alvo = td / "periodica.png"
        alvo.write_bytes(dados)
        i41, i42 = G41.png_info(alvo), G.png_info_bytes(dados)
        reg("furo_amostragem_passo_periodica_v41_bloqueia_boa",
            i41 is not None and not i41["nao_branca"]
            and i42 is not None and i42["nao_branca"]
            and i42["amostragem"] == "exata"
            and i42["pixels_amostrados"] == 1024 * 512,
            f"v41 cores={i41 and i41['cores_unicas_opacas']} "
            f"v42 cores={i42 and i42['cores_unicas_opacas']} "
            f"dominante={i42 and i42['dominante_frac_opacos']}")
        # teto anti-bomba: IHDR gigante invalida sem descomprimir
        # (nao rodar a v41 aqui: _linhas_esperadas alocaria h linhas)
        ihdr = struct.pack(">IIBBBBB", 100000, 100000, 8, 2, 0, 0, 0)
        gigante = (G.PNG_SIG + chunk(b"IHDR", ihdr)
                   + chunk(b"IDAT", zlib.compress(b"\x00" * 100))
                   + chunk(b"IEND", b""))
        t0 = time.time()
        info = G.png_info_bytes(gigante)
        reg("folha_ihdr_gigante_teto_anti_bomba",
            info is None and time.time() - t0 < 5,
            f"info={info} dt={time.time() - t0:.3f}s")
        # regressao alfa-correto v41 (captura)
        for nome, folha, libera, trecho in [
                ("folha_solida_branca_bloqueia",
                 lambda i, n: png_solida(), False, "em branco"),
                ("folha_transparente_rgb_variado_bloqueia",
                 lambda i, n: png_transparente(seed=i * 37),
                 False, "em branco"),
                ("paleta_trns_alfa0_bloqueia",
                 lambda i, n: png_paleta_trns(0, seed=i * 37),
                 False, "em branco"),
                ("paleta_trns_alfa255_libera",
                 lambda i, n: png_paleta_trns(255, seed=i * 37),
                 True, None),
                ("rgb_trns_60pct_transparente_bloqueia",
                 lambda i, n: png_rgb_trns(seed=i * 37),
                 False, "em branco"),
                ("rgba_opaco_solido_transp_gradiente_bloqueia",
                 lambda i, n: png_rgba_misto(False, seed=i * 37),
                 False, "em branco"),
                ("rgba_opaco_gradiente_transp_solido_libera",
                 lambda i, n: png_rgba_misto(True, seed=i * 37),
                 True, None),
                ("folha_adam7_gradiente_libera",
                 lambda i, n: png_adam7(seed=i * 37), True, None),
                ("folha_paleta_gradiente_libera",
                 lambda i, n: png_paleta(seed=i * 37), True, None)]:
            scr = build_fake(td / nome, folha=folha)
            s = G.capturar(scr=scr, proc_fn=LIVRE)
            ok = s["liberado_compilar_renderizar"] == libera
            if trecho:
                ok = ok and any(trecho in m
                                for m in s["motivos_bloqueio"])
            reg(nome, ok,
                f"liberado={s['liberado_compilar_renderizar']} "
                f"motivos={s['motivos_bloqueio'][:1]}")
        # regressao PNG direto (filtros/tRNS malformado/completa)
        ok_filtros = all(
            (G.png_info_bytes(png_filtrada(f)) or {})
            .get("nao_branca") for f in (1, 2, 3, 4))
        reg("folha_filtros_sub_up_average_paeth_reconstruidos",
            ok_filtros, "unfilter 1-4 aplicado (64x48, direto)")
        for nome, dados in [
                ("trns_color_type6_invalida",
                 _monta(64, 48, 8, 6,
                        b"".join(b"\x00" + _linha_grad(64, y, 0,
                                                       alfa=255)
                                 for y in range(48)),
                        trns=struct.pack(">HHH", 1, 2, 3))),
                ("trns_apos_idat_invalida",
                 png_rgb_trns(w=64, h=48, trns_apos_idat=True)),
                ("trns_duplicado_invalida",
                 png_rgb_trns(w=64, h=48, trns_duplicado=True)),
                ("folha_truncada_apos_ihdr_invalida",
                 png_gradiente(64, 48)[:33]),
                ("folha_trailing_apos_iend_invalida",
                 png_gradiente(64, 48) + b"X"),
                ("folha_texto_png_invalida", b"nao sou png " * 10)]:
            reg(nome, G.png_info_bytes(dados) is None,
                "PNG completa spec-estrito")
        ruim = bytearray(png_gradiente(64, 48))
        ruim[-16] ^= 0xFF
        reg("folha_idat_crc_errado_invalida",
            G.png_info_bytes(bytes(ruim)) is None, "CRC confere")
        # cinza16 tRNS compara amostra crua (herdado v41)
        def cinza16(valor):
            raw = b"".join(b"\x00" + struct.pack(">H", valor) * 64
                           for _ in range(48))
            return _monta(64, 48, 16, 0, raw,
                          trns=struct.pack(">H", 0x1234))
        i_igual = G.png_info_bytes(cinza16(0x1234))
        i_viz = G.png_info_bytes(cinza16(0x1235))
        reg("cinza16_trns_compara_amostra_crua",
            i_igual["opacos_frac"] == 0.0
            and i_viz["opacos_frac"] == 1.0,
            f"opacos igual={i_igual['opacos_frac']} "
            f"vizinho={i_viz['opacos_frac']}")
        # regra GLB nas demais frentes: 0 libera, 2 bloqueia ambiguo
        scr = build_fake(td / "g1", glbs={"bracos_v7": []})
        reg("bracos_sem_glb_libera_so_unificado_exige",
            G.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"],
            "GLB unico exigido so no unificado")
        scr = build_fake(td / "g2", glbs={
            "bracos_v7": [glb_valido("a"), glb_valido("b")]})
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("bracos_dois_glb_ambiguo_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("ambiguo" in m for m in s["motivos_bloqueio"]),
            f"motivos={s['motivos_bloqueio'][:1]}")
        # herdados v41/v37 (regressao captura)
        scr = build_fake(td / "t5", symlink_folha=True)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_symlink_escape_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("symlink" in m for m in s["motivos_bloqueio"]),
            f"motivos={s['motivos_bloqueio'][:1]}")
        scr = build_fake(td / "t6", duplicar=True)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("manifesto_duplicata_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("duplicado" in m for m in s["motivos_bloqueio"]),
            "duas linhas mesmo path")
        scr = build_fake(td / "t7", done_token=False)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("done_substring_nao_token_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("token isolado" in m
                    for m in s["motivos_bloqueio"]),
            "substring de hex longo nao e token")
        scr = build_fake(td / "t8")
        d0 = G.capturar(scr=scr, proc_fn=LIVRE)["digest"]
        alvo = scr / G.TRIO[0][1] / "RELATORIO_V7.md"
        alvo.write_text(alvo.read_text() + "mutacao TOCTOU\n")
        v = G.verificar(d0, scr=scr, proc_fn=LIVRE)
        reg("mutacao_relatorio_rejeitada",
            not v["autoriza_godot_agora"] and not v["digest_confere"],
            f"motivos={v['motivos_bloqueio'][:1]}")
        scr = build_fake(td / "t9")
        so = G.capturar(scr=scr, proc_fn=lambda: (1, ["render.gd"]))
        reg("fila_ocupada_bloqueia_exit2",
            not so["liberado_compilar_renderizar"]
            and so["exit_code_guarda"] == 2,
            f"motivos={so['motivos_bloqueio']}")
        scr = build_fake(td / "t10")
        alvo = scr / G.TRIO[0][1] / "RELATORIO_V7.md"
        s = G.capturar(scr=scr, proc_fn=LIVRE,
                       hook=lambda: alvo.write_text(
                           alvo.read_text() + "durante\n"))
        reg("leitura_rasgada_invalida",
            not s["leitura_consistente"]
            and not s["liberado_compilar_renderizar"],
            "passa1 != passa2")
        scr = build_fake(td / "t11", folha_no_manifesto=False)
        reg("folha_fora_manifesto_bloqueia",
            not G.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"],
            "hash+folha exige manifesto")
        scr = build_fake(td / "t12", fechar=False)
        sb = G.capturar(scr=scr, proc_fn=LIVRE)
        for nome, d, v_, _g in G.TRIO:
            p = scr / d
            (p / "DONE").write_text(sha(p / "checkpoint.json") + "\n")
            (p / f"MANIFESTO_{v_.upper()}.txt").write_text(
                f"{sha(p / f'RELATORIO_{v_.upper()}.md')}  "
                f"RELATORIO_{v_.upper()}.md\n"
                f"{sha(p / 'sheets' / 'folha_v30_lado_a_lado.png')}  "
                "sheets/folha_v30_lado_a_lado.png\n"
                f"{sha(p / 'out' / 'modelo.glb')}  out/modelo.glb\n")
        v = G.verificar(sb["digest"], scr=scr, proc_fn=LIVRE)
        reg("snapshot_velho_nao_autoriza_apos_fechar",
            not sb["liberado_compilar_renderizar"]
            and v["liberado_compilar_renderizar"]
            and not v["autoriza_godot_agora"],
            "exige snapshot novo/frente nova, sem polling")
    return res

def main():
    try:
        os.nice(10)
    except OSError:
        pass
    res = testes()  # pre-checagem: bug nao queima o snapshot unico
    (BASE / "out").mkdir(exist_ok=True)
    (BASE / "out/testes_snapshot_v42.json").write_text(json.dumps(
        {"testes": res, "ok": sum(r["ok"] for r in res),
         "total": len(res),
         "nota": "sintetico em tmp; furos provados importando a "
                 "guarda v41 sobre o mesmo sintetico; trio real so "
                 "no snapshot unico apos testes ok"},
        indent=1, ensure_ascii=False) + "\n")
    print(f"testes sinteticos {sum(r['ok'] for r in res)}/{len(res)} ok")
    for r in res:
        print((" OK " if r["ok"] else "FAIL"), r["teste"])
    if not all(r["ok"] for r in res):
        print("testes falharam: snapshot unico NAO capturado")
        raise SystemExit(1)
    snap = G.capturar()  # snapshot UNICO real NOVO: a decisao da frente
    (BASE / "out/snapshot_v42.json").write_text(
        json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
    contrato = {
        "clausula": CLAUSULA,
        "snapshot_digest": snap["digest"],
        "snapshot_capturado_em_utc": snap["capturado_em_utc"],
        "liberado": snap["liberado_compilar_renderizar"],
        "exit_code_guarda": snap["exit_code_guarda"],
        "motivos_bloqueio": snap["motivos_bloqueio"],
        "trio": "bracos v7/maos v16/unificado v11 (GLB unico valido "
                "no manifesto) + barriga-umbigo v15; squeeze v41 "
                "fechada por hash (etapa 01); folha PNG completa "
                "nao-branca alfa-correto >=320x240 no manifesto",
        "dose": [0, 0.5, 1], "h_m": [0.01, 0.02],
        "zoom": ["x=0", "x=+h/2", "x=-h/2"],
        "candidatos": "cubico padrao; cp50 so se zoom x=0 mostrar "
                      "vinco e x=-h/2 limpo; quintico ref; "
                      "centro-plano puro nao (vinco desloca, v36)",
        "hide_somente": ["dress_001*", "panties_001*"],
        "nunca_hide": ["body_010*"],
        "diag": "hide de body_010* somente DIAG rotulado, nunca "
                "normativo",
        "reimport_mtime": "reimportar; conferir mtime render x GLB "
                          "x .scn; digest verificar identico antes "
                          "do Godot",
        "folha": "V30 lado a lado sem roupa mesma pose/"
                 "enquadramento ou sem equivalente direto "
                 "declarado; olhar a folha",
        "max_local": "remedido (nao reusar provisorio dose1 9,69/"
                     "dose0,5 4,85)",
        "anti_toctou": "verificar(snapshot_digest) identico "
                       "imediatamente antes de cada Godot; "
                       "divergiu, abortar sem nova autorizacao",
        "dose_q18_tdose_h_peso": "abertos, nao presumidos/adotados",
        "decisao": ("executar contrato"
                    if snap["liberado_compilar_renderizar"]
                    else "BLOQUEADO exit2 no snapshot unico novo: "
                         "offline, sem compilar/renderizar/adotar, "
                         "sem polling/re-checagem")}
    (BASE / "out/contrato_render_v42.json").write_text(
        json.dumps(contrato, indent=1, ensure_ascii=False) + "\n")
    print(f"snapshot liberado={snap['liberado_compilar_renderizar']} "
          f"exit_guarda={snap['exit_code_guarda']} "
          f"digest={snap['digest']} "
          f"consistente={snap['leitura_consistente']}")
    for m in snap["motivos_bloqueio"]:
        print(" bloqueio:", m)
    raise SystemExit(0)

if __name__ == "__main__":
    main()
