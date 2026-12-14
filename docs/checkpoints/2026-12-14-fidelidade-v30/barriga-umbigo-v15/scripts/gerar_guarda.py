#!/usr/bin/env python3
"""02_guarda v15: snapshot unico unificado/pelve/circulo/fila + avaliar_v15.
Base nao fechada/fila ocupada => sem re-medicao/render/empilhar. Dose/D2 nao
presumidas. Fecha furos provados do avaliar_v14 (prefixo allowlist sem
fronteira, folha referencia caixa/sufixo/oculta, identidade nos_lista
cruzada, medidas zero/absurdas/inconsistentes, base sem vinculo dir/versao)."""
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
 # fechada exige DONE+RELATORIO+MANIFESTO+folha propria em sheets/
 info["fechada"]=bool(info["done"] and info["relatorio"] and info["manifesto"] and sheets>0)
 return info
def fila_godot():
 # um Godot/projeto via /proc: so binario real, nunca wrapper/self/pkill
 n=0
 for p in Path("/proc").glob("[0-9]*"):
  try: parts=[x.decode(errors="ignore") for x in (p/"cmdline").read_bytes().split(b"\0") if x]
  except Exception: continue
  if parts and "Godot_v" in parts[0] and "--script" in parts: n+=1
 return n
def _ver(n): return int(re.search(r"-v(\d+)-",n).group(1))
def mais_nova(pat):
 ds=sorted((p.name for p in SCR.glob(pat)),key=_ver); return ds

# avaliar v11..v14 reais extraidos por AST das fontes hash-conferidas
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
avaliar_v14=ns14["avaliar_v14"]; CHAVES_V14=ns14["CHAVES"]
HASTES_OK=ns14["HASTES_OK"]; lista_sha=ns14["lista_sha"]

ACESSORIO={"wrap","chain","plate","net","patch","lace","guard","armor","armadura",
 "jewel","joia","ring","anel","earring","brinco","bracelet","pulseira","colar",
 "tiara","coroa","crown","mascara","mask","oculos","glasses","venda","blindfold",
 "band","bag","bolsa","ster"}
REF_STEMS=("folha_v2_referencia","folha_decisao_v9","folha_8poses_v9","folha_zoom_material_v9")
DIRS_MIN={"unificado_dir":(r"corpo-unificado-v(\d+)-2026-12-14",11),
 "pelve_dir":(r"pelve-v(\d+)-2026-12-14",15),
 "circulo_dir":(r"circulo-preto-barriga-titjob-v(\d+)-2026-12-14",17)}
CHAVES=CHAVES_V14|set(DIRS_MIN)
def avaliar_v15(m):
 if not isinstance(m,dict) or set(m)!=CHAVES: return "BLOQUEADO_SCHEMA",["chaves exatas v15"]
 mot=[]
 sub={k:m[k] for k in CHAVES_V14}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v14-",str(m["folha_path"]))
 v,mot14=avaliar_v14(sub)
 if v=="BLOQUEADO": mot+=mot14
 # vinculo dir/versao da base (referencia antiga nao vira base nova)
 for k,(pat,vmin) in DIRS_MIN.items():
  mm=re.fullmatch(pat,str(m[k]))
  if not mm or int(mm.group(1))<vmin:
   mot.append(k+" fora do padrao/versao minima v"+str(vmin)+" (base sem vinculo)")
 # folha exatamente v15, basename visivel e sem stem de referencia (caixa/sufixo)
 if not re.fullmatch(r"barriga-umbigo-v15-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9._-]*\.png",str(m["folha_path"])):
  mot.append("folha fora de barriga-umbigo-v15/sheets/ ou basename oculto/invalido")
 elif any(s in str(m["folha_path"]).rsplit("/",1)[-1].lower() for s in REF_STEMS):
  mot.append("folha com stem de referencia (caixa/sufixo nao renomeia)")
 # identidade: nos_lista distinto de tudo (alem das igualdades legitimas)
 ids=[m["glb_sha256"],m["base_glb_sha256"],m["unificado_checkpoint_sha256"],
      m["pelve_checkpoint_sha256"],m["circulo_checkpoint_sha256"],
      m["folha_arquivo_sha256"],m["nos_lista_sha256"]]
 if len(set(ids))!=len(ids):
  mot.append("identidade cruzada (nos_lista/folha/GLB/checkpoint confundidos)")
 # fronteira da allowlist + acessorio por token
 reais=m["nos_reais_glb"]; hide=m["hide"] if isinstance(m["hide"],list) else []
 if isinstance(reais,list):
  for n in reais:
   if n in hide or not isinstance(n,str): continue
   ln=n.lower()
   stems=[s for s in HASTES_OK if ln.startswith(s)]
   def fronteira(s):
    rest=ln[len(s):]
    return rest=="" or rest[0] in "_.-" or rest[0].isdigit() or s.endswith("_")
   if stems and not any(fronteira(s) for s in stems):
    mot.append("no visivel com prefixo allowlist sem fronteira (roupa/acessorio colado): "+n)
   toks=[t for t in re.split(r"[^a-z0-9]+",ln) if t]
   if any(t in ACESSORIO for t in toks):
    mot.append("acessorio/roupa por token fora do hide normativo: "+n)
 # medidas: presenca, teto de sanidade e consistencia (fail-closed generoso)
 arco=m["arco_z_centro_mm"]
 arco_vals=[x for x in arco.values() if isinstance(x,(int,float)) and not isinstance(x,bool)] \
  if isinstance(arco,dict) else []
 if arco_vals and any(x>30 for x in arco_vals):
  mot.append("arco z_centro >30mm (absurdo p/ barriga)")
 for k in ("minimo_local_mm","deficit_corda_mm","pinca_mm"):
  x=m[k]
  if isinstance(x,(int,float)) and not isinstance(x,bool) and not (0<x<=30):
   mot.append(k+" fora de (0,30]mm (zero=sem prova, absurdo=sinal/escala)")
 if arco_vals and isinstance(m["minimo_local_mm"],(int,float)) \
    and not isinstance(m["minimo_local_mm"],bool) and m["minimo_local_mm"]>max(arco_vals):
  mot.append("minimo_local > max(arco) (inconsistente)")
 for k in ("px_umbigo_base","px_umbigo_titjob"):
  if isinstance(m[k],int) and not isinstance(m[k],bool) and m[k]>20000:
   mot.append(k+" >20000px (absurdo)")
 if isinstance(m["gap_max_mm"],(int,float)) and not isinstance(m["gap_max_mm"],bool) \
    and m["gap_max_mm"]<-10:
  mot.append("gap_max < -10mm (absurdo)")
 if isinstance(m["max_local"],(int,float)) and not isinstance(m["max_local"],bool) \
    and m["max_local"]==0:
  mot.append("max_local=0 (patch/dose nao aplicada nao prova)")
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
  "folha_path":"barriga-umbigo-v15-2026-12-14/sheets/folha.png",
  "nos_glb_sha256":"a"*64,"folha_arquivo_sha256":"b"*64,"folha_declarada_sha256":"b"*64,
  "unificado_checkpoint_sha256":"1"*64,"pelve_checkpoint_sha256":"2"*64,
  "circulo_checkpoint_sha256":"3"*64,"base_glb_sha256":"4"*64,
  "nos_lista_sha256":lista_sha(["dress_001","panties_001","body_010"]),
  "unificado_dir":"corpo-unificado-v11-2026-12-14","pelve_dir":"pelve-v15-2026-12-14",
  "circulo_dir":"circulo-preto-barriga-titjob-v17-2026-12-14"}
 m.update(kw); return m
def v14_de(m):
 sub={k:m[k] for k in CHAVES_V14}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v14-",str(m["folha_path"]))
 return avaliar_v14(sub)[0]
def com_no(extra):
 nos=["dress_001","panties_001","body_010",extra]
 return caso(nos_reais_glb=nos,nos_lista_sha256=lista_sha(nos))
LISTA0=lista_sha(["dress_001","panties_001","body_010"])
casos={
 "valido_sem_dose":caso(),
 "valido_dose_lucas":caso(dose_decidida_lucas=True),
 "max_local_fronteira":caso(max_local=0.30),
 "base_aberta":caso(base_fechada=False),
 "dose_fora_trio":caso(dose="zX"),
 "hide_body010":caso(hide=["dress_001","panties_001","body_010"]),
 "furo_breastplate":com_no("breastplate_001"),
 "furo_hairnet":com_no("hairnet_001"),
 "furo_hipster":com_no("hipster_001"),
 "furo_necklace":com_no("necklace_001"),
 "furo_torso_wrap":com_no("torso_wrap_001"),
 "furo_folha_ref_caixa":caso(folha_path="barriga-umbigo-v15-2026-12-14/sheets/Folha_v2_referencia.png"),
 "furo_folha_ref_sufixo":caso(folha_path="barriga-umbigo-v15-2026-12-14/sheets/folha_v2_referencia_old.png"),
 "furo_folha_oculta":caso(folha_path="barriga-umbigo-v15-2026-12-14/sheets/.folha.png"),
 "furo_folha_igual_nos_lista":caso(folha_arquivo_sha256=LISTA0,folha_declarada_sha256=LISTA0),
 "furo_checkpoint_igual_nos_lista":caso(unificado_checkpoint_sha256=LISTA0),
 "furo_medidas_zero":caso(minimo_local_mm=0,deficit_corda_mm=0,pinca_mm=0,max_local=0),
 "furo_medidas_absurdas":caso(
   arco_z_centro_mm={"y1.10":10000.0,"y1.14":2.0,"y1.18":3.0,"y1.22":2.0,"y1.24":1.0},
   minimo_local_mm=999,deficit_corda_mm=999,pinca_mm=999,
   px_umbigo_base=999999,gap_max_mm=-9999),
 "furo_minimo_maior_arco":caso(minimo_local_mm=10),
 "furo_base_dirs_antigas":caso(unificado_dir="corpo-unificado-v10-2026-12-14",
   pelve_dir="pelve-v14-2026-12-14",
   circulo_dir="circulo-preto-barriga-titjob-v16-2026-12-14"),
}
res={k:avaliar_v15(v)[0] for k,v in casos.items()}
res_v14={k:v14_de(v) for k,v in casos.items()}
assert res["valido_sem_dose"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE",res
assert res["valido_dose_lucas"]=="APTO_JULGAMENTO_LUCAS_PC_S25"
assert res["max_local_fronteira"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
furos=[k for k in casos if k.startswith("furo_")]
assert all(res[k]=="BLOQUEADO" for k in casos if k not in
 ("valido_sem_dose","valido_dose_lucas","max_local_fronteira")),res
assert all(res_v14[k]!="BLOQUEADO" for k in furos),("furo nao provado na v14",res_v14)

dirs_uni=mais_nova("corpo-unificado-v*-2026-12-14")
dirs_pel=mais_nova("pelve-v*-2026-12-14")
dirs_circ=mais_nova("circulo-preto-barriga-titjob-v*-2026-12-14")
uni=snapshot(dirs_uni[-1]); pel=snapshot(dirs_pel[-1]); circ=snapshot(dirs_circ[-1])
pel_ant=snapshot(dirs_pel[-2]) if len(dirs_pel)>1 else None
fila=fila_godot()
base_ok=bool(uni["fechada"] and pel["fechada"])
guarda={"clausula":CLAUSE,
 "snapshot":{"unificado_mais_novo":uni,"pelve_mais_nova":pel,
  "pelve_anterior_referencia":pel_ant,"circulo_mais_novo":circ,
  "dirs_unificado_observados":dirs_uni,"dirs_pelve_observados":dirs_pel,
  "dirs_circulo_observados":dirs_circ},
 "fila_godot_processos_reais_snapshot":fila,
 "base_fechada_para_re_medir":base_ok,
 "decisao":"RE_MEDIR_TRIO" if (base_ok and fila==0) else "OFFLINE_GUARDA_SEM_RE_MEDICAO_RENDER_EMPILHAR",
 "motivos":[(uni["dir"]+" aberta: sem DONE/RELATORIO/MANIFESTO/folha sheets propria" if not uni["fechada"] else uni["dir"]+" fechada"),
            (pel["dir"]+" aberta: sem DONE/RELATORIO/MANIFESTO/folha sheets propria (folhas out/ nao fecham)" if not pel["fechada"] else pel["dir"]+" fechada"),
            ("fila Godot ocupada no snapshot (%d processos reais via /proc); prioridades nao disputadas"%fila if fila else "fila livre"),
            "nenhum GLB vivo empilhado; dose zD/zM/zE e D2 nao presumidas"],
 "avaliar_v15_casos":res,"avaliar_v14_nos_mesmos_casos":res_v14,
 "casos_total":len(casos),"furos_v14_fechados":furos,
 "dose_decidida":False,"d2_decidida":False,"render_novo":"nenhum"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(guarda,indent=1,ensure_ascii=False)+"\n")
contrato={"clausula":CLAUSE,
 "frente":"barriga-umbigo-v15 guarda offline (scratch sem integracao/commit/push; ROSE/Hibana 0.0.10 NAO 0.2)",
 "base_v14_contrato_sha256":"5edefac55f123e3e2953798b685657f7c8dc2b970e3b24f2ab3a1b3de12a0a5c",
 "guarda":guarda,
 "protocolo_quando_base_fechar_e_fila_livre":[
  "conferir DONE+RELATORIO+MANIFESTO+folha sheets/ propria (hash integral) das versoes mais novas de unificado e pelve; GLB unico declarado por sha256; fila Godot livre via /proc (um Godot/projeto)",
  "declarar unificado_dir/pelve_dir/circulo_dir reais (versoes >= v11/v15/v17 do snapshot v15; referencia antiga nao vira base); identidade GLB/base/checkpoints/folha/nos_lista todos distintos, nos_glb==candidato",
  "ler nos reais do GLB candidato; nos_lista_sha256 == sha da lista canonica; hide == dress_001*/panties_001* reais (ambos presentes), nunca body_010*; exatamente um body_010; visivel na allowlist COM fronteira e sem token de acessorio/roupa (fail-closed p/ preflight revisar contra o observado); DIAG rotulado separado",
  "conferir circulo preto ANTES (checkpoint da frente circulo fechada amarrado por sha+dir); nao presumir sobrevivencia",
  "RE-MEDIR trio zD/zM/zE sem transplantar zM: arco y1,10/1,14/1,18/1,22/1,24 em (0,30]mm sem bool, minimo/deficit/pinca em (0,30] e minimo<=max(arco), disp domo H16/pelve 0,0, gap em [-10,0] sem positivo, max_local em (0,0,30] e materiais <=0,30, px base/titjob em [1,20000], flips int 0",
  "folha nova exatamente em barriga-umbigo-v15-2026-12-14/sheets/ basename visivel sem stem de referencia (caixa/sufixo), sem roupa, V30 lado a lado mesma pose ou sem equivalente direto; perfil normativo com casaco enquanto D2 aberta",
  "avaliar_v15 schema exato; dose so com decisao Lucas; Lucas/PC/S25 portao final"]}
(BASE/"receita_contrato_v15.json").write_text(json.dumps(contrato,indent=1,ensure_ascii=False)+"\n")
print(guarda["decisao"],"fila",fila,"casos",len(casos),res)
