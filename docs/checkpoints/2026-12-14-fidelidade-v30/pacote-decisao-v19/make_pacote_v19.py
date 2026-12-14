import hashlib, json, pathlib, html, shutil
from PIL import Image
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
# Reusa SRC/SHEETS 01-31 + build do gerador v18 (prefixo sem escrita)
gen18=(S/"pacote-decisao-v18-2026-12-14/make_pacote_v18.py").read_text()
ns={}
exec(gen18[:gen18.index("\npac=S/")],ns)
SRC=ns["SRC"]; SHEETS=ns["SHEETS"]; bands=ns["bands"]; build=ns["build"]
CLAUSE=ns["CLAUSE"]; HIDE=ns["HIDE"]; sha=ns["sha"]
def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"
SRC.update({
 "pacote_v18_indice_snapshot":"scratch/pacote-decisao-v19-2026-12-14/fontes/INDICE_pacote_v18.md",
 "quest_v19_indice_snapshot":"scratch/pacote-decisao-v19-2026-12-14/fontes/INDICE_questionario_v19.md",
 "costura14_folha":"scratch/nadegas-costura-v14-2026-12-14/sheets/folha_costura_v14.png",
 "costura14_rel":"scratch/nadegas-costura-v14-2026-12-14/RELATORIO.md",
 "pelve14_poses":"scratch/pelve-v14-2026-12-14/out/folha_v14_poses_v12_v13_v14_v30.png",
 "pelve14_ass":"scratch/pelve-v14-2026-12-14/out/folha_v14_ass_dose_v30.png",
 "pelve14_amazon":"scratch/pelve-v14-2026-12-14/out/folha_v14_amazon_variantes_v30.png",
 "pelve14_diag":"scratch/pelve-v14-2026-12-14/out/folha_v14_diag_e_motion.png",
 "pelve14_rel":"scratch/pelve-v14-2026-12-14/RELATORIO_V14.md",
 "squeeze34_rel":"scratch/titjob-squeeze-v34-2026-12-14/RELATORIO_V34.md",
 "squeeze35_rel":"scratch/titjob-squeeze-v35-2026-12-14/RELATORIO_V35.md",
 "folhaid3c_rel":"scratch/infra-folha-veredito-id-3c-2026-12-14/RELATORIO.md",
 "folhaid3d_rel":"scratch/infra-folha-veredito-id-3d-2026-12-14/RELATORIO.md",
})
for v in (6,7,8,9,10): SRC[f"circulo{v}_rel"]=f"scratch/circulo-preto-barriga-titjob-v{v}-2026-12-14/RELATORIO.md"
for c in ("z","aa","ab","ac","ad"): SRC[f"infra1{c}_rel"]=f"scratch/infra-checkpoint-auditoria-1{c}-2026-12-14/RELATORIO.md"
for c in "qrs": SRC[f"slot2{c}_rel"]=f"scratch/infra-render-slot-ack-2{c}-2026-12-14/RELATORIO.md"
assert sha(W/SRC["pacote_v18_indice_snapshot"])=="f90e03ea24e6e7c2353d39ff44d86103b2e90e161501be8feccc0d09be3d0547"
assert sha(W/SRC["quest_v19_indice_snapshot"])=="4a971a43ebba9cd8e4796eb5a2ec0869d330f79924dbd1c9c46ed40e18b456b0"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
ns["SRC"]=SRC; ns["before"]=before
build.__globals__["SRC"]=SRC; build.__globals__["before"]=before
SHEETS=SHEETS+[
 ("folha_decisao_32_costura_v14_Q26.png","COSTURA nádegas v14 — dobra inferior restaurada + tom casado, flap some; dobra facetada/domos manchados não fecham (Q26)",
  ["Flap v13 era buraco inferior central, não avental: tris originais da dobra restaurados (cilindro da peça livre), shade feather 1,0 exato na costura, normais bilaterais. Gates d40/d55/d70 verdes, ride diff 0,0. Dose não decidida, não integrar.",
   "V30 f077 sem equivalente direto de enquadramento (rótulo na célula). Hide dress_001* 1, panties_001* ausente declarado (probe=0), body_010* só DIAG magenta rotulado separado."],
  bands("costura14_folha",2,"costura v14 ass d40 d55 d70 ride V30 f077 sem equivalente direto")),
 ("folha_decisao_33_pelve_v14_poses_Q25.png","PELVE v14 poses v12×v13×v14 — dose intermediária: leitura/below recuperados, halo pálido voltou (Q25)",
  ["Feather 0,60, SKIN_T meio caminho, saturação intermediária: roseta definida sem mancha difusa v13, below com gradiente; halo_pale voltou e passou do v12 (amazon rear 164→3→349). Cap/D2/dose não decididos.",
   "V30: base sem equivalente direto; ass f077/ride f020 aprox sem mesmo enquadramento; cum f092 pelve fora do quadro — declarado. Hide só dress_001* (48 logs), body_010* visível normativo."],
  bands("pelve14_poses",2,"pelve v14 poses v12 v13 v14 V30 declarado")),
 ("folha_decisao_34_pelve_v14_ass_amazon_DIAG_Q25.png","PELVE v14 ass dose + amazon variantes + DIAG/SINT — ass dose menor perto v12; amazon b/c/d sem combinada presumida (Q25)",
  ["Ass feather 0,50/dessat 0,10 leu perto do v12; amazon v14b/c/d = geometrias v11b/v11c/v10d, max_local 2,22/2,24/2,21. Eixos separados (núcleo × borda): v15 candidata registrada pela frente, não presumida aqui.",
   "Amazon f070 mesma pose não provada. DIAG diagv14b + motion SINT separados/rotulados, nunca validação; hide normativo só dress_001*+panties_001*."],
  bands("pelve14_ass",1,"pelve v14 ass dose V30 aprox")+bands("pelve14_amazon",2,"pelve v14 amazon variantes")+bands("pelve14_diag",1,"pelve v14 DIAG e motion SINT rotulados")),
]
pac=S/"pacote-decisao-v19-2026-12-14"; que=S/"decisoes-lucas-v20-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_32","folha_decisao_33","folha_decisao_34"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
REG=("Lucas 2026-12-14 13:08: **H16 perfeito/fechado, Q19 resolvida, peito não iterar**. "
 "13:29: **tL rejeitado, voltar ao pré-tL; vestido ok; prioridade perna bugada/braços/mãos/rosto** — Q4/Q16/Q17 dose tL sem objeto. "
 "13:45: **círculo preto na barriga titjob** — ressalva viva sobre Q20; causa provada no v17 (dent/normal, Q33), re-medição v2–v5 no v18 e guardas offline v6–v10 nesta coleta, sem apagar a ressalva. "
 "14:50: **commits graduais mesmo parcial verificado, sem commit feio/reshape/tL** — rodadas 1–5 no v18 (78 locais, push pendente), rodada 6 parcial sem trio nesta coleta; esta frente não commita nem empurra. "
 "Prioridades: **perna/braços/mãos/rosto/círculo**.")
COLETA=("círculo v6/v7/v8/v9/v10 offline (14/14 cada, folha v2 de referência byte-idêntica, Q33), "
 "squeeze v34 (13/13) + v35 (14/14) offline sem folha (Q18), "
 "costura nádegas v14 (folha 32, manifesto 57/57, Q26), pelve v14 (folhas 33/34, manifesto 159/159, Q25), "
 "infra checkpoint auditoria 1z/1aa/1ab/1ac/1ad (15/15 cada), slot render 2q/2r/2s (22/22 cada, cordão NO-GO), "
 "folha/veredito ID 3c (21/21) + 3d (30/30); commits graduais rodada 6 sem trio completo — não incorporada")
PARCIAIS=("barriga-umbigo-v9 (RELATORIO+folhas sem manifesto/DONE), corpo-unificado-v11, fluido-v26, saia-v6, cabelo-depois17, titjob-protoW, boca-blow-v17, "
 "maos-v16 (folhas sem RELATORIO/manifesto), titjob-bracos-v7 (só RELATORIO_v6_ref), panties-pele-v12, peca-pelve-v15 (só RELATORIO_V14), "
 "perna-titjob-v2, perna-titjob-aplicacao-v3, rosto-prioridade-v3, pelve-v15, nadegas-costura-v15 (folha sem RELATORIO/manifesto), "
 "checkpoints-graduais-rodada6 (sem RELATORIO/manifesto/DONE), infra-checkpoint-auditoria-1ae, infra-folha-veredito-id-3e, tM (sem trio localizável)")
master_old=(W/SRC["pacote_v18_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v19 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14+v15+v16+v17+v18+v19 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v19-2026-12-14/` nascido pelo kit checkpoint v3 (`gerar_frente/3`, biblioteca única via PYTHONPATH, `--validar --estrito` ok nos dois diretórios; `front.json`=spec, brief=`BRIEF.json`) — regenera folhas 01–31 do pacote v18 a partir das fontes (recortes 1:1 refeitos) e incorpora somente coletas completas posteriores até o build por trio RELATORIO+folha+manifesto/hash integral conferido com arquivo (prefixo não é hash): {COLETA}. {REG} Originais relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido (recomendação registrada de frente-fonte é citada como dela, não presumida aqui). {HIDE} **Nenhuma pergunta nova** — todo o resto mapeia sem duplicar (círculo v6–v10→Q33, squeeze v34/v35→Q18, costura v14→Q26, pelve v14→Q25, infra/slot/folha-ID sem pergunta de corpo). Q1–Q35 preservadas; parcial/adiar vale. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado nas fontes anteriores. Parciais/restart sem trio verificável na hora do build NÃO incorporados como entrega, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

## Folhas v19 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v19 sobre o mestre v18 (sem apagar o registro anterior)
- **Círculo: nenhuma dose/flat0,5 seguro (v18/Q33) ganha guardas executáveis v6–v10** — sensibilidade em grade, `decidir` fail-closed (NaN/hide/identidade do GLB), aplicação travada; dose segue não decidida, trio final aberto/fila ocupada, sem render novo.
- **Squeeze: salto x=0 (v33) vira blend smoothstep medido (v34) + derivada/normal (v35, Q18)** — salto de valor zerado, gradiente 2,5479→~0,228; peso/largura/dose seguem abertos, sem compilar/renderizar.
- Costura v13→v14 dobra restaurada/tom casado (32, Q26); pelve v13→v14 dose intermediária com halo de volta (33/34, Q25).
- Infra checkpoint 1y→1z→1aa→1ab→1ac→1ad (adoção 92→114), slot 2p→2q→2r→2s (cordão real segue NO-GO), folha/veredito ID 3c desenho C2 pré-registrado + 3d executor guardado (adoção 0 nas prioritárias, C2/passe de ID pendentes de janela exclusiva).
- **Commits graduais: rodada 6 parcial sem trio — nada novo incorporado; 78 locais das rodadas 1–5 seguem aguardando push** de palavra explícita do Lucas; esta frente não commita/empurra.
- **H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok.**
- Cadeia regenerada: folhas 01–31 refeitas das mesmas fontes do v18 (recortes reverificados), mestre v18 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`.

## Índice mestre — entradas v19

### [pacote-decisao-v19-2026-12-14] Registros Lucas + prioridades (sem reabrir o julgado)
- {REG}
- Efeito nas perguntas: Q19 resolvida (H16); Q4/Q16/Q17 dose tL sem objeto; Q20 ressalva viva e Q33 com guardas v6–v10 (nenhuma dose/flat0,5 seguro); Q18 com blend v34/v35; Q25 com dose intermediária v14; Q26 com dobra restaurada v14; Q29 prioridade perna/braços/mãos/rosto/círculo; Q35 rótula/legfix segue aberta. Commits graduais não autorizam commit feio/reshape/tL nem push sem palavra explícita.

### [pacote-decisao-v19-2026-12-14] CÍRCULO v6–v10 offline — guardas da decisão, nenhuma dose (Q33; Q20 ressalva viva)
- Todas offline sem render (trio final corpo-unificado-v11/barriga-umbigo-v9/squeeze aberto + fila Godot ocupada + sem GLB único nos snapshots; nenhum GLB empilhado), manifesto 14/14 cada, folha v2 de referência byte-idêntica `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f` relida (antes liso 0px, V30 f080/f083 parcial forte, zoom/perfil sem equivalente direto, DIAG rotulado). Dose inalterada: **nenhuma dose se fechar liso; fill10+flat0,5 seguro recentrado/composto no shader final se reaparecer; flat0,7 sem ganho; patch barriga decisão das donas** — Q33 segue a pergunta, nenhuma dose presumida.
- **v6 sensibilidade em grade + preflight** (relatório sha256 `{before['circulo6_rel']['sha256']}`): erro combinado dx15+dy15 já mask 0,8045; critério ≤10 mm/eixo protege (mask≥0,8 até 19,84 mm em x); sigma/z quase irrelevantes; peito/H16 disp ~0 analítico (gate 0,50/0,54).
- **v7 decisão executável + robustez** (`{before['circulo7_rel']['sha256']}`): `decidir(metricas)` 6/6 sintéticos (liso→NENHUMA_DOSE, reaparece→FILL10_FLAT05, `max_local`>0,30/peito>0,5 mm→REJEITAR, guarda→BLOQUEADO); disco 10 mm mask min 0,9449.
- **v8 fail-closed** (`{before['circulo8_rel']['sha256']}`): buraco provado — NaN na v7 virava dose; `decidir_v8` valida tipo/finitude/consistência antes da dose, grade exaustiva 768, fronteiras inclusivas provadas; orçamento mask≥0,90 até 13,63 mm (x).
- **v9 dispensa exige hide/V30 + aplicação travada** (`{before['circulo9_rel']['sha256']}`): 12/24 NENHUMA_DOSE da v8 saíam sem hide/V30 conferidos; `validar_aplicacao_v9` trava fill==0,010/flat==0,5/centro na elipse do orçamento.
- **v10 identidade do GLB + hide normativo + caixa absoluta** (`{before['circulo10_rel']['sha256']}`): centro=remedido no ápice H16 passava na v9; agora caixa absoluta do snippet + `hide_lista` só `dress_001*`+`panties_001*` (nunca `body_010*`) + `glb_sha256` idêntico ao candidato único; grade válida = distribuição v9.

### [pacote-decisao-v19-2026-12-14] SQUEEZE v34–v35 offline — blend do salto x=0 (Q18, sem pergunta nova, sem folha)
- **v34 blend smoothstep(x)** (13/13; relatório sha256 `{before['squeeze34_rel']['sha256']}`): indent dos dois lados misturado por `w=smoothstep(-h,+h,x)`, exato fora de |x|<h; **salto x=0 1,1731→0,00025–0,00041 mm em toda h**, desvio mínimo 0,5866 mm em h=5/10 mm (h=20: 0,668; h=45: 1,0629), Jacobiano máx inalterado 0,4006, ápices H16 intactos, dose0 identidade e linearidade exatas. Candidatas de render h=10/20 mm registradas pela frente — largura não decidida, variante não adotada.
- **v35 derivada/normal + quíntico C2** (14/14, recuperação pós-restart pelo checkpoint; `{before['squeeze35_rel']['sha256']}`): salto de gradiente x=0 **2,5479→0,2281–0,2289 em todo peso** (resíduo intrínseco do campo, trocar peso não remove); quíntico ganha na borda x=±h (0,0025–0,0045) e perde no centro (|Δgx| h=10: cúbico 0,1524 < quíntico 0,1711); cúbico da v34 já entrega quase tudo, quíntico só se o zoom de borda mostrar vinco. Peso/largura/dose/tdose seguem **Q18**; guarda v32 exit 2 (trio braços v7/mãos v16/unificado v11 aberto + fila ocupada), nada compilado/renderizado/adotado; H16 não iterado.

### [pacote-decisao-v19-2026-12-14] COSTURA nádegas v14 — evidência nova para Q26 (sem pergunta nova)
- Veredito preservado (manifesto 57/57): **dobra inferior fechada em topologia e tom sem degrau, gates verdes nos 3 diâmetros, ride diff 0,0 — mas o visual da dobra/domos ainda não fecha contra o V30; não integrar.** Diagnóstico: flap v13 era o buraco inferior central (tris removidos no corte v11 + interior plano exposto), não o avental do patch; restaurar tris originais da dobra (0 vértices dentro do cilindro da peça) + shade feather até 1,0 exato na costura (interior 0,85) + normais bilaterais. `max_local` d40/d55/d70 0,352/0,259/0,290, gap 1,185×D, interpenetração 0,0. Não fecha: dobra restaurada facetada/jagged com lineart lateral, domos claros/manchados (especular) vs tan liso do V30, sulco mais fraco. Dose d40/d55/d70 segue **Q26**, não decidida; rest invertido específico da pose ass. V30 f077 sem equivalente direto. Hide `dress_001*` 1, `panties_001*` ausente declarado, `body_010*` só DIAG magenta rotulado. Relatório sha256 `{before['costura14_rel']['sha256']}`, folha `{before['costura14_folha']['sha256']}`.

### [pacote-decisao-v19-2026-12-14] PELVE v14 — evidência nova para Q25 (sem pergunta nova)
- Veredito preservado (manifesto 159/159): **leitura/below/ass recuperados a meio caminho, halo voltou — dose intermediária não é vitória limpa.** Feather 0,60 (v12 0,38/v13 0,82; ass 0,50), `SKIN_T` meio caminho, saturação intermediária em todas as poses; roseta definida sem mancha difusa do v13, below com gradiente/coluna orgânica; **halo pálido voltou e passou do v12** (amazon rear 164→3→349, ass rear 665→136→759). `max_local` amazon b/c/d 2,22/2,24/2,21, cum 2,72→3,76→3,05 (ainda acima do v12); midwide 0 px rosa (evidência D2). Aprendizado registrado pela frente: saturação do núcleo e fusão de borda são eixos separados — v15 candidata = núcleo v14 + feather 0,70–0,75 + `SKIN_T` perto do v13, ass dose menor (citado como dela, não presumido aqui). Cap/D2/dose seguem **Q25**. Hibana tem desenho externo modelado na pelve; falta leitura plena e canal interno (futuro). V30 declarado por vista (base sem equivalente direto; ass/ride aprox; amazon mesma pose não provada; cum fora do quadro). Hide só `dress_001*` nos 48 logs, `body_010*` visível normativo; DIAG/SINT rotulados. Relatório sha256 `{before['pelve14_rel']['sha256']}`.

### [pacote-decisao-v19-2026-12-14] INFRA checkpoint 1z–1ad completas (sem pergunta de corpo)
- Auditorias de adoção v3 em sequência, manifesto 15/15 cada, nenhuma adoção sumiu, destino `tools/checkpoint_frentes/` segue pendente da folha D1–D7 real, nada integrado: **1z** adoção 92→95 (relatório sha256 `{before['infra1z_rel']['sha256']}`); **1aa** 95→101 (`{before['infra1aa_rel']['sha256']}`); **1ab** 101→107 (`{before['infra1ab_rel']['sha256']}`); **1ac** 107→110 (`{before['infra1ac_rel']['sha256']}`); **1ad** 110→114 (`{before['infra1ad_rel']['sha256']}`).
- Esta frente e o questionário v20 nasceram pelo kit v3 com biblioteca única e `--validar --estrito` ok.

### [pacote-decisao-v19-2026-12-14] SLOT render 2q–2s completos (sem pergunta de corpo; cordão real NO-GO)
- **2q** (22/22) JSON estrito + scan incompleto sinalizado (testes 101/101, adoção 0/14), **2r** (22/22) scan de código oculto/symlink sinalizado (106/106, 0/19), **2s** (22/22) roster invisível restante fechado (0/19): adoção segue 0 nas vivas auditadas, store/ack/cordão reais não executados, **cordão real NO-GO**, nenhum Godot/frente viva tocado, fila não declarada único caminho. Relatórios sha256 2q `{before['slot2q_rel']['sha256']}`, 2r `{before['slot2r_rel']['sha256']}`, 2s `{before['slot2s_rel']['sha256']}`.

### [pacote-decisao-v19-2026-12-14] FOLHA/VEREDITO ID 3c–3d completos (sem pergunta de corpo; C2/passe de ID pendentes)
- **3c** (manifesto 21/21; relatório sha256 `{before['folhaid3c_rel']['sha256']}`): desenho C2 pré-registrado (largura 2,0/2,828/4,0 × borda/pele × d_vis, n=30/estrato, 180 jobs, critérios herdado ≥29/30 e forte90 30/30 sem misturar), plano 180/180, testes 35/35, piloto 18 excluído do confirmatório (dose manda), biblioteca única `kit_folha_id.py`; auditoria: nenhuma frente prioritária adotou o manifesto de folha (1 demo estrito-ok). C2 e passe de ID real pendentes de janela exclusiva — nenhum limiar declarado.
- **3d** (30/30; `{before['folhaid3d_rel']['sha256']}`): guarda snapshot (1 Godot vivo → janela não livre, nada executado nem travado), executor guardado retomável (exit 3 sem janela, cache atômico, análise só 180/180), testes 19/19, adoção delta 0 nas prioritárias. Checklist liberável ≠ passe feito; demo sintético ≠ print do jogo.

### [pacote-decisao-v19-2026-12-14] COMMITS graduais rodada 6 parcial (registro; push pendente, esta frente não commita)
- Rodada 6 sem RELATORIO/manifesto/DONE próprio na hora do build — **não incorporada como entrega, sem presumir commits/HEAD/drain**. Rodadas 1–5 do v18 seguem: 78 commits locais aguardando push, HEAD `2f34d65868a3a9d866dc003686cd25dc9d2e3da8`, push pendente de palavra explícita nova do Lucas.

## Índice mestre anterior preservado integralmente (pacote v18, sha256 `{before['pacote_v18_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v18 na íntegra (snapshot em `fontes/INDICE_pacote_v18.md`, hash conferido), sem apagar nem reabrir. Em conflito de leitura, as entradas v19 acima são a coleta mais nova; em particular: o círculo nenhuma-dose/flat0,5-seguro ganha guardas v6–v10 (Q33), o salto x=0 do squeeze ganha blend v34/v35 (Q18), costura v13 ganha dobra restaurada v14 (Q26) e pelve v13 ganha dose intermediária v14 com halo de volta (Q25).

{master_old}
## Aprendizado / limites
- Portão fail-closed precisa de ordem e âncora: NaN virando dose (círculo v8), dispensa sem hide/V30 (v9) e centro=remedido no ápice H16 (v10) só aparecem provando os furos, não nos casos felizes.
- Salto de valor zerado ≠ normal lisa (squeeze v35): gradiente separa o vinco removível do resíduo intrínseco; continuidade maior na borda custa no centro.
- Flap era buraco, não avental (costura v14): DIAG magenta antes de dosar; fechar o domínio herdando a faceta low-poly não é dobra lisa.
- Dose não é um eixo só (pelve v14): núcleo saturado × borda fundida são eixos separados; meio caminho nos dois devolve o halo.
- Checkpoint kit v3 no nascimento (biblioteca única, `--estrito` ok) sem copiar/forkar; estado vivo fora do manifesto sha256, declarado. DIAG nunca vira validação; parcial sem trio não é entrega (lista no cabeçalho), sem presumir drain. Commits graduais registrados; esta frente não commita nem empurra.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE` nos dois diretórios; brief em `BRIEF.json`, julgamento em `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v19.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V19.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado acima). Próximo passo: Lucas responde `33_`/`35_`/`25_`/`26_`/`18_` quando quiser (parcial/adiar vale), prioridades perna/braços/mãos/rosto/círculo seguem nas frentes próprias. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v19",meta,"Índice mestre até v19 em INDICE.md. Círculo v6-v10 guardas nenhuma dose/flat0,5 seguro Q33; squeeze v34/v35 blend x=0 Q18; costura v14 Q26; pelve v14 Q25; infra 1z-1ad; slot 2q-2s NO-GO; folha-ID 3c/3d; commits rodada6 parcial, 78 locais push pendente. H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok."))
json.dump({"pacote":"pacote-decisao-v19-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"coleta":COLETA,"parciais_nao_incorporados":PARCIAIS,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
SEM=[
 {"frente":"Registros Lucas/prioridades","mapeia_para":"Q19 resolvida; Q4/Q16/Q17 dose tL sem objeto; Q20 ressalva viva; Q29 reordenada","motivo":"julgamento registrado, sem reabrir; commits graduais sem commit feio/reshape/tL, push pendente, rodada 6 parcial, esta frente não commita","folhas":[],"relatorio_sha256":None},
 {"frente":"círculo v6-v10 guardas offline nenhuma dose/flat0,5 seguro","mapeia_para":"Q33","motivo":"opções já perguntadas (flat0,5/flat0,7/nenhuma/patch); guardas executáveis mudam a segurança, não a pergunta; nenhuma dose presumida","folhas":[],"relatorio_sha256":before["circulo10_rel"]["sha256"]},
 {"frente":"squeeze v34-v35 blend x=0 offline","mapeia_para":"Q18","motivo":"dose já perguntada; blend/peso/largura são candidatas de render registradas, não decisão nova do Lucas nesta coleta","folhas":[],"relatorio_sha256":before["squeeze35_rel"]["sha256"]},
 {"frente":"costura v14 dobra restaurada","mapeia_para":"Q26","motivo":"dose d40/d55/d70 e direção já perguntadas; evidência nova não fecha o visual","folhas":["sheets/folha_decisao_32_costura_v14_Q26.png"],"relatorio_sha256":before["costura14_rel"]["sha256"]},
 {"frente":"pelve v14 dose intermediária halo de volta","mapeia_para":"Q25","motivo":"dose/cap/D2 já perguntados; v14 é opção intermediária registrada e v15 candidata é da frente, não presumida","folhas":["sheets/folha_decisao_33_pelve_v14_poses_Q25.png","sheets/folha_decisao_34_pelve_v14_ass_amazon_DIAG_Q25.png"],"relatorio_sha256":before["pelve14_rel"]["sha256"]},
 {"frente":"infra checkpoint 1z-1ad","mapeia_para":"sem pergunta de corpo","motivo":"auditoria de adoção 92→114, destino pendente, nada integrado","folhas":[],"relatorio_sha256":before["infra1ad_rel"]["sha256"]},
 {"frente":"slot render 2q-2s","mapeia_para":"sem pergunta de corpo","motivo":"cordão real NO-GO, fila não é único caminho","folhas":[],"relatorio_sha256":before["slot2s_rel"]["sha256"]},
 {"frente":"folha/veredito ID 3c-3d","mapeia_para":"sem pergunta de corpo","motivo":"desenho C2/executor guardado; C2 e passe de ID pendentes de janela exclusiva, adoção 0 nas prioritárias","folhas":[],"relatorio_sha256":before["folhaid3d_rel"]["sha256"]},
 {"frente":"commits graduais rodada 6 parcial","mapeia_para":"sem pergunta de corpo","motivo":"sem trio completo, não incorporada; 78 locais rodadas 1-5, push pendente de palavra explícita do Lucas","folhas":[],"relatorio_sha256":None},
]
qindice=f"""# Questionário decisão Lucas v20 (sem pergunta nova; Q1–Q35 preservadas) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v20-2026-12-14/` nascido pelo kit checkpoint v3 (biblioteca única, `--validar --estrito` ok; `front.json`=spec, brief=`BRIEF.json`): adendo a Q1–Q35, preservadas sem reabrir nem presumir resposta, **sem pergunta nova** porque nenhuma decisão realmente nova surgiu nesta coleta (círculo→Q33, squeeze→Q18, costura→Q26, pelve→Q25). {REG} Coleta completa até o build incorporada no pacote v19: {COLETA}. Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (folhas 32/33/34 do pacote v19; demais evidências nas folhas 01–31 do pacote). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida, ordem das opções não é preferência. Parciais sem trio verificável não incorporados, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

**Como responder:** ex. `33C` (círculo nenhuma dose), `33A` (flat0,5 seguro), `35B` (rótula1+legfix0), `25_` (pelve v14 dose intermediária), `26_` (costura v14), `18_` (squeeze v34/v35 blend) — pode responder parcial, fora de ordem, ou “adiar”. Q19 não precisa de resposta (H16 fechado/perfeito 13:08); Q4/Q16/Q17 dose tL sem objeto (tL rejeitado 13:29, pré-tL).

## Folhas v20
{sheet_lines(qmeta)}

## Sem pergunta nova (mapeamento, evidência no pacote v19)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q35 (preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK (**tL rejeitado 13:29, pré-tL**) · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça (v14 distal centerline) · Q10 fluido (v25) · Q11 cabelo (16a–e) · Q12 câmeras · Q13–Q15 rosto (D w50/w100 opção nova) · Q16 bdose/Q17 npdose-thdose (**dose tL sem objeto, rejeitado**) · Q18 squeeze (**evidência v34/v35 blend x=0**) · Q19 H16 **RESOLVIDA/FECHADA — perfeito 13:08** · Q20 barriga (v8 + **ressalva viva círculo; dose do círculo é Q33**) · Q21a manga B/C · Q22 boca (v16) · Q23 braços antecipada (substituída Q31) · Q24 panties (v11) · Q25 pelve (**evidência v14 dose intermediária, halo de volta**) · Q26 costura (**evidência v14 dobra restaurada**) · Q27/Q28 titjob (protoV histórica) · Q29 prioridade unificado (**reordenada: perna/braços/mãos/rosto/círculo**) · Q30 decurl d50 · Q31 braços (v6/v6b) · Q32 dedo mãos v15 · Q33 círculo (**evidência v6–v10 guardas: nenhuma dose/flat0,5 seguro**) · Q34 perna dose da pilha (P4) · Q35 perna rótula/legfix. Índices anteriores: pacote v18 sha256 `{before['pacote_v18_indice_snapshot']['sha256']}`, questionário v19 sha256 `{before['quest_v19_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q35 nem o já julgado; nenhuma pergunta nova porque blend/peso (squeeze), dose intermediária (pelve) e dobra restaurada (costura) são evidência/opção dentro das perguntas existentes. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Nenhuma dose do círculo presumida: guardas v6–v10 protegem a decisão, decisão segue do Lucas na Q33.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE`; brief `BRIEF.json`, julgamento `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v20.py` (mesmo gerador do pacote v19). JSON: `questionario.json`. Manifesto: `MANIFESTO_V20.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado). Próximo passo: Lucas responde `33_`/`35_`/`25_`/`26_`/`18_` quando quiser (parcial/adiar vale). 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v20 (sem pergunta nova, Q1-Q35)",qmeta,"Responder 33_/35_/25_/26_/18_ (parcial/adiar vale). Costura v14, pelve v14."))
json.dump({"pacote":"decisoes-lucas-v20-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"registros_lucas":REG,"adendo_de":"Q1–Q35 preservadas sem reabrir; Q19 RESOLVIDA/FECHADA; Q4/Q16/Q17 dose tL sem objeto (rejeitado); nenhuma pergunta nova","como_responder":"33_/35_/25_/26_/18_ etc. (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","perguntas_novas":[],"sem_pergunta_nova":SEM,"parciais_nao_incorporados":PARCIAIS,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v20-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
src=pathlib.Path(__file__).resolve(); dst=(que/"make_decisoes_v20.py").resolve()
if src!=dst: shutil.copy(src,dst)
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
for out,name in [(pac,"MANIFESTO_V19.sha256"),(que,"MANIFESTO_V20.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
            lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos (estado vivo checkpoint fora, declarado)")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
