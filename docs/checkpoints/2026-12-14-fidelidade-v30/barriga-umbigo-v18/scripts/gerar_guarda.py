#!/usr/bin/env python3
"""02_guarda v18: snapshot unico unificado/pelve/circulo/fila + avaliar_v18.
Base nao fechada/fila ocupada => sem re-medicao/render/empilhar. Dose/D2 nao
presumidas. Fecha furos provados do avaliar_v17 (pelve-v15 velha vs pelve-v16 e
circulo-v19 velha vs circulo-v20 do snapshot da guarda
do snapshot, token acessorio/roupa garter/cap/bonnet/visor/beret/fedora/clip/
comb/stud/trousers/pantyhose/pajama, folha ref/prev/anterior/velha/previa/
original/exemplo/sample/mock/rascunho/draft/template/prototipo/stale/obsoleta
e versao de folha v<18, v>18 ou zero-padded v018)."""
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
avaliar_v17=ns17["avaliar_v17"]; CHAVES_V17=ns17["CHAVES"]
lista_sha=ns14["lista_sha"]

ACESSORIO_EXTRA3={"garter","cap","bonnet","visor","beret","fedora","clip","comb",
 "stud","trouser","pantyhose","pajama","pyjama","chapeu","touca","boina"}
FOLHA_SUBSTR_RUINS2=("anterior","velha","velho","previa","previo","previous",
 "prior","original","exemplo","sample","mock","rascunho","draft","template",
 "prototipo","prototype","stale","outdated","deprecated","obsoleta","obsoleto",
 "superada","superado","reused","reaproveitada","reaproveitado")
FOLHA_TOKENS_RUINS2={"ref","prev"}
# versoes EXATAS do snapshot v18: pelve andou v15->v16 e circulo v19->v20
# (v20 nasceu aberta entre o nascimento desta frente e o snapshot da guarda)
DIRS_EXATAS18={"unificado_dir":(r"corpo-unificado-v(\d+)-2026-12-14",11),
 "pelve_dir":(r"pelve-v(\d+)-2026-12-14",16),
 "circulo_dir":(r"circulo-preto-barriga-titjob-v(\d+)-2026-12-14",20)}
CHAVES=CHAVES_V17
def _sub_v17(m):
 sub={k:m[k] for k in CHAVES_V17}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v17-",str(m["folha_path"]))
 for k in ("pelve_dir","pelve_dir_mais_nova_snapshot"):
  sub[k]=re.sub(r"pelve-v16-","pelve-v15-",str(sub[k]))
 for k in ("circulo_dir","circulo_dir_mais_nova_snapshot"):
  sub[k]=re.sub(r"circulo-preto-barriga-titjob-v20-",
                "circulo-preto-barriga-titjob-v19-",str(sub[k]))
 return sub
def avaliar_v18(m):
 if not isinstance(m,dict) or set(m)!=CHAVES: return "BLOQUEADO_SCHEMA",["chaves exatas v18"]
 mot=[]
 v,mot17=avaliar_v17(_sub_v17(m))
 if v=="BLOQUEADO": mot+=mot17
 for k,(pat,vexata) in DIRS_EXATAS18.items():
  nova=m[k+"_mais_nova_snapshot"]
  mm=re.fullmatch(pat,str(nova))
  if not mm or int(mm.group(1))!=vexata:
   mot.append(k+"_mais_nova_snapshot != versao exata do snapshot v"+str(vexata)
              +" (auto-declarada futura/velha nao decide)")
  elif m[k]!=nova:
   mot.append(k+" != mais nova do snapshot ("+str(nova)+")")
 if not re.fullmatch(r"barriga-umbigo-v18-2026-12-14/sheets/[A-Za-z0-9][A-Za-z0-9._-]*\.png",str(m["folha_path"])):
  mot.append("folha fora de barriga-umbigo-v18/sheets/ ou basename oculto/invalido")
 else:
  base=str(m["folha_path"]).rsplit("/",1)[-1].lower()
  if any(s in base for s in FOLHA_SUBSTR_RUINS2):
   mot.append("folha com token anterior/velha/previa/original/exemplo/sample/mock/rascunho/draft/template/prototipo/stale/obsoleta")
  toks=[t for t in re.split(r"[^a-z0-9]+",base) if t]
  if any(t in FOLHA_TOKENS_RUINS2 for t in toks):
   mot.append("folha com token ref/prev")
  for mm in re.finditer(r"(?<![a-z0-9])v(\d+)(?![0-9])",base):
   if int(mm.group(1))!=18 or (len(mm.group(1))>1 and mm.group(1).startswith("0")):
    mot.append("folha com versao !=v18 ou zero-padded v"+mm.group(1)); break
 reais=m["nos_reais_glb"]; hide=m["hide"] if isinstance(m["hide"],list) else []
 if isinstance(reais,list):
  for n in reais:
   if n in hide or not isinstance(n,str): continue
   toks=[t for t in re.split(r"[^a-z0-9]+",n.lower()) if t]
   if any(t in ACESSORIO_EXTRA3 or t.rstrip("s") in ACESSORIO_EXTRA3 for t in toks):
    mot.append("acessorio/roupa por token (v18) fora do hide normativo: "+n)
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
  "folha_path":"barriga-umbigo-v18-2026-12-14/sheets/folha.png",
  "nos_glb_sha256":"a"*64,"folha_arquivo_sha256":"b"*64,"folha_declarada_sha256":"b"*64,
  "unificado_checkpoint_sha256":"1"*64,"pelve_checkpoint_sha256":"2"*64,
  "circulo_checkpoint_sha256":"3"*64,"base_glb_sha256":"4"*64,
  "nos_lista_sha256":lista_sha(["dress_001","panties_001","body_010"]),
  "unificado_dir":"corpo-unificado-v11-2026-12-14","pelve_dir":"pelve-v16-2026-12-14",
  "circulo_dir":"circulo-preto-barriga-titjob-v20-2026-12-14",
  "unificado_dir_mais_nova_snapshot":"corpo-unificado-v11-2026-12-14",
  "pelve_dir_mais_nova_snapshot":"pelve-v16-2026-12-14",
  "circulo_dir_mais_nova_snapshot":"circulo-preto-barriga-titjob-v20-2026-12-14"}
 m.update(kw); return m
def v17_de(m): return avaliar_v17(_sub_v17(m))[0]
def com_nos(extras):
 nos=["dress_001","panties_001","body_010"]+extras
 return caso(nos_reais_glb=nos,nos_lista_sha256=lista_sha(nos))
def folha(nome): return caso(folha_path="barriga-umbigo-v18-2026-12-14/sheets/"+nome)
casos={
 "valido_sem_dose":caso(),
 "valido_dose_lucas":caso(dose_decidida_lucas=True),
 "max_local_fronteira":caso(max_local=0.30),
 "base_aberta":caso(base_fechada=False),
 "dose_fora_trio":caso(dose="zX"),
 "hide_body010":caso(hide=["dress_001","panties_001","body_010"]),
 "furo_pelve_velha_v15":caso(pelve_dir="pelve-v15-2026-12-14",
   pelve_dir_mais_nova_snapshot="pelve-v15-2026-12-14"),
 "furo_circulo_velha_v19":caso(
   circulo_dir="circulo-preto-barriga-titjob-v19-2026-12-14",
   circulo_dir_mais_nova_snapshot="circulo-preto-barriga-titjob-v19-2026-12-14"),
 "furo_garter_cap":com_nos(["leg_garter_001","head_cap_001"]),
 "furo_bonnet_visor":com_nos(["head_bonnet_001","head_visor_001"]),
 "furo_beret_fedora":com_nos(["head_beret_001","head_fedora_001"]),
 "furo_clip_comb":com_nos(["hair_clip_001","hair_comb_001"]),
 "furo_stud_trousers":com_nos(["ear_stud_001","hip_trousers_001"]),
 "furo_pantyhose_pajama":com_nos(["leg_pantyhose_001","torso_pajama_001"]),
 "furo_folha_ref":folha("folha_ref.png"),
 "furo_folha_anterior_velha":folha("folha_anterior_velha.png"),
 "furo_folha_previa_original":folha("folha_previa_original.png"),
 "furo_folha_exemplo_sample":folha("folha_exemplo_sample.png"),
 "furo_folha_mock_rascunho":folha("folha_mock_rascunho.png"),
 "furo_folha_draft_template":folha("folha_draft_template.png"),
 "furo_folha_prototipo_prev":folha("folha_prototipo_prev.png"),
 "furo_folha_stale_obsoleta":folha("folha_stale_obsoleta.png"),
 "furo_folha_v17_velha":folha("folha_v17.png"),
 "furo_folha_v19_futura":folha("folha_v19.png"),
 "furo_folha_v99":folha("folha_v99.png"),
 "furo_folha_v018_zero":folha("folha_v018.png"),
}
res={k:avaliar_v18(v)[0] for k,v in casos.items()}
res_v17={k:v17_de(v) for k,v in casos.items()}
assert res["valido_sem_dose"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE",res
assert res["valido_dose_lucas"]=="APTO_JULGAMENTO_LUCAS_PC_S25"
assert res["max_local_fronteira"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
furos=[k for k in casos if k.startswith("furo_")]
assert all(res[k]=="BLOQUEADO" for k in casos if k not in
 ("valido_sem_dose","valido_dose_lucas","max_local_fronteira")),res
assert all(res_v17[k]!="BLOQUEADO" for k in furos),("furo nao provado na v17",res_v17)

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
            (circ["dir"]+" nao fechada na regua estrita (done=%s relatorio=%s manifesto=%s sheets=%d; anterior fechada nao decide)"%(circ["done"],circ["relatorio"],circ["manifesto"],circ["sheets_png"]) if not circ["fechada"] else circ["dir"]+" fechada"),
            ("fila Godot ocupada no snapshot (%d processos reais via /proc); prioridades nao disputadas"%fila if fila else "fila livre"),
            "nenhum GLB vivo empilhado; dose zD/zM/zE e D2 nao presumidas"],
 "avaliar_v18_casos":res,"avaliar_v17_nos_mesmos_casos":res_v17,
 "casos_total":len(casos),"furos_v17_fechados":furos,
 "dose_decidida":False,"d2_decidida":False,"render_novo":"nenhum"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(guarda,indent=1,ensure_ascii=False)+"\n")
contrato={"clausula":CLAUSE,
 "frente":"barriga-umbigo-v18 guarda offline (scratch sem integracao/commit/push; ROSE/Hibana 0.0.10 NAO 0.2)",
 "base_v17_contrato_sha256":"2088b6fd9b1d7f4128cbbbb8bd837c327cbfd191c5648ca916584bd6697f694f",
 "guarda":guarda,
 "protocolo_quando_base_fechar_e_fila_livre":[
  "conferir DONE+RELATORIO+MANIFESTO conferivel+folha sheets/ propria (hash integral) das versoes mais novas de unificado, pelve E circulo; GLB unico declarado por sha256; fila Godot livre via /proc (um Godot/projeto)",
  "declarar unificado_dir/pelve_dir/circulo_dir == *_mais_nova_snapshot == versoes EXATAS do snapshot da guarda (v11/v16/v20; velha fechada, futura inventada ou base nova legitima fora do snapshot nao decide nesta versao - nova guarda atualiza o teto); identidade GLB/base/checkpoints/folha/nos_lista todos distintos, nos_glb==candidato",
  "ler nos reais do GLB candidato; nos_lista_sha256 == sha da lista canonica; hide == dress_001*/panties_001* reais (ambos presentes), nunca body_010*; exatamente um body_010; visivel na allowlist COM fronteira e sem token acessorio/roupa v15+v16+v17+v18 (fail-closed p/ preflight revisar contra o observado); DIAG rotulado separado",
  "conferir circulo preto ANTES (checkpoint da frente circulo mais nova fechada amarrado por sha+dir); nao presumir sobrevivencia nem usar versao velha se houver mais nova",
  "RE-MEDIR trio zD/zM/zE sem transplantar zM: arco y1,10/1,14/1,18/1,22/1,24 em (0,30]mm sem bool, minimo/deficit/pinca em [0,01,30] e <=max(arco), disp domo H16/pelve 0,0, gap em [-10,0] sem positivo, max_local em [0,001,0,30] e materiais em (0,0,30], px base/titjob em [50,20000] com razao <=4x, flips int 0",
  "folha nova exatamente em barriga-umbigo-v18-2026-12-14/sheets/ basename visivel sem token referencia/copia/old/anterior/velha/previa/original/exemplo/sample/mock/rascunho/draft/template/prototipo/stale/obsoleta/ref/prev e sem versao !=v18 ou zero-padded, sem roupa, V30 lado a lado mesma pose ou sem equivalente direto; perfil normativo com casaco enquanto D2 aberta",
  "avaliar_v18 schema exato; dose so com decisao Lucas; Lucas/PC/S25 portao final"]}
(BASE/"receita_contrato_v18.json").write_text(json.dumps(contrato,indent=1,ensure_ascii=False)+"\n")
print(guarda["decisao"],"fila",fila,"casos",len(casos),res)
