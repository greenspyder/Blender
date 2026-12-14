#!/usr/bin/env python3
"""02_guarda v14: snapshot unificado/pelve/circulo/fila + avaliar_v14 fail-closed.
Base nao fechada/fila ocupada => sem re-medicao/render/empilhar. Dose/D2 nao presumidas.
Fecha furos provados do avaliar_v13 (denylist de roupa/generico/segundo corpo,
lista de nos solta, folha v13/futura/referencia, identidade cruzada base/folha=GLB,
px0, arco negativo, minimo/deficit/pinca negativos). Licoes circulo-v17."""
import ast, hashlib, json, math, re, subprocess
from pathlib import Path
BASE=Path(__file__).resolve().parent.parent; SCR=BASE.parent
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def snapshot(nome):
 d=SCR/nome; ck=d/"checkpoint.json"
 sheets=(len(list((d/"sheets").glob("*.png"))) if (d/"sheets").is_dir() else 0)
 info={"dir":nome,"done":(d/"DONE").is_file(),"relatorio":bool(list(d.glob("RELATORIO*.md"))),
  "sheets_png":sheets,
  "folhas_out_herdadas_png":(len(list((d/"out").glob("folha*.png"))) if (d/"out").is_dir() else 0)}
 if ck.is_file():
  j=json.loads(ck.read_text()); info.update(checkpoint_sha256=sha(ck),
   current_step=j.get("current_step"),status=j.get("status"),
   completed=sorted((j.get("completed") or {}).keys()))
 for f in ("receita.json","BRIEF.json"):
  if (d/f).is_file(): info[f+"_sha256"]=sha(d/f)
 info["fechada"]=bool(info["done"] and info["relatorio"] and sheets>0)
 return info
def fila_godot():
 out=subprocess.run(["ps","-eo","args="],capture_output=True,text=True).stdout
 n=0
 for ln in out.splitlines():
  if "Godot_v" in ln and "--script" in ln and "timeout" not in ln and "xvfb" not in ln and "bash" not in ln.split()[0]:
   n+=1
 return n

# avaliar v11+v12+v13 reais extraidos por AST das fontes hash-conferidas (sem executar scripts)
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
avaliar_v13=ns13["avaliar_v13"]; CHAVES_V13=ns13["CHAVES"]

# allowlist de nos visiveis (licao circulo-v17: denylist nunca fecha "sem roupa")
HASTES_OK=("body_010","hair","cabelo","eye","olho","iris","pupil","teeth","tooth","dente",
 "tongue","lingua","mouth","boca","lip","labio","nipple","bico","areola","pelvis","pelve",
 "vagina","anus","breast","peito","head","cabeca","face","rosto","arm_","braco","leg_",
 "perna","hand_","mao","foot_","pe_","spine","bone","armature","root","skeleton",
 "esqueleto","skin","pele","torso","tronco","neck","pescoco","shoulder","ombro","hip",
 "quadril","thigh","coxa","shin","canela","finger","dedo","toe","ear","orelha","nose",
 "nariz","brow","sobrancelha","lash","cilio","navel","umbigo","belly","barriga","butt",
 "bunda","glute","penis","testicle","scrotum")
ROUPA_EXTRA=("outfit","garment","blouse","blusa","camisola","pijama","robe","kimono",
 "maio","swim","apron","avental","towel","toalha","blanket","cobertor","cape","capa",
 "hood","capuz","sock","boot","bota","sandal","vest_","regata","cropped","legging",
 "jeans","denim","leather","couro","corset","espartilho","harness","coleira","choker")
FOLHAS_REFERENCIA={"folha_v2_referencia.png","folha_decisao_v9.png",
 "folha_8poses_v9.png","folha_zoom_material_v9.png"}
CHAVES=CHAVES_V13|{"nos_lista_sha256"}
def lista_sha(reais):
 return hashlib.sha256(json.dumps(sorted(reais),ensure_ascii=False,
  separators=(",",":")).encode()).hexdigest()
def avaliar_v14(m):
 if not isinstance(m,dict) or set(m)!=CHAVES: return "BLOQUEADO_SCHEMA",["chaves exatas v14"]
 mot=[]
 sub={k:m[k] for k in CHAVES_V13}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v13-",str(m["folha_path"]))
 v,mot13=avaliar_v13(sub)
 if v=="BLOQUEADO": mot+=mot13
 if not re.fullmatch(r"barriga-umbigo-v14-2026-12-14/sheets/[A-Za-z0-9._-]+\.png",str(m["folha_path"])):
  mot.append("folha fora de barriga-umbigo-v14/sheets/ (velha/futura nao decide)")
 elif str(m["folha_path"]).rsplit("/",1)[-1] in FOLHAS_REFERENCIA:
  mot.append("folha com nome de referencia renomeada")
 if m["base_glb_sha256"]==m["glb_sha256"]:
  mot.append("base_glb == candidato (sem patch/base nova provada)")
 ids={m["glb_sha256"],m["base_glb_sha256"],m["unificado_checkpoint_sha256"],
      m["pelve_checkpoint_sha256"],m["circulo_checkpoint_sha256"]}
 if m["folha_arquivo_sha256"] in ids:
  mot.append("folha confundida com GLB/checkpoint (identidade cruzada)")
 reais=m["nos_reais_glb"]; hide=m["hide"] if isinstance(m["hide"],list) else []
 if not re.fullmatch(r"[0-9a-f]{64}",str(m["nos_lista_sha256"])):
  mot.append("nos_lista_sha256 sha256")
 elif isinstance(reais,list) and all(isinstance(n,str) for n in reais) \
      and m["nos_lista_sha256"]!=lista_sha(reais):
  mot.append("lista de nos != registro de extracao (subset solto)")
 if isinstance(reais,list):
  corpos=[n for n in reais if str(n).lower().startswith("body")]
  if corpos!=["body_010"]:
   mot.append("exatamente um body_010 canonico (segundo/duplicado bloqueia): "+str(corpos))
  for n in reais:
   if n in hide: continue
   ln=str(n).lower()
   if any(t in ln for t in ROUPA_EXTRA):
    mot.append("roupa sinonimo fora do hide normativo: "+str(n))
   elif not ln.startswith(HASTES_OK):
    mot.append("no visivel fora da allowlist (generico/desconhecido fail-closed): "+str(n))
 for k in ("px_umbigo_base","px_umbigo_titjob"):
  if isinstance(m[k],int) and not isinstance(m[k],bool) and m[k]<=0:
   mot.append(k+" <=0 (umbigo nao provado no render)")
 arco=m["arco_z_centro_mm"]
 if isinstance(arco,dict) and any(isinstance(v,(int,float)) and not isinstance(v,bool) and v<=0
                                  for v in arco.values()):
  mot.append("arco z_centro <=0 (barriga nao provada)")
 for k in ("minimo_local_mm","deficit_corda_mm","pinca_mm"):
  if isinstance(m[k],(int,float)) and not isinstance(m[k],bool) and m[k]<0:
   mot.append(k+" negativo (sinal da medida invertido)")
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
  "folha_path":"barriga-umbigo-v14-2026-12-14/sheets/folha.png",
  "nos_glb_sha256":"a"*64,"folha_arquivo_sha256":"b"*64,"folha_declarada_sha256":"b"*64,
  "unificado_checkpoint_sha256":"1"*64,"pelve_checkpoint_sha256":"2"*64,
  "circulo_checkpoint_sha256":"3"*64,"base_glb_sha256":"4"*64,
  "nos_lista_sha256":lista_sha(["dress_001","panties_001","body_010"])}
 m.update(kw); return m
def v13_de(m):
 sub={k:m[k] for k in CHAVES_V13}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v13-",str(m["folha_path"]))
 return avaliar_v13(sub)[0]
casos={
 "valido_sem_dose":caso(),
 "valido_dose_lucas":caso(dose_decidida_lucas=True),
 "max_local_fronteira":caso(max_local=0.30),
 "base_aberta":caso(base_fechada=False),
 "dose_fora_trio":caso(dose="zX"),
 "hide_body010":caso(hide=["dress_001","panties_001","body_010"]),
 "furo_outfit_visivel":caso(nos_reais_glb=["dress_001","panties_001","body_010","outfit_001"],
   nos_lista_sha256=lista_sha(["dress_001","panties_001","body_010","outfit_001"])),
 "furo_generico_mesh":caso(nos_reais_glb=["dress_001","panties_001","body_010","mesh_002"],
   nos_lista_sha256=lista_sha(["dress_001","panties_001","body_010","mesh_002"])),
 "furo_segundo_corpo":caso(nos_reais_glb=["dress_001","panties_001","body_010","body_011"],
   nos_lista_sha256=lista_sha(["dress_001","panties_001","body_010","body_011"])),
 "furo_corpo_duplicado":caso(nos_reais_glb=["dress_001","panties_001","body_010","body_010.001"],
   nos_lista_sha256=lista_sha(["dress_001","panties_001","body_010","body_010.001"])),
 "furo_nos_lista_subset":caso(
   nos_lista_sha256=lista_sha(["dress_001","dress_002","panties_001","body_010"])),
 "furo_folha_v13":caso(folha_path="barriga-umbigo-v13-2026-12-14/sheets/folha.png"),
 "furo_folha_futura":caso(folha_path="barriga-umbigo-v99-2026-12-14/sheets/folha.png"),
 "furo_folha_referencia":caso(folha_path="barriga-umbigo-v14-2026-12-14/sheets/folha_v2_referencia.png"),
 "furo_base_igual_glb":caso(base_glb_sha256="a"*64),
 "furo_folha_igual_glb":caso(folha_arquivo_sha256="a"*64,folha_declarada_sha256="a"*64),
 "furo_px_zero":caso(px_umbigo_base=0),
 "furo_arco_negativo":caso(arco_z_centro_mm={"y1.10":-1.0,"y1.14":2.0,"y1.18":3.0,"y1.22":2.0,"y1.24":1.0}),
 "furo_sinais_negativos":caso(minimo_local_mm=-0.7,deficit_corda_mm=-1.3,pinca_mm=-0.6),
}
res={k:avaliar_v14(v)[0] for k,v in casos.items()}
res_v13={k:v13_de(v) for k,v in casos.items()}
assert res["valido_sem_dose"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
assert res["valido_dose_lucas"]=="APTO_JULGAMENTO_LUCAS_PC_S25"
assert res["max_local_fronteira"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
furos=[k for k in casos if k.startswith("furo_")]
assert all(res[k]=="BLOQUEADO" for k in casos if k not in
 ("valido_sem_dose","valido_dose_lucas","max_local_fronteira")),res
assert all(res_v13[k]!="BLOQUEADO" for k in furos),("furo nao provado na v13",res_v13)

uni=snapshot("corpo-unificado-v11-2026-12-14"); pel=snapshot("pelve-v15-2026-12-14")
pel14=snapshot("pelve-v14-2026-12-14"); circ17=snapshot("circulo-preto-barriga-titjob-v17-2026-12-14")
def _ver(n): return int(re.search(r"-v(\d+)-",n).group(1))
dirs_uni=sorted((p.name for p in SCR.glob("corpo-unificado-v*-2026-12-14")),key=_ver)
dirs_pel=sorted((p.name for p in SCR.glob("pelve-v*-2026-12-14")),key=_ver)
fila=fila_godot()
base_ok=bool(uni["fechada"] and pel["fechada"]
 and dirs_uni[-1:]==["corpo-unificado-v11-2026-12-14"]
 and dirs_pel[-1:]==["pelve-v15-2026-12-14"])
guarda={"clausula":CLAUSE,
 "snapshot":{"unificado_v11":uni,"pelve_v15":pel,"pelve_v14_fechada_referencia":pel14,
  "circulo_v17_fechada":circ17,
  "dirs_unificado_observados":dirs_uni,"dirs_pelve_observados":dirs_pel},
 "fila_godot_processos_reais_snapshot":fila,
 "base_fechada_para_re_medir":base_ok,
 "decisao":"RE_MEDIR_TRIO" if (base_ok and fila==0) else "OFFLINE_GUARDA_SEM_RE_MEDICAO_RENDER_EMPILHAR",
 "motivos":[("unificado v11 aberta: sem DONE/RELATORIO/folha sheets" if not uni["fechada"] else "unificado fechado"),
            ("pelve v15 aberta: sem DONE/RELATORIO/folha sheets (folhas out/ herdadas v14 nao fecham)" if not pel["fechada"] else "pelve fechada"),
            ("fila Godot ocupada no snapshot (%d processos reais); prioridades nao disputadas"%fila if fila else "fila livre"),
            "nenhum GLB vivo empilhado; dose zD/zM/zE e D2 nao presumidas"],
 "avaliar_v14_casos":res,"avaliar_v13_nos_mesmos_casos":res_v13,
 "casos_total":len(casos),"furos_v13_fechados":furos,
 "dose_decidida":False,"d2_decidida":False,"render_novo":"nenhum"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(guarda,indent=1,ensure_ascii=False)+"\n")
contrato={"clausula":CLAUSE,"frente":"barriga-umbigo-v14 guarda offline (scratch sem integracao/commit/push; ROSE/Hibana 0.0.10 NAO 0.2)",
 "base_v13_contrato_sha256":"11cddd2ae2d5e3b1bd3b6e36f92e19b4a2f9e14ba9e47c3b77db44deb54e934f",
 "guarda":guarda,
 "protocolo_quando_base_fechar_e_fila_livre":[
  "conferir DONE+RELATORIO+manifesto+folha sheets/ (hash integral) de unificado e pelve novas (versoes mais novas observadas); GLB unico declarado por sha256; fila Godot livre",
  "identidade: unificado/pelve/circulo checkpoint sha256 distintos e != GLB; base_glb_sha256 != candidato; folha sha != GLB/base/checkpoints; nos_glb_sha256==glb candidato",
  "ler nos reais do GLB candidato; nos_lista_sha256 == sha da lista canonica declarada; hide == dress_001*/panties_001* reais (ambos presentes), nunca body_010*; exatamente um body_010; todo no visivel na allowlist (generico/sinonimo de roupa bloqueia, fail-closed p/ preflight revisar contra o observado); DIAG rotulado separado",
  "conferir circulo preto ANTES (checkpoint da frente circulo fechada amarrado por sha); nao presumir sobrevivencia",
  "RE-MEDIR trio zD/zM/zE sem transplantar zM: arco y1,10/1,14/1,18/1,22/1,24 >0 sem bool, minimo/deficit/pinca >=0, disp domo H16/pelve 0,0, gap, max_local+materiais <=0,30, px base/titjob >0, flips int 0",
  "folha nova exatamente em barriga-umbigo-v14-2026-12-14/sheets/ (nao v13/futura/nome de referencia; sha != copias v9/circulo-v2, arquivo==declarado), sem roupa, V30 lado a lado mesma pose ou sem equivalente direto; perfil normativo com casaco enquanto D2 aberta",
  "avaliar_v14 schema exato; dose so com decisao Lucas; Lucas/PC/S25 portao final"]}
(BASE/"receita_contrato_v14.json").write_text(json.dumps(contrato,indent=1,ensure_ascii=False)+"\n")
print(guarda["decisao"],"fila",fila,"casos",len(casos),res)
