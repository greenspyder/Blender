#!/usr/bin/env python3
"""02_snapshot_offline v39: (1) UM snapshot real NOVO (decisao da frente,
sem polling/re-checagem para liberar; bloqueado = exit2 da guarda);
(2) testes sinteticos do endurecimento v39 em tmp (PNG completa:
truncada apos IHDR, CRC IDAT, zlib corrompido c/ CRC ok, scanline
curta, trailing apos IEND, filtro invalido; + regressao v38)
-- nao toca no trio real nem em Godot. Saidas: out/snapshot_v39.json,
out/testes_snapshot_v39.json, out/contrato_render_v39.json."""
import hashlib, json, os, struct, sys, tempfile, zlib
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "scripts"))
import guarda_snapshot_v39 as G

CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
            "pose/enquadramento do vídeo ou declarar sem equivalente "
            "direto; print isolado não basta; portão `max_local`; "
            "Lucas/PC/S25 portão final.")
LIVRE = lambda: (0, [])

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def png_minimo(w=4, h=3):
    def chunk(tipo, dados):
        return (struct.pack(">I", len(dados)) + tipo + dados
                + struct.pack(">I", zlib.crc32(tipo + dados) & 0xFFFFFFFF))
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)
    raw = b"".join(b"\x00" + b"\x80\x40\x20" * w for _ in range(h))
    return (G.PNG_SIG + chunk(b"IHDR", ihdr)
            + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))

def chunk(tipo, dados):
    return (struct.pack(">I", len(dados)) + tipo + dados
            + struct.pack(">I", zlib.crc32(tipo + dados) & 0xFFFFFFFF))

def png_raw(raw, w=4, h=3):
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)
    return (G.PNG_SIG + chunk(b"IHDR", ihdr)
            + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))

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
    with tempfile.TemporaryDirectory(prefix="v39-snap-") as td:
        scr = build_fake(Path(td) / "t1")
        s1 = G.capturar(scr=scr, proc_fn=LIVRE)
        s2 = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("liberado_sintetico_png_valida",
            s1["liberado_compilar_renderizar"] and s1["exit_code_guarda"] == 0
            and all(f["folhas_fechadas"][0]["largura"] == 4
                    for f in s1["trio"].values()),
            f"digest={s1['digest']}")
        reg("determinismo_digest", s1["digest"] == s2["digest"],
            "mesmo conteudo, mesmo digest")
        # NOVO v39: truncada apos IHDR (v38 aceitava) bloqueia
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
        # regressao v38: folha falsa (texto .png, hash confere) bloqueia
        scr = build_fake(Path(td) / "t3", folha=b"nao sou png " * 10)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_png_falsa_bloqueia",
            not s["liberado_compilar_renderizar"]
            and s["exit_code_guarda"] == 2
            and any("PNG completa" in m for m in s["motivos_bloqueio"]),
            f"motivos={s['motivos_bloqueio'][:2]}")
        # regressao v38: IHDR com CRC errado bloqueia
        ruim = bytearray(png_minimo()); ruim[20] ^= 0xFF
        scr = build_fake(Path(td) / "t4", folha=bytes(ruim))
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_ihdr_crc_errado_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("PNG completa" in m for m in s["motivos_bloqueio"]),
            "CRC IHDR nao confere")
        # regressao v38: symlink da folha para fora (hash confere) bloqueia
        scr = build_fake(Path(td) / "t5", symlink_folha=True)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_symlink_escape_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("symlink/escape" in m for m in s["motivos_bloqueio"]),
            f"motivos={s['motivos_bloqueio'][:2]}")
        # regressao v38: path duplicado no manifesto bloqueia
        scr = build_fake(Path(td) / "t6", duplicar=True)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("manifesto_duplicata_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("duplicado" in m for m in s["motivos_bloqueio"]),
            "duas linhas mesmo path")
        # regressao v38: DONE com hash embutido em hex mais longo bloqueia
        scr = build_fake(Path(td) / "t7", done_token=False)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("done_substring_nao_token_bloqueia",
            not s["liberado_compilar_renderizar"]
            and any("token isolado" in m for m in s["motivos_bloqueio"]),
            "substring de hex longo nao e token")
        # herdados v37/v38 (regressao)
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
    (BASE / "out/snapshot_v39.json").write_text(
        json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
    res = testes()
    (BASE / "out/testes_snapshot_v39.json").write_text(json.dumps(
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
    (BASE / "out/contrato_render_v39.json").write_text(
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
