#!/usr/bin/env python3
"""Etapa 03 (1ap): varredura SOMENTE LEITURA adocao/marcador v3 desde
1ao, comparavel a 1ao (mesma classificacao presenca/parse teto 256 KiB,
snapshot mtime+size, ninguem migrado/tocado). Validador = v3 da 1g.
Saude por stat/parse, nenhuma saida alheia hasheada. Cortes: varredura
1ao (baseline) e RELATORIO 1g (front.json mtime = proxy nascimento)."""
import importlib.util, json, os, sys, time
sys.dont_write_bytecode = True
from datetime import datetime, timezone
from pathlib import Path
BASE = Path(__file__).resolve().parent.parent
RAIZ = BASE.parent
G = RAIZ / "infra-checkpoint-identidade-origem-2026-12-14"
H = RAIZ / "infra-checkpoint-auditoria-1ao-2026-12-14"
CAP, CAP_CK = 256 * 1024, 4 * 1024 * 1024
BIBLIOTECA = "infra-checkpoint-frentes-2026-12-14"
def snapshot(dirs):
    snap = {}
    for d in dirs:
        for nome in ("front.json", "checkpoint.json", "DONE", "BRIEF.json"):
            try:
                st = os.stat(d / nome)
                snap[f"{d.name}/{nome}"] = (st.st_mtime_ns, st.st_size)
            except OSError: pass
    return snap
def classifica(d):
    fj, ck, done = d / "front.json", d / "checkpoint.json", d / "DONE"
    brief = (d / "BRIEF.json").exists()
    if fj.exists():
        try: spec = json.loads(fj.read_bytes()[:CAP])
        except Exception as e:
            return "colisao_brief", f"front.json ilegivel: {type(e).__name__}", None, None
        ok = isinstance(spec, dict) and isinstance(spec.get("steps"), list) \
            and spec["steps"] and all(isinstance(s, dict) and "name" in s
            and "fn" in s and s.get("outputs") for s in spec["steps"]) \
            and bool(spec.get("front_id"))
        if not ok:
            chaves = sorted(spec.keys())[:8] if isinstance(spec, dict) else type(spec).__name__
            return "colisao_brief", f"front.json sem spec ckpt (chaves={chaves})", None, None
        sub = "concluida(DONE)" if done.exists() else (
            "em_andamento(checkpoint)" if ck.exists() else "declarada_sem_checkpoint")
        return "adocao_valida", f"{sub} schema={spec.get('schema','?')} etapas={len(spec['steps'])} id={spec.get('front_id')}", spec.get("front_id"), spec
    if ck.exists() or done.exists():
        return "checkpoint_orfao", "checkpoint/DONE sem front.json", None, None
    if brief:
        return "brief_ok_sem_checkpoint", "BRIEF.json presente, sem front.json", None, None
    return "sem_checkpoint", "", None, None
def gerador_brief(d):
    try:
        b = json.loads((d / "BRIEF.json").read_bytes()[:CAP])
        return b.get("gerador") if isinstance(b, dict) else None
    except Exception: return None
def saude(d, spec):
    declaradas = [s["name"] for s in spec["steps"]]
    manuais = [s["name"] for s in spec["steps"] if s.get("fn") == "manual"]
    concluidas, ck_erro, ck_bytes = [], None, None
    ck = d / "checkpoint.json"
    if ck.exists():
        ck_bytes = ck.stat().st_size
        if ck_bytes <= CAP_CK:
            try: concluidas = sorted(json.loads(ck.read_bytes()).get("completed", {}))
            except Exception as e: ck_erro = f"{type(e).__name__}: {e}"
        else: ck_erro = f"checkpoint.json {ck_bytes} B > teto {CAP_CK}; nao parseado"
    pendentes = [n for n in declaradas if n not in concluidas]
    ausentes, bytes_, n = [], 0, 0
    for s in spec["steps"]:
        for o in s.get("outputs", []):
            n += 1
            try: bytes_ += (d / o).stat().st_size
            except OSError:
                if s["name"] in concluidas: ausentes.append(f"{s['name']}:{o}")
    return {"etapas_declaradas": len(declaradas), "concluidas": concluidas,
     "pendentes": pendentes,
     "manuais_pendentes": [x for x in manuais if x in pendentes],
     "done": (d / "DONE").exists(), "checkpoint_bytes": ck_bytes,
     "checkpoint_erro": ck_erro, "saidas_declaradas": n,
     "saidas_bytes_stat": bytes_,
     "saidas_de_etapa_concluida_ausentes": ausentes}
def main():
    t0 = time.time()
    var1ao = json.loads((H / "out/varredura.json").read_text())
    sau1ao = json.loads((H / "out/saude.json").read_text())["resumo"]
    corte1ao = (H / "out/varredura.json").stat().st_mtime
    corte1g = (G / "RELATORIO.md").stat().st_mtime
    sm = importlib.util.spec_from_file_location(
        "gerar_frente_v3", G / "scripts/gerar_frente_v3.py")
    mod = importlib.util.module_from_spec(sm); sm.loader.exec_module(mod)
    dirs = sorted([d for d in RAIZ.iterdir() if d.is_dir()], key=lambda d: d.name)
    antes = snapshot(dirs)
    itens, cont, ids = [], {}, {}
    saude_itens, forks = {}, []
    for d in dirs:
        try:
            classe, detalhe, fid, spec = classifica(d)
            mtime_dir = d.stat().st_mtime
            fj = d / "front.json"
            mtime_front = fj.stat().st_mtime if fj.exists() else None
            fork = (d / "checkpoint_frentes/ckpt.py").exists() and d.name != BIBLIOTECA
            origem_solto = (d / "checkpoint_frentes/ORIGEM.json").exists() and d.name != BIBLIOTECA
        except Exception as e:
            classe, detalhe, fid, spec = "erro_leitura", f"{type(e).__name__}: {e}", None, None
            mtime_dir, mtime_front, fork, origem_solto = 0, None, False, False
        cont[classe] = cont.get(classe, 0) + 1
        if fid: ids.setdefault(fid, []).append(d.name)
        item = {"dir": d.name, "classe": classe, "detalhe": detalhe,
         "eu": d.name == BASE.name, "gerador_brief": gerador_brief(d),
         "dir_mtime_utc": datetime.fromtimestamp(mtime_dir, timezone.utc).isoformat() if mtime_dir else None,
         "front_mtime_utc": datetime.fromtimestamp(mtime_front, timezone.utc).isoformat() if mtime_front else None,
         "_front_mtime": mtime_front}
        if classe != "sem_checkpoint" or item["eu"]:
            try:
                v = mod.validar(d)
                item["validador_v3"] = {"ok": v["ok"],
                 "formato_brief": v["formato_brief"],
                 "biblioteca_origem": v["biblioteca_origem"],
                 "identidade_origem": v["identidade_origem"],
                 "problemas": v["problemas"], "avisos": v["avisos"]}
            except Exception as e:
                item["validador_v3"] = {"ok": False,
                 "problemas": [f"{type(e).__name__}: {e}"]}
            itens.append(item)
            if classe == "adocao_valida" and spec:
                saude_itens[d.name] = saude(d, spec)
        if fork: forks.append(d.name)
        if origem_solto: item["origem_solto"] = True
    depois = snapshot(dirs)
    mudados = sorted(k for k, v in antes.items()
                     if depois.get(k) != v and not k.startswith(BASE.name + "/"))
    novos = sorted(k for k in depois if k not in antes
                   and not k.startswith(BASE.name + "/"))
    def conta(lista):
        c = {}
        for i in lista: c[i["classe"]] = c.get(i["classe"], 0) + 1
        return c
    def geradores(lista):
        c = {}
        for i in lista:
            g = i["gerador_brief"] or "(sem campo gerador)"
            c[g] = c.get(g, 0) + 1
        return c
    val_ok = [i["dir"] for i in itens if i.get("validador_v3", {}).get("ok")]
    val_prob = {i["dir"]: i["validador_v3"]["problemas"] for i in itens
                if not i.get("validador_v3", {}).get("ok")}
    formatos = {}
    for i in itens:
        f = i.get("validador_v3", {}).get("formato_brief", "?")
        formatos[f] = formatos.get(f, 0) + 1
    def apos(corte):
        fr = [i for i in itens if i["_front_mtime"] and i["_front_mtime"] > corte]
        return {"n": len(fr), "contagem": conta(fr),
                "geradores_brief": geradores(fr),
                "dirs": [i["dir"] for i in fr],
                "v3": [i["dir"] for i in fr if (i["gerador_brief"] or "").startswith("gerar_frente/3")],
                "v2": [i["dir"] for i in fr if (i["gerador_brief"] or "").startswith("gerar_frente/2")],
                "sem_marcador": [i["dir"] for i in fr if not i["gerador_brief"]]}
    apos1g, apos1ao = apos(corte1g), apos(corte1ao)
    ids_1ao = {i["dir"] for i in var1ao["itens_relevantes"] if i["classe"] == "adocao_valida"}
    novas = [i for i in itens if i["classe"] == "adocao_valida" and i["dir"] not in ids_1ao]
    sumidas = sorted(ids_1ao - {i["dir"] for i in itens if i["classe"] == "adocao_valida"})
    adocoes_novas = {"n": len(novas), "dirs": [i["dir"] for i in novas],
     "geradores_brief": geradores(novas),
     "v3": [i["dir"] for i in novas if (i["gerador_brief"] or "").startswith("gerar_frente/3")],
     "v2": [i["dir"] for i in novas if (i["gerador_brief"] or "").startswith("gerar_frente/2")],
     "sem_marcador": [i["dir"] for i in novas if not i["gerador_brief"]],
     "sumidas_vs_1ao": sumidas}
    avisos_nomeados = {i["dir"]: i["validador_v3"]["avisos"] for i in itens
     if i.get("validador_v3", {}).get("avisos")}
    for i in itens: i.pop("_front_mtime")
    rel = {"raiz": str(RAIZ), "total_dirs": len(dirs), "contagem": cont,
     "baseline_1ao": {"total_dirs": var1ao["total_dirs"],
      "contagem": var1ao["contagem"],
      "validador_ok": var1ao["validador_v3"]["ok"],
      "validador_alvos": var1ao["validador_v3"]["alvos"],
      "front_apos_1g": var1ao["front_apos_1g"],
      "saude": {"done": len(sau1ao["concluidas_done"]),
                "em_andamento": len(sau1ao["em_andamento"]),
                "manuais_pendentes": sau1ao["manuais_pendentes_total"]}},
     "delta_vs_1ao": {"total_dirs": len(dirs) - var1ao["total_dirs"],
      "adocao_valida": cont.get("adocao_valida", 0) - var1ao["contagem"].get("adocao_valida", 0),
      "sem_checkpoint": cont.get("sem_checkpoint", 0) - var1ao["contagem"].get("sem_checkpoint", 0)},
     "corte_1ao_utc": datetime.fromtimestamp(corte1ao, timezone.utc).isoformat(),
     "corte_1g_utc": datetime.fromtimestamp(corte1g, timezone.utc).isoformat(),
     "colisoes": [i for i in itens if i["classe"] == "colisao_brief"],
     "orfaos": [i for i in itens if i["classe"] == "checkpoint_orfao"],
     "brief_sem_checkpoint": [i for i in itens if i["classe"] == "brief_ok_sem_checkpoint"],
     "ids_duplicados": {k: v for k, v in ids.items() if len(v) > 1},
     "possiveis_forks_topo": forks,
     "validador_v3": {"alvos": len(itens), "ok": len(val_ok),
      "ok_dirs": val_ok, "com_problemas": val_prob,
      "formatos_brief": formatos, "geradores_brief": geradores(itens),
      "nota": "auditoria v3: legado/ausente=aviso; 1ao era ok 187/188 legado8/schema176/ausente4, marcador v3 7/7 adocoes novas desde 1an (157/158 janelas; squeeze-v36 sem campo gerador DONE unica quebra), unico problema historico v28 DONE sem etapa manual, avisos 14 incl BRIEF!=params perna-titjob-v3 DONE sem corrigir, janela 1ao nao limpa snapshot717 1 mudado/0 novos barriga-umbigo-v15/checkpoint.json"},
     "front_apos_1g": apos1g, "front_apos_1ao": apos1ao,
     "adocoes_novas_desde_1ao": adocoes_novas, "avisos_nomeados": avisos_nomeados,
     "itens_relevantes": itens,
     "somente_leitura": {"snapshot_arquivos": len(antes),
      "mudados_durante": mudados, "novos_durante": novos,
      "provado_sem_mudanca_alheia": not mudados and not novos},
     "duracao_s": round(time.time() - t0, 3),
     "nota": "ninguem migrado/tocado; front mtime e proxy (edicao de etapas tambem move); saude stat/parse sem hashear saidas"}
    (BASE / "out/varredura.json").write_text(
        json.dumps(rel, indent=1, ensure_ascii=False) + "\n")
    resumo = {"frentes_adocao": len(saude_itens),
     "concluidas_done": sorted(k for k, v in saude_itens.items() if v["done"]),
     "em_andamento": sorted(k for k, v in saude_itens.items() if not v["done"]),
     "com_checkpoint_erro": {k: v["checkpoint_erro"] for k, v in saude_itens.items() if v["checkpoint_erro"]},
     "saidas_de_concluida_ausentes": {k: v["saidas_de_etapa_concluida_ausentes"] for k, v in saude_itens.items() if v["saidas_de_etapa_concluida_ausentes"]},
     "manuais_pendentes_total": sum(len(v["manuais_pendentes"]) for v in saude_itens.values()),
     "saidas_bytes_stat_total": sum(v["saidas_bytes_stat"] for v in saude_itens.values()),
     "baseline_1ao": rel["baseline_1ao"]["saude"],
     "metodo": "stat+parse checkpoint (teto 4 MiB); nenhuma saida hasheada"}
    (BASE / "out/saude.json").write_text(
        json.dumps({"resumo": resumo, "frentes": saude_itens},
                   indent=1, ensure_ascii=False) + "\n")
    md = ["# Varredura 1ap adocao v3 (somente leitura, comparavel a 1ao)", "",
     f"Raiz `{RAIZ}` — {len(dirs)} dirs, delta vs 1ao {rel['delta_vs_1ao']}, so-leitura sem mudanca alheia: {rel['somente_leitura']['provado_sem_mudanca_alheia']} (mudados {mudados}, novos {novos})", "",
     "| classe | n |", "|---|---:|"] + \
     [f"| {k} | {v} |" for k, v in sorted(cont.items())] + ["",
     f"Validador v3 (auditoria): ok {len(val_ok)}/{len(itens)}; formatos {formatos}; geradores {geradores(itens)}; com problemas {val_prob}",
     f"front.json apos 1g: {apos1g}",
     f"front.json apos 1ao: {apos1ao}",
     f"Adocoes novas nominais desde 1ao: {adocoes_novas}",
     f"Avisos nomeados: {avisos_nomeados}",
     f"Colisoes {len(rel['colisoes'])} · Orfaos {len(rel['orfaos'])} · Brief sem checkpoint {len(rel['brief_sem_checkpoint'])} · IDs duplicados {rel['ids_duplicados']} · Forks topo {forks}",
     f"Saude (stat/parse): {resumo}", "", "## Itens relevantes"] + \
     [f"- `{i['dir']}` — **{i['classe']}** {i['detalhe']} | gerador={i['gerador_brief']} v3 ok={i.get('validador_v3', {}).get('ok')} formato={i.get('validador_v3', {}).get('formato_brief')} problemas={i.get('validador_v3', {}).get('problemas')} avisos={i.get('validador_v3', {}).get('avisos')}" for i in itens]
    (BASE / "out/varredura.md").write_text("\n".join(md) + "\n")
    print(json.dumps(cont), "total", len(dirs), "delta", rel["delta_vs_1ao"],
          "v3_ok", len(val_ok), "/", len(itens), "formatos", formatos,
          "geradores", geradores(itens),
          "apos1g", apos1g["n"], apos1g["geradores_brief"],
          "apos1ao", apos1ao["n"], apos1ao["geradores_brief"], apos1ao["dirs"],
          "problemas", val_prob, "mudados", mudados, "novos", novos,
          "novas", adocoes_novas, "saude_done", len(resumo["concluidas_done"]),
          "em_andamento", len(resumo["em_andamento"]),
          "manuais", resumo["manuais_pendentes_total"],
          "ausentes", resumo["saidas_de_concluida_ausentes"])
if __name__ == "__main__": main()
