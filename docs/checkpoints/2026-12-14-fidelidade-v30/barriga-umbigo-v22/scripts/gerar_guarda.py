#!/usr/bin/env python3
"""02_guarda v22: snapshot unico unificado/pelve/circulo/fila + avaliar_v22.
Teto sobe so p/ versao mais nova entao fechada no snapshot (circulo-v23
fechada; v24 aberta nao perseguida; unificado-v11/pelve-v16 abertas).
Base nao fechada/fila ocupada => sem re-medicao/render/empilhar. Dose/D2 nao
presumidas, zM nao transplantado. Fecha furos provados do avaliar_v21
(folha v21 velha, token chemise/babydoll/nightgown/yukata/kaftan/serape/
stole/muffler/ruana/mantle/farthingale/bustle, folha substituida/retirada/
suspensa/congelada/incompleta/superseded/replaced/withdrawn, folha token
EN ruim colado a digitos rejected001/broken001)."""
import ast, hashlib, json, math, re
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent; SCR=BASE.parent
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def snapshot(nome):
 d=SCR/nome; ck=d/"checkpoint.json"
 sheets=sorted((d/"sheets").glob("*.png")) if (d/"sheets").is_dir() else []
 info={"dir":nome,"done":(d/"DONE").is_file(),
  "relatorios":sorted(p.name for p in d.glob("RELATORIO*.md")),
  "manifestos":sorted(p.name for p in d.glob("MANIFESTO*")),
  "sheets_png":len(sheets),
  "folhas_sheets":[{"path":"sheets/"+p.name,"sha256":sha(p)} for p in sheets],
  "folhas_out_png":(len(list((d/"out").glob("folha*.png"))) if (d/"out").is_dir() else 0)}
 info["relatorio"]=bool(info["relatorios"]); info["manifesto"]=bool(info["manifestos"])
 if ck.is_file():
  j=json.loads(ck.read_text()); info.update(checkpoint_sha256=sha(ck),
   current_step=j.get("current_step"),status=j.get("status"),
   completed=sorted((j.get("completed") or {}).keys()))
 for f in ("receita.json","BRIEF.json"):
  if (d/f).is_file(): info[f+"_sha256"]=sha(d/f)
 info["fechada"]=bool(info["done"] and info["relatorio"] and info["manifesto"] and sheets)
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
ns16=extrai(SCR/"barriga-umbigo-v16-2026-12-14/scripts/gerar_guarda.py",
 "a4ceba8f182def3fa5a908583426cd55bb5caf15f28e9dc10c33cfd0861b445a",
 {"ACESSORIO_EXTRA","FOLHA_TOKENS_RUINS","DIRS_SNAP","NOVAS","CHAVES","avaliar_v16"},
 {"re":re,"math":math,"avaliar_v15":ns15["avaliar_v15"],
  "CHAVES_V15":ns15["CHAVES"],"HASTES_OK":ns14["HASTES_OK"]})
ns17=extrai(SCR/"barriga-umbigo-v17-2026-12-14/scripts/gerar_guarda.py",
 "31a395f8291ce41f7e4ca936744488059a5e3b187bd86ec494e02deeb631ec7f",
 {"ACESSORIO_EXTRA2","FOLHA_SUBSTR_RUINS","DIRS_EXATAS","CHAVES","_sub_v16","avaliar_v17"},
 {"re":re,"math":math,"avaliar_v16":ns16["avaliar_v16"],"CHAVES_V16":ns16["CHAVES"]})
ns18=extrai(SCR/"barriga-umbigo-v18-2026-12-14/scripts/gerar_guarda.py",
 "e2cfdd5c38506ac87a885181d63649eca852e40fdff16f4927601069496afe3a",
 {"ACESSORIO_EXTRA3","FOLHA_SUBSTR_RUINS2","FOLHA_TOKENS_RUINS2","DIRS_EXATAS18",
  "CHAVES","_sub_v17","avaliar_v18"},
 {"re":re,"math":math,"avaliar_v17":ns17["avaliar_v17"],"CHAVES_V17":ns17["CHAVES"]})
avaliar_v18=ns18["avaliar_v18"]; CHAVES_V18=ns18["CHAVES"]
lista_sha=ns14["lista_sha"]

ns19=extrai(SCR/"barriga-umbigo-v19-2026-12-14/scripts/gerar_guarda.py",
 "1dcaf49df64d1281188f90670b980a514d3277953c4b94ebb324b5ff2a56352f",
 {"ACESSORIO_EXTRA4","FOLHA_SUBSTR_RUINS3","FOLHA_TOKENS_RUINS3","DIRS_EXATAS19",
  "CHAVES","_sub_v18","avaliar_v19"},
 {"re":re,"math":math,"avaliar_v18":avaliar_v18,"CHAVES_V18":CHAVES_V18})
avaliar_v19=ns19["avaliar_v19"]; CHAVES_V19=ns19["CHAVES"]
ns20=extrai(SCR/"barriga-umbigo-v20-2026-12-14/scripts/gerar_guarda.py",
 "c1f7574eddc5d24422c9aa9aa26203f600683641492bc90f449de5687b7bae04",
 {"ACESSORIO_EXTRA5","FOLHA_SUBSTR_RUINS4","FOLHA_TOKENS_RUINS4","DIRS_EXATAS20",
  "CHAVES","_sub_v19","avaliar_v20"},
 {"re":re,"math":math,"avaliar_v19":avaliar_v19,"CHAVES_V19":CHAVES_V19})
avaliar_v20=ns20["avaliar_v20"]; CHAVES_V20=ns20["CHAVES"]
# uniao dos tokens por-token conhecidos (v15-v20) p/ fechar token colado a digitos
TOKENS_CONHECIDOS=(set(ns15["ACESSORIO"])|set(ns16["ACESSORIO_EXTRA"])|
 set(ns17["ACESSORIO_EXTRA2"])|set(ns18["ACESSORIO_EXTRA3"])|
 set(ns19["ACESSORIO_EXTRA4"])|set(ns20["ACESSORIO_EXTRA5"]))

ns21=extrai(SCR/"barriga-umbigo-v21-2026-12-14/scripts/gerar_guarda.py",
 "4c7804dbedb49eb8e852a3b5d654572431fe56d120488cfc7d90b813d122e765",
 {"ACESSORIO_EXTRA6","FOLHA_SUBSTR_RUINS5","FOLHA_TOKENS_RUINS5","DIRS_EXATAS21",
  "CHAVES","_sub_v20","avaliar_v21"},
 {"re":re,"math":math,"avaliar_v20":avaliar_v20,"CHAVES_V20":CHAVES_V20,
  "TOKENS_CONHECIDOS":TOKENS_CONHECIDOS})
avaliar_v21=ns21["avaliar_v21"]; CHAVES_V21=ns21["CHAVES"]



ACESSORIO_EXTRA7={"chemise","babydoll","nightgown","yukata","kaftan","serape",
 "stole","muffler","cowl","sweatshirt","bikini","swimsuit",
 "caftan","pullover","playsuit","monokini","tankini","sleepwear","loungewear",
 "activewear","sportswear","outerwear","undergarment","nightdress","nightshirt",
 "housecoat","duster","smock","frock","muumuu","dashiki","agbada","kebaya",
 "ruana","mantle","petticoat","crinoline","hoopskirt","farthingale","bustle","pannier"}
FOLHA_SUBSTR_RUINS6=("substituida","substituido","retirada","retirado",
 "suspensa","suspenso","congelada","congelado","incompleta","incompleto",
 "pausada","pausado","engavetada","engavetado")
FOLHA_TOKENS_RUINS6={"superseded","replaced","withdrawn","retracted",
 "suspended","frozen","incomplete","unfinished","paused","shelved"}
# versoes EXATAS do teto v22: circulo sobe v22->v23 (v23 fechou regua
# estrita; v24 nasceu aberta no snapshot e bloqueia, nao e perseguida)
DIRS_EXATAS22={"unificado_dir":(r"corpo-unificado-v(\d+)-2026-12-14",11),
 "pelve_dir":(r"pelve-v(\d+)-2026-12-14",16),
 "circulo_dir":(r"circulo-preto-barriga-titjob-v(\d+)-2026-12-14",23)}
CHAVES=CHAVES_V21
def _sub_v21(m):
 sub={k:m[k] for k in CHAVES_V21}
 p=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v21-",str(m["folha_path"]))
 # basename v22 legitimo rebaixa p/ v21 so p/ reuso da regra v21; v21 velha
 # no basename NAO e rebaixada aqui (quem bloqueia e a regra v22 abaixo)
 p=re.sub(r"(?<![a-z0-9])v22(?![0-9])","v21",p)
 # teto circulo v23 rebaixa p/ v22 so p/ reuso; quem decide o teto e a v22
 for k in ("circulo_dir","circulo_dir_mais_nova_snapshot"):
  sub[k]=re.sub(r"-v23-","-v22-",str(sub[k]))
 sub["folha_path"]=p
 return sub
def avaliar_v22(m):
 if not isinstance(m,dict) or set(m)!=CHAVES: return "BLOQUEADO_SCHEMA",["chaves exatas v22"]
 mot=[]
 v,mot21=avaliar_v21(_sub_v21(m))
 if v=="BLOQUEADO": mot+=mot21
 for k,(pat,vexata) in DIRS_EXATAS22.items():
  nova=m[k+"_mais_nova_snapshot"]
  mm=re.fullmatch(pat,str(nova))
  if not mm or int(mm.group(1))!=vexata:
   mot.append(k+"_mais_nova_snapshot != versao exata do teto v"+str(vexata)
              +" (auto-declarada futura/velha nao decide)")
  elif m[k]!=nova:
   mot.append(k+" != mais nova do snapshot ("+str(nova)+")")
 if not re.fullmatch(r"barriga-umbigo-v22-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9._-]*\.png",str(m["folha_path"])):
  mot.append("folha fora de barriga-umbigo-v22/sheets/ ou basename oculto/invalido")
 else:
  base=str(m["folha_path"]).rsplit("/",1)[-1].lower()
  if any(s in base for s in FOLHA_SUBSTR_RUINS6):
   mot.append("folha com token substituida/retirada/suspensa/congelada/incompleta/pausada/engavetada")
  toks=[t for t in re.split(r"[^a-z0-9]+",base) if t]
  if any(t in FOLHA_TOKENS_RUINS6 for t in toks):
   mot.append("folha com token superseded/replaced/withdrawn/retracted/suspended/frozen/incomplete/unfinished/paused/shelved")
  # token EN ruim colado a digitos (rejected001) escapava das regras por token
  ruins_en=set(ns21["FOLHA_TOKENS_RUINS5"])|FOLHA_TOKENS_RUINS6
  if any(re.sub(r"\d+$","",t) in ruins_en and re.search(r"\d+$",t) for t in toks):
   mot.append("folha com token EN ruim colado a digitos rejected001/broken001")
  for mm in re.finditer(r"(?<![a-z0-9])v(\d+)(?![0-9])",base):
   if int(mm.group(1))!=22 or (len(mm.group(1))>1 and mm.group(1).startswith("0")):
    mot.append("folha com versao !=v22 ou zero-padded v"+mm.group(1)); break
 reais=m["nos_reais_glb"]; hide=m["hide"] if isinstance(m["hide"],list) else []
 if isinstance(reais,list):
  for n in reais:
   if n in hide or not isinstance(n,str): continue
   toks=[t for t in re.split(r"[^a-z0-9]+",n.lower()) if t]
   if any(t in ACESSORIO_EXTRA7 or t.rstrip("s") in ACESSORIO_EXTRA7 for t in toks):
    mot.append("acessorio/roupa por token (v22) fora do hide normativo: "+n)
   # token conhecido colado a digitos (clog001) escapava das regras por token
   for t in toks:
    stem=re.sub(r"\d+$","",t)
    if stem and stem!=t and (stem in TOKENS_CONHECIDOS|set(ns21["ACESSORIO_EXTRA6"])|ACESSORIO_EXTRA7
       or stem.rstrip("s") in TOKENS_CONHECIDOS|set(ns21["ACESSORIO_EXTRA6"])|ACESSORIO_EXTRA7):
     mot.append("acessorio/roupa token conhecido colado a digitos fora do hide normativo: "+n)
     break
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
  "folha_path":"barriga-umbigo-v22-2026-12-14/sheets/folha.png",
  "nos_glb_sha256":"a"*64,"folha_arquivo_sha256":"b"*64,"folha_declarada_sha256":"b"*64,
  "unificado_checkpoint_sha256":"1"*64,"pelve_checkpoint_sha256":"2"*64,
  "circulo_checkpoint_sha256":"3"*64,"base_glb_sha256":"4"*64,
  "nos_lista_sha256":lista_sha(["dress_001","panties_001","body_010"]),
  "unificado_dir":"corpo-unificado-v11-2026-12-14","pelve_dir":"pelve-v16-2026-12-14",
  "circulo_dir":"circulo-preto-barriga-titjob-v23-2026-12-14",
  "unificado_dir_mais_nova_snapshot":"corpo-unificado-v11-2026-12-14",
  "pelve_dir_mais_nova_snapshot":"pelve-v16-2026-12-14",
  "circulo_dir_mais_nova_snapshot":"circulo-preto-barriga-titjob-v23-2026-12-14"}
 m.update(kw); return m
def v21_de(m): return avaliar_v21(_sub_v21(m))[0]
def com_nos(extras):
 nos=["dress_001","panties_001","body_010"]+extras
 return caso(nos_reais_glb=nos,nos_lista_sha256=lista_sha(nos))
def folha(nome): return caso(folha_path="barriga-umbigo-v22-2026-12-14/sheets/"+nome)
casos={
 "valido_sem_dose":caso(),
 "valido_dose_lucas":caso(dose_decidida_lucas=True),
 "valido_folha_v22":folha("folha_v22.png"),
 "max_local_fronteira":caso(max_local=0.30),
 "base_aberta":caso(base_fechada=False),
 "dose_fora_trio":caso(dose="zX"),
 "hide_body010":caso(hide=["dress_001","panties_001","body_010"]),
 "furo_chemise_babydoll":com_nos(["torso_chemise_001","torso_babydoll_001"]),
 "furo_nightgown_yukata":com_nos(["torso_nightgown_001","torso_yukata_001"]),
 "furo_kaftan_serape":com_nos(["torso_kaftan_001","torso_serape_001"]),
 "furo_stole_muffler":com_nos(["torso_stole_001","torso_muffler_001"]),
 "furo_ruana_mantle":com_nos(["torso_ruana_001","torso_mantle_001"]),
 "furo_farthingale_bustle":com_nos(["torso_farthingale_001","torso_bustle_001"]),
 "furo_folha_substituida_retirada":folha("folha_substituida_retirada.png"),
 "furo_folha_suspensa_congelada":folha("folha_suspensa_congelada.png"),
 "furo_folha_incompleta_superseded":folha("folha_incompleta_superseded.png"),
 "furo_folha_replaced_withdrawn":folha("folha_replaced_withdrawn.png"),
 "furo_folha_token_en_colado_digitos":folha("folha_rejected001_broken001.png"),
 "furo_folha_v21_velha":folha("folha_v21.png"),
}
res={k:avaliar_v22(v)[0] for k,v in casos.items()}
res_v21={k:v21_de(v) for k,v in casos.items()}
assert res["valido_sem_dose"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE",res
assert res["valido_dose_lucas"]=="APTO_JULGAMENTO_LUCAS_PC_S25"
assert res["valido_folha_v22"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE",res
assert res["max_local_fronteira"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
furos=[k for k in casos if k.startswith("furo_")]
assert all(res[k]=="BLOQUEADO" for k in casos if k not in
 ("valido_sem_dose","valido_dose_lucas","valido_folha_v22","max_local_fronteira")),res
assert all(res_v21[k]!="BLOQUEADO" for k in furos),("furo nao provado na v21",res_v21)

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
 "motivos":[(uni["dir"]+" nao fechada na regua estrita (done=%s relatorio=%s manifesto=%s sheets=%d)"%(uni["done"],uni["relatorio"],uni["manifesto"],uni["sheets_png"]) if not uni["fechada"] else uni["dir"]+" fechada"),
            (pel["dir"]+" nao fechada na regua estrita (done=%s relatorio=%s manifesto=%s sheets=%d; folhas out/ nao fecham)"%(pel["done"],pel["relatorio"],pel["manifesto"],pel["sheets_png"]) if not pel["fechada"] else pel["dir"]+" fechada"),
            (circ["dir"]+" nao fechada na regua estrita (done=%s relatorio=%s manifesto=%s sheets=%d; anterior fechada nao decide)"%(circ["done"],circ["relatorio"],circ["manifesto"],circ["sheets_png"]) if not circ["fechada"] else circ["dir"]+" fechada na regua estrita, mas nao decide sozinha"),
            ("fila Godot ocupada no snapshot (%d processos reais via /proc); prioridades nao disputadas"%fila if fila else "fila livre"),
            "nenhum GLB vivo empilhado; dose zD/zM/zE e D2 nao presumidas"],
 "avaliar_v22_casos":res,"avaliar_v21_nos_mesmos_casos":res_v21,
 "casos_total":len(casos),"furos_v21_fechados":furos,
 "dose_decidida":False,"d2_decidida":False,"render_novo":"nenhum"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(guarda,indent=1,ensure_ascii=False)+"\n")
contrato={"clausula":CLAUSE,
 "frente":"barriga-umbigo-v22 guarda offline (scratch sem integracao/commit/push; ROSE/Hibana 0.0.10 NAO 0.2)",
 "base_v21_contrato_sha256":"a56185424c6b793e9097179729762dc2330e3527f261844016cb07fa5575981f",
 "guarda":guarda,
 "protocolo_quando_base_fechar_e_fila_livre":[
  "conferir DONE+RELATORIO+MANIFESTO conferivel+folha sheets/ propria (hash integral) das versoes mais novas de unificado, pelve E circulo; GLB unico declarado por sha256; fila Godot livre via /proc (um Godot/projeto)",
  "declarar unificado_dir/pelve_dir/circulo_dir == *_mais_nova_snapshot == versoes EXATAS do snapshot da guarda (v11/v16/v23; velha fechada, futura inventada ou base nova legitima fora do snapshot nao decide nesta versao - nova guarda atualiza o teto); identidade GLB/base/checkpoints/folha/nos_lista todos distintos, nos_glb==candidato",
  "ler nos reais do GLB candidato; nos_lista_sha256 == sha da lista canonica; hide == dress_001*/panties_001* reais (ambos presentes), nunca body_010*; exatamente um body_010; visivel na allowlist COM fronteira e sem token acessorio/roupa v15+v16+v17+v18+v19+v20+v21+v22 nem token conhecido colado a digitos (fail-closed p/ preflight revisar contra o observado); DIAG rotulado separado",
  "conferir circulo preto ANTES (checkpoint da frente circulo mais nova fechada amarrado por sha+dir); nao presumir sobrevivencia nem usar versao velha se houver mais nova",
  "RE-MEDIR trio zD/zM/zE sem transplantar zM: arco y1,10/1,14/1,18/1,22/1,24 em (0,30]mm sem bool, minimo/deficit/pinca em [0,01,30] e <=max(arco), disp domo H16/pelve 0,0, gap em [-10,0] sem positivo, max_local em [0,001,0,30] e materiais em (0,0,30], px base/titjob em [50,20000] com razao <=4x, flips int 0",
  "folha nova exatamente em barriga-umbigo-v22-2026-12-14/sheets/ basename visivel sem token referencia/copia/old/anterior/velha/previa/original/exemplo/sample/mock/rascunho/draft/template/prototipo/stale/obsoleta/ref/prev/arquivada/descartada/provisoria/temporaria/intermediaria/preliminar/temp/wip/expirada/vencida/sucateada/inutil/lixo/trash/junk/scrap/rejeitada/reprovada/quebrada/corrompida/invalida/cancelada/abandonada/duplicada/substituida/retirada/suspensa/congelada/incompleta/rejected/failed/broken/garbage/superseded/replaced/withdrawn nem token EN ruim colado a digitos e sem versao !=v22 ou zero-padded, sem roupa, V30 lado a lado mesma pose ou sem equivalente direto; perfil normativo com casaco enquanto D2 aberta",
  "avaliar_v22 schema exato; dose so com decisao Lucas; Lucas/PC/S25 portao final"]}
(BASE/"receita_contrato_v22.json").write_text(json.dumps(contrato,indent=1,ensure_ascii=False)+"\n")
print(guarda["decisao"],"fila",fila,"casos",len(casos),res)
