#!/usr/bin/env python3
"""Recentrar mask navel na base final: orcamento de tolerancia + snippet uniform.

Avanco v4 sobre v3: a receita v2 tem centro/gate HARDCODED posado
(0,0.415,0.093 / gate y 0.50-0.54). Aqui: (1) quanto deslocamento a mask
tolera antes de virar no-op/flat fora do dent; (2) snippet parametrizado
por uniforms (centro/sigma/gate relativo com teto absoluto anti-H16)
pronto p/ compor DENTRO do shader final (squeeze), nao override;
(3) protocolo de re-medicao do centro com criterio de aceite numerico.
Sem Godot, sem dose: flat0,5 segue seguro-nao-indicado (v3)."""
import hashlib, json, math
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent; S=BASE.parent
def h(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def ss(a,b,x):
    t=max(0.0,min(1.0,(x-a)/(b-a))); return t*t*(3-2*t)
CX,CY,CZ,SX,SY=0.0,0.415,0.093,0.042,0.050
def mask(x,y,z,cx=CX,cy=CY):
    return math.exp(-((x-cx)/SX)**2)*math.exp(-((y-cy)/SY)**2)*ss(0.03,0.07,z)*(1-ss(0.50,0.54,y))
# tolerancia: mask no dent verdadeiro se centro NAO recentrado
tol={}
for alvo in (0.9,0.8,0.5,0.37):
    tol[f"mask>={alvo}"]={"dx_max_mm":round(1000*SX*math.sqrt(-math.log(alvo)),1),
                          "dy_max_mm":round(1000*SY*math.sqrt(-math.log(alvo)),1),
                          "nota":"elipse (dx/42)^2+(dy/50)^2 <= "+str(round(-math.log(alvo),3))}
desloc={f"dx{dx}mm_dy{dy}mm":round(mask(dx/1000,CY+dy/1000,CZ),4)
        for dx,dy in [(0,0),(10,0),(0,10),(10,10),(20,0),(0,20),(20,20),(42,0),(0,50)]}
# gate relativo com teto: gate=(cy+0.085, cy+0.125) capado em (0.50,0.54) absolutos
def gate(cy): return (round(min(cy+0.085,0.50),4), round(min(cy+0.125,0.54),4))
gates={f"cy{cy}":gate(cy) for cy in (0.375,0.395,0.415,0.435,0.455)}
# peito H16 disp0 mesmo recentrado p/ cima ate cy=0.455: gate topo cap 0.54 < apice 0.648
apice=mask(0.0943,0.6478,0.276,cy=0.455)
out={"receita_v2_hardcoded":"centro (0,0.415,0.093) sigma x42/y50mm gate z30-70mm y0.50-0.54, navel_v2.gdshader",
"hashes":{"navel_v2.gdshader":h(S/"circulo-preto-barriga-titjob-v2-2026-12-14/proj/navel_v2.gdshader"),
"auditoria_v3":h(S/"circulo-preto-barriga-titjob-v3-2026-12-14/out/auditoria_flat05.json"),
"contrato_v3":h(S/"circulo-preto-barriga-titjob-v3-2026-12-14/out/contrato_remedicao_final.md")},
"tolerancia_sem_recentralizar":tol,"mask_no_dent_por_deslocamento":desloc,
"gate_relativo_com_teto_absoluto":gates,"mask_apice_H16_cy0.455":apice,
"criterio_aceite_recentralizacao":[
 "Centro posado re-medido na base final (skinning da pose titjob final, morphs finais) com erro <=10mm em x e y => mask no dent >=0.908 (dx10+dy10 medido analitico; eixo unico 10mm: >=0.945).",
 "Se |centro_novo-centro_v2| <=10mm nos dois eixos: manter centro v2, sem tocar shader.",
 "Se deslocou >10mm: setar uniforms navel_center/gate pelo snippet (gate relativo capado 0.50/0.54); NUNCA editar constantes no shader final sem registrar hash+centro medido.",
 "Teto absoluto do gate garante peito/H16 disp 0 analitico mesmo com cy ate 0.455 (mask apice=0); cy>0.455 = pose mudou demais, re-auditar squeeze junto, nao so navel.",
 "Dose continua nao presumida: recentrar so prepara; aplicar fill10+flat0,5 apenas se circulo reaparecer medido (antes 0px na v2, max_local 0.0185 gate 0.30)."],
"protocolo_re_medicao_centro":[
 "1. GLB final unico por sha256 (trio fechado); copia local, reimport .scn mtime>GLB.",
 "2. Offline (sem Godot): skinning CPU da pose titjob final nos vertices body_011* da barriga; dent = minimo local de z/normal na faixa y 0.35-0.48, |x|<0.05 (ancora de superficie: triangulo+baricentricas registrados, nao so xyz).",
 "3. Conferir centro contra projecao frontal sem roupa (hide dress_001*+panties_001*, nunca body_010* normativo; DIAG rotulado).",
 "4. Setar uniforms; variantes antes/antes_material/fill10/fill10+flat0,5; frontal/zoom/perfil, V30 mesma pose ou sem equivalente declarado; max_local gate 0.30, peito disp~0; OLHAR folha."],
"veredito":"Recentrar e barato e elimina o risco principal da v3 (no-op silencioso 42/50mm->mask0,37): tolerancia util sem recentrar e so ~20mm (mask0,8); com uniforms+gate capado, centro re-medido a <=10mm mantem mask>=0,908 e H16 disp0. Nenhuma dose decidida."}
(BASE/"out/recentrar_mask.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
snippet="""// navel mask parametrizada (v4, offline) — compor DENTRO do shader final
// (squeeze), nunca override paralelo de material body_011* (custo v2:
// antes_material max_local 0.062 > dose 0.019). Dose NAO presumida:
// navel_fill/navel_flat = 0 ate circulo reaparecer medido nas condicoes
// finais (v2: antes 0px escuros; fill10+flat0,5 max_local 0.0185/0.30).
uniform vec3 navel_center = vec3(0.0, 0.415, 0.093); // re-medir posado base final
uniform vec2 navel_sigma = vec2(0.042, 0.050);
uniform float navel_fill = 0.0;  // m (+z); seguro testado: 0.010
uniform float navel_flat = 0.0;  // seguro testado: 0.5 (0.7 sem ganho)
float navel_mask(vec3 wp) {
\t// gate superior relativo ao centro, com teto absoluto 0.50/0.54:
\t// recentrar p/ cima nunca alcanca o peito H16 (apice y~0.65, disp 0)
\tfloat g0 = min(navel_center.y + 0.085, 0.50);
\tfloat g1 = min(navel_center.y + 0.125, 0.54);
\treturn exp(-pow((wp.x - navel_center.x) / navel_sigma.x, 2.0))
\t\t* exp(-pow((wp.y - navel_center.y) / navel_sigma.y, 2.0))
\t\t* smoothstep(0.03, 0.07, wp.z) * (1.0 - smoothstep(g0, g1, wp.y));
}
// uso no vertex() do shader final (wp = mundo, apos squeeze):
//   float nm = navel_mask(wp);
//   nw = normalize(mix(nw, normalize(vec3(0.0,-0.08,1.0)),
//                      clamp(navel_flat * nm, 0.0, 0.92)));
//   wp.z += navel_fill * nm;
"""
(BASE/"out/navel_mask_uniforms.gdshaderinc").write_text(snippet)
contrato="""# Contrato v4 — circulo preto barriga titjob: recentrar mask base final (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2.
Guarda sem polling: so re-medir/renderizar com trio unificado/barriga/squeeze
fechado por hash + fila Godot livre + GLB final unico (out/guarda.json).

## O que a v4 acrescenta a v3
- Orcamento de tolerancia: sem recentrar, mask no dent cai a 0,8 com ~20mm
  (x) / ~24mm (y), a 0,5 com 35/42mm, a 0,37 com 42/50mm (out/recentrar_mask.json).
- Snippet `out/navel_mask_uniforms.gdshaderinc`: centro/sigma por uniform,
  gate superior relativo ao centro com teto absoluto 0,50/0,54 (H16 disp 0
  mesmo recentrado), p/ compor dentro do shader final — nao override.
- Criterio de aceite: centro re-medido com erro <=10mm/eixo (mask>=0,908);
  deslocamento <=10mm mantem centro v2; cy>0,455 re-audita squeeze junto.

## Gatilho e re-medicao (inalterados da v3, contrato 8a36d00e)
Trio fechado por hash + fila livre + GLB unico; reimport/mtime; hide
`dress_001*`+`panties_001*` nunca `body_010*` normativo (DIAG rotulado);
centro posado re-medido por skinning CPU + ancora triangulo/baricentricas;
variantes antes/antes_material/fill10/fill10+flat0,5; frontal/zoom/perfil
com V30 mesma pose ou sem equivalente; max_local gate 0,30; peito disp ~0;
OLHAR a folha (etapa manual).

## Decisao (Lucas, nao presumida)
Antes 0px e barriga lisa => nenhuma dose. Circulo reaparece medido =>
fill10+flat0,5 recentrado, composto no shader final. flat0,7 sem ganho;
patch barriga = decisao das donas.
"""
(BASE/"out/contrato_v4.md").write_text(contrato)
print(out["veredito"])
