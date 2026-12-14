import hashlib, json, pathlib, html, shutil
from PIL import Image
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
# Reusa SRC/SHEETS 01-27 + build/index_html do gerador v17 (prefixo sem escrita)
gen17=(S/"pacote-decisao-v17-2026-12-14/make_pacote_v17.py").read_text()
ns={}
exec(gen17[:gen17.index("\npac=S/")],ns)
SRC=ns["SRC"]; SHEETS=ns["SHEETS"]; bands=ns["bands"]; build=ns["build"]
CLAUSE=ns["CLAUSE"]; HIDE=ns["HIDE"]; sha=ns["sha"]
def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"
SRC.update({
 "pacote_v17_indice_snapshot":"scratch/pacote-decisao-v18-2026-12-14/fontes/INDICE_pacote_v17.md",
 "quest_v18_indice_snapshot":"scratch/pacote-decisao-v18-2026-12-14/fontes/INDICE_questionario_v18.md",
 "circulo2_folha":"scratch/circulo-preto-barriga-titjob-v2-2026-12-14/sheets/folha_antes_depois_v30.png",
 "circulo2_rel":"scratch/circulo-preto-barriga-titjob-v2-2026-12-14/RELATORIO.md",
 "circulo3_rel":"scratch/circulo-preto-barriga-titjob-v3-2026-12-14/RELATORIO.md",
 "circulo4_rel":"scratch/circulo-preto-barriga-titjob-v4-2026-12-14/RELATORIO.md",
 "circulo5_rel":"scratch/circulo-preto-barriga-titjob-v5-2026-12-14/RELATORIO.md",
 "squeeze29_rel":"scratch/titjob-squeeze-v29-2026-12-14/RELATORIO_V29.md",
 "squeeze30_rel":"scratch/titjob-squeeze-v30-2026-12-14/RELATORIO_V30.md",
 "squeeze31_rel":"scratch/titjob-squeeze-v31-2026-12-14/RELATORIO_V31.md",
 "squeeze32_rel":"scratch/titjob-squeeze-v32-2026-12-14/RELATORIO_V32.md",
 "squeeze33_rel":"scratch/titjob-squeeze-v33-2026-12-14/RELATORIO_V33.md",
 "peca14_amazon":"scratch/peca-pelve-v14-2026-12-14/out_v14/folha_v14_distal_amazon_v30.png",
 "peca14_assride":"scratch/peca-pelve-v14-2026-12-14/out_v14/folha_v14_distal_ass_ride_v30.png",
 "peca14_rel":"scratch/peca-pelve-v14-2026-12-14/RELATORIO.md",
 "rosto2_close":"scratch/rosto-prioridade-v2-2026-12-14/sheets/folha_close8_v30.png",
 "rosto2_perfil":"scratch/rosto-prioridade-v2-2026-12-14/sheets/folha_tresquartos_perfil_v30.png",
 "rosto2_diag":"scratch/rosto-prioridade-v2-2026-12-14/sheets/folha_perfil_DIAGsemcabelo.png",
 "rosto2_rel":"scratch/rosto-prioridade-v2-2026-12-14/RELATORIO.md",
 "perna2_v30":"scratch/perna-titjob-aplicacao-v2-2026-12-14/sheets/folha_v30_perna_p4.png",
 "perna2_zoom":"scratch/perna-titjob-aplicacao-v2-2026-12-14/sheets/folha_zoom_pernas_p4.png",
 "perna2_perfil":"scratch/perna-titjob-aplicacao-v2-2026-12-14/sheets/folha_perfil_joelho_p4.png",
 "perna2_rel":"scratch/perna-titjob-aplicacao-v2-2026-12-14/RELATORIO.md",
 "commits1_rel":"scratch/checkpoints-graduais-fidelidade-v30-2026-12-14/RELATORIO.md",
 "commits2_rel":"scratch/checkpoints-graduais-rodada2-fidelidade-v30-2026-12-14/RELATORIO.md",
 "commits3_rel":"scratch/checkpoints-graduais-rodada3-fidelidade-v30-2026-12-14/RELATORIO.md",
 "commits4_rel":"scratch/checkpoints-graduais-rodada4-fidelidade-v30-2026-12-14/RELATORIO.md",
 "commits5_rel":"scratch/checkpoints-graduais-rodada5-fidelidade-v30-2026-12-14/RELATORIO.md",
})
for c in "tuvwxy": SRC[f"infra1{c}_rel"]=f"scratch/infra-checkpoint-auditoria-1{c}-2026-12-14/RELATORIO.md"
for c in "mnop": SRC[f"slot2{c}_rel"]=f"scratch/infra-render-slot-ack-2{c}-2026-12-14/RELATORIO.md"
assert sha(W/SRC["pacote_v17_indice_snapshot"])=="fa1d50e64f17e2f0654e6a35a056c94b341e2b1fb2e7c987d955b5e25cd6b15d"
assert sha(W/SRC["quest_v18_indice_snapshot"])=="daeae68f8ae62238a3691bd975c7bf01642832a907b53614b8aca5d718ce22ba"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
# build() do v17 usa o dict global SRC/before do namespace dele; sincroniza
ns["SRC"]=SRC; ns["before"]=before
SHEETS=SHEETS+[
 ("folha_decisao_28_circulo_v2_Q33.png","CÍRCULO v2-v5 — no candidato v11 o antes já é 0px: nenhuma dose recomendada, flat0,5 só seguro (Q33)",
  ["Antes dose0 0px escuros zoom (v1 cage 6438); flat0,5 max_local 0,019, flat0,7 sem ganho. v3-v5 offline: guarda/contrato, recentrar mask, snippet validado. Dose NÃO decidida/presumida.",
   "V30 f080/f083 parcial forte; zoom/perfil sem equivalente direto. Hide dress_001*+panties_001* 11, body_010* só DIAG rotulado; equivalência ponto/underscore declarada na v2."],
  bands("circulo2_folha",2,"circulo v2 antes x variantes + V30 parcial")),
 ("folha_decisao_29_peca_v14_Q9.png","PEÇA v14 — distal segue centerline: ass 4/4, ride k1 4/4, amazon radial→0 mas glande protrui (Q9)",
  ["Raiz/ponta disp 0,00mm (conexão dele intacta); alpha0,5 não engaja; gap agora importa mas não basta (R pelo raio local é o próximo). Alpha/gap/Pareto não decididos.",
   "Amazon sem equivalente V30; ass/ride aprox declarados. Hide dress_001* 1, panties_001* ausente declarado, body_010* mantido; DIAG-T rotulado."],
  bands("peca14_amazon",1,"peca v14 distal amazon V30 sem equivalente")+bands("peca14_assride",2,"peca v14 distal ass/ride V30 aprox")),
 ("folha_decisao_30_rosto_v2_D_Q13_Q15.png","ROSTO v2 protótipo D — morph expr_rosto_M w50/w100 ao lado de A/B/C (Q13-Q15, opção nova)",
  ["D=A_mat+morph M-16b metade inferior+COLOR_0 lábios; boca 27,5x6,2→30,0x8,0 (w50)→32,5x9,8mm (w100), nariz +10,3mm corrigido, max_local w100 10,47. A/B/C/D e peso são do Lucas.",
   "V30 sem equivalente direto de close/perfil (contexto f001/f045). Hide dress_001*+panties_001* 11, body_010* visível; DIAG sem cabelo rotulado, nunca validação."],
  bands("rosto2_close",2,"rosto v2 close8 A/B/C/D w50 w100 V30 contexto")+bands("rosto2_perfil",2,"rosto v2 3/4 perfil V30 contexto")+bands("rosto2_diag",1,"rosto v2 perfil DIAG sem cabelo rotulado")),
 ("folha_decisao_31_perna_aplicacao_v2_P4_Q34_Q35.png","PERNA aplicação v2 P4 — p99 perna 1,648 fecha portão (margem 0,002); rótula/legfix dose nova (Q34/Q35)",
  ["AUX-knee alargado: joelho p99 1,388→1,302; cauda coxa alta segue (p99 1,931). Stack segue Q34; rótula 0x1 e legfix 0x1 são decisão nova Q35, sem presumir.",
   "V30 f080 sem equivalente direto de perna inteira. Hide dress_001*+panties_001* 11, body_010* nunca oculto; sem DIAG nesta entrega."],
  bands("perna2_v30",1,"perna aplicacao v2 P4 V30 lado a lado sem equiv perna inteira")+bands("perna2_zoom",1,"perna aplicacao v2 zoom")+bands("perna2_perfil",1,"perna aplicacao v2 perfil joelho")),
]
pac=S/"pacote-decisao-v18-2026-12-14"; que=S/"decisoes-lucas-v19-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_28","folha_decisao_30","folha_decisao_31"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
REG=("Lucas 2026-12-14 13:08: **H16 perfeito/fechado, Q19 resolvida, peito não iterar**. "
 "13:29: **tL rejeitado, voltar ao pré-tL; vestido ok; prioridade perna bugada/braços/mãos/rosto** — Q4/Q16/Q17 dose tL sem objeto. "
 "13:45: **círculo preto na barriga titjob** — ressalva viva sobre Q20; causa provada no v17 (dent/normal, Q33) e re-medição v2–v5 nesta coleta, sem apagar a ressalva. "
 "14:50: **commits graduais mesmo parcial verificado, sem commit feio/reshape/tL** — rodadas 1–5 registradas abaixo; esta frente não commita nem empurra. "
 "Prioridades: **perna/braços/mãos/rosto/círculo**.")
COLETA=("círculo v2 (folha 28, manifesto 101/101) + v3 (13/13) + v4 (14/14) + v5 (14/14) offline (Q33), "
 "squeeze v29 (9/9) + v30 (10/10) + v31 (13/13) + v32 (17/17) + v33 (12/12) offline sem folha (Q18), "
 "peça v14 (folha 29, manifesto 165/165, Q9), rosto prioridade v2 D (folha 30, folhas 3/3 + manifesto 157 ok/1 log vivo divergente/3 folhas sob sheets/ conferidas, Q13–Q15), "
 "perna aplicação v2 P4 (folha 31, manifesto 17/17, Q34 + Q35 nova), "
 "infra checkpoint auditoria 1t/1u/1v/1w/1x/1y (15/15 cada), slot render 2m/2n/2o/2p (22/22 cada, cordão NO-GO), "
 "commits graduais rodada 1 (manifesto 9/9) + rodada 2 (relatório sem manifesto/DONE próprio, cadeia conferida pela base da rodada 3) + rodada 3 (10/10) + rodada 4 (10/10) + rodada 5 (10/10)")
PARCIAIS=("barriga-umbigo-v9, corpo-unificado-v11, fluido-v26, saia-v6, cabelo-depois17, titjob-protoW, boca-blow-v17, "
 "maos-v16 (folhas sem RELATORIO/manifesto), pelve-v14 (folhas sem RELATORIO/manifesto fechado), titjob-bracos-v7 (só RELATORIO_v6_ref), "
 "nadegas-costura-v14 (RELATORIO+folha sem manifesto), panties-pele-v12, infra-folha-veredito-id-3c, titjob-squeeze-v34, peca-pelve-v15, "
 "perna-titjob-v2, infra-checkpoint-auditoria-1z, tM (sem trio localizável)")
master_old=(W/SRC["pacote_v17_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v18 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14+v15+v16+v17+v18 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v18-2026-12-14/` nascido pelo kit checkpoint v3 (`gerar_frente/3`, biblioteca única via PYTHONPATH, `--validar --estrito` ok nos dois diretórios; `front.json`=spec, brief=`BRIEF.json`) — regenera folhas 01–27 do pacote v17 a partir das fontes (recortes 1:1 refeitos) e incorpora somente coletas completas posteriores até o build por trio RELATORIO+folha+manifesto/hash integral conferido com arquivo (prefixo não é hash): {COLETA}. {REG} Originais relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido (recomendação registrada de frente-fonte é citada como dela, não presumida aqui). {HIDE} **Uma pergunta nova: Q35 perna rótula/legfix (dose 0×1 de cada)** — decisão realmente nova, sem recomendação; todo o resto mapeia sem duplicar (círculo v2–v5→Q33, squeeze v29–v33→Q18, peça v14→Q9, rosto D→Q13–Q15 opção nova, perna P4→Q34, infra/slot/commits sem pergunta de corpo). Q1–Q34 preservadas; parcial/adiar vale. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado nas fontes anteriores. Parciais/restart sem trio verificável na hora do build NÃO incorporados como entrega, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

## Folhas v18 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v18 sobre o mestre v17 (sem apagar o registro anterior)
- **Círculo: de dose flat×patch (v17/Q33) a nenhuma dose recomendada na base v11 + flat0,5 seguro (folha 28)** — antes já 0px; Q33 segue aberta, nenhuma dose presumida.
- **Squeeze: rebase offline (v28) vira centros re-autorados+shader+guardas+salto x=0 medido (v29–v33, Q18)** — sem folha/render, dose segue aberta.
- Peça v13→v14 distal centerline (29, Q9); rosto A/B/C→D w50/w100 (30, Q13–Q15); perna aplicação→P4 fecha p99 com margem 0,002 (31, Q34+Q35 nova).
- Infra checkpoint 1s→1t→1u→1v→1w→1x→1y (adoção 64→92), slot 2l→2m→2n→2o→2p (cordão real segue NO-GO, fila não é único caminho).
- **Commits graduais rodadas 1–5: 78 commits locais aguardando push** (74 até a rodada 4 + 4 na rodada 5), push pendente de palavra explícita do Lucas; esta frente não commita/empurra.
- **H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok.**
- Cadeia regenerada: folhas 01–27 refeitas das mesmas fontes do v17 (recortes reverificados), mestre v17 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`.

## Índice mestre — entradas v18

### [pacote-decisao-v18-2026-12-14] Registros Lucas + prioridades (sem reabrir o julgado)
- {REG}
- Efeito nas perguntas: Q19 resolvida (H16); Q4/Q16/Q17 dose tL sem objeto; Q20 ressalva viva e Q33 com evidência v2–v5 (nenhuma dose/flat0,5 seguro); Q29 prioridade perna/braços/mãos/rosto/círculo; Q35 nova (rótula/legfix da perna). Commits graduais não autorizam commit feio/reshape/tL nem push sem palavra explícita.

### [pacote-decisao-v18-2026-12-14] CÍRCULO v2–v5 — nenhuma dose recomendada, flat0,5 seguro (Q33; Q20 ressalva viva)
- **v2 re-medição no candidato unificado v11** (manifesto 101/101; v11/barriga v9 sem trio na época, usados só como base declarada, nenhum GLB empilhado): antes dose0 já **0 px escuros** no zoom da barriga (v1 cage 6438), variantes indistinguíveis, receita mexe `max_local` ≤0,025 (flat0,5 0,019; flat0,7 sem ganho e apaga mais o umbigo). Causa do sumiço: unificado preencheu a barriga (z central 89,3→100,1 mm, normal 16,4/27,6°→7,0/11,3°). **Decisão registrada da frente, não presumida: nenhuma dose se o v11 fechar assim; flat0,5 como seguro se reaparecer nas condições finais; flat0,7 sem ganho; patch barriga v9 decisão das donas.** Hide: equivalência declarada ponto GLB (`dress.001*` 10+`panties.001*` 1) = underscore Godot normativo 11, `body_010*` só DIAG. V30 f080/f083 parcial forte; zoom/perfil sem equivalente direto. Relatório sha256 `{before['circulo2_rel']['sha256']}`, folha `{before['circulo2_folha']['sha256']}`.
- **v3 guarda offline** (13/13, sem render): trio final aberto + fila ocupada; auditoria flat0,5 — peito/H16 disp 0 analítico (gate fecha 0,54), squeeze não alcança o umbigo, risco é centro fixo posado (42/50 mm → mask 0,37), custo de material override (0,062) > dose (0,019): compor dentro do shader final. Relatório sha256 `{before['circulo3_rel']['sha256']}`.
- **v4 recentrar mask offline** (14/14): tolerância útil ~20 mm (mask≥0,8 até 19,8/23,6 mm); snippet com centro/sigma por uniform e teto absoluto 0,50/0,54 (nunca alcança H16), doses nascem 0; critério erro ≤10 mm/eixo. Relatório sha256 `{before['circulo4_rel']['sha256']}`.
- **v5 validação estática + contrato centro/âncora offline** (14/14): checks do snippet todos true, varredura cy prova teto anti-H16, âncora em coordenadas de superfície com orçamento de erro RSS 5,1/pior 10,0 mm. Dose inalterada: flat0,5 seguro-não-indicado. Relatório sha256 `{before['circulo5_rel']['sha256']}`. **Q33 segue a pergunta; nenhuma dose presumida.**

### [pacote-decisao-v18-2026-12-14] SQUEEZE v29–v33 offline — evidência nova para Q18 (sem pergunta nova, sem folha)
- **v29 centros re-autorados sobre ápice H16** (9/9): escala_extra 0,7, `max_local` dose1 **9,69**/dose0,5 4,85, gate largo 140–280, ápice se move (v28 era imóvel); eixo da peça provisório sem claim. Relatório sha256 `{before['squeeze29_rel']['sha256']}`.
- **v30 receita portada ao shader** (10/10): equivalência offline diff máx 0,00038 mm, sem shelf/bulge/canal sobre o helper; sintaxe não compilada no Godot. Relatório sha256 `{before['squeeze30_rel']['sha256']}`.
- **v31 preparo guardado** (13/13): guarda exit 2 (trio braços v7/mãos v16/unificado v11 aberto + fila ocupada), contrato de compilação/render pronto. Relatório sha256 `{before['squeeze31_rel']['sha256']}`.
- **v32 guarda endurecida** (17/17): manifesto linha a linha, fixtures 7/7, auditoria estática 0 erros; dose0 = identidade (H16 intacto). Relatório sha256 `{before['squeeze32_rel']['sha256']}`.
- **v33 espelho numérico CPU** (12/12): **achado — salto de 1,17 mm na linha média x=0** dose1 (troca de ápice assimétrico H16), pode ler vinco medial onde peça/strip vivem; não corrigido sem render, entra como item de inspeção do contrato (blend smoothstep(x) se ler). Dose0 identidade exata, linearidade de dose exata. Relatório sha256 `{before['squeeze33_rel']['sha256']}`. Dose/tdose seguem **Q18**; H16 não iterado; nenhum render nestas rodadas.

### [pacote-decisao-v18-2026-12-14] PEÇA v14 — evidência nova para Q9 (sem pergunta nova)
- Veredito preservado: **distal segue centerline funciona como mecanismo** (ass 4/4 todos k, ride k1 4/4, amazon radial 105→0–10 mm) com raiz/ponta disp 0,00 mm e regressão alpha0 exata; **não fecha**: amazon alpha1 glande protrui além da capacidade e lê dobrada, clearance distal negativo (R usa r_med, distal mais grosso — próximo R(s) pelo raio local), ride meio do caminho × curva, patch ride offset 109–129 mm (ancoragem pelve v14), haste 1–2/5. Alpha0,5 não engaja; gap 1,0/1,185/1,35 agora importa mas não basta. Alpha/gap/Pareto seguem **Q9**, não decididos. Amazon sem equivalente V30; DIAG-T rotulado. Hide `dress_001*` 1, `panties_001*` ausente declarado, `body_010*` mantido. Relatório sha256 `{before['peca14_rel']['sha256']}`; manifesto 165/165 OK.

### [pacote-decisao-v18-2026-12-14] ROSTO prioridade v2 protótipo D — evidência nova para Q13–Q15 (opção nova, sem pergunta nova)
- Veredito preservado: **D ataca a boca fina** — A_mat + morph `expr_rosto_M` (delta M−16b metade inferior/frente, olhos/cabelo delta zero) + COLOR_0 dos lábios; w50 lábio cheio, w100 lábio largo/vermelho como a M, nariz +10,3 mm corrigido, queixo 7,2 mm encurtado, cum sem regressão; `max_local` w100 10,47/w50 5,235. Não fechou: perfil normal ocluído pelos cards (cabelo depois17), capacete/bandas, w100 pode passar do ponto no frontal, costura pescoço/mandíbula. **Lucas escolhe A/B/C/D e peso nas Q13–Q15 existentes** (opção D nova registrada, sem duplicar pergunta). V30 sem equivalente direto de close/perfil. Hide 11, `body_010*` visível; DIAG sem cabelo rotulado. Relatório sha256 `{before['rosto2_rel']['sha256']}`; manifesto: folhas 3/3 conferem sob `sheets/`, 157 ok + 1 log de estado vivo divergente declarado.

### [pacote-decisao-v18-2026-12-14] PERNA aplicação v2 P4 — Q34 + Q35 nova (rótula/legfix)
- Veredito preservado (manifesto 17/17): AUX-knee alargado fecha o portão da perna — **p99 1,656→1,648 ≤1,65 (margem 0,002, declarada, não é folga)**, virilha max 2,579, joelho p99 1,302; cauda da coxa alta segue (p99 1,931/max 3,035), pose larga/sapo e canela fina/pés virados seguem, largura 1,163 m inalterada (pose é P3, frente parcial). Dose da pilha segue **Q34** (stack0,5 max 5,893 nesta base; preferência da frente por stack0 registrada, não presumida). **Decisão nova Q35: dose da rótula (morph bulge 6 mm, 0×1, diferença sutil) e dose do legfix (corretivo de coxa, 0×1; ganho na ref-original, custo na ref-gate)** — não estavam nas opções da Q34. V30 f080 sem equivalente direto de perna inteira. Hide 11, sem DIAG. Relatório sha256 `{before['perna2_rel']['sha256']}`.

### [pacote-decisao-v18-2026-12-14] INFRA checkpoint 1t–1y completas (sem pergunta de corpo)
- Auditorias de adoção v3 em sequência, manifesto 15/15 cada, nenhuma adoção sumiu, destino `tools/checkpoint_frentes/` segue pendente, nada integrado: **1t** adoção 64→71 (relatório sha256 `{before['infra1t_rel']['sha256']}`); **1u** 71→75 (`{before['infra1u_rel']['sha256']}`); **1v** 75→78 (`{before['infra1v_rel']['sha256']}`); **1w** 78→81 (`{before['infra1w_rel']['sha256']}`); **1x** 81→88 (`{before['infra1x_rel']['sha256']}`); **1y** 88→92 (`{before['infra1y_rel']['sha256']}`).
- Esta frente e o questionário v19 nasceram pelo kit v3 com biblioteca única e `--validar --estrito` ok.

### [pacote-decisao-v18-2026-12-14] SLOT render 2m–2p completos (sem pergunta de corpo; cordão real NO-GO)
- **2m** (22/22) roster/capacidade/deriva, **2n** (22/22) identidade/status/capacidade do dono + eco limitado, **2o** (22/22) saída limitada + BRIEF na identidade + snapshot fail-closed, **2p** (22/22) status não-texto + tetos reais: adoção segue 0 nas vivas auditadas, store/ack/cordão reais não executados, **cordão real NO-GO**, nenhum Godot/frente viva tocado, fila não declarada único caminho. Relatórios sha256 2m `{before['slot2m_rel']['sha256']}`, 2n `{before['slot2n_rel']['sha256']}`, 2o `{before['slot2o_rel']['sha256']}`, 2p `{before['slot2p_rel']['sha256']}`.

### [pacote-decisao-v18-2026-12-14] COMMITS graduais rodadas 1–5 (registro; push pendente, esta frente não commita)
- Só texto verbatim cmp/sha, zero binários/PNG/GLB/npz/logs/index.html; reshape/tL fora; dose não decidida não integrada; proj-hibana intocada. **Rodada 1** (manifesto 9/9): 36 commits novos, 59 locais à frente da ref local `origin/rose/menu-v2` (sem fetch, stale possível), HEAD `527f5d3fb405600bf73b44ddab6b8000c78bf338`. Relatório sha256 `{before['commits1_rel']['sha256']}`.
- **Rodada 2** (relatório sem manifesto/DONE próprio — registrado como tal, cadeia conferida pela base da rodada 3): 6 novos (perna prioridade/aplicação, squeeze v29, infra 1t, slot 2m, índice), **65 locais**, HEAD `7272f9f1a5fe26fee703f62c092aba8e5bd72115`. Relatório sha256 `{before['commits2_rel']['sha256']}`.
- **Rodada 3** (10/10): 5 novos (squeeze v30/v31, infra 1u/1v, índice), **70 locais**, HEAD `0a9d6a9c9d2ae71ffd7886c59b3a4230147eff4c`. Relatório sha256 `{before['commits3_rel']['sha256']}`.
- **Rodada 4** (10/10): 4 novos (slot 2n, peça v14, squeeze v32, índice), **74 locais aguardando push**, HEAD `26ce1c8e77ff82f48e7f31c7a3c18cf107b72024`. Relatório sha256 `{before['commits4_rel']['sha256']}`.
- **Rodada 5** (10/10): 4 novos (círculo v2, infra 1w, pacote v17, índice), **78 locais aguardando push**, HEAD `2f34d65868a3a9d866dc003686cd25dc9d2e3da8`. Relatório sha256 `{before['commits5_rel']['sha256']}`. **Push pendente de palavra explícita nova do Lucas** em todas as rodadas.

## Índice mestre anterior preservado integralmente (pacote v17, sha256 `{before['pacote_v17_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v17 na íntegra (snapshot em `fontes/INDICE_pacote_v17.md`, hash conferido), sem apagar nem reabrir. Em conflito de leitura, as entradas v18 acima são a coleta mais nova; em particular: o círculo flat×patch do v17 ganha nenhuma-dose/flat0,5-seguro (Q33), squeeze v27/v28 ganha v29–v33 com salto x=0 (Q18), e a perna ganha P4 + Q35.

{master_old}
## Aprendizado / limites
- Defeito pode morrer na base nova antes da receita (círculo 0px no v11): re-medir o antes evita dose que só apagaria o umbigo; flat0,5 vira seguro guardado, não dose indicada.
- Salto na linha média (squeeze v33) só aparece em espelho numérico denso — render futuro precisa inspecionar x=0 onde peça/strip vivem antes de julgar dose.
- Portão fechado por margem 0,002 (perna P4) não é folga: qualquer fusão re-mede antes de declarar fechado.
- Checkpoint kit v3 no nascimento (biblioteca única, `--estrito` ok) sem copiar/forkar; estado vivo fora do manifesto sha256, declarado. DIAG nunca vira validação; parcial sem trio não é entrega (lista no cabeçalho), sem presumir drain. Commits graduais registrados; esta frente não commita nem empurra.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE` nos dois diretórios; brief em `BRIEF.json`, julgamento em `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v18.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V18.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado acima). Próximo passo: Lucas responde `33_`/`35_`/`13_`-`15_`/`18_` quando quiser (parcial/adiar vale), prioridades perna/braços/mãos/rosto/círculo seguem nas frentes próprias. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v18",meta,"Índice mestre até v18 em INDICE.md. Círculo nenhuma dose/flat0,5 seguro Q33; squeeze v29-v33 salto x=0 Q18; peça v14 Q9; rosto D Q13-Q15; perna P4 Q34+Q35 nova; infra 1t-1y; slot 2m-2p NO-GO; commits rodadas 1-5, 78 locais push pendente. H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok."))
json.dump({"pacote":"pacote-decisao-v18-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"coleta":COLETA,"parciais_nao_incorporados":PARCIAIS,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
NOVAS=[
 {"id":"Q35","frente":"perna titjob aplicação v2 P4 — rótula + legfix","pergunta":"dose da rótula (morph bulge frontal 6mm, 0x1) e dose do legfix (corretivo de coxa autorado, 0x1; ganho ref-original, custo ref-gate), julgando na folha 31","opcoes":["35A rotula0+legfix0","35B rotula1+legfix0","35C rotula0+legfix1","35D rotula1+legfix1","35_ adiar"],"folhas":["sheets/folha_decisao_31_perna_aplicacao_v2_P4_Q34_Q35.png"],"relatorio_sha256":before["perna2_rel"]["sha256"],"ressalva":"dose da pilha segue Q34 separada; margem do p99 0,002 não é folga; V30 f080 sem equivalente direto de perna inteira"},
]
SEM=[
 {"frente":"Registros Lucas/prioridades","mapeia_para":"Q19 resolvida; Q4/Q16/Q17 dose tL sem objeto; Q20 ressalva viva; Q29 reordenada","motivo":"julgamento registrado, sem reabrir; commits graduais sem commit feio/reshape/tL, push pendente, esta frente não commita","folhas":[],"relatorio_sha256":None},
 {"frente":"círculo v2-v5 nenhuma dose/flat0,5 seguro","mapeia_para":"Q33","motivo":"opções já perguntadas (flat0,5/flat0,7/nenhuma/patch); evidência nova muda o peso, não a pergunta; nenhuma dose presumida","folhas":["sheets/folha_decisao_28_circulo_v2_Q33.png"],"relatorio_sha256":before["circulo2_rel"]["sha256"]},
 {"frente":"squeeze v29-v33 offline + salto x=0","mapeia_para":"Q18","motivo":"dose já perguntada, evidência offline nova sem folha","folhas":[],"relatorio_sha256":before["squeeze33_rel"]["sha256"]},
 {"frente":"peça v14 distal centerline","mapeia_para":"Q9","motivo":"alpha/gap/Pareto já perguntados","folhas":[],"relatorio_sha256":before["peca14_rel"]["sha256"]},
 {"frente":"rosto v2 protótipo D w50/w100","mapeia_para":"Q13–Q15","motivo":"decisão de rosto já perguntada; D é opção nova registrada (A/B/C/D e peso)","folhas":["sheets/folha_decisao_30_rosto_v2_D_Q13_Q15.png"],"relatorio_sha256":before["rosto2_rel"]["sha256"]},
 {"frente":"perna aplicação v2 P4 (pilha)","mapeia_para":"Q34","motivo":"dose da pilha já perguntada; rótula/legfix são a Q35 nova","folhas":["sheets/folha_decisao_31_perna_aplicacao_v2_P4_Q34_Q35.png"],"relatorio_sha256":before["perna2_rel"]["sha256"]},
 {"frente":"infra checkpoint 1t–1y","mapeia_para":"sem pergunta de corpo","motivo":"auditoria de adoção 64→92, destino pendente, nada integrado","folhas":[],"relatorio_sha256":before["infra1y_rel"]["sha256"]},
 {"frente":"slot render 2m–2p","mapeia_para":"sem pergunta de corpo","motivo":"cordão real NO-GO, fila não é único caminho","folhas":[],"relatorio_sha256":before["slot2p_rel"]["sha256"]},
 {"frente":"commits graduais rodadas 1–5 (78 locais)","mapeia_para":"sem pergunta de corpo","motivo":"arquivamento texto verificado; push pendente de palavra explícita do Lucas","folhas":[],"relatorio_sha256":before["commits5_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v19 (Q35 perna rótula/legfix nova; Q1–Q34 preservadas) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v19-2026-12-14/` nascido pelo kit checkpoint v3 (biblioteca única, `--validar --estrito` ok; `front.json`=spec, brief=`BRIEF.json`): adendo a Q1–Q34, preservadas sem reabrir nem presumir resposta, **com Q35 nova** porque surgiu decisão realmente nova (dose da rótula/legfix da perna P4). {REG} Coleta completa até o build incorporada no pacote v18: {COLETA}. Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (folhas 28/30/31 do pacote v18; demais evidências nas folhas 01–27 e 29 do pacote). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida, ordem das opções não é preferência. Parciais sem trio verificável não incorporados, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

**Como responder:** ex. `35B` (rótula1+legfix0), `33C` (círculo nenhuma dose), `33A` (flat0,5 seguro), `13_`-`15_` (rosto A/B/C/D w50/w100), `18_` (squeeze v29–v33) — pode responder parcial, fora de ordem, ou “adiar”. Q19 não precisa de resposta (H16 fechado/perfeito 13:08); Q4/Q16/Q17 dose tL sem objeto (tL rejeitado 13:29, pré-tL).

## Pergunta nova
- **Q35 — perna titjob rótula/legfix (folha 31):** P4 fechou o p99 da perna (1,648, margem 0,002). Opções: `35A` rótula0+legfix0 · `35B` rótula1+legfix0 · `35C` rótula0+legfix1 · `35D` rótula1+legfix1 · `35_` adiar. Dose da pilha segue Q34 separada; nenhuma dose presumida. V30 f080 sem equivalente direto de perna inteira. Relatório sha256 `{before['perna2_rel']['sha256']}`.

## Folhas v19
{sheet_lines(qmeta)}

## Sem pergunta nova (mapeamento, evidência no pacote v18)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q35 (Q1–Q34 preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK (**tL rejeitado 13:29, pré-tL**) · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça (**evidência v14 distal centerline**) · Q10 fluido (v25) · Q11 cabelo (16a–e) · Q12 câmeras · Q13–Q15 rosto (**evidência D w50/w100, opção nova**) · Q16 bdose/Q17 npdose-thdose (**dose tL sem objeto, rejeitado**) · Q18 squeeze (**evidência v29–v33, salto x=0**) · Q19 H16 **RESOLVIDA/FECHADA — perfeito 13:08** · Q20 barriga (v8 + **ressalva viva círculo; dose do círculo é Q33**) · Q21a manga B/C · Q22 boca (v16) · Q23 braços antecipada (substituída Q31) · Q24 panties (v11) · Q25 pelve (v13 dose passou) · Q26 costura (v13) · Q27/Q28 titjob (protoV histórica) · Q29 prioridade unificado (**reordenada: perna/braços/mãos/rosto/círculo**) · Q30 decurl d50 · Q31 braços (v6/v6b) · Q32 dedo mãos v15 · Q33 círculo (**evidência v2–v5: nenhuma dose recomendada/flat0,5 seguro**) · Q34 perna dose da pilha (**evidência P4**) · **Q35 perna rótula/legfix (nova)**. Índices anteriores: pacote v17 sha256 `{before['pacote_v17_indice_snapshot']['sha256']}`, questionário v18 sha256 `{before['quest_v18_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q34 nem o já julgado; Q35 só nasceu porque a decisão é realmente nova. Opção nova dentro de pergunta existente (rosto D) se registra sem duplicar. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Nenhuma dose do círculo presumida: evidência v2–v5 recomenda nenhuma/flat0,5 seguro, decisão segue do Lucas na Q33.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE`; brief `BRIEF.json`, julgamento `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v19.py` (mesmo gerador do pacote v18). JSON: `questionario.json`. Manifesto: `MANIFESTO_V19.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado). Próximo passo: Lucas responde `35_`/`33_`/`13_`-`15_`/`18_` quando quiser (parcial/adiar vale). 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v19 (Q35 perna rótula/legfix nova)",qmeta,"Responder 35_/33_/13_-15_/18_ (parcial/adiar vale). Círculo nenhuma dose/flat0,5 seguro; rosto D opção nova; perna P4."))
json.dump({"pacote":"decisoes-lucas-v19-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"registros_lucas":REG,"adendo_de":"Q1–Q34 preservadas sem reabrir; Q19 RESOLVIDA/FECHADA; Q4/Q16/Q17 dose tL sem objeto (rejeitado); Q35 nova","como_responder":"35_/33_/13_-15_/18_ etc. (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","perguntas_novas":NOVAS,"sem_pergunta_nova":SEM,"parciais_nao_incorporados":PARCIAIS,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v19-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
src=pathlib.Path(__file__).resolve(); dst=(que/"make_decisoes_v19.py").resolve()
if src!=dst: shutil.copy(src,dst)
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
for out,name in [(pac,"MANIFESTO_V18.sha256"),(que,"MANIFESTO_V19.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
            lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos (estado vivo checkpoint fora, declarado)")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
