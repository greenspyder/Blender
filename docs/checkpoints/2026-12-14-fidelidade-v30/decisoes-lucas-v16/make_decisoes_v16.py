import hashlib, json, pathlib, html, shutil
from PIL import Image, ImageDraw, ImageFont
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
HIDE="Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; DIAG separado/rotulado quando houver, nunca é validação. Contagem por padrão com `*` conforme relatório de cada frente."
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
def font(sz,b=False): return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if b else ''}.ttf",sz)
# SRC+SHEETS 01-07 herdados do gerador v14 (definições reutilizadas, recortes refeitos 1:1)
gen14=(S/"pacote-decisao-v14-2026-12-14/make_pacote_v14.py").read_text()
ns={"W":W,"S":S,"sha":sha}
exec(gen14[gen14.index("gen13="):gen14.index("\nbefore=")],ns)
SRC=ns["SRC"]
SRC.update({
 "pacote_v14_indice_snapshot":"scratch/pacote-decisao-v15-2026-12-14/fontes/INDICE_pacote_v14.md",
 "quest_v15_indice_snapshot":"scratch/pacote-decisao-v15-2026-12-14/fontes/INDICE_questionario_v15.md",
 "pant10_folha":"scratch/panties-pele-v10-2026-12-14/folha_ass_v9ac_v10bdijkl_semroupa_comroupa_diag_titjob_base_v30.png",
 "pant10_rel":"scratch/panties-pele-v10-2026-12-14/RELATORIO.md",
 "boca16_folha":"scratch/boca-blow-v16-2026-12-14/sheets/folha_blow_v16_v30.png",
 "boca16_rel":"scratch/boca-blow-v16-2026-12-14/RELATORIO.md",
 "maos15_principal":"scratch/maos-v15-2026-12-14/sheets/folha_principal_v14_v15.png",
 "maos15_dose":"scratch/maos-v15-2026-12-14/sheets/folha_dose_dedos.png",
 "maos15_rel":"scratch/maos-v15-2026-12-14/RELATORIO.md",
 "pelve13_folha":"scratch/pelve-v13-2026-12-14/out/folha_v13_poses_leitura_v30.png",
 "pelve13_rel":"scratch/pelve-v13-2026-12-14/RELATORIO_V13.md",
 "unif10_frontal":"scratch/corpo-unificado-v10-2026-12-14/sheets/folha_frontal_8poses_v10.png",
 "unif10_titjob":"scratch/corpo-unificado-v10-2026-12-14/sheets/folha_titjob_v10.png",
 "unif10_rel":"scratch/corpo-unificado-v10-2026-12-14/RELATORIO.md",
 "flu25_folha":"scratch/fluido-v25-2026-12-14/sheets/folha_fluido_v25_v22_v24_v24a_v25_v25a_v30.png",
 "flu25_rel":"scratch/fluido-v25-2026-12-14/RELATORIO_V25.md",
 "peca12_folha":"scratch/peca-pelve-v12-2026-12-14/out_v12/folha_v12_amazon_parte1.png",
 "peca12_rel":"scratch/peca-pelve-v12-2026-12-14/RELATORIO.md",
 "saia5_folha":"scratch/saia-v5-2026-12-14/folhas/folha_semroupa_ride_boner_amazon_base_v3b_v5.png",
 "saia5_rel":"scratch/saia-v5-2026-12-14/RELATORIO_SAIA_V5.md",
 "cab16_folha":"scratch/cabelo-depois16-2026-12-14/sheets/folha_8poses_15e_16abcde.png",
 "cab16_rel":"scratch/cabelo-depois16-2026-12-14/RELATORIO_CABELO_DEPOIS16.md",
 "protoV_folha":"scratch/titjob-protoV-2026-12-14/folha_textura_spot.png",
 "protoV_rel":"scratch/titjob-protoV-2026-12-14/RELATORIO_V.md",
 "perna_diag_rel":"scratch/perna-titjob-diagnostico-2026-12-14/RELATORIO.md",
 "infra1h_rel":"scratch/infra-checkpoint-kit-v3-adocao-2026-12-14/RELATORIO.md",
 "infra1i_rel":"scratch/infra-checkpoint-inventario-v3-2026-12-14/RELATORIO.md",
 "infra3b_rel":"scratch/infra-folha-veredito-id-3b-2026-12-14/RELATORIO.md",
})
assert sha(W/SRC["pacote_v14_indice_snapshot"])=="689d831c0a84819984d6cfe3a3da45bc46218cb3ba7b8dbf90caf003b720f67c"
assert sha(W/SRC["quest_v15_indice_snapshot"])=="54da7b8ee4f9a4bd5c4529bfc4e6c993a50219a1464cc92fe8a181f429111fbd"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
def bands(key,n,label):
    h=Image.open(W/SRC[key]).height; step=(h+n-1)//n
    return [(key,i*step,min(h,(i+1)*step),f"{label} — faixa {i+1}/{n} (recorte 1:1, y {i*step}–{min(h,(i+1)*step)})") for i in range(n)]
ns2={"bands":bands,"gen13":ns["gen13"]}
exec(gen14[gen14.index("sheets_seg="):gen14.index("\ndef build")],ns2)
# ns2 exec ran sheets_seg extraction needing gen13 variable: redo properly below if failed
SHEETS=ns2["SHEETS"]
SHEETS+=[

 ("folha_decisao_08_panties_v10_painel_Q24.png","PANTIES/PELE v10 — offset de painel reduz mancha rear sem estreitar cunha; below/duas massas não fecham (Q24)",
  ["Mancha rear 1341→951 px (v10j), cunha preservada 16488→16459; furos below persistem, ruga/bainha ciano. NÃO fecha normativo; tradeoff segue Q24+D2(Q5), nenhuma dose presumida.",
   "V30 ass sem equivalente direto declarado na frente. Hide dress_001*+panties_001* 11 nós, body_010* presente; DIAG rotulado."],
  bands("pant10_folha",3,"panties v10 ass/titjob/base V30")),
 ("folha_decisao_09_boca_v16_ancora_fenda_Q22.png","BOCA/BLOW v16 — âncora na fenda: hug 0,125→0,465; boca vermelha ainda fora da haste (Q22)",
  ["Âncora era o problema do hug, não pull; anel abraça a haste mas boca vermelha continua acima/à direita, donut na retirada, colo afunda (mismatch −60..−78). Variante/próximo passo seguem Q22.",
   "V30 wide SEM equivalente direto (close cabeça+torso). Hide dress_001* oculto, panties_001* ausente declarado, body_010* visível (D2); DIAG ring-off rotulado."],
  bands("boca16_folha",3,"boca v16 fases V30")),
 ("folha_decisao_10_maos_v15_dedo_Q32.png","DECISÃO v15 — MÃOS v15 espessamento distal dedo05/08/12 (Q32 nova; manga Q21a, decurl Q30)",
  ["Dedos levemente mais cheios sem virar salsicha; metric 8/8 ≤1,7 inalterado; punho/palma fora do portão (ratio até 5,50) pede retopologia — split/difusão/otimização rejeitados com número. Dose de dedo não estava em Q21/Q30: Q32.",
   "V30 f080 parcial (manga/unha); sem equivalente direto nas demais poses sem roupa. Hide 11; DIAG rotulado. Não empilhar decurl sobre dict de braços."],
  bands("maos15_principal",1,"mãos v15 principal v14×v15")+bands("maos15_dose",1,"mãos v15 dose dedos")),
 ("folha_decisao_11_pelve_v13_dose_passou_Q25.png","PELVE v13 — halo/below melhoraram, leitura piorou: dose passou do ponto (Q25)",
  ["Feather completo+dessaturação: contraste de borda cai em tudo, mas roseta vira mancha difusa, slit apaga, ass rosa −35/−48%. Próximo passo registrado: dose intermediária v14 (não feita). Escolha segue Q25, cap/D2 abertos.",
   "V30 base sem equivalente direto; ass f_077/ride f_020 aprox. sem mesmo enquadramento. Hide só dress_001 (48 logs), body_010* visível; DIAG rotulado. Desenho externo existe; canal interno futuro."],
  bands("pelve13_folha",2,"pelve v13 poses leitura V30")),
 ("folha_decisao_12_unificado_v10_Q29.png","CORPO UNIFICADO v10 — aréola deixou de ser disco; domo prateleira/sulco/decal persistem, NÃO fecha 0.1 (Q29)",
  ["Checkpoint comparável anterior ao fecho H16 13:08 (não reabre peito): aréola menor/pálida, domo mais presente; sulco covinha, decal ponto rosa, farpas, casaco domina (D2). Prioridade do resíduo segue Q29, agora atrás de perna/braços/mãos/rosto (Lucas 13:29).",
   "V30: base/cum/boner sem equivalente direto; titjob f_083/f_080 parcial forte. Hide 13–14, nunca body_010*; DIAG separado."],
  bands("unif10_frontal",3,"unificado v10 frontal 8 poses")+bands("unif10_titjob",1,"unificado v10 titjob")),
 ("folha_decisao_13_fluido_v25_volume_Q10.png","FLUIDO v25 — bojo/filete com volume e sombra de polo, cum ~7,00; banding sobe (Q10)",
  ["Volume entrou sem regredir boca (0,40) nem cum; preços: banding maior que v24, ponta 1,49/1,45 abaixo do alvo. Dose/chapado/volume seguem Q10, sem pergunta nova. Folha-fonte é DIAG rotulada da frente.",
   "Blow/cum SEM equivalente direto no V30 (frame só referência de massa/sombra/filete), declarado na folha."],
  bands("flu25_folha",3,"fluido v25 DIAG v22/v24/v25 V30")),
 ("folha_decisao_14_peca_v12_canal_Q9.png","PEÇA v12 — canal honesto com raio subtraído: haste nunca passa de 1/5 sem clip (Q9)",
  ["Neg≠canal: amazon k3 cruza 5/5 é clip/contato. Pareto mantido sem decidir; canal de verdade exige geometria interna+abertura guiada. Preço/dose seguem Q9. Ressalva: MANIFESTO.md da frente tem 5 linhas malformadas (16 OK conferidos).",
   "Normativo ass segue sem distinguir dose (DIAG+métrica declarados)."],
  bands("peca12_folha",2,"peça v12 amazon parte1")),
 ("folha_decisao_15_saia_v5_corretivo.png","SAIA v5 — corretivo posado fecha fenda/droop ride-boner; buraco central persiste (vestido ok, Lucas 13:29)",
  ["Corretivo é o avanço; pesos seguindo coxas dobram painel/ponta angular. Lucas 13:29: vestido ok — sem pergunta nova nem dose presumida; resíduo fica atrás das prioridades perna/braços/mãos/rosto.",
   "Sem roupa na folha-fonte; DIAG separado na frente."],
  bands("saia5_folha",2,"saia v5 sem roupa ride/boner/amazon/base")),
 ("folha_decisao_16_cabelo16_costuras_Q11.png","CABELO depois16 — costuras/véu/onda melhoraram; cap ainda capacete (Q11 herdeiras 16a–e)",
  ["Material/UV únicos, véu estreito/escuro, onda S, hair.back lilás curto; persistem capacete, mechas fiozinhas, oval do lining. Doses 16a–e = herdeiras das 15a–e na Q11, sem duplicar.",
   "V30 sem equivalente direto nas poses corpo inteiro; rosto difere de f_001/f_045. Folhas DIAG hide dress+panties, body_010* mantido — não é validação do corpo."],
  bands("cab16_folha",4,"cabelo16 8 poses 15e×16a-e")),
 ("folha_decisao_17_protoV_textura_spot_Q27_Q28.png","TITJOB protoV textura spot — blob removido t06/t10/t14 (evidência Q27/Q28, anterior ao fecho H16/tL rejeitado)",
  ["Aréola/bico legíveis sem luz plana; t14 satura alvo. Coleta anterior ao fecho H16 13:08 e ao tL rejeitado 13:29 (pré-tL): não reabre peito nem cap; fica como evidência histórica de Q27/Q28.",
   "V30 f080 na frente; perfil/close sem equivalente direto quando declarado."],
  bands("protoV_folha",1,"protoV textura spot")),
]
def build(outdir,sheets):
    outdir.mkdir(parents=True,exist_ok=True); (outdir/"sheets").mkdir(exist_ok=True)
    meta=[]; total=ok=0
    for fname,title,subs,crops in sheets:
        imgs=[]
        for key,y0,y1,label in crops:
            im=Image.open(W/SRC[key]).convert("RGB"); crop=im.crop((0,y0,im.width,y1)); imgs.append((key,y0,y1,label,crop))
        Wd=max(c.width for *_,c in imgs)+40; head=150+34*len(subs); labh=44
        H=head+sum(c.height+labh+14 for *_,c in imgs)+20
        canvas=Image.new("RGB",(Wd,H),(24,24,28)); d=ImageDraw.Draw(canvas)
        tsz=30
        while tsz>12 and d.textlength(title,font=font(tsz,True))>Wd-40: tsz-=1
        d.text((20,14),title,font=font(tsz,True),fill=(255,255,255))
        sz=24
        while sz>10 and d.textlength(CLAUSE,font=font(sz))>Wd-40: sz-=1
        d.text((20,58),CLAUSE,font=font(sz),fill=(255,220,130))
        y=96
        for s in subs:
            ssz=23
            while ssz>10 and d.textlength(s,font=font(ssz))>Wd-40: ssz-=1
            d.text((20,y),s,font=font(ssz),fill=(210,210,215)); y+=34
        y=head; placements=[]
        for key,y0,y1,label,crop in imgs:
            lab=label+f"  ·  fonte {SRC[key]}  ·  sha256 {before[key]['sha256']}"
            lsz=20
            while lsz>9 and d.textlength(lab,font=font(lsz))>Wd-40: lsz-=1
            d.text((20,y+6),lab,font=font(lsz),fill=(160,220,255)); y+=labh
            x=(Wd-crop.width)//2; canvas.paste(crop,(x,y)); placements.append((key,y0,y1,x,y,crop)); y+=crop.height+14
        path=outdir/"sheets"/fname; canvas.save(path,compress_level=1)
        saved=Image.open(path).convert("RGB"); ver=[]
        for key,y0,y1,x,yy,crop in placements:
            same=saved.crop((x,yy,x+crop.width,yy+crop.height)).tobytes()==crop.tobytes(); total+=1; ok+=same
            ver.append({"fonte":SRC[key],"fonte_sha256":before[key]["sha256"],"crop_xyxy":[0,y0,crop.width,y1],"dest_xy":[x,yy],"tamanho":[crop.width,crop.height],"pixel_identico":bool(same)})
        meta.append({"arquivo":"sheets/"+fname,"titulo":title,"tamanho":[Wd,H],"sha256":sha(path),"recortes":ver})
        print(fname,Wd,H,sha(path))
    return meta,total,ok
pac=S/"pacote-decisao-v15-2026-12-14"; que=S/"decisoes-lucas-v16-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_08","folha_decisao_09","folha_decisao_10"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"
L1329=("Registro Lucas 2026-12-14 13:29: **cap/bico tL REJEITADO — volta ao pré-tL**; **vestido ok**; "
 "**prioridade agora perna/braços/mãos/rosto**. Q4/Q16/Q17 não se respondem mais como dose tL (herança/contato do tL caem com a rejeição; método cap registrado não reabre sem decisão nova). Peito H16 segue fechado/perfeito (13:08), Q19 resolvida.")
L1345=("Registro Lucas 2026-12-14 13:45: **círculo preto na barriga (titjob) visto por ele** — o “círculo eliminado” da barriga v8 (folha 06, Q20) NÃO fecha esse defeito no print que ele julgou; frente `circulo-preto-barriga-titjob` em curso sem trio verificável na hora do build, sem presumir causa/dose. Q20 ganha esta ressalva; dose zD×zE segue aberta e não presumida.")
RESSALVA=("Ressalvas manifestos (registradas, não escondidas nem reformatadas): v12 MANIFESTO_V12 esperava make_pacote_v12.py "
 "`b7aa67debf60c5ed9cdf0a19aa63dcde46cda1ece255d642c6cf91330f63c897`, disco `c910ce975b56fb1a351cda1dca5f6cd6bba8548c2145a35125fe7a00f382c862` (modificado após o manifesto); "
 "peça v12 MANIFESTO.md com 5 linhas malformadas (16 entradas OK conferidas por sha256sum -c). Cadeias regeneradas em scratch novo a partir das fontes, manifesto conferindo integralmente.")
PARCIAIS=("circulo-preto-barriga-titjob (sem RELATORIO/manifesto), infra-render-slot-exclusivo 2c (sem RELATORIO/manifesto/DONE), "
 "titjob-squeeze-v26, barriga-umbigo-v9, titjob-bracos-v6 (só RELATORIO_v5_ref), corpo-unificado-v11, panties-pele-v11, fluido-v26 (só RELATORIO_V25_COPIA), "
 "saia-v6, cabelo-depois17, rosto-prioridade, perna-titjob-prioridade, perna-titjob-aplicacao, nadegas-costura-v13, titjob-protoW, tM (sem trio localizável)")
COLETA=("panties/pele v10 (folha 08, manifesto 472/472), boca/blow v16 (09, 166/166), mãos v15 (10, 364/364), pelve v13 (11, 101/101), "
 "corpo unificado v10 (12, 66/66), fluido v25 (13, 141/141), peça v12 (14, 16 OK + ressalva), saia v5 (15, 201/201), cabelo depois16 (16, manifesto_hashes.json 213/213), "
 "titjob protoV (17, 216/216), perna titjob diagnóstico offline (sem folha nova, manifesto 11/11), infra 1h kit v3 (18/18), infra 1i inventário v3 (15/15), infra 3b folha-veredito-id (18/18); "
 "infra 2c slot exclusivo parcial sem trio, registrado sem presumir veredito")
master_old=(W/SRC["pacote_v14_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v15 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14+v15 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v15-2026-12-14/` nascido pelo kit checkpoint v3 (`gerar_frente/3`, biblioteca única via PYTHONPATH, `--validar --estrito` ok nos dois diretórios; `front.json`=spec, brief=`BRIEF.json`) — regenera folhas 01–07 do pacote v14 a partir das fontes (recortes 1:1 refeitos) e incorpora a coleta completa entregue até o build com RELATORIO+folha+manifesto verificáveis por trio/hash: {COLETA}. {L1329} {L1345} {RESSALVA} Originais relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`; prefixo não é hash). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido. {HIDE} **Uma pergunta nova (Q32 dose de dedo mãos v15)** — dedo05/08/12 não estava nas opções Q21/Q30; todo o resto mapeia sem duplicar: panties v10→Q24, boca v16→Q22, pelve v13→Q25, unificado v10→Q29, fluido v25→Q10, peça v12→Q9, cabelo16→Q11, protoV→Q27/Q28 (histórica, não reabre H16/tL), saia v5 sem pergunta (vestido ok 13:29), perna diagnóstico→prioridade 13:29/Q29, infra sem pergunta de corpo. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado nas fontes anteriores. Parciais/restart sem trio verificável na hora do build NÃO incorporados como entrega, sem presumir veredito/drain: {PARCIAIS}.

## Folhas v15 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v15 sobre o mestre v14 (sem apagar o registro anterior)
- **Lucas 13:29: tL rejeitado/pré-tL, vestido ok, prioridade perna/braços/mãos/rosto** — supersede qualquer leitura de dose tL (Q4/Q16/Q17) e reordena Q29; H16/Q19 segue fechado (13:08).
- **Lucas 13:45: círculo preto na barriga** — ressalva viva sobre a folha 06/Q20; frente própria em curso sem trio, causa/dose não presumidas.
- Panties v9→v10 (08, Q24), boca v15→v16 (09, Q22), mãos v14→v15 (10, **Q32 nova**), pelve v12→v13 (11, Q25), unificado v9→v10 (12, Q29), fluido v24→v25 (13, Q10), peça v11→v12 (14, Q9), saia v5 (15, vestido ok), cabelo15→16 (16, Q11), protoV (17, Q27/Q28 histórica).
- Perna titjob diagnóstico offline incorporado como registro (prioridade 13:29); infra 1h/1i/3b completas registradas, 2c parcial declarada; checkpoint kit v3 adotado no nascimento desta frente/questionário.
- Cadeia regenerada: folhas 01–07 refeitas das mesmas fontes do v14 (recortes reverificados), mestre v14 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`.

## Índice mestre — entradas v15

### [pacote-decisao-v15-2026-12-14] Lucas 13:29/13:45 — tL rejeitado, vestido ok, prioridade, círculo preto (registro, sem reabrir o julgado)
- {L1329}
- {L1345}
- Efeito nas perguntas: Q19 resolvida (H16); Q4/Q16/Q17 dose tL sem objeto pela rejeição (não apagar o registro tL do mestre v11 — ele fica como histórico rejeitado); Q20 com ressalva do círculo; Q29 prioridade reordenada por Lucas (perna/braços/mãos/rosto primeiro); Q32 nova só pela dose de dedo.

### [pacote-decisao-v15-2026-12-14] PANTIES/PELE v10 — evidência nova para Q24 (sem pergunta nova)
- Veredito preservado: **NÃO FECHA no normativo — ganho parcial real no rear sem estreitar a cunha** (mancha lateral rear v9a 1341→v10i 995→v10j 951 px, cunha central 16488→16459 px, sem triângulo cinza novo; bainha forte sozinha não muda a mancha: furos são do painel). Persistem furos triangulares no below (métrica lateral 2968→3727/4123), ruga/bainha ciano levantada, duas massas não leem no normativo. Tradeoff segue **Q24** + D2 (Q5). Hide 11 nós, `body_010*` presente; DIAG rotulado. Relatório `scratch/panties-pele-v10-2026-12-14/RELATORIO.md` sha256 `{before['pant10_rel']['sha256']}`; manifesto da frente 472/472 OK conferido no build.

### [pacote-decisao-v15-2026-12-14] BOCA/BLOW v16 — evidência nova para Q22 (sem pergunta nova)
- Veredito preservado: **hug e âncora fecharam numericamente; boca visual sobre a haste ainda não** — centroide labial é cavidade (85,1 mm atrás dos ossos); âncora na fenda geométrica leva hug 0,125→0,465 (B), radial p50 25,3→12,5 mm, sem pull forte; boca vermelha continua acima/à direita do anel/haste com dentes entre, donut rosa solto na retirada, colo afunda (mismatch −60..−78, chest 68,5 N). Próxima alavanca registrada: autorar lábios/selo na malha (Blender-first autorizado) ou âncora pela superfície vermelha em render; desacoplar colo do y da raiz. Variante/próximo passo seguem **Q22**; dose de peça/D2 não decididas. V30 wide sem equivalente direto. Hide `dress_001*` oculto, `panties_001*` ausente declarado, `body_010*` visível; DIAG ring-off rotulado. Relatório `scratch/boca-blow-v16-2026-12-14/RELATORIO.md` sha256 `{before['boca16_rel']['sha256']}`; manifesto 166/166 OK.

### [pacote-decisao-v15-2026-12-14] DECISÃO v15 — MÃOS v15 dose de dedo (Q32 nova; Q21a/Q30 preservadas)
- Veredito preservado: **dedos distais levemente mais cheios (dedo08; dedo12 mais legível no zoom, sem salsicha), unhas assentadas; palma/fold praticamente idênticos à v14**. Espessamento radial dedo05/08/12 (+3,2/+5,1/+7,7% área proxy), metric `max_local` 8/8 ≤1,7 inalterado, d50 no dict antigo 1,474. Diagnóstico que fica: **o portão não enxerga a palma** (punho/palma ratio 2,69–5,50, sem loop de punho, aresta 21,85 mm) — split/difusão/otimização de pesos rejeitados com número; punho pede retopologia local ≥3 loops + pesos autorados. Manga B/C segue **Q21a**, decurl **Q30** (nunca sobre dict de braços); dose de dedo é decisão nova → **Q32**. V30 f080 parcial. Relatório `scratch/maos-v15-2026-12-14/RELATORIO.md` sha256 `{before['maos15_rel']['sha256']}`; manifesto 364/364 OK.

### [pacote-decisao-v15-2026-12-14] PELVE v13 — evidência nova para Q25 (sem pergunta nova)
- Veredito preservado: **halo/below melhoraram, leitura piorou — dose passou do ponto, não é vitória limpa** (contraste de borda cai em todas as poses, below menos retangular; roseta vira mancha difusa, slit apaga no base/ride, ass rosa −35/−48%; `max_local` cum 2,72→3,76 piorou). Próximo passo registrado pela frente (não feito): dose intermediária v14 julgada v12×v13×v14 lado a lado, render depois das prioridades. Escolha segue **Q25**; cap/D2 abertos. Ela TEM desenho externo modelado; canal interno ausente/futuro. V30 base sem equivalente direto, ass/ride aprox. Hide só `dress_001*` nos 48 logs, `body_010*` visível; DIAG rotulado. Relatório `scratch/pelve-v13-2026-12-14/RELATORIO_V13.md` sha256 `{before['pelve13_rel']['sha256']}`; manifesto 101/101 OK.

### [pacote-decisao-v15-2026-12-14] CORPO UNIFICADO v10 — evidência nova para Q29 (sem pergunta nova; anterior ao fecho H16)
- Veredito preservado: **checkpoint comparável, não fecha 0.1** — aréola deixou de ser disco rosa saturado (28,0×16,9 mm posada, rosa-pálido), domo titjob mais largo/presente, vale lê separação; persistem domo prateleira fundida atrás de casaco/mãos, sulco covinha (abertura da prim principal quase não mudou o rearwide), decal ass ponto rosa pequeno, farpas nas inclinadas, casaco domina (D2). Coleta anterior ao fecho H16 13:08: não reabre peito. Prioridade segue **Q29** reordenada 13:29. V30 base/cum/boner sem equivalente direto, titjob parcial forte. Hide 13–14; DIAG separado. Relatório `scratch/corpo-unificado-v10-2026-12-14/RELATORIO.md` sha256 `{before['unif10_rel']['sha256']}`; manifesto 66/66 OK.

### [pacote-decisao-v15-2026-12-14] FLUIDO v25 — evidência nova para Q10 (sem pergunta nova)
- Veredito preservado: **volume entrou sem regredir boca/cum** — bojo com sombra de polo marcada e núcleo branco, filete cilíndrico suave, boca 0,40, cum barriga 7,00; preços: banding sobe vs v24 nas 3 ROIs, ponta 1,49/1,45 abaixo do alvo 1,5–2,0. Dose/chapado/volume seguem **Q10**. Blow/cum sem equivalente direto no V30, declarado. Folha-fonte DIAG rotulada. Relatório `scratch/fluido-v25-2026-12-14/RELATORIO_V25.md` sha256 `{before['flu25_rel']['sha256']}`; manifesto 141/141 OK.

### [pacote-decisao-v15-2026-12-14] PEÇA v12 — evidência nova para Q9 (sem pergunta nova)
- Veredito preservado: **canal local honesto com raio medido subtraído; haste não passa de 1/5 em canal sem clip em nenhuma variante** (neg 2/5 amazon k3 = cruza 5/5 clip/contato, não canal); Pareto amazon mantido com regressão exata e preço na folha, sem decidir; ride engajamento longe (tipA +31..+55); normativo ass sem distinguir dose. Canal de verdade exige geometria interna + abertura guiada por grossura. Preço/dose seguem **Q9**. Ressalva manifesto da frente: 5 linhas malformadas, 16 OK. Relatório `scratch/peca-pelve-v12-2026-12-14/RELATORIO.md` sha256 `{before['peca12_rel']['sha256']}`.

### [pacote-decisao-v15-2026-12-14] SAIA v5 — registro com vestido ok 13:29 (sem pergunta nova)
- Veredito preservado: corretivo posado `corr_hip_flex_ride` fecha fenda e levanta droop só onde o driver manda (ride/boner, base/amazon intactos); pesos seguindo coxas dobram painel/ponta angular; buraco de pele central persiste. Lucas 13:29 declarou **vestido ok** e prioridade em perna/braços/mãos/rosto — sem pergunta nova, nenhuma dose presumida, resíduo atrás das prioridades. Relatório `scratch/saia-v5-2026-12-14/RELATORIO_SAIA_V5.md` sha256 `{before['saia5_rel']['sha256']}`; manifesto 201/201 OK.

### [pacote-decisao-v15-2026-12-14] CABELO depois16 — evidência nova para Q11 (sem pergunta nova)
- Veredito preservado: **avanço real vs 15e** (costura da têmpora suavizou com material/UV únicos, véu não lê laje, laterais ondulam em S, `hair.back` lilás curto sem garfo branco, sem farpa nova; `max_local` pior 1,268, edges >1,5 = 0); **não fechou** (cap capacete, mechas fiozinhas vs massa V30, oval do lining, fio fino atrás, 16a lava p/ branco). Doses 16a–e herdeiras na **Q11**. V30 sem equivalente direto corpo inteiro. Folhas DIAG com `body_010*` mantido, não validação do corpo. Relatório `scratch/cabelo-depois16-2026-12-14/RELATORIO_CABELO_DEPOIS16.md` sha256 `{before['cab16_rel']['sha256']}`; manifesto_hashes.json 213/213 OK.

### [pacote-decisao-v15-2026-12-14] TITJOB protoV — evidência histórica Q27/Q28 (não reabre H16/tL)
- Veredito preservado: blob removido, aréola/bico legíveis sem luz plana, grande/vale/gap/polegar preservados; textura t06 suave × t10 desenhada × t14 alvo saturado. Coleta anterior ao fecho H16 13:08 e ao tL rejeitado 13:29 (pré-tL): registrada sem reabrir peito/cap nem criar pergunta nova. Relatório `scratch/titjob-protoV-2026-12-14/RELATORIO_V.md` sha256 `{before['protoV_rel']['sha256']}`; manifesto 216/216 OK.

### [pacote-decisao-v15-2026-12-14] PERNA titjob diagnóstico — prioridade 13:29 (registro, sem folha nova)
- Diagnóstico offline completo (manifesto 11/11): pose extrema/larga (abdução 77,3°, flexão joelho 113,5°, tornozelos 0,920 m), virilha rasga na costura média L/R (stretch p95 2,24/p99 3,18/max 12,51). Julgamento visual pendente declarado pela frente (sem print novo, não marcado como olhado). V30 f080 sem equivalente direto de perna inteira. Entra na prioridade perna de 13:29; frentes perna-prioridade/aplicação seguem parciais sem trio. Relatório `scratch/perna-titjob-diagnostico-2026-12-14/RELATORIO.md` sha256 `{before['perna_diag_rel']['sha256']}`.

### [pacote-decisao-v15-2026-12-14] INFRA 1h/1i/3b completas, 2c parcial (sem pergunta de corpo)
- **1h kit v3** (`infra-checkpoint-kit-v3-adocao`, manifesto 18/18): adoção válida 21→26, validador v3 26/26, marcador `gerar_frente/3` em 3/5 nascimentos pós-1g (2 sem proveniência mensurável sem o texto v3 no coordenador); destino `tools/checkpoint_frentes/` pendente, receita de commit futuro registrada, nada integrado. Relatório sha256 `{before['infra1h_rel']['sha256']}`.
- **1i inventário v3** (manifesto 15/15): verificador inventário×disco e adoção v3 desde a 1h, destino segue pendente. Relatório sha256 `{before['infra1i_rel']['sha256']}`.
- **3b folha-veredito-id** (manifesto 18/18): calibração por largura + passe ID real preparado, sem render do corpo executado/travado; demo sintética não é print do jogo. Relatório sha256 `{before['infra3b_rel']['sha256']}`.
- **2c slot exclusivo**: parcial na hora do build (sem RELATORIO/manifesto/DONE) — registrada sem presumir veredito; fila ainda não é único caminho de render.
- Esta frente e o questionário v16 nasceram pelo kit v3 com biblioteca única e `--validar --estrito` ok.

## Índice mestre anterior preservado integralmente (pacote v14, sha256 `{before['pacote_v14_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v14 na íntegra (snapshot em `fontes/INDICE_pacote_v14.md`, hash conferido), sem apagar nem reabrir. Em conflito de leitura, as entradas v15 acima são a coleta mais nova; em particular: tL do mestre v11 está **rejeitado** (13:29), “círculo eliminado” da barriga v8 tem a ressalva do círculo preto (13:45), e as parciais listadas no v14 que entregaram trio completo ganham as entradas v15 acima sem apagar o registro anterior.

{master_old}
## Aprendizado / limites
- Julgamento do Lucas supersede dose medida: tL tinha números e foi rejeitado (pré-tL), vestido ok encerra a pergunta da saia sem dose, e o círculo preto que ele viu vale mais que o “eliminado” medido na folha v8 — registrar supersessão/ressalva sem apagar o anterior preserva a trilha.
- Pergunta nova só onde decisão nova surgiu: só a dose de dedo (Q32) não estava nas opções; panties/boca/pelve/unificado/fluido/peça/cabelo/protoV são evidência nova de decisões já perguntadas. Resposta parcial/fora de ordem/adiar vale; ordem não é preferência.
- Portão cego é defeito de medição: mãos v15 provou que `max_local` não enxergava a palma (ratio até 5,50 fora do número) e boca v16 que hug era âncora, não força — número dentro do portão não fecha leitura.
- Checkpoint kit v3 no nascimento (biblioteca única, `--estrito` ok) sem copiar/forkar a biblioteca; estado vivo (`checkpoint.json`/`DONE`/`eventos.jsonl`/`.lock`) fora do manifesto sha256 por mudar a cada retomada — declarado, não escondido.
- DIAG nunca vira validação; equivalência V30 parcial/sem equivalente declarada por frente; parcial sem trio verificável não é entrega (lista no cabeçalho), sem presumir drain.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE` nos dois diretórios; brief em `BRIEF.json`, julgamento em `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v15.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V15.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado acima). Próximo passo: Lucas responde `32_`/`20_`/`18_`/`31_` quando quiser (parcial/adiar vale), prioridades perna/braços/mãos/rosto seguem nas frentes próprias. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v15",meta,"Índice mestre até v15 em INDICE.md. Lucas 13:29 tL rejeitado/vestido ok/prioridade perna-braços-mãos-rosto; 13:45 círculo preto barriga; Q32 nova (dedo)."))
json.dump({"pacote":"pacote-decisao-v15-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"lucas_1329":L1329,"lucas_1345":L1345,"ressalvas_manifestos":RESSALVA,"coleta":COLETA,"parciais_nao_incorporados":PARCIAIS,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
SEM=[
 {"frente":"Lucas 13:29 tL rejeitado/pré-tL, vestido ok, prioridade perna/braços/mãos/rosto","mapeia_para":"Q4/Q16/Q17 dose tL sem objeto; Q29 reordenada; saia sem pergunta","motivo":"julgamento registrado, sem reabrir H16/Q19","folhas":[],"relatorio_sha256":None},
 {"frente":"Lucas 13:45 círculo preto barriga titjob","mapeia_para":"Q20 ressalva viva","motivo":"frente circulo-preto sem trio no build; causa/dose não presumidas","folhas":[],"relatorio_sha256":None},
 {"frente":"panties/pele v10 painel","mapeia_para":"Q24 (+D2 Q5)","motivo":"mesmo tradeoff já perguntado, evidência nova","folhas":["sheets/folha_decisao_08_panties_v10_painel_Q24.png"],"relatorio_sha256":before["pant10_rel"]["sha256"]},
 {"frente":"boca/blow v16 âncora fenda","mapeia_para":"Q22","motivo":"variante/próximo passo já perguntados","folhas":["sheets/folha_decisao_09_boca_v16_ancora_fenda_Q22.png"],"relatorio_sha256":before["boca16_rel"]["sha256"]},
 {"frente":"pelve v13 dose passou","mapeia_para":"Q25","motivo":"variante/próximo passo já perguntados; intermediária v14 registrada","folhas":[],"relatorio_sha256":before["pelve13_rel"]["sha256"]},
 {"frente":"corpo unificado v10","mapeia_para":"Q29","motivo":"prioridade já perguntada, reordenada 13:29; anterior ao fecho H16","folhas":[],"relatorio_sha256":before["unif10_rel"]["sha256"]},
 {"frente":"fluido v25 volume","mapeia_para":"Q10","motivo":"dose/chapado já perguntados","folhas":[],"relatorio_sha256":before["flu25_rel"]["sha256"]},
 {"frente":"peça v12 canal honesto","mapeia_para":"Q9","motivo":"preço/dose já perguntados; ressalva manifesto registrada","folhas":[],"relatorio_sha256":before["peca12_rel"]["sha256"]},
 {"frente":"cabelo depois16","mapeia_para":"Q11 herdeiras 16a-e","motivo":"mesma dose já perguntada","folhas":[],"relatorio_sha256":before["cab16_rel"]["sha256"]},
 {"frente":"protoV textura spot","mapeia_para":"Q27/Q28 histórica","motivo":"anterior ao fecho H16/tL rejeitado; não reabre","folhas":[],"relatorio_sha256":before["protoV_rel"]["sha256"]},
 {"frente":"perna diagnóstico + infra 1h/1i/3b (2c parcial)","mapeia_para":"prioridade 13:29 / sem pergunta de corpo","motivo":"registro verificável por trio/hash; 2c sem trio declarado","folhas":[],"relatorio_sha256":before["perna_diag_rel"]["sha256"]},
]
NOVA=[{"id":"Q32","pergunta":"Mãos v15: dose de espessamento distal dos dedos?","opcoes":["32A dedo05 (suave, +3,2% área proxy)","32B dedo08 (média, +5,1%)","32C dedo12 (forte, +7,7%, mais legível no zoom)","32D nenhuma (dedos v14)","32E adiar"],"motivo":"dose nova não estava nas opções Q21 (manga) nem Q30 (decurl); mãos é prioridade Lucas 13:29","folhas":["sheets/folha_decisao_10_maos_v15_dedo_Q32.png"],"relatorio_sha256":before["maos15_rel"]["sha256"]}]
qindice=f"""# Questionário decisão Lucas v16 (Q32 nova dedo mãos v15 + registros 13:29/13:45; Q1–Q31 preservadas) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v16-2026-12-14/` nascido pelo kit checkpoint v3 (biblioteca única, `--validar --estrito` ok; `front.json`=spec, brief=`BRIEF.json`): adendo a Q1–Q31, preservadas sem reabrir nem presumir resposta, **mais Q32** (única decisão realmente nova). {L1329} {L1345} {RESSALVA} Coleta completa até o build incorporada no pacote v15: {COLETA}. Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (folhas 08/09/10 do pacote v15; demais evidências nas folhas 11–17 do pacote). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida. Parciais sem trio verificável não incorporados, sem presumir veredito/drain: {PARCIAIS}.

**Como responder:** ex. `32B` (dedo08), `20_` (barriga, com a ressalva do círculo preto), `18_` (squeeze), `31_` (braços v5) — pode responder parcial, fora de ordem, ou “adiar”. Q19 não precisa de resposta (H16 fechado 13:08); Q4/Q16/Q17 dose tL sem objeto (tL rejeitado 13:29).

## Pergunta nova
- **Q32 — Mãos v15, dose de espessamento distal dos dedos?** A) dedo05 suave · B) dedo08 média · C) dedo12 forte (mais legível no zoom) · D) nenhuma (dedos v14) · E) adiar. Folha `sheets/folha_decisao_10_maos_v15_dedo_Q32.png`. Manga B/C segue Q21a e decurl Q30, sem duplicar; punho/palma pede retopologia (registro na folha/pacote), não é dose desta pergunta.

## Folhas v16
{sheet_lines(qmeta)}

## Sem pergunta nova (mapeamento, evidência no pacote v15)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+((" Folhas: "+", ".join(f"`{f}`" for f in s["folhas"])) if s["folhas"] else "")+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q32 (Q1–Q31 preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK (**tL rejeitado 13:29, pré-tL**) · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça (evidência v12) · Q10 fluido (v25) · Q11 cabelo (16a–e) · Q12 câmeras · Q13–Q15 rosto · Q16 bdose/Q17 npdose-thdose (**dose tL sem objeto, rejeitado**) · Q18 squeeze (v25) · Q19 H16 **RESOLVIDA — fechado/perfeito 13:08** · Q20 barriga (v8 + **ressalva círculo preto 13:45**) · Q21a manga B/C · Q22 boca (v16) · Q23 braços antecipada (substituída Q31) · Q24 panties (v10) · Q25 pelve (v13 dose passou) · Q26 costura v12 · Q27/Q28 titjob (protoV histórica) · Q29 prioridade unificado (v10; **reordenada 13:29: perna/braços/mãos/rosto**) · Q30 decurl d50 · Q31 braços v5/v5b · **Q32 dedo mãos v15 (nova)**. Índices anteriores: pacote v14 sha256 `{before['pacote_v14_indice_snapshot']['sha256']}`, questionário v15 sha256 `{before['quest_v15_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q31 nem o já julgado; tL rejeitado e círculo preto são registros que supersedem/ressalvam sem apagar o anterior. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Q32 é a única nova porque dedo05/08/12 não estava em Q21/Q30; todo o resto é evidência nova de decisão já perguntada.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE`; brief `BRIEF.json`, julgamento `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v16.py` (mesmo gerador do pacote v15). JSON: `questionario.json`. Manifesto: `MANIFESTO_V16.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado). Próximo passo: Lucas responde `32_`/`20_`/`18_`/`31_` quando quiser (parcial/adiar vale). 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v16 (Q32 dedo; registros 13:29/13:45)",qmeta,"Responder 32_/20_/18_/31_ (parcial/adiar vale)."))
json.dump({"pacote":"decisoes-lucas-v16-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"lucas_1329":L1329,"lucas_1345":L1345,"ressalvas_manifestos":RESSALVA,"adendo_de":"Q1–Q31 preservadas sem reabrir; Q19 RESOLVIDA; Q4/Q16/Q17 dose tL sem objeto (rejeitado); Q32 nova","como_responder":"32_/20_/18_/31_ etc. (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","perguntas_novas":NOVA,"sem_pergunta_nova":SEM,"parciais_nao_incorporados":PARCIAIS,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v16-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"lucas_1329":L1329,"lucas_1345":L1345,"ressalvas_manifestos":RESSALVA,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
src=pathlib.Path(__file__).resolve(); dst=(que/"make_decisoes_v16.py").resolve()
if src!=dst: shutil.copy(src,dst)
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
for out,name in [(pac,"MANIFESTO_V15.sha256"),(que,"MANIFESTO_V16.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
            lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos (estado vivo checkpoint fora, declarado)")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
