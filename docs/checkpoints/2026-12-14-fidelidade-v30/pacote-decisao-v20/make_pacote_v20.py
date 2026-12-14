import hashlib, json, pathlib, html, shutil
from PIL import Image
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
gen19=(S/"pacote-decisao-v19-2026-12-14/make_pacote_v19.py").read_text()
ns={}
exec(gen19[:gen19.index("\npac=S/")],ns)
SRC=ns["SRC"]; SHEETS=ns["SHEETS"]; bands=ns["bands"]; build=ns["build"]
CLAUSE=ns["CLAUSE"]; HIDE=ns["HIDE"]; sha=ns["sha"]
def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"
SRC.update({
 "pacote_v19_indice_snapshot":"scratch/pacote-decisao-v20-2026-12-14/fontes/INDICE_pacote_v19.md",
 "quest_v20_indice_snapshot":"scratch/pacote-decisao-v20-2026-12-14/fontes/INDICE_questionario_v20.md",
 "peca15_amazon":"scratch/peca-pelve-v15-2026-12-14/out_v15/folha_v15_distal_amazon_v30.png",
 "peca15_assride":"scratch/peca-pelve-v15-2026-12-14/out_v15/folha_v15_distal_ass_ride_v30.png",
 "peca15_rel":"scratch/peca-pelve-v15-2026-12-14/RELATORIO.md",
 "costura15_folha":"scratch/nadegas-costura-v15-2026-12-14/sheets/folha_costura_v15.png",
 "costura15_rel":"scratch/nadegas-costura-v15-2026-12-14/RELATORIO.md",
 "pernaP5_v30":"scratch/perna-titjob-aplicacao-v3-2026-12-14/sheets/folha_v30_perna_p5.png",
 "pernaP5_zoom":"scratch/perna-titjob-aplicacao-v3-2026-12-14/sheets/folha_zoom_pernas_p5.png",
 "pernaP5_perfil":"scratch/perna-titjob-aplicacao-v3-2026-12-14/sheets/folha_perfil_canela_p5.png",
 "pernaP5_rel":"scratch/perna-titjob-aplicacao-v3-2026-12-14/RELATORIO.md",
 "pernaV3_v30":"scratch/perna-titjob-v3-2026-12-14/sheets/folha_v30_perna_v3.png",
 "pernaV3_zoom":"scratch/perna-titjob-v3-2026-12-14/sheets/folha_zoom_perna_v3.png",
 "pernaV3_rel":"scratch/perna-titjob-v3-2026-12-14/RELATORIO.md",
 "squeeze36_rel":"scratch/titjob-squeeze-v36-2026-12-14/RELATORIO_V36.md",
 "squeeze37_rel":"scratch/titjob-squeeze-v37-2026-12-14/RELATORIO_V37.md",
})
for v in (11,12,13,14): SRC[f"circulo{v}_rel"]=f"scratch/circulo-preto-barriga-titjob-v{v}-2026-12-14/RELATORIO.md"
for c in ("ae","af","ag","ah","ai"): SRC[f"infra1{c}_rel"]=f"scratch/infra-checkpoint-auditoria-1{c}-2026-12-14/RELATORIO.md"
for c in "tuv": SRC[f"slot2{c}_rel"]=f"scratch/infra-render-slot-ack-2{c}-2026-12-14/RELATORIO.md"
for c in "efghi": SRC[f"folhaid3{c}_rel"]=f"scratch/infra-folha-veredito-id-3{c}-2026-12-14/RELATORIO.md"
for n in (6,7,8,9): SRC[f"commits{n}_rel"]=f"scratch/checkpoints-graduais-rodada{n}-fidelidade-v30-2026-12-14/RELATORIO.md"
assert sha(W/SRC["pacote_v19_indice_snapshot"])=="1e83f02b4da4efa72c165b8ce6ad74b04f42018212a9d47f052f2930422128ff"
assert sha(W/SRC["quest_v20_indice_snapshot"])=="8d885cf358d837d4ee30ae14c830f9c69dc8373511abaa43ce310035286380ac"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
ns["SRC"]=SRC; ns["before"]=before
build.__globals__["SRC"]=SRC; build.__globals__["before"]=before
SHEETS=SHEETS+[
 ("folha_decisao_35_peca_v15_Q9.png","PEÇA v15 R(s) local+glande/bend — ass 4/4, amazon/ride clearance não fecha em gap1,185; alpha/gap abertos (Q9)",
  ["R(s) pelo raio local incl. glande (bojo segue a glande), bend curvatura cap15°, radial ride 13→10/amazon 10→8, receita reancora patch ride provada só DIAG. Clearance amazon −2..−4 mm gap1,185; só gap1,35 fecha 2–3/4. Dose não decidida, não integrar.",
   "Amazon sem equivalente V30; ass f_001 sem enquadramento exato; ride f_018 família igual, jogo mais aberto — declarado. Hide dress_001* 1, panties_001* ausente declarado, body_010* mantido; DIAG-T rotulado separado."],
  bands("peca15_amazon",2,"peca v15 distal amazon V30 sem equivalente")+bands("peca15_assride",2,"peca v15 distal ass ride V30 declarado DIAG-T")),
 ("folha_decisao_36_costura_v15_Q26.png","COSTURA nádegas v15 saia fairing+tom — dobra menos jagged, centro inferior ainda não lê dobra lisa (Q26)",
  ["Saia fairing sobre dobra facetada + shade domos 0,85→0,79/sulco/AO; gates = v14 (max_local 0,352/0,259/0,290, gap1,185×D, interpen. 0,0), ride diff 0,0. Persistem polígonos pálidos centrais, spike/lineart lateral, especular manchado. Dose não decidida, não integrar.",
   "V30 f077 sem equivalente direto (rótulo na célula). Hide só dress_001*+panties_001* normativo conforme frente; DIAG rotulado quando houver."],
  bands("costura15_folha",2,"costura v15 ass sweep ride V30 f077 sem equivalente direto")),
 ("folha_decisao_37_perna_P5_Q34_Q35.png","PERNA P5 canela/pé+cauda coxa — canela é o ganho; cauda dose aberta, sapo/pés seguem P3 (Q34/Q35)",
  ["Morph canela radial amp0,16+profundidade/taper tornozelo, cauda corrective-smooth+volume, AUX-knee extra. Canela y0,45 0,132→0,155 m, joelho max 1,422→1,324; cauda troca max gate 3,035→3,265 por refForma/virilha melhores — dose cauda0/0,5/1 aberta, não presumida. legfix/stack reabrem portão nesta base.",
   "V30 f080 sem equivalente direto de perna inteira (close de tronco), f080close parcial — declarado. Hide só dress_001*+panties_001*, nunca body_010* normativo."],
  bands("pernaP5_v30",2,"perna P5 V30 f080 sem equivalente direto")+bands("pernaP5_zoom",1,"perna P5 zoom doses")+bands("pernaP5_perfil",1,"perna P5 perfil canela")),
 ("folha_decisao_38_perna_v3_fusao_Q34_Q35.png","PERNA v3 fusão P3+P4 F5/F10 — estreita sem rasgo, F10 menos sapo ainda larga; dose P3 aberta (Q34/Q35)",
  ["Eixo longitudinal pelve P3 sobre GLB P4 (rótula/legfix), margem p99 0,002→0,030/0,056 viabiliza fundir P5 depois (não empilhada aqui); diamante 0,052→0,042/0,032 m persiste menor; pé y min −43 mm F10 a compensar. Dose P4base×F5×F10 (+legfix1/rótula0) para Lucas, não presumida.",
   "V30 f080 sem equivalente direto de perna inteira — declarado. Hide só dress_001*+panties_001* (probe hidden_n=11), nunca body_010*."],
  bands("pernaV3_v30",2,"perna v3 fusao F5 F10 V30 sem equivalente direto")+bands("pernaV3_zoom",1,"perna v3 zoom diamante")),
]
pac=S/"pacote-decisao-v20-2026-12-14"; que=S/"decisoes-lucas-v21-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_35","folha_decisao_36","folha_decisao_37","folha_decisao_38"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
REG=("Lucas 2026-12-14 13:08: **H16 perfeito/fechado, Q19 resolvida, peito não iterar**. "
 "13:29: **tL rejeitado, voltar ao pré-tL; vestido ok; prioridade perna bugada/braços/mãos/rosto** — Q4/Q16/Q17 dose tL sem objeto. "
 "13:45: **círculo preto na barriga titjob** — ressalva viva sobre Q20; causa provada no v17 (dent/normal, Q33), guardas offline v6–v14 sem apagar a ressalva. "
 "14:50: **commits graduais mesmo parcial verificado, sem commit feio/reshape/tL** — rodadas 6–8 completas (HEAD rodada 8 `f54bdc53b27cfb6a56ba83899663cba0c2057096`, 129 locais) e rodada 9 completa no inventário (137 locais), push aguarda palavra explícita do Lucas; esta frente não commita nem empurra. "
 "Prioridades: **perna/braços/mãos/rosto/círculo**.")
COLETA=("círculo v11/v12/v13/v14 offline (14/14 cada, folha v2 de referência byte-idêntica, Q33), "
 "squeeze v36 (15/15) + v37 (17/17) offline sem folha (Q18), peça v15 (folha 35, manifesto 155/155, Q9), "
 "costura nádegas v15 (folha 36, manifesto 39/39, Q26), perna P5 aplicação v3 (folha 37, manifesto 20/20, Q34/Q35) + perna v3 fusão P3+P4 (folha 38, manifesto 139/139 fora estado vivo declarado, Q34/Q35), "
 "rosto v2 já incorporado na folha 30 do v19 (hash idêntico, sem duplicar, Q13–Q15), "
 "infra checkpoint auditoria 1ae/1af/1ag/1ah/1ai (15/15 cada), slot render 2t/2u/2v (22/22 cada, cordão NO-GO), "
 "folha/veredito ID 3e/3f/3g/3h/3i (21/21 cada), commits graduais rodadas 6/7/8/9 (10/10 cada; rodada 8 HEAD `f54bdc53b27cfb6a56ba83899663cba0c2057096` 129 locais, rodada 9 137 locais, push aguarda palavra do Lucas)")
PARCIAIS=("barriga-umbigo-v9 (sem manifesto/DONE), corpo-unificado-v11, fluido-v26, saia-v6, cabelo-depois17, titjob-protoW, boca-blow-v18, "
 "maos-v16 (folhas sem RELATORIO/manifesto), titjob-bracos-v7 (só RELATORIO_v6_ref), panties-pele-v12, peca-pelve-v16 (só RELATORIO_V15), "
 "perna-titjob-aplicacao-v4, rosto-prioridade-v3 (folha sem RELATORIO/manifesto/DONE), pelve-v15, nadegas-costura-v16, titjob-squeeze-v38, tM (sem trio localizável)")
master_old=(W/SRC["pacote_v19_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v20 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14+v15+v16+v17+v18+v19+v20 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v20-2026-12-14/` nascido pelo kit checkpoint v3 (`gerar_frente_v3.py`, biblioteca única via PYTHONPATH, `--validar --estrito` ok nos dois diretórios; `front.json`=spec, brief=`BRIEF.json`, plan/run, julgamento manual só após olhar as folhas) — regenera folhas 01–34 do pacote v19 a partir das fontes (recortes 1:1 refeitos) e incorpora somente coletas completas posteriores até o build por trio/hash integral conferido com arquivo (prefixo não é hash): {COLETA}. {REG} Originais v19/v20 relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido (recomendação registrada de frente-fonte é citada como dela, não presumida aqui). {HIDE} **Nenhuma pergunta nova** — todo o resto mapeia sem duplicar (círculo v11–v14→Q33, squeeze v36/v37→Q18, peça v15→Q9, costura v15→Q26, perna P5/v3→Q34/Q35, rosto v2→Q13–Q15 já folha 30, infra/slot/folha-ID/commits sem pergunta de corpo). Q1–Q35 preservadas; parcial/adiar vale. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado nas fontes anteriores. Parciais/restart sem trio verificável na hora do build NÃO incorporados como entrega, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

## Folhas v20 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v20 sobre o mestre v19 (sem apagar o registro anterior)
- **Círculo: guardas v6–v10 ganham v11–v14** — piso y, dose só com aplicação validada num passo, schema estrito anti-presunção/contrabando, identidade trio/GLB atual com origem; dose segue não decidida (nenhuma dose/flat0,5 seguro, Q33), trio final aberto/fila ocupada, sem render novo.
- **Squeeze: resíduo 0,228 provado intrínseco (v36 centro-plano) + guarda snapshot anti-TOCTOU (v37, Q18)** — cúbico×cp50×quíntico só no zoom x=0/±h/2 quando a guarda liberar; peso/largura/dose abertos, sem compilar/renderizar.
- Peça v14→v15 R(s) local+glande/bend (35, Q9); costura v14→v15 saia fairing/tom (36, Q26); perna P4→P5 canela/cauda (37) e fusão P3+P4 F5/F10 (38, Q34/Q35) — P5 e fusão ainda não empilhadas uma na outra.
- Rosto v2 confirmado já na folha 30 (hash idêntico ao v19), sem duplicar; rosto v3 parcial não incorporado.
- Infra checkpoint 1ad→1ae→1af→1ag→1ah→1ai (adoção 114→144), slot 2s→2t→2u→2v (cordão real segue NO-GO), folha/veredito ID 3d→3e→3f→3g→3h→3i (adoção 0 nas prioritárias, C2/passe de ID pendentes de janela exclusiva).
- **Commits graduais rodadas 6–9 completas: rodada 8 HEAD `f54bdc53b27cfb6a56ba83899663cba0c2057096`, 129 locais; rodada 9 no inventário fecha 137 locais — push aguarda palavra explícita do Lucas**; esta frente não commita/empurra.
- **H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok.**
- Cadeia regenerada: folhas 01–34 refeitas das mesmas fontes do v19 (recortes reverificados), mestre v19 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`.

## Índice mestre — entradas v20

### [pacote-decisao-v20-2026-12-14] Registros Lucas + prioridades (sem reabrir o julgado)
- {REG}
- Efeito nas perguntas: Q19 resolvida (H16); Q4/Q16/Q17 dose tL sem objeto; Q20 ressalva viva e Q33 com guardas v11–v14 (nenhuma dose/flat0,5 seguro); Q18 com resíduo intrínseco/guarda snapshot v36/v37; Q9 com R(s) local v15; Q26 com saia fairing v15; Q34/Q35 com P5 e fusão F5/F10; Q29 prioridade perna/braços/mãos/rosto/círculo. Commits graduais não autorizam commit feio/reshape/tL nem push sem palavra explícita.

### [pacote-decisao-v20-2026-12-14] CÍRCULO v11–v14 offline — guardas da decisão, nenhuma dose (Q33; Q20 ressalva viva)
- Todas offline sem render (trio final corpo-unificado-v11/barriga-umbigo-v9/squeeze aberto + fila Godot ocupada + sem GLB único nos snapshots; nenhum GLB empilhado), manifesto 14/14 cada, folha v2 de referência byte-idêntica `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f` relida (antes liso 0px, V30 f080/f083 parcial forte, zoom/perfil sem equivalente direto, DIAG rotulado). Dose inalterada: **nenhuma dose se fechar liso; fill10+flat0,5 seguro recentrado/composto no shader final se reaparecer; flat0,7 sem ganho; patch barriga decisão das donas** — Q33 segue a pergunta, nenhuma dose presumida.
- **v11 piso y + evidência amarrada** (relatório sha256 `{before['circulo11_rel']['sha256']}`): caixa y∈[0,330;0,500] para centro e remedido (pelve/ápice rejeitam), bools soltos trio/fila/GLB/hide/V30 amarrados à evidência e à identidade da folha.
- **v12 dose num passo só** (`{before['circulo12_rel']['sha256']}`): `decidir_v12` só doseia com aplicação validada na mesma chamada; flanco x=0,042 e override bloqueados.
- **v13 schema estrito** (`{before['circulo13_rel']['sha256']}`): sigma ausente não vira presumido, chaves extras/contrabando rejeitados, identidade repetida/sem snapshot da guarda bloqueada.
- **v14 identidade atual com origem** (`{before['circulo14_rel']['sha256']}`): trio velho consistente e GLB sem origem rejeitados, hide/frame canônicos, variante sem aplicação bloqueada.

### [pacote-decisao-v20-2026-12-14] SQUEEZE v36–v37 offline — resíduo intrínseco + guarda snapshot (Q18, sem pergunta nova, sem folha)
- **v36 centro-plano** (15/15; relatório sha256 `{before['squeeze36_rel']['sha256']}`): família dw/dx=0 em x=0 **não remove o resíduo 0,228 — intrínseco provado**; cp50 melhora Δgx central e desloca o vinco para −h/2; cúbico segue candidato padrão registrado pela frente, cp50 só se o zoom mostrar vinco central no cúbico e x=−h/2 limpo. Ápices H16 0,0 mm, dose0/linearidade exatas. Peso/largura/dose não decididos, nada compilado/renderizado/adotado (guarda exit 2).
- **v37 snapshot anti-TOCTOU** (17/17; `{before['squeeze37_rel']['sha256']}`): decisão vinculada ao digest do snapshot único, guarda provada 11/11 sintéticos, snapshot velho bloqueado não autoriza após o trio fechar; limites honestos (ABA, fila é fotografia de /proc, hash não prova autoria). Dose/Q18/tdose/h/peso seguem abertos; contrato exige snapshot liberado + verificar idêntico antes de cada Godot, zoom x=0/±h/2, hide só `dress_001*`+`panties_001*`.

### [pacote-decisao-v20-2026-12-14] PEÇA v15 — evidência nova para Q9 (sem pergunta nova)
- Veredito preservado (manifesto 155/155): **R(s) pelo raio local incluindo glande e bend de curvatura fecham sem quebrar ass 4/4/conexão/regressão/`max_local`, mas clearance amazon/ride não fecha em gap1,185.** Radial ride 13→10, amazon 10→8; r_local_max amazon 27,2–27,9 (glande); clearance amazon −2..−4 mm em gap1,185, só gap1,35 fecha 2–3/4; receita reancora patch ride com vetor medido provada só em DIAG (normativo disp 0 até a pelve aplicar); haste 1–2/5 dentro (posição). Alpha/gap seguem **Q9**, não decididos; próximo registrado: comprimento/capacidade distal+glande e/ou bend de malha com métrica de verts. V30 declarado (amazon sem equivalente; ass sem enquadramento exato; ride família igual). Hide `dress_001*` 1, `panties_001*` ausente declarado, `body_010*` mantido; DIAG-T rotulado. Relatório sha256 `{before['peca15_rel']['sha256']}`.

### [pacote-decisao-v20-2026-12-14] COSTURA nádegas v15 — evidência nova para Q26 (sem pergunta nova)
- Veredito preservado (manifesto 39/39): **dobra suavizada e tom melhor com gates verdes nos 3 diâmetros e ride diff 0,0 — mas o centro inferior ainda não lê dobra lisa do V30; não integrar.** Saia fairing cobre a dobra facetada sem tocar domos/gap/clearance; shade domos 0,85→0,79, sulco/AO reforçados; `max_local` 0,352/0,259/0,290, gap 1,185×D, interpenetração 0,0. Persistem polígonos pálidos planos centrais, spike/lineart lateral e especular manchado vs tan liso. Dose segue **Q26**. V30 f077 sem equivalente direto. Relatório sha256 `{before['costura15_rel']['sha256']}`, folha `{before['costura15_folha']['sha256']}`.

### [pacote-decisao-v20-2026-12-14] PERNA P5 + fusão v3 — evidência nova para Q34/Q35 (sem pergunta nova)
- **P5 aplicação v3** (manifesto 20/20; relatório sha256 `{before['pernaP5_rel']['sha256']}`): canela é o ganho (forma; y0,45 0,132→0,155 m, joelho max 1,422→1,324, peito/fora-perna disp 0,0); cauda1 troca max do gate (3,035→3,265) por refForma/virilha melhores — **dose cauda0/0,5/1 aberta para Lucas, não presumida**; rótula0 mesmos números de gate; legfix/stack reabrem o portão nesta base (margem 0,0027). Continua pose sapo 1,163 m/pés virados (P3) e centro da virilha fundido.
- **v3 fusão P3+P4** (manifesto 139/139 fora checkpoint/eventos vivos declarados; `{before['pernaV3_rel']['sha256']}`): F5/F10 estreitam frontal/quarter/zoom sem rasgo, F10 menos sapo ainda larga, margem p99 0,002→0,030/0,056, diamante 0,052→0,042/0,032 m persiste, pé −43 mm F10 a compensar; P5 **não empilhada aqui** — próxima fusão é P3 sobre GLB P5 re-medida. Dose P4base×F5×F10 (+legfix1/rótula0) segue **Q34/Q35**. V30 f080 sem equivalente direto de perna inteira nas duas; hide só `dress_001*`+`panties_001*`.

### [pacote-decisao-v20-2026-12-14] ROSTO v2 confirmado (Q13–Q15, sem duplicar)
- Rosto prioridade v2 já estava incorporado na folha 30 do pacote v19 com relatório sha256 `{before['rosto2_rel']['sha256']}` idêntico ao disco — preservado sem folha nova; rosto v3 parcial (folha sem trio) não incorporado, sem presumir dose/veredito.

### [pacote-decisao-v20-2026-12-14] INFRA checkpoint 1ae–1ai completas (sem pergunta de corpo)
- Auditorias de adoção v3 em sequência, manifesto 15/15 cada, nenhuma adoção sumiu, destino `tools/checkpoint_frentes/` segue pendente da folha D1–D7 real, nada integrado: **1ae** adoção 114→117 (relatório sha256 `{before['infra1ae_rel']['sha256']}`); **1af** 117→125 (`{before['infra1af_rel']['sha256']}`); **1ag** 125→130 (`{before['infra1ag_rel']['sha256']}`); **1ah** 130→140 (`{before['infra1ah_rel']['sha256']}`); **1ai** 140→144 (`{before['infra1ai_rel']['sha256']}`).
- Esta frente e o questionário v21 nasceram pelo kit v3 com biblioteca única e `--validar --estrito` ok.

### [pacote-decisao-v20-2026-12-14] SLOT render 2t–2v completos (sem pergunta de corpo; cordão real NO-GO)
- **2t** (22/22) código/config, UTF-16, prefixo e listas de topo; **2u** (22/22) UTF-32, binário/symlink, variante/zumbi/aninhado, consistência; **2v** (22/22) alias/poda, executável/config/binário, snapshot fecha com vivas, DONE/brief/store: adoção segue 0 nas vivas auditadas, store/ack/cordão reais não executados, **cordão real NO-GO**, nenhum Godot/frente viva tocado, fila não declarada único caminho. Relatórios sha256 2t `{before['slot2t_rel']['sha256']}`, 2u `{before['slot2u_rel']['sha256']}`, 2v `{before['slot2v_rel']['sha256']}`.

### [pacote-decisao-v20-2026-12-14] FOLHA/VEREDITO ID 3e–3i completos (sem pergunta de corpo; C2/passe de ID pendentes)
- Guarda snapshot com recusa provada e auditoria de adoção delta em sequência, manifesto 21/21 cada: **3e** (`{before['folhaid3e_rel']['sha256']}`), **3f** (`{before['folhaid3f_rel']['sha256']}`), **3g** (`{before['folhaid3g_rel']['sha256']}`), **3h** (`{before['folhaid3h_rel']['sha256']}`), **3i** (`{before['folhaid3i_rel']['sha256']}`). Adoção continua 0 nas prioritárias, executor guardado 3d pronto, C2 e passe de ID real pendentes de janela exclusiva — nenhum limiar declarado, nenhum render executado/travado.

### [pacote-decisao-v20-2026-12-14] COMMITS graduais rodadas 6–9 completas (registro; push pendente, esta frente não commita)
- Rodadas 6 (recuperação pós restart-drain, relatório sha256 `{before['commits6_rel']['sha256']}`), 7 (`{before['commits7_rel']['sha256']}`), 8 (`{before['commits8_rel']['sha256']}`) e 9 (`{before['commits9_rel']['sha256']}`), manifesto 10/10 cada, só parcial verificado, sem commit feio/reshape/tL. **Rodada 8 fechou HEAD `f54bdc53b27cfb6a56ba83899663cba0c2057096`, 129 commits locais** à frente da ref local stale; rodada 9 completa no inventário fecha 137 locais. **Push documental aguarda palavra nova explícita do Lucas** — sem push/fetch/rebase/force nesta frente.

## Índice mestre anterior preservado integralmente (pacote v19, sha256 `{before['pacote_v19_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v19 na íntegra (snapshot em `fontes/INDICE_pacote_v19.md`, hash conferido), sem apagar nem reabrir. Em conflito de leitura, as entradas v20 acima são a coleta mais nova; em particular: as guardas do círculo ganham v11–v14 (Q33), o squeeze ganha resíduo intrínseco/snapshot v36/v37 (Q18), peça v14 ganha R(s) local v15 (Q9), costura v14 ganha saia fairing v15 (Q26) e perna P4 ganha P5 + fusão F5/F10 (Q34/Q35).

{master_old}
## Aprendizado / limites
- Guarda que só amarra consistência interna aceita identidade velha/sem origem (círculo v14): amarrar ao snapshot atual e à origem, não só aos hashes entre si.
- Peso certo não zera vinco intrínseco (squeeze v36): centro-plano desloca o pior Δgx para −h/2; medir só o centro venderia ganho limpo falso. Snapshot por digest ≠ checar duas vezes (v37).
- R honesto expõe dose aberta (peça v15): clearance com raio local da glande mostra que gap1,185 não fecha — número pior e mais verdadeiro.
- Saia fairing lê melhor que restaurar topologia interna (costura v15), mas teto de clearance achata o piso central e especulariza claro.
- Fusão por receita com margem medida (perna v3): P3 abre a margem que viabiliza P5; empilhar sem re-medir reabriria o portão.
- Checkpoint kit v3 no nascimento (biblioteca única, `--estrito` ok) sem copiar/forkar; estado vivo fora do manifesto sha256, declarado. DIAG nunca vira validação; parcial sem trio não é entrega (lista no cabeçalho), sem presumir drain. Commits graduais registrados; esta frente não commita nem empurra.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE` nos dois diretórios; brief em `BRIEF.json`, julgamento em `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v20.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V20.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado acima). Próximo passo: Lucas responde `33_`/`35_`/`34_`/`9_`/`26_`/`18_` quando quiser (parcial/adiar vale), prioridades perna/braços/mãos/rosto/círculo seguem nas frentes próprias. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v20",meta,"Índice mestre até v20 em INDICE.md. Círculo v11-v14 guardas nenhuma dose/flat0,5 seguro Q33; squeeze v36/v37 Q18; peça v15 Q9; costura v15 Q26; perna P5/fusão Q34/Q35; infra 1ae-1ai; slot 2t-2v NO-GO; folha-ID 3e-3i; commits rodadas6-9 push pendente. H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok."))
json.dump({"pacote":"pacote-decisao-v20-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"coleta":COLETA,"parciais_nao_incorporados":PARCIAIS,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
SEM=[
 {"frente":"Registros Lucas/prioridades","mapeia_para":"Q19 resolvida; Q4/Q16/Q17 dose tL sem objeto; Q20 ressalva viva; Q29 reordenada","motivo":"julgamento registrado, sem reabrir; commits graduais sem commit feio/reshape/tL, push aguarda palavra do Lucas, esta frente não commita","folhas":[],"relatorio_sha256":None},
 {"frente":"círculo v11-v14 guardas offline nenhuma dose/flat0,5 seguro","mapeia_para":"Q33","motivo":"opções já perguntadas; guardas executáveis mudam a segurança, não a pergunta; nenhuma dose presumida","folhas":[],"relatorio_sha256":before["circulo14_rel"]["sha256"]},
 {"frente":"squeeze v36-v37 resíduo intrínseco/snapshot offline","mapeia_para":"Q18","motivo":"dose já perguntada; cúbico/cp50/quíntico são candidatas de zoom registradas, não decisão nova do Lucas nesta coleta","folhas":[],"relatorio_sha256":before["squeeze37_rel"]["sha256"]},
 {"frente":"peça v15 R(s) local/bend","mapeia_para":"Q9","motivo":"alpha/gap já perguntados; evidência nova não fecha clearance em gap1,185","folhas":["sheets/folha_decisao_35_peca_v15_Q9.png"],"relatorio_sha256":before["peca15_rel"]["sha256"]},
 {"frente":"costura v15 saia fairing/tom","mapeia_para":"Q26","motivo":"dose e direção já perguntadas; evidência nova não fecha o centro inferior","folhas":["sheets/folha_decisao_36_costura_v15_Q26.png"],"relatorio_sha256":before["costura15_rel"]["sha256"]},
 {"frente":"perna P5 + fusão v3 F5/F10","mapeia_para":"Q34/Q35","motivo":"dose da pilha e rótula/legfix já perguntadas; cauda/P3 são doses dentro das perguntas existentes, não presumidas","folhas":["sheets/folha_decisao_37_perna_P5_Q34_Q35.png","sheets/folha_decisao_38_perna_v3_fusao_Q34_Q35.png"],"relatorio_sha256":before["pernaV3_rel"]["sha256"]},
 {"frente":"rosto v2 confirmado folha 30","mapeia_para":"Q13-Q15","motivo":"já incorporado no v19 com hash idêntico, sem duplicar; rosto v3 parcial não incorporado","folhas":[],"relatorio_sha256":before["rosto2_rel"]["sha256"]},
 {"frente":"infra checkpoint 1ae-1ai","mapeia_para":"sem pergunta de corpo","motivo":"auditoria de adoção 114→144, destino pendente, nada integrado","folhas":[],"relatorio_sha256":before["infra1ai_rel"]["sha256"]},
 {"frente":"slot render 2t-2v","mapeia_para":"sem pergunta de corpo","motivo":"cordão real NO-GO, fila não é único caminho","folhas":[],"relatorio_sha256":before["slot2v_rel"]["sha256"]},
 {"frente":"folha/veredito ID 3e-3i","mapeia_para":"sem pergunta de corpo","motivo":"guarda snapshot/recusa provada; C2 e passe de ID pendentes de janela exclusiva, adoção 0 nas prioritárias","folhas":[],"relatorio_sha256":before["folhaid3i_rel"]["sha256"]},
 {"frente":"commits graduais rodadas 6-9","mapeia_para":"sem pergunta de corpo","motivo":"rodada 8 HEAD f54bdc53b27cfb6a56ba83899663cba0c2057096 129 locais, rodada 9 137 locais, push aguarda palavra explícita do Lucas","folhas":[],"relatorio_sha256":before["commits9_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v21 (sem pergunta nova; Q1–Q35 preservadas) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v21-2026-12-14/` nascido pelo kit checkpoint v3 (biblioteca única, `--validar --estrito` ok; `front.json`=spec, brief=`BRIEF.json`, plan/run, julgamento manual só após olhar as folhas): adendo a Q1–Q35, preservadas sem reabrir nem presumir resposta, **sem pergunta nova** porque nenhuma decisão realmente nova surgiu nesta coleta (círculo→Q33, squeeze→Q18, peça→Q9, costura→Q26, perna→Q34/Q35, rosto v2→Q13–Q15 já folha 30). {REG} Coleta completa até o build incorporada no pacote v20: {COLETA}. Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (folhas 35/36/37/38 do pacote v20; demais evidências nas folhas 01–34 do pacote). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida, ordem das opções não é preferência. Parciais sem trio verificável não incorporados, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

**Como responder:** ex. `33C` (círculo nenhuma dose), `33A` (flat0,5 seguro), `35B` (rótula1+legfix0), `34_` (perna P5 cauda/fusão F5/F10), `9_` (peça v15 alpha/gap), `26_` (costura v15), `18_` (squeeze v36/v37) — pode responder parcial, fora de ordem, ou “adiar”. Q19 não precisa de resposta (H16 fechado/perfeito 13:08); Q4/Q16/Q17 dose tL sem objeto (tL rejeitado 13:29, pré-tL).

## Folhas v21
{sheet_lines(qmeta)}

## Sem pergunta nova (mapeamento, evidência no pacote v20)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q35 (preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK (**tL rejeitado 13:29, pré-tL**) · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça (**evidência v15 R(s) local/bend**) · Q10 fluido (v25) · Q11 cabelo (16a–e) · Q12 câmeras · Q13–Q15 rosto (D w50/w100, v2 folha 30) · Q16 bdose/Q17 npdose-thdose (**dose tL sem objeto, rejeitado**) · Q18 squeeze (**evidência v36/v37 resíduo intrínseco/snapshot**) · Q19 H16 **RESOLVIDA/FECHADA — perfeito 13:08** · Q20 barriga (v8 + **ressalva viva círculo; dose do círculo é Q33**) · Q21a manga B/C · Q22 boca (v16) · Q23 braços antecipada (substituída Q31) · Q24 panties (v11) · Q25 pelve (v14 dose intermediária, halo de volta) · Q26 costura (**evidência v15 saia fairing/tom**) · Q27/Q28 titjob (protoV histórica) · Q29 prioridade unificado (**reordenada: perna/braços/mãos/rosto/círculo**) · Q30 decurl d50 · Q31 braços (v6/v6b) · Q32 dedo mãos v15 · Q33 círculo (**evidência v11–v14 guardas: nenhuma dose/flat0,5 seguro**) · Q34 perna dose da pilha (**evidência P5 cauda + fusão F5/F10**) · Q35 perna rótula/legfix (**idem**). Índices anteriores: pacote v19 sha256 `{before['pacote_v19_indice_snapshot']['sha256']}`, questionário v20 sha256 `{before['quest_v20_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q35 nem o já julgado; nenhuma pergunta nova porque cauda/P3 (perna), R(s)/bend (peça) e saia fairing (costura) são evidência/dose dentro das perguntas existentes. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Nenhuma dose do círculo presumida: guardas v11–v14 protegem a decisão, decisão segue do Lucas na Q33.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE`; brief `BRIEF.json`, julgamento `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v21.py` (mesmo gerador do pacote v20). JSON: `questionario.json`. Manifesto: `MANIFESTO_V21.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado). Próximo passo: Lucas responde `33_`/`35_`/`34_`/`9_`/`26_`/`18_` quando quiser (parcial/adiar vale). 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v21 (sem pergunta nova, Q1-Q35)",qmeta,"Responder 33_/35_/34_/9_/26_/18_ (parcial/adiar vale). Peça v15, costura v15, perna P5/fusão."))
json.dump({"pacote":"decisoes-lucas-v21-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"registros_lucas":REG,"adendo_de":"Q1–Q35 preservadas sem reabrir; Q19 RESOLVIDA/FECHADA; Q4/Q16/Q17 dose tL sem objeto (rejeitado); nenhuma pergunta nova","como_responder":"33_/35_/34_/9_/26_/18_ etc. (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","perguntas_novas":[],"sem_pergunta_nova":SEM,"parciais_nao_incorporados":PARCIAIS,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v21-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
src=pathlib.Path(__file__).resolve(); dst=(que/"make_decisoes_v21.py").resolve()
if src!=dst: shutil.copy(src,dst)
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
for out,name in [(pac,"MANIFESTO_V20.sha256"),(que,"MANIFESTO_V21.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
            lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos (estado vivo checkpoint fora, declarado)")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
