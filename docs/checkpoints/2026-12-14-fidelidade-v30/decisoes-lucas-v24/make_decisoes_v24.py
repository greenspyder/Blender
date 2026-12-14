import hashlib, json, pathlib, html, shutil
from PIL import Image
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
gen22=(S/"pacote-decisao-v22-2026-12-14/make_pacote_v22.py").read_text()
ns={}
exec(gen22[:gen22.index("\npac=S/")],ns)
SRC=ns["SRC"]; SHEETS=ns["SHEETS"]; bands=ns["bands"]; build=ns["build"]
CLAUSE=ns["CLAUSE"]; HIDE=ns["HIDE"]; sha=ns["sha"]
assert CLAUSE=="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"
SRC.update({
 "pacote_v22_indice_snapshot":"scratch/pacote-decisao-v23-2026-12-14/fontes/INDICE_pacote_v22.md",
 "quest_v23_indice_snapshot":"scratch/pacote-decisao-v23-2026-12-14/fontes/INDICE_questionario_v23.md",
 "perna6_v30":"scratch/perna-titjob-aplicacao-v6-2026-12-14/sheets/folha_v30_alem_f10_v6.png",
 "perna6_perfil":"scratch/perna-titjob-aplicacao-v6-2026-12-14/sheets/folha_perfil_alem_f10_v6.png",
 "perna6_zoom":"scratch/perna-titjob-aplicacao-v6-2026-12-14/sheets/folha_zoom_pe_groin_v6.png",
 "perna6_rel":"scratch/perna-titjob-aplicacao-v6-2026-12-14/RELATORIO.md",
 "domo1_folha":"scratch/nadegas-domo-entradas-v1-2026-12-14/sheets/folha_v30_lado_a_lado.png",
 "domo1_rel":"scratch/nadegas-domo-entradas-v1-2026-12-14/RELATORIO.md",
 "peca16_amazon":"scratch/peca-pelve-v16-2026-12-14/out_v16/folha_v16_distal_amazon_v30.png",
 "peca16_assride":"scratch/peca-pelve-v16-2026-12-14/out_v16/folha_v16_distal_ass_ride_v30.png",
 "peca16_rel":"scratch/peca-pelve-v16-2026-12-14/RELATORIO.md",
 "boca19_folha":"scratch/boca-blow-v19-2026-12-14/sheets/folha_blow_v19_v30.png",
 "boca19_rel":"scratch/boca-blow-v19-2026-12-14/RELATORIO.md",
 "rosto9_folha":"scratch/rosto-prioridade-v9-2026-12-14/sheets/folha_guarda_v9_v30.png",
})
for v in (19,20,21,22): SRC[f"barriga{v}_rel"]=f"scratch/barriga-umbigo-v{v}-2026-12-14/RELATORIO.md"
for v in (21,22,23,24): SRC[f"circulo{v}_rel"]=f"scratch/circulo-preto-barriga-titjob-v{v}-2026-12-14/RELATORIO.md"
for v in (44,45,46): SRC[f"squeeze{v}_rel"]=f"scratch/titjob-squeeze-v{v}-2026-12-14/RELATORIO_V{v}.md"
for v in (7,8,9): SRC[f"rosto{v}_rel"]=f"scratch/rosto-prioridade-v{v}-2026-12-14/RELATORIO.md"
for c in ("z","aa"): SRC[f"slot2{c}_rel"]=f"scratch/infra-render-slot-ack-2{c}-2026-12-14/RELATORIO.md"
for c in "stu": SRC[f"folhaid3{c}_rel"]=f"scratch/infra-folha-veredito-id-3{c}-2026-12-14/RELATORIO.md"
for n in (15,16,17,18): SRC[f"commits{n}_rel"]=f"scratch/checkpoints-graduais-rodada{n}-fidelidade-v30-2026-12-14/RELATORIO.md"
assert sha(W/SRC["pacote_v22_indice_snapshot"])=="2231b2d525e588866aa90afff4c009ffd69fb87eac6ce71ed545a1285322fc74"
assert sha(W/SRC["quest_v23_indice_snapshot"])=="77d8bb21245ce8b603734a839f1d09b851fffb16532d2c1fd82882144505681b"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
ns["SRC"]=SRC; ns["before"]=before
build.__globals__["SRC"]=SRC; build.__globals__["before"]=before
SHEETS=SHEETS+[
 ("folha_decisao_50_perna_aplicacao_v6_Q34_Q35.png","PERNA aplicação v6 além F10 — yaw no tornozelo estreita sem tocar contato; dose P3/yaw/via abertas (Q34/Q35)",
  ["Além F10 (F12,5/F15, quad90tor sobrevivente): yaw Y mundial no tornozelo estreita 90 mm sem tocar contato/pitch/p99/peito; teto é tornozelo saturando na fração 75 + joelho alto. Diamante groin persiste; braços/mãos-caroço persistem (frentes próprias). Dose P3long 5/10/12,5/15, yaw 0/10/20, via/fração, cauda, stack Q34 e rótula/legfix Q35 abertas, não presumidas; nada integrado.",
   "V30 sem equivalente direto de perna inteira declarado conforme frente. Hide só dress_001*+panties_001* normativo (hidden_n=11), nunca body_010* (casaco visível declarado)."],
  bands("perna6_v30",1,"perna v6 alem F10 V30 sem equivalente direto")+bands("perna6_perfil",1,"perna v6 perfil alem F10")+bands("perna6_zoom",1,"perna v6 zoom pe groin")),
 ("folha_decisao_51_nadegas_domo_v1_Q26_DIAG.png","NÁDEGAS helper-domo+entradas v1 — morph provado numericamente, leitura normativa bloqueada por casaco/câmera (Q26, DIAG rotulado)",
  ["Morph-domo replica padrão H16 sem tocar peito (disp0 exato, max_local proxy p95 0,021/máx 0,260; 741 verts, disp máx 11,92 mm) e DIAG mostra domos+sulco sem cratera — mas normativo casaco cobre nádegas e câmeras rear perto demais: dose 6/12/18 mm não julgável nestes prints, não presumida. Combinar com costura v17 exige re-medir gap/clearance/max_local. Avanço de fundação, NÃO fecha visual.",
   "V30 sem equivalente direto declarado. Hide normativo só dress_001*+panties_001* (hidden=13/14); body_010* oculto só no DIAG rotulado (hidden=23), nunca normativo."],
  bands("domo1_folha",2,"nadegas domo v1 lado a lado V30 sem equivalente direto DIAG rotulado")),
 ("folha_decisao_52_peca_pelve_v16_Q9_DIAG.png","PEÇA×pelve v16 capacidade/glande — amazon 15/16 e ass 4/4, ride k0/k2 e glande visual não fecham (Q9, DIAG rotulado)",
  ["Capacidade 170 mm + perfil/envelope corrigidos na raiz: amazon clearance local 15/16, ass 4/4, conexão dele disp0, regressão alpha0 exata, max_local idêntico, sem cratera. Não fechou: ride k0/k2 2/4, glande visual além do tubo em amazon/ride, haste 0–2/5, métrica de verts não é portão. Alpha/gap dose fina não decididos; nada integrado.",
   "V30 lado a lado nas folhas-fonte; enquadramento equivalente só onde declarado pela frente. Hide normativo só dress_001*+panties_001* (dress=1, panties ausente=0 declarado), body_010* mantido no normativo e oculto só no DIAG rotulado."],
  bands("peca16_amazon",1,"peca v16 distal amazon V30")+bands("peca16_assride",1,"peca v16 distal ass ride V30")),
 ("folha_decisao_53_boca_v19_Q22_DIAG.png","BOCA/blow v19 — conexão pelve legível no wide + câmera limite + hug folgado; max_local limite e dose não fecham (Q22/Q7, DIAG rotulado)",
  ["Wide/wide3 com chão+sombra e ponte com flare: conexão pelve dele→boca legível, não flutua; câmera limite corrigida; hug maioria folgada nas 4 fases, gramática antecipação/sucção/bloqueio/limite preservada. max_local limite 47,4 ainda pior que V17F, com variância entre runs declarada; morph p/ .blend receita pronta não executada; dose peça/D2 abertas, nada integrado.",
   "Wide sem equivalente direto no V30 (close cabeça+torso) declarado. Hide normativo só dress_001*+panties_001* (panties ausente probe=0 declarado), body_010* nunca oculto no normativo; DIAG diag_ringoff rotulado separado."],
  bands("boca19_folha",3,"boca v19 fases V30 wide sem equivalente direto DIAG rotulado")),
 ("folha_decisao_54_rosto_v9_guarda_Q13_Q15_DIAG.png","ROSTO v9 guarda offline — furos da v8 fechados, sem avanço visual; dose L/P aberta (Q13–Q15, DIAG rotulado)",
  ["v7/v8/v9 guardas offline em sequência (16/21/22 furos executáveis fechados) protegem transplante/receita v4 sem avanço visual novo; H16 disp0, olhos/cabelo delta0 salvo frente própria. Dose A/B/C/D/E + pesos L/P segue Q13–Q15, não presumida; nada integrado.",
   "V30 sem equivalente direto de close/perfil declarado conforme frente. Hide só dress_001*+panties_001* normativo, nunca body_010*; DIAG rotulado quando houver."],
  bands("rosto9_folha",2,"rosto v9 guarda V30 sem equivalente direto DIAG rotulado")),
]
pac=S/"pacote-decisao-v23-2026-12-14"; que=S/"decisoes-lucas-v24-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_50","folha_decisao_51","folha_decisao_52","folha_decisao_53","folha_decisao_54"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
REG=("Lucas 2026-12-14 13:08: **H16 perfeito/fechado, Q19 resolvida, peito não iterar**. "
 "13:29: **tL rejeitado, voltar ao pré-tL; vestido ok; prioridade perna bugada/braços/mãos/rosto** — Q4/Q16/Q17 dose tL sem objeto. "
 "13:45: **círculo preto na barriga titjob** — ressalva viva sobre Q20; causa provada no v17 (dent/normal, Q33), guardas offline sem apagar a ressalva. "
 "14:50: **commits graduais mesmo parcial verificado, sem commit feio/reshape/tL** — rodadas 15–18 completas (HEAD `5dba0e8d0bdd58c923cce86484be84f3b5c8300a`, 220 locais), push aguarda palavra explícita do Lucas; esta frente não commita nem empurra. "
 "16:31: **nádegas mais redondas reaproveitando o método do domo + patch das entradas lendo sem roupa** (abrir caminho lateralmente, nunca cratera). "
 "Prioridades: **perna/braços/mãos/rosto/círculo/nádegas**.")
COLETA=("perna aplicação v6 além F10/yaw tornozelo (folha 50, manifesto 184 arquivos, Q34/Q35), "
 "nádegas helper-domo+entradas v1 fundação numérica/leitura bloqueada casaco-câmera (folha 51, Q26), "
 "barriga v19/v20/v21/v22 guardas offline (12/12/12/12 furos fechados, Q20; v22 outra completa do snapshot), "
 "peça×pelve v16 capacidade/glande (folha 52, Q9), boca/blow v19 wide legível/hug folgado (folha 53, Q22/Q7), "
 "círculo v21/v22/v23/v24 guardas offline (14/14 cada, Q33), "
 "squeeze v44/v45/v46 offline sem folha (65/65, 76/76, 106/106; snapshot BLOQUEADO exit2, Q18), "
 "rosto v7/v8/v9 guardas offline (16/21/22 furos, folha 54, Q13–Q15), "
 "slot render 2z/2aa (cordão NO-GO), folha/veredito ID 3s/3t/3u (guarda snapshot, adoção delta), "
 "commits graduais rodadas 15–18 (HEAD `5dba0e8d0bdd58c923cce86484be84f3b5c8300a`, 220 locais, push aguarda palavra do Lucas)")
PARCIAIS=("corpo-unificado-v11, fluido-v26, cabelo-depois17, titjob-protoW, maos-v16, titjob-bracos-v7, panties-pele-v12, "
 "perna-titjob-v4, tM (sem trio localizável) e, no snapshot, sem DONE/trio: boca-blow-v20, checkpoints-graduais-rodada19, "
 "circulo-preto-barriga-titjob-v25, infra-render-slot-ack-2ab, nadegas-domo-entradas-v2, peca-pelve-v17, pelve-v16, "
 "perna-titjob-aplicacao-v7, rosto-prioridade-v10, saia-v8, titjob-squeeze-v47")
master_old=(W/SRC["pacote_v22_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v23 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14+v15+v16+v17+v18+v19+v20+v21+v22+v23 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v23-2026-12-14/` nascido pelo kit checkpoint v3 (`gerar_frente_v3.py`, biblioteca única via PYTHONPATH, `--validar --estrito` ok nos dois diretórios; `front.json`=spec, brief=`BRIEF.json`, plan/run, julgamento manual só após olhar as folhas) — regenera folhas 01–49 do pacote v22 a partir das fontes (recortes 1:1 refeitos) e incorpora somente coletas completas posteriores até o build por trio/hash integral conferido com arquivo (prefixo não é hash): {COLETA}. {REG} Bases integrais: pacote v22 INDICE sha256 `2231b2d525e588866aa90afff4c009ffd69fb87eac6ce71ed545a1285322fc74`, MANIFESTO `51e66a7580ec25ce3db755b000e951751ac65545b6f5daeab4fb14cc9635eead` 66/66, folhas 54, recortes 175, checkpoint `2da112dc033bfec449ea721c3694d7ec6853cb705d1ab58bec2e51a440f1acfd`, DONE `b6c20bbfc1504bbc869b521bf8aea3a524b0e4f12c78e95876dfd9b4402b1a77`; questionário v23 INDICE `77d8bb21245ce8b603734a839f1d09b851fffb16532d2c1fd82882144505681b`, MANIFESTO `12d8b283ee6e9ea20218d42fd0b0fa38fdde4f70b21f7bc7828d245b8bccc872` 19/19, recortes 23, checkpoint `f2f48e77be48afccdd423e3293a0302c7f463e689f3baeb18c03fb2ace63fabf`, DONE `4fdbd84a61a5b0c0c71344e416f2d80b590ef81fa93eb0a4ba691ed2d98a1b83`. Hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido. {HIDE} **Nenhuma pergunta nova** — todo o resto mapeia sem duplicar (perna v6→Q34/Q35, nádegas domo v1→Q26, barriga v19–v22→Q20, peça v16→Q9, boca v19→Q22/Q7, círculo v21–v24→Q33, squeeze v44–v46→Q18, rosto v7–v9→Q13–Q15, slot/folha-ID/commits sem pergunta de corpo). Q1–Q35 preservadas; parcial/adiar vale. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado nas fontes anteriores. Parciais sem trio verificável na hora do build NÃO incorporados como entrega, sem presumir veredito/causa/dose/drain e sem perseguir alvo móvel: {PARCIAIS}.

## Folhas v23 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v23 sobre o mestre v22 (sem apagar o registro anterior)
- Perna aplicação v5→v6 além F10/yaw tornozelo (50, Q34/Q35); nádegas domo+entradas v1 fundação (51, Q26, leitura bloqueada); peça v15→v16 capacidade/glande (52, Q9); boca v18→v19 wide legível/hug folgado (53, Q22/Q7); rosto guardas v7–v9 (54, Q13–Q15).
- **Círculo: guardas v18–v20 ganham v21–v24** offline; dose segue não decidida (nenhuma dose/flat0,5 seguro, Q33), trio aberto/fila ocupada, sem render novo.
- **Squeeze: guarda v44 65/65, v45 76/76, v46 106/106 (Q18)** — snapshot segue BLOQUEADO exit2; dose/peso abertos, sem compilar/renderizar.
- Barriga guardas v14–v18 ganham v19–v22 offline (12 furos cada); dose zD×zM×zE/D2 seguem Q20, nenhum render novo.
- Slot 2y→2z→2aa (cordão real segue NO-GO), folha/veredito ID 3r→3s→3t→3u (guarda snapshot/adoção delta, C2/passe de ID pendentes).
- **Commits graduais rodadas 15–18 completas: HEAD `5dba0e8d0bdd58c923cce86484be84f3b5c8300a`, 220 commits locais — push aguarda palavra explícita do Lucas**; esta frente não commita/empurra.
- **H16 perfeito Q19 fechada; tL rejeitado/pré-tL sem objeto, vestido ok.**
- Cadeia regenerada: folhas 01–49 refeitas das mesmas fontes do v22 (recortes reverificados), mestre v22 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`.

## Índice mestre — entradas v23

### [pacote-decisao-v23-2026-12-14] Registros Lucas + prioridades (sem reabrir o julgado)
- {REG}
- Efeito nas perguntas: Q19 resolvida (H16); Q4/Q16/Q17 dose tL sem objeto; Q34/Q35 com além-F10/yaw v6; Q26 com domo v1 (dose dentro da pergunta de nádegas, não presumida); Q9 com capacidade/glande v16; Q22/Q7 com wide/hug v19; Q20 com guardas v19–v22 e ressalva viva, Q33 com guardas v21–v24 (nenhuma dose/flat0,5 seguro); Q18 com guarda v44–v46; Q13–Q15 com guardas v7–v9; Q29 prioridade perna/braços/mãos/rosto/círculo/nádegas. Commits graduais não autorizam commit feio/reshape/tL nem push sem palavra explícita.

### [pacote-decisao-v23-2026-12-14] PERNA aplicação v6 — além F10, yaw no tornozelo (Q34/Q35, sem pergunta nova)
- Veredito preservado (manifesto 184 arquivos; relatório sha256 `{before['perna6_rel']['sha256']}`): **yaw Y mundial no tornozelo estreita 90 mm sem tocar contato/pitch/p99/peito — mais que +5° de P3; teto além-F10 é tornozelo saturando na fração 75 + joelho alto, quad90tor é a fração sobrevivente.** Diamante groin e braços/mãos-caroço persistem. Dose P3long/yaw/via/cauda/stack (**Q34**) e rótula/legfix (**Q35**) abertas, não presumidas; nada integrado. V30 sem equivalente direto de perna inteira; hide só `dress_001*`+`panties_001*` (hidden_n=11), nunca `body_010*`.

### [pacote-decisao-v23-2026-12-14] NÁDEGAS helper-domo + entradas v1 — fundação numérica, leitura bloqueada (Q26, sem pergunta nova)
- Veredito preservado (relatório sha256 `{before['domo1_rel']['sha256']}`, folha `{before['domo1_folha']['sha256']}`): **morph-domo replica o padrão H16 sem tocar peito (disp0 exato, `max_local` proxy baixo) e DIAG mostra domos+sulco sem cratera, mas no normativo o casaco cobre as nádegas e as câmeras rear estão perto demais — dose 6/12/18 mm não julgável nestes prints, avanço de fundação que NÃO fecha visual.** Próxima alavanca registrada: câmera rearwide sem casaco no stage correto (D2/Lucas) ou folha DIAG rotulada p/ dose; combinar com costura v17 exige re-medir gap/clearance/`max_local`. Dose segue **Q26**, não presumida; abrir caminho lateralmente, nunca cratera. V30 sem equivalente direto; hide normativo só `dress_001*`+`panties_001*`, `body_010*` só DIAG rotulado.

### [pacote-decisao-v23-2026-12-14] BARRIGA v19–v22 guardas offline (Q20, sem pergunta nova)
- **v19** fecha 12 furos da v18 (`{before['barriga19_rel']['sha256']}`), **v20** 12 da v19 (`{before['barriga20_rel']['sha256']}`), **v21** 12 da v20 (`{before['barriga21_rel']['sha256']}`), **v22** 12 da v21 (`{before['barriga22_rel']['sha256']}`, outra completa do snapshot) — unificado/pelve abertas + fila ocupada, decisão BLOQUEADO nos casos de furo, nenhum render novo, dose zD×zM×zE/D2 seguem **Q20** não decididas.

### [pacote-decisao-v23-2026-12-14] PEÇA×pelve v16 — capacidade/glande (Q9, sem pergunta nova)
- Veredito preservado (relatório sha256 `{before['peca16_rel']['sha256']}`): **capacidade 170 mm e perfil/envelope corrigidos na raiz fecharam amazon 15/16 e ass 4/4 com regressão alpha0 exata e `max_local` idêntico, sem cratera; ride k0/k2 2/4, glande visual além do tubo e haste 0–2/5 não fecharam.** Alpha/gap dose fina seguem **Q9**, não decididos; nada integrado. Hide normativo só `dress_001*`+`panties_001*` (panties ausente declarado), `body_010*` só DIAG rotulado.

### [pacote-decisao-v23-2026-12-14] BOCA/blow v19 — wide legível + hug folgado (Q22/Q7, sem pergunta nova)
- Veredito preservado (relatório sha256 `{before['boca19_rel']['sha256']}`, folha `{before['boca19_folha']['sha256']}`): **wide e câmera limite fecharam (conexão pelve→boca legível, hug maioria folgada, gramática preservada); `max_local` limite e dose não fecharam** (variância entre runs declarada; morph p/ `.blend` receita pronta, não executada). Dose da peça/D2 seguem abertas (**Q22/Q7**). Wide sem equivalente direto no V30 declarado; `panties_001*` ausente declarado; DIAG rotulado.

### [pacote-decisao-v23-2026-12-14] CÍRCULO v21–v24 offline — guardas da decisão, nenhuma dose (Q33; Q20 ressalva viva)
- Todas offline sem render (trio aberto/fila ocupada/sem GLB único), manifesto 14/14 cada, doses nascem 0. Dose inalterada: **nenhuma dose se fechar liso; fill10+flat0,5 seguro se reaparecer** — Q33 segue a pergunta, nenhuma dose presumida.
- **v21** lados/folha invisible-wip-parcial/fold plural (`{before['circulo21_rel']['sha256']}`); **v22** qualificador/folha vestida-isolada/fold sufixo (`{before['circulo22_rel']['sha256']}`); **v23** centro-mirror/folha tapada-crop/fold duplicata (`{before['circulo23_rel']['sha256']}`); **v24** mirror-posição/folha blur-miniatura/fold dígito (`{before['circulo24_rel']['sha256']}`).

### [pacote-decisao-v23-2026-12-14] SQUEEZE v44–v46 offline — guarda endurecida, snapshot bloqueado (Q18, sem pergunta nova, sem folha)
- **v44** provada 65/65 (relatório sha256 `{before['squeeze44_rel']['sha256']}`), **v45** 76/76 (`{before['squeeze45_rel']['sha256']}`), **v46** 106/106 (`{before['squeeze46_rel']['sha256']}`): snapshot novo único **BLOQUEADO exit2 nas três** (trio sem fechamento, fila Godot). Dose/Q18/tdose/h/peso abertos, nada compilado/renderizado/adotado.

### [pacote-decisao-v23-2026-12-14] ROSTO v7–v9 guardas offline (Q13–Q15, sem pergunta nova)
- **v7** 16 furos da v6 fechados (`{before['rosto7_rel']['sha256']}`), **v8** 21 da v7 (`{before['rosto8_rel']['sha256']}`), **v9** 22 da v8 (`{before['rosto9_rel']['sha256']}`) — sem avanço visual, H16 disp0, olhos/cabelo delta0 salvo frente própria. Dose A/B/C/D/E + pesos L/P segue **Q13–Q15**, não presumida. V30 sem equivalente direto de close/perfil; hide `dress_001*`+`panties_001*`, nunca `body_010*` normativo; DIAG rotulado.

### [pacote-decisao-v23-2026-12-14] SLOT render 2z–2aa completos (sem pergunta de corpo; cordão real NO-GO)
- **2z** wrapper/keyword, binário/textura, tilde/store, nível5 (relatório sha256 `{before['slot2z_rel']['sha256']}`); **2aa** operador/wrapper, binário/mídia, prefixo/store, nível6 (`{before['slot2aa_rel']['sha256']}`): **cordão real segue NO-GO**, fila não declarada único caminho, nenhum Godot/frente viva tocado.

### [pacote-decisao-v23-2026-12-14] FOLHA/VEREDITO ID 3s–3u completos (sem pergunta de corpo; C2/passe de ID pendentes)
- Guarda snapshot com recusa dois eixos e adoção delta em sequência: **3s** (`{before['folhaid3s_rel']['sha256']}`), **3t** (`{before['folhaid3t_rel']['sha256']}`), **3u** (`{before['folhaid3u_rel']['sha256']}`). C2 e passe de ID real pendentes de janela exclusiva — nenhum render executado/travado, sem avanço visual.

### [pacote-decisao-v23-2026-12-14] COMMITS graduais rodadas 15–18 completas (registro; push pendente, esta frente não commita)
- Rodada 15 (`{before['commits15_rel']['sha256']}`, HEAD `1b0264820cc96881ab869a84f1e1ef3a13f7b46a`, 176 locais), 16 (`{before['commits16_rel']['sha256']}`, HEAD `3215781f911b06b099f938e90f17c2af919d7e6f`, 205), 17 (`{before['commits17_rel']['sha256']}`, HEAD `255dce5a51069c2dede04a5728393549fd9745eb`, 210), 18 (`{before['commits18_rel']['sha256']}`, HEAD `5dba0e8d0bdd58c923cce86484be84f3b5c8300a`, 220) — só parcial verificado, sem commit feio/reshape/tL. **Push documental aguarda palavra nova explícita do Lucas** — sem push/fetch/rebase/force nesta frente.

## Índice mestre anterior preservado integralmente (pacote v22, sha256 `{before['pacote_v22_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v22 na íntegra (snapshot em `fontes/INDICE_pacote_v22.md`, hash conferido), sem apagar nem reabrir. Em conflito de leitura, as entradas v23 acima são a coleta mais nova; em particular: perna ganha além-F10/yaw v6 (Q34/Q35), nádegas ganham domo v1 (Q26), peça ganha capacidade/glande v16 (Q9), boca ganha wide/hug v19 (Q22/Q7), rosto ganha guardas v7–v9 (Q13–Q15), círculo/squeeze/barriga ganham guardas offline (Q33/Q18/Q20).

{master_old}
## Aprendizado / limites
- Largura de perna sem yaw mede pé, não pose (perna v6): julgar estreitamento com yaw separado, senão a dose P3 paga joelho pelo pé.
- Técnica do domo transfere p/ nádega sem tocar H16 (domo v1); gargalo visual é casaco `body_010*`+câmera rear, não a dose — sem D2/câmera, dose maior só aumenta diff numérico.
- Clearance negativo pode ser taper/capacidade/perfil empilhados, não dose (peça v16); métrica de verts sem writeback calibrado não é portão.
- Offset wide era staging+oclusão (boca v19): chão/sombra/flare fazem a conexão ler; `max_local` com variância entre runs não credita ganho só ao parâmetro.
- Guardas offline (barriga/círculo/squeeze/rosto) protegem a decisão sem decidir dose; snapshot bloqueado não autoriza render depois.
- Checkpoint kit v3 no nascimento (biblioteca única, `--estrito` ok) sem copiar/forkar; estado vivo fora do manifesto sha256, declarado. DIAG nunca vira validação; parcial sem trio não é entrega (lista no cabeçalho), sem presumir drain nem perseguir alvo móvel. Commits graduais registrados; esta frente não commita nem empurra.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE` nos dois diretórios; brief em `BRIEF.json`, julgamento em `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v23.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V23.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado acima). Próximo passo: Lucas responde `34_`/`35_`/`26_`/`9_`/`22_`/`13-15_`/`33_`/`20_`/`18_` quando quiser (parcial/adiar vale), prioridades perna/braços/mãos/rosto/círculo/nádegas seguem nas frentes próprias. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v23",meta,"Índice mestre até v23 em INDICE.md. Perna v6 Q34/Q35; nádegas domo v1 Q26; barriga v19-v22 Q20; peça v16 Q9; boca v19 Q22; círculo v21-v24 Q33; squeeze v44-v46 Q18; rosto v7-v9 Q13-Q15; slot 2z-2aa NO-GO; folha-ID 3s-3u; commits rodadas15-18 push pendente. H16 perfeito Q19 fechada; tL sem objeto, vestido ok."))
json.dump({"pacote":"pacote-decisao-v23-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"coleta":COLETA,"parciais_nao_incorporados":PARCIAIS,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
SEM=[
 {"frente":"Registros Lucas/prioridades","mapeia_para":"Q19 resolvida; Q4/Q16/Q17 dose tL sem objeto; Q20 ressalva viva; Q29 reordenada","motivo":"julgamento registrado, sem reabrir; commits graduais sem commit feio/reshape/tL, push aguarda palavra do Lucas, esta frente não commita","folhas":[],"relatorio_sha256":None},
 {"frente":"perna aplicação v6 além F10/yaw tornozelo","mapeia_para":"Q34/Q35","motivo":"dose P3/yaw/via/cauda/stack e rótula/legfix já perguntados; yaw é dose dentro das perguntas existentes, não presumida","folhas":["sheets/folha_decisao_50_perna_aplicacao_v6_Q34_Q35.png"],"relatorio_sha256":before["perna6_rel"]["sha256"]},
 {"frente":"nádegas helper-domo+entradas v1","mapeia_para":"Q26","motivo":"dose de nádegas já perguntada; domo 6/12/18 é dose dentro da pergunta existente e leitura normativa bloqueada por casaco/câmera, não presumida","folhas":["sheets/folha_decisao_51_nadegas_domo_v1_Q26_DIAG.png"],"relatorio_sha256":before["domo1_rel"]["sha256"]},
 {"frente":"barriga v19-v22 guardas offline","mapeia_para":"Q20","motivo":"dose zD/zM/zE e D2 já perguntadas; guardas protegem a decisão, não decidem","folhas":[],"relatorio_sha256":before["barriga22_rel"]["sha256"]},
 {"frente":"peça×pelve v16 capacidade/glande","mapeia_para":"Q9","motivo":"dose alpha/gap da peça já perguntada; capacidade/perfil são evidência dentro da pergunta existente","folhas":["sheets/folha_decisao_52_peca_pelve_v16_Q9_DIAG.png"],"relatorio_sha256":before["peca16_rel"]["sha256"]},
 {"frente":"boca/blow v19 wide legível/hug folgado","mapeia_para":"Q22/Q7","motivo":"dose da peça/D2 já perguntadas; wide/hug são evidência dentro das perguntas existentes","folhas":["sheets/folha_decisao_53_boca_v19_Q22_DIAG.png"],"relatorio_sha256":before["boca19_rel"]["sha256"]},
 {"frente":"círculo v21-v24 guardas offline nenhuma dose/flat0,5 seguro","mapeia_para":"Q33","motivo":"opções já perguntadas; guardas executáveis mudam a segurança, não a pergunta; nenhuma dose presumida","folhas":[],"relatorio_sha256":before["circulo24_rel"]["sha256"]},
 {"frente":"squeeze v44-v46 guarda offline snapshot bloqueado","mapeia_para":"Q18","motivo":"dose já perguntada; guarda endurecida não libera render nem decide dose/peso","folhas":[],"relatorio_sha256":before["squeeze46_rel"]["sha256"]},
 {"frente":"rosto v7-v9 guardas offline","mapeia_para":"Q13-Q15","motivo":"dose A/B/C/D/E e pesos L/P já perguntados; guardas protegem a receita v4 sem avanço visual","folhas":["sheets/folha_decisao_54_rosto_v9_guarda_Q13_Q15_DIAG.png"],"relatorio_sha256":before["rosto9_rel"]["sha256"]},
 {"frente":"slot render 2z-2aa","mapeia_para":"sem pergunta de corpo","motivo":"cordão real NO-GO, fila não é único caminho","folhas":[],"relatorio_sha256":before["slot2aa_rel"]["sha256"]},
 {"frente":"folha/veredito ID 3s-3u","mapeia_para":"sem pergunta de corpo","motivo":"guarda snapshot/recusa provada; C2 e passe de ID pendentes de janela exclusiva","folhas":[],"relatorio_sha256":before["folhaid3u_rel"]["sha256"]},
 {"frente":"commits graduais rodadas 15-18","mapeia_para":"sem pergunta de corpo","motivo":"HEAD 5dba0e8d0bdd58c923cce86484be84f3b5c8300a 220 locais, push aguarda palavra explícita do Lucas","folhas":[],"relatorio_sha256":before["commits18_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v24 (sem pergunta nova; Q1–Q35 preservadas) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v24-2026-12-14/` nascido pelo kit checkpoint v3 (biblioteca única, `--validar --estrito` ok; `front.json`=spec, brief=`BRIEF.json`, plan/run, julgamento manual só após olhar as folhas): adendo a Q1–Q35, preservadas sem reabrir nem presumir resposta, **sem pergunta nova** porque nenhuma decisão realmente nova surgiu nesta coleta (perna→Q34/Q35, nádegas domo→Q26, barriga→Q20, peça→Q9, boca→Q22/Q7, círculo→Q33, squeeze→Q18, rosto→Q13–Q15). {REG} Coleta completa até o build incorporada no pacote v23: {COLETA}. Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (folhas 50/51/52/53/54 do pacote v23; demais evidências nas folhas 01–49 do pacote). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida, ordem das opções não é preferência. Parciais sem trio verificável não incorporados, sem presumir veredito/causa/dose/drain e sem perseguir alvo móvel: {PARCIAIS}.

**Como responder:** ex. `34_`/`35_` (perna P3/yaw/via/stack/rótula-legfix), `26_` (nádegas domo/costura), `9_` (peça alpha/gap), `22_` (boca dose/D2), `13-15_` (rosto L/P), `33C` (círculo nenhuma dose), `33A` (flat0,5 seguro), `20_` (barriga zD/zM/zE), `18_` (squeeze v44–v46) — pode responder parcial, fora de ordem, ou “adiar”. Q19 não precisa de resposta (H16 fechado/perfeito 13:08); Q4/Q16/Q17 dose tL sem objeto (tL rejeitado 13:29, pré-tL).

## Folhas v24
{sheet_lines(qmeta)}

## Sem pergunta nova (mapeamento, evidência no pacote v23)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q35 (preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK (**tL rejeitado 13:29, pré-tL**) · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow (**evidência v19 wide/hug**) · Q8 H15 · Q9 peça (**evidência v16 capacidade/glande**) · Q10 fluido (v25) · Q11 cabelo (16a–e) · Q12 câmeras · Q13–Q15 rosto (**evidência v4 combos + guardas v7–v9**) · Q16 bdose/Q17 npdose-thdose (**dose tL sem objeto, rejeitado**) · Q18 squeeze (**evidência v44–v46 guarda, snapshot bloqueado**) · Q19 H16 **RESOLVIDA/FECHADA — perfeito 13:08** · Q20 barriga (**guardas v19–v22 + ressalva viva círculo; dose do círculo é Q33**) · Q21a manga B/C · Q22 boca (**evidência v19 wide legível/hug folgado**) · Q23 braços antecipada (substituída Q31) · Q24 panties (v11) · Q25 pelve (evidência v15 fusão de borda) · Q26 costura/nádegas (**evidência v17 tuck + domo v1 fundação**) · Q27/Q28 titjob (protoV histórica) · Q29 prioridade unificado (**reordenada: perna/braços/mãos/rosto/círculo/nádegas**) · Q30 decurl d50 · Q31 braços (v6/v6b) · Q32 dedo mãos v15 · Q33 círculo (**evidência v21–v24 guardas: nenhuma dose/flat0,5 seguro**) · Q34 perna dose da pilha (**evidência v6 além-F10/yaw**) · Q35 perna rótula/legfix (**idem**). Índices anteriores: pacote v22 sha256 `{before['pacote_v22_indice_snapshot']['sha256']}`, questionário v23 sha256 `{before['quest_v23_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q35 nem o já julgado; nenhuma pergunta nova porque yaw (perna), domo (nádegas), capacidade/glande (peça) e wide/hug (boca) são evidência/dose dentro das perguntas existentes. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Nenhuma dose do círculo presumida: guardas v21–v24 protegem a decisão, decisão segue do Lucas na Q33. Leitura do domo bloqueada por casaco/câmera não vira dose julgada.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE`; brief `BRIEF.json`, julgamento `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v24.py` (mesmo gerador do pacote v23). JSON: `questionario.json`. Manifesto: `MANIFESTO_V24.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado). Próximo passo: Lucas responde `34_`/`35_`/`26_`/`9_`/`22_`/`13-15_`/`33_`/`20_`/`18_` quando quiser (parcial/adiar vale). 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v24 (sem pergunta nova, Q1-Q35)",qmeta,"Responder 34_/35_/26_/9_/22_/13-15_/33_/20_/18_ (parcial/adiar vale). Perna v6, nádegas domo v1, peça v16, boca v19, rosto v9."))
json.dump({"pacote":"decisoes-lucas-v24-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"registros_lucas":REG,"adendo_de":"Q1–Q35 preservadas sem reabrir; Q19 RESOLVIDA/FECHADA; Q4/Q16/Q17 dose tL sem objeto (rejeitado); nenhuma pergunta nova","como_responder":"34_/35_/26_/9_/22_/13-15_/33_/20_/18_ etc. (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","perguntas_novas":[],"sem_pergunta_nova":SEM,"parciais_nao_incorporados":PARCIAIS,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v24-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
src=pathlib.Path(__file__).resolve(); dst=(que/"make_decisoes_v24.py").resolve()
if src!=dst: shutil.copy(src,dst)
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
for out,name in [(pac,"MANIFESTO_V23.sha256"),(que,"MANIFESTO_V24.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
            lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos (estado vivo checkpoint fora, declarado)")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
