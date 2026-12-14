#!/usr/bin/env python3
"""02_guarda v12: snapshot unificado/pelve/fila + avaliar_v12 fail-closed.
Base nao fechada/fila ocupada => sem re-medicao/render/empilhar. Dose/D2 nao presumidas.
Fecha furos do avaliar v11 com licoes da circulo-v16 fechada."""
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
 # fechada exige DONE+RELATORIO+folha em sheets/ (folha herdada em out/ nao fecha)
 info["fechada"]=bool(info["done"] and info["relatorio"] and sheets>0)
 return info
def fila_godot():
 out=subprocess.run(["ps","-eo","args="],capture_output=True,text=True).stdout
 n=0
 for ln in out.splitlines():
  if "Godot_v" in ln and "--script" in ln and "timeout" not in ln and "xvfb" not in ln and "bash" not in ln.split()[0]:
   n+=1
 return n

# avaliar v11 real extraido por AST da fonte hash-conferida (sem executar o script)
src=(SCR/"barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py").read_text()
assert sha(SCR/"barriga-umbigo-v11-2026-12-14/scripts/gerar_contrato.py")=="e8a8c01ea76a094dd53deea91e9270f66369f3aed778ac68e82e8b27bc360a51"
tree=ast.parse(src); ns={"re":re,"math":math}
for node in tree.body:
 if isinstance(node,ast.Assign) and getattr(node.targets[0],"id","")=="CHAVES":
  exec(compile(ast.Module([node],[]),"<v11>","exec"),ns)
 if isinstance(node,ast.FunctionDef) and node.name=="avaliar":
  exec(compile(ast.Module([node],[]),"<v11>","exec"),ns)
avaliar_v11=ns["avaliar"]; CHAVES_V11=ns["CHAVES"]

COPIAS_CONHECIDAS={"7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510",
 "b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f"}
TOKENS_ROUPA=("dress","panties","skirt","vestido","saia","calcinha","roupa")
CHAVES=CHAVES_V11|{"nos_glb_sha256","folha_arquivo_sha256","folha_declarada_sha256"}
def avaliar_v12(m):
 if not isinstance(m,dict) or set(m)!=CHAVES: return "BLOQUEADO_SCHEMA",["chaves exatas v12"]
 mot=[]
 # regras v11 sobre o subconjunto, com folha rebaixada p/ v11 so p/ reuso da regra
 sub={k:m[k] for k in CHAVES_V11}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v11-",str(m["folha_path"]))
 v,mot11=avaliar_v11(sub)
 if v=="BLOQUEADO": mot+=mot11
 if not re.fullmatch(r"barriga-umbigo-v(1[2-9]|[2-9][0-9])-2026-12-14/sheets/[A-Za-z0-9._-]+\.png",str(m["folha_path"])):
  mot.append("folha fora de barriga-umbigo-v>=12/sheets/")
 for k in ("nos_glb_sha256","folha_arquivo_sha256","folha_declarada_sha256"):
  if not re.fullmatch(r"[0-9a-f]{64}",str(m[k])): mot.append(k+" sha256")
 if m["nos_glb_sha256"]!=m["glb_sha256"]: mot.append("nos lidos de GLB != candidato (identidade solta)")
 if m["folha_arquivo_sha256"]!=m["folha_declarada_sha256"]: mot.append("folha arquivo != declarada (identidade solta)")
 if m["folha_arquivo_sha256"] in COPIAS_CONHECIDAS: mot.append("folha e copia conhecida v9/circulo-v2")
 reais=m["nos_reais_glb"]; hide=m["hide"] if isinstance(m["hide"],list) else []
 if isinstance(reais,list):
  if any(not isinstance(n,str) or not re.fullmatch(r"[A-Za-z0-9_.\-]+",n) for n in reais):
   mot.append("no nao canonico ASCII")
  if not any(re.fullmatch(r"body_010([._].*)?",str(n)) for n in reais):
   mot.append("corpo body_010 ausente (sem roupa nao provado)")
  for n in reais:
   if n not in hide and any(t in str(n).lower() for t in TOKENS_ROUPA):
    mot.append("roupa fora do hide normativo: "+str(n))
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
  "folha_path":"barriga-umbigo-v12-2026-12-14/sheets/folha.png",
  "nos_glb_sha256":"a"*64,"folha_arquivo_sha256":"b"*64,"folha_declarada_sha256":"b"*64}
 m.update(kw); return m
def v11_de(m):
 sub={k:m[k] for k in CHAVES_V11}
 sub["folha_path"]=re.sub(r"barriga-umbigo-v\d+-","barriga-umbigo-v11-",str(m["folha_path"]))
 return avaliar_v11(sub)[0]
casos={
 "valido_sem_dose":caso(),
 "valido_dose_lucas":caso(dose_decidida_lucas=True),
 "max_local_fronteira":caso(max_local=0.30),
 "base_aberta":caso(base_fechada=False),
 "dose_fora_trio":caso(dose="zX"),
 "hide_body010":caso(hide=["dress_001","panties_001","body_010"]),
 "furo_roupa_fora_prefixo":caso(nos_reais_glb=["dress_001","panties_001","body_010","dress_002"]),
 "furo_roupa_caixa":caso(nos_reais_glb=["dress_001","panties_001","body_010","Dress_002"]),
 "furo_corpo_ausente":caso(nos_reais_glb=["dress_001","panties_001"]),
 "furo_nos_sha_solto":caso(nos_glb_sha256="c"*64),
 "furo_folha_sha_solta":caso(folha_arquivo_sha256="c"*64),
 "furo_folha_v11":caso(folha_path="barriga-umbigo-v11-2026-12-14/sheets/folha.png"),
 "furo_folha_copia_v9":caso(folha_arquivo_sha256="7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510",
                            folha_declarada_sha256="7a9b3d14b39ff2673dc0310fe8005db6fe7c66c401c7bc457065ea6fcde64510"),
}
res={k:avaliar_v12(v)[0] for k,v in casos.items()}
res_v11={k:v11_de(v) for k,v in casos.items()}
assert res["valido_sem_dose"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
assert res["valido_dose_lucas"]=="APTO_JULGAMENTO_LUCAS_PC_S25"
assert res["max_local_fronteira"]=="APTO_RE_MEDIR_TRIO_SEM_APLICAR_DOSE"
furos=[k for k in casos if k.startswith("furo_")]
assert all(res[k]=="BLOQUEADO" for k in casos if k not in
 ("valido_sem_dose","valido_dose_lucas","max_local_fronteira")),res
assert all(res_v11[k]!="BLOQUEADO" for k in furos),("furo nao provado na v11",res_v11)

uni=snapshot("corpo-unificado-v11-2026-12-14"); pel=snapshot("pelve-v15-2026-12-14")
pel14=snapshot("pelve-v14-2026-12-14"); circ=snapshot("circulo-preto-barriga-titjob-v16-2026-12-14")
fila=fila_godot()
base_ok=bool(uni["fechada"] and pel["fechada"])
guarda={"clausula":CLAUSE,
 "snapshot":{"unificado_v11":uni,"pelve_v15":pel,"pelve_v14_fechada_referencia":pel14,"circulo_v16_fechada":circ},
 "fila_godot_processos_reais_snapshot":fila,
 "base_fechada_para_re_medir":base_ok,
 "decisao":"RE_MEDIR_TRIO" if (base_ok and fila==0) else "OFFLINE_GUARDA_SEM_RE_MEDICAO_RENDER_EMPILHAR",
 "motivos":[("unificado v11 aberta: sem DONE/RELATORIO/folha sheets" if not uni["fechada"] else "unificado fechado"),
            ("pelve v15 aberta: sem DONE/RELATORIO/folha sheets (folhas out/ herdadas v14 nao fecham)" if not pel["fechada"] else "pelve fechada"),
            ("fila Godot ocupada no snapshot (%d processos reais); prioridades nao disputadas"%fila if fila else "fila livre"),
            "nenhum GLB vivo empilhado; dose zD/zM/zE e D2 nao presumidas"],
 "avaliar_v12_casos":res,"avaliar_v11_nos_mesmos_casos":res_v11,
 "casos_total":len(casos),"furos_v11_fechados":furos,
 "dose_decidida":False,"d2_decidida":False,"render_novo":"nenhum"}
(BASE/"out").mkdir(exist_ok=True)
(BASE/"out/guarda.json").write_text(json.dumps(guarda,indent=1,ensure_ascii=False)+"\n")
contrato={"clausula":CLAUSE,"frente":"barriga-umbigo-v12 guarda offline (scratch sem integracao/commit/push; ROSE/Hibana 0.0.10 NAO 0.2)",
 "base_v11_contrato_sha256":"cfcbe2025a73c457088f6f1a37268c3a115b0c9cf14626a09407b15cdb4b881e",
 "guarda":guarda,
 "protocolo_quando_base_fechar_e_fila_livre":[
  "conferir DONE+RELATORIO+manifesto+folha sheets/ (hash integral) de unificado e pelve; GLB unico declarado por sha256; fila Godot livre",
  "ler nos reais do GLB candidato; nos_glb_sha256==glb; hide == dress_001*/panties_001* reais, nunca body_010*; roupa fora do prefixo/corpo ausente bloqueia; DIAG rotulado separado",
  "conferir circulo preto ANTES (circulo-v16 fechada como guarda); nao presumir sobrevivencia",
  "RE-MEDIR trio zD/zM/zE sem transplantar zM: arco y1,10/1,14/1,18/1,22/1,24, corda, pinca, disp domo H16/pelve, gap, max_local+materiais, px base/titjob, flips",
  "folha nova em barriga-umbigo-v>=12/sheets/ (sha != copias v9/circulo-v2, arquivo==declarado), sem roupa, V30 lado a lado mesma pose ou sem equivalente direto; perfil normativo com casaco enquanto D2 aberta",
  "avaliar_v12 schema exato; dose so com decisao Lucas; Lucas/PC/S25 portao final"]}
(BASE/"receita_contrato_v12.json").write_text(json.dumps(contrato,indent=1,ensure_ascii=False)+"\n")
print(guarda["decisao"],"fila",fila,"casos",len(casos),res)
