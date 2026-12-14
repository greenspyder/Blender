#!/usr/bin/env python3
"""02_snapshot_offline v49: (1) testes sinteticos PRIMEIRO
(pre-checagem p/ nao queimar o snapshot unico): furos REAIS da v48
importando a guarda v48 no MESMO sintetico/descritor (v48 liberava
hide extra body*/body.011*/variante body_010, rotulo Lucas negado,
distancia 0,001/100 m, margem 0,49, aspecto 640x100000, referencia
V30 solta/sem-equivalente sem motivo, campo contraditorio, zoom
livre, descritor sem arquivo/folha_sha256/painel reusado, versao
mais nova com sufixo/sem data/caixa alta; v49 bloqueia todos) +
template amarrado/sem-equivalente com motivo/diagnostico
conta=false/mesma-ou-velha com sufixo liberando (sem falso
positivo) + regressao v48 integral (vistas Lucas 17:25 + furos
v47/v46/v45/v44/v43 mantidos; comparacao com a guarda anterior
renomeia temporariamente barriga-v25, alvo novo da v49, p/ a v48
avaliar o mesmo conteudo no alvo dela -- versao-alvo nao e furo)
+ avaliados proj/renders/scripts/testes/prints-listado/raiz-ref/
GLB completo liberando nas duas. Trio real intocado, sem Godot.
(2) So com testes ok: UM snapshot real NOVO trio+barriga v25 (sem
polling/re-checagem; bloqueado=exit2). Saidas:
out/snapshot_v49.json, out/testes_snapshot_v49.json,
out/contrato_render_v49.json."""
import hashlib, importlib.util, json, os, struct, sys, tempfile, time
import zlib
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "scripts"))
import guarda_snapshot_v49 as G
_spec = importlib.util.spec_from_file_location(
    "guarda_snapshot_v48",
    BASE.parent / "titjob-squeeze-v48-2026-12-14" / "scripts"
    / "guarda_snapshot_v48.py")
G48 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(G48)

CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
            "pose/enquadramento do vídeo ou declarar sem equivalente "
            "direto; print isolado não basta; portão `max_local`; "
            "Lucas/PC/S25 portão final.")
LIVRE = lambda: (0, [])
W, H = 320, 240
# uniao barriga v15/v17/v19/v20/v21/v23/v25: mesmo sintetico
# serve v48/v49; cada guarda ve so a sua barriga (v23 x v25)
SPECS = [("bracos_v7", "titjob-bracos-v7-2026-12-14", "v7", 0),
         ("maos_v16", "maos-v16-2026-12-14", "v16", 1),
         ("unificado_v11", "corpo-unificado-v11-2026-12-14", "v11", 2),
         ("barriga_v15", "barriga-umbigo-v15-2026-12-14", "v15", 3),
         ("barriga_v17", "barriga-umbigo-v17-2026-12-14", "v17", 3),
         ("barriga_v19", "barriga-umbigo-v19-2026-12-14", "v19", 3),
         ("barriga_v21", "barriga-umbigo-v20-2026-12-14", "v20", 4),
         ("barriga_v21", "barriga-umbigo-v21-2026-12-14", "v21", 5),
         ("barriga_v23", "barriga-umbigo-v23-2026-12-14", "v23", 6),
         ("barriga_v25", "barriga-umbigo-v25-2026-12-14", "v25", 7)]


def capturar_ant(scr):
    """Guarda v48 sobre o mesmo sintetico, no alvo dela: renomeia
    temporariamente barriga-v25 (alvo novo v49) p/ fora do padrao
    de versao e restaura. Conteudo avaliado identico; troca de
    versao-alvo nao e furo nem falso positivo."""
    alvo = Path(scr) / "barriga-umbigo-v25-2026-12-14"
    oculto = Path(scr) / "barriga-umbigo-v25-oculto-ant"
    renomeou = alvo.exists() and not oculto.exists()
    if renomeou:
        alvo.rename(oculto)
    try:
        return G48.capturar(scr=scr, proc_fn=LIVRE)
    finally:
        if renomeou:
            oculto.rename(alvo)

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

def _canon(obj):
    return json.dumps(obj, sort_keys=True, ensure_ascii=False,
                      separators=(",", ":"))

def spec_fake(d):
    return {"front_id": d, "schema": "ckpt-frentes/1", "params": {},
            "steps": [
                {"name": "01_fontes", "fn": "cmd", "version": 1,
                 "params": {}, "inputs": ["in.json"],
                 "outputs": ["out/passo1.json"]},
                {"name": "02_trabalho", "fn": "cmd", "version": 1,
                 "params": {}, "inputs": ["out/passo1.json"],
                 "outputs": ["out/passo2.json"]},
                {"name": "03_relatorio", "fn": "manual", "version": 1,
                 "params": {}, "inputs": ["out/passo2.json"],
                 "outputs": ["out/passo3.json"]}]}

def checkpoint_real(d, p=None, status="done"):
    # kit-consistente: spec_hash/key/inputs/outputs reais (v46
    # amarra; guarda antiga ignorava front.json)
    spec = spec_fake(d)
    base_t = time.time() - 3600
    completed = {}
    for etapa in spec["steps"]:
        ih = {rel: sha(p / rel) for rel in etapa["inputs"]}
        completed[etapa["name"]] = {
            "key": hashlib.sha256(_canon({
                "name": etapa["name"], "fn": etapa["fn"],
                "v": etapa["version"],
                "params": {**spec["params"],
                           **etapa.get("params", {})},
                "inputs": ih}).encode()).hexdigest(),
            "inputs": ih,
            "outputs": {rel: sha(p / rel)
                        for rel in etapa["outputs"]},
            "finished_at": base_t, "duration_s": 1.0}
    return {"schema": "ckpt-frentes/1", "front_id": d,
            "status": status,
            "steps_declared": [e["name"] for e in spec["steps"]],
            "completed": completed,
            "current_step": None, "next_step": None, "seq": 6,
            "spec_hash": hashlib.sha256(
                _canon(spec).encode()).hexdigest(),
            "updated_at": base_t + 10, "params": {}}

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
        (p / "in.json").write_text("{}\n")
        for k in (1, 2, 3):
            (p / "out" / f"passo{k}.json").write_text(
                json.dumps({"passo": k, "frente": nome}) + "\n")
        (p / "front.json").write_text(
            json.dumps(spec_fake(d), indent=1) + "\n")
        if checkpoint != "ausente":
            if checkpoint == "minimo":
                ck_texto = json.dumps({"front_id": d,
                                       "status": "done"}) + "\n"
            elif checkpoint == "dupkeys":
                ck = checkpoint_real(d, p)
                ck_texto = ('{"status": "running", '
                            + json.dumps(ck)[1:] + "\n")
            elif checkpoint == "status":
                ck_texto = json.dumps(
                    checkpoint_real(d, p, status="running")) + "\n"
            elif checkpoint == "nan":
                ck = checkpoint_real(d, p)
                ck_texto = json.dumps(ck).replace(
                    repr(ck["updated_at"]), "NaN") + "\n"
            elif checkpoint == "outputs_vazio":
                ck = checkpoint_real(d, p)
                for reg in ck["completed"].values():
                    reg["outputs"] = {}
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "finished_futuro":
                ck = checkpoint_real(d, p)
                for reg in ck["completed"].values():
                    reg["finished_at"] = ck["updated_at"] + 100000.0
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "completed_null":
                ck = checkpoint_real(d, p)
                ck["completed"] = {x: None for x in ck["completed"]}
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "spec_hash_errado":
                ck = checkpoint_real(d, p)
                ck["spec_hash"] = "a" * 64
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "steps_inventados":
                ck = checkpoint_real(d, p)
                ck["steps_declared"] = ["x1", "x2", "x3"]
                ck["completed"] = {
                    novo: ck["completed"][velho] for novo, velho in
                    zip(ck["steps_declared"],
                        ["01_fontes", "02_trabalho",
                         "03_relatorio"])}
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "output_hash_inventado":
                ck = checkpoint_real(d, p)
                ck["completed"]["03_relatorio"]["outputs"] = {
                    "out/passo3.json": "b" * 64}
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "key_errada":
                ck = checkpoint_real(d, p)
                ck["completed"]["02_trabalho"]["key"] = "0" * 64
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "input_hash_inventado":
                ck = checkpoint_real(d, p)
                ck["completed"]["01_fontes"]["inputs"] = {
                    "in.json": "c" * 64}
                # key recomputada sobre o input inventado p/ isolar
                ck["completed"]["01_fontes"]["key"] = \
                    hashlib.sha256(_canon({
                        "name": "01_fontes", "fn": "cmd", "v": 1,
                        "params": {},
                        "inputs": {"in.json": "c" * 64}}
                        ).encode()).hexdigest()
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "futuro_coerente":
                ck = checkpoint_real(d, p)
                futuro = time.time() + 100000
                ck["updated_at"] = futuro
                for reg in ck["completed"].values():
                    reg["finished_at"] = futuro - 10
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "params_divergente":
                ck = checkpoint_real(d, p)
                ck["params"] = {"dose": 1}
                ck_texto = json.dumps(ck) + "\n"
            elif checkpoint == "front_id":
                ck = checkpoint_real("outra-frente-2026-12-14", p)
                ck_texto = json.dumps(ck) + "\n"
            else:
                ck_texto = json.dumps(checkpoint_real(d, p)) + "\n"
            (p / "checkpoint.json").write_text(ck_texto)
            if checkpoint == "sem_front":
                (p / "front.json").unlink()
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
                            "lixo": ck_hash + "\nlixo extra",
                            "prefixo": "fechado: " + ck_hash,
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
        # caso ja bloqueado antes: v48 tem de continuar bloqueando
        s49 = G.capturar(scr=scr, proc_fn=proc or LIVRE)
        reg(nome, not s49["liberado_compilar_renderizar"]
            and s49["exit_code_guarda"] == 2
            and any(trecho in m for m in s49["motivos_bloqueio"]),
            f"v49_libera={s49['liberado_compilar_renderizar']} "
            f"motivos49={s49['motivos_bloqueio'][:2]}")
    def furo_ant_herdado(nome, scr, trecho):
        # furo ja fechado antes: v49 tem de continuar bloqueando
        s49 = G.capturar(scr=scr, proc_fn=LIVRE)
        reg(nome, not s49["liberado_compilar_renderizar"]
            and s49["exit_code_guarda"] == 2
            and any(trecho in m for m in s49["motivos_bloqueio"]),
            f"v49_libera={s49['liberado_compilar_renderizar']} "
            f"motivos49={s49['motivos_bloqueio'][:2]}")
    def bloqueia(nome, scr, trecho=None):
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        ok = not s["liberado_compilar_renderizar"] \
            and s["exit_code_guarda"] == 2
        if trecho:
            ok = ok and any(trecho in m
                            for m in s["motivos_bloqueio"])
        reg(nome, ok, f"liberado={s['liberado_compilar_renderizar']} "
                      f"motivos={s['motivos_bloqueio'][:2]}")
    with tempfile.TemporaryDirectory(prefix="v49-snap-") as td:
        td = Path(td)
        scr = build_fake(td / "t1")
        s1 = G.capturar(scr=scr, proc_fn=LIVRE)
        s2 = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("liberado_sintetico_txt_glb_unico_folha_320x240",
            s1["liberado_compilar_renderizar"]
            and s1["exit_code_guarda"] == 0
            and s1["trio"]["unificado_v11"]["glbs_fechados"][0]
            ["asset_version"] == "2.0"
            and s1["trio"]["barriga_v25"]["fechou_hash_folha_glb"],
            f"digest={s1['digest']}")
        reg("determinismo_digest", s1["digest"] == s2["digest"],
            "mesmo conteudo, mesmo digest")
        reg("digest_vincula_codigo_da_guarda",
            s1["proprio_sha256"]["scripts/guarda_snapshot_v49.py"]
            == sha(BASE / "scripts" / "guarda_snapshot_v49.py"),
            "sha256 da guarda no proprio/material do digest")
        # FORMATO herdado: json+md libera v48 e v49
        for nome, fmt in [("decisao_json_lista_relatorio_md_libera",
                           "json_lista"),
                          ("decisao_json_dict_relatorio_md_libera",
                           "json_dict"),
                          ("decisao_misto_barriga_json_md_libera",
                           "misto_barriga")]:
            scr = build_fake(td / nome, formato=fmt,
                             relatorio="md" if fmt != "misto_barriga"
                             else "versionado")
            s49 = G.capturar(scr=scr, proc_fn=LIVRE)
            s_ant = capturar_ant(scr)
            reg(nome, s49["liberado_compilar_renderizar"]
                and s_ant["liberado_compilar_renderizar"],
                f"v49_libera={s49['liberado_compilar_renderizar']} "
                f"v49_libera={s_ant['liberado_compilar_renderizar']} "
                f"(formato aceito herdado, sem afrouxar)")
        # RISCOS JSON: bloqueiam v48 (sem afrouxar conteudo)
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
        # FUROS v43 herdados: v48 ja bloqueava, v49 mantem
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
               "DONE nao e exatamente")
        regressao("regressao_furo43_checkpoint_updated_at_nan",
               build_fake(td / "g_nan", checkpoint="nan"),
               "objeto JSON estrito")
        regressao("regressao_furo43_checkpoint_completed_null",
               build_fake(td / "g_compnull",
                          checkpoint="completed_null"),
               "completed invalido")

        # FUROS v44 herdados: v48 ja bloqueava, v49 mantem
        def regressao_mut(nome, mut, trecho):
            scr = build_fake(td / nome)
            mut(scr)
            s49 = G.capturar(scr=scr, proc_fn=LIVRE)
            reg(nome, not s49["liberado_compilar_renderizar"]
                and s49["exit_code_guarda"] == 2
                and any(trecho in m for m in s49["motivos_bloqueio"]),
                f"v49_libera={s49['liberado_compilar_renderizar']} "
                f"motivos49={s49['motivos_bloqueio'][:2]}")
        def furo_mut(nome, mut, trecho):
            scr = build_fake(td / nome)
            mut(scr)
            s49 = G.capturar(scr=scr, proc_fn=LIVRE)
            reg(nome, not s49["liberado_compilar_renderizar"]
                and s49["exit_code_guarda"] == 2
                and any(trecho in m for m in s49["motivos_bloqueio"]),
                f"v49_libera={s49['liberado_compilar_renderizar']} "
                f"motivos49={s49['motivos_bloqueio'][:2]}")
        def _extra_glb_sub(scr):
            d = scr / "corpo-unificado-v11-2026-12-14" / "out" / "sub"
            d.mkdir(); (d / "modelo_extra.glb").write_bytes(
                glb_valido("extra-sub"))
        regressao_mut("regressao_furo44_glb_extra_out_subpasta", _extra_glb_sub,
                 "GLB extra fora do manifesto: out/sub/")
        def _extra_folha_sub(scr):
            d = scr / "titjob-bracos-v7-2026-12-14" / "sheets" / "sub"
            d.mkdir(); (d / "folha_extra.png").write_bytes(
                png_gradiente(seed=98))
        regressao_mut("regressao_furo44_folha_extra_sheets_subpasta",
                 _extra_folha_sub,
                 "folha extra fora do manifesto: sheets/sub/")
        def _extra_png_out(scr):
            (scr / "titjob-bracos-v7-2026-12-14" / "out"
             / "render_extra.png").write_bytes(png_gradiente(seed=97))
        regressao_mut("regressao_furo44_png_extra_out_sem_folha_no_nome",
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
        regressao("regressao_furo44_glb_position_ubyte", build_fake(
            td / "p_ubyte",
            glbs={"unificado_v11": [glb_pos(5121, 3, nome="ub")]}),
            "GLB invalido")
        regressao("regressao_furo44_glb_position_count1", build_fake(
            td / "p_count1",
            glbs={"unificado_v11": [glb_pos(5126, 1, nome="c1")]}),
            "GLB invalido")
        regressao("regressao_furo44_glb_position_sem_minmax", build_fake(
            td / "p_semmm",
            glbs={"unificado_v11": [glb_pos(5126, 3, minmax=False,
                                            nome="smm")]}),
            "GLB invalido")
        regressao("regressao_furo44_glb_mesh_orfa_sem_scene", build_fake(
            td / "p_orfa",
            glbs={"unificado_v11": [glb_pos(5126, 3, scene=False,
                                            nome="orfa")]}),
            "GLB invalido")
        regressao("regressao_furo44_glb_bytestride_estoura_bufferview",
                 build_fake(
                     td / "p_stride",
                     glbs={"unificado_v11": [glb_pos(
                         5126, 3, stride=100, nome="stride")]}),
                 "GLB invalido")
        regressao("regressao_furo44_checkpoint_outputs_vazio", build_fake(
            td / "p_outvazio", checkpoint="outputs_vazio"),
            "completed invalido")
        regressao("regressao_furo44_checkpoint_finished_futuro", build_fake(
            td / "p_futuro", checkpoint="finished_futuro"),
            "completed invalido")
        # proj/renders/scripts/testes/raiz-ref AVALIADOS: libera nas duas
        # real; varrer = falso positivo permanente, limite declarado)
        def _trabalho(scr):
            p = scr / "maos-v16-2026-12-14"
            (p / "proj").mkdir(); (p / "renders").mkdir()
            (p / "proj" / "trabalho.glb").write_bytes(
                glb_valido("trab"))
            (p / "renders" / "render_trabalho.png").write_bytes(
                png_gradiente(seed=96))
            (p / "v30_f080.png").write_bytes(png_gradiente(seed=95))
            (p / "scripts").mkdir(exist_ok=True)
            (p / "testes").mkdir(exist_ok=True)
            (p / "scripts" / "fixture.png").write_bytes(
                png_gradiente(seed=94))
            (p / "testes" / "modelo_fixture.glb").write_bytes(
                glb_valido("fixture"))
        scr = build_fake(td / "proj_renders_fora")
        _trabalho(scr)
        reg("avaliado_proj_renders_raiz_ref_fora_sem_falso_positivo",
            capturar_ant(scr)
            ["liberado_compilar_renderizar"]
            and G.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"],
            "proj/renders/scripts/testes trabalho + PNG ref raiz liberam "
            "nas duas; limite declarado, nao furo fechavel sem FP")

        # FUROS v45 herdados: v48 ja bloqueava, v49 mantem
        for nome, modo, trecho in [
                ("regressao_furo45_checkpoint_spec_hash_inventado",
                 "spec_hash_errado", "spec_hash !="),
                ("regressao_furo45_checkpoint_steps_inventados",
                 "steps_inventados", "steps_declared !="),
                ("regressao_furo45_checkpoint_output_hash_inventado",
                 "output_hash_inventado", "outputs hash nao confere"),
                ("regressao_furo45_checkpoint_key_errada",
                 "key_errada", "key != step_key"),
                ("regressao_furo45_checkpoint_input_hash_inventado",
                 "input_hash_inventado", "inputs hash nao confere"),
                ("regressao_furo45_checkpoint_futuro_coerente",
                 "futuro_coerente", "futuro"),
                ("regressao_furo45_checkpoint_sem_front_json",
                 "sem_front", "front.json ausente"),
                ("regressao_furo45_checkpoint_params_divergente",
                 "params_divergente", "params !=")]:
            regressao(nome, build_fake(td / nome, checkpoint=modo),
                     trecho)
        regressao("regressao_furo45_done_lixo_extra", build_fake(
            td / "done_lixo", done_modo="lixo"),
            "DONE nao e exatamente")
        regressao("regressao_furo45_done_prefixo", build_fake(
            td / "done_prefixo", done_modo="prefixo"),
            "DONE nao e exatamente")
        def glb_v49(nome="v48", mode=None, indices=None,
                    verts=((0,0,0),(1,0,0),(0,1,0)),
                    mn=(0,0,0), mx=(1,1,0), normalized=False,
                    scale=None, filho=False):
            binb = struct.pack("<%df" % (3 * len(verts)),
                               *[c for v in verts for c in v])
            acessores = [{"bufferView": 0, "componentType": 5126,
                          "count": len(verts), "type": "VEC3",
                          "min": list(mn), "max": list(mx)}]
            if normalized:
                acessores[0]["normalized"] = True
            prim = {"attributes": {"POSITION": 0}}
            if mode is not None:
                prim["mode"] = mode
            bviews = [{"buffer": 0, "byteLength": len(binb)}]
            if indices is not None:
                tipo_i, vals = indices
                fmt = {5121: "B", 5123: "H", 5125: "I",
                       5126: "f"}[tipo_i]
                ib = struct.pack("<%d%s" % (len(vals), fmt), *vals)
                ib += b"\x00" * (-len(ib) % 4)
                acessores.append({"bufferView": 1,
                                  "componentType": tipo_i,
                                  "count": len(vals),
                                  "type": "SCALAR"})
                bviews.append({"buffer": 0,
                               "byteOffset": len(binb),
                               "byteLength": len(ib)})
                binb = binb + ib
                prim["indices"] = 1
            node_mesh = {"mesh": 0}
            if scale is not None:
                node_mesh["scale"] = scale
            if filho:
                nodes = [{"children": [1]}, node_mesh]
                cena = [0]
            else:
                nodes, cena = [node_mesh], [0]
            return glb_doc(
                {"asset": {"version": "2.0", "generator": nome},
                 "scene": 0, "scenes": [{"nodes": cena}],
                 "nodes": nodes,
                 "meshes": [{"primitives": [prim]}],
                 "accessors": acessores, "bufferViews": bviews,
                 "buffers": [{"byteLength": len(binb)}]},
                bin_bytes=binb)
        import math as _math
        for nome, glb in [
                ("regressao_furo45_glb_mode_points", glb_v49(mode=0)),
                ("regressao_furo45_glb_mode_lines", glb_v49(mode=1)),
                ("regressao_furo45_glb_indices_fora_position",
                 glb_v49(indices=(5123, [0, 1, 99]))),
                ("regressao_furo45_glb_indices_float",
                 glb_v49(indices=(5126, [0.0, 1.0, 2.0]))),
                ("regressao_furo45_glb_indices_count_nao_multiplo3",
                 glb_v49(indices=(5123, [0, 1, 2, 0]))),
                ("regressao_furo45_glb_position_nan_nos_dados",
                 glb_v49(verts=((0,0,0),(1,0,0),
                                (0,_math.nan,0)))),
                ("regressao_furo45_glb_position_minmax_mentindo",
                 glb_v49(mx=(2,2,0))),
                ("regressao_furo45_glb_position_degenerado",
                 glb_v49(verts=((1,1,1),)*3, mn=(1,1,1),
                         mx=(1,1,1))),
                ("regressao_furo45_glb_position_normalized",
                 glb_v49(normalized=True)),
                ("regressao_furo45_glb_node_scale_zero",
                 glb_v49(scale=[0, 1, 1])),
                ("regressao_furo45_glb_count4_sem_indices",
                 glb_v49(verts=((0,0,0),(1,0,0),(0,1,0),
                                (1,1,0)), mx=(1,1,0)))]:
            regressao(nome, build_fake(
                td / nome, glbs={"unificado_v11": [glb]}),
                "GLB invalido")
        # mesh em filho: falso-negativo corrigido na v46, herdado
        scr = build_fake(td / "mesh_filho", glbs={
            "unificado_v11": [glb_v49(filho=True)]})
        reg("avaliado_mesh_em_filho_libera_v48_e_v49",
            capturar_ant(scr)
            ["liberado_compilar_renderizar"]
            and G.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"],
            "hierarquia de cena (Armature) nao e afrouxar: "
            "mesh referenciada via children")
        # folha re-codificada: mesmos pixels, bytes diferentes
        def png_texto(seed):
            raw = b"".join(b"\x00" + _linha_grad(W, y, seed)
                           for y in range(H))
            return _monta(W, H, 8, 2, raw,
                          extras=[(b"tEXt", b"nota\x00recode")])
        regressao("regressao_furo45_folha_recodificada_entre_frentes",
                 build_fake(td / "folha_recode", folha=lambda i, n:
                            png_texto(7) if n == "bracos_v7"
                            else png_gradiente(seed=7)
                            if n == "maos_v16"
                            else png_gradiente(seed=i * 37)),
                 "por pixels")
        def _copia_recode(nome, p, folha_p):
            if nome != "bracos_v7":
                return []
            copia = p / "sheets" / "folha_copia_recode.png"
            copia.write_bytes(png_texto(0))
            return [("sheets/folha_copia_recode.png", copia)]
        regressao("regressao_furo45_folha_recodificada_intra_frente",
                 build_fake(td / "folha_recode_intra",
                            manifesto_extra=_copia_recode),
                 "por pixels")
        def _extra_gltf(scr):
            (scr / "corpo-unificado-v11-2026-12-14" / "out"
             / "modelo_extra.gltf").write_text("{}")
        regressao_mut("regressao_furo45_gltf_extra_out", _extra_gltf,
                 "GLB extra fora do manifesto: out/modelo_extra.gltf")
        def _extra_jpg(scr):
            (scr / "titjob-bracos-v7-2026-12-14" / "out"
             / "folha_extra.jpg").write_bytes(b"\xff\xd8\xff")
        regressao_mut("regressao_furo45_jpg_extra_out", _extra_jpg,
                 "folha extra fora do manifesto: out/folha_extra.jpg")
        def _extra_caixa(scr):
            d = scr / "titjob-bracos-v7-2026-12-14" / "OUT"
            d.mkdir(); (d / "modelo_extra.glb").write_bytes(
                glb_valido("caixa"))
        regressao_mut("regressao_furo45_dir_entrega_caixa_alta", _extra_caixa,
                 "GLB extra fora do manifesto: OUT/")
        def _extra_entrega(scr):
            d = scr / "titjob-bracos-v7-2026-12-14" / "entrega"
            d.mkdir(); (d / "folha_extra.png").write_bytes(
                png_gradiente(seed=93))
        regressao_mut("regressao_furo45_dir_entrega_nome_variante", _extra_entrega,
                 "folha extra fora do manifesto: entrega/")
        def _png_quebrado_manifesto(nome, p, folha_p):
            if nome != "bracos_v7":
                return []
            alvo = p / "out" / "render.png"
            alvo.write_bytes(b"nao sou png " * 10)
            return [("out/render.png", alvo)]
        regressao("regressao_furo45_png_quebrado_no_manifesto",
                 build_fake(td / "png_quebrado",
                            manifesto_extra=_png_quebrado_manifesto),
                 "PNG do manifesto nao e PNG")
        def _gltf_manifesto(nome, p, folha_p):
            if nome != "unificado_v11":
                return []
            alvo = p / "out" / "modelo.gltf"
            alvo.write_text("{}")
            return [("out/modelo.gltf", alvo)]
        regressao("regressao_furo45_gltf_no_manifesto",
                 build_fake(td / "gltf_man",
                            manifesto_extra=_gltf_manifesto),
                 ".gltf no manifesto")
        # FUROS v46 herdados: v48 ja bloqueava, v49 mantem (regressao)
        def _versao_nova_bracos(scr):
            (scr / "titjob-bracos-v8-2026-12-14").mkdir()
        furo_mut("regressao_versao_mais_nova_bracos_v8",
                 _versao_nova_bracos, "versao mais nova nao avaliada")
        def _versao_nova_barriga(scr):
            (scr / "barriga-umbigo-v26-2026-12-14").mkdir()
        furo_mut("regressao_versao_mais_nova_barriga_v26",
                 _versao_nova_barriga, "versao mais nova nao avaliada")
        def glb_v49x(nome="x", node=None, nodes=None, cena=None,
                     prim_extra=None, doc_extra=None, asset=None,
                     ac0_extra=None, bv0_extra=None,
                     acessores_extra=(), bviews_extra=(),
                     bin_extra=b"", bin_prefix=b"",
                     verts=((0,0,0),(1,0,0),(0,1,0)),
                     mn=(0,0,0), mx=(1,1,0), indices=None,
                     indices_stride=None):
            binb = bin_prefix + struct.pack(
                "<%df" % (3 * len(verts)),
                *[c for v in verts for c in v])
            ac0 = {"bufferView": 0, "componentType": 5126,
                   "count": len(verts), "type": "VEC3",
                   "min": list(mn), "max": list(mx)}
            if ac0_extra:
                ac0.update(ac0_extra)
            acessores = [ac0] + list(acessores_extra)
            bv0 = {"buffer": 0, "byteLength": len(binb)}
            if bv0_extra:
                bv0.update(bv0_extra)
            bviews = [bv0] + list(bviews_extra)
            prim = {"attributes": {"POSITION": 0}}
            if indices is not None:
                if indices_stride:
                    ib = b"".join(struct.pack("<Hxx", v)
                                   for v in indices)
                else:
                    ib = struct.pack("<%dH" % len(indices),
                                     *indices)
                    ib += b"\x00" * (-len(ib) % 4)
                acessores.append(
                    {"bufferView": len(bviews),
                     "componentType": 5123,
                     "count": len(indices), "type": "SCALAR"})
                bv_i = {"buffer": 0, "byteOffset": len(binb),
                        "byteLength": len(ib)}
                if indices_stride:
                    bv_i["byteStride"] = indices_stride
                bviews.append(bv_i)
                prim["indices"] = len(acessores) - 1
                binb = binb + ib
            if bin_extra:
                binb = binb + bin_extra
            if prim_extra:
                prim.update(prim_extra)
            doc = {"asset": asset or {"version": "2.0",
                                      "generator": nome},
                   "scene": 0,
                   "scenes": [{"nodes": cena or [0]}],
                   "nodes": nodes or [node or {"mesh": 0}],
                   "meshes": [{"primitives": [prim]}],
                   "accessors": acessores, "bufferViews": bviews,
                   "buffers": [{"byteLength": len(binb)}]}
            if doc_extra:
                doc.update(doc_extra)
            return glb_doc(doc, bin_bytes=binb)
        _nan = float("nan")
        _ac_nan = {"bufferView": 1, "componentType": 5126,
                   "count": 3, "type": "VEC3"}
        _bv_nan = {"buffer": 0, "byteOffset": 36,
                   "byteLength": 36}
        _bin_nan = struct.pack("<9f", *([_nan] * 9))
        import base64 as _b64x
        for nome, glb in [
                ("regressao_furo46_glb_area_zero_indices_repetidos",
                 glb_v49x(indices=[0, 0, 0])),
                ("regressao_furo46_glb_area_zero_colinear",
                 glb_v49x(verts=((0,0,0),(1,0,0),(2,0,0)),
                          mx=(2,0,0))),
                ("regressao_furo46_glb_matrix_singular",
                 glb_v49x(node={"mesh": 0,
                                "matrix": [0] * 16})),
                ("regressao_furo46_glb_matrix_mais_trs",
                 glb_v49x(node={"mesh": 0,
                                "matrix": [1,0,0,0, 0,1,0,0,
                                           0,0,1,0, 0,0,0,1],
                                "translation": [0, 0, 0]})),
                ("regressao_furo46_glb_rotation_quat_zero",
                 glb_v49x(node={"mesh": 0,
                                "rotation": [0, 0, 0, 0]})),
                ("regressao_furo46_glb_rotation_quat_nao_unitario",
                 glb_v49x(node={"mesh": 0,
                                "rotation": [2, 0, 0, 0]})),
                ("regressao_furo46_glb_node_repetido_cena",
                 glb_v49x(cena=[0, 0])),
                ("regressao_furo46_glb_node_ciclo_children",
                 glb_v49x(nodes=[{"children": [1]},
                                 {"mesh": 0, "children": [0]}])),
                ("regressao_furo46_glb_normal_nan_fora_position",
                 glb_v49x(
                     prim_extra={"attributes": {"POSITION": 0,
                                                "NORMAL": 1}},
                     acessores_extra=[_ac_nan],
                     bviews_extra=[_bv_nan],
                     bin_extra=_bin_nan)),
                ("regressao_furo46_glb_morph_position_nan",
                 glb_v49x(
                     prim_extra={"targets": [{"POSITION": 1}]},
                     acessores_extra=[_ac_nan],
                     bviews_extra=[_bv_nan],
                     bin_extra=_bin_nan)),
                ("regressao_furo46_glb_sparse_position_ignorado",
                 glb_v49x(
                     ac0_extra={"sparse": {
                         "count": 1,
                         "indices": {"bufferView": 1,
                                     "componentType": 5123},
                         "values": {"bufferView": 2}}},
                     bviews_extra=[
                         {"buffer": 0, "byteOffset": 36,
                          "byteLength": 4},
                         {"buffer": 0, "byteOffset": 40,
                          "byteLength": 12}],
                     bin_extra=struct.pack("<Hxx3f", 0,
                                           9, 9, 9))),
                ("regressao_furo46_glb_stride_menor_que_elemento",
                 glb_v49x(
                     verts=((0,0,0),(1,0,0),(0,0,0)),  # floats p/ stride4 decodificar (0,0,0),(0,0,1),(0,1,0)
                     mn=(0,0,0), mx=(0,1,1),
                     bv0_extra={"byteStride": 4})),
                ("regressao_furo46_glb_stride_em_indices",
                 glb_v49x(indices=[0, 1, 2], indices_stride=4)),
                ("regressao_furo46_glb_byteoffset_desalinhado",
                 glb_v49x(ac0_extra={"byteOffset": 2},
                          bin_prefix=b"\x00\x00")),
                ("regressao_furo46_glb_material_fora_intervalo",
                 glb_v49x(prim_extra={"material": 99},
                          doc_extra={"materials": [{}]})),
                ("regressao_furo46_glb_skin_fora_intervalo",
                 glb_v49x(node={"mesh": 0, "skin": 99})),
                ("regressao_furo46_glb_asset_version_2_9",
                 glb_v49x(asset={"version": "2.9"})),
                ("regressao_furo46_glb_imagem_data_uri_magic_lixo",
                 glb_v49x(doc_extra={"images": [{
                     "mimeType": "image/png",
                     "uri": "data:image/png;base64,"
                            + _b64x.b64encode(
                                b"lixo nao png").decode()}]})),
                ("regressao_furo46_glb_imagem_bufferview_magic_lixo",
                 glb_v49x(
                     doc_extra={"images": [{
                         "mimeType": "image/png",
                         "bufferView": 1}]},
                     bviews_extra=[{"buffer": 0,
                                    "byteOffset": 36,
                                    "byteLength": 16}],
                     bin_extra=b"lixo nao png!!!!"))]:
            furo_ant_herdado(nome, build_fake(
                td / nome, glbs={"unificado_v11": [glb]}),
                "GLB invalido")
        # GLB valido completo: matrix identidade/quat/material/
        # imagem PNG embutida liberam nas duas (sem falso positivo)
        glb_ok = glb_v49x(
            node={"mesh": 0, "rotation": [0, 0, 0, 1],
                  "translation": [0, 0, 0], "scale": [1, 1, 1]},
            prim_extra={"material": 0},
            doc_extra={"materials": [{}],
                       "images": [{"mimeType": "image/png",
                                   "uri": "data:image/png;"
                                          "base64,"
                                          + _b64x.b64encode(
                                              png_gradiente(
                                                  64, 48)).decode()}],
                       "textures": [{"source": 0}]})
        scr = build_fake(td / "glb_completo_valido",
                         glbs={"unificado_v11": [glb_ok]})
        reg("avaliado_glb_completo_valido_libera_v48_e_v49",
            capturar_ant(scr)
            ["liberado_compilar_renderizar"]
            and G.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"],
            "matrix/quat/material/imagem validos nao bloqueiam")
        # folha duplicada por pixels exibidos normalizados
        furo_ant_herdado("regressao_furo46_folha_rgb_x_rgba255_entre_frentes",
                 build_fake(td / "folha_rgb_rgba",
                            folha=lambda i, n:
                            png_gradiente(seed=7)
                            if n == "bracos_v7"
                            else png_rgba_alfa(255, seed=7)
                            if n == "maos_v16"
                            else png_gradiente(seed=i * 37)),
                 "normalizados RGBA")
        def png_cinza(seed, rgb=False):
            linhas = []
            for y in range(H):
                vals = bytes((x * 4 + y * 5 + seed) % 256
                             for x in range(W))
                if rgb:
                    linha = bytearray(W * 3)
                    linha[0::3] = linha[1::3] = linha[2::3] = vals
                    linhas.append(b"\x00" + bytes(linha))
                else:
                    linhas.append(b"\x00" + vals)
            return _monta(W, H, 8, 2 if rgb else 0,
                          b"".join(linhas))
        furo_ant_herdado("regressao_furo46_folha_cinza_x_rgb_entre_frentes",
                 build_fake(td / "folha_cinza_rgb",
                            folha=lambda i, n:
                            png_cinza(11) if n == "bracos_v7"
                            else png_cinza(11, rgb=True)
                            if n == "maos_v16"
                            else png_gradiente(seed=i * 37)),
                 "normalizados RGBA")
        def png_interlace(seed):
            raw = []
            for x0, y0, dx, dy in [(0,0,8,8),(4,0,8,8),(0,4,4,8),
                                   (2,0,4,4),(0,2,2,4),(1,0,2,2),
                                   (0,1,1,2)]:
                pw = (W - x0 + dx - 1) // dx if W > x0 else 0
                ph = (H - y0 + dy - 1) // dy if H > y0 else 0
                for j in range(ph):
                    y = y0 + j * dy
                    raw.append(b"\x00" + b"".join(
                        bytes(_grad(x0 + i * dx, y, seed))
                        for i in range(pw)))
            return _monta(W, H, 8, 2, b"".join(raw),
                          interlace=1)
        furo_ant_herdado("regressao_furo46_folha_interlace_x_normal_entre_frentes",
                 build_fake(td / "folha_interlace",
                            folha=lambda i, n:
                            png_interlace(7) if n == "bracos_v7"
                            else png_gradiente(seed=7)
                            if n == "maos_v16"
                            else png_gradiente(seed=i * 37)),
                 "normalizados RGBA")
        def _extra_bmp(scr):
            (scr / "titjob-bracos-v7-2026-12-14" / "out"
             / "folha_extra.bmp").write_bytes(b"BM lixo")
        furo_mut("regressao_furo46_bmp_extra_out", _extra_bmp,
                 "extra fora do manifesto: out/folha_extra.bmp")
        def _extra_obj(scr):
            (scr / "corpo-unificado-v11-2026-12-14" / "out"
             / "modelo_extra.obj").write_text("v 0 0 0\n")
        furo_mut("regressao_furo46_obj_extra_out", _extra_obj,
                 "extra fora do manifesto: out/modelo_extra.obj")
        def _extra_prints(scr):
            d = scr / "titjob-bracos-v7-2026-12-14" / "prints"
            d.mkdir(); (d / "folha_extra.png").write_bytes(
                png_gradiente(seed=92))
        furo_mut("regressao_furo46_dir_prints_extra", _extra_prints,
                 "extra fora do manifesto: prints/")
        def _extra_sheet(scr):
            d = scr / "titjob-bracos-v7-2026-12-14" / "sheet"
            d.mkdir(); (d / "modelo_extra.glb").write_bytes(
                glb_valido("sheet"))
        furo_mut("regressao_furo46_dir_sheet_singular_extra", _extra_sheet,
                 "extra fora do manifesto: sheet/")
        def _jpg_listado(nome, p, folha_p):
            if nome != "bracos_v7":
                return []
            alvo = p / "out" / "folha.jpg"
            alvo.write_bytes(b"\xff\xd8\xff lixo")
            return [("out/folha.jpg", alvo)]
        furo_ant_herdado("regressao_furo46_jpg_listado_em_entrega",
                 build_fake(td / "jpg_listado",
                            manifesto_extra=_jpg_listado),
                 "entrega nao-PNG/GLB listada")
        def _obj_listado(nome, p, folha_p):
            if nome != "unificado_v11":
                return []
            alvo = p / "out" / "modelo.obj"
            alvo.write_text("v 0 0 0\n")
            return [("out/modelo.obj", alvo)]
        furo_ant_herdado("regressao_furo46_obj_listado_em_entrega",
                 build_fake(td / "obj_listado",
                            manifesto_extra=_obj_listado),
                 "entrega nao-PNG/GLB listada")
        def _rel_dup(scr):
            p = scr / "titjob-bracos-v7-2026-12-14"
            copia = p / "RELATORIO_V7_COPIA.md"
            copia.write_bytes((p / "RELATORIO_V7.md").read_bytes())
            with open(p / "MANIFESTO_V7.txt", "a") as f:
                f.write(f"{sha(copia)}  RELATORIO_V7_COPIA.md\n")
        furo_mut("regressao_furo46_relatorio_duplicado_intra", _rel_dup,
                 "RELATORIO duplicado intra-frente")
        def _mtime_done(scr):
            alvo = scr / "titjob-bracos-v7-2026-12-14" / "DONE"
            futuro = time.time() + 100000
            os.utime(alvo, (futuro, futuro))
        furo_mut("regressao_furo46_mtime_futuro_done", _mtime_done,
                 "mtime futuro")
        def _mtime_folha(scr):
            alvo = (scr / "maos-v16-2026-12-14" / "sheets"
                    / "folha_v30_lado_a_lado.png")
            futuro = time.time() + 100000
            os.utime(alvo, (futuro, futuro))
        furo_mut("regressao_furo46_mtime_futuro_folha", _mtime_folha,
                 "mtime futuro")
        # avaliados sem falso positivo: prints LISTADO no manifesto
        # e referencia/modelo de trabalho na raiz liberam nas duas
        def _prints_listado(nome, p, folha_p):
            if nome != "bracos_v7":
                return []
            (p / "prints").mkdir(exist_ok=True)
            alvo = p / "prints" / "folha_extra.png"
            alvo.write_bytes(png_gradiente(seed=91))
            return [("prints/folha_extra.png", alvo)]
        scr = build_fake(td / "prints_listado",
                         manifesto_extra=_prints_listado)
        reg("avaliado_prints_listado_libera_v48_e_v49",
            capturar_ant(scr)
            ["liberado_compilar_renderizar"]
            and G.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"],
            "diretorio de entrega com folha listada nao bloqueia")
        def _raiz_ref(scr):
            p = scr / "maos-v16-2026-12-14"
            (p / "referencia.jpg").write_bytes(b"\xff\xd8\xff")
            (p / "modelo_trabalho.obj").write_text("v 0 0 0\n")
        scr = build_fake(td / "raiz_ref")
        _raiz_ref(scr)
        reg("avaliado_raiz_referencia_trabalho_libera_v48_e_v49",
            capturar_ant(scr)
            ["liberado_compilar_renderizar"]
            and G.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"],
            "jpg/obj de referencia/trabalho na raiz fora da "
            "varredura; limite declarado, sem falso positivo")
        # REGRESSAO furos antigos (v49 mantem)
        seq44 = iter([(0, []), (1, ["res://render.gd"]),
                      (1, ["res://render.gd"])])
        regressao("regressao_fila_godot_surge_depois_da_leitura",
                  build_fake(td / "f_fila"), "fila ocupada",
                  proc=lambda: next(seq44))
        regressao("regressao_done_token_embutido_g_hash_z",
             build_fake(td / "f_done", done_modo="embutido"),
             "DONE nao e exatamente")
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
        # REGRESSAO v46 (bloqueia/libera igual)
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
            td / "r9", fechar_exceto="barriga"), "barriga_v25:")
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
            td / "r14", done_modo="substring"), "DONE nao e exatamente")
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

        # REGRESSAO vistas Lucas 17:25 (v48 ja bloqueava, v49
        # mantem) + FUROS v48 (v48 liberava, v49 bloqueia)
        import copy as _copy
        def _desc_ok():
            d = _copy.deepcopy(G.VISTAS_LEGIVEIS_TEMPLATE)
            for i, v in enumerate(d["vistas"]):
                v["distancia_m"] = 1.2; v["margem_min_frac"] = 0.12
                v["largura_px"] = 800; v["altura_px"] = 600
                v["arquivo"] = (f"sheets/folha_{v['parte']}_"
                                f"{v['camera']}.png")
                v["folha_sha256"] = hashlib.sha256(
                    f"folha{i}".encode()).hexdigest()
                v["referencia"]["pose_id"] = v["parte"]
                v["referencia"]["referencia_sha256"] = \
                    hashlib.sha256(b"v30" + bytes([i])).hexdigest()
            return d
        def _regressao_vistas(nome, mut, trecho):
            d = _desc_ok(); mut(d)
            motivos = G.validar_vistas_legiveis(d)
            motivos48 = G48.validar_vistas_legiveis(d)
            reg(nome, bool(motivos48)
                and any(trecho in m for m in motivos),
                f"v48_bloqueava={bool(motivos48)} "
                f"motivos49={motivos[:2]}")
        def _furo48(nome, mut, trecho):
            d = _desc_ok(); mut(d)
            motivos = G.validar_vistas_legiveis(d)
            reg(nome, G48.validar_vistas_legiveis(d) == []
                and any(trecho in m for m in motivos),
                f"v48_liberava=True motivos49={motivos[:2]}")
        reg("avaliado_vistas_legiveis_template_amarrado_libera",
            G.validar_vistas_legiveis(_desc_ok()) == []
            and G48.validar_vistas_legiveis(_desc_ok()) == [],
            "frontal+perfil peito/titjob sem roupa casaco oculto "
            "excecao canonica afastado referencia amarrada libera "
            "nas duas")
        def _sem_equiv(d):
            for v in d["vistas"]:
                v["referencia"] = {
                    "tipo": "sem_equivalente_direto",
                    "declarado": True,
                    "motivo": "V30 nao tem perfil desta pose"}
        _d = _desc_ok(); _sem_equiv(_d)
        reg("avaliado_sem_equivalente_com_motivo_libera",
            G.validar_vistas_legiveis(_d) == []
            and G48.validar_vistas_legiveis(_d) == [],
            "sem equivalente declarado com motivo nao bloqueia")
        def _diag(d):
            diag = _copy.deepcopy(d["vistas"][0])
            diag.update(conta_como_evidencia=False,
                        parte_cortada=True, sem_roupa=False,
                        casaco_oculto=False)
            d["vistas"].append(diag)
        _d = _desc_ok(); _diag(_d)
        reg("avaliado_diagnostico_conta_false_nao_bloqueia_v49",
            G.validar_vistas_legiveis(_d) == []
            and bool(G48.validar_vistas_legiveis(_d)),
            "vista diagnostica cortada/com roupa conta=false nao "
            "conta nem bloqueia (falso positivo v48 removido)")
        _d = _desc_ok()
        _d["vistas"][0].update(distancia_m=0.3, margem_min_frac=0.35,
                               zoom="x=0")
        _d["vistas"][1].update(distancia_m=5.0, margem_min_frac=0.05,
                               zoom="x=-h/2")
        reg("avaliado_limites_propostos_e_zoom_libera",
            G.validar_vistas_legiveis(_d) == [],
            "distancia/margem nos limites propostos + zoom "
            "x=0/-h/2 nao bloqueiam")
        for nome, mut, trecho in [
                ("regressao_vistas_casaco_visivel",
                 lambda d: d["vistas"][0].update(casaco_oculto=False),
                 "casaco visivel"),
                ("regressao_vistas_body010_hide_normativo",
                 lambda d: d["vistas"][0]["hide_normativo"].append(
                     "body_010*"), "exatamente"),
                ("regressao_vistas_excecao_sem_rotulo",
                 lambda d: d["vistas"][0].update(
                     excecao_lucas_rotulo="oculto"), "rotulo canonico"),
                ("regressao_vistas_hide_sem_panties",
                 lambda d: d["vistas"][0].update(
                     hide_normativo=["dress_001*"]), "exatamente"),
                ("regressao_vistas_sem_roupa_falso",
                 lambda d: d["vistas"][0].update(sem_roupa=False),
                 "sem_roupa"),
                ("regressao_vistas_so_frontal",
                 lambda d: d.update(vistas=[v for v in d["vistas"]
                                            if v["camera"]
                                            == "frontal"]),
                 "falta peito/perfil"),
                ("regressao_vistas_so_peito",
                 lambda d: d.update(vistas=[v for v in d["vistas"]
                                            if v["parte"] == "peito"]),
                 "falta titjob/frontal"),
                ("regressao_vistas_parte_cortada_contando",
                 lambda d: d["vistas"][0].update(parte_cortada=True),
                 "nao mostra a parte contando"),
                ("regressao_vistas_parte_nao_mostrada_contando",
                 lambda d: d["vistas"][0].update(
                     parte_inteira_visivel=False),
                 "nao mostra a parte contando"),
                ("regressao_vistas_margem_zero",
                 lambda d: d["vistas"][0].update(margem_min_frac=0),
                 "margem_min_frac"),
                ("regressao_vistas_distancia_ausente",
                 lambda d: d["vistas"][0].update(distancia_m=None),
                 "distancia_m"),
                ("regressao_vistas_320x240_ilegivel",
                 lambda d: d["vistas"][0].update(largura_px=320,
                                                 altura_px=240),
                 "largura_px"),
                ("regressao_vistas_referencia_ausente",
                 lambda d: d["vistas"][0].update(referencia=None),
                 "sem referencia"),
                ("regressao_vistas_sem_equiv_nao_declarado",
                 lambda d: d["vistas"][0].update(referencia={
                     "tipo": "sem_equivalente_direto",
                     "declarado": False,
                     "motivo": "motivo qualquer aqui"}),
                 "sem_equivalente_direto nao declarado"),
                ("regressao_vistas_v30_sem_mesma_pose",
                 lambda d: d["vistas"][0]["referencia"].update(
                     mesma_pose=False), "referencia V30 nao amarrada"),
                ("regressao_vistas_duplicata",
                 lambda d: d["vistas"].append(
                     _copy.deepcopy(d["vistas"][0])), "duplicata"),
                ("regressao_vistas_camera_desconhecida",
                 lambda d: d["vistas"][0].update(camera="diagonal"),
                 "camera invalida")]:
            _regressao_vistas(nome, mut, trecho)
        reg("regressao_vistas_descritor_vazio_bloqueia",
            bool(G48.validar_vistas_legiveis(None))
            and bool(G.validar_vistas_legiveis(None))
            and bool(G.validar_vistas_legiveis({"vistas": []})),
            "descritor ausente/vazio nao libera folha")
        # FUROS v48: v48 liberava, v49 bloqueia
        for nome, mut, trecho in [
                ("furo48_hide_extra_body_esconde_corpo",
                 lambda d: d["vistas"][0]["hide_normativo"].append(
                     "body*"), "exatamente"),
                ("furo48_hide_variante_body010_sem_estrela",
                 lambda d: d["vistas"][0]["hide_normativo"].append(
                     "body_010"), "exatamente"),
                ("furo48_excecao_extra_pele_body011",
                 lambda d: d["vistas"][0]["hide_excecao_lucas"].append(
                     "body.011*"), "hide_excecao_lucas"),
                ("furo48_rotulo_lucas_negado",
                 lambda d: d["vistas"][0].update(
                     excecao_lucas_rotulo=
                     "nao autorizado Lucas 17:25"), "rotulo canonico"),
                ("furo48_distancia_perto_demais",
                 lambda d: d["vistas"][0].update(distancia_m=0.001),
                 "distancia_m"),
                ("furo48_distancia_longe_demais",
                 lambda d: d["vistas"][0].update(distancia_m=100),
                 "distancia_m"),
                ("furo48_margem_parte_minuscula",
                 lambda d: d["vistas"][0].update(margem_min_frac=0.49),
                 "margem_min_frac"),
                ("furo48_aspecto_640x100000",
                 lambda d: d["vistas"][0].update(largura_px=640,
                                                 altura_px=100000),
                 "altura_px"),
                ("furo48_referencia_v30_solta_sem_pose_hash",
                 lambda d: d["vistas"][0].update(referencia={
                     "tipo": "v30_lado_a_lado", "mesma_pose": True}),
                 "referencia V30 nao amarrada"),
                ("furo48_sem_equivalente_sem_motivo",
                 lambda d: d["vistas"][0].update(referencia={
                     "tipo": "sem_equivalente_direto",
                     "declarado": True}),
                 "sem_equivalente_direto nao declarado"),
                ("furo48_campo_contraditorio_roupa_visivel",
                 lambda d: d["vistas"][0].update(roupa_visivel=True),
                 "campos desconhecidos"),
                ("furo48_zoom_livre",
                 lambda d: d["vistas"][0].update(zoom="perto"),
                 "zoom invalido"),
                ("furo48_descritor_sem_folha_sha256",
                 lambda d: d["vistas"][0].update(folha_sha256=None),
                 "folha_sha256"),
                ("furo48_arquivo_traversal",
                 lambda d: d["vistas"][0].update(
                     arquivo="../fora.png"), "arquivo"),
                ("furo48_painel_reusado_4_vistas",
                 lambda d: [v.update(painel="mesmo")
                            for v in d["vistas"]], "painel")]:
            _furo48(nome, mut, trecho)
        # FUROS v48 versao mais nova fora do padrao exato
        def _furo48_versao(nome, dirname):
            scr = build_fake(td / nome)
            (scr / dirname).mkdir()
            s_ant = capturar_ant(scr)
            s49 = G.capturar(scr=scr, proc_fn=LIVRE)
            reg(nome, s_ant["liberado_compilar_renderizar"]
                and not s49["liberado_compilar_renderizar"]
                and any("versao mais nova" in m
                        for m in s49["motivos_bloqueio"]),
                f"v48_liberava={s_ant['liberado_compilar_renderizar']}"
                f" motivos49={s49['motivos_bloqueio'][:2]}")
        _furo48_versao("furo48_versao_nova_com_sufixo",
                       "barriga-umbigo-v26-2026-12-14-extra")
        _furo48_versao("furo48_versao_nova_sem_data",
                       "maos-v17")
        _furo48_versao("furo48_versao_nova_caixa_alta",
                       "BARRIGA-UMBIGO-V26-2026-12-14")
        scr = build_fake(td / "versao_mesma_velha_sufixo")
        (scr / "barriga-umbigo-v25-oculto-ant").mkdir()
        (scr / "barriga-umbigo-v24-2026-12-14-extra").mkdir()
        reg("avaliado_versao_mesma_ou_velha_com_sufixo_libera",
            G.capturar(scr=scr, proc_fn=LIVRE)
            ["liberado_compilar_renderizar"],
            "mesma v25/velha v24 com sufixo nao bloqueiam v49")

    return res

def main():
    try:
        os.nice(10)
    except OSError:
        pass
    res = testes()  # pre-checagem: bug nao queima o snapshot unico
    (BASE / "out").mkdir(exist_ok=True)
    (BASE / "out/testes_snapshot_v49.json").write_text(json.dumps(
        {"testes": res, "ok": sum(r["ok"] for r in res),
         "total": len(res),
         "nota": "sintetico em tmp; furos provados importando a "
                 "guarda v48 no mesmo sintetico/descritor + regressao v48; "
                 "trio real so no snapshot unico apos testes ok"},
        indent=1, ensure_ascii=False) + "\n")
    print(f"testes sinteticos {sum(r['ok'] for r in res)}/{len(res)} ok")
    for r in res:
        print((" OK " if r["ok"] else "FAIL"), r["teste"])
    if not all(r["ok"] for r in res):
        print("testes falharam: snapshot unico NAO capturado")
        raise SystemExit(1)
    snap = G.capturar()  # snapshot UNICO real NOVO: a decisao da frente
    (BASE / "out/snapshot_v49.json").write_text(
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
            "v49 bloqueia versao mais nova no scratch incl. "
            "sufixo/sem-data/caixa alta, vistas legiveis amarradas "
            "(hide exato, faixas propostas, folha_sha256/painel, "
            "referencia pose/hash, diagnostico conta=false), GLB "
            "area-zero/matrix/quat/node-repetido/float-NaN/sparse/"
            "stride/alinhamento/indices/imagem/asset, folha "
            "duplicata pixels normalizados RGBA, entrega "
            "ext/dirs/listado, RELATORIO intra, mtime futuro; "
            "proj/renders/scripts/testes fora avaliado sem falso "
            "positivo (trabalho real); herda v48 checkpoint "
            "amarrado ao front.json/GLB triangulos-POSITION/"
            "folha pixels crus/extra-recursivo",
        "trio": "bracos v7/maos v16/unificado v11 (GLB unico "
                "autocontido com mesh valido no manifesto) + "
                "barriga-umbigo v25; squeeze v48 fechada por hash "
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
        "diag": "hide de body_010* nunca normativo; casaco oculto "
                "somente excecao Lucas 2026-12-14 17:25 rotulada "
                "p/ vista legivel sem roupa (DIAG/outro uso "
                "rotulado a parte)",
        "vistas_legiveis": {
            "regra": "Lucas 17:22-17:26: peito+titjob x frontal+perfil, "
                     "sem roupa, casaco oculto (excecao rotulada), "
                     "afastado com margem, parte inteira visivel, "
                     ">=640x480/vista aspecto/faixas distancia-margem "
                     "(limiares propostos), hide exato, arquivo+"
                     "folha_sha256+painel distinto, referencia V30 "
                     "mesma pose/lado a lado/pose_id/hash ou "
                     "sem_equivalente_direto declarado com motivo; "
                     "render que nao mostra a parte nao conta; "
                     "diagnostico conta=false nao conta nem bloqueia",
            "template": G.VISTAS_LEGIVEIS_TEMPLATE,
            "validacao_template": G.validar_vistas_legiveis(
                G.VISTAS_LEGIVEIS_TEMPLATE)},
        "reimport_mtime": "reimportar; conferir mtime render x GLB "
                          "x .scn; verificar(digest) identico antes "
                          "de cada Godot",
        "folha": "V30 lado a lado sem roupa mesma pose/"
                 "enquadramento ou sem equivalente direto "
                 "declarado; vistas legiveis frontal+perfil "
                 "peito/titjob afastado casaco oculto excecao "
                 "Lucas rotulada; olhar a folha",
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
    (BASE / "out/contrato_render_v49.json").write_text(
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
