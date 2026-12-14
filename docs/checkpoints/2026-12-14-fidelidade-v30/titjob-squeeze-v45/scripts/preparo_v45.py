#!/usr/bin/env python3
"""02_snapshot_offline v45: (1) testes sinteticos PRIMEIRO
(pre-checagem p/ nao queimar o snapshot unico): furos REAIS da v44
importando a guarda v44 no MESMO sintetico (v44 libera, v45
bloqueia: extra recursivo out/sub+sheets/sub, PNG out sem folha,
POSITION ubyte/count1/sem-minmax, mesh orfa, byteStride estoura,
checkpoint outputs vazio/finished futuro) + proj/renders/raiz-ref
avaliados liberando nas duas (sem falso positivo) + regressao v44
integral. Trio real intocado, sem Godot. (2) So com testes ok: UM
snapshot real NOVO (sem polling/re-checagem; bloqueado = exit2).
Saidas: out/snapshot_v45.json, out/testes_snapshot_v45.json,
out/contrato_render_v45.json."""
import hashlib, importlib.util, json, os, struct, sys, tempfile, time
import zlib
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "scripts"))
import guarda_snapshot_v45 as G
_spec = importlib.util.spec_from_file_location(
    "guarda_snapshot_v44",
    BASE.parent / "titjob-squeeze-v44-2026-12-14" / "scripts"
    / "guarda_snapshot_v44.py")
G44 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(G44)

CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
            "pose/enquadramento do vídeo ou declarar sem equivalente "
            "direto; print isolado não basta; portão `max_local`; "
            "Lucas/PC/S25 portão final.")
LIVRE = lambda: (0, [])
W, H = 320, 240
# uniao barriga v15/v17/v19: mesmo sintetico serve v44/v45;
# cada guarda ve so a sua barriga (v19)
SPECS = [("bracos_v7", "titjob-bracos-v7-2026-12-14", "v7", 0),
         ("maos_v16", "maos-v16-2026-12-14", "v16", 1),
         ("unificado_v11", "corpo-unificado-v11-2026-12-14", "v11", 2),
         ("barriga_v15", "barriga-umbigo-v15-2026-12-14", "v15", 3),
         ("barriga_v17", "barriga-umbigo-v17-2026-12-14", "v17", 3),
         ("barriga_v19", "barriga-umbigo-v19-2026-12-14", "v19", 3)]

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def chunk(tipo, dados):
    return (struct.pack(">I", len(dados)) + tipo + dados
            + struct.pack(">I", zlib.crc32(tipo + dados) & 0xFFFFFFFF))

def _monta(w, h, bit_depth, color_type, raw, interlace=0, plte=None,
           trns=None, extras=()):
    ihdr = struct.pack(">IIBBBBB", w, h, bit_depth, color_type,
                       0, 0, interlace)
    partes = [G.PNG_SIG, chunk(b"IHDR", ihdr)]
    if plte is not None:
        partes.append(chunk(b"PLTE", plte))
    if trns is not None:
        partes.append(chunk(b"tRNS", trns))
    for tipo, dados in extras:
        partes.append(chunk(tipo, dados))
    partes.append(chunk(b"IDAT", zlib.compress(raw)))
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

_CACHE_PNG = {}
def png_gradiente(w=W, h=H, seed=0):
    k = ("g", w, h, seed)
    if k not in _CACHE_PNG:
        raw = b"".join(b"\x00" + _linha_grad(w, y, seed)
                       for y in range(h))
        _CACHE_PNG[k] = _monta(w, h, 8, 2, raw)
    return _CACHE_PNG[k]

def png_solida(w=W, h=H, cor=(255, 255, 255)):
    raw = b"".join(b"\x00" + bytes(cor) * w for _ in range(h))
    return _monta(w, h, 8, 2, raw)

def png_rgba_alfa(alfa, w=W, h=H, seed=0):
    raw = b"".join(b"\x00" + _linha_grad(w, y, seed, alfa=alfa)
                   for y in range(h))
    return _monta(w, h, 8, 6, raw)

def png_paleta_trns(alfa, w=W, h=H, seed=0):
    plte = b"".join(bytes(_grad(i, i, seed)) for i in range(64))
    linha = bytes([x % 64 for x in range(w)])
    raw = b"".join(b"\x00" + linha for _ in range(h))
    return _monta(w, h, 8, 3, raw, plte=plte,
                  trns=bytes([alfa] * 64))

def glb_doc(doc, bin_bytes=b""):
    corpo = json.dumps(doc).encode()
    corpo += b" " * (-len(corpo) % 4)
    total = 12 + 8 + len(corpo)
    out = (b"glTF" + struct.pack("<II", 2, total)
           + struct.pack("<II", len(corpo), 0x4E4F534A) + corpo)
    if bin_bytes:
        bb = bin_bytes + b"\x00" * (-len(bin_bytes) % 4)
        total += 8 + len(bb)
        out = (b"glTF" + struct.pack("<II", 2, total)
               + struct.pack("<II", len(corpo), 0x4E4F534A) + corpo
               + struct.pack("<II", len(bb), 0x004E4942) + bb)
    return out

def glb_valido(nome):
    # mesh real minima: 1 triangulo POSITION VEC3 no BIN (v44 exige;
    # v43 aceitava ate GLB vazio, furo provado abaixo)
    binb = struct.pack("<9f", 0,0,0, 1,0,0, 0,1,0)
    return glb_doc({"asset": {"version": "2.0", "generator": nome},
                    "scene": 0, "scenes": [{"nodes": [0]}],
                    "nodes": [{"mesh": 0}],
                    "meshes": [{"primitives": [
                        {"attributes": {"POSITION": 0}}]}],
                    "accessors": [{"bufferView": 0,
                                   "componentType": 5126, "count": 3,
                                   "type": "VEC3",
                                   "min": [0,0,0], "max": [1,1,0]}],
                    "bufferViews": [{"buffer": 0,
                                     "byteLength": len(binb)}],
                    "buffers": [{"byteLength": len(binb)}]},
                   bin_bytes=binb)

def checkpoint_real(d, status="done"):
    steps = ["01_fontes", "02_trabalho", "03_relatorio"]
    return {"schema": "ckpt-frentes/1", "front_id": d, "status": status,
            "steps_declared": steps,
            "completed": {x: {"key": "0" * 64,
                              "inputs": {"in.json": "c" * 64},
                              "outputs": {"out/x.json": "b" * 64},
                              "finished_at": 1797270000.0,
                              "duration_s": 1.0} for x in steps},
            "current_step": None, "next_step": None, "seq": 6,
            "spec_hash": "a" * 64, "updated_at": 1797270000.0,
            "params": {}}

def escreve_manifesto(p, formato, entradas, mutacao=None, raw=None):
    """entradas: [(rel, Path)] hash/bytes calculados dos arquivos."""
    if formato == "txt":
        linhas = [f"{sha(fp)}  {rel}" for rel, fp in entradas]
        nome = None  # definido pelo chamador via retorno
        return "\n".join(linhas) + "\n"
    if formato == "json_lista":
        doc = {"clausula": CLAUSULA, "scratch": str(p),
               "arquivos": [{"path": rel, "bytes": fp.stat().st_size,
                             "sha256": sha(fp)}
                            for rel, fp in entradas],
               "nota": "sintetico"}
    else:  # json_dict (kit)
        doc = {"frente": p.name, "gerado_em_unix": 1797270000.0,
               "total_arquivos": len(entradas),
               "arquivos": {rel: {"sha256": sha(fp),
                                  "bytes": fp.stat().st_size}
                            for rel, fp in entradas}}
    if mutacao is not None:
        mutacao(doc)
    texto = json.dumps(doc, indent=1, ensure_ascii=False) + "\n"
    if raw is not None:
        texto = raw(texto, doc)
    return texto

def build_fake(root, folha=None, glbs=None, checkpoint="real",
               fechar=True, fechar_exceto=None, duplicar=False,
               done_modo="token", symlink_folha=False,
               hardlink_folha=False, folha_identica=False,
               manifesto_extra=None, dir_symlink=None,
               folha_no_manifesto=True, formato="txt",
               relatorio="versionado", mutacao_json=None,
               raw_json=None, relatorio_md_extra=False,
               manifesto_divergente=False, folha_duplicada=False,
               alias_folha=False, relatorio_gigante=False,
               relatorio_curto=False, extra_glb_fora=False,
               extra_folha_fora=False):
    scr = Path(root) / "scr"
    for nome, d, v, i in SPECS:
        p_real = (Path(root) / f"real_{nome}") \
            if dir_symlink == nome else (scr / d)
        p = p_real
        (p / "sheets").mkdir(parents=True)
        (p / "out").mkdir(exist_ok=True)
        fmt, rel_modo = formato, relatorio
        if formato == "misto_barriga":
            fmt = "json_lista" if nome.startswith("barriga") else "txt"
            rel_modo = "md" if nome.startswith("barriga") \
                else "versionado"
        rel_nome = "RELATORIO.md" if rel_modo == "md" \
            else f"RELATORIO_{v.upper()}.md"
        conteudo_rel = f"# relatorio sintetico {nome} {v}\n" \
            + "x" * 300 + "\n"
        if relatorio_gigante and nome == "bracos_v7":
            conteudo_rel = "# gigante\n" + "x" * (17 * 1024 * 1024)
        if relatorio_curto:
            conteudo_rel = "# curto\n"
        (p / rel_nome).write_text(conteudo_rel)
        if relatorio_md_extra and nome == "bracos_v7" \
                and rel_nome != "RELATORIO.md":
            (p / "RELATORIO.md").write_text(
                "# relatorio extra divergente fora do manifesto\n"
                + "y" * 300 + "\n")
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
            if checkpoint == "minimo":
                ck_texto = json.dumps({"front_id": d,
                                       "status": "done"}) + "\n"
            elif checkpoint == "dupkeys":
                ck = checkpoint_real(d)
                ck_texto = ('{"status": "running", '
                            + json.dumps(ck)[1:] + "\n")
            elif checkpoint == "status":
                ck_texto = json.dumps(
                    checkpoint_real(d, status="running")) + "\n"
            elif checkpoint == "nan":
                ck_texto = json.dumps(checkpoint_real(d)).replace(
                    "1797270000.0", "NaN") + "\n"
            elif checkpoint == "outputs_vazio":
                ck = checkpoint_real(d)
                for reg in ck["completed"].values():
                    reg["outputs"] = {}
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "finished_futuro":
                ck = checkpoint_real(d)
                for reg in ck["completed"].values():
                    reg["finished_at"] = ck["updated_at"] + 100000.0
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "completed_null":
                ck = checkpoint_real(d)
                ck["completed"] = {x: None for x in ck["completed"]}
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "front_id":
                ck = checkpoint_real("outra-frente-2026-12-14")
                ck_texto = json.dumps(ck) + "\n"
            else:
                ck_texto = json.dumps(checkpoint_real(d)) + "\n"
            (p / "checkpoint.json").write_text(ck_texto)
        if fechar and fechar_exceto != nome \
                and not (fechar_exceto == "barriga"
                         and nome.startswith("barriga")):
            if checkpoint == "ausente":
                (p / "DONE").write_text("fechado\n")
            else:
                ck_hash = sha(p / "checkpoint.json")
                done_txt = {"token": ck_hash,
                            "embutido": "g" + ck_hash + "z",
                            "substring": "a" + ck_hash + "b",
                            "maiusculo": ck_hash.upper(),
                            }[done_modo]
                (p / "DONE").write_text(done_txt + "\n")
            folha_rel = "sheets/folha_v30_lado_a_lado.png"
            if alias_folha and nome == "bracos_v7":
                (p / "sheets_link").symlink_to(
                    p / "sheets", target_is_directory=True)
                folha_rel = "sheets_link/folha_v30_lado_a_lado.png"
            entradas = [(rel_nome, p / rel_nome)]
            if folha_no_manifesto:
                entradas.append((folha_rel, folha_p))
            if folha_duplicada and nome == "bracos_v7":
                copia = p / "sheets" / "folha_copia.png"
                copia.write_bytes(folha_p.read_bytes())
                entradas.append(("sheets/folha_copia.png", copia))
            entradas += [(r, p / r) for r in glb_paths]
            if duplicar:
                entradas.append(entradas[0])
            if manifesto_extra is not None:
                entradas += manifesto_extra(nome, p, folha_p)
            if fmt == "txt":
                texto = escreve_manifesto(p, "txt", entradas)
                (p / f"MANIFESTO_{v.upper()}.txt").write_text(texto)
            else:
                texto = escreve_manifesto(
                    p, fmt, entradas,
                    mutacao=mutacao_json, raw=raw_json)
                (p / "MANIFESTO.json").write_text(texto)
            if extra_glb_fora and nome == "unificado_v11":
                (p / "out" / "modelo_extra.glb").write_bytes(
                    glb_valido("extra"))
            if extra_folha_fora and nome == "bracos_v7":
                (p / "sheets" / "folha_extra.png").write_bytes(
                    png_gradiente(seed=99))
            if manifesto_divergente and nome == "bracos_v7":
                # manifesto extra valido mas divergente (sem GLB)
                linhas = [f"{sha(p / rel_nome)}  {rel_nome}",
                          f"{sha(folha_p)}  "
                          "sheets/folha_v30_lado_a_lado.png"]
                (p / "MANIFESTO_OLD.txt").write_text(
                    "\n".join(linhas) + "\n")
        if dir_symlink == nome:
            scr.mkdir(parents=True, exist_ok=True)
            (scr / d).symlink_to(p_real, target_is_directory=True)
    return scr

def testes():
    res = []
    def reg(nome, ok, detalhe):
        res.append({"teste": nome, "ok": bool(ok), "detalhe": detalhe})
    def regressao(nome, scr, trecho, proc=None):
        # caso ja bloqueado antes: v45 tem de continuar bloqueando
        s45 = G.capturar(scr=scr, proc_fn=proc or LIVRE)
        reg(nome, not s45["liberado_compilar_renderizar"]
            and s45["exit_code_guarda"] == 2
            and any(trecho in m for m in s45["motivos_bloqueio"]),
            f"v45_libera={s45['liberado_compilar_renderizar']} "
            f"motivos45={s45['motivos_bloqueio'][:2]}")
    def furo_ant(nome, scr, trecho):
        s_ant = G44.capturar(scr=scr, proc_fn=LIVRE)
        s45 = G.capturar(scr=scr, proc_fn=LIVRE)
        reg(nome, s_ant["liberado_compilar_renderizar"]
            and not s45["liberado_compilar_renderizar"]
            and s45["exit_code_guarda"] == 2
            and any(trecho in m for m in s45["motivos_bloqueio"]),
            f"v44_libera={s_ant['liberado_compilar_renderizar']} "
            f"v45_libera={s45['liberado_compilar_renderizar']} "
            f"motivos45={s45['motivos_bloqueio'][:2]}")
    def bloqueia(nome, scr, trecho=None):
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        ok = not s["liberado_compilar_renderizar"] \
            and s["exit_code_guarda"] == 2
        if trecho:
            ok = ok and any(trecho in m
                            for m in s["motivos_bloqueio"])
        reg(nome, ok, f"liberado={s['liberado_compilar_renderizar']} "
                      f"motivos={s['motivos_bloqueio'][:2]}")
    with tempfile.TemporaryDirectory(prefix="v45-snap-") as td:
        td = Path(td)
        scr = build_fake(td / "t1")
        s1 = G.capturar(scr=scr, proc_fn=LIVRE)
        s2 = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("liberado_sintetico_txt_glb_unico_folha_320x240",
            s1["liberado_compilar_renderizar"]
            and s1["exit_code_guarda"] == 0
            and s1["trio"]["unificado_v11"]["glbs_fechados"][0]
            ["asset_version"] == "2.0"
            and s1["trio"]["barriga_v19"]["fechou_hash_folha_glb"],
            f"digest={s1['digest']}")
        reg("determinismo_digest", s1["digest"] == s2["digest"],
            "mesmo conteudo, mesmo digest")
        reg("digest_vincula_codigo_da_guarda",
            s1["proprio_sha256"]["scripts/guarda_snapshot_v45.py"]
            == sha(BASE / "scripts" / "guarda_snapshot_v45.py"),
            "sha256 da guarda no proprio/material do digest")
        # FORMATO herdado: json+md libera v44 e v45
        for nome, fmt in [("decisao_json_lista_relatorio_md_libera",
                           "json_lista"),
                          ("decisao_json_dict_relatorio_md_libera",
                           "json_dict"),
                          ("decisao_misto_barriga_json_md_libera",
                           "misto_barriga")]:
            scr = build_fake(td / nome, formato=fmt,
                             relatorio="md" if fmt != "misto_barriga"
                             else "versionado")
            s45 = G.capturar(scr=scr, proc_fn=LIVRE)
            s_ant = G44.capturar(scr=scr, proc_fn=LIVRE)
            reg(nome, s45["liberado_compilar_renderizar"]
                and s_ant["liberado_compilar_renderizar"],
                f"v45_libera={s45['liberado_compilar_renderizar']} "
                f"v44_libera={s_ant['liberado_compilar_renderizar']} "
                f"(formato aceito herdado, sem afrouxar)")
        # RISCOS JSON: bloqueiam v45 (sem afrouxar conteudo)
        def mut_chave_extra(doc):
            doc["arquivos"][0]["extra"] = 1
        def mut_bytes_bool(doc):
            doc["arquivos"][0]["bytes"] = True
        def mut_bytes_errado(doc):
            doc["arquivos"][0]["bytes"] += 1
        def mut_sha_maiusculo(doc):
            doc["arquivos"][0]["sha256"] = \
                doc["arquivos"][0]["sha256"].upper()
        def mut_hash_errado(doc):
            doc["arquivos"][0]["sha256"] = "0" * 64
        def mut_path_traversal(doc):
            doc["arquivos"][0]["path"] = "../fora.md"
        def mut_path_nao_canonico(doc):
            doc["arquivos"][1]["path"] = \
                "./sheets/folha_v30_lado_a_lado.png"
        def mut_duplicata(doc):
            doc["arquivos"].append(dict(doc["arquivos"][0]))
        def mut_si_mesmo(doc):
            doc["arquivos"].append({"path": "MANIFESTO.json",
                                    "bytes": 1, "sha256": "0" * 64})
        def mut_scratch(doc):
            doc["scratch"] = "/tmp/outra-frente-v9-2026-12-14"
        for nome, mut, trecho in [
                ("json_chave_extra_entrada_bloqueia", mut_chave_extra,
                 "exatamente path/sha256/bytes"),
                ("json_bytes_bool_bloqueia", mut_bytes_bool,
                 "bytes nao-inteiro"),
                ("json_bytes_errado_bloqueia", mut_bytes_errado,
                 "bytes nao confere"),
                ("json_sha_maiusculo_bloqueia", mut_sha_maiusculo,
                 "sha256 nao-hex64"),
                ("json_hash_errado_bloqueia", mut_hash_errado,
                 "hash nao confere"),
                ("json_path_traversal_bloqueia", mut_path_traversal,
                 "nao-canonico"),
                ("json_path_nao_canonico_bloqueia",
                 mut_path_nao_canonico, "nao-canonico"),
                ("json_duplicata_bloqueia", mut_duplicata,
                 "path duplicado"),
                ("json_lista_si_mesmo_bloqueia", mut_si_mesmo,
                 "lista a si mesmo"),
                ("json_scratch_divergente_bloqueia", mut_scratch,
                 "scratch divergente")]:
            bloqueia(nome, build_fake(
                td / nome, formato="json_lista", relatorio="md",
                mutacao_json=mut), trecho)
        def raw_dup_key(texto, doc):
            return texto.replace('"arquivos": {',
                                 '"arquivos": {"RELATORIO.md": '
                                 '{"bytes": 1, "sha256": "'
                                 + "0" * 64 + '"},', 1)
        bloqueia("json_dict_chave_duplicada_bloqueia", build_fake(
            td / "jdup", formato="json_dict", relatorio="md",
            raw_json=raw_dup_key), "objeto JSON estrito")
        def mut_total(doc):
            doc["total_arquivos"] += 1
        bloqueia("json_total_arquivos_divergente_bloqueia",
                   build_fake(td / "jtotal", formato="json_dict",
                              relatorio="md", mutacao_json=mut_total),
                   "total_arquivos divergente")
        bloqueia("json_folha_branca_bloqueia_conteudo", build_fake(
            td / "jbranca", formato="json_lista", relatorio="md",
            folha=lambda i, n: png_solida()), "em branco")
        bloqueia("json_glb_falso_bloqueia_conteudo", build_fake(
            td / "jglb", formato="json_lista", relatorio="md",
            glbs={"unificado_v11": [b"nao sou glb " * 10]}),
            "GLB invalido")
        bloqueia("json_symlink_folha_bloqueia", build_fake(
            td / "jsym", formato="json_lista", relatorio="md",
            symlink_folha=True), "symlink")
        bloqueia("relatorio_md_curto_bloqueia", build_fake(
            td / "mdcurto", formato="json_lista", relatorio="md",
            relatorio_curto=True), "curto")
        # RELATORIO.md em diretorio SEM versao nao vale (direto)
        p_sem = td / "frente-sem-versao"
        (p_sem / "sheets").mkdir(parents=True)
        (p_sem / "RELATORIO.md").write_text("# x\n" + "x" * 300)
        estado = G.frente_estado(p_sem, "v9")
        reg("relatorio_md_dir_sem_versao_bloqueia",
            any("sem RELATORIO" in m for m in estado["motivos"]),
            f"motivos={estado['motivos'][:2]}")
        # FUROS v43 herdados: v44 ja bloqueava, v45 mantem (regressao)
        glb_vazio = glb_doc({"asset": {"version": "2.0"},
                             "scene": 0, "scenes": [{"nodes": []}]})
        regressao("regressao_furo43_glb_vazio_sem_mesh",
               build_fake(td / "g_vazio",
                          glbs={"unificado_v11": [glb_vazio]}),
               "GLB invalido")
        import base64 as _b64
        glb_data_ruim = glb_doc(
            {"asset": {"version": "2.0"},
             "buffers": [{"uri": "data:application/octet-stream;"
                                  "base64,!!!invalido!!!",
                          "byteLength": 16}]})
        regressao("regressao_furo43_glb_data_uri_base64_invalido",
               build_fake(td / "g_data",
                          glbs={"unificado_v11": [glb_data_ruim]}),
               "GLB invalido")
        glb_data_curto = glb_doc(
            {"asset": {"version": "2.0"},
             "buffers": [{"uri": "data:application/octet-stream;"
                                  "base64," + _b64.b64encode(
                                      b"\x00" * 4).decode(),
                          "byteLength": 9999}]})
        regressao("regressao_furo43_glb_data_uri_comprimento_divergente",
               build_fake(td / "g_datacurto",
                          glbs={"unificado_v11": [glb_data_curto]}),
               "GLB invalido")
        regressao("regressao_furo43_glb_extra_out_fora_manifesto",
               build_fake(td / "g_extra_glb", extra_glb_fora=True),
               "GLB extra fora do manifesto")
        regressao("regressao_furo43_folha_extra_sheets_fora_manifesto",
               build_fake(td / "g_extra_folha",
                          extra_folha_fora=True),
               "folha extra fora do manifesto")
        regressao("regressao_furo43_done_token_maiusculo",
               build_fake(td / "g_done", done_modo="maiusculo"),
               "token isolado")
        regressao("regressao_furo43_checkpoint_updated_at_nan",
               build_fake(td / "g_nan", checkpoint="nan"),
               "objeto JSON estrito")
        regressao("regressao_furo43_checkpoint_completed_null",
               build_fake(td / "g_compnull",
                          checkpoint="completed_null"),
               "completed invalido")

        # FUROS v44: v44 libera, v45 bloqueia (mesmo sintetico)
        def furo_mut(nome, mut, trecho):
            scr = build_fake(td / nome)
            mut(scr)
            s_ant = G44.capturar(scr=scr, proc_fn=LIVRE)
            s45 = G.capturar(scr=scr, proc_fn=LIVRE)
            reg(nome, s_ant["liberado_compilar_renderizar"]
                and not s45["liberado_compilar_renderizar"]
                and s45["exit_code_guarda"] == 2
                and any(trecho in m for m in s45["motivos_bloqueio"]),
                f"v44_libera={s_ant['liberado_compilar_renderizar']} "
                f"v45_libera={s45['liberado_compilar_renderizar']} "
                f"motivos45={s45['motivos_bloqueio'][:2]}")
        def _extra_glb_sub(scr):
            d = scr / "corpo-unificado-v11-2026-12-14" / "out" / "sub"
            d.mkdir(); (d / "modelo_extra.glb").write_bytes(
                glb_valido("extra-sub"))
        furo_mut("furo44_glb_extra_out_subpasta", _extra_glb_sub,
                 "GLB extra fora do manifesto: out/sub/")
        def _extra_folha_sub(scr):
            d = scr / "titjob-bracos-v7-2026-12-14" / "sheets" / "sub"
            d.mkdir(); (d / "folha_extra.png").write_bytes(
                png_gradiente(seed=98))
        furo_mut("furo44_folha_extra_sheets_subpasta",
                 _extra_folha_sub,
                 "folha extra fora do manifesto: sheets/sub/")
        def _extra_png_out(scr):
            (scr / "titjob-bracos-v7-2026-12-14" / "out"
             / "render_extra.png").write_bytes(png_gradiente(seed=97))
        furo_mut("furo44_png_extra_out_sem_folha_no_nome",
                 _extra_png_out,
                 "folha extra fora do manifesto: out/render_extra.png")
        def glb_pos(ct, cnt, minmax=True, scene=True, stride=None,
                    nome="pos"):
            binb = b"\x00" * 36
            ac = {"bufferView": 0, "componentType": ct, "count": cnt,
                  "type": "VEC3"}
            if minmax:
                ac["min"] = [0, 0, 0]; ac["max"] = [1, 1, 0]
            bv = {"buffer": 0, "byteLength": len(binb)}
            if stride:
                bv["byteStride"] = stride
            doc = {"asset": {"version": "2.0", "generator": nome},
                   "meshes": [{"primitives": [
                       {"attributes": {"POSITION": 0}}]}],
                   "accessors": [ac], "bufferViews": [bv],
                   "buffers": [{"byteLength": len(binb)}]}
            if scene:
                doc.update({"scene": 0, "scenes": [{"nodes": [0]}],
                            "nodes": [{"mesh": 0}]})
            return glb_doc(doc, bin_bytes=binb)
        furo_ant("furo44_glb_position_ubyte", build_fake(
            td / "p_ubyte",
            glbs={"unificado_v11": [glb_pos(5121, 3, nome="ub")]}),
            "GLB invalido")
        furo_ant("furo44_glb_position_count1", build_fake(
            td / "p_count1",
            glbs={"unificado_v11": [glb_pos(5126, 1, nome="c1")]}),
            "GLB invalido")
        furo_ant("furo44_glb_position_sem_minmax", build_fake(
            td / "p_semmm",
            glbs={"unificado_v11": [glb_pos(5126, 3, minmax=False,
                                            nome="smm")]}),
            "GLB invalido")
        furo_ant("furo44_glb_mesh_orfa_sem_scene", build_fake(
            td / "p_orfa",
            glbs={"unificado_v11": [glb_pos(5126, 3, scene=False,
                                            nome="orfa")]}),
            "GLB invalido")
        furo_ant("furo44_glb_bytestride_estoura_bufferview",
                 build_fake(
                     td / "p_stride",
                     glbs={"unificado_v11": [glb_pos(
                         5126, 3, stride=100, nome="stride")]}),
                 "GLB invalido")
        furo_ant("furo44_checkpoint_outputs_vazio", build_fake(
            td / "p_outvazio", checkpoint="outputs_vazio"),
            "completed invalido")
        furo_ant("furo44_checkpoint_finished_futuro", build_fake(
            td / "p_futuro", checkpoint="finished_futuro"),
            "completed invalido")
        # proj/renders/raiz-ref AVALIADOS: libera v44 E v45 (trabalho
        # real; varrer = falso positivo permanente, limite declarado)
        def _trabalho(scr):
            p = scr / "maos-v16-2026-12-14"
            (p / "proj").mkdir(); (p / "renders").mkdir()
            (p / "proj" / "trabalho.glb").write_bytes(
                glb_valido("trab"))
            (p / "renders" / "render_trabalho.png").write_bytes(
                png_gradiente(seed=96))
            (p / "v30_f080.png").write_bytes(png_gradiente(seed=95))
        scr = build_fake(td / "proj_renders_fora")
        _trabalho(scr)
        reg("avaliado_proj_renders_raiz_ref_fora_sem_falso_positivo",
            G44.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"]
            and G.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"],
            "proj/renders trabalho + PNG referencia raiz liberam "
            "nas duas; limite declarado, nao furo fechavel sem FP")
        # REGRESSAO furos antigos (v45 mantem)
        seq44 = iter([(0, []), (1, ["res://render.gd"]),
                      (1, ["res://render.gd"])])
        regressao("regressao_fila_godot_surge_depois_da_leitura",
                  build_fake(td / "f_fila"), "fila ocupada",
                  proc=lambda: next(seq44))
        regressao("regressao_done_token_embutido_g_hash_z",
             build_fake(td / "f_done", done_modo="embutido"),
             "token isolado")
        regressao("regressao_checkpoint_minimo_forjado",
             build_fake(td / "f_ckmin", checkpoint="minimo"),
             "checkpoint schema")
        regressao("regressao_checkpoint_chave_duplicada_status",
             build_fake(td / "f_ckdup", checkpoint="dupkeys"),
             "objeto JSON estrito")
        glb_uri = glb_doc({"asset": {"version": "2.0"},
                           "buffers": [{"uri": "externo.bin",
                                        "byteLength": 16}]})
        regressao("regressao_glb_uri_externa_fora_do_manifesto",
             build_fake(td / "f_uri",
                        glbs={"unificado_v11": [glb_uri]}),
             "GLB invalido")
        glb_buf = glb_doc({"asset": {"version": "2.0"},
                           "buffers": [{"byteLength": 9999}]},
                          bin_bytes=b"\x00" * 16)
        regressao("regressao_glb_buffers_maior_que_bin",
             build_fake(td / "f_buf",
                        glbs={"unificado_v11": [glb_buf]}),
             "GLB invalido")
        glb_ver = glb_doc({"asset": {"version": "2.x"}})
        regressao("regressao_glb_asset_version_2x",
             build_fake(td / "f_ver",
                        glbs={"unificado_v11": [glb_ver]}),
             "GLB invalido")
        regressao("regressao_relatorio_gigante_teto_pre_leitura",
             build_fake(td / "f_gig", relatorio_gigante=True),
             "teto pre-leitura")
        regressao("regressao_manifesto_extra_divergente_ignorado",
             build_fake(td / "f_man", manifesto_divergente=True),
             "manifestos divergentes")
        regressao("regressao_relatorio_md_extra_fora_manifesto",
             build_fake(td / "f_relmd", relatorio_md_extra=True),
             "nao inclui todo RELATORIO")
        regressao("regressao_folha_alfa128_semitransparente",
             build_fake(td / "f_alfa",
                        folha=lambda i, n: png_rgba_alfa(128,
                                                         seed=i * 37)),
             "em branco")
        regressao("regressao_folha_duplicada_intra_frente",
             build_fake(td / "f_dupfolha", folha_duplicada=True),
             "duplicada intra-frente")
        regressao("regressao_alias_symlink_intermediario_interno",
             build_fake(td / "f_alias", alias_folha=True),
             "componente symlink")
        # REGRESSAO v44 (bloqueia/libera igual)
        bloqueia("regressao_sem_glb_unificado", build_fake(
            td / "r1", glbs={"unificado_v11": []}),
            "GLB unico exigido")
        bloqueia("regressao_dois_glb_unificado", build_fake(
            td / "r2", glbs={"unificado_v11": [glb_valido("a"),
                                               glb_valido("b")]}),
            "GLB unico exigido")
        bloqueia("regressao_folha_thumbnail", build_fake(
            td / "r3", folha=lambda i, n: png_gradiente(64, 48,
                                                        i * 37)),
            "abaixo do tamanho minimo")
        bloqueia("regressao_checkpoint_status_running", build_fake(
            td / "r4", checkpoint="status"), "status != done")
        bloqueia("regressao_checkpoint_front_id_errado", build_fake(
            td / "r5", checkpoint="front_id"), "front_id !=")
        bloqueia("regressao_folha_identica_entre_frentes",
                   build_fake(td / "r6", folha_identica=True),
                   "folha identica entre frentes")
        bloqueia("regressao_hardlink_folha", build_fake(
            td / "r7", hardlink_folha=True), "hardlink")
        bloqueia("regressao_diretorio_symlink", build_fake(
            td / "r8", dir_symlink="unificado_v11"),
            "diretorio da frente e symlink")
        bloqueia("regressao_barriga_aberta", build_fake(
            td / "r9", fechar_exceto="barriga"), "barriga_v19:")
        bloqueia("regressao_folha_branca", build_fake(
            td / "r10", folha=lambda i, n: png_solida()), "em branco")
        bloqueia("regressao_paleta_trns_alfa0", build_fake(
            td / "r11",
            folha=lambda i, n: png_paleta_trns(0, seed=i * 37)),
            "em branco")
        scr = build_fake(
            td / "r12",
            folha=lambda i, n: png_paleta_trns(255, seed=i * 37))
        reg("regressao_paleta_trns_alfa255_libera",
            G.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"], "alfa255 libera")
        bloqueia("regressao_manifesto_duplicata", build_fake(
            td / "r13", duplicar=True), "path duplicado")
        bloqueia("regressao_done_substring", build_fake(
            td / "r14", done_modo="substring"), "token isolado")
        bloqueia("regressao_folha_fora_manifesto", build_fake(
            td / "r15", folha_no_manifesto=False), "sem folha")
        scr = build_fake(td / "r16")
        d0 = G.capturar(scr=scr, proc_fn=LIVRE)["digest"]
        alvo = scr / "titjob-bracos-v7-2026-12-14" / "RELATORIO_V7.md"
        alvo.write_text(alvo.read_text() + "mutacao TOCTOU\n")
        v = G.verificar(d0, scr=scr, proc_fn=LIVRE)
        reg("regressao_mutacao_verificar_rejeita",
            not v["autoriza_godot_agora"] and not v["digest_confere"],
            f"motivos={v['motivos_bloqueio'][:1]}")
        scr = build_fake(td / "r17")
        so = G.capturar(scr=scr, proc_fn=lambda: (1, ["render.gd"]))
        reg("regressao_fila_ocupada_exit2",
            not so["liberado_compilar_renderizar"]
            and so["exit_code_guarda"] == 2,
            f"motivos={so['motivos_bloqueio']}")
        scr = build_fake(td / "r18")
        alvo = scr / "titjob-bracos-v7-2026-12-14" / "RELATORIO_V7.md"
        s = G.capturar(scr=scr, proc_fn=LIVRE,
                       hook=lambda: alvo.write_text(
                           alvo.read_text() + "durante\n"))
        reg("regressao_leitura_rasgada_invalida",
            not s["leitura_consistente"]
            and not s["liberado_compilar_renderizar"],
            "passa1 != passa2")
        scr = build_fake(td / "r19", fechar=False)
        sb = G.capturar(scr=scr, proc_fn=LIVRE)
        for nome, d, v_, _i in SPECS:
            p = scr / d
            (p / "DONE").write_text(sha(p / "checkpoint.json") + "\n")
            rel = f"RELATORIO_{v_.upper()}.md"
            (p / f"MANIFESTO_{v_.upper()}.txt").write_text(
                f"{sha(p / rel)}  {rel}\n"
                f"{sha(p / 'sheets' / 'folha_v30_lado_a_lado.png')}  "
                "sheets/folha_v30_lado_a_lado.png\n"
                f"{sha(p / 'out' / 'modelo.glb')}  out/modelo.glb\n")
        v = G.verificar(sb["digest"], scr=scr, proc_fn=LIVRE)
        reg("regressao_snapshot_velho_nao_autoriza",
            not sb["liberado_compilar_renderizar"]
            and v["liberado_compilar_renderizar"]
            and not v["autoriza_godot_agora"],
            "exige snapshot novo/frente nova, sem polling")
        # PNG direto spec estrito (herdado)
        ihdr = struct.pack(">IIBBBBB", 100000, 100000, 8, 2, 0, 0, 0)
        gigante = (G.PNG_SIG + chunk(b"IHDR", ihdr)
                   + chunk(b"IDAT", zlib.compress(b"\x00" * 100))
                   + chunk(b"IEND", b""))
        t0 = time.time()
        reg("regressao_ihdr_gigante_teto_anti_bomba",
            G.png_info_bytes(gigante) is None
            and time.time() - t0 < 5, "info=None rapido")
        reg("regressao_png_crc_trailing_texto_invalidos",
            G.png_info_bytes(png_gradiente(64, 48) + b"X") is None
            and G.png_info_bytes(b"nao sou png " * 10) is None,
            "PNG completa spec-estrito")
    return res

def main():
    try:
        os.nice(10)
    except OSError:
        pass
    res = testes()  # pre-checagem: bug nao queima o snapshot unico
    (BASE / "out").mkdir(exist_ok=True)
    (BASE / "out/testes_snapshot_v45.json").write_text(json.dumps(
        {"testes": res, "ok": sum(r["ok"] for r in res),
         "total": len(res),
         "nota": "sintetico em tmp; furos provados importando a "
                 "guarda v44 no mesmo sintetico + regressao v44; "
                 "trio real so no snapshot unico apos testes ok"},
        indent=1, ensure_ascii=False) + "\n")
    print(f"testes sinteticos {sum(r['ok'] for r in res)}/{len(res)} ok")
    for r in res:
        print((" OK " if r["ok"] else "FAIL"), r["teste"])
    if not all(r["ok"] for r in res):
        print("testes falharam: snapshot unico NAO capturado")
        raise SystemExit(1)
    snap = G.capturar()  # snapshot UNICO real NOVO: a decisao da frente
    (BASE / "out/snapshot_v45.json").write_text(
        json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
    contrato = {
        "clausula": CLAUSULA,
        "snapshot_digest": snap["digest"],
        "snapshot_capturado_em_utc": snap["capturado_em_utc"],
        "liberado": snap["liberado_compilar_renderizar"],
        "exit_code_guarda": snap["exit_code_guarda"],
        "motivos_bloqueio": snap["motivos_bloqueio"],
        "decisao_formato": "ACEITAR MANIFESTO.json conferivel "
            "(lista path/sha256/bytes ou dict path->{sha256,bytes}, "
            "canonico, sem duplicata/chave duplicada/symlink, "
            "bytes+hash sobre os mesmos bytes) + RELATORIO.md exato "
            "em diretorio versionado, herdado sem afrouxar; "
            "v45 endurece extra-recursivo-entrega/POSITION-float-"
            "count-minmax/mesh-referenciada/byteStride/completed-"
            "outputs-finished; proj/renders fora avaliado sem "
            "falso positivo (trabalho real); herda v44 GLB-"
            "conteudo/data-URI/DONE-exato/JSON-finito/completed",
        "trio": "bracos v7/maos v16/unificado v11 (GLB unico "
                "autocontido com mesh valido no manifesto) + "
                "barriga-umbigo v19; squeeze v44 fechada por hash "
                "(etapa 01); "
                "folha PNG completa nao-branca alfa-correto "
                ">=320x240 no manifesto",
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
                          "x .scn; verificar(digest) identico antes "
                          "de cada Godot",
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
    (BASE / "out/contrato_render_v45.json").write_text(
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
