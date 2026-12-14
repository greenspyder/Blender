#!/usr/bin/env python3
"""Auditoria analitica receita fill10+flat0,5 (v2) x campo squeeze v33, sem Godot."""
import hashlib, json, math
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent; S=BASE.parent
def h(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def ss(a,b,x):
    t=max(0.0,min(1.0,(x-a)/(b-a))); return t*t*(3-2*t)
def mask(x,y,z):  # navel_v2.gdshader verbatim
    return math.exp(-(x/0.042)**2)*math.exp(-((y-0.415)/0.050)**2)*ss(0.03,0.07,z)*(1-ss(0.50,0.54,y))
pts={"centro_barriga(0,0.415,0.093)":(0,0.415,0.093),"y0.50":(0,0.50,0.093),"y0.54":(0,0.54,0.093),
"apice_H16_L(0.0943,0.6478,0.276)":(0.0943,0.6478,0.276),"apice_H16_R":(-0.0890,0.6553,0.278),
"peito_y0.57":(0,0.57,0.20),"pelve_y0.30":(0,0.30,0.09),"x42mm":(0.042,0.415,0.093)}
grid={k:{"mask":round(mask(*v),6),"fill_disp_mm":round(10*mask(*v),3),
         "flat_blend":round(min(0.5*mask(*v),0.92),6)} for k,v in pts.items()}
# gates squeeze v33 avaliados na barriga (y0.415,z0.093) e na faixa de sobreposicao
def squeeze_gates(y,z):
    return {"indent_mask_y":round(ss(0.6478-0.220,0.6478-0.100,y)*(1-ss(0.6478+0.020,0.6478+0.120,y)),4),
      "indent_gate_z":round(ss(0.040,0.160,z),4),"extra_gate_y":round(ss(0.500,0.600,y),4),
      "strip_ao_gate_y":round(ss(0.558,0.638,y)*(1-ss(0.818,0.898,y)),4)}
met=json.loads((S/"circulo-preto-barriga-titjob-v2-2026-12-14/out/metricas.json").read_text())
v=met["variantes"]["fill10_flat05"]
out={"receita_auditada":"fill10+flat0,5: navel_fill=0.010m, navel_flat=0.5, so superficies body_011* (render_v2.gd), centro posado (0,0.415,0.093) sigma x42/y50mm gate z30-70mm y<0.50-0.54, flat blend normal->(0,-0.08,1) clamp 0.92",
"hashes":{"navel_v2.gdshader":h(S/"circulo-preto-barriga-titjob-v2-2026-12-14/proj/navel_v2.gdshader"),
"squeeze_v33.gdshader":h(S/"titjob-squeeze-v33-2026-12-14/squeeze_v33.gdshader"),
"metricas_v2":h(S/"circulo-preto-barriga-titjob-v2-2026-12-14/out/metricas.json")},
"mask_analitica":grid,
"squeeze_gates":{"barriga_y0.415_z0.093":squeeze_gates(0.415,0.093),
                 "sobreposicao_y0.50_z0.093":squeeze_gates(0.50,0.093),
                 "sobreposicao_y0.54_z0.16":squeeze_gates(0.54,0.16)},
"medido_v2_fill10_flat05":{"px_escuros_zoom_barriga":v["barriga"]["px_escuros"],
"max_local_barriga":v["max_local_barriga_vs_antes"],"max_local_frontal":v["max_local_frontal_vs_antes"],
"max_local_metade_superior":v["max_local_frontal_metade_superior_vs_antes"],
"max_local_perfil":v["max_local_perfil_vs_antes"],"gate_max_local":0.30,
"antes_px_escuros_zoom":met["antes"]["barriga"]["px_escuros"]},
"achados":[
"Peito/H16: mask nos apices = 0 (gate y fecha em 0.54, apice y~0.65) => disp/blend 0 analitico, confere metade superior max_local 0.0002 medido v2. Receita nao itera H16.",
"Squeeze na barriga: extra_gate_y=0 e strip_ao=0 em y0.415; indent_mask_y~0 em y0.415 (gate inferior apice-0.22=0.428) => campo squeeze nao alcanca o centro do umbigo; sobreposicao real so na faixa y0.50-0.54, onde mask navel <=0.055 (flat blend <=0.028, fill <=0.55mm) e indent ainda parcial: interacao desprezivel, mas composicao de shaders (um material so) continua por fazer/provar na base final.",
"Risco principal nao e a dose: e o centro/gate em coordenadas posadas fixas (0,0.415,0.093). Se pose final/squeeze/barriga v9 moverem a superficie, mask cai gaussianamente (x42mm => mask 0.37; y+50mm => 0.37) e a receita vira no-op silencioso ou achata fora do dent. Re-medir centro posado na base final e pre-requisito, nao opcional.",
"fill10 sozinho ja era max_local 0.007 e flat0,5 sobe p/ 0.019 sem mudar px escuros (0->0): na base v11 a receita nao tem defeito p/ corrigir; flat0,5 so se justifica como seguro se o circulo REAPARECER medido nas condicoes finais. Dose nao presumida.",
"Shader troca o material inteiro de body_011* (albedo/tex/roughness copiados, sem specular/normal map/rim do material original): antes_material vs antes max_local 0.062 na v2 mostra custo de material > custo da dose; na base final, compor dentro do shader final (squeeze) em vez de override paralelo, e medir antes_material de novo."],
"veredito":"Receita flat0,5 SEGURA como seguro (gate, peito disp0, max_local 0.019<<0.30) e NAO indicada como dose na base atual (antes 0px). Aplicar so apos re-medicao final mostrar circulo; senao nenhuma dose."}
(BASE/"out/auditoria_flat05.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
contrato=f"""# Contrato de re-medicao final — circulo preto barriga titjob (v3, offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2.

## Gatilho (todos, por hash — ver out/guarda.json)
1. corpo-unificado (versao final), barriga-umbigo (final) e titjob-squeeze
   (final) com trio fechado: RELATORIO + folha em sheets/ + MANIFESTO + DONE,
   hashes conferidos na origem. Versao nova viva de qualquer uma invalida.
2. Fila Godot livre / sem competir prioridades perna/bracos/maos/rosto
   (conferir /proc antes de cada Godot; um Godot por projeto).
3. GLB final unico identificado por sha256 (nada de empilhar GLBs paralelos).

## Re-medicao (antes de qualquer dose)
- Copia local do GLB final por hash; reimport com .scn mtime posterior ao GLB.
- Hide normativo somente `dress_001*` + `panties_001*` (contar padroes com *,
  nomes reais no probe); nunca `body_010*` normativo — so variante DIAG rotulada.
- Condicoes finais reais: pose titjob final, morphs finais (helper_domo H16=1),
  shader squeeze final na dose decidida pelas donas, luzes finais, peca final.
- Re-medir offline o centro posado do umbigo/dent (skinning) e recentrar a mask
  se deslocou; nao reutilizar (0,0.415,0.093) sem conferir.
- Variantes minimas: antes (dose 0), antes_material (sem override),
  fill10, fill10+flat0,5. flat0,7 so se flat0,5 deixar circulo medido.
- Vistas: frontal, zoom barriga, perfil; folha com V30 f_080/f_083 lado a lado
  mesma pose (parcial forte; zoom/perfil sem equivalente direto, declarar).
- Metricas: px escuros no zoom (box umbigo), lum_min, max_local vs antes
  (barriga/frontal/metade superior/perfil, gate 0,30), peito disp ~0.
- OLHAR a folha antes de afirmar; etapa manual de julgamento no checkpoint.

## Decisao (Lucas, nao presumida)
- Antes com 0px escuros e barriga lisa na folha => nenhuma dose (recomendado v2).
- Circulo reaparece medido => fill10+flat0,5 (auditoria: out/auditoria_flat05.json),
  composto dentro do shader final, nao override paralelo de material.
- flat0,7 sem ganho sobre flat0,5 na v2; patch barriga v9 = decisao das donas.
"""
(BASE/"out/contrato_remedicao_final.md").write_text(contrato)
print(out["veredito"])
