#!/usr/bin/env python3
"""02_guarda v13: snapshot unificado/pelve/circulo/fila + avaliar_v13 fail-closed.
Base nao fechada/fila ocupada => sem re-medicao/render/empilhar. Dose/D2 nao presumidas.
Fecha furos provados do avaliar_v12 (identidade base/circulo solta, roupa fora dos
tokens, arco bool, flips/gap bool, folha v12 velha, hide vazio)."""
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

# avaliar v11+v12 reais extraidos por AST das fontes hash-conferidas (sem executar scripts)
def extrai(path,esperado,nomes,ns):
 assert sha(path)==esperado,(path,sha(path))
 tree=ast.parse(Path(path).read_text())
 for node in tree.body:
  nome=getattr(node,"name","") or (getattr(node.targets[0],"id","") if isinstance(node,ast.Assign) else "")
  if nome in nomes: exec(compile(ast.Module([node],[]),"<extraido>","exec"),ns)
 return ns
ns11=extrai(SCR/"barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py",
 "e8a8c01ea76a094dd53deea91e9270f66369f3aed778ac68e82e8b27bc360a51",
 {"CHAVES","avaliar"},{"re":re,"math":math})
ns12=extrai(SCR/"barriga-umbigo-v12-2026-12-14/scripts/gerar_guarda.py",
 "21ba9bebc587c407a284af19b61954a6a0640d2c90bb5be4e739f45b03ffeffa",
 {"COPIAS_CONHECIDAS","TOKENS_ROUPA","CHAVES","avaliar_v12"},
 {"re":re,"math":math,"avaliar_v11":ns11["avaliar"],"CHAVES_V11":ns11["CHAVES"]})
avaliar_v12=ns12["avaliar_v12"]; CHAVES_V12=ns12["CHAVES"]

TOKENS_EXTRA=("casaco","coat","jacket","top_","bra_","sutia","shirt","camisa","bikini",
 "biquini","underwear","lingerie","shorts","calca","pants","meia","stocking","sapato",
 "shoe","heel","chapeu","hat_","luva","glove","manga","sleeve","gola","collar",
 "uniforme","uniform","body_010_coat")
NOVAS={"unificado_checkpoint_sha256","pelve_checkpoint_sha256",
 "circulo_checkpoint_sha256","base_glb_sha256"}
CHAVES=CHAVES_V12|NOVAS
def avaliar_v13(m):
 if not isinstance(m,dict) or set(m)!=CHAVES: return "BLOQUEADO_SCHEMA",["chaves exatas v13"]
 mot=[]
 sub={k:m[k] for k in CHAVES_V12}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v12-",str(m["folha_path"]))
 v,mot12=avaliar_v12(sub)
 if v=="BLOQUEADO": mot+=mot12
 if not re.fullmatch(r"barriga-umbigo-v(1[3-9]|[2-9][0-9])-2026-12-14/sheets/[A-Za-z0-9._-]+\.png",str(m["folha_path"])):
  mot.append("folha fora de barriga-umbigo-v>=13/sheets/")
 for k in NOVAS:
  if not re.fullmatch(r"[0-9a-f]{64}",str(m[k])): mot.append(k+" sha256")
 ids=[m["unificado_checkpoint_sha256"],m["pelve_checkpoint_sha256"],m["circulo_checkpoint_sha256"]]
 if len(set(ids))!=3: mot.append("identidade base/circulo nao distinta (checkpoint repetido)")
 if m["glb_sha256"] in ids or m["base_glb_sha256"] in ids:
  mot.append("checkpoint confundido com GLB (identidade solta)")
 reais=m["nos_reais_glb"]; hide=m["hide"] if isinstance(m["hide"],list) else []
 if isinstance(reais,list):
  if not any(str(n).startswith("dress_001") for n in reais): mot.append("sem dress_001 real (hide nao provado)")
  if not any(str(n).startswith("panties_001") for n in reais): mot.append("sem panties_001 real (hide nao provado)")
  for n in reais:
   if n not in hide and any(t in str(n).lower() for t in TOKENS_EXTRA):
    mot.append("roupa fora do hide normativo: "+str(n))
 arco=m["arco_z_centro_mm"]
 if isinstance(arco,dict) and any(isinstance(v,bool) for v in arco.values()):
  mot.append("arco bool nao e medida")
 for k in ("flips","gap_n_positivo"):
  if not isinstance(m[k],int) or isinstance(m[k],bool): mot.append(k+" tipo int exato")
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
  "folha_path":"barriga-umbigo-v13-2026-12-14/sheets/folha.png",
  "nos_glb_sha256":"a"*64,"folha_arquivo_sha256":"b"*64,"folha_declarada_sha256":"b"*64,
  "unificado_checkpoint_sha256":"1"*64,"pelve_checkpoint_sha256":"2"*64,
  "circulo_checkpoint_sha256":"3"*64,"base_glb_sha256":"4"*64}
 m.update(kw); return m
def v12_de(m):
 sub={k:m[k] for k in CHAVES_V12}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v12-",str(m["folha_path"]))
 return avaliar_v12(sub)[0]
casos={
 "valido_sem_dose":caso(),
 "valido_dose_lucas":caso(dose_decidida_lucas=True),
 "max_local_fronteira":caso(max_local=0.30),
 "base_aberta":caso(base_fechada=False),
 "dose_fora_trio":caso(dose="zX"),
 "hide_body010":caso(hide=["dress_001","panties_001","body_010"]),
 "furo_casaco_visivel":caso(nos_reais_glb=["dress_001","panties_001","body_010","casaco_001"]),
 "furo_top_bra_visiveis":caso(nos_reais_glb=["dress_001","panties_001","body_010","top_001","bra_001"]),
 "furo_arco_bool":caso(arco_z_centro_mm={"y1.10":True,"y1.14":2.0,"y1.18":3.0,"y1.22":2.0,"y1.24":1.0}),
 "furo_flips_bool":caso(flips=False),
 "furo_gap_bool":caso(gap_n_positivo=False),
 "furo_folha_v12":caso(folha_path="barriga-umbigo-v12-2026-12-14/sheets/folha.png"),
 "furo_hide_vazio":caso(hide=[],nos_reais_glb=["body_010"]),
 "furo_identidade_repetida":caso(pelve_checkpoint_sha256="1"*64),
 "furo_checkpoint_igual_glb":caso(circulo_checkpoint_sha256="a"*64),
}
res={k:avaliar_v13(v)[0] for k,v in casos.items()}
res_v12={k:v12_de(v) for k,v in casos.items()}
assert res["valido_sem_dose"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
assert res["valido_dose_lucas"]=="APTO_JULGAMENTO_LUCAS_PC_S25"
assert res["max_local_fronteira"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
furos=[k for k in casos if k.startswith("furo_")]
assert all(res[k]=="BLOQUEADO" for k in casos if k not in
 ("valido_sem_dose","valido_dose_lucas","max_local_fronteira")),res
assert all(res_v12[k]!="BLOQUEADO" for k in furos),("furo nao provado na v12",res_v12)

uni=snapshot("corpo-unificado-v11-2026-12-14"); pel=snapshot("pelve-v15-2026-12-14")
pel14=snapshot("pelve-v14-2026-12-14"); circ16=snapshot("circulo-preto-barriga-titjob-v16-2026-12-14")
circ17=snapshot("circulo-preto-barriga-titjob-v17-2026-12-14")
fila=fila_godot()
base_ok=bool(uni["fechada"] and pel["fechada"])
guarda={"clausula":CLAUSE,
 "snapshot":{"unificado_v11":uni,"pelve_v15":pel,"pelve_v14_fechada_referencia":pel14,
  "circulo_v16_fechada":circ16,"circulo_v17_aberta":circ17},
 "fila_godot_processos_reais_snapshot":fila,
 "base_fechada_para_re_medir":base_ok,
 "decisao":"RE_MEDIR_TRIO" if (base_ok and fila==0) else "OFFLINE_GUARDA_SEM_RE_MEDICAO_RENDER_EMPILHAR",
 "motivos":[("unificado v11 aberta: sem DONE/RELATORIO/folha sheets" if not uni["fechada"] else "unificado fechado"),
            ("pelve v15 aberta: sem DONE/RELATORIO/folha sheets (folhas out/ herdadas v14 nao fecham)" if not pel["fechada"] else "pelve fechada"),
            ("fila Godot ocupada no snapshot (%d processos reais); prioridades nao disputadas"%fila if fila else "fila livre"),
            "nenhum GLB vivo empilhado; dose zD/zM/zE e D2 nao presumidas"],
 "avaliar_v13_casos":res,"avaliar_v12_nos_mesmos_casos":res_v12,
 "casos_total":len(casos),"furos_v12_fechados":furos,
 "dose_decidida":False,"d2_decidida":False,"render_novo":"nenhum"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(guarda,indent=1,ensure_ascii=False)+"\n")
contrato={"clausula":CLAUSE,"frente":"barriga-umbigo-v13 guarda offline (scratch sem integracao/commit/push; ROSE/Hibana 0.0.10 NAO 0.2)",
 "base_v12_contrato_sha256":"c29d8890e43fced82091f8e1ce7e1d62c5aecb958e0b7d6e0edd809420058c64",
 "guarda":guarda,
 "protocolo_quando_base_fechar_e_fila_livre":[
  "conferir DONE+RELATORIO+manifesto+folha sheets/ (hash integral) de unificado e pelve novas; GLB unico declarado por sha256; fila Godot livre",
  "identidade: unificado/pelve/circulo checkpoint sha256 distintos e != GLB; base_glb_sha256 declarado; nos_glb_sha256==glb candidato",
  "ler nos reais do GLB candidato; hide == dress_001*/panties_001* reais (ambos presentes), nunca body_010*; roupa fora dos tokens (casaco/top/bra/etc) ou corpo ausente bloqueia; DIAG rotulado separado",
  "conferir circulo preto ANTES (checkpoint da frente circulo fechada amarrado por sha); nao presumir sobrevivencia",
  "RE-MEDIR trio zD/zM/zE sem transplantar zM: arco y1,10/1,14/1,18/1,22/1,24 (sem bool), corda, pinca, disp domo H16/pelve, gap, max_local+materiais, px base/titjob, flips int",
  "folha nova em barriga-umbigo-v>=13/sheets/ (sha != copias v9/circulo-v2, arquivo==declarado), sem roupa, V30 lado a lado mesma pose ou sem equivalente direto; perfil normativo com casaco enquanto D2 aberta",
  "avaliar_v13 schema exato; dose so com decisao Lucas; Lucas/PC/S25 portao final"]}
(BASE/"receita_contrato_v13.json").write_text(json.dumps(contrato,indent=1,ensure_ascii=False)+"\n")
print(guarda["decisao"],"fila",fila,"casos",len(casos),res)
