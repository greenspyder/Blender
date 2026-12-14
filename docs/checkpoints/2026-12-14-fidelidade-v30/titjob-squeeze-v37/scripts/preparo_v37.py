#!/usr/bin/env python3
"""02_snapshot_offline v37: (1) UM snapshot real (decisao da frente,
sem polling/re-checagem para liberar); (2) testes sinteticos da guarda
snapshot em diretorios temporarios (trio falso fechado, mutacoes
TOCTOU, leitura rasgada, ABA, snapshot velho) -- nao toca no trio
real nem em Godot. Saidas: out/snapshot_v37.json,
out/testes_snapshot_v37.json, out/contrato_render_v37.json."""
import hashlib, json, os, sys, tempfile, time
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
SCR = BASE.parent
sys.path.insert(0, str(BASE / "scripts"))
import guarda_snapshot_v37 as G

CLAUSULA = ("Validação SEM ROUPA; V30 lado a lado com o jogo na mesma "
            "pose/enquadramento do vídeo ou declarar sem equivalente "
            "direto; print isolado não basta; portão `max_local`; "
            "Lucas/PC/S25 portão final.")
LIVRE = lambda: (0, [])

def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def build_fake(root, folha_no_manifesto=True, fechar=True):
    """Trio sintetico fechado hash+folha sob root/scr."""
    scr = Path(root) / "scr"
    for _, d, v in G.TRIO:
        p = scr / d
        (p / "sheets").mkdir(parents=True)
        (p / f"RELATORIO_{v.upper()}.md").write_text(
            f"# relatorio sintetico {v}\n" + "x" * 300 + "\n")
        (p / "sheets" / "folha_v30_lado_a_lado.png").write_bytes(
            b"\x89PNG sintetico " + v.encode() * 20)
        (p / "checkpoint.json").write_text(
            json.dumps({"front": d, "status": "done"}) + "\n")
        if fechar:
            (p / "DONE").write_text(sha(p / "checkpoint.json") + "\n")
            linhas = [f"{sha(p / f'RELATORIO_{v.upper()}.md')}  "
                      f"RELATORIO_{v.upper()}.md"]
            if folha_no_manifesto:
                linhas.append(
                    f"{sha(p / 'sheets' / 'folha_v30_lado_a_lado.png')}  "
                    "sheets/folha_v30_lado_a_lado.png")
            (p / f"MANIFESTO_{v.upper()}.txt").write_text(
                "\n".join(linhas) + "\n")
    return scr

def testes():
    res = []
    def reg(nome, ok, detalhe):
        res.append({"teste": nome, "ok": bool(ok), "detalhe": detalhe})
    with tempfile.TemporaryDirectory(prefix="v37-snap-") as td:
        # 1 liberado sintetico + 2 determinismo
        scr = build_fake(Path(td) / "t1")
        s1 = G.capturar(scr=scr, proc_fn=LIVRE)
        s2 = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("liberado_sintetico", s1["liberado_compilar_renderizar"]
            and s1["leitura_consistente"] and not s1["motivos_bloqueio"],
            f"digest={s1['digest']}")
        reg("determinismo_digest", s1["digest"] == s2["digest"],
            "mesmo conteudo, mesmo digest (capturado_em fora do digest)")
        # 3 touch-only nao invalida
        alvo = scr / G.TRIO[0][1] / "RELATORIO_V7.md"
        os.utime(alvo, (time.time() + 3600, time.time() + 3600))
        v = G.verificar(s1["digest"], scr=scr, proc_fn=LIVRE)
        reg("touch_only_nao_invalida", v["autoriza_godot_agora"],
            "mtime fora do digest; conteudo identico autoriza")
        # 4 mutacao relatorio apos snapshot: verificar rejeita
        alvo.write_text(alvo.read_text() + "mutacao TOCTOU\n")
        v = G.verificar(s1["digest"], scr=scr, proc_fn=LIVRE)
        reg("mutacao_relatorio_rejeitada",
            not v["autoriza_godot_agora"] and not v["digest_confere"]
            and not v["liberado_compilar_renderizar"],
            f"motivos={v['motivos_bloqueio']}")
        # 5 mutacao folha
        scr = build_fake(Path(td) / "t5")
        d0 = G.capturar(scr=scr, proc_fn=LIVRE)["digest"]
        folha = scr / G.TRIO[1][1] / "sheets" / "folha_v30_lado_a_lado.png"
        folha.write_bytes(folha.read_bytes() + b"X")
        v = G.verificar(d0, scr=scr, proc_fn=LIVRE)
        reg("mutacao_folha_rejeitada", not v["autoriza_godot_agora"]
            and not v["digest_confere"], f"motivos={v['motivos_bloqueio']}")
        # 6 DONE adulterado
        scr = build_fake(Path(td) / "t6")
        d0 = G.capturar(scr=scr, proc_fn=LIVRE)["digest"]
        (scr / G.TRIO[2][1] / "DONE").write_text("0" * 64 + "\n")
        v = G.verificar(d0, scr=scr, proc_fn=LIVRE)
        reg("done_adulterado_rejeitado", not v["autoriza_godot_agora"],
            f"motivos={v['motivos_bloqueio']}")
        # 7 fila ocupada bloqueia e muda digest
        scr = build_fake(Path(td) / "t7")
        sl = G.capturar(scr=scr, proc_fn=LIVRE)
        so = G.capturar(scr=scr, proc_fn=lambda: (1, ["render.gd"]))
        reg("fila_ocupada_bloqueia", sl["liberado_compilar_renderizar"]
            and not so["liberado_compilar_renderizar"]
            and so["digest"] != sl["digest"],
            f"motivos={so['motivos_bloqueio']}")
        # 8 leitura rasgada: mutacao entre passa1 e passa2
        scr = build_fake(Path(td) / "t8")
        alvo = scr / G.TRIO[0][1] / "RELATORIO_V7.md"
        def rasga():
            alvo.write_text(alvo.read_text() + "durante captura\n")
        s = G.capturar(scr=scr, proc_fn=LIVRE, hook=rasga)
        reg("leitura_rasgada_invalida", not s["leitura_consistente"]
            and not s["liberado_compilar_renderizar"],
            f"motivos={s['motivos_bloqueio']}")
        # 9 ABA: muta e restaura dentro da janela = limite provado
        scr = build_fake(Path(td) / "t9")
        alvo = scr / G.TRIO[0][1] / "RELATORIO_V7.md"
        orig = alvo.read_bytes()
        def aba():
            alvo.write_bytes(orig + b"temporario")
            alvo.write_bytes(orig)
        s = G.capturar(scr=scr, proc_fn=LIVRE, hook=aba)
        reg("aba_limite_declarado", s["leitura_consistente"]
            and s["liberado_compilar_renderizar"],
            "mutacao-e-restauracao entre passas NAO detectada "
            "(limite honesto, nao ganho)")
        # 10 folha fora do manifesto bloqueia (hash+folha)
        scr = build_fake(Path(td) / "t10", folha_no_manifesto=False)
        s = G.capturar(scr=scr, proc_fn=LIVRE)
        reg("folha_fora_manifesto_bloqueia",
            not s["liberado_compilar_renderizar"]
            and all("folha" in m for m in s["motivos_bloqueio"]),
            f"motivos={s['motivos_bloqueio']}")
        # 11 snapshot velho bloqueado nao autoriza apos fechar
        scr = build_fake(Path(td) / "t11", fechar=False)
        sb = G.capturar(scr=scr, proc_fn=LIVRE)
        scr2 = build_fake(Path(td) / "t11b", fechar=True)
        # mesmo scr: fechar no lugar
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
            and not v["digest_confere"]
            and not v["autoriza_godot_agora"],
            "fechou depois: liberado no estado novo, mas digest velho "
            "rejeitado; exige snapshot novo/frente nova, sem polling")
    return res

def main():
    snap = G.capturar()  # snapshot UNICO real: a decisao desta frente
    (BASE / "out").mkdir(exist_ok=True)
    (BASE / "out/snapshot_v37.json").write_text(
        json.dumps(snap, indent=1, ensure_ascii=False) + "\n")
    res = testes()
    (BASE / "out/testes_snapshot_v37.json").write_text(json.dumps(
        {"testes": res, "ok": sum(r["ok"] for r in res),
         "total": len(res),
         "nota": "sintetico em tmp; trio real so no snapshot unico"},
        indent=1, ensure_ascii=False) + "\n")
    contrato = {
        "clausula": CLAUSULA,
        "snapshot_digest": snap["digest"],
        "snapshot_capturado_em_utc": snap["capturado_em_utc"],
        "liberado": snap["liberado_compilar_renderizar"],
        "motivos_bloqueio": snap["motivos_bloqueio"],
        "dose": [0, 0.5, 1], "h_m": [0.01, 0.02],
        "zoom": ["x=0", "x=+h/2", "x=-h/2"],
        "candidatos": "cubico padrao; cp50 so se zoom x=0 mostrar vinco "
                      "e x=-h/2 limpo; quintico ref; centro-plano puro "
                      "nao (vinco desloca, v36)",
        "hide_somente": ["dress_001*", "panties_001*"],
        "nunca_hide": ["body_010*"],
        "folha": "V30 lado a lado sem roupa mesma pose/enquadramento "
                 "ou sem equivalente direto declarado",
        "max_local": "remedido com e sem blend (nao reusar provisorio)",
        "mtime": "conferir render x GLB x .scn (render mais novo)",
        "anti_toctou": "verificar(snapshot_digest) identico "
                       "imediatamente antes de cada Godot; divergiu, "
                       "abortar sem nova autorizacao",
        "dose_q18_tdose_h_peso": "abertos, nao presumidos/adotados",
        "decisao": ("executar contrato" if snap["liberado_compilar_renderizar"]
                    else "BLOQUEADO no snapshot unico: offline, sem "
                         "compilar/renderizar/adotar, sem polling")}
    (BASE / "out/contrato_render_v37.json").write_text(
        json.dumps(contrato, indent=1, ensure_ascii=False) + "\n")
    print(f"snapshot liberado={snap['liberado_compilar_renderizar']} "
          f"digest={snap['digest']} consistente={snap['leitura_consistente']}")
    for m in snap["motivos_bloqueio"]:
        print(" bloqueio:", m)
    print(f"testes sinteticos {sum(r['ok'] for r in res)}/{len(res)} ok")
    for r in res:
        print((" OK " if r["ok"] else "FAIL"), r["teste"])
    raise SystemExit(0 if all(r["ok"] for r in res) else 1)

if __name__ == "__main__":
    main()
