#!/usr/bin/env python3
"""02_guarda v24: snapshot unico unificado/pelve/circulo/fila + avaliar_v24.
Teto sobe so p/ versao mais nova entao fechada no snapshot (circulo-v25
fechada; v26 aberta nao perseguida; unificado-v11/pelve-v16 abertas).
Base nao fechada/fila ocupada => sem re-medicao/render/empilhar (prioridades
nadegas/perna/bracos/maos/rosto/circulo nao disputadas). Dose/D2 nao
presumidas, zM nao transplantado. Correcao Lucas 17:25: vista legivel sem
roupa, casaco oculto/afastado da barriga (excecao Lucas rotulada; hide
normativo so dress_001*+panties_001*, nunca body_010* normativo), camera
frontal+perfil, referencia V30 ou sem equivalente direto, render que nao
mostra a parte nao conta. Fecha furos provados do avaliar_v23 (schema sem
vista legivel, folha v23 velha, token kilt/djellaba/kandura/guayabera/
lungi/dhoti, folha aposentada/encerrada/descontinuada/inativa/retired/
discontinued, token EN novo colado a digitos)."""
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

ns22=extrai(SCR/"barriga-umbigo-v22-2026-12-14/scripts/gerar_guarda.py",
 "76793ffb0f430957e76be1f851a005f9a73694fe2d8e9171e8f0d17b044c5692",
 {"ACESSORIO_EXTRA7","FOLHA_SUBSTR_RUINS6","FOLHA_TOKENS_RUINS6","DIRS_EXATAS22",
  "CHAVES","_sub_v21","avaliar_v22"},
 {"re":re,"math":math,"avaliar_v21":avaliar_v21,"CHAVES_V21":CHAVES_V21,
  "TOKENS_CONHECIDOS":TOKENS_CONHECIDOS,"ns21":ns21})
avaliar_v22=ns22["avaliar_v22"]; CHAVES_V22=ns22["CHAVES"]

ns23=extrai(SCR/"barriga-umbigo-v23-2026-12-14/scripts/gerar_guarda.py",
 "f69c1e1d60a698a2b16022d9715e6da3058510c6a2e2d9825338b05ee77d5676",
 {"ACESSORIO_EXTRA8","FOLHA_SUBSTR_RUINS7","FOLHA_TOKENS_RUINS7","DIRS_EXATAS23",
  "CHAVES","_sub_v22","avaliar_v23"},
 {"re":re,"math":math,"avaliar_v22":avaliar_v22,"CHAVES_V22":CHAVES_V22,
  "TOKENS_CONHECIDOS":TOKENS_CONHECIDOS,"ns21":ns21,"ns22":ns22})
avaliar_v23=ns23["avaliar_v23"]; CHAVES_V23=ns23["CHAVES"]

ACESSORIO_EXTRA9={"kilt","djellaba","kandura","guayabera","lungi","dhoti",
 "agbada","burnoose","burnous","galabeya","dishdasha","thawb","bisht",
 "mishlah","farwa","sadri","bandhgala","achkan","pathani","churidar",
 "mundu","veshti","panche","pareo","lavalava","tupenu","kanga","kitenge",
 "babariga","isiagu","etibo","haik","melhfa","deraa","takchita","batik",
 "songket","barong","balintawak","kimona","sinh","sabai","sampot","krama",
 "longyi","htamein","terno"}
FOLHA_SUBSTR_RUINS8=("aposentada","aposentado","encerrada","encerrado",
 "descontinuada","descontinuado","inativa","inativo","desativada","desativado")
FOLHA_TOKENS_RUINS8={"retired","discontinued","inactive","defunct",
 "ineffective","disused","unusable"}
# versoes EXATAS do teto v24: circulo sobe v24->v25 (v25 fechou regua
# estrita; v26 nasceu aberta no snapshot e bloqueia, nao e perseguida)
DIRS_EXATAS24={"unificado_dir":(r"corpo-unificado-v(\d+)-2026-12-14",11),
 "pelve_dir":(r"pelve-v(\d+)-2026-12-14",16),
 "circulo_dir":(r"circulo-preto-barriga-titjob-v(\d+)-2026-12-14",25)}
# correcao Lucas 17:25: vista legivel entra no schema (v23 nao tinha campo
# nenhum p/ isto: casaco cobrindo a barriga, so frontal, render sem a parte
# e sem referencia/sem-equivalente decidiam na v23)
VISTA_CHAVES={"vista_sem_roupa","vista_casaco_oculto_ou_afastado_barriga",
 "vista_excecao_casaco_rotulada_lucas","vista_cameras",
 "vista_barriga_umbigo_visivel","vista_referencia"}
CHAVES=CHAVES_V23|VISTA_CHAVES
def _sub_v23(m):
 sub={k:m[k] for k in CHAVES_V23}
 p=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v23-",str(m["folha_path"]))
 # basename v24 legitimo rebaixa p/ v23 so p/ reuso da regra v23; v23 velha
 # no basename NAO e rebaixada aqui (quem bloqueia e a regra v24 abaixo)
 p=re.sub(r"(?<![a-z0-9])v24(?![0-9])","v23",p)
 # teto circulo v25 rebaixa p/ v24 so p/ reuso; quem decide o teto e a v24
 for k in ("circulo_dir","circulo_dir_mais_nova_snapshot"):
  sub[k]=re.sub(r"-v25-","-v24-",str(sub[k]))
 sub["folha_path"]=p
 return sub
def avaliar_v24(m):
 if not isinstance(m,dict) or set(m)!=CHAVES: return "BLOQUEADO_SCHEMA",["chaves exatas v24 (inclui vista legivel Lucas 17:25)"]
 mot=[]
 v,mot23=avaliar_v23(_sub_v23(m))
 if v=="BLOQUEADO": mot+=mot23
 for k,(pat,vexata) in DIRS_EXATAS24.items():
  nova=m[k+"_mais_nova_snapshot"]
  mm=re.fullmatch(pat,str(nova))
  if not mm or int(mm.group(1))!=vexata:
   mot.append(k+"_mais_nova_snapshot != versao exata do teto v"+str(vexata)
              +" (auto-declarada futura/velha nao decide)")
  elif m[k]!=nova:
   mot.append(k+" != mais nova do snapshot ("+str(nova)+")")
 # vista legivel (Lucas 17:25): sem roupa, casaco oculto/afastado da barriga
 # como excecao rotulada (hide normativo segue dress_001*+panties_001*,
 # nunca body_010* normativo), frontal+perfil, parte visivel no render
 # (render que nao mostra a parte nao conta), referencia ou sem equivalente
 if m["vista_sem_roupa"] is not True:
  mot.append("vista legivel nao declarada sem roupa (Lucas 17:25)")
 if m["vista_casaco_oculto_ou_afastado_barriga"] is not True:
  mot.append("casaco nao oculto/afastado da barriga na vista legivel (Lucas 17:25; perfil com casaco cobrindo nao conta)")
 if m["vista_excecao_casaco_rotulada_lucas"] is not True:
  mot.append("excecao do casaco oculto sem rotulo Lucas (hide normativo so dress_001*+panties_001*, nunca body_010* normativo)")
 cams=m["vista_cameras"]
 if not isinstance(cams,list) or sorted(cams)!=["frontal","perfil"]:
  mot.append("vista legivel exige camera frontal E perfil (Lucas 17:25)")
 if m["vista_barriga_umbigo_visivel"] is not True:
  mot.append("render nao mostra barriga/umbigo: nao conta (Lucas 17:25)")
 if m["vista_referencia"] not in ("V30_lado_a_lado_mesma_pose","sem_equivalente_direto"):
  mot.append("vista sem referencia V30 lado a lado nem declaracao sem equivalente direto")
 if not re.fullmatch(r"barriga-umbigo-v24-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9._-]*\.png",str(m["folha_path"])):
  mot.append("folha fora de barriga-umbigo-v24/sheets/ ou basename oculto/invalido")
 else:
  base=str(m["folha_path"]).rsplit("/",1)[-1].lower()
  if any(s in base for s in FOLHA_SUBSTR_RUINS8):
   mot.append("folha com token aposentada/encerrada/descontinuada/inativa/desativada")
  toks=[t for t in re.split(r"[^a-z0-9]+",base) if t]
  if any(t in FOLHA_TOKENS_RUINS8 for t in toks):
   mot.append("folha com token retired/discontinued/inactive/defunct/ineffective/disused/unusable")
  # token EN novo colado a digitos (retired001) escapava: uniao v23 nao o tinha
  ruins_en=(set(ns22["FOLHA_TOKENS_RUINS6"])|set(ns23["FOLHA_TOKENS_RUINS7"])
            |FOLHA_TOKENS_RUINS8)
  if any(re.sub(r"\d+$","",t) in ruins_en and re.search(r"\d+$",t) for t in toks):
   mot.append("folha com token EN ruim colado a digitos retired001/discontinued001")
  for mm in re.finditer(r"(?<![a-z0-9])v(\d+)(?![0-9])",base):
   if int(mm.group(1))!=24 or (len(mm.group(1))>1 and mm.group(1).startswith("0")):
    mot.append("folha com versao !=v24 ou zero-padded v"+mm.group(1)); break
 reais=m["nos_reais_glb"]; hide=m["hide"] if isinstance(m["hide"],list) else []
 if isinstance(reais,list):
  for n in reais:
   if n in hide or not isinstance(n,str): continue
   toks=[t for t in re.split(r"[^a-z0-9]+",n.lower()) if t]
   if any(t in ACESSORIO_EXTRA9 or t.rstrip("s") in ACESSORIO_EXTRA9 for t in toks):
    mot.append("acessorio/roupa por token (v24) fora do hide normativo: "+n)
   # token conhecido colado a digitos (kilt001) escapava das regras por token
   for t in toks:
    stem=re.sub(r"\d+$","",t)
    if stem and stem!=t and (stem in TOKENS_CONHECIDOS|set(ns21["ACESSORIO_EXTRA6"])|set(ns22["ACESSORIO_EXTRA7"])|set(ns23["ACESSORIO_EXTRA8"])|ACESSORIO_EXTRA9
       or stem.rstrip("s") in TOKENS_CONHECIDOS|set(ns21["ACESSORIO_EXTRA6"])|set(ns22["ACESSORIO_EXTRA7"])|set(ns23["ACESSORIO_EXTRA8"])|ACESSORIO_EXTRA9):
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
  "folha_path":"barriga-umbigo-v24-2026-12-14/sheets/folha.png",
  "nos_glb_sha256":"a"*64,"folha_arquivo_sha256":"b"*64,"folha_declarada_sha256":"b"*64,
  "unificado_checkpoint_sha256":"1"*64,"pelve_checkpoint_sha256":"2"*64,
  "circulo_checkpoint_sha256":"3"*64,"base_glb_sha256":"4"*64,
  "nos_lista_sha256":lista_sha(["dress_001","panties_001","body_010"]),
  "unificado_dir":"corpo-unificado-v11-2026-12-14","pelve_dir":"pelve-v16-2026-12-14",
  "circulo_dir":"circulo-preto-barriga-titjob-v25-2026-12-14",
  "unificado_dir_mais_nova_snapshot":"corpo-unificado-v11-2026-12-14",
  "pelve_dir_mais_nova_snapshot":"pelve-v16-2026-12-14",
  "circulo_dir_mais_nova_snapshot":"circulo-preto-barriga-titjob-v25-2026-12-14",
  "vista_sem_roupa":True,"vista_casaco_oculto_ou_afastado_barriga":True,
  "vista_excecao_casaco_rotulada_lucas":True,"vista_cameras":["frontal","perfil"],
  "vista_barriga_umbigo_visivel":True,"vista_referencia":"sem_equivalente_direto"}
 m.update(kw); return m
def v23_de(m): return avaliar_v23(_sub_v23(m))[0]
def com_nos(extras):
 nos=["dress_001","panties_001","body_010"]+extras
 return caso(nos_reais_glb=nos,nos_lista_sha256=lista_sha(nos))
def folha(nome): return caso(folha_path="barriga-umbigo-v24-2026-12-14/sheets/"+nome)
casos={
 "valido_sem_dose":caso(),
 "valido_dose_lucas":caso(dose_decidida_lucas=True),
 "valido_folha_v24":folha("folha_v24.png"),
 "valido_vista_referencia_v30":caso(vista_referencia="V30_lado_a_lado_mesma_pose"),
 "max_local_fronteira":caso(max_local=0.30),
 "base_aberta":caso(base_fechada=False),
 "dose_fora_trio":caso(dose="zX"),
 "hide_body010":caso(hide=["dress_001","panties_001","body_010"]),
 "furo_casaco_cobrindo_barriga":caso(vista_casaco_oculto_ou_afastado_barriga=False),
 "furo_excecao_casaco_sem_rotulo":caso(vista_excecao_casaco_rotulada_lucas=False),
 "furo_sem_vista_perfil":caso(vista_cameras=["frontal"]),
 "furo_sem_vista_frontal":caso(vista_cameras=["perfil"]),
 "furo_render_nao_mostra_parte":caso(vista_barriga_umbigo_visivel=False),
 "furo_sem_referencia_nem_sem_equivalente":caso(vista_referencia="nenhuma"),
 "furo_vista_com_roupa":caso(vista_sem_roupa=False),
 "furo_kilt_djellaba":com_nos(["torso_kilt_001","torso_djellaba_001"]),
 "furo_kandura_guayabera":com_nos(["torso_kandura_001","torso_guayabera_001"]),
 "furo_lungi_dhoti":com_nos(["torso_lungi_001","torso_dhoti_001"]),
 "furo_folha_aposentada_encerrada":folha("folha_aposentada_encerrada.png"),
 "furo_folha_descontinuada_inativa":folha("folha_descontinuada_inativa.png"),
 "furo_folha_retired_discontinued":folha("folha_retired_discontinued.png"),
 "furo_folha_token_en_novo_colado_digitos":folha("folha_retired001_discontinued001.png"),
 "furo_folha_v23_velha":folha("folha_v23.png"),
}
res={k:avaliar_v24(v)[0] for k,v in casos.items()}
res_v23={k:v23_de(v) for k,v in casos.items()}
assert res["valido_sem_dose"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE",res
assert res["valido_dose_lucas"]=="APTO_JULGAMENTO_LUCAS_PC_S25"
assert res["valido_folha_v24"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE",res
assert res["valido_vista_referencia_v30"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE",res
assert res["max_local_fronteira"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
furos=[k for k in casos if k.startswith("furo_")]
assert all(res[k]=="BLOQUEADO" for k in casos if k not in
 ("valido_sem_dose","valido_dose_lucas","valido_folha_v24",
  "valido_vista_referencia_v30","max_local_fronteira")),res
assert all(res_v23[k]!="BLOQUEADO" for k in furos),("furo nao provado na v23",res_v23)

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
            "nenhum GLB vivo empilhado; dose zD/zM/zE e D2 nao presumidas",
            "correcao Lucas 17:25: vista legivel sem roupa casaco oculto/afastado da barriga excecao rotulada frontal+perfil referencia/sem equivalente; render que nao mostra a parte nao conta"],
 "avaliar_v24_casos":res,"avaliar_v23_nos_mesmos_casos":res_v23,
 "casos_total":len(casos),"furos_v23_fechados":furos,
 "dose_decidida":False,"d2_decidida":False,"render_novo":"nenhum"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(guarda,indent=1,ensure_ascii=False)+"\n")
contrato={"clausula":CLAUSE,
 "frente":"barriga-umbigo-v24 guarda offline (scratch sem integracao/commit/push; ROSE/Hibana 0.0.10 NAO 0.2)",
 "base_v23_contrato_sha256":"ae1f3440d030a456e68d0d2a0531f66f1e4f210e01e934a1d62dfc5e012d35f1",
 "guarda":guarda,
 "protocolo_quando_base_fechar_e_fila_livre":[
  "conferir DONE+RELATORIO+MANIFESTO conferivel+folha sheets/ propria (hash integral) das versoes mais novas de unificado, pelve E circulo; GLB unico declarado por sha256; fila Godot livre via /proc (um Godot/projeto)",
  "declarar unificado_dir/pelve_dir/circulo_dir == *_mais_nova_snapshot == versoes EXATAS do snapshot da guarda (v11/v16/v25; velha fechada, futura inventada ou base nova legitima fora do snapshot nao decide nesta versao - nova guarda atualiza o teto); identidade GLB/base/checkpoints/folha/nos_lista todos distintos, nos_glb==candidato",
  "ler nos reais do GLB candidato; nos_lista_sha256 == sha da lista canonica; hide == dress_001*/panties_001* reais (ambos presentes), nunca body_010* normativo; exatamente um body_010; visivel na allowlist COM fronteira e sem token acessorio/roupa v15-v24 nem token conhecido colado a digitos (fail-closed p/ preflight revisar contra o observado); casaco oculto/afastado so como excecao Lucas rotulada na vista legivel, DIAG rotulado separado",
  "conferir circulo preto ANTES (checkpoint da frente circulo mais nova fechada amarrado por sha+dir); nao presumir sobrevivencia nem usar versao velha se houver mais nova",
  "RE-MEDIR trio zD/zM/zE sem transplantar zM: arco y1,10/1,14/1,18/1,22/1,24 em (0,30]mm sem bool, minimo/deficit/pinca em [0,01,30] e <=max(arco), disp domo H16/pelve 0,0, gap em [-10,0] sem positivo, max_local em [0,001,0,30] e materiais em (0,0,30], px base/titjob em [50,20000] com razao <=4x, flips int 0",
  "folha nova exatamente em barriga-umbigo-v24-2026-12-14/sheets/ basename visivel sem token referencia/copia/old/anterior/velha/previa/original/exemplo/sample/mock/rascunho/draft/template/prototipo/stale/obsoleta/ref/prev/arquivada/descartada/provisoria/temporaria/intermediaria/preliminar/temp/wip/expirada/vencida/sucateada/inutil/lixo/trash/junk/scrap/rejeitada/reprovada/quebrada/corrompida/invalida/cancelada/abandonada/duplicada/substituida/retirada/suspensa/congelada/incompleta/revogada/anulada/historica/legada/aposentada/encerrada/descontinuada/inativa/rejected/failed/broken/garbage/superseded/replaced/withdrawn/void/revoked/retired/discontinued nem token EN ruim colado a digitos e sem versao !=v24 ou zero-padded",
  "vista legivel Lucas 17:25 na folha: SEM ROUPA, casaco oculto ou afastado da barriga (excecao Lucas rotulada; perfil com casaco cobrindo a barriga nao conta como vista legivel), camera frontal E perfil mostrando barriga/umbigo (render que nao mostra a parte nao conta), V30 lado a lado mesma pose/enquadramento ou declarar sem equivalente direto; schema vista_* do avaliar_v24",
  "avaliar_v24 schema exato; dose so com decisao Lucas; Lucas/PC/S25 portao final"]}
(BASE/"receita_contrato_v24.json").write_text(json.dumps(contrato,indent=1,ensure_ascii=False)+"\n")
print(guarda["decisao"],"fila",fila,"casos",len(casos),res)
