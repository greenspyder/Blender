#!/usr/bin/env python3
"""03_gerador_plano: plano confirmatorio (180) + piloto (18), SO geometria.

Nenhum desfecho do comparador aqui: aceitacao e pre-desfecho por construcao.
Retomavel por job (cache atomico chaveado pelo hash da biblioteca): VM morta
no meio nao refaz job pronto. nice 10, 1 processo: nao compete render.
"""
import hashlib, json, os, sys, time
from collections import Counter
from pathlib import Path
os.nice(10)  # baixa prioridade sem inanição total sob contenção
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "biblioteca"))
import kit_folha_id as kit

lib_hash = hashlib.sha256((BASE / "biblioteca/kit_folha_id.py").read_bytes()).hexdigest()
cache_path = BASE / "out/plano_cache.json"
cache = {}
if cache_path.exists():
    try:
        c = json.loads(cache_path.read_text())
        if c.get("biblioteca_sha256") == lib_hash:
            cache = c["jobs"]
    except Exception:
        cache = {}

def atomic(path, obj):
    tmp = path.with_name(f".{path.name}.tmp{os.getpid()}")
    tmp.write_text(json.dumps(obj, indent=1, ensure_ascii=False) + "\n")
    os.replace(tmp, path)

def gerar_plano(seed, n_por_celula):
    jobs, falhas = [], []
    for largura in kit.DESENHO_C2["larguras_exatas"]:
        for categoria in kit.DESENHO_C2["categorias"]:
            for faixa in kit.DESENHO_C2["faixas_d_vis"]:
                for slot in range(n_por_celula):
                    chave = f"{seed}|L{largura}|{categoria}|d{faixa[0]}-{faixa[1]}|s{slot}"
                    if chave in cache:
                        jobs.append(cache[chave]); continue
                    job, _, _ = kit.gerar_job(seed, largura, categoria, faixa, slot)
                    if job is None:
                        falhas.append({"largura": largura, "categoria": categoria,
                                       "faixa_d_vis": faixa, "slot": slot})
                        print("FALHA aceitacao", chave, flush=True)
                    else:
                        cache[chave] = job; jobs.append(job)
                        atomic(cache_path, {"biblioteca_sha256": lib_hash, "jobs": cache})
                        print(chave, "tentativas", job["tentativas_aceitacao"], flush=True)
    return jobs, falhas

t0 = time.time()
conf, falhas_conf = gerar_plano(kit.DESENHO_C2["seed_confirmatorio"], 10)
piloto, falhas_piloto = gerar_plano(kit.DESENHO_C2["seed_piloto"], 1)

def resumo(jobs):
    return {"n": len(jobs),
            "por_estrato": dict(Counter(f"L{j['largura']}|{j['categoria']}" for j in jobs)),
            "por_celula": dict(Counter(
                f"L{j['largura']}|{j['categoria']}|d{6 if j['d_vis']<10 else 10 if j['d_vis']<14 else 14}"
                for j in jobs)),
            "por_forma": dict(Counter(j["forma"] for j in jobs)),
            "por_subfamilia": dict(Counter(j["subfamilia"] for j in jobs)),
            "por_vista": dict(Counter(j["view"] for j in jobs)),
            "por_hospedeiro": dict(Counter(j["hospedeiro_nome"] for j in jobs)),
            "tentativas_aceitacao_total": sum(j["tentativas_aceitacao"] for j in jobs),
            "tentativas_max": max((j["tentativas_aceitacao"] for j in jobs), default=None)}

atomic(BASE / "out/plano_c2.json",
       {"seed": kit.DESENHO_C2["seed_confirmatorio"], "desenho_schema": kit.DESENHO_C2["schema"],
        "biblioteca_sha256": lib_hash, "jobs": conf, "falhas_aceitacao": falhas_conf,
        "resumo": resumo(conf),
        "nota": "plano GEOMETRICO pre-registrado; desfechos so na execucao em janela exclusiva"})
atomic(BASE / "out/plano_piloto.json",
       {"seed": kit.DESENHO_C2["seed_piloto"], "jobs": piloto,
        "falhas_aceitacao": falhas_piloto, "resumo": resumo(piloto),
        "nota": "piloto EXCLUIDO do confirmatorio (namespace de seed separado)"})
print("confirmatorio", len(conf), "falhas", len(falhas_conf),
      "| piloto", len(piloto), "falhas", len(falhas_piloto),
      "| duracao_s", round(time.time() - t0, 1))
if falhas_conf or falhas_piloto:
    raise SystemExit(1)
