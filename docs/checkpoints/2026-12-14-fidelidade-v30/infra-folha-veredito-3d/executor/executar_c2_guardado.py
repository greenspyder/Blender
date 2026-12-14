#!/usr/bin/env python3
"""Executor guardado do C2 pre-registrado (3c) + guarda do passe de ID.

Regra da frente 3d: snapshot UNICO, sem polling. So executa os 180 jobs
confirmatorios (ou libera o checklist do passe de ID) em janela exclusiva
livre: 0 processos Godot em /proc e load1 <= ncpu -- ou com
--ordem-coordenador "<texto>" registrado na saida. Sem janela: recusa
(exit 3), nao espera, nao compete com render prioritario
(perna/bracos/maos/rosto/circulo). Peito H16 perfeito nao e tocado.

Confirmatorio: plano/desenho/biblioteca conferidos por sha256 antes de
qualquer job; cada job regenerado == plano (determinismo conferido);
sintese + comparador real infra3 com ID; desfecho congelado 3c (top-5,
peak max_local > 0.04, bbox sobrepoe pegada +-2px); cache atomico por job
(retomavel, morte perde <=1 job); progresso imprime SO contagem (sem
olhar intermediario); analise so com 180/180. Invalido (crash/divergencia,
nunca desfecho) substitui pelo proximo slot da stream do estrato
(slot+1000*k, k<=5), contado e reportado.

Modo --stub: mecanica do executor com comparador falso deterministico,
namespace e diretorio separados; RECUSA seed confirmatoria e qualquer
saida dentro do diretorio confirmatorio. Stub nao e evidencia C2.
Importa kit_folha_id da 3c e comparador_id da infra3; nao forka nada.
"""
import argparse, hashlib, json, os, sys, time
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
SCRATCH = BASE.parent
B3C = SCRATCH / "infra-folha-veredito-id-3c-2026-12-14"
HASH_PLANO = "4562e3b2094741fb5fe3b98708d23ba7ad8fb1e6c351b7bdedb6791fdae473aa"
HASH_BIB = "182a99b2a50488f9976148cef8ba32fbf575c62bca6f2bf548ef0227bc687f8f"
SEED_CONFIRMATORIO = "c2-3c-confirmatorio-v1"

def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()

def snapshot_guarda(simular_godot=None, simular_load1=None):
    """Uma leitura; sem polling/sleep. Injecao so para teste deterministico."""
    if simular_godot is None:
        godot = 0
        for d in Path("/proc").iterdir():
            if d.name.isdigit():
                try:
                    if "Godot" in Path(os.readlink(d / "exe")).name:
                        godot += 1
                except OSError:
                    pass
    else:
        godot = simular_godot
    load1 = os.getloadavg()[0] if simular_load1 is None else simular_load1
    ncpu = os.cpu_count() or 1
    return {"quando_unix": int(time.time()), "godot_vivos": godot,
            "load1": round(load1, 2), "ncpu": ncpu,
            "criterio": "0 Godot e load1 <= ncpu",
            "livre": godot == 0 and load1 <= ncpu}

def conferir_plano(plano):
    jobs = plano["jobs"]
    assert plano["seed"] == SEED_CONFIRMATORIO, "seed do plano divergiu"
    assert len(jobs) == 180, f"plano com {len(jobs)} jobs != 180"
    chaves = [j["chave"] for j in jobs]
    assert len(set(chaves)) == 180, "chaves duplicadas no plano"
    from collections import Counter
    estrato = Counter((j["largura"], j["categoria"]) for j in jobs)
    assert all(v == 30 for v in estrato.values()) and len(estrato) == 6, estrato
    celula = Counter((j["largura"], j["categoria"],
                      next(f[0] for f in ([6, 10], [10, 14], [14, 999])
                           if f[0] <= j["d_vis"] < f[1])) for j in jobs)
    assert all(v == 10 for v in celula.values()) and len(celula) == 18, celula
    return {"jobs": 180, "estratos": 6, "n_por_estrato": 30,
            "celulas": 18, "n_por_celula": 10}

def _atomico(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(json.dumps(obj, indent=1, ensure_ascii=False) + "\n")
    os.replace(tmp, path)

def _sobrepoe(a, b, pad=2):
    return not (a[2] + pad < b[0] or b[2] + pad < a[0]
                or a[3] + pad < b[1] or b[3] + pad < a[1])

def executar_job_real(job):
    """Regenera == plano, sintetiza, compara. Levanta em invalido."""
    sys.path.insert(0, str(B3C / "biblioteca"))
    sys.path.insert(0, str(SCRATCH / "infra-folha-veredito-id-2026-12-14/codigo"))
    import numpy as np
    import kit_folha_id as kit
    import comparador_id
    faixa = next(f for f in kit.DESENHO_C2["faixas_d_vis"]
                 if f[0] <= job["d_vis"] < f[1])
    job2, mask, view = kit.gerar_job(job["seed"], job["largura"],
                                     job["categoria"], faixa, job["slot"])
    if job2 != job:
        raise ValueError(f"regenerado diverge do plano: {job['chave']}")
    Y, alfa, lab = kit.hospedeiro(view)
    Yc, ac, lc = kit.sintetizar_candidato(job, mask)
    rgb = lambda A: np.stack([np.clip(np.round(A * 255), 0, 255).astype(np.uint8)] * 3, axis=2)
    out = comparador_id.compare_id(rgb(Yc), rgb(Y), id_pair=(lc, lab))
    peaks = [d["peak_max_local"] for d in out["discrepancies"][:5]
             if d["peak_max_local"] > kit.TAU_VIS
             and _sobrepoe(d["bbox"], job["bbox_pegada"])]
    return {"entregue": bool(peaks), "peak": max(peaks) if peaks else 0.0,
            "max_local_global": out["global"]["max_local"],
            "n_discrepancias": len(out["discrepancies"])}

def executar_job_stub(job, falhar_uma_vez=None):
    """Falso deterministico: so mecanica. Nunca evidencia."""
    if falhar_uma_vez and job["chave"] == falhar_uma_vez:
        raise RuntimeError("crash simulado do comparador (teste de invalido)")
    h = int(hashlib.sha256(job["chave"].encode()).hexdigest()[:8], 16)
    entregue = h % 10 != 0
    return {"entregue": entregue, "peak": 0.1 if entregue else 0.0,
            "max_local_global": 0.1 if entregue else 0.0, "n_discrepancias": 1}

def rodar(jobs, dir_saida, fn_job, limite=None, rotulo="confirmatorio"):
    """Cache atomico por job; retoma pulando pronto; sem olhar desfecho."""
    dir_saida = Path(dir_saida)
    feitos, invalidos, novos = [], [], 0
    for job in jobs:
        cache = dir_saida / "jobs" / (hashlib.sha256(
            job["chave"].encode()).hexdigest()[:16] + ".json")
        if cache.is_file():
            feitos.append(json.loads(cache.read_text()))
            continue
        if limite is not None and novos >= limite:
            break
        atual, k = job, 0
        while True:
            try:
                res = fn_job(atual)
                break
            except Exception as e:
                k += 1
                invalidos.append({"chave": atual["chave"], "erro": str(e)[:200],
                                  "substituicao_k": k})
                if k > 5:
                    raise
                # proximo da stream do estrato: mesmo desenho, slot deslocado.
                # No confirmatorio o job substituto e gerado pela biblioteca;
                # no stub, so a chave muda (mecanica).
                atual = dict(job, slot=job["slot"] + 1000 * k,
                             chave=job["chave"] + f"|sub{k}")
                if rotulo == "confirmatorio":
                    sys.path.insert(0, str(B3C / "biblioteca"))
                    import kit_folha_id as kit
                    faixa = next(f for f in kit.DESENHO_C2["faixas_d_vis"]
                                 if f[0] <= job["d_vis"] < f[1])
                    novo, _, _ = kit.gerar_job(job["seed"], job["largura"],
                                               job["categoria"], faixa,
                                               atual["slot"])
                    if novo is None:
                        continue
                    atual = novo
        reg = {**{c: atual[c] for c in ("chave", "largura", "categoria",
                                        "d_vis", "subfamilia", "forma",
                                        "hospedeiro_nome")},
               **res, "substituicoes": k}
        _atomico(cache, reg)
        feitos.append(reg)
        novos += 1
        print(f"{rotulo}: {len(feitos)}/{len(jobs)} jobs prontos", flush=True)
    return feitos, invalidos, novos

def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--saida", default=str(BASE / "resultados/c2_confirmatorio"))
    ap.add_argument("--ordem-coordenador", default="",
                    help="texto da ordem que autoriza fora da janela livre")
    ap.add_argument("--stub", action="store_true", help="mecanica, sem evidencia")
    ap.add_argument("--limite", type=int, default=None,
                    help="so stub/teste: parar apos N jobs novos")
    ap.add_argument("--passe-id-checklist", action="store_true",
                    help="so libera checklist se janela livre; nao renderiza")
    ap.add_argument("--simular-godot", type=int, default=None,
                    help="teste deterministico da guarda")
    ap.add_argument("--simular-load1", type=float, default=None)
    a = ap.parse_args(argv)
    try:
        os.nice(19)
    except OSError:
        pass
    snap = snapshot_guarda(a.simular_godot, a.simular_load1)
    if not snap["livre"] and not a.ordem_coordenador and not a.stub:
        print(json.dumps({"recusado": "sem janela exclusiva livre; nao "
                          "executar, nao fazer polling, declarar pendente",
                          "snapshot": snap}, ensure_ascii=False))
        return 3
    if a.passe_id_checklist:
        print(json.dumps({"passe_id": "janela livre: seguir RECEITA 3c B "
                          "(sem roupa, hide dress_001*+panties_001*, nunca "
                          "body_010*, ID x16, MSAA off, conferir-id estrito, "
                          "V30 lado a lado ou sem-equivalente com motivo)",
                          "snapshot": snap}, ensure_ascii=False))
        return 0
    # hashes antes de qualquer job (confirmatorio e stub leem o mesmo plano)
    if sha(B3C / "out/plano_c2.json") != HASH_PLANO:
        print("RECUSA: hash do plano 3c divergiu"); return 2
    if sha(B3C / "biblioteca/kit_folha_id.py") != HASH_BIB:
        print("RECUSA: hash da biblioteca 3c divergiu"); return 2
    plano = json.loads((B3C / "out/plano_c2.json").read_text())
    estrutura = conferir_plano(plano)
    saida = Path(a.saida)
    if a.stub:
        if "c2_confirmatorio" in str(saida):
            print("RECUSA: stub nao escreve no diretorio confirmatorio")
            return 2
        jobs = [dict(j, chave=j["chave"].replace(SEED_CONFIRMATORIO,
                                                 "c2-3d-stub-v1"),
                     seed="c2-3d-stub-v1") for j in plano["jobs"]]
        feitos, invalidos, novos = rodar(
            jobs, saida, lambda j: executar_job_stub(j),
            limite=a.limite, rotulo="stub")
        _atomico(saida / "resumo_stub.json",
                 {"stub": True, "evidencia_c2": False, "estrutura_plano": estrutura,
                  "prontos": len(feitos), "novos_nesta_rodada": novos,
                  "invalidos": invalidos, "snapshot": snap})
        print(f"stub: {len(feitos)}/180 prontos ({novos} novos)")
        return 0
    if a.limite is not None:
        print("RECUSA: --limite so no stub; confirmatorio e n fixo 180")
        return 2
    feitos, invalidos, novos = rodar(plano["jobs"], saida, executar_job_real)
    if len(feitos) != 180:
        print(f"incompleto: {len(feitos)}/180; analise proibida"); return 1
    sys.path.insert(0, str(B3C / "biblioteca"))
    import kit_folha_id as kit
    analise = kit.analisar_c2(feitos)
    _atomico(saida / "resultados_c2.json",
             {"seed": SEED_CONFIRMATORIO, "estrutura_plano": estrutura,
              "snapshot_inicio": snap, "ordem_coordenador": a.ordem_coordenador,
              "invalidos": invalidos, "resultados": feitos, "analise": analise,
              "nota": "limiar da figura procedural nao transfere sozinho "
                      "para a malha real; Lucas/PC/S25 portao final"})
    print("C2 completo: 180/180, analise gravada")
    return 0

if __name__ == "__main__":
    sys.exit(main())
