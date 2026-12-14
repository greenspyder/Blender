import hashlib, json, pathlib, html, shutil
from PIL import Image
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
gen21=(S/"pacote-decisao-v21-2026-12-14/make_pacote_v21.py").read_text()
ns={}
exec(gen21[:gen21.index("\npac=S/")],ns)
SRC=ns["SRC"]; SHEETS=ns["SHEETS"]; bands=ns["bands"]; build=ns["build"]
CLAUSE=ns["CLAUSE"]; HIDE=ns["HIDE"]; sha=ns["sha"]
def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"
SRC.update({
 "pacote_v21_indice_snapshot":"scratch/pacote-decisao-v22-2026-12-14/fontes/INDICE_pacote_v21.md",
 "quest_v22_indice_snapshot":"scratch/pacote-decisao-v22-2026-12-14/fontes/INDICE_questionario_v22.md",
 "pelve15_poses":"scratch/pelve-v15-2026-12-14/out/folha_v15_poses_v12_v13_v14_v15_v30.png",
 "pelve15_amazon":"scratch/pelve-v15-2026-12-14/out/folha_v15_amazon_variantes_v30.png",
 "pelve15_leitura":"scratch/pelve-v15-2026-12-14/out/folha_v15_poses_leitura_v30.png",
 "pelve15_ass":"scratch/pelve-v15-2026-12-14/out/folha_v15_ass_dose_v30.png",
 "pelve15_diag":"scratch/pelve-v15-2026-12-14/out/folha_v15_diag_e_motion.png",
 "pelve15_rel":"scratch/pelve-v15-2026-12-14/RELATORIO_V15.md",
 "costura17_folha":"scratch/nadegas-costura-v17-2026-12-14/sheets/folha_costura_v17.png",
 "costura17_rel":"scratch/nadegas-costura-v17-2026-12-14/RELATORIO.md",
 "saia7_folha":"scratch/saia-v7-2026-12-14/folhas/folha_complemento_saia_v6a_v7_v30.png",
 "saia7_semroupa":"scratch/saia-v7-2026-12-14/folhas/folha_semroupa_v6a_v7.png",
 "saia7_diag":"scratch/saia-v7-2026-12-14/folhas/folha_diag_saia_v7_v30.png",
 "saia7_rel":"scratch/saia-v7-2026-12-14/RELATORIO_SAIA_V7.md",
 "boca18_folha":"scratch/boca-blow-v18-2026-12-14/sheets/folha_blow_v18_v30.png",
 "boca18_rel":"scratch/boca-blow-v18-2026-12-14/RELATORIO.md",
 "perna5_v30":"scratch/perna-titjob-aplicacao-v5-2026-12-14/sheets/folha_v30_contato_v5.png",
 "perna5_zoom":"scratch/perna-titjob-aplicacao-v5-2026-12-14/sheets/folha_zoom_pe_v5.png",
 "perna5_perfil":"scratch/perna-titjob-aplicacao-v5-2026-12-14/sheets/folha_perfil_contato_v5.png",
 "perna5_rel":"scratch/perna-titjob-aplicacao-v5-2026-12-14/RELATORIO.md",
 "rosto4_close":"scratch/rosto-prioridade-v4-2026-12-14/sheets/folha_close8_L75P50_v30.png",
 "rosto4_combos":"scratch/rosto-prioridade-v4-2026-12-14/sheets/folha_combos_close_v30.png",
 "rosto4_diag":"scratch/rosto-prioridade-v4-2026-12-14/sheets/folha_perfil_DIAG_combos_v30.png",
 "rosto4_34":"scratch/rosto-prioridade-v4-2026-12-14/sheets/folha_tresquartos_perfil_L75P50_v30.png",
 "rosto4_rel":"scratch/rosto-prioridade-v4-2026-12-14/RELATORIO.md",
 "rosto5_rel":"scratch/rosto-prioridade-v5-2026-12-14/RELATORIO.md",
 "rosto6_rel":"scratch/rosto-prioridade-v6-2026-12-14/RELATORIO.md",
 "commits14_rel":"scratch/checkpoints-graduais-rodada14-fidelidade-v30-2026-12-14/RELATORIO.md",
})
for v in range(14,19): SRC[f"barriga{v}_rel"]=f"scratch/barriga-umbigo-v{v}-2026-12-14/RELATORIO.md"
for v in (18,19,20): SRC[f"circulo{v}_rel"]=f"scratch/circulo-preto-barriga-titjob-v{v}-2026-12-14/RELATORIO.md"
for v in (42,43): SRC[f"squeeze{v}_rel"]=f"scratch/titjob-squeeze-v{v}-2026-12-14/RELATORIO_V{v}.md"
for c in ("an","ao","ap"): SRC[f"infra1{c}_rel"]=f"scratch/infra-checkpoint-auditoria-1{c}-2026-12-14/RELATORIO.md"
for c in "xy": SRC[f"slot2{c}_rel"]=f"scratch/infra-render-slot-ack-2{c}-2026-12-14/RELATORIO.md"
for c in "mnopqr": SRC[f"folhaid3{c}_rel"]=f"scratch/infra-folha-veredito-id-3{c}-2026-12-14/RELATORIO.md"
assert sha(W/SRC["pacote_v21_indice_snapshot"])=="1682e50cebb742bac521e2864e9db5f2653cd0c344592b1ef2747786486b766a"
assert sha(W/SRC["quest_v22_indice_snapshot"])=="9060c82388ba2437bfbb28e374e1369b2fcc9c5c754ed3a626d331e372706bca"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
ns["SRC"]=SRC; ns["before"]=before
build.__globals__["SRC"]=SRC; build.__globals__["before"]=before
SHEETS=SHEETS+[
 ("folha_decisao_44_pelve_v15_Q25_DIAG.png","PELVE v15 fusão de borda — halo rearlow/readlow ao nível v13 sem perder leitura; zoom rear com moldura residual (Q25, DIAG rotulado)",
  ["Núcleo v14 congelado, só feather 0,72/SKIN_T escuro: halo rearlow/readlow caiu ao nível v13 com rosa/saturação perto do v14; zoom rear ainda moldura bege residual e contraste below base/ride/ass piorou. Cap/D2/dose não decididos, não empilhar/integrar. Desenho externo modelado existe; canal interno futuro.",
   "V30 base sem equivalente direto; ass f_077/ride f_020 aprox. sem mesmo enquadramento; amazon f_070 mesma pose não provada; cum f_092 pelve fora do quadro — declarado. Hide só dress_001*+panties_001* normativo, body_010* visível; DIAG diagv15b separado/rotulado, nunca validação."],
  bands("pelve15_poses",2,"pelve v15 poses v12-v15 V30 sem equivalente direto declarado")+bands("pelve15_amazon",1,"pelve v15 amazon variantes")+bands("pelve15_leitura",1,"pelve v15 leitura")+bands("pelve15_ass",1,"pelve v15 ass dose")+bands("pelve15_diag",1,"pelve v15 DIAG motion SINT rotulado")),
 ("folha_decisao_45_costura_v17_Q26_DIAG.png","COSTURA nádegas v17 tuck geométrico — slab some, outline lateral e max_local sobem (Q26, DIAG rotulado)",
  ["Apron/core recolhidos atrás da saia + extensão lateral: placas centrais sumiram, ride diff0, domos exatos — mas max_local subiu (0,30–0,56), d40 interpenetra ao eixo e outline lateral persiste. Dose d40/d55/d70 não decidida, não integrar.",
   "V30 f077 sem equivalente direto de enquadramento — declarado. Hide normativo só dress_001*+panties_001* (panties ausente na cena, probe=0 declarado), nunca body_010* fora do DIAG rotulado."],
  bands("costura17_folha",2,"costura v17 ass ride V30 f077 sem equivalente direto DIAG rotulado")),
 ("folha_decisao_46_saia_v7_cintura_DIAG.png","SAIA v7 target ride fragmentos torso/hip_ass — fenda de cintura fecha, buraco central persiste (sem pergunta nova, DIAG rotulado)",
  ["Target novo corr_hip_flex_ride nos fragmentos sem target: pares de cintura melhoram, corpo intocado sem roupa max_local 0,0 16/16, cap 25×50 indistinguível nestas vistas — mas buraco de pele central persiste (pele atravessando painel). Dose não decidida, não integrar.",
   "V30 sem equivalente direto declarado nas folhas-fonte. Hide sem-roupa só dress_001*+panties_001* (11 ocultas); body_010* oculto só no DIAG rotulado, nunca normativo."],
  bands("saia7_folha",2,"saia v7 complemento v6a v7 V30 sem equivalente direto")+bands("saia7_semroupa",2,"saia v7 sem roupa corpo intocado")+bands("saia7_diag",1,"saia v7 DIAG rotulado")),
 ("folha_decisao_47_boca_v18_Q22_DIAG.png","BOCA/blow v18 hug maioria + haste sobre o anel — wide/conexão e max_local não fecham (Q22/Q7, DIAG rotulado)",
  ["Morph seal_hug + centerline rígida + staging lento: lip_hug contato 0,655, haste sobre o anel lê entrando, antecipação/sucção/bloqueio/limite preservados — mas wide flutua, ponte pelve não lê conexão, max_local 41,9/48,4 piorou. Dose da peça/D2 não decididas, não integrar.",
   "V30 close cabeça+torso; wide sem equivalente direto — declarado. Hide normativo só dress_001*+panties_001* (panties ausente probe=0 declarado), body_010* nunca oculto no normativo; DIAG diag_ringoff rotulado separado."],
  bands("boca18_folha",3,"boca v18 fases V30 wide sem equivalente direto DIAG rotulado")),
 ("folha_decisao_48_perna_aplicacao_v5_Q34_Q35.png","PERNA aplicação v5 compensação contato pé — F5 tornozelo resolve sem custo, F10 pede quadril/raiz (Q34/Q35)",
  ["Sobre fusão P5+P3: F5 tornozelo −12,64° fecha pé sem custo (margem/peito disp 0); F10 tornozelo satura, quadril fecha ao preço de margem/joelho, raiz fecha ao preço de peito disp 30,1 mm. Dose P3long5×10/cauda/via de contato/stack/rótula-legfix abertas, não presumidas; centro/diamante é pelve. Perna v6 parcial sem trio, não incorporada.",
   "V30 f080 sem equivalente direto de perna inteira — declarado conforme frente. Hide só dress_001*+panties_001* normativo, nunca body_010*."],
  bands("perna5_v30",1,"perna v5 contato V30 f080 sem equivalente direto")+bands("perna5_zoom",1,"perna v5 zoom pe")+bands("perna5_perfil",1,"perna v5 perfil contato")),
 ("folha_decisao_49_rosto_v4_combos_Q13_Q15_DIAG.png","ROSTO v4 combos L75/100×P25/50/75 + receita transplantável — L75 opção discreta real, dose aberta (Q13–Q15, DIAG rotulado)",
  ["L75 boca cheia mais fina que L100 sem regressão cum/olhos; P25→75 escolha visível de perfil no DIAG. Receita por material+vértices pronta p/ transplante em pacote fechado; v5/v6 guardas offline sem avanço visual. Dose A/B/C/D/E + pesos L/P não decidida, não integrar; manifesto v4 divergente declarado (1 bad/4 miss nome nu), hashes das folhas conferidos com arquivo.",
   "V30 sem equivalente direto de close/perfil (contexto f_001/f_040/f_080 declarado). Hide só dress_001*+panties_001* hidden=11, nunca body_010* normativo (casaco visível); DIAG sem cards rotulado separado."],
  bands("rosto4_close",1,"rosto v4 close8 L75P50 V30 sem equivalente direto")+bands("rosto4_combos",1,"rosto v4 combos close")+bands("rosto4_34",1,"rosto v4 tresquartos perfil")+bands("rosto4_diag",1,"rosto v4 perfil DIAG combos rotulado")),
]
pac=S/"pacote-decisao-v22-2026-12-14"; que=S/"decisoes-lucas-v23-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_44","folha_decisao_45","folha_decisao_46","folha_decisao_47","folha_decisao_48","folha_decisao_49"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
REG=("Lucas 2026-12-14 13:08: **H16 perfeito/fechado, Q19 resolvida, peito não iterar**. "
 "13:29: **tL rejeitado, voltar ao pré-tL; vestido ok; prioridade perna bugada/braços/mãos/rosto** — Q4/Q16/Q17 dose tL sem objeto. "
 "13:45: **círculo preto na barriga titjob** — ressalva viva sobre Q20; causa provada no v17 (dent/normal, Q33), guardas offline v6–v20 sem apagar a ressalva. "
 "14:50: **commits graduais mesmo parcial verificado, sem commit feio/reshape/tL** — rodada 14 completa (HEAD `1b0264820cc96881ab869a84f1e1ef3a13f7b46a`, 171 locais), push aguarda palavra explícita do Lucas; esta frente não commita nem empurra. "
 "Prioridades: **perna/braços/mãos/rosto/círculo**.")
COLETA=("pelve v15 fusão de borda (folha 44, manifesto 127/127, Q25), costura nádegas v17 tuck (folha 45, manifesto 42/42, Q26), "
 "saia v7 target ride fragmentos (folha 46, manifesto 137/137, sem pergunta nova), boca/blow v18 hug maioria (folha 47, manifesto 192/192, Q22/Q7), "
 "barriga v14/v15/v16/v17/v18 guardas offline (13/14/17/13/20 furos fechados, Q20), círculo v18/v19/v20 guardas offline (14/14 cada, Q33), "
 "squeeze v42/v43 offline sem folha (17/17 cada, guarda 49/49→57/57, snapshot BLOQUEADO exit2, Q18), "
 "perna aplicação v5 compensação contato pé (folha 48, manifesto 141/141, Q34/Q35; v6 parcial sem trio não incorporada), "
 "rosto v4 combos L75/100 (folha 49, manifesto divergente declarado 1 bad/4 miss nome nu, Q13–Q15) + v5 preflight/v6 guarda offline sem avanço visual, "
 "infra checkpoint auditoria 1an/1ao/1ap (15/15 cada, adoção janelas 163/164), slot render 2x/2y (cordão NO-GO), "
 "folha/veredito ID 3m/3n/3o/3p/3q/3r (21/21 cada, adoção 0 prioritárias), commits graduais rodada 14 (HEAD `1b0264820cc96881ab869a84f1e1ef3a13f7b46a`, 171 locais, push aguarda palavra do Lucas)")
PARCIAIS=("corpo-unificado-v11, fluido-v26, cabelo-depois17, titjob-protoW, maos-v16 (folhas sem RELATORIO/manifesto), "
 "titjob-bracos-v7 (só RELATORIO_v6_ref), panties-pele-v12, peca-pelve-v16 (só RELATORIO_V15), perna-titjob-aplicacao-v6 (sem DONE/RELATORIO/manifesto), "
 "perna-titjob-v4 (RELATORIO+manifesto sem DONE), barriga-umbigo-v19 (sem trio), nadegas-domo-entradas-v1, tM (sem trio localizável)")
master_old=(W/SRC["pacote_v21_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v22 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14+v15+v16+v17+v18+v19+v20+v21+v22 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v22-2026-12-14/` nascido pelo kit checkpoint v3 (`gerar_frente_v3.py`, biblioteca única via PYTHONPATH, `--validar --estrito` ok nos dois diretórios; `front.json`=spec, brief=`BRIEF.json`, plan/run, julgamento manual só após olhar as folhas) — regenera folhas 01–43 do pacote v21 a partir das fontes (recortes 1:1 refeitos) e incorpora somente coletas completas posteriores até o build por trio/hash integral conferido com arquivo (prefixo não é hash): {COLETA}. {REG} Originais v21/v22 relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido (recomendação registrada de frente-fonte é citada como dela, não presumida aqui). {HIDE} **Nenhuma pergunta nova** — todo o resto mapeia sem duplicar (pelve v15→Q25, costura v17→Q26, saia v7 sem Q, boca v18→Q22/Q7, barriga v14–v18→Q20, círculo v18–v20→Q33, squeeze v42/v43→Q18, perna v5→Q34/Q35, rosto v4–v6→Q13–Q15, infra/slot/folha-ID/commits sem pergunta de corpo). Q1–Q35 preservadas; parcial/adiar vale. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado nas fontes anteriores. Parciais/restart sem trio verificável na hora do build NÃO incorporados como entrega, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

## Folhas v22 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v22 sobre o mestre v21 (sem apagar o registro anterior)
- Pelve v14→v15 fusão de borda (44, Q25); costura v16→v17 tuck geométrico (45, Q26); saia v6→v7 target ride fragmentos (46, sem Q); boca v17→v18 hug maioria/haste sobre anel (47, Q22/Q7); perna v4→v5 compensação contato pé (48, Q34/Q35; v6 parcial fora); rosto v3→v4 combos L75/100 (49, Q13–Q15) + v5/v6 guardas offline.
- **Círculo: guardas v15–v17 ganham v18–v20** (acessório prefixo/2º run, qualificador+mesh, nó composto 2ª haste/folha debug-fold); dose segue não decidida (nenhuma dose/flat0,5 seguro, Q33), trio aberto/fila ocupada, sem render novo.
- **Squeeze: guarda ganha GLB-único/checkpoint-real/folha-mínima (v42 49/49) e formato MANIFESTO.json+RELATORIO.md/fila-3× (v43 57/57, Q18)** — snapshot segue BLOQUEADO exit2; dose/peso abertos, sem compilar/renderizar.
- Barriga guardas v10–v13 ganham v14–v18 offline (13/14/17/13/20 furos); dose zD×zM×zE/D2 seguem Q20, nenhum render novo.
- Infra checkpoint 1am→1an→1ao→1ap (janelas 163/164), slot 2w→2x→2y (cordão real segue NO-GO), folha/veredito ID 3l→3m→3n→3o→3p→3q→3r (adoção 0 nas prioritárias, C2/passe de ID pendentes de janela exclusiva).
- **Commits graduais rodada 14 completa: HEAD `1b0264820cc96881ab869a84f1e1ef3a13f7b46a`, 171 commits locais — push aguarda palavra explícita do Lucas**; esta frente não commita/empurra.
- **H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok.**
- Cadeia regenerada: folhas 01–43 refeitas das mesmas fontes do v21 (recortes reverificados), mestre v21 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`.

## Índice mestre — entradas v22

### [pacote-decisao-v22-2026-12-14] Registros Lucas + prioridades (sem reabrir o julgado)
- {REG}
- Efeito nas perguntas: Q19 resolvida (H16); Q4/Q16/Q17 dose tL sem objeto; Q25 com fusão de borda v15; Q26 com tuck v17; Q22/Q7 com hug v18; Q20 com guardas v14–v18 e ressalva viva, Q33 com guardas v18–v20 (nenhuma dose/flat0,5 seguro); Q18 com guarda v42/v43; Q13–Q15 com combos L75/100 v4; Q34/Q35 com compensação contato v5; Q29 prioridade perna/braços/mãos/rosto/círculo. Commits graduais não autorizam commit feio/reshape/tL nem push sem palavra explícita.

### [pacote-decisao-v22-2026-12-14] PELVE v15 — fusão de borda (Q25, sem pergunta nova)
- Veredito preservado (manifesto 127/127; relatório sha256 `{before['pelve15_rel']['sha256']}`, folha poses `{before['pelve15_poses']['sha256']}`): **halo rearlow/readlow caiu ao nível v13 sem perder a leitura do v14 (separação núcleo/borda confirmada em parte), mas zoom rear mantém moldura bege residual acima de v13 e contraste below base/ride/ass piorou — não é vitória limpa, não empilhar.** Cap/D2/dose seguem **Q25**. Desenho externo modelado existe na pelve; canal interno é futuro. V30 declarado (base sem equivalente direto; ass/ride aprox.; amazon mesma pose não provada; cum fora do quadro). Hide só `dress_001*`+`panties_001*` normativo; DIAG rotulado.

### [pacote-decisao-v22-2026-12-14] COSTURA nádegas v17 — tuck geométrico (Q26, sem pergunta nova)
- Veredito preservado (manifesto 42/42; relatório sha256 `{before['costura17_rel']['sha256']}`, folha `{before['costura17_folha']['sha256']}`): **tuck fechou o slab que o AO da v16 não fechava (placas centrais sumiram, ride diff0, domos exatos), mas `max_local` subiu, d40 interpenetra ao eixo e outline lateral persiste — não integrar.** Próxima alavanca registrada: fairing do campo de tuck; dose d40/d55/d70 segue **Q26**. V30 f077 sem equivalente direto; `panties_001*` ausente na cena declarado; DIAG rotulado.

### [pacote-decisao-v22-2026-12-14] SAIA v7 — target ride fragmentos (sem pergunta nova, dose aberta registrada)
- Veredito preservado (manifesto 137/137; relatório sha256 `{before['saia7_rel']['sha256']}`): **target novo nos fragmentos torso/hip_ass fecha a fenda de cintura medida com corpo intocado (sem roupa `max_local` 0,0 16/16), cap 25×50 indistinguível — mas buraco de pele central persiste; não integrar.** Dose não decidida e sem Q própria nesta coleta (vestido ok, baixa prioridade). Hide sem-roupa só `dress_001*`+`panties_001*`, `body_010*` só DIAG rotulado.

### [pacote-decisao-v22-2026-12-14] BOCA/blow v18 — hug maioria + haste sobre o anel (Q22/Q7, sem pergunta nova)
- Veredito preservado (manifesto 192/192; relatório sha256 `{before['boca18_rel']['sha256']}`, folha `{before['boca18_folha']['sha256']}`): **haste sobre o anel e hug fecharam (lip_hug contato 0,655, gramática antecipação/sucção/bloqueio/limite preservada), mas wide flutua sem ler conexão, `max_local` piorou (41,9/48,4) e morph precisa portar p/ `.blend` — não integrar.** Dose da peça/D2 seguem abertas (**Q22/Q7**). Wide sem equivalente direto no V30 declarado; `panties_001*` ausente declarado; DIAG rotulado.

### [pacote-decisao-v22-2026-12-14] BARRIGA v14–v18 guardas offline (Q20, sem pergunta nova)
- **v14** fecha 13 furos da v13 (`{before['barriga14_rel']['sha256']}`), **v15** 14 da v14 (`{before['barriga15_rel']['sha256']}`), **v16** 17 da v15 (`{before['barriga16_rel']['sha256']}`), **v17** 13 da v16 (`{before['barriga17_rel']['sha256']}`), **v18** 20 da v17 (`{before['barriga18_rel']['sha256']}`) — unificado/pelve/círculo abertas + fila ocupada, decisão BLOQUEADO nos casos de furo, nenhum render novo, dose zD×zM×zE/D2 seguem **Q20** não decididas. Barriga v19 parcial sem trio, não incorporada.

### [pacote-decisao-v22-2026-12-14] CÍRCULO v18–v20 offline — guardas da decisão, nenhuma dose (Q33; Q20 ressalva viva)
- Todas offline sem render (trio aberto/fila ocupada/sem GLB único), manifesto 14/14 cada, snippet byte-idêntico, doses nascem 0. Dose inalterada: **nenhuma dose se fechar liso; fill10+flat0,5 seguro se reaparecer** — Q33 segue a pergunta, nenhuma dose presumida.
- **v18** acessório por prefixo/2º run, lista sha reusado, folha diag/referência/fold (relatório sha256 `{before['circulo18_rel']['sha256']}`); **v19** qualificador acessório/genérico+mesh, folha concatenada, fold não-canônico (`{before['circulo19_rel']['sha256']}`); **v20** nó composto 2ª haste, folha debug/teste/old/nobody, fold sinônimo/plural (`{before['circulo20_rel']['sha256']}`).

### [pacote-decisao-v22-2026-12-14] SQUEEZE v42–v43 offline — guarda endurecida, snapshot bloqueado (Q18, sem pergunta nova, sem folha)
- **v42** GLB-único/checkpoint-real/folha-mínima provada 49/49 (17/17; relatório sha256 `{before['squeeze42_rel']['sha256']}`), **v43** formato `MANIFESTO.json`+`RELATORIO.md` aceito, fila-3×/checkpoint-real-kit/GLB-autocontido provada 57/57 (17/17; `{before['squeeze43_rel']['sha256']}`): snapshot novo único **BLOQUEADO exit2 nas duas** (trio sem fechamento hash+folha+GLB, fila Godot). Dose/Q18/tdose/h/peso abertos, nada compilado/renderizado/adotado.

### [pacote-decisao-v22-2026-12-14] PERNA aplicação v5 — compensação contato pé (Q34/Q35, sem pergunta nova; v6 parcial fora)
- Veredito preservado (manifesto 141/141; relatório sha256 `{before['perna5_rel']['sha256']}`): **F5 tornozelo resolve o contato sem custo (margem/peito disp 0); F10 tornozelo satura (−0,010 m), quadril fecha ao preço de margem/joelho e raiz ao preço de peito disp 30,1 mm — julgar contato pelo peito, não só pelo pé.** Dose P3long5×10, cauda, via de contato, stack (Q34) e rótula/legfix (Q35) abertas, não presumidas; centro/diamante é pelve. **Perna aplicação v6 parcial (sem DONE/RELATORIO/manifesto na hora do build) NÃO incorporada**, sem presumir veredito/dose. V30 f080 sem equivalente direto de perna inteira; hide só `dress_001*`+`panties_001*`.

### [pacote-decisao-v22-2026-12-14] ROSTO v4–v6 — combos L75/100 + guardas offline (Q13–Q15, sem pergunta nova)
- **v4 combos** (relatório sha256 `{before['rosto4_rel']['sha256']}`; manifesto divergente declarado 1 bad/4 miss de nome nu, hashes das folhas conferidos com arquivo nesta coleta): **L75 é opção real mais discreta (boca cheia mais fina que L100, sem regressão cum/olhos), P25→75 é escolha visível de perfil no DIAG, receita transplantável por material+vértices pronta p/ pacote fechado.** **v5 preflight offline** (`{before['rosto5_rel']['sha256']}`) e **v6 guarda** (`{before['rosto6_rel']['sha256']}`, 15 furos da v5 fechados) sem avanço visual — segurança de integração, nenhum render novo. Dose A/B/C/D/E + pesos L/P segue **Q13–Q15**, não presumida. V30 sem equivalente direto de close/perfil; hide `dress_001*`+`panties_001*` hidden=11; DIAG rotulado.

### [pacote-decisao-v22-2026-12-14] INFRA checkpoint 1an–1ap completas (sem pergunta de corpo)
- Auditorias de adoção v3 em sequência (15/15 cada), destino `tools/checkpoint_frentes/` segue pendente, nada integrado: **1an** (relatório sha256 `{before['infra1an_rel']['sha256']}`); **1ao** (`{before['infra1ao_rel']['sha256']}`); **1ap** (`{before['infra1ap_rel']['sha256']}`, marcador nas janelas 163/164).
- Esta frente e o questionário v23 nasceram pelo kit v3 com biblioteca única e `--validar --estrito` ok.

### [pacote-decisao-v22-2026-12-14] SLOT render 2x–2y completos (sem pergunta de corpo; cordão real NO-GO)
- **2x** sem-extensão/web/peek, ofuscado/spawn, nível3/aninhado3 (relatório sha256 `{before['slot2x_rel']['sha256']}`); **2y** peek textual/grande, wrapper/dinâmico, nível4/store/bak (`{before['slot2y_rel']['sha256']}`): ensaio 14 cenários 0 violações nas duas, **cordão real segue NO-GO**, fila não declarada único caminho, nenhum Godot/frente viva tocado.

### [pacote-decisao-v22-2026-12-14] FOLHA/VEREDITO ID 3m–3r completos (sem pergunta de corpo; C2/passe de ID pendentes)
- Guarda snapshot com recusa provada e auditoria de adoção delta em sequência, manifesto 21/21 cada: **3m** (`{before['folhaid3m_rel']['sha256']}`), **3n** (`{before['folhaid3n_rel']['sha256']}`), **3o** (`{before['folhaid3o_rel']['sha256']}`), **3p** (`{before['folhaid3p_rel']['sha256']}`), **3q** (`{before['folhaid3q_rel']['sha256']}`), **3r** (`{before['folhaid3r_rel']['sha256']}`). Adoção continua 0 nas prioritárias, C2 e passe de ID real pendentes de janela exclusiva — nenhum limiar declarado, nenhum render executado/travado.

### [pacote-decisao-v22-2026-12-14] COMMITS graduais rodada 14 completa (registro; push pendente, esta frente não commita)
- Rodada 14 (relatório sha256 `{before['commits14_rel']['sha256']}`), só parcial verificado, sem commit feio/reshape/tL; coletou squeeze v41, folha 3l/3m, infra 1am/1an, barriga v14 + índice, com divergências declaradas fora (perna v3, rosto v3/v4 manifestos divergentes). **HEAD final `1b0264820cc96881ab869a84f1e1ef3a13f7b46a`, 171 commits locais** à frente da ref local stale. **Push documental aguarda palavra nova explícita do Lucas** — sem push/fetch/rebase/force nesta frente.

## Índice mestre anterior preservado integralmente (pacote v21, sha256 `{before['pacote_v21_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v21 na íntegra (snapshot em `fontes/INDICE_pacote_v21.md`, hash conferido), sem apagar nem reabrir. Em conflito de leitura, as entradas v22 acima são a coleta mais nova; em particular: pelve ganha fusão de borda v15 (Q25), costura ganha tuck v17 (Q26), boca ganha hug v18 (Q22/Q7), perna ganha compensação contato v5 (Q34/Q35), rosto ganha combos L75/100 v4 (Q13–Q15), círculo/squeeze/barriga ganham guardas offline (Q33/Q18/Q20).

{master_old}
## Aprendizado / limites
- Halo oblíquo e moldura de zoom são eixos distintos (pelve v15): feather largo resolve rearlow/readlow, anel imediato da roseta é o residual; contraste below pode piorar ao fundir.
- Slab era geometria protrudindo (costura v17): recolher atrás da saia apaga a placa que AO só casava em tom; cobertura lateral ≠ feather de profundidade (outline persiste).
- Par de fronteira melhorando ≠ buraco visível fechando (saia v7): métrica de costura saturou como proxy; buraco central é pele atravessando painel.
- Offset haste×anel era staging+oclusão, não âncora (boca v18): medir projeção antes de mover geometria; hug de malha não fecha só com osso, morph radial fecha maioria; ponte sozinha não faz o wide ler conectado.
- Tornozelo satura, quadril cobra margem, raiz cobra peito (perna v5): julgar contato pelo peito/H16, não só pelo pé; cauda e centro invariantes ao contato.
- L75×L100 e P25×P75 são eixos legíveis em vistas diferentes (rosto v4); receita por material+vértices com abortos, e guarda offline fecha transplante silencioso (v5/v6) sem avanço visual.
- Guardas offline (barriga/círculo/squeeze) protegem a decisão sem decidir dose; snapshot bloqueado não autoriza render depois.
- Checkpoint kit v3 no nascimento (biblioteca única, `--estrito` ok) sem copiar/forkar; estado vivo fora do manifesto sha256, declarado. DIAG nunca vira validação; parcial sem trio não é entrega (lista no cabeçalho), sem presumir drain. Commits graduais registrados; esta frente não commita nem empurra.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE` nos dois diretórios; brief em `BRIEF.json`, julgamento em `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v22.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V22.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado acima). Próximo passo: Lucas responde `25_`/`26_`/`22_`/`34_`/`35_`/`13-15_`/`33_`/`20_`/`18_` quando quiser (parcial/adiar vale), prioridades perna/braços/mãos/rosto/círculo seguem nas frentes próprias. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v22",meta,"Índice mestre até v22 em INDICE.md. Pelve v15 Q25; costura v17 Q26; saia v7; boca v18 Q22; barriga v14-v18 Q20; círculo v18-v20 Q33; squeeze v42-v43 Q18; perna v5 Q34/Q35 (v6 parcial fora); rosto v4-v6 Q13-Q15; infra 1an-1ap; slot 2x-2y NO-GO; folha-ID 3m-3r; commits rodada14 push pendente. H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok."))
json.dump({"pacote":"pacote-decisao-v22-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"coleta":COLETA,"parciais_nao_incorporados":PARCIAIS,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
SEM=[
 {"frente":"Registros Lucas/prioridades","mapeia_para":"Q19 resolvida; Q4/Q16/Q17 dose tL sem objeto; Q20 ressalva viva; Q29 reordenada","motivo":"julgamento registrado, sem reabrir; commits graduais sem commit feio/reshape/tL, push aguarda palavra do Lucas, esta frente não commita","folhas":[],"relatorio_sha256":None},
 {"frente":"pelve v15 fusão de borda","mapeia_para":"Q25","motivo":"cap/D2/dose já perguntados; feather/SKIN_T são dose dentro da pergunta existente, não presumida","folhas":["sheets/folha_decisao_44_pelve_v15_Q25_DIAG.png"],"relatorio_sha256":before["pelve15_rel"]["sha256"]},
 {"frente":"costura v17 tuck geométrico","mapeia_para":"Q26","motivo":"dose/forma já perguntadas; evidência nova fecha slab, não outline/max_local","folhas":["sheets/folha_decisao_45_costura_v17_Q26_DIAG.png"],"relatorio_sha256":before["costura17_rel"]["sha256"]},
 {"frente":"saia v7 target ride fragmentos","mapeia_para":"sem pergunta nova","motivo":"dose aberta registrada sem Q própria; vestido ok/baixa prioridade, não inventar pergunta nesta coleta","folhas":["sheets/folha_decisao_46_saia_v7_cintura_DIAG.png"],"relatorio_sha256":before["saia7_rel"]["sha256"]},
 {"frente":"boca/blow v18 hug maioria","mapeia_para":"Q22/Q7","motivo":"dose da peça/D2 já perguntadas; hug/centerline são evidência dentro das perguntas existentes","folhas":["sheets/folha_decisao_47_boca_v18_Q22_DIAG.png"],"relatorio_sha256":before["boca18_rel"]["sha256"]},
 {"frente":"barriga v14-v18 guardas offline","mapeia_para":"Q20","motivo":"dose zD/zM/zE e D2 já perguntadas; guardas protegem a decisão, não decidem","folhas":[],"relatorio_sha256":before["barriga18_rel"]["sha256"]},
 {"frente":"círculo v18-v20 guardas offline nenhuma dose/flat0,5 seguro","mapeia_para":"Q33","motivo":"opções já perguntadas; guardas executáveis mudam a segurança, não a pergunta; nenhuma dose presumida","folhas":[],"relatorio_sha256":before["circulo20_rel"]["sha256"]},
 {"frente":"squeeze v42-v43 guarda offline snapshot bloqueado","mapeia_para":"Q18","motivo":"dose já perguntada; guarda endurecida não libera render nem decide dose/peso","folhas":[],"relatorio_sha256":before["squeeze43_rel"]["sha256"]},
 {"frente":"perna aplicação v5 compensação contato pé (v6 parcial fora)","mapeia_para":"Q34/Q35","motivo":"dose da pilha, via de contato e rótula/legfix já perguntadas; F5/F10 são doses dentro das perguntas existentes, não presumidas","folhas":["sheets/folha_decisao_48_perna_aplicacao_v5_Q34_Q35.png"],"relatorio_sha256":before["perna5_rel"]["sha256"]},
 {"frente":"rosto v4 combos L75/100 + v5/v6 guardas offline","mapeia_para":"Q13-Q15","motivo":"dose A/B/C/D/E e pesos L/P já perguntados; L75 é opção dentro das perguntas existentes","folhas":["sheets/folha_decisao_49_rosto_v4_combos_Q13_Q15_DIAG.png"],"relatorio_sha256":before["rosto4_rel"]["sha256"]},
 {"frente":"infra checkpoint 1an-1ap","mapeia_para":"sem pergunta de corpo","motivo":"auditoria de adoção, janelas 163/164, destino pendente, nada integrado","folhas":[],"relatorio_sha256":before["infra1ap_rel"]["sha256"]},
 {"frente":"slot render 2x-2y","mapeia_para":"sem pergunta de corpo","motivo":"cordão real NO-GO, fila não é único caminho","folhas":[],"relatorio_sha256":before["slot2y_rel"]["sha256"]},
 {"frente":"folha/veredito ID 3m-3r","mapeia_para":"sem pergunta de corpo","motivo":"guarda snapshot/recusa provada; C2 e passe de ID pendentes de janela exclusiva, adoção 0 nas prioritárias","folhas":[],"relatorio_sha256":before["folhaid3r_rel"]["sha256"]},
 {"frente":"commits graduais rodada 14","mapeia_para":"sem pergunta de corpo","motivo":"HEAD 1b0264820cc96881ab869a84f1e1ef3a13f7b46a 171 locais, push aguarda palavra explícita do Lucas","folhas":[],"relatorio_sha256":before["commits14_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v23 (sem pergunta nova; Q1–Q35 preservadas) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v23-2026-12-14/` nascido pelo kit checkpoint v3 (biblioteca única, `--validar --estrito` ok; `front.json`=spec, brief=`BRIEF.json`, plan/run, julgamento manual só após olhar as folhas): adendo a Q1–Q35, preservadas sem reabrir nem presumir resposta, **sem pergunta nova** porque nenhuma decisão realmente nova surgiu nesta coleta (pelve→Q25, costura→Q26, saia sem Q, boca→Q22/Q7, barriga→Q20, círculo→Q33, squeeze→Q18, perna→Q34/Q35, rosto→Q13–Q15). {REG} Coleta completa até o build incorporada no pacote v22: {COLETA}. Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (folhas 44/45/46/47/48/49 do pacote v22; demais evidências nas folhas 01–43 do pacote). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida, ordem das opções não é preferência. Parciais sem trio verificável não incorporados, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

**Como responder:** ex. `25_` (pelve fusão/cap/D2), `26_` (costura tuck), `22_` (boca hug/dose), `34_`/`35_` (perna contato/fusão/rótula-legfix), `13-15_` (rosto L/P), `33C` (círculo nenhuma dose), `33A` (flat0,5 seguro), `20_` (barriga zD/zM/zE), `18_` (squeeze v42–v43) — pode responder parcial, fora de ordem, ou “adiar”. Q19 não precisa de resposta (H16 fechado/perfeito 13:08); Q4/Q16/Q17 dose tL sem objeto (tL rejeitado 13:29, pré-tL).

## Folhas v23
{sheet_lines(qmeta)}

## Sem pergunta nova (mapeamento, evidência no pacote v22)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q35 (preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK (**tL rejeitado 13:29, pré-tL**) · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow (**evidência v18 hug**) · Q8 H15 · Q9 peça (evidência v15 R(s) local/bend) · Q10 fluido (v25) · Q11 cabelo (16a–e) · Q12 câmeras · Q13–Q15 rosto (**evidência v4 combos L75/100 + v5/v6 guardas**) · Q16 bdose/Q17 npdose-thdose (**dose tL sem objeto, rejeitado**) · Q18 squeeze (**evidência v42/v43 guarda, snapshot bloqueado**) · Q19 H16 **RESOLVIDA/FECHADA — perfeito 13:08** · Q20 barriga (**evidência v9 zM/OPAQUE + guardas v14–v18 + ressalva viva círculo; dose do círculo é Q33**) · Q21a manga B/C · Q22 boca (**evidência v18 hug maioria**) · Q23 braços antecipada (substituída Q31) · Q24 panties (v11) · Q25 pelve (**evidência v15 fusão de borda**) · Q26 costura (**evidência v17 tuck**) · Q27/Q28 titjob (protoV histórica) · Q29 prioridade unificado (**reordenada: perna/braços/mãos/rosto/círculo**) · Q30 decurl d50 · Q31 braços (v6/v6b) · Q32 dedo mãos v15 · Q33 círculo (**evidência v18–v20 guardas: nenhuma dose/flat0,5 seguro**) · Q34 perna dose da pilha (**evidência v5 compensação contato**) · Q35 perna rótula/legfix (**idem**). Índices anteriores: pacote v21 sha256 `{before['pacote_v21_indice_snapshot']['sha256']}`, questionário v22 sha256 `{before['quest_v22_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q35 nem o já julgado; nenhuma pergunta nova porque fusão de borda (pelve), tuck (costura), hug (boca), via de contato (perna) e L75 (rosto) são evidência/dose dentro das perguntas existentes, e saia v7 fica sem Q própria registrada. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Nenhuma dose do círculo presumida: guardas v18–v20 protegem a decisão, decisão segue do Lucas na Q33. Perna v6 parcial sem trio não vira evidência.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE`; brief `BRIEF.json`, julgamento `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v23.py` (mesmo gerador do pacote v22). JSON: `questionario.json`. Manifesto: `MANIFESTO_V23.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado). Próximo passo: Lucas responde `25_`/`26_`/`22_`/`34_`/`35_`/`13-15_`/`33_`/`20_`/`18_` quando quiser (parcial/adiar vale). 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v23 (sem pergunta nova, Q1-Q35)",qmeta,"Responder 25_/26_/22_/34_/35_/13-15_/33_/20_/18_ (parcial/adiar vale). Pelve v15, costura v17, saia v7, boca v18, perna v5, rosto v4."))
json.dump({"pacote":"decisoes-lucas-v23-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"registros_lucas":REG,"adendo_de":"Q1–Q35 preservadas sem reabrir; Q19 RESOLVIDA/FECHADA; Q4/Q16/Q17 dose tL sem objeto (rejeitado); nenhuma pergunta nova","como_responder":"25_/26_/22_/34_/35_/13-15_/33_/20_/18_ etc. (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","perguntas_novas":[],"sem_pergunta_nova":SEM,"parciais_nao_incorporados":PARCIAIS,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v23-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
src=pathlib.Path(__file__).resolve(); dst=(que/"make_decisoes_v23.py").resolve()
if src!=dst: shutil.copy(src,dst)
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
for out,name in [(pac,"MANIFESTO_V22.sha256"),(que,"MANIFESTO_V23.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
            lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos (estado vivo checkpoint fora, declarado)")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
