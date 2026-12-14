import hashlib, json, pathlib, html, shutil
from PIL import Image, ImageDraw, ImageFont
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
HIDE="Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; DIAG separado/rotulado quando houver, nunca é validação. Contagem por padrão com `*` conforme relatório de cada frente."
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
def font(sz,b=False): return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if b else ''}.ttf",sz)
SRC={
 "peca_ass1":"scratch/peca-pelve-v11-2026-12-14/out_v11/folha_decisao_ass_parte1.png",
 "peca_ass2":"scratch/peca-pelve-v11-2026-12-14/out_v11/folha_decisao_ass_parte2.png",
 "peca_diagc":"scratch/peca-pelve-v11-2026-12-14/out_v11/folha_decisao_diagc_v30.png",
 "peca_amz1":"scratch/peca-pelve-v11-2026-12-14/out_v11/folha_decisao_amazon_parte1.png",
 "peca_amz2":"scratch/peca-pelve-v11-2026-12-14/out_v11/folha_decisao_amazon_parte2.png",
 "peca_amz3":"scratch/peca-pelve-v11-2026-12-14/out_v11/folha_decisao_amazon_parte3.png",
 "peca_amz4":"scratch/peca-pelve-v11-2026-12-14/out_v11/folha_decisao_amazon_parte4.png",
 "peca_amz5":"scratch/peca-pelve-v11-2026-12-14/out_v11/folha_decisao_amazon_parte5.png",
 "peca_amzdiag":"scratch/peca-pelve-v11-2026-12-14/out_v11/folha_decisao_amazon_diagT.png",
 "peca_rel":"scratch/peca-pelve-v11-2026-12-14/REPORT.md",
 "u_v30":"scratch/titjob-protoU-2026-12-14/folha_v30_T_U.png",
 "u_bico":"scratch/titjob-protoU-2026-12-14/folha_bico_U.png",
 "u_perfil":"scratch/titjob-protoU-2026-12-14/folha_perfil_U.png",
 "u_diag":"scratch/titjob-protoU-2026-12-14/folha_DIAG_U.png",
 "u_rel":"scratch/titjob-protoU-2026-12-14/RELATORIO_U.md",
 "uni_front":"scratch/corpo-unificado-v8-2026-12-14/sheets/folha_frontal_8poses_v8.png",
 "uni_perfil":"scratch/corpo-unificado-v8-2026-12-14/sheets/folha_perfil_rosto_8poses_v8.png",
 "uni_tit":"scratch/corpo-unificado-v8-2026-12-14/sheets/folha_titjob_v8.png",
 "uni_pelve":"scratch/corpo-unificado-v8-2026-12-14/sheets/folha_pelve_rear_v8.png",
 "uni_diag":"scratch/corpo-unificado-v8-2026-12-14/sheets/folha_DIAG_separado_v8.png",
 "uni_rel":"scratch/corpo-unificado-v8-2026-12-14/RELATORIO.md",
 "flu":"scratch/fluido-v24-2026-12-14/sheets/folha_fluido_v24_v22_v23_v23a_v24_v24a_v30.png",
 "flu_rel":"scratch/fluido-v24-2026-12-14/RELATORIO_V24.md",
 "bar_dec":"scratch/barriga-umbigo-v7-2026-12-14/sheets/folha_decisao_v7.png",
 "bar_zoom":"scratch/barriga-umbigo-v7-2026-12-14/sheets/folha_zoom_umbigo_v7.png",
 "bar_rel":"scratch/barriga-umbigo-v7-2026-12-14/RELATORIO.md",
 "tl_v30":"rose-1.4.10/phase-2-2/scratch/titjob-corretivo-pb-tl-2026-12-14/sheets/folha_v30_f080_f083_lado_a_lado_tK80_tL.png",
 "tl_zoom":"rose-1.4.10/phase-2-2/scratch/titjob-corretivo-pb-tl-2026-12-14/sheets/folha_zoom_cap_dress_tK80_tL.png",
 "tl_norm":"rose-1.4.10/phase-2-2/scratch/titjob-corretivo-pb-tl-2026-12-14/sheets/folha_normativa_tK80_tL.png",
 "tl_rel":"rose-1.4.10/phase-2-2/scratch/titjob-corretivo-pb-tl-2026-12-14/RELATORIO_tL.md",
 "boca":"scratch/boca-blow-v15-2026-12-14/sheets/folha_blow_v15_v30.png",
 "boca_rel":"scratch/boca-blow-v15-2026-12-14/RELATORIO.md",
 "pacote_v10_indice":"scratch/pacote-decisao-v10-2026-12-14/INDICE.md",
 "quest_v11_indice":"scratch/decisoes-lucas-v11-2026-12-14/INDICE.md",
 "quest_v11_json":"scratch/decisoes-lucas-v11-2026-12-14/questionario.json",
}
assert sha(W/SRC["pacote_v10_indice"])=="7aaf192fa640b0a1e2352d4f775a37c91d0c532dd247c88d382d8ab8ad25acf1"
assert sha(W/SRC["quest_v11_indice"])=="b11f7c97d3c12f1fa681b4d71b599c87768ea047469c90b9deb02d3f440ce0f0"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
def bands(key,n,label):
    h=Image.open(W/SRC[key]).height; step=(h+n-1)//n
    return [(key,i*step,min(h,(i+1)*step),f"{label} — faixa {i+1}/{n} (recorte 1:1, y {i*step}–{min(h,(i+1)*step)})") for i in range(n)]
SHEETS=[
 ("folha_decisao_01a_peca_v11_ass_canal_Q9.png","PEÇA v11 ass — canal local legível, normativo ocluso; preço já é Q9, sem pergunta nova",
  ["avanço sobe coerência (distal 3–4/4), curl100 fecha endA pagando flips 3, haste nunca passa de 1/5 (sem canal) — nenhuma dose presumida.",
   "V30 ass f_001 sem enquadramento exato / ride f_018 família igual mais aberta (na folha diagc). Hide dress_001*:1 (só dress_001 existe), panties_001*:0; DIAG-T/DIAG-C body_010* rotulado, nunca validação."],
  bands("peca_ass1",2,"peca ass parte1")+bands("peca_ass2",2,"peca ass parte2")+bands("peca_diagc",2,"peca DIAG-C+V30")),
 ("folha_decisao_01b_peca_v11_amazon_ABCD_EFGH_Q9.png","PEÇA v11 amazon A–H — preço decomposto na folha; Pareto já é Q9, sem pergunta nova",
  ["even_mm seg mm 6,46→4,57 (−29%) sem custo peça/cabeça (preço migra p/ seg %); combos pagam cabeça — nenhum domina em tudo, nenhuma presumida.",
   "Amazon SEM equivalente direto V30 neste enquadramento. Hide dress_001*:1, panties_001*:0; DIAG separado na folha 01d."],
  bands("peca_amz1",2,"amazon parte1")+bands("peca_amz2",2,"amazon parte2")),
 ("folha_decisao_01c_peca_v11_amazon_IJKLMNOP_Q9.png","PEÇA v11 amazon I–P — gargalos provados (bend/head_w rejeitados com número); Q9",
  ["I bend_gain max_local 7,32 rejeitado; J/K/L/O/P fronteira cabeça×seg×axial×base — nenhuma presumida.",
   "Amazon SEM equivalente direto V30 neste enquadramento. Hide dress_001*:1, panties_001*:0."],
  bands("peca_amz3",2,"amazon parte3")+bands("peca_amz4",2,"amazon parte4")),
 ("folha_decisao_01d_peca_v11_amazon_QR_DIAGT_Q9.png","PEÇA v11 amazon Q/R + DIAG-T A×H — axial até [−4,0,+10,9] pagando cabeça/base; Q9",
  ["Q axial k3 −4,9, R max_local 2,30/axial −4,0 com base 6,9/cabeça 30,3 — fronteira para julgar, nenhuma presumida.",
   "DIAG-T rotulado (body_010* oculto só no diagnóstico), nunca validação. Amazon SEM equivalente direto V30."],
  bands("peca_amz5",1,"amazon parte5")+bands("peca_amzdiag",1,"amazon DIAG-T")),
 ("folha_decisao_02_titjob_U_udose_vdose_Q27_Q28.png","DECISÃO v11 — TITJOB U: teto de densidade removido, vale melhorou, bico ainda blob (Q27 udose · Q28 vdose)",
  ["udose 0,6/1,0/1,4 (bico denso) e vdose 0/0,6/1,0/1,4 (vale) são doses novas; bdose/npdose/thdose seguem Q16/Q17, não duplicadas. Nenhuma presumida.",
   "V30 f080 PARCIAL; perfil SEM equivalente direto. Hide dress_001*+panties_001* hidden 11, body_010* visível; DIAG hidden 21 rotulado, nunca validação."],
  bands("u_v30",1,"U V30 T-U")+bands("u_bico",1,"U bico")+bands("u_perfil",1,"U perfil")+bands("u_diag",1,"U DIAG")),
 ("folha_decisao_03a_unificado_v8_8poses_Q29.png","DECISÃO v11 — CORPO UNIFICADO v8: checkpoint comparável, NÃO fecha 0.1 (Q29 prioridade)",
  ["Vale separa domos titjob e decal dessaturado; sulco base ainda covinha, decal lê colado, peito titjob pequeno vs V30, farpas persistem — nenhuma prioridade presumida.",
   "V30: base/cum/boner sem equivalente direto; ride/amazon/ass aprox.; titjob f083/f080 parcial forte. Hide dress_001*+panties_001* 13–14 ocultos, nunca body_010*."],
  bands("uni_front",3,"unificado frontal 8 poses")+bands("uni_perfil",3,"unificado perfil/rosto 8 poses")),
 ("folha_decisao_03b_unificado_v8_titjob_pelve_DIAG_Q29.png","UNIFICADO v8 titjob/pelve/DIAG — OH/OJ, D2 e H16 seguem nas perguntas existentes (Q29 só prioridade)",
  ["OH provisório no principal, OJ ao lado (Q3/Q23 não reabertas); D2=Q5, H16=Q19 — não duplicados. Q29 pergunta só o próximo resíduo.",
   "DIAG body_010* oculto (23–24) separado/rotulado, nunca validação. Equivalência V30 declarada na folha 03a."],
  bands("uni_tit",2,"unificado titjob")+bands("uni_pelve",2,"unificado pelve rear")+bands("uni_diag",1,"unificado DIAG")),
 ("folha_decisao_04_fluido_v24_residuo_boca_Q10.png","FLUIDO v24 — resíduo boca fechado (0,52→0,41%), dose/chapado já é Q10, sem pergunta nova",
  ["v24 dose 0,30 × v24a dose 0,60 herdeiras de Q10; bojo chapado vs sombra de polo V30 e filete plano seguem abertos — nenhuma dose presumida.",
   "Blow e cum SEM equivalente direto no V30 (frame só referência). Hide dress_001*:1 oculto, panties_001*:0, body_010* visível; folha DIAG rotulada na fonte."],
  bands("flu",4,"fluido v24")),
 ("folha_decisao_05_barriga_v7_yD_yE_Q20.png","BARRIGA/UMBIGO v7 — vale/cintura e mancha yE melhoraram, círculo só enfraqueceu; dose já é Q20",
  ["yD (herdeira xD) × yE (herdeira xE, −32% px escuros) × nenhuma/reautorar — mesma decisão Q20 com evidência nova, nenhuma presumida. D2=Q5.",
   "V30 base SEM equivalente direto; titjob f083 parcial forte (umbigo não visível). Hide dress_001*+panties_001* 13–14, 0 body_010*; DIAG 23–24 (10 body_010*) rotulado."],
  bands("bar_dec",3,"barriga v7 decisão")+bands("bar_zoom",1,"barriga v7 zoom")),
 ("folha_decisao_06_tL_split_bolso_casca_Q16_Q17.png","tL — split pose/base fecha vazamento, bolso fecha furo, rede morta/rasgos não; dose segue Q16/Q17",
  ["tL88/tL80 herança 0,88/0,80 × tL80C contato +30%: furo do nub fechado nas 3, titjob exata; dose/cor não decididas, sem pergunta nova.",
   "V30 f080/f083 close parcial; perfil/base SEM equivalente direto. Hide dress_001*:1, panties_001*:0 ausente; body_010* só DIAG rotulado. Vestido = complemento clipping."],
  bands("tl_v30",2,"tL V30 lado a lado")+bands("tl_zoom",1,"tL zoom cap/dress")+bands("tl_norm",2,"tL normativa")),
 ("folha_decisao_07_boca_v15_camera_antecipacao_Q22.png","BOCA/BLOW v15 — câmera e antecipação fecharam, selo da malha e boca visual não; já é Q22",
  ["V15D: mismatch antecipação −71,2→−25,2, max_local 51,8→26,6, hug 0,089→0,125; boca visual separada da haste — variante/próximo passo seguem Q22, nenhuma presumida.",
   "Wide SEM equivalente direto V30 (close cabeça+torso). Hide dress_001*:1, panties_001*:0 ausente, body_010*:1 visível; DIAG ring-off rotulado, nunca validação."],
  bands("boca",3,"boca v15")),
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
        path=outdir/"sheets"/fname; canvas.save(path)
        saved=Image.open(path).convert("RGB"); ver=[]
        for key,y0,y1,x,yy,crop in placements:
            same=saved.crop((x,yy,x+crop.width,yy+crop.height)).tobytes()==crop.tobytes(); total+=1; ok+=same
            ver.append({"fonte":SRC[key],"fonte_sha256":before[key]["sha256"],"crop_xyxy":[0,y0,crop.width,y1],"dest_xy":[x,yy],"tamanho":[crop.width,crop.height],"pixel_identico":bool(same)})
        meta.append({"arquivo":"sheets/"+fname,"titulo":title,"tamanho":[Wd,H],"sha256":sha(path),"recortes":ver})
        print(fname,Wd,H,sha(path))
    return meta,total,ok

pac=S/"pacote-decisao-v11-2026-12-14"; que=S/"decisoes-lucas-v12-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_02","folha_decisao_03"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")

def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"

master_old=(W/SRC["pacote_v10_indice"]).read_text()
indice=f"""# Pacote decisão v11 + índice mestre v5+v6+L+v8+v9+v10+v11 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v11-2026-12-14/` — atualiza o pacote v10/questionário v11 com coletas posteriores: peça v11, titjob U, corpo unificado v8, fluido v24, barriga v7, tL, boca v15. Originais relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`; prefixo não é hash). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido. {HIDE} Pergunta nova só onde decisão nova surgiu (Q27 udose · Q28 vdose · Q29 prioridade unificado v8, no questionário v12); peça→Q9, titjob bd/np/th+tL→Q16/Q17, barriga→Q20, boca→Q22, fluido→Q10 mapeadas sem duplicar. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado quando citado nas fontes anteriores.

## Folhas v11 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v11 sobre o mestre v10 (sem apagar o registro anterior)
- Peça v10 → v11 (folhas 01a–01d): folha legível com preço na folha + perfil de canal local + preço amazon A–R decomposto; decisão segue **Q9**.
- Titjob T → U (folha 02): densidade do patch remove o teto, vale preenche, bico avança pouco; **Q27/Q28 novas** (udose/vdose), bdose/npdose/thdose seguem Q16/Q17.
- Corpo unificado v7 → v8 (folhas 03a/03b): checkpoint comparável (sulco cleft + decal material + vale titjob + farpas), não fecha 0.1; **Q29 nova** (prioridade do resíduo), OH/OJ/D2/H16 nas perguntas existentes.
- Fluido v23 → v24 (folha 04): resíduo boca desacoplado e fechado sem custo; dose/chapado seguem **Q10**.
- Barriga v6 → v7 (folha 05): arco vale/cintura + yE menor/claro, círculo titjob só enfraqueceu; dose yD/yE segue **Q20**.
- Cap/dress tK → tL (folha 06): split pose/base + bolso + casca unificada; dose herança/contato segue **Q16/Q17** (método cap já registrado em Q4, sem reabrir).
- Boca v14 → v15 (folha 07): drift sem y + selo malha + retirada/sucção + câmera refeita; variante/próximo passo seguem **Q22**.

## Índice mestre — entradas v11

### [pacote-decisao-v11-2026-12-14] PEÇA v11 — evidência nova para Q9 (sem pergunta nova)
- Veredito preservado: folha de decisão legível (normativo+DIAG mesmo k, preço na folha, DIAG-T com pele) e canal local virou perfil por variante — avanço sobe coerência (haste 1/5, distal 3–4/4), curl100 fecha endA pagando flips 3, **haste nunca passa de 1/5: sem canal envolvendo a haste**, sinal local em pele aberta. Preço amazon: even_mm seg mm −29% sem custo peça/cabeça (preço migra p/ seg %), combos F/H/O/Q/R reduzem seg/axial/base/`max_local` pagando cabeça 28,5–34,9 (base 6,9 no R); nenhum domina o A em tudo; cap raso não é gargalo, bend_gain/head_w rejeitados com número. Normativo ass ocluso não distingue dose (DIAG+métrica provam posição, declarado). Regressões ass/ride/amazon A–C exatas vs v10. Relatório `scratch/peca-pelve-v11-2026-12-14/REPORT.md` sha256 `{before['peca_rel']['sha256']}`. Responder **Q9** com esta fronteira Pareto mais rica; nenhuma dose presumida.

### [pacote-decisao-v11-2026-12-14] DECISÃO v11 — TITJOB U densidade/vale/bico (Q27/Q28 novas)
- Veredito preservado: **teto de densidade removido** (ud0vd0 lê igual ao T, controle limpo; 323 verts >1 mm vs 4 no T) e **vale melhorou** (prof 78→66/82→68 mm, gap peito×peça 1,1 mm, domo grande/projeção/polegar preservados exatos); **bico avançou pouco no olho** — mound/sombra leves, ainda blob rosa sem o bico desenhado do V30 (spot de textura + luz plana dominam; próxima alavanca é textura do spot e/ou perfil mais forte aceitando `max_local`). Peitos ainda menores que o vídeo, peça escura/estreita, casaco/mangas no normativo, coxas/pose larga dominam. `max_local` só comparável na mesma topologia densa (ud1vd1 global 7,510 vs baseline 7,416; coxa isolada exata). Relatório `scratch/titjob-protoU-2026-12-14/RELATORIO_U.md` sha256 `{before['u_rel']['sha256']}`.

### [pacote-decisao-v11-2026-12-14] DECISÃO v11 — CORPO UNIFICADO v8 checkpoint (Q29 nova)
- Veredito preservado: **checkpoint comparável entregue, não fecha 0.1** (recuperação pós-drain com re-render coerente do GLB atual, 49 prints). Avanços: vale central separa domos no torso titjob, aréola/bico rosa lê, decal menos saturado. Persistem: sulco base covinha/linha fina (não lê cleft fundo vs V30 f077), decal lê peça rosa colada (distância 29–37 mm, material esgotou — pede refit geométrico), peito titjob pequeno vs V30 f083, aréola disco rosa grande, mãos cruzadas sob a peça, casaco domina normativo (D2), farpas laterais nas inclinadas, perfil base DIAG peito pequeno/pontudo. `max_local` imagem mede mudança, não fidelidade (gate 0,30 só referência). Relatório `scratch/corpo-unificado-v8-2026-12-14/RELATORIO.md` sha256 `{before['uni_rel']['sha256']}`.

### [pacote-decisao-v11-2026-12-14] FLUIDO v24 — evidência nova para Q10 (sem pergunta nova)
- Veredito preservado: **resíduo boca fechado sem custo** — branco boca 0,52→0,41% (nível v22), conta 3,34% preservada, banding/linha iguais ou melhores que v23 nas 3 ROIs, conta oral `max_local` 1,17 (praticamente exata), cum barriga 7,16→7,11% com stage/poça intactos. Resíduos: cum ainda 7,11 vs 7,02 da v22 (cap/pool/patch intocados dominam), bojo chapado vs sombra de polo V30 e filete plano como na v23. Doses v24 0,30 × v24a 0,60 são as herdeiras da **Q10**; chapado aberto. Relatório `scratch/fluido-v24-2026-12-14/RELATORIO_V24.md` sha256 `{before['flu_rel']['sha256']}`.

### [pacote-decisao-v11-2026-12-14] BARRIGA/UMBIGO v7 — evidência nova para Q20 (sem pergunta nova)
- Veredito preservado: **vale/cintura e mancha yE melhoraram de verdade** (queda do vale −4 mm, pinça −3 mm, yE −32% px escuros mantendo dose forte, pontinho fechado, domo H14/H15 disp 0,0 mm); **círculo titjob só enfraqueceu** (oval pálido residual no zoom), cintura DIAG ainda hourglass côncava só menos, ganho corpo-inteiro no frontal/belly normativo mas **perfil normativo ~0,002** (refém do casaco sem D2). Dose yD×yE herdeiras xD/xE segue **Q20**; D2=Q5. Relatório `scratch/barriga-umbigo-v7-2026-12-14/RELATORIO.md` sha256 `{before['bar_rel']['sha256']}`.

### [pacote-decisao-v11-2026-12-14] tL cap/dress — evidência nova para Q16/Q17 (sem pergunta nova)
- Veredito preservado: **split pose/base fecha o vazamento da base** (mancha 64×53→~36×35,5 mm, titjob exata disp 0,0001 mm), **bolso fecha o furo do nub nas 3 doses** (folga mín +1,2 a +1,4 mm vs −17,5 do tK80), **casca: rede morta, rasgos não** (crack chest p50/p90 2,56/7,38→0,0/0,0; rasgos poligonais laterais/submamários restam, próximo passo weld maior/remesh local, não dose). Borda pétala leve e cor/tamanho vs V30 restam (mancha menor/mais escura, nub claro demais). Dose herança 0,88/0,80 × contato +30% segue aberta em **Q16/Q17**; renders obsoletos do parcial pós-drain descartados e refeitos. Relatório `rose-1.4.10/phase-2-2/scratch/titjob-corretivo-pb-tl-2026-12-14/RELATORIO_tL.md` sha256 `{before['tl_rel']['sha256']}` (1.4.10 só caminho/antigo rotulado).

### [pacote-decisao-v11-2026-12-14] BOCA/BLOW v15 — evidência nova para Q22 (sem pergunta nova)
- Veredito preservado: **câmera e antecipação fecharam** (close2/frontal2 leem a face sem branco; mismatch antecipação −71,2→−25,2, `max_local` 51,8/44,2→26,6/20,2, contato preservado s −37,7/centerline 4,7/servo 1,0); **selo da malha e boca visual não** — hug 0,089→0,125 (ganho pequeno), boca visual é fenda vermelha pequena acima/à direita da haste com blob branco entre, DIAG ring-off quase idêntico ao normativo (quem lê selo ainda não é o lábio), retirada acompanha em posição (head_canal −10,2) sem selar deslizando. Haste não é fina em medida (41,7 mm vs boca 31,5 mm, ratio 1,32) — lê fina/escura por cor vs V30, dose não presumida. Próxima alavanca registrada: recalibrar âncora pela fenda visual ou autorar lábios/selo na malha. Variante/próximo passo seguem **Q22**. Relatório `scratch/boca-blow-v15-2026-12-14/RELATORIO.md` sha256 `{before['boca_rel']['sha256']}`.

## Índice mestre anterior preservado integralmente (pacote v10, sha256 `{before['pacote_v10_indice']['sha256']}`)
> Abaixo, o INDICE.md do pacote v10 na íntegra, sem apagar nem reabrir (v5+v6+L+v8+v9+v10). Em conflito de leitura, a entrada v11 acima é a coleta mais nova da mesma frente; decisões já julgadas seguem julgadas.

{master_old}
## Aprendizado / limites
- Pergunta nova só onde decisão nova surgiu (Q27–Q29); peça (Q9), titjob bd/np/th+tL (Q16/Q17), barriga (Q20), boca (Q22) e fluido (Q10) entram como evidência nova sem duplicar. Resposta parcial/fora de ordem/adiar vale; ordem não é preferência.
- Número melhor não fecha leitura: hug sobe e a boca visual segue separada; vale/cintura melhoram e o perfil normativo segue 0,002; densidade remove o teto e o bico segue blob — discrepância ao lado do avanço em cada folha.
- DIAG nunca vira validação por estar na mesma folha-fonte; equivalência V30 parcial/sem equivalente declarada por frente; contagem hide por padrão com `*` no cabeçalho de cada folha.

## Checkpoint
Checkpoint commitável não commitado, aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v11.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V11.sha256` + `manifesto.json`. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v11",meta,"Índice mestre v5+v6+L+v8+v9+v10+v11 em INDICE.md."))
json.dump({"pacote":"pacote-decisao-v11-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)

QUEST=[
 {"id":"Q27","titulo":"Titjob U — qual udose (bico denso)?","folha":"sheets/folha_decisao_02_titjob_U_udose_vdose_Q27_Q28.png","relatorio":"scratch/titjob-protoU-2026-12-14/RELATORIO_U.md",
  "opcoes":{"A":"udose 0,6","B":"udose 1,0","C":"udose 1,4","D":"nenhuma — seguir p/ textura do spot (bico desenhado) antes de dosar","E":"adiar"},
  "notas":["Densidade removeu o teto (323 verts >1 mm vs 4 no T); mound/sombra leves, ainda blob rosa sem bico desenhado do V30 — spot de textura + luz plana dominam.","bdose/npdose/thdose seguem Q16/Q17, não duplicadas. V30 f080 PARCIAL; perfil SEM equivalente direto. Hide hidden 11; DIAG hidden 21 rotulado."]},
 {"id":"Q28","titulo":"Titjob U — qual vdose (vale/aperto)?","folha":"sheets/folha_decisao_02_titjob_U_udose_vdose_Q27_Q28.png","relatorio":"scratch/titjob-protoU-2026-12-14/RELATORIO_U.md",
  "opcoes":{"A":"vdose 0 (vale do T)","B":"vdose 0,6","C":"vdose 1,0","D":"vdose 1,4","E":"nenhuma / adiar"},
  "notas":["Vale prof 78→66/82→68 mm em vd1, paredes encostadas na peça, gap 1,1 mm em todas; vd0,6≈vd1 no med (teto anti-peça satura) e vd1,4 quase igual ao vd1 no olho.","Q27 e Q28 independentes, podem responder separadas. Peça escura/estreita vs rosa grande do vídeo segue outra frente."]},
 {"id":"Q29","titulo":"Corpo unificado v8 — qual resíduo atacar primeiro?","folha":"sheets/folha_decisao_03a_unificado_v8_8poses_Q29.png","relatorio":"scratch/corpo-unificado-v8-2026-12-14/RELATORIO.md",
  "opcoes":{"A":"sulco cleft da base (ainda covinha/linha fina vs V30 f077)","B":"decal pelve — refit geométrico (material esgotou, distância 29–37 mm)","C":"vale/volume peito titjob vs V30 f083 (ainda pequeno, aréola disco)","D":"farpas de cabelo nas inclinadas","E":"outro resíduo (descrever)","F":"nenhum / adiar"},
  "notas":["Checkpoint comparável, não fecha 0.1; OH/OJ (Q3/Q23), D2 (Q5) e H16 (Q19) seguem nas perguntas existentes, não duplicadas.","V30: base/cum/boner sem equivalente direto; ride/amazon/ass aprox.; titjob parcial forte. Hide 13–14 ocultos; DIAG 23–24 rotulado, nunca validação."]},
]
for q in QUEST:
    q["folha_sha256"]=next(x["sha256"] for x in qmeta if x["arquivo"]==q["folha"])
    q["relatorio_sha256"]=next(v["sha256"] for v in before.values() if v["path"]==q["relatorio"])
SEM=[
 {"frente":"peça v11","mapeia_para":"Q9 preço (avanço/curl × lat/ax × ponto Pareto amazon A–R)","motivo":"mesma decisão com fronteira mais rica (even_mm, combos F/H/O/Q/R, perfil de canal); nenhuma dose nova fora da Q9","folhas":[x["arquivo"] for x in meta if x["arquivo"].startswith("sheets/folha_decisao_01")],"relatorio_sha256":before["peca_rel"]["sha256"]},
 {"frente":"titjob U bdose/npdose/thdose + tL herança/contato","mapeia_para":"Q16 bdose + Q17a npdose/Q17b thdose (tL dose 0,88/0,80×contato registrada junto; método cap já em Q4)","motivo":"doses já perguntadas; U/tL são evidência nova (densidade/vale, split/bolso/casca)","folhas":["sheets/folha_decisao_02_titjob_U_udose_vdose_Q27_Q28.png","sheets/folha_decisao_06_tL_split_bolso_casca_Q16_Q17.png"],"relatorio_sha256":before["tl_rel"]["sha256"]},
 {"frente":"fluido v24","mapeia_para":"Q10 dose/chapado (v24 0,30 × v24a 0,60)","motivo":"mesma decisão; resíduo boca fechado é evidência nova","folhas":["sheets/folha_decisao_04_fluido_v24_residuo_boca_Q10.png"],"relatorio_sha256":before["flu_rel"]["sha256"]},
 {"frente":"barriga v7","mapeia_para":"Q20 dose (yD herdeira xD × yE herdeira xE × nenhuma/reautorar)","motivo":"mesma decisão com herdeiras novas; D2 segue Q5","folhas":["sheets/folha_decisao_05_barriga_v7_yD_yE_Q20.png"],"relatorio_sha256":before["bar_rel"]["sha256"]},
 {"frente":"boca v15","mapeia_para":"Q22 variante/próximo passo (V15D; âncora pela fenda visual × autorar lábios/selo)","motivo":"variante e próximo passo já perguntados; câmera/antecipação fechadas são evidência nova","folhas":["sheets/folha_decisao_07_boca_v15_camera_antecipacao_Q22.png"],"relatorio_sha256":before["boca_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v12 (adendo Q27–Q29) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v12-2026-12-14/`: adendo a Q1–Q26 (v8 Q1–Q15, v9 Q16–Q18, v10 Q19–Q22, v11 Q23–Q26), preservadas sem reabrir nem presumir resposta. Perguntas novas só onde decisão nova surgiu: Q27 udose · Q28 vdose (titjob U) · Q29 prioridade do resíduo do corpo unificado v8. **Sem pergunta nova (evidência nova no pacote v11):** peça v11 → Q9 · titjob bd/np/th + tL → Q16/Q17 · fluido v24 → Q10 · barriga v7 → Q20 · boca v15 → Q22. Peito grande/forte decidido e H16=Q19 não duplicados. Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (mesmas folhas do pacote v11 para Q27–Q29; evidências Q9/Q10/Q16/Q17/Q20/Q22 no pacote v11). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida.

**Como responder:** `27_ 28_ 29_` — pode responder parcial, fora de ordem, ou “adiar” em qualquer uma. (Q1–Q26 seguem nos formatos anteriores; Q9/Q10/Q16/Q17/Q20/Q22 ganham a evidência v11 do pacote v11.)

## Folhas v12
{sheet_lines(qmeta)}

"""
for q in QUEST:
    qindice+=f"## {q['id']}. {q['titulo']}\nFolha v11: `scratch/pacote-decisao-v11-2026-12-14/{q['folha']}` · sha256 `{q['folha_sha256']}`\nRelatório: `{q['relatorio']}` · sha256 `{q['relatorio_sha256']}`"
    for k,v in q["opcoes"].items(): qindice+=f"- **[{k}]** {v}"
    for n in q["notas"]: qindice+=f"- nota: {n}"
    qindice+="- nota: Nenhuma opção recomendada/presumida/integrada; ordem das letras não é preferência.\n"
qindice+=f"""
## Sem pergunta nova (mapeamento, evidência no pacote v11)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}. Folhas: "+ ", ".join(f"`{f}`" for f in s["folhas"])+f" · relatório sha256 `{s['relatorio_sha256']}`" for s in SEM)+f"""

## Mapa Q1–Q26 (preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça (evidência v11 nova) · Q10 fluido (evidência v24 nova) · Q11 cabelo 14e/14f · Q12 câmeras · Q13–Q15 rosto · Q16 bdose (evidência U/tL nova) · Q17 npdose/thdose (evidência U/tL nova) · Q18 squeeze · Q19 H16 · Q20 barriga (evidência v7 nova) · Q21 mãos v13 · Q22 boca (evidência v15 nova) · Q23 braços v4 · Q24 panties v8 · Q25 pelve v12 · Q26 costura v12. Índices anteriores: pacote v10 sha256 `{before['pacote_v10_indice']['sha256']}`, questionário v11 sha256 `{before['quest_v11_indice']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q26 nem o já julgado; linguagem de escolha da frente entra rotulada como registro, não decisão. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.

## Checkpoint
Checkpoint commitável não commitado, aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v12.py` (mesmo gerador do pacote v11). JSON: `questionario.json`. Manifesto: `MANIFESTO_V12.sha256` + `manifesto.json`. 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v12 (Q27–Q29)",qmeta,"Responder 27_ 28_ 29_ (parcial/adiar vale)."))
json.dump({"pacote":"decisoes-lucas-v12-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"adendo_de":"Q1–Q26 preservadas sem reabrir (v8 Q1–Q15, v9 Q16–Q18, v10 Q19–Q22, v11 Q23–Q26); peito grande/forte decidido, H16=Q19","como_responder":"27_ 28_ 29_ (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","sem_pergunta_nova":SEM,"perguntas":QUEST,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v12-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
shutil.copy(pathlib.Path(__file__),que/"make_decisoes_v12.py")
for out,name in [(pac,"MANIFESTO_V11.sha256"),(que,"MANIFESTO_V12.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name: lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
