import hashlib, json, pathlib, html, shutil
from PIL import Image
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
gen20=(S/"pacote-decisao-v20-2026-12-14/make_pacote_v20.py").read_text()
ns={}
exec(gen20[:gen20.index("\npac=S/")],ns)
SRC=ns["SRC"]; SHEETS=ns["SHEETS"]; bands=ns["bands"]; build=ns["build"]
CLAUSE=ns["CLAUSE"]; HIDE=ns["HIDE"]; sha=ns["sha"]
def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"
SRC.update({
 "pacote_v20_indice_snapshot":"scratch/pacote-decisao-v21-2026-12-14/fontes/INDICE_pacote_v20.md",
 "quest_v21_indice_snapshot":"scratch/pacote-decisao-v21-2026-12-14/fontes/INDICE_questionario_v21.md",
 "barriga9_folha":"scratch/barriga-umbigo-v9-2026-12-14/sheets/folha_decisao_v9.png",
 "barriga9_zoom":"scratch/barriga-umbigo-v9-2026-12-14/sheets/folha_zoom_material_v9.png",
 "barriga9_rel":"scratch/barriga-umbigo-v9-2026-12-14/RELATORIO.md",
 "rosto3_dose":"scratch/rosto-prioridade-v3-2026-12-14/sheets/folha_dose_close8_v30.png",
 "rosto3_combos":"scratch/rosto-prioridade-v3-2026-12-14/sheets/folha_combos_tresquartos_perfil_v30.png",
 "rosto3_diag":"scratch/rosto-prioridade-v3-2026-12-14/sheets/folha_perfil_DIAG_v30.png",
 "rosto3_pescoco":"scratch/rosto-prioridade-v3-2026-12-14/sheets/folha_pescoco_costura.png",
 "rosto3_rel":"scratch/rosto-prioridade-v3-2026-12-14/RELATORIO.md",
 "saia6_folha":"scratch/saia-v6-2026-12-14/folhas/folha_complemento_saia_v5b_v6_v30.png",
 "saia6_semroupa":"scratch/saia-v6-2026-12-14/folhas/folha_semroupa_v5b_v6.png",
 "saia6_diag":"scratch/saia-v6-2026-12-14/folhas/folha_diag_saia_v6_v30.png",
 "saia6_rel":"scratch/saia-v6-2026-12-14/RELATORIO_SAIA_V6.md",
 "perna4_fusao":"scratch/perna-titjob-aplicacao-v4-2026-12-14/sheets/folha_v30_fusao_p3p5_v4.png",
 "perna4_cauda":"scratch/perna-titjob-aplicacao-v4-2026-12-14/sheets/folha_v30_cauda_v4.png",
 "perna4_zoom":"scratch/perna-titjob-aplicacao-v4-2026-12-14/sheets/folha_zoom_fusao_v4.png",
 "perna4_rel":"scratch/perna-titjob-aplicacao-v4-2026-12-14/RELATORIO.md",
 "costura16_folha":"scratch/nadegas-costura-v16-2026-12-14/sheets/folha_costura_v16.png",
 "costura16_rel":"scratch/nadegas-costura-v16-2026-12-14/RELATORIO.md",
 "slot2w_rel":"scratch/infra-render-slot-ack-2w-2026-12-14/RELATORIO.md",
})
for v in (15,16,17): SRC[f"circulo{v}_rel"]=f"scratch/circulo-preto-barriga-titjob-v{v}-2026-12-14/RELATORIO.md"
for v in (38,39,40,41): SRC[f"squeeze{v}_rel"]=f"scratch/titjob-squeeze-v{v}-2026-12-14/RELATORIO_V{v}.md"
for v in (10,11,12,13): SRC[f"barriga{v}_rel"]=f"scratch/barriga-umbigo-v{v}-2026-12-14/RELATORIO.md"
for c in ("aj","ak","al","am"): SRC[f"infra1{c}_rel"]=f"scratch/infra-checkpoint-auditoria-1{c}-2026-12-14/RELATORIO.md"
for c in "jkl": SRC[f"folhaid3{c}_rel"]=f"scratch/infra-folha-veredito-id-3{c}-2026-12-14/RELATORIO.md"
for n in (10,11,12,13): SRC[f"commits{n}_rel"]=f"scratch/checkpoints-graduais-rodada{n}-fidelidade-v30-2026-12-14/RELATORIO.md"
assert sha(W/SRC["pacote_v20_indice_snapshot"])=="8ded0d5fa117ede42948af502b8f9b1125e1154b82be653addf3e4c403ed51a1"
assert sha(W/SRC["quest_v21_indice_snapshot"])=="c2fe3e22e29d66479864c48a200e28682b4df99ffc2784f4bbc926e648376c7b"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
ns["SRC"]=SRC; ns["before"]=before
build.__globals__["SRC"]=SRC; build.__globals__["before"]=before
SHEETS=SHEETS+[
 ("folha_decisao_39_barriga_v9_zM_Q20.png","BARRIGA/UMBIGO v9 zM intermediária + OPAQUE — corda 1,3 mm sem cintura larga, círculo ausente nesta base (Q20)",
  ["zM entre zD/zE: déficit corda 1,3 mm, pinça costela +0,6, fenda preservada, peito/pelve disp 0,0; OPAQUE elimina risco BLEND sem custo visual (max_local materiais ≤0,0045). Dose zD×zM×zE e D2 não decididas, não integrar; v10–v13 só fechamento/guardas offline.",
   "V30 base sem equivalente direto; titjob f_083 parcial forte (umbigo não visível) — declarado. DIAG perfil/bellyside rotulado na folha-fonte, nunca validação; hide só dress_001*+panties_001* normativo."],
  bands("barriga9_folha",3,"barriga v9 zD zM zE V30 sem equivalente base f083 parcial DIAG rotulado")+bands("barriga9_zoom",1,"barriga v9 zoom material BLEND MASK OPAQUE")),
 ("folha_decisao_40_rosto_v3_dose_E_Q13_Q15.png","ROSTO v3 curva de dose + E dividido lábios×perfil — boca cheia sem apagar nariz, dose aberta (Q13–Q15)",
  ["Curva w25/50/75/100 legível/monotônica; E L100P50 lê equilibrado no frontal (registro da frente, não presumido), soma E 100/100 = D exato, costura pescoço 2,315→0,0 mm. Dose A/B/C/D/E + pesos não decidida, não integrar.",
   "V30 sem equivalente direto de close/perfil (contexto f_001/f_040/f_080 declarado); hide dress_001*+panties_001* hidden=11, nunca body_010* normativo (casaco visível); DIAG sem cabelo rotulado separado."],
  bands("rosto3_dose",2,"rosto v3 dose close8 V30 sem equivalente direto")+bands("rosto3_combos",1,"rosto v3 combos tresquartos perfil")+bands("rosto3_diag",1,"rosto v3 perfil DIAG rotulado")+bands("rosto3_pescoco",1,"rosto v3 pescoco costura A D E")),
 ("folha_decisao_41_saia_v6_cintura.png","SAIA v6 corretivo cintura hip_ride — pares >20 mm −64% ride, buraco central persiste (sem pergunta nova)",
  ["v6a fecha fenda medida entre fragmentos delta-zero preservando v5b baixo/base/amazon/corpo exatos (sem roupa max_local 0,0 16/16), sem membrana; v6b dobra painel, não melhor. Não fecha buraco central nem aproxima do V30; dose não decidida, não integrar.",
   "V30 f_020/f_025/f_077 sem equivalente direto, base sem equivalente — declarado. Hide sem-roupa só dress_001*+panties_001* (11 ocultas); body_010* oculto só no DIAG rotulado, nunca normativo."],
  bands("saia6_folha",3,"saia v6 complemento v5b v6 V30 sem equivalente direto")+bands("saia6_semroupa",2,"saia v6 sem roupa corpo intocado")+bands("saia6_diag",1,"saia v6 DIAG rotulado")),
 ("folha_decisao_42_perna_aplicacao_v4_fusao_Q34_Q35.png","PERNA aplicação v4 fusão P3×P5 + cauda — P3 abre margem e amortece cauda; centro fundido é pelve (Q34/Q35)",
  ["F5/F10 estreitam (1,163→1,097/1,024 m) sem rasgo, margem 0,002→0,027/0,050, cauda sob F10 custa pouco; cauda0/0,5/1 indistinguível a olho. Dose P3long5×10/cauda/stack/rótula-legfix aberta, não presumida; pé −21/−43 mm e centro fundido são integração/pelve.",
   "V30 f080 sem equivalente direto de perna inteira, f080close parcial — declarado. Hide só dress_001*+panties_001* (hidden_n=11), nunca body_010*, sem DIAG nesta frente."],
  bands("perna4_fusao",1,"perna v4 fusao P3xP5 V30 f080 sem equivalente direto")+bands("perna4_cauda",1,"perna v4 cauda doses")+bands("perna4_zoom",1,"perna v4 zoom fusao")),
 ("folha_decisao_43_costura_v16_Q26.png","COSTURA nádegas v16 AO/normal — tom e spike fecham, slab ainda lê placa plana (Q26)",
  ["AO apron/borda + normal: gap luminância 43,7→7,1, spike some sem buraco, gates = v15 (max_local 0,352/0,259/0,290, gap1,185×D, interpen. 0,0), ride diff 0,0. Piso central ainda não lê dobra lisa; dose/forma geométrica aberta, não integrar.",
   "V30 f077 sem equivalente direto — declarado. Hide só dress_001*+panties_001* normativo conforme frente; DIAG rotulado quando houver, nunca validação."],
  bands("costura16_folha",2,"costura v16 ass ride V30 f077 sem equivalente direto")),
]
pac=S/"pacote-decisao-v21-2026-12-14"; que=S/"decisoes-lucas-v22-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_39","folha_decisao_40","folha_decisao_41","folha_decisao_42","folha_decisao_43"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
REG=("Lucas 2026-12-14 13:08: **H16 perfeito/fechado, Q19 resolvida, peito não iterar**. "
 "13:29: **tL rejeitado, voltar ao pré-tL; vestido ok; prioridade perna bugada/braços/mãos/rosto** — Q4/Q16/Q17 dose tL sem objeto. "
 "13:45: **círculo preto na barriga titjob** — ressalva viva sobre Q20; causa provada no v17 (dent/normal, Q33), guardas offline v6–v17 sem apagar a ressalva. "
 "14:50: **commits graduais mesmo parcial verificado, sem commit feio/reshape/tL** — rodadas 10–13 completas (HEAD rodada 13 `92f30fa0b275f387a9cd2f8083f537b8fb774862`, 164 locais), push aguarda palavra explícita do Lucas; esta frente não commita nem empurra. "
 "Prioridades: **perna/braços/mãos/rosto/círculo**.")
COLETA=("círculo v15/v16/v17 offline (14/14 cada, folha v2 de referência byte-idêntica, Q33), "
 "squeeze v38/v39/v40/v41 offline sem folha (17/17 cada, guarda PNG/alfa, Q18), "
 "barriga v9 zM/OPAQUE (folha 39, trio fechado na v10) + v10 fechamento/v11 coordenação/v12/v13 guardas offline (Q20), "
 "rosto v3 curva/E dividido (folha 40, Q13–Q15; manifesto com 4 folhas de nome nu fora dele, declarado pela rodada de commits), "
 "saia v6 cintura (folha 41, sem pergunta nova), perna aplicação v4 fusão P3×P5+cauda (folha 42, manifesto 34 linhas, Q34/Q35), "
 "costura nádegas v16 AO/normal (folha 43, manifesto 39/39, Q26), "
 "infra checkpoint auditoria 1aj/1ak/1al/1am (adoção 144→172), slot render 2w (cordão NO-GO), "
 "folha/veredito ID 3j/3k/3l (21/21 cada), commits graduais rodadas 10/11/12/13 (HEAD rodada 13 `92f30fa0b275f387a9cd2f8083f537b8fb774862`, 164 locais, push aguarda palavra do Lucas)")
PARCIAIS=("corpo-unificado-v11, fluido-v26, cabelo-depois17, titjob-protoW, maos-v16 (folhas sem RELATORIO/manifesto), "
 "titjob-bracos-v7 (só RELATORIO_v6_ref), panties-pele-v12, peca-pelve-v16 (só RELATORIO_V15), perna-titjob-aplicacao-v5, "
 "perna-titjob-v4 (RELATORIO+manifesto sem DONE), rosto-prioridade-v4, pelve-v15, nadegas-costura-v17, saia-v7, boca-blow-v18, "
 "barriga-umbigo-v14, infra slot 2x, infra checkpoint 1an, folha-ID 3m, nadegas-domo-entradas-v1, tM (sem trio localizável)")
master_old=(W/SRC["pacote_v20_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v21 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14+v15+v16+v17+v18+v19+v20+v21 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v21-2026-12-14/` nascido pelo kit checkpoint v3 (`gerar_frente_v3.py`, biblioteca única via PYTHONPATH, `--validar --estrito` ok nos dois diretórios; `front.json`=spec, brief=`BRIEF.json`, plan/run, julgamento manual só após olhar as folhas) — regenera folhas 01–38 do pacote v20 a partir das fontes (recortes 1:1 refeitos) e incorpora somente coletas completas posteriores até o build por trio/hash integral conferido com arquivo (prefixo não é hash): {COLETA}. {REG} Originais v20/v21 relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido (recomendação registrada de frente-fonte é citada como dela, não presumida aqui). {HIDE} **Nenhuma pergunta nova** — todo o resto mapeia sem duplicar (círculo v15–v17→Q33, squeeze v38–v41→Q18, barriga v9–v13→Q20, rosto v3→Q13–Q15, saia v6 sem Q, perna v4→Q34/Q35, costura v16→Q26, infra/slot/folha-ID/commits sem pergunta de corpo). Q1–Q35 preservadas; parcial/adiar vale. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado nas fontes anteriores. Parciais/restart sem trio verificável na hora do build NÃO incorporados como entrega, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

## Folhas v21 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v21 sobre o mestre v20 (sem apagar o registro anterior)
- **Círculo: guardas v11–v14 ganham v15–v17** — hide real/canônico, roupa fora do hide/corpo ausente, identidade nós/folha amarrada, denylist/genérico/dois-corpos, folha da própria versão; dose segue não decidida (nenhuma dose/flat0,5 seguro, Q33), trio final aberto/fila ocupada, sem render novo.
- **Squeeze: guarda snapshot ganha PNG-válida/anti-symlink (v38), PNG completa decodificável (v39), folha não-branca pixels reconstruídos (v40), alfa-correto tRNS/opacos (v41, Q18)** — snapshot segue BLOQUEADO exit2 nas quatro; dose/peso/largura abertos, sem compilar/renderizar.
- Barriga v8→v9 zM intermediária/OPAQUE (39, Q20) + v10–v13 fechamento/coordenação/guardas offline; rosto v2→v3 curva/E dividido (40, Q13–Q15); saia v5→v6 cintura (41, sem Q); perna P5/fusão→aplicação v4 P3×P5 empilhada por receita (42, Q34/Q35); costura v15→v16 AO/normal (43, Q26).
- Infra checkpoint 1ai→1aj→1ak→1al→1am (adoção 144→172), slot 2v→2w (cordão real segue NO-GO), folha/veredito ID 3i→3j→3k→3l (adoção 0 nas prioritárias, C2/passe de ID pendentes de janela exclusiva).
- **Commits graduais rodadas 10–13 completas: rodada 13 HEAD `92f30fa0b275f387a9cd2f8083f537b8fb774862`, 164 commits locais — push aguarda palavra explícita do Lucas**; esta frente não commita/empurra.
- **H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok.**
- Cadeia regenerada: folhas 01–38 refeitas das mesmas fontes do v20 (recortes reverificados), mestre v20 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`.

## Índice mestre — entradas v21

### [pacote-decisao-v21-2026-12-14] Registros Lucas + prioridades (sem reabrir o julgado)
- {REG}
- Efeito nas perguntas: Q19 resolvida (H16); Q4/Q16/Q17 dose tL sem objeto; Q20 com zM/OPAQUE v9 e ressalva viva do círculo, Q33 com guardas v15–v17 (nenhuma dose/flat0,5 seguro); Q18 com guarda PNG/alfa v38–v41; Q13–Q15 com curva/E v3; Q26 com AO/normal v16; Q34/Q35 com fusão P3×P5 v4; Q29 prioridade perna/braços/mãos/rosto/círculo. Commits graduais não autorizam commit feio/reshape/tL nem push sem palavra explícita.

### [pacote-decisao-v21-2026-12-14] CÍRCULO v15–v17 offline — guardas da decisão, nenhuma dose (Q33; Q20 ressalva viva)
- Todas offline sem render (trio final corpo-unificado-v11/barriga/squeeze aberto + fila Godot ocupada + sem GLB único nos snapshots; nenhum GLB empilhado), manifesto 14/14 cada, folha v2 de referência byte-idêntica `b3b322579aeee4a570b1b70beaba211207cce4ee8e86c77eaac79f3ec6bbd61f` relida (antes liso 0px, V30 f080/f083 parcial forte, zoom/perfil sem equivalente direto, DIAG rotulado). Dose inalterada: **nenhuma dose se fechar liso; fill10+flat0,5 seguro recentrado/composto no shader final se reaparecer; flat0,7 sem ganho; patch barriga decisão das donas** — Q33 segue a pergunta, nenhuma dose presumida.
- **v15 hide real/path canônico/folha com origem** (relatório sha256 `{before['circulo15_rel']['sha256']}`): hide inventado/incompleto, path GLB não-canônico e folha sem origem bloqueados.
- **v16 roupa fora do hide/identidade amarrada** (`{before['circulo16_rel']['sha256']}`): `dress_002`/caixa/genérico de roupa, corpo ausente, nós/folha soltos e cópia da referência bloqueados.
- **v17 denylist/genérico/dois-corpos** (`{before['circulo17_rel']['sha256']}`): concatenados e termos genéricos de roupa, lista de nós subset sem amarra de conteúdo e folha v16/futura/referência bloqueados.

### [pacote-decisao-v21-2026-12-14] SQUEEZE v38–v41 offline — guarda PNG/alfa, snapshot bloqueado (Q18, sem pergunta nova, sem folha)
- **v38 PNG-válida/anti-symlink** (17/17; relatório sha256 `{before['squeeze38_rel']['sha256']}`), **v39 PNG completa decodificável** (17/17; `{before['squeeze39_rel']['sha256']}`), **v40 folha não-branca pixels reconstruídos** (17/17; `{before['squeeze40_rel']['sha256']}`), **v41 alfa-correto tRNS/opacos** (17/17; `{before['squeeze41_rel']['sha256']}`): snapshot novo único anti-TOCTOU **BLOQUEADO exit2 nas quatro** (trio sem fechamento hash+folha, fila Godot ocupada), guardas provadas offline (12/12→18/18→28/28→43/43). Resíduo 0,228 intrínseco (v36) e cúbico×cp50×quíntico de zoom seguem; dose/Q18/tdose/h/peso abertos, nada compilado/renderizado/adotado. Contrato exige snapshot liberado + verificar idêntico antes de cada Godot, zoom x=0/±h/2, hide só `dress_001*`+`panties_001*`.

### [pacote-decisao-v21-2026-12-14] BARRIGA v9–v13 — zM/OPAQUE + guardas (Q20, sem pergunta nova)
- **v9 zM** (trio fechado mecanicamente na v10; relatório sha256 `{before['barriga9_rel']['sha256']}`, folha `{before['barriga9_folha']['sha256']}`): intermediária real entre zD/zE (corda 1,3 mm, pinça +0,6, sem cintura larga), OPAQUE elimina risco BLEND sem custo visual (`max_local` materiais ≤0,0045), fenda preservada, peito/pelve disp 0,0; **círculo preto ausente nesta base** (objeto da base cage+squeeze, não ajustar aqui). Dose zD×zM×zE/D2 seguem **Q20**, não decididas; perfil normativo refém do casaco declarado.
- **v10** fechamento mecânico v9 + receita (`{before['barriga10_rel']['sha256']}`), **v11** coordenação offline unificado/pelve/círculo (`{before['barriga11_rel']['sha256']}`), **v12** guarda fecha 7 furos (`{before['barriga12_rel']['sha256']}`), **v13** guarda fecha 9 furos (`{before['barriga13_rel']['sha256']}`) — nenhum render novo, nenhum GLB vivo empilhado, dose/D2 não decididas.

### [pacote-decisao-v21-2026-12-14] ROSTO v3 — curva de dose + E dividido (Q13–Q15, sem pergunta nova)
- Veredito preservado (relatório sha256 `{before['rosto3_rel']['sha256']}`; manifesto com as 4 folhas de nome nu fora dele, declarado — hashes das folhas conferidos com arquivo nesta coleta): **curva w25/50/75/100 legível/monotônica, E dividido lábios×perfil dá boca cheia sem apagar nariz (soma 100/100 = D exato), costura pescoço 2,315→0,0 mm, cum sem regressão.** Dose A/B/C/D/E + pesos segue **Q13–Q15**, não presumida (E L100P50 equilibrado é registro da frente). V30 sem equivalente direto de close/perfil; hide `dress_001*`+`panties_001*` hidden=11, nunca `body_010*` normativo; DIAG sem cabelo rotulado.

### [pacote-decisao-v21-2026-12-14] SAIA v6 — cintura hip_ride (sem pergunta nova, dose aberta registrada)
- Veredito preservado (relatório sha256 `{before['saia6_rel']['sha256']}`): **v6a fecha a fenda de cintura medida entre fragmentos delta-zero (pares >20 mm −64% ride) preservando corpo/base/amazon exatos, sem membrana — mas não fecha o buraco central visível nem aproxima do V30; não integrar.** v6b dobra painel. Dose não decidida e sem Q própria nesta coleta (não inventar pergunta; vestido ok, baixa prioridade). V30 sem equivalente direto declarado; hide sem-roupa só `dress_001*`+`panties_001*`, `body_010*` só DIAG rotulado.

### [pacote-decisao-v21-2026-12-14] PERNA aplicação v4 — fusão P3×P5 + cauda (Q34/Q35, sem pergunta nova)
- Veredito preservado (relatório sha256 `{before['perna4_rel']['sha256']}`): **P3 empilhado sobre P5 por receita estreita sem rasgo (F10 menos sapo ainda larga), abre margem 8–18× e amortece o custo da cauda; cauda0/0,5/1 indistinguível a olho; centro fundido/diamante é geometria da pelve, não dose de perna.** Dose P3long5×10, cauda, stack (Q34) e rótula/legfix (Q35) abertas, não presumidas; pé −21/−43 mm a compensar na integração. V30 f080 sem equivalente direto de perna inteira; hide só `dress_001*`+`panties_001*`.

### [pacote-decisao-v21-2026-12-14] COSTURA nádegas v16 — AO/normal (Q26, sem pergunta nova)
- Veredito preservado (manifesto 39/39; relatório sha256 `{before['costura16_rel']['sha256']}`, folha `{before['costura16_folha']['sha256']}`): **AO/normal fechou tom (gap luminância 43,7→7,1) e spike com gates verdes nos 3 diâmetros e ride diff 0,0 — mas slab ainda lê placa plana com aresta e o piso central não lê dobra lisa do V30; não integrar.** Próxima alavanca é geometria (apron recolhido/saia sobre borda), dose/forma segue **Q26**. V30 f077 sem equivalente direto.

### [pacote-decisao-v21-2026-12-14] INFRA checkpoint 1aj–1am completas (sem pergunta de corpo)
- Auditorias de adoção v3 em sequência, nenhuma adoção sumiu, destino `tools/checkpoint_frentes/` segue pendente da folha D1–D7 real, nada integrado: **1aj** adoção 144→152 (relatório sha256 `{before['infra1aj_rel']['sha256']}`); **1ak** 152→159 (`{before['infra1ak_rel']['sha256']}`); **1al** 159→167 (`{before['infra1al_rel']['sha256']}`); **1am** 167→172 (`{before['infra1am_rel']['sha256']}`).
- Esta frente e o questionário v22 nasceram pelo kit v3 com biblioteca única e `--validar --estrito` ok.

### [pacote-decisao-v21-2026-12-14] SLOT render 2w completo (sem pergunta de corpo; cordão real NO-GO)
- **2w** sufixo duplo/binário/doc, spawn indireto/ofuscado, campos obrigatórios, atividade profunda/variantes: adoção gate 0/16, ensaio 14 cenários sem violação, store/ack/cordão reais não executados, **cordão real NO-GO**, nenhum Godot/frente viva tocado, fila não declarada único caminho. Relatório sha256 `{before['slot2w_rel']['sha256']}`.

### [pacote-decisao-v21-2026-12-14] FOLHA/VEREDITO ID 3j–3l completos (sem pergunta de corpo; C2/passe de ID pendentes)
- Guarda snapshot com recusa provada e auditoria de adoção delta em sequência, manifesto 21/21 cada: **3j** (`{before['folhaid3j_rel']['sha256']}`), **3k** (`{before['folhaid3k_rel']['sha256']}`), **3l** recusa só-por-Godot real (`{before['folhaid3l_rel']['sha256']}`). Adoção continua 0 nas prioritárias, C2 e passe de ID real pendentes de janela exclusiva — nenhum limiar declarado, nenhum render executado/travado.

### [pacote-decisao-v21-2026-12-14] COMMITS graduais rodadas 10–13 completas (registro; push pendente, esta frente não commita)
- Rodadas 10 (relatório sha256 `{before['commits10_rel']['sha256']}`), 11 (`{before['commits11_rel']['sha256']}`), 12 (`{before['commits12_rel']['sha256']}`) e 13 (`{before['commits13_rel']['sha256']}`), só parcial verificado, sem commit feio/reshape/tL. **Rodada 13 fechou HEAD `92f30fa0b275f387a9cd2f8083f537b8fb774862`, 164 commits locais** à frente da ref local stale. **Push documental aguarda palavra nova explícita do Lucas** — sem push/fetch/rebase/force nesta frente.

## Índice mestre anterior preservado integralmente (pacote v20, sha256 `{before['pacote_v20_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v20 na íntegra (snapshot em `fontes/INDICE_pacote_v20.md`, hash conferido), sem apagar nem reabrir. Em conflito de leitura, as entradas v21 acima são a coleta mais nova; em particular: as guardas do círculo ganham v15–v17 (Q33), o squeeze ganha guarda PNG/alfa v38–v41 (Q18), barriga ganha zM/OPAQUE v9 (Q20), rosto ganha curva/E v3 (Q13–Q15), perna ganha fusão P3×P5 v4 (Q34/Q35) e costura ganha AO/normal v16 (Q26).

{master_old}
## Aprendizado / limites
- Hide declarado ≠ hide real (círculo v15–v17): amarrar nomes reais do GLB, roupa fora do prefixo e identidade da folha, não só a forma da declaração.
- Folha que existe ≠ folha válida (squeeze v38–v41): PNG truncada/branca/alfa errado fechava trio falso; decodificar e medir pixels opacos.
- Material opaco remove risco de ordenação sem custo visual medido (barriga v9); círculo ausente numa base não prova ausência na base unificada — re-medir ao unificar.
- Dividir morph separa decisões misturadas (rosto v3 lábios×perfil, soma exata provada); manifesto com folha de nome nu fora dele é divergência declarada, não trio limpo.
- Corretivo só na prim principal abre cintura contra fragmentos delta-zero (saia v6); pares de fronteira da união são a métrica.
- Margem aberta pelo eixo muda o preço das doses de morph (perna v4): julgar cauda na base fundida; centro fundido invariante a dose é pelve.
- AO casa tom mas não apaga aresta geométrica nem outline de profundidade (costura v16): próxima dose é forma, não shade.
- Checkpoint kit v3 no nascimento (biblioteca única, `--estrito` ok) sem copiar/forkar; estado vivo fora do manifesto sha256, declarado. DIAG nunca vira validação; parcial sem trio não é entrega (lista no cabeçalho), sem presumir drain. Commits graduais registrados; esta frente não commita nem empurra.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE` nos dois diretórios; brief em `BRIEF.json`, julgamento em `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v21.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V21.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado acima). Próximo passo: Lucas responde `33_`/`20_`/`13-15_`/`34_`/`35_`/`26_`/`18_` quando quiser (parcial/adiar vale), prioridades perna/braços/mãos/rosto/círculo seguem nas frentes próprias. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v21",meta,"Índice mestre até v21 em INDICE.md. Círculo v15-v17 guardas nenhuma dose/flat0,5 seguro Q33; squeeze v38-v41 Q18; barriga v9 zM Q20; rosto v3 Q13-Q15; saia v6; perna v4 fusão Q34/Q35; costura v16 Q26; infra 1aj-1am; slot 2w NO-GO; folha-ID 3j-3l; commits rodadas10-13 push pendente. H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok."))
json.dump({"pacote":"pacote-decisao-v21-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"coleta":COLETA,"parciais_nao_incorporados":PARCIAIS,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
SEM=[
 {"frente":"Registros Lucas/prioridades","mapeia_para":"Q19 resolvida; Q4/Q16/Q17 dose tL sem objeto; Q20 ressalva viva; Q29 reordenada","motivo":"julgamento registrado, sem reabrir; commits graduais sem commit feio/reshape/tL, push aguarda palavra do Lucas, esta frente não commita","folhas":[],"relatorio_sha256":None},
 {"frente":"círculo v15-v17 guardas offline nenhuma dose/flat0,5 seguro","mapeia_para":"Q33","motivo":"opções já perguntadas; guardas executáveis mudam a segurança, não a pergunta; nenhuma dose presumida","folhas":[],"relatorio_sha256":before["circulo17_rel"]["sha256"]},
 {"frente":"squeeze v38-v41 guarda PNG/alfa offline snapshot bloqueado","mapeia_para":"Q18","motivo":"dose já perguntada; guarda endurecida não libera render nem decide dose/peso","folhas":[],"relatorio_sha256":before["squeeze41_rel"]["sha256"]},
 {"frente":"barriga v9 zM/OPAQUE + v10-v13 guardas","mapeia_para":"Q20","motivo":"dose zD/zM/zE e D2 já perguntadas; zM é opção intermediária dentro da pergunta existente","folhas":["sheets/folha_decisao_39_barriga_v9_zM_Q20.png"],"relatorio_sha256":before["barriga9_rel"]["sha256"]},
 {"frente":"rosto v3 curva/E dividido","mapeia_para":"Q13-Q15","motivo":"dose A/B/C/D/E e pesos já perguntados; E separa eixos dentro das perguntas existentes","folhas":["sheets/folha_decisao_40_rosto_v3_dose_E_Q13_Q15.png"],"relatorio_sha256":before["rosto3_rel"]["sha256"]},
 {"frente":"saia v6 cintura hip_ride","mapeia_para":"sem pergunta nova","motivo":"dose aberta registrada sem Q própria; vestido ok/baixa prioridade, não inventar pergunta nesta coleta","folhas":["sheets/folha_decisao_41_saia_v6_cintura.png"],"relatorio_sha256":before["saia6_rel"]["sha256"]},
 {"frente":"perna aplicação v4 fusão P3xP5 + cauda","mapeia_para":"Q34/Q35","motivo":"dose da pilha e rótula/legfix já perguntadas; P3long/cauda são doses dentro das perguntas existentes, não presumidas","folhas":["sheets/folha_decisao_42_perna_aplicacao_v4_fusao_Q34_Q35.png"],"relatorio_sha256":before["perna4_rel"]["sha256"]},
 {"frente":"costura v16 AO/normal","mapeia_para":"Q26","motivo":"dose e direção já perguntadas; evidência nova fecha tom/spike, não a forma central","folhas":["sheets/folha_decisao_43_costura_v16_Q26.png"],"relatorio_sha256":before["costura16_rel"]["sha256"]},
 {"frente":"infra checkpoint 1aj-1am","mapeia_para":"sem pergunta de corpo","motivo":"auditoria de adoção 144→172, destino pendente, nada integrado","folhas":[],"relatorio_sha256":before["infra1am_rel"]["sha256"]},
 {"frente":"slot render 2w","mapeia_para":"sem pergunta de corpo","motivo":"cordão real NO-GO, fila não é único caminho","folhas":[],"relatorio_sha256":before["slot2w_rel"]["sha256"]},
 {"frente":"folha/veredito ID 3j-3l","mapeia_para":"sem pergunta de corpo","motivo":"guarda snapshot/recusa provada; C2 e passe de ID pendentes de janela exclusiva, adoção 0 nas prioritárias","folhas":[],"relatorio_sha256":before["folhaid3l_rel"]["sha256"]},
 {"frente":"commits graduais rodadas 10-13","mapeia_para":"sem pergunta de corpo","motivo":"rodada 13 HEAD 92f30fa0b275f387a9cd2f8083f537b8fb774862 164 locais, push aguarda palavra explícita do Lucas","folhas":[],"relatorio_sha256":before["commits13_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v22 (sem pergunta nova; Q1–Q35 preservadas) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v22-2026-12-14/` nascido pelo kit checkpoint v3 (biblioteca única, `--validar --estrito` ok; `front.json`=spec, brief=`BRIEF.json`, plan/run, julgamento manual só após olhar as folhas): adendo a Q1–Q35, preservadas sem reabrir nem presumir resposta, **sem pergunta nova** porque nenhuma decisão realmente nova surgiu nesta coleta (círculo→Q33, squeeze→Q18, barriga→Q20, rosto→Q13–Q15, saia sem Q, perna→Q34/Q35, costura→Q26). {REG} Coleta completa até o build incorporada no pacote v21: {COLETA}. Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (folhas 39/40/41/42/43 do pacote v21; demais evidências nas folhas 01–38 do pacote). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida, ordem das opções não é preferência. Parciais sem trio verificável não incorporados, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

**Como responder:** ex. `33C` (círculo nenhuma dose), `33A` (flat0,5 seguro), `20_` (barriga zD/zM/zE), `13-15_` (rosto curva/E), `34_`/`35_` (perna fusão/cauda/rótula-legfix), `26_` (costura v16), `18_` (squeeze v38–v41) — pode responder parcial, fora de ordem, ou “adiar”. Q19 não precisa de resposta (H16 fechado/perfeito 13:08); Q4/Q16/Q17 dose tL sem objeto (tL rejeitado 13:29, pré-tL).

## Folhas v22
{sheet_lines(qmeta)}

## Sem pergunta nova (mapeamento, evidência no pacote v21)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q35 (preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK (**tL rejeitado 13:29, pré-tL**) · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça (evidência v15 R(s) local/bend) · Q10 fluido (v25) · Q11 cabelo (16a–e) · Q12 câmeras · Q13–Q15 rosto (**evidência v3 curva/E dividido**) · Q16 bdose/Q17 npdose-thdose (**dose tL sem objeto, rejeitado**) · Q18 squeeze (**evidência v38–v41 guarda PNG/alfa, snapshot bloqueado**) · Q19 H16 **RESOLVIDA/FECHADA — perfeito 13:08** · Q20 barriga (**evidência v9 zM/OPAQUE + ressalva viva círculo; dose do círculo é Q33**) · Q21a manga B/C · Q22 boca (v16) · Q23 braços antecipada (substituída Q31) · Q24 panties (v11) · Q25 pelve (v14 dose intermediária, halo de volta) · Q26 costura (**evidência v16 AO/normal**) · Q27/Q28 titjob (protoV histórica) · Q29 prioridade unificado (**reordenada: perna/braços/mãos/rosto/círculo**) · Q30 decurl d50 · Q31 braços (v6/v6b) · Q32 dedo mãos v15 · Q33 círculo (**evidência v15–v17 guardas: nenhuma dose/flat0,5 seguro**) · Q34 perna dose da pilha (**evidência v4 fusão P3×P5/cauda**) · Q35 perna rótula/legfix (**idem**). Índices anteriores: pacote v20 sha256 `{before['pacote_v20_indice_snapshot']['sha256']}`, questionário v21 sha256 `{before['quest_v21_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q35 nem o já julgado; nenhuma pergunta nova porque zM (barriga), E dividido (rosto), P3long/cauda (perna) e AO/normal (costura) são evidência/dose dentro das perguntas existentes, e saia v6 fica sem Q própria registrada. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Nenhuma dose do círculo presumida: guardas v15–v17 protegem a decisão, decisão segue do Lucas na Q33.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE`; brief `BRIEF.json`, julgamento `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v22.py` (mesmo gerador do pacote v21). JSON: `questionario.json`. Manifesto: `MANIFESTO_V22.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado). Próximo passo: Lucas responde `33_`/`20_`/`13-15_`/`34_`/`35_`/`26_`/`18_` quando quiser (parcial/adiar vale). 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v22 (sem pergunta nova, Q1-Q35)",qmeta,"Responder 33_/20_/13-15_/34_/35_/26_/18_ (parcial/adiar vale). Barriga v9, rosto v3, saia v6, perna v4, costura v16."))
json.dump({"pacote":"decisoes-lucas-v22-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"registros_lucas":REG,"adendo_de":"Q1–Q35 preservadas sem reabrir; Q19 RESOLVIDA/FECHADA; Q4/Q16/Q17 dose tL sem objeto (rejeitado); nenhuma pergunta nova","como_responder":"33_/20_/13-15_/34_/35_/26_/18_ etc. (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","perguntas_novas":[],"sem_pergunta_nova":SEM,"parciais_nao_incorporados":PARCIAIS,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v22-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
src=pathlib.Path(__file__).resolve(); dst=(que/"make_decisoes_v22.py").resolve()
if src!=dst: shutil.copy(src,dst)
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
for out,name in [(pac,"MANIFESTO_V21.sha256"),(que,"MANIFESTO_V22.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
            lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos (estado vivo checkpoint fora, declarado)")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
