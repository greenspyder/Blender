#!/usr/bin/env python3
"""02_contrato v11: coordenacao offline unificado/pelve/circulo + validador fail-closed.
Base nao fechada => sem re-medicao/render/empilhar. Dose/D2 nao presumidas."""
import hashlib, json, math, re
from pathlib import Path
import json
BASE=Path(__file__).resolve().parent.parent; SCR=BASE.parent
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def snapshot(nome):
 d=SCR/nome; ck=d/"checkpoint.json"; info={"dir":nome,
  "done":(d/"DONE").is_file(),"relatorio":bool(list(d.glob("RELATORIO*.md"))),
  "sheets_png":(len(list((d/"sheets").glob("*.png"))) if (d/"sheets").is_dir() else 0)+(len(list((d/"out").glob("folha*.png"))) if (d/"out").is_dir() else 0)}
 if ck.is_file():
  j=json.loads(ck.read_text()); info.update(checkpoint_sha256=sha(ck),
   current_step=j.get("current_step"),status=j.get("status"),
   completed=sorted((j.get("completed") or {}).keys()))
 for f in ("receita.json","BRIEF.json"):
  if (d/f).is_file(): info[f+"_sha256"]=sha(d/f)
 info["fechada"]=bool(info["done"] and info["relatorio"] and info["sheets_png"]>0)
 return info

# --- validador de re-medicao futura (schema exato, fail-closed) ---
CHAVES={"base_fechada","glb_sha256","dose","dose_decidida_lucas","d2_decidida_lucas",
 "perfil_normativo_com_casaco","material","hide","nos_reais_glb","circulo_conferido_antes",
 "arco_z_centro_mm","minimo_local_mm","deficit_corda_mm","pinca_mm","disp_domo_mm",
 "disp_y_menor_099_mm","gap_max_mm","gap_n_positivo","max_local","max_local_materiais",
 "px_umbigo_base","px_umbigo_titjob","flips","folha_path"}
def avaliar(m):
 """Retorna (veredito, motivos). Nunca aprova dose sem Lucas nem base aberta."""
 if not isinstance(m,dict) or set(m)!=CHAVES: return "BLOQUEADO_SCHEMA",["chaves exatas"]
 mot=[]
 if m["base_fechada"] is not True: mot.append("base nao fechada (DONE+RELATORIO+folha)")
 if not re.fullmatch(r"[0-9a-f]{64}",str(m["glb_sha256"])): mot.append("glb sha256")
 if m["dose"] not in ("zD","zM","zE"): mot.append("dose fora do trio")
 if m["material"]!="OPAQUE": mot.append("material nao OPAQUE (BLEND/MASK so controle)")
 reais=m["nos_reais_glb"]; hide=m["hide"]
 if not isinstance(reais,list) or not reais or len(set(reais))!=len(reais): mot.append("nos reais")
 elif not isinstance(hide,list) or sorted(hide)!=sorted(n for n in reais if n.startswith(("dress_001","panties_001"))):
  mot.append("hide != conjunto exato dress_001*/panties_001* reais")
 if isinstance(hide,list) and any(str(n).startswith("body_010") for n in hide): mot.append("body_010 no hide normativo")
 if m["circulo_conferido_antes"] is not True: mot.append("circulo nao conferido antes")
 if not re.fullmatch(r"barriga-umbigo-v(1[1-9]|[2-9][0-9])-2026-12-14/sheets/[A-Za-z0-9._-]+\.png",str(m["folha_path"])):
  mot.append("folha fora de barriga-umbigo-v>=11/sheets/")
 num=["minimo_local_mm","deficit_corda_mm","pinca_mm","disp_domo_mm","disp_y_menor_099_mm",
      "gap_max_mm","max_local","max_local_materiais"]
 if any(not isinstance(m[k],(int,float)) or isinstance(m[k],bool) or not math.isfinite(m[k]) for k in num):
  mot.append("numerico nao finito")
 else:
  if m["disp_domo_mm"]!=0.0: mot.append("disp domo H16 != 0,0mm")
  if m["disp_y_menor_099_mm"]!=0.0: mot.append("disp pelve y<0,99 != 0,0mm")
  if m["gap_max_mm"]>0 or m["gap_n_positivo"]!=0: mot.append("gap patch positivo")
  if not (0<=m["max_local"]<=0.30): mot.append("max_local fora do portao 0,30")
  if not (0<=m["max_local_materiais"]<=0.30): mot.append("max_local materiais fora do portao")
 arco=m["arco_z_centro_mm"]
 if not isinstance(arco,dict) or set(arco)!={"y1.10","y1.14","y1.18","y1.22","y1.24"} or \
    any(not isinstance(v,(int,float)) or not math.isfinite(v) for v in arco.values()):
  mot.append("arco z_centro y1.10-1.24 incompleto")
 for k in ("px_umbigo_base","px_umbigo_titjob"):
  if not isinstance(m[k],int) or isinstance(m[k],bool) or m[k]<0: mot.append(k)
 if m["flips"]!=0: mot.append("flips != 0")
 if m["d2_decidida_lucas"] is not True and m["perfil_normativo_com_casaco"] is not True:
  mot.append("D2 aberta: perfil normativo tem de declarar casaco (DIAG separado)")
 if mot: return "BLOQUEADO",mot
 if m["dose_decidida_lucas"] is not True:
  return "APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE",["dose/D2 Lucas; trio re-medido nao vira dose presumida"]
 return "APTO_JULGAMENTO_LUCAS_PC_S25",["portao final Lucas/PC/S25"]

def caso(**kw):
 m={"base_fechada":True,"glb_sha256":"a"*64,"dose":"zM","dose_decidida_lucas":False,
  "d2_decidida_lucas":False,"perfil_normativo_com_casaco":True,"material":"OPAQUE",
  "hide":["dress_001","panties_001"],"nos_reais_glb":["dress_001","panties_001","body_010"],
  "circulo_conferido_antes":True,
  "arco_z_centro_mm":{"y1.10":1.0,"y1.14":2.0,"y1.18":3.0,"y1.22":2.0,"y1.24":1.0},
  "minimo_local_mm":0.7,"deficit_corda_mm":1.3,"pinca_mm":0.6,"disp_domo_mm":0.0,
  "disp_y_menor_099_mm":0.0,"gap_max_mm":-0.939,"gap_n_positivo":0,"max_local":0.2282,
  "max_local_materiais":0.0045,"px_umbigo_base":641,"px_umbigo_titjob":521,"flips":0,
  "folha_path":"barriga-umbigo-v11-2026-12-14/sheets/folha.png"}
 m.update(kw); return m

casos={
 "valido_sem_dose":caso(),
 "valido_dose_lucas":caso(dose_decidida_lucas=True),
 "base_aberta":caso(base_fechada=False),
 "blend":caso(material="BLEND"),
 "hide_inventado":caso(nos_reais_glb=["dress_001.001","panties_001_2","body_010"]),
 "hide_body010":caso(hide=["dress_001","panties_001","body_010"]),
 "disp_domo":caso(disp_domo_mm=0.1),
 "disp_pelve":caso(disp_y_menor_099_mm=0.1),
 "gap_positivo":caso(gap_max_mm=0.01,gap_n_positivo=1),
 "max_local_estoura":caso(max_local=0.31),
 "max_local_fronteira":caso(max_local=0.30),
 "sem_circulo_antes":caso(circulo_conferido_antes=False),
 "d2_sem_casaco":caso(perfil_normativo_com_casaco=False),
 "folha_antiga":caso(folha_path="barriga-umbigo-v9-2026-12-14/sheets/folha.png"),
 "arco_incompleto":caso(arco_z_centro_mm={"y1.22":2.0}),
 "dose_fora_trio":caso(dose="zX"),
}
resultados={k:avaliar(v)[0] for k,v in casos.items()}
assert resultados["valido_sem_dose"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
assert resultados["valido_dose_lucas"]=="APTO_JULGAMENTO_LUCAS_PC_S25"
assert resultados["max_local_fronteira"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
assert all(v=="BLOQUEADO" for k,v in resultados.items()
           if k not in ("valido_sem_dose","valido_dose_lucas","max_local_fronteira")),resultados

uni=snapshot("corpo-unificado-v11-2026-12-14")
pel15=snapshot("pelve-v15-2026-12-14"); pel14=snapshot("pelve-v14-2026-12-14")
circ=snapshot("circulo-preto-barriga-titjob-v15-2026-12-14")
receita_v10=json.loads((SCR/"barriga-umbigo-v10-2026-12-14/receita_unificado_pelve_circulo.json").read_text())
coord={"clausula":CLAUSE,"snapshot":{"unificado_v11":uni,"pelve_v15":pel15,
  "pelve_v14_fechada_referencia":pel14,"circulo_v15":circ},
 "base_fechada_para_re_medir":bool(uni["fechada"] and pel15["fechada"]),
 "decisao":"OFFLINE_CONTRATO_SEM_RE_MEDICAO_RENDER_EMPILHAR" if not (uni["fechada"] and pel15["fechada"]) else "RE_MEDIR",
 "motivos":["unificado v11 sem DONE/RELATORIO/folha no snapshot" if not uni["fechada"] else "unificado fechado",
            "pelve v15 sem DONE/RELATORIO/folha no snapshot" if not pel15["fechada"] else "pelve fechada",
            "receita unificado v11 declara barriga nao incorporada (dose/base) - nao empilhar GLB vivo",
            "fila Godot ocupada pelas prioridades no snapshot; nenhum Godot lancado por esta frente"],
 "validador_casos":resultados,"dose_decidida":False,"d2_decidida":False,"render_novo":"nenhum"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/coordenacao.json").write_text(json.dumps(coord,indent=1,ensure_ascii=False)+"\n")
receita={"clausula":CLAUSE,"frente":"barriga-umbigo-v11 contrato offline (scratch sem integracao/commit/push; ROSE/Hibana 0.0.10 NAO 0.2)",
 "base_v10_receita_sha256":"5f6d640631e0e15362199c5cd9d0a28319ae3369fd54bac44756a6546b66c505",
 "campo_e_patch_v9":receita_v10["campo_e_patch_v9"],
 "estado_zM_referencia_nao_transplantar":receita_v10["dose_trio_estado"],
 "material":receita_v10["material"],"guardas_inviolaveis":receita_v10["guardas_inviolaveis"],
 "coordenacao":coord,
 "protocolo_quando_base_fechar":[
  "conferir DONE+RELATORIO+manifesto+folha (hash integral) de unificado e pelve; GLB unico declarado por sha256",
  "ler nos reais do GLB; hide == dress_001*/panties_001* reais, nunca body_010*; DIAG rotulado separado",
  "conferir circulo preto ANTES de qualquer correcao (ausente em uB/zM; nao presumir sobrevivencia)",
  "aplicar campo barriga sobre base posada fechada e RE-MEDIR trio zD/zM/zE: arco z_centro y1,10/1,14/1,18/1,22/1,24, minimo local, deficit corda, pinca, disp domo/pelve, gap, max_local+materiais, px umbigo base/titjob, flips - nunca transplantar numeros zM",
  "sulco do unificado sobrepoe o vale: convexidade conferida antes de qualquer ajuste de dose",
  "material OPAQUE; BLEND/MASK so controle; ordenacao com decal pelve conferida",
  "folha nova em barriga-umbigo-v>=11/sheets/, sem roupa, V30 lado a lado mesma pose ou sem equivalente direto declarado; perfil normativo com casaco enquanto D2 aberta",
  "avaliar() deste script com schema exato; dose so aplica com decisao Lucas; Lucas/PC/S25 portao final"],
 "decisoes_abertas":receita_v10["decisoes_abertas"]}
(BASE/"receita_contrato_v11.json").write_text(json.dumps(receita,indent=1,ensure_ascii=False)+"\n")
print(coord["decisao"],resultados)
