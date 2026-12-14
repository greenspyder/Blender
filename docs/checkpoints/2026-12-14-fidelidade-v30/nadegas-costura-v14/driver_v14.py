#!/usr/bin/env python3
"""Driver de pose do corretivo v13/v14 (prototipo, NAO integrado).

Fato medido v13: rest invertido fica longe do rest v12 (deslocamento
mediano 104mm, p95 281mm) - corretivo especifico da pose ass. Fora dela
a forma nao esta provada. Menu V2 troca de pose com fade+recarregar, logo
o driver correto nesta arquitetura e GATING POR POSE (spec por pose),
nao blend continuo entre poses:
  - pose ass  -> spec_ass_d{D} (v14), blend = engajamento (0 fechado/base,
                 1 aberto) modulado pela profundidade, D = diametro peca
                 interpolado entre d40/d55/d70 (sweep, dose nao presumida)
  - pose ride -> spec_ride_d{D} (v11C intacta)
  - outra pose -> SEM corretivo (malha original); nunca aplicar spec ass
Blend continuo por angulo de osso exigiria dumps raw por pose e prova
visual em pose intermediaria - fica como trabalho futuro registrado,
nao presumido. Abaixo a funcao de gating testavel."""
import json

SPECS = {"ass": "spec_ass_d{D}.json (v14)", "ride": "spec_ride_d{D}.json (v11C)"}

def smooth(a, b, x):
    t = min(1.0, max(0.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)

def driver(pose_id, diametro_mm, engajamento_01):
    """Retorna (spec, blend) ou (None, 0) fora das poses provadas."""
    if pose_id not in SPECS:
        return None, 0.0
    # D interpolado no sweep provado; fora de 40..70 satura (nao extrapola)
    d = min(70.0, max(40.0, float(diametro_mm)))
    blend = smooth(0.05, 0.85, float(engajamento_01))
    return SPECS[pose_id].format(D=int(round(d))), round(blend, 4)

if __name__ == "__main__":
    casos = [("ass", 55, 1.0), ("ass", 55, 0.0), ("ass", 40, 0.5),
             ("ride", 55, 1.0), ("titjob", 55, 1.0), ("amazon", 70, 1.0),
             ("ass", 90, 1.0)]
    out = {f"{p}_d{d}_e{e}": driver(p, d, e) for p, d, e in casos}
    print(json.dumps(out, indent=1, ensure_ascii=False))
    assert driver("titjob", 55, 1.0) == (None, 0.0)
    assert driver("ass", 55, 1.0)[1] == 1.0 and driver("ass", 55, 0.0)[1] == 0.0
    print("driver ok: gating por pose, sem extrapolacao de D, blend por engajamento")
