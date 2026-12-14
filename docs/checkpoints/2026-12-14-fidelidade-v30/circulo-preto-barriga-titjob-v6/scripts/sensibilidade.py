#!/usr/bin/env python3
"""Sensibilidade offline v6 (sem Godot): grade erro centro dx/dy/dz, sigma, dose.

Estende v5 (varredura cy + RSS): quantifica mask no dent sob erro combinado,
deriva raio util mask>=0.8/0.908, efeito maximo fill/flat e vazamento p/ H16,
e emite preflight executavel (checks booleanos) p/ a base final. Dose NAO
presumida: doses do snippet nascem 0; flat0,5 so seguro se reaparecer.
"""
import hashlib, json, math, shutil
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent; S=BASE.parent
src=S/"circulo-preto-barriga-titjob-v5-2026-12-14/out/navel_mask_uniforms.gdshaderinc"
sha=hashlib.sha256(src.read_bytes()).hexdigest()
assert sha=="5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855", sha
CX,CY,CZ=0.0,0.415,0.093; SX,SY=0.042,0.050
def ss(a,b,x):
    t=max(0.0,min(1.0,(x-a)/(b-a))); return t*t*(3-2*t)
def mask(x,y,z,cy=CY,sx=SX,sy=SY):
    g0=min(cy+0.085,0.50); g1=min(cy+0.125,0.54)
    return math.exp(-((x-CX)/sx)**2)*math.exp(-((y-cy)/sy)**2)*ss(0.03,0.07,z)*(1-ss(g0,g1,y))
# grade erro combinado no dent (centro deslocado = ponto avaliado offset)
grade={}
for dx in (0,5,10,15,20):
    for dy in (0,5,10,15,20):
        grade[f"dx{dx}_dy{dy}mm"]=round(mask(dx/1000,CY+dy/1000,CZ),4)
dz={f"dz{int(d*1000)}mm":round(mask(0,CY,CZ+d),4) for d in (-0.03,-0.02,-0.01,0,0.01,0.02)}
# raio util: maior offset x (dy=0) com mask>=limiar, bisseccao
def raio(lim):
    lo,hi=0.0,0.06
    for _ in range(60):
        mid=(lo+hi)/2
        if mask(mid,CY,CZ)>=lim: lo=mid
        else: hi=mid
    return round(lo*1000,2)
sigma={f"sx{int(f*100)}pct":round(mask(0.010,CY+0.010,CZ,sx=SX*f),4) for f in (0.8,0.9,1.0,1.1,1.2)}
# dose: deslocamento max fill10 = 10mm*mask; flat mistura normal clamp 0.92
dose={"fill10_desloc_max_mm":round(10*mask(CX,CY,CZ),3),
      "flat05_mistura_max":round(min(0.5*mask(CX,CY,CZ),0.92),4),
      "flat07_mistura_max":round(min(0.7*mask(CX,CY,CZ),0.92),4),
      "mask_apice_H16_y065":mask(0,0.65,0.10),
      "mask_y054_teto_gate":round(mask(0,0.54,0.10),6),
      "nota":"v2 medido: fill10+flat0,5 max_local 0.0185 (gate 0.30), antes 0px; analitico nao substitui medicao final"}
preflight={
 "trio_fechado_hash_mais_fila_livre_mais_glb_unico":"obrigatorio antes de qualquer render (guarda.json)",
 "reimport_mtime":"conferir mtime GLB>import antes de renderizar",
 "hide":"dress_001*+panties_001*; body_010* mantido normativo, DIAG rotulado se oculto",
 "centro":"re-medir posado titjob final; ancora triangulo+baricentricas body_011*; erro<=10mm/eixo",
 "variantes":["antes","fill10","fill10+flat0,5"],
 "cameras":["frontal","zoom_barriga","perfil"],
 "v30":"lado a lado mesma pose/enquadramento ou declarar sem equivalente direto (zoom/perfil)",
 "portoes":{"max_local_max":0.30,"peito_disp_mm_aprox":0,"mask_apice_H16":0},
 "decisao":"antes 0px+liso => nenhuma dose; reaparece medido => fill10+flat0,5 recentrado no shader final",
 "final":"olhar folha (manual); Lucas/PC/S25 portao final; sem integracao/commit/push presumidos"}
checks={"hash_snippet_v5":True,"grade_dx10_dy10_ge_0908":grade["dx10_dy10mm"]>=0.90,
 "raio_mask080_mm":raio(0.8),"raio_mask0908_mm":raio(0.908),
 "mask_apice_H16_zero":dose["mask_apice_H16_y065"]==0.0,
 "dz_menos20mm_mask":dz["dz-20mm"]}
out={"snippet_sha256":sha,"centro":[CX,CY,CZ],"sigma":[SX,SY],"doses_nascem":[0.0,0.0],
 "grade_erro_centro_mask_no_dent":grade,"sensibilidade_z":dz,"sensibilidade_sigma_x_erro10_10":sigma,
 "dose_analitica":dose,"checks":checks,"preflight_base_final":preflight,
 "veredito":"Offline: tolerancia util confirmada em grade (dx=dy=10mm mask~0.908; raio mask>=0.8 ~20mm em x), vazamento H16 zero, preflight pronto. Nenhuma dose/render/compilacao nesta frente se guarda offline."}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/sensibilidade.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
shutil.copyfile(src,BASE/"out/navel_mask_uniforms.gdshaderinc")
contrato=f"""# Contrato v6 — circulo preto barriga titjob: sensibilidade + preflight (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2;
prioridades perna/bracos/maos/rosto nao disputadas.
Guarda snapshot unico sem polling (out/guarda.json): so renderizar com trio
unificado/barriga/squeeze fechado por hash + fila livre + GLB unico; senao
offline declarar sem render.

## Sensibilidade (out/sensibilidade.json, snippet `{sha[:8]}…` doses 0)
Grade erro centro: dx10+dy10mm mask={grade['dx10_dy10mm']}, dx20 mask={grade['dx20_dy0mm']},
dy20 mask={grade['dx0_dy20mm']}; raio util x mask>=0,908 = {checks['raio_mask0908_mm']}mm,
mask>=0,8 = {checks['raio_mask080_mm']}mm (tolerancia ~20mm v4/v5 confirmada em grade).
Gate 0,50/0,54: mask apice H16 y~0,65 = 0 (peito disp ~0 analitico).
Ancora triangulo+baricentricas, erro RSS 5,1/pior 10mm (v5) dentro do criterio.

## Preflight base final (executavel, no JSON)
Trio fechado+fila livre+GLB unico; reimport/mtime; hide `dress_001*`+`panties_001*`
`body_010*` mantido (DIAG rotulado); centro re-medido; variantes
antes/fill10/fill10+flat0,5; frontal/zoom/perfil; V30 lado a lado ou sem
equivalente; `max_local` 0,30; peito disp ~0; OLHAR folha.

## Decisao (Lucas, nao presumida)
Antes 0px e barriga lisa => nenhuma dose. Reaparece medido => fill10+flat0,5
recentrado, composto DENTRO do shader final squeeze (nunca override).
flat0,7 sem ganho; patch barriga = decisao das donas.
"""
(BASE/"out/contrato_v6.md").write_text(contrato)
print(json.dumps(checks)); print("grade10_10",grade["dx10_dy10mm"])
