#!/usr/bin/env python3
"""02_guarda v16: snapshot unico unificado/pelve/circulo/fila + avaliar_v16.
Base nao fechada/fila ocupada => sem re-medicao/render/empilhar. Dose/D2 nao
presumidas. Fecha furos provados do avaliar_v15 (dirs futuras/velha vs mais
nova do snapshot, token acessorio/roupa novo, digito-fronteira, folha
referencia/old/copia generica, materiais zero, px 1px, deficit/pinca>arco,
medidas tiny)."""
import ast, hashlib, json, math, re
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent; SCR=BASE.parent
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def snapshot(nome):
 d=SCR/nome; ck=d/"checkpoint.json"
 sheets=(len(list((d/"sheets").glob("*.png"))) if (d/"sheets").is_dir() else 0)
 info={"dir":nome,"done":(d/"DONE").is_file(),
  "relatorio":bool(list(d.glob("RELATORIO*.md"))),
  "manifesto":bool(list(d.glob("MANIFESTO*"))),
  "sheets_png":sheets,
  "folhas_out_png":(len(list((d/"out").glob("folha*.png"))) if (d/"out").is_dir() else 0)}
 if ck.is_file():
  j=json.loads(ck.read_text()); info.update(checkpoint_sha256=sha(ck),
   current_step=j.get("current_step"),status=j.get("status"),
   completed=sorted((j.get("completed") or {}).keys()))
 for f in ("receita.json","BRIEF.json"):
  if (d/f).is_file(): info[f+"_sha256"]=sha(d/f)
 info["fechada"]=bool(info["done"] and info["relatorio"] and info["manifesto"] and sheets>0)
 return info
def fila_godot():
 n=0
 for p in Path("/proc").glob("[0-9]*"):
  try: parts=[x.decode(errors="ignore") for x in (p/"cmdline").read_bytes().split(b"\0") if x]
  except Exception: continue
  if parts and "Godot_v" in parts[0] and "--script" in parts: n+=1
 return n
def _ver(n): return int(re.search(r"-v(\d+)-",n).group(1))
def mais_nova(pat):
 return sorted((p.name for p in SCR.glob(pat)),key=_ver)

def extrai(path,esperado,nomes,ns):
 assert sha(path)==esperado,(path,sha(path))
 tree=ast.parse(Path(path).read_text())
 for node in tree.body:
  nome=getattr(node,"name","") or (getattr(node.targets[0],"id","") if isinstance(node,ast.Assign) and node.targets else "")
  if nome in nomes: exec(compile(ast.Module([node],[]),"<extraido>","exec"),ns)
 return ns
ns11=extrai(SCR/"barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "e8a8c01ea76a094dd53deea91e9270f66369f3aed778ac68e82e8b27bc360a51",
 {"CHAVES","avaliar"},{"re":re,"math":math})
ns12=extrai(SCR/"barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py",
 "21ba9bebc587c407a284af19b61954a6a0640d2c90bb5be4e739f45b03ffeffa",
 {"COPIAS_CONHECIDAS","TOKENS_ROUPA","CHAVES","avaliar_v12"},
 {"re":re,"math":math,"avaliar_v11":ns11["avaliar"],"CHAVES_V11":ns11["CHAVES"]})
ns13=extrai(SCR/"barriga-umbigo-v13-2026-12-14/scripts/gerar_guarda.py",
 "23afedde3489e752490462be499387dc1f21b12cf84b542ee212f3a890c946ea",
 {"TOKENS_EXTRA","NOVAS","CHAVES","avaliar_v13"},
 {"re":re,"math":math,"avaliar_v12":ns12["avaliar_v12"],"CHAVES_V12":ns12["CHAVES"]})
ns14=extrai(SCR/"barriga-umbigo-v14-2026-12-14/scripts/gerar_guarda.py",
 "85f28c8e5ecf77c47cea04e98fb5e92badde1a218622c8371aabe2ffbe227434",
 {"HASTES_OK","ROUPA_EXTRA","FOLHAS_REFERENCIA","CHAVES","lista_sha","avaliar_v14"},
 {"re":re,"math":math,"hashlib":hashlib,"json":json,
  "avaliar_v13":ns13["avaliar_v13"],"CHAVES_V13":ns13["CHAVES"]})
ns15=extrai(SCR/"barriga-umbigo-v15-2026-12-14/scripts/gerar_guarda.py",
 "b676ed1c3a30fb3f2b3866832db8c830ef537939d08dc6bbaee3ffa09fb0d676",
 {"ACESSORIO","REF_STEMS","DIRS_MIN","CHAVES","avaliar_v15"},
 {"re":re,"math":math,"avaliar_v14":ns14["avaliar_v14"],
  "CHAVES_V14":ns14["CHAVES"],"HASTES_OK":ns14["HASTES_OK"]})
avaliar_v15=ns15["avaliar_v15"]; CHAVES_V15=ns15["CHAVES"]
HASTES_OK=ns14["HASTES_OK"]; lista_sha=ns14["lista_sha"]

ACESSORIO_EXTRA={"thong","tanga","belt","cinto","scarf","cachecol","lenco",
 "costume","fantasia","camiseta","ribbon","bow","tie","gravata","piercing",
 "tights","clothing","clothes","apparel","fabric","tecido","gorro","mitten",
 "slipper","warmer","pasties","bermuda","moletom","hoodie","sweater","cardigan"}
FOLHA_TOKENS_RUINS={"referencia","reference","decisao","copia","copy","old",
 "antiga","legacy","backup","herdada"}
# minima do snapshot v16: circulo subiu p/ v18 (v17 fechada nao e mais a mais nova)
DIRS_SNAP={"unificado_dir":(r"corpo-unificado-v(\d+)-2026-12-14",11),
 "pelve_dir":(r"pelve-v(\d+)-2026-12-14",15),
 "circulo_dir":(r"circulo-preto-barriga-titjob-v(\d+)-2026-12-14",18)}
NOVAS={k+"_mais_nova_snapshot" for k in DIRS_SNAP}
CHAVES=CHAVES_V15|NOVAS
def avaliar_v16(m):
 if not isinstance(m,dict) or set(m)!=CHAVES: return "BLOQUEADO_SCHEMA",["chaves exatas v16"]
 mot=[]
 sub={k:m[k] for k in CHAVES_V15}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v15-",str(m["folha_path"]))
 v,mot15=avaliar_v15(sub)
 if v=="BLOQUEADO": mot+=mot15
 # dir declarada tem de ser a mais nova do snapshot (futura v99/velha nao decide)
 for k,(pat,vmin) in DIRS_SNAP.items():
  nova=m[k+"_mais_nova_snapshot"]
  mm=re.fullmatch(pat,str(nova))
  if not mm or int(mm.group(1))<vmin:
   mot.append(k+"_mais_nova_snapshot fora do padrao/minima v"+str(vmin))
  elif m[k]!=nova:
   mot.append(k+" != mais nova do snapshot ("+str(nova)+"): base futura/velha nao decide")
 # folha exatamente v16, sem token generico de referencia/copia/old
 if not re.fullmatch(r"barriga-umbigo-v16-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9._-]*\.png",str(m["folha_path"])):
  mot.append("folha fora de barriga-umbigo-v16/sheets/ ou basename oculto/invalido")
 else:
  toks=[t for t in re.split(r"[^a-z0-9]+",str(m["folha_path"]).rsplit("/",1)[-1].lower()) if t]
  if any(t in FOLHA_TOKENS_RUINS for t in toks):
   mot.append("folha com token generico referencia/decisao/copia/old")
 # nos: token acessorio/roupa novo + digito-fronteira com letra colada
 reais=m["nos_reais_glb"]; hide=m["hide"] if isinstance(m["hide"],list) else []
 if isinstance(reais,list):
  for n in reais:
   if n in hide or not isinstance(n,str): continue
   ln=n.lower()
   toks=[t for t in re.split(r"[^a-z0-9]+",ln) if t]
   if any(t in ACESSORIO_EXTRA or t.rstrip("s") in ACESSORIO_EXTRA for t in toks):
    mot.append("acessorio/roupa por token (v16) fora do hide normativo: "+n)
   for s in HASTES_OK:
    if ln.startswith(s) and re.match(r"\d+[a-z]",ln[len(s):]):
     mot.append("digito-fronteira com letra colada (hair2net): "+n); break
 # medidas: presenca real, piso px e consistencia deficit/pinca vs arco
 arco=m["arco_z_centro_mm"]
 arco_vals=[x for x in arco.values() if isinstance(x,(int,float)) and not isinstance(x,bool)] \
  if isinstance(arco,dict) else []
 for k in ("deficit_corda_mm","pinca_mm"):
  x=m[k]
  if arco_vals and isinstance(x,(int,float)) and not isinstance(x,bool) and x>max(arco_vals):
   mot.append(k+" > max(arco) (inconsistente)")
 for k in ("minimo_local_mm","deficit_corda_mm","pinca_mm"):
  x=m[k]
  if isinstance(x,(int,float)) and not isinstance(x,bool) and 0<x<0.01:
   mot.append(k+" tiny <0,01mm (sem prova)")
 if isinstance(m["max_local"],(int,float)) and not isinstance(m["max_local"],bool) \
    and 0<m["max_local"]<0.001:
  mot.append("max_local tiny <0,001 (patch nao provado)")
 if isinstance(m["max_local_materiais"],(int,float)) \
    and not isinstance(m["max_local_materiais"],bool) and m["max_local_materiais"]==0:
  mot.append("max_local_materiais=0 (material nao provado)")
 for k in ("px_umbigo_base","px_umbigo_titjob"):
  if isinstance(m[k],int) and not isinstance(m[k],bool) and 0<m[k]<50:
   mot.append(k+" <50px (umbigo nao provado no render)")
 if mot: return "BLOQUEADO",sorted(set(mot))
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
  "folha_path":"barriga-umbigo-v16-2026-12-14/sheets/folha.png",
  "nos_glb_sha256":"a"*64,"folha_arquivo_sha256":"b"*64,"folha_declarada_sha256":"b"*64,
  "unificado_checkpoint_sha256":"1"*64,"pelve_checkpoint_sha256":"2"*64,
  "circulo_checkpoint_sha256":"3"*64,"base_glb_sha256":"4"*64,
  "nos_lista_sha256":lista_sha(["dress_001","panties_001","body_010"]),
  "unificado_dir":"corpo-unificado-v11-2026-12-14","pelve_dir":"pelve-v15-2026-12-14",
  "circulo_dir":"circulo-preto-barriga-titjob-v18-2026-12-14",
  "unificado_dir_mais_nova_snapshot":"corpo-unificado-v11-2026-12-14",
  "pelve_dir_mais_nova_snapshot":"pelve-v15-2026-12-14",
  "circulo_dir_mais_nova_snapshot":"circulo-preto-barriga-titjob-v18-2026-12-14"}
 m.update(kw); return m
def v15_de(m):
 sub={k:m[k] for k in CHAVES_V15}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v15-",str(m["folha_path"]))
 return avaliar_v15(sub)[0]
def com_no(extra):
 nos=["dress_001","panties_001","body_010",extra]
 return caso(nos_reais_glb=nos,nos_lista_sha256=lista_sha(nos))
def com_nos(extras):
 nos=["dress_001","panties_001","body_010"]+extras
 return caso(nos_reais_glb=nos,nos_lista_sha256=lista_sha(nos))
casos={
 "valido_sem_dose":caso(),
 "valido_dose_lucas":caso(dose_decidida_lucas=True),
 "max_local_fronteira":caso(max_local=0.30),
 "base_aberta":caso(base_fechada=False),
 "dose_fora_trio":caso(dose="zX"),
 "hide_body010":caso(hide=["dress_001","panties_001","body_010"]),
 "furo_dirs_futuras_v99":caso(unificado_dir="corpo-unificado-v99-2026-12-14",
   pelve_dir="pelve-v99-2026-12-14",
   circulo_dir="circulo-preto-barriga-titjob-v99-2026-12-14"),
 "furo_circulo_velha_v17":caso(circulo_dir="circulo-preto-barriga-titjob-v17-2026-12-14"),
 "furo_thong_tanga":com_nos(["pelvis_thong_001","hip_tanga_001"]),
 "furo_belt_scarf":com_nos(["hip_belt_001","neck_scarf_001"]),
 "furo_costume_camiseta":com_nos(["torso_costume_001","torso_camiseta_001"]),
 "furo_ribbon_bow_tie":com_nos(["hair_ribbon_001","hair_bow_001","neck_tie_001"]),
 "furo_piercing_tights":com_nos(["navel_piercing_001","leg_tights_001"]),
 "furo_hair2net":com_no("hair2net_001"),
 "furo_hip2ster":com_no("hip2ster_001"),
 "furo_breast2plate":com_no("breast2plate_001"),
 "furo_folha_referencia_generica":caso(
   folha_path="barriga-umbigo-v16-2026-12-14/sheets/folha_referencia.png"),
 "furo_folha_old_generica":caso(
   folha_path="barriga-umbigo-v16-2026-12-14/sheets/folha_old.png"),
 "furo_folha_copia":caso(
   folha_path="barriga-umbigo-v16-2026-12-14/sheets/copia_folha.png"),
 "furo_materiais_zero":caso(max_local_materiais=0),
 "furo_px_1px":caso(px_umbigo_base=1,px_umbigo_titjob=1),
 "furo_deficit_pinca_maior_arco":caso(deficit_corda_mm=29,pinca_mm=29),
 "furo_medidas_tiny":caso(minimo_local_mm=1e-9,deficit_corda_mm=1e-9,
   pinca_mm=1e-9,max_local=1e-9),
}
res={k:avaliar_v16(v)[0] for k,v in casos.items()}
res_v15={k:v15_de(v) for k,v in casos.items()}
assert res["valido_sem_dose"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE",res
assert res["valido_dose_lucas"]=="APTO_JULGAMENTO_LUCAS_PC_S25"
assert res["max_local_fronteira"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
furos=[k for k in casos if k.startswith("furo_")]
assert all(res[k]=="BLOQUEADO" for k in casos if k not in
 ("valido_sem_dose","valido_dose_lucas","max_local_fronteira")),res
assert all(res_v15[k]!="BLOQUEADO" for k in furos),("furo nao provado na v15",res_v15)

dirs_uni=mais_nova("corpo-unificado-v*-2026-12-14")
dirs_pel=mais_nova("pelve-v*-2026-12-14")
dirs_circ=mais_nova("circulo-preto-barriga-titjob-v*-2026-12-14")
uni=snapshot(dirs_uni[-1]); pel=snapshot(dirs_pel[-1]); circ=snapshot(dirs_circ[-1])
pel_ant=snapshot(dirs_pel[-2]) if len(dirs_pel)>1 else None
circ_ant=snapshot(dirs_circ[-2]) if len(dirs_circ)>1 else None
fila=fila_godot()
base_ok=bool(uni["fechada"] and pel["fechada"] and circ["fechada"])
guarda={"clausula":CLAUSE,
 "snapshot":{"unificado_mais_novo":uni,"pelve_mais_nova":pel,
  "pelve_anterior_referencia":pel_ant,"circulo_mais_novo":circ,
  "circulo_anterior_referencia":circ_ant,
  "dirs_unificado_observados":dirs_uni,"dirs_pelve_observados":dirs_pel,
  "dirs_circulo_observados":dirs_circ},
 "fila_godot_processos_reais_snapshot":fila,
 "base_fechada_para_re_medir":base_ok,
 "decisao":"RE_MEDIR_TRIO" if (base_ok and fila==0) else "OFFLINE_GUARDA_SEM_RE_MEDICAO_RENDER_EMPILHAR",
 "motivos":[(uni["dir"]+" aberta: sem DONE/RELATORIO/MANIFESTO/folha sheets propria" if not uni["fechada"] else uni["dir"]+" fechada"),
            (pel["dir"]+" aberta: sem DONE/RELATORIO/MANIFESTO/folha sheets propria (folhas out/ nao fecham)" if not pel["fechada"] else pel["dir"]+" fechada"),
            (circ["dir"]+" aberta (mais nova; anterior fechada nao decide): sem DONE/RELATORIO/MANIFESTO" if not circ["fechada"] else circ["dir"]+" fechada"),
            ("fila Godot ocupada no snapshot (%d processos reais via /proc); prioridades nao disputadas"%fila if fila else "fila livre"),
            "nenhum GLB vivo empilhado; dose zD/zM/zE e D2 nao presumidas"],
 "avaliar_v16_casos":res,"avaliar_v15_nos_mesmos_casos":res_v15,
 "casos_total":len(casos),"furos_v15_fechados":furos,
 "dose_decidida":False,"d2_decidida":False,"render_novo":"nenhum"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(guarda,indent=1,ensure_ascii=False)+"\n")
contrato={"clausula":CLAUSE,
 "frente":"barriga-umbigo-v16 guarda offline (scratch sem integracao/commit/push; ROSE/Hibana 0.0.10 NAO 0.2)",
 "base_v15_contrato_sha256":"464e3e002026103964ee005528a1026478148b4c69f432a7381285af35f68a11",
 "guarda":guarda,
 "protocolo_quando_base_fechar_e_fila_livre":[
  "conferir DONE+RELATORIO+MANIFESTO+folha sheets/ propria (hash integral) das versoes mais novas de unificado, pelve E circulo; GLB unico declarado por sha256; fila Godot livre via /proc (um Godot/projeto)",
  "declarar unificado_dir/pelve_dir/circulo_dir == *_mais_nova_snapshot do snapshot da re-medicao (minimas v11/v15/v18; futura v99 ou velha fechada nao decide); identidade GLB/base/checkpoints/folha/nos_lista todos distintos, nos_glb==candidato",
  "ler nos reais do GLB candidato; nos_lista_sha256 == sha da lista canonica; hide == dress_001*/panties_001* reais (ambos presentes), nunca body_010*; exatamente um body_010; visivel na allowlist COM fronteira (digito sem letra colada) e sem token acessorio/roupa v15+v16 (fail-closed p/ preflight revisar contra o observado); DIAG rotulado separado",
  "conferir circulo preto ANTES (checkpoint da frente circulo mais nova fechada amarrado por sha+dir); nao presumir sobrevivencia nem usar v17 se houver mais nova",
  "RE-MEDIR trio zD/zM/zE sem transplantar zM: arco y1,10/1,14/1,18/1,22/1,24 em (0,30]mm sem bool, minimo/deficit/pinca em [0,01,30] e <=max(arco), disp domo H16/pelve 0,0, gap em [-10,0] sem positivo, max_local em [0,001,0,30] e materiais em (0,0,30], px base/titjob em [50,20000], flips int 0",
  "folha nova exatamente em barriga-umbigo-v16-2026-12-14/sheets/ basename visivel sem stem/token de referencia/decisao/copia/old, sem roupa, V30 lado a lado mesma pose ou sem equivalente direto; perfil normativo com casaco enquanto D2 aberta",
  "avaliar_v16 schema exato; dose so com decisao Lucas; Lucas/PC/S25 portao final"]}
(BASE/"receita_contrato_v16.json").write_text(json.dumps(contrato,indent=1,ensure_ascii=False)+"\n")
print(guarda["decisao"],"fila",fila,"casos",len(casos),res)
