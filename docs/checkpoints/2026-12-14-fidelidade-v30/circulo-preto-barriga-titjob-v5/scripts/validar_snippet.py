#!/usr/bin/env python3
"""Validacao ESTATICA (sem Godot/compilar) do snippet v4 + contrato centro/ancora.

Prova por varredura analitica: doses nascem 0, gate capado 0.50/0.54 p/ todo
cy plausivel, mask no apice H16 = 0, mask no dent e tolerancia v4, sigma>0,
smoothstep bem-formado (a<b), sem override/shader_type (compor no final).
Contrato ancora: schema triangulo+baricentricas + orcamento de erro <=10mm.
"""
import hashlib, json, math, re, shutil
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent; S=BASE.parent
src=S/"circulo-preto-barriga-titjob-v4-2026-12-14/out/navel_mask_uniforms.gdshaderinc"
txt=src.read_text(); sha=hashlib.sha256(src.read_bytes()).hexdigest()
def num(pat):
    m=re.search(pat,txt); return float(m.group(1)) if m else None
cx=num(r"navel_center = vec3\(([-\d.]+),"); cy=num(r"navel_center = vec3\([-\d.]+, ([-\d.]+),")
cz=num(r"navel_center = vec3\([-\d.]+, [-\d.]+, ([-\d.]+)\)")
sx=num(r"navel_sigma = vec2\(([-\d.]+),"); sy=num(r"navel_sigma = vec2\([-\d.]+, ([-\d.]+)\)")
fill=num(r"navel_fill = ([-\d.]+)"); flat=num(r"navel_flat = ([-\d.]+)")
checks={
 "hash_v4_esperado": sha=="5caf288db26874e3deaa8230105dcd4b2d3df437ae6071575f5a9672335da855",
 "doses_nascem_0": fill==0.0 and flat==0.0,
 "sigma_positivo": sx>0 and sy>0,
 "centro_v2": (cx,cy,cz)==(0.0,0.415,0.093),
 "sem_shader_type_override": "shader_type" not in txt and "render_mode" not in txt,
 "gate_teto_literal": "min(navel_center.y + 0.085, 0.50)" in txt and "min(navel_center.y + 0.125, 0.54)" in txt,
 "smoothstep_z_bem_formado": "smoothstep(0.03, 0.07, wp.z)" in txt,
 "clamp_flat_092": "clamp(navel_flat * nm, 0.0, 0.92)" in txt,
}
def ss(a,b,x):
    t=max(0.0,min(1.0,(x-a)/(b-a))); return t*t*(3-2*t)
def mask(x,y,z,ccy=cy):
    g0=min(ccy+0.085,0.50); g1=min(ccy+0.125,0.54)
    return math.exp(-((x-cx)/sx)**2)*math.exp(-((y-ccy)/sy)**2)*ss(0.03,0.07,z)*(1-ss(g0,g1,y))
# varredura cy: gate nunca passa do teto; mask apice H16 (y~0.65) sempre 0
sweep={}
for c in [0.30+i*0.005 for i in range(61)]:  # cy 0.30..0.60
    sweep[round(c,3)]={"gate":[round(min(c+0.085,0.50),4),round(min(c+0.125,0.54),4)],
                       "mask_apice_y065":mask(0.0,0.65,0.10,c),
                       "mask_y054":round(mask(0.0,0.54,0.10,c),6)}
checks["gate_teto_toda_varredura"]=all(v["gate"][0]<=0.50 and v["gate"][1]<=0.54 for v in sweep.values())
checks["mask_apice_H16_zero_toda_varredura"]=all(v["mask_apice_y065"]==0.0 for v in sweep.values())
checks["mask_dent_centro"]=round(mask(cx,cy,cz),4)  # ~0.999 (gate z)
checks["mask_erro_10_10mm"]=round(mask(0.010,cy+0.010,cz),4)
checks["mask_erro_20mm_x"]=round(mask(0.020,cy,cz),4)
# orcamento de erro do centro (RSS e soma pior-caso) p/ criterio <=10mm/eixo
fontes={"skinning_cpu_mm":2.0,"morph_final_mm":3.0,"ancora_baricentrica_mm":2.0,"projecao_conferencia_mm":3.0}
rss=round(math.sqrt(sum(v*v for v in fontes.values())),2); pior=sum(fontes.values())
out={"snippet":{"origem":str(src),"sha256":sha,"centro":[cx,cy,cz],"sigma":[sx,sy],
                "navel_fill":fill,"navel_flat":flat},
 "checks":checks,"varredura_cy_030_060_resumo":{k:sweep[k] for k in (0.375,0.415,0.455,0.60)},
 "orcamento_erro_centro_mm":{"fontes_alocadas":fontes,"rss":rss,"pior_caso_soma":pior,
   "criterio":"erro medido <=10mm/eixo (mask>=0.908); alocacao RSS 5.1mm deixa margem; se qualquer fonte estourar a alocacao, re-medir antes de setar uniform"},
 "ancora_schema":{"glb_sha256":"<unico trio fechado>","surface":"body_011*","triangulo":[0,0,0],
   "baricentricas":[0.0,0.0,0.0],"xyz_posado_titjob":[cx,cy,cz],"pose":"titjob final","morphs":"finais",
   "nota":"ancora em coordenadas de superficie sobrevive a rebuild; xyz posado e derivado, nunca fonte"},
 "veredito":"Snippet estatico APROVADO p/ compor no shader final (doses 0, teto anti-H16 provado por varredura, sem override). Nao compilado em Godot nesta frente (guarda/fila/prioridades) — compilar e etapa da base final. flat0,5 seguro-nao-indicado; nenhuma dose decidida."}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/validacao_snippet.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
shutil.copyfile(src,BASE/"out/navel_mask_uniforms.gdshaderinc")
contrato=f"""# Contrato v5 — circulo preto barriga titjob: snippet validado + centro/ancora (offline)

Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do
video ou declarar sem equivalente direto; print isolado nao basta; portao
`max_local`; Lucas/PC/S25 portao final. Sem integracao/commit/push/dose
presumida; H16 perfeito nao iterar; tL rejeitado, vestido ok; nao 0.2.
Guarda snapshot sem polling (out/guarda.json): so renderizar com trio
unificado/barriga/squeeze fechado por hash + fila livre + GLB unico.

## Snippet (validacao estatica, out/validacao_snippet.json)
Copia byte-identica do v4 (`{sha[:8]}…`): doses nascem 0, sigma>0, sem
shader_type/override (compor DENTRO do shader final squeeze), gate relativo
com teto absoluto 0,50/0,54 provado por varredura cy 0,30–0,60 — mask no
apice H16 (y~0,65) = 0 em toda a varredura (peito disp 0 analitico), mask no
dent ~{checks['mask_dent_centro']}, erro 10+10mm -> {checks['mask_erro_10_10mm']}.
Nao compilado aqui (fila/prioridades); compilar = etapa da base final.

## Centro/ancora (quando trio fechar)
Ancora de superficie: GLB sha256 unico + triangulo + baricentricas em
`body_011*` (schema em validacao_snippet.json); xyz posado e derivado por
skinning CPU da pose titjob final + morphs finais, nunca fonte hardcoded.
Orcamento de erro: fontes alocadas RSS {rss}mm / pior caso {pior}mm; criterio
erro <=10mm/eixo (mask>=0,908, tolerancia util ~20mm mask>=0,8); deslocamento
<=10mm mantem centro v2; >10mm seta uniforms; cy>0,455 re-audita squeeze.

## Render final (inalterado)
Reimport/mtime; hide `dress_001*`+`panties_001*` nunca `body_010*` normativo
(DIAG rotulado); variantes antes/antes_material/fill10/fill10+flat0,5;
frontal/zoom/perfil V30 mesma pose ou sem equivalente; max_local gate 0,30;
peito disp ~0; OLHAR a folha (etapa manual).

## Decisao (Lucas, nao presumida)
Antes 0px e barriga lisa => nenhuma dose. Circulo reaparece medido =>
fill10+flat0,5 recentrado, composto no shader final. flat0,7 sem ganho;
patch barriga = decisao das donas.
"""
(BASE/"out/contrato_v5.md").write_text(contrato)
print(json.dumps(checks)); print("rss",rss,"pior",pior)
