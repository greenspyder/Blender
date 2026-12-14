import hashlib, json, pathlib, html, shutil
from PIL import Image, ImageDraw, ImageFont
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
HIDE="Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; DIAG separado/rotulado quando houver, nunca é validação. Contagem por padrão com `*` conforme relatório de cada frente."
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
def font(sz,b=False): return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if b else ''}.ttf",sz)
# SRC+SHEETS 01-18 herdados do gerador v16 (definições reutilizadas, recortes refeitos 1:1; prefixo sem escrita)
gen16=(S/"pacote-decisao-v16-2026-12-14/make_pacote_v16.py").read_text()
ns={}
exec(gen16[:gen16.index("\ndef build")],ns)
SRC=ns["SRC"]; SHEETS=ns["SHEETS"]; bands=ns["bands"]
SRC.update({
 "pacote_v16_indice_snapshot":"scratch/pacote-decisao-v17-2026-12-14/fontes/INDICE_pacote_v16.md",
 "quest_v17_indice_snapshot":"scratch/pacote-decisao-v17-2026-12-14/fontes/INDICE_questionario_v17.md",
 "circulo_fix":"scratch/circulo-preto-barriga-titjob-2026-12-14/sheets/folha_fix.png",
 "circulo_v30":"scratch/circulo-preto-barriga-titjob-2026-12-14/sheets/folha_v30_lado_a_lado.png",
 "circulo_rel":"scratch/circulo-preto-barriga-titjob-2026-12-14/RELATORIO.md",
 "squeeze27_grade":"scratch/titjob-squeeze-v27-2026-12-14/folha_v27_V30f080f083_v25antes_v27depois_grade.png",
 "squeeze27_parte1":"scratch/titjob-squeeze-v27-2026-12-14/folha_v27_parte1.png",
 "squeeze27_rel":"scratch/titjob-squeeze-v27-2026-12-14/RELATORIO_V27.md",
 "squeeze28_rel":"scratch/titjob-squeeze-v28-2026-12-14/RELATORIO_V28.md",
 "bracos6_v30":"scratch/titjob-bracos-v6-2026-12-14/sheets/folha_v30_bracos_v6.png",
 "bracos6_var":"scratch/titjob-bracos-v6-2026-12-14/sheets/folha_variantes_bracos_v6.png",
 "bracos6_diag":"scratch/titjob-bracos-v6-2026-12-14/sheets/folha_diag_bracos_v6.png",
 "bracos6_rel":"scratch/titjob-bracos-v6-2026-12-14/RELATORIO.md",
 "panties11":"scratch/panties-pele-v11-2026-12-14/folha_ass_antes_v9a_v10j_v11_semroupa_comroupa_diag_titjob_base_v30.png",
 "panties11_rel":"scratch/panties-pele-v11-2026-12-14/RELATORIO.md",
 "peca13_amazon":"scratch/peca-pelve-v13-2026-12-14/out_v13/folha_v13_canal_amazon_v30.png",
 "peca13_assride":"scratch/peca-pelve-v13-2026-12-14/out_v13/folha_v13_canal_ass_ride_v30.png",
 "peca13_rel":"scratch/peca-pelve-v13-2026-12-14/RELATORIO.md",
 "costura13":"scratch/nadegas-costura-v13-2026-12-14/renders13/folha_costura_v13.png",
 "costura13_rel":"scratch/nadegas-costura-v13-2026-12-14/RELATORIO.md",
 "rosto_close":"scratch/rosto-prioridade-2026-12-14/sheets/folha_close_8poses_v30.png",
 "rosto_perfil":"scratch/rosto-prioridade-2026-12-14/sheets/folha_perfil_v30.png",
 "rosto_rel":"scratch/rosto-prioridade-2026-12-14/RELATORIO.md",
 "perna_ap_v30":"scratch/perna-titjob-aplicacao-2026-12-14/sheets/folha_v30_perna_aplicacao.png",
 "perna_ap_zoom":"scratch/perna-titjob-aplicacao-2026-12-14/sheets/folha_zoom_pernas_aplicacao.png",
 "perna_ap_rel":"scratch/perna-titjob-aplicacao-2026-12-14/RELATORIO.md",
 "perna_pr_v30":"scratch/perna-titjob-prioridade-2026-12-14/sheets/folha_v30_perna.png",
 "perna_pr_rel":"scratch/perna-titjob-prioridade-2026-12-14/RELATORIO_PERNA.md",
 "infra1m_rel":"scratch/infra-checkpoint-auditoria-1m-2026-12-14/RELATORIO.md",
 "infra1n_rel":"scratch/infra-checkpoint-auditoria-1n-2026-12-14/RELATORIO.md",
 "infra1o_rel":"scratch/infra-checkpoint-auditoria-1o-2026-12-14/RELATORIO.md",
 "infra1p_rel":"scratch/infra-checkpoint-auditoria-1p-2026-12-14/RELATORIO.md",
 "infra1q_rel":"scratch/infra-checkpoint-auditoria-1q-2026-12-14/RELATORIO.md",
 "infra1r_rel":"scratch/infra-checkpoint-auditoria-1r-2026-12-14/RELATORIO.md",
 "infra1s_rel":"scratch/infra-checkpoint-auditoria-1s-2026-12-14/RELATORIO.md",
 "slot2g_rel":"scratch/infra-render-slot-rollback-fencing-2g-2026-12-14/RELATORIO.md",
 "slot2h_rel":"scratch/infra-render-slot-ack-2h-2026-12-14/RELATORIO.md",
 "slot2i_rel":"scratch/infra-render-slot-ack-2i-2026-12-14/RELATORIO.md",
 "slot2j_rel":"scratch/infra-render-slot-ack-2j-2026-12-14/RELATORIO.md",
 "slot2k_rel":"scratch/infra-render-slot-ack-2k-2026-12-14/RELATORIO.md",
 "slot2l_rel":"scratch/infra-render-slot-ack-2l-2026-12-14/RELATORIO.md",
})
assert sha(W/SRC["pacote_v16_indice_snapshot"])=="36a07289ec8577daa0c95e6fce65fd0769c0a4f2acf730f65d16ed8db3378052"
assert sha(W/SRC["quest_v17_indice_snapshot"])=="18890035c10bffde35cfcccd79cf7b4eb181c300e21ffab001f1553e5389a04e"
assert sha(W/SRC["circulo_rel"])=="8b924c93fa83a7899b065b57965afd26883a77a10e028a7ff6ad63ab62e10eab"
assert sha(W/SRC["circulo_fix"])=="277cbf30f0762bdfe43d52cd56a339c0726b0f42b1305f4bff6da4efc7fc0bee"
assert sha(W/SRC["circulo_v30"])=="4fa2775bbac6473d449b095017ddd7a59bd01eb30217132bca67d4a041bbe6de"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
SHEETS=SHEETS+[
 ("folha_decisao_19_circulo_preto_Q33.png","CÍRCULO PRETO barriga titjob — dent do umbigo por normal/sombreamento; flat0,5×flat0,7×nenhuma×patch/fenda (Q33 nova)",
  ["Causa provada: dent geométrico largo do umbigo lendo por normal/sombreamento direcional. fill10+flat0,5: 6438→713px (-89%); fill7+flat0,7: 245 (-96%, apaga umbigo); max_local 0,077-0,126. Dose/caminho Q33, não presumidos.",
   "V30 f080/f083 parcial forte (umbigo não visível); zoom/perfil sem equivalente direto. Hide normativo dress_001*+panties_001*, nunca body_010*; divergência de grafia da frente registrada no índice."],
  bands("circulo_fix",2,"circulo folha_fix antes x ajustes + V30")+bands("circulo_v30",1,"circulo antes x V30 f080/f083 parcial")),
 ("folha_decisao_20_squeeze_v27_Q18.png","SQUEEZE v27 — tdose suave sem alvo, canal topo mais cheio; topo ainda V, dose Q18 aberta (v28 offline sem folha)",
  ["Cap gradiente difuso perto V30 f080/f083 (equiv PARCIAL; perfil sem equivalente direto); max_local D1 9,71/f0 9,67, clipping 0. NÃO fecha: topo V, caroço mãos dela, casaco DIAG. H16 não iterado.",
   "Hide dress_001*+panties_001* 11, body_010* visível, perfil DIAG rotulado. v28 rebase offline: campo cage sobre H16 estoura (19,57) — re-autoria de centros, sem folha nova."],
  bands("squeeze27_grade",3,"squeeze v27 V30 f080/f083 v25 antes v27 depois grade")+bands("squeeze27_parte1",1,"squeeze v27 parte1")),
 ("folha_decisao_21_bracos_v6_Q31.png","BRAÇOS titjob v6/v6b — visibilidade×contato medidos, dorso/palma ainda não lê (Q31)",
  ["Ganho numérico, visual pequeno: dedos mais juntos, palma oculta atrás peito/manga, empilhamento ilegível, manga/cotovelo L persiste. v6/v6b/OH/OJ quase indistinguíveis; OH/OJ e alta/baixa não decididos.",
   "V30 equiv PARCIAL (close torso; vídeo manga justa/peça maior). Hide dress_001*+panties_001* 11; DIAG body_010* oculto separado/rotulado, nunca validação."],
  bands("bracos6_v30",1,"bracos v6 V30 lado a lado")+bands("bracos6_var",1,"bracos v6 variantes")+bands("bracos6_diag",1,"bracos v6 DIAG rotulado")),
 ("folha_decisao_22_panties_v11_Q24.png","PANTIES/PELE v11 — pesos substituem offset no below, igualam rear; furos/duas massas não fecham (Q24)",
  ["v11h rear 1038/below 1531; v11m empilhado rear 924/below 1344; cunha preservada só com centro preservado. Limite D2 inalterado; família v11h×v11j×v11m é julgamento Lucas, não presumida.",
   "V30 f077/f020 sem equivalente direto da ass (rotulado). Hide dress_001*+panties_001* 11, body_010* presente; DIAG rotulado."],
  bands("panties11",2,"panties v11 antes v9a v10j v11 sem/com roupa DIAG titjob base V30")),
 ("folha_decisao_23_peca_v13_Q9.png","PEÇA v13 — canal interno existe, distal 0/4 dentro: gargalo é direção/curl, não grossura (Q9)",
  ["Canal 288 tris/capacidade 120mm, abertura tangencial sem cratera; haste amazon/ride 1/5, ass 2/5 dentro; gap 1,0/1,185/1,35 quase não muda contagem. Dose/Pareto não decididos.",
   "Amazon sem equivalente direto V30 neste enquadramento; ass/ride aprox declarados. Hide dress_001* 1, panties_001* ausente declarado, body_010* mantido; DIAG-T rotulado."],
  bands("peca13_amazon",1,"peca v13 canal amazon V30")+bands("peca13_assride",2,"peca v13 canal ass/ride V30")),
 ("folha_decisao_24_costura_v13_Q26.png","COSTURA nádegas v13 — forma posada+inversão: domos separam, flap/tom/sulco não fecham; ride exata (Q26)",
  ["Patch v12 pousava ~50mm abaixo da superfície posada; v13 autora posado e inverte skinning (erro ≤0,13mm). Ass avança sem fechar; dose d40/d55/d70 não decidida, sem generalizar fora da pose.",
   "V30 f077 sem equivalente direto de enquadramento (rotulado). Hide dress_001* 1, panties_001* ausente declarado (probe 0), body_010* só DIAG rotulado."],
  bands("costura13",1,"costura v13 ass/ride V30 f077 sem equivalente direto")),
 ("folha_decisao_25_rosto_prioridade_Q13_Q15.png","ROSTO prioridade A/B/C — era pacote (material/COLOR_0), A devolve leitura aprovada (Q13-Q15)",
  ["16b perdeu COLOR_0/blush, lábio virou pele, face estreita/alongada; olhos idênticos. A material, B +boca, C +bochecha — Lucas escolhe A/B/C; cabelo capacete/perfil não fecham.",
   "V30 sem equivalente direto de close (contexto f001/f045). Hide dress_001*+panties_001* 11, body_010* visível (casaco); DIAG rotulado quando houver."],
  bands("rosto_close",2,"rosto A/B/C close 8 poses V30 contexto")+bands("rosto_perfil",2,"rosto A/B/C perfil V30 contexto")),
 ("folha_decisao_26_perna_aplicacao_Q34.png","PERNA titjob aplicação P0-P2 — rasgo da virilha some no print; dose da pilha 0/0,5/1 (Q34 nova)",
  ["Virilha max 12,507→2,579, perna p99 1,656 (portão 1,65 não fechado, declarado). Continuam pose larga/sapo, canela fina/pés virados, centro fundido. Dose é do Lucas, não presumida.",
   "V30 f080 sem equivalente direto de perna inteira (close de peito, declarado). Hide dress_001*+panties_001*, body_010* nunca oculto."],
  bands("perna_ap_v30",1,"perna aplicacao V30 lado a lado")+bands("perna_ap_zoom",1,"perna aplicacao zoom pernas")),
 ("folha_decisao_27_perna_prioridade_Q34.png","PERNA titjob prioridade P0-P4 — receita paralela stack0/0,5/1 para comparar na Q34 (sem fundir às cegas)",
  ["Virilha max 12,507→4,654 stack0, perna p99 1,878; portões não fechados; pose sapo/joelho/canela seguem. Duas receitas no disco: coordenador/Lucas escolhe/funde por interface, dose não presumida.",
   "V30 f080 sem equivalente de perna inteira (declarado). Hide dress_001*+panties_001* 11, body_010* nunca normativo oculto; DIAG rotulado."],
  bands("perna_pr_v30",1,"perna prioridade V30 lado a lado")),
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
pac=S/"pacote-decisao-v17-2026-12-14"; que=S/"decisoes-lucas-v18-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_19","folha_decisao_26","folha_decisao_27"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"
REG=("Lucas 2026-12-14 13:08: **H16 perfeito/fechado, Q19 resolvida, peito não iterar**. "
 "13:29: **tL rejeitado, voltar ao pré-tL; vestido ok; prioridade perna bugada/braços/mãos/rosto** — Q4/Q16/Q17 dose tL sem objeto. "
 "13:45: **círculo preto na barriga titjob** — ressalva viva sobre Q20, o “círculo eliminado” da barriga v8 (folha 06) NÃO fecha o que ele viu; causa agora identificada pelo trio completo (folha 19/Q33), sem apagar a ressalva. "
 "14:50: **commits graduais mesmo parcial verificado, sem commit feio/reshape/tL** — registrado; esta frente não commita. "
 "Prioridades: **perna/braços/mãos/rosto/círculo**.")
COLETA=("círculo preto identificado/ajustado (folha 19, manifesto 75/75, Q33 nova), squeeze v27 (20, 9/9, Q18) + v28 rebase offline sem folha (registro, manifesto 7/10 + 3 de estado vivo divergentes declarados), "
 "braços v6 (21, 247/249 + 2 estado vivo, Q31), panties v11 (22, 454/454, Q24), peça v13 (23, 19/19, Q9), costura v13 (24, 37/37 sem DONE, Q26), "
 "rosto prioridade A/B/C (25, 164/166 + 2 estado vivo, Q13–Q15), perna aplicação P0–P2 (26, 17/17) + perna prioridade P0–P4 (27, 140/140) (Q34 nova), "
 "infra checkpoint auditoria 1m/1n/1o/1p/1q/1r/1s (15/15 cada), slot render 2g (17/17), 2h (20/20), 2i/2j/2k/2l (22/22 cada); "
 "folha/veredito 3b já incorporada no v15 (18/18) sem duplicar, 3c parcial sem trio")
PARCIAIS=("barriga-umbigo-v9, corpo-unificado-v11, fluido-v26 (só RELATORIO_V25_COPIA/relatório modular), saia-v6, cabelo-depois17, rosto-prioridade-v2, "
 "titjob-protoW, boca-blow-v17, maos-v16, pelve-v14, titjob-squeeze-v29, titjob-bracos-v7 (só RELATORIO_v6_ref), nadegas-costura-v14, peca-pelve-v14 (só RELATORIO_V13), "
 "panties-pele-v12, infra-folha-veredito-id-3c, checkpoints-graduais-fidelidade-v30, tM (sem trio localizável)")
master_old=(W/SRC["pacote_v16_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v17 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14+v15+v16+v17 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v17-2026-12-14/` nascido pelo kit checkpoint v3 (`gerar_frente/3`, biblioteca única via PYTHONPATH, `--validar --estrito` ok nos dois diretórios; `front.json`=spec, brief=`BRIEF.json`) — regenera folhas 01–18 do pacote v16 a partir das fontes (recortes 1:1 refeitos) e incorpora somente coletas completas até o build por trio RELATORIO+folha+manifesto/hash integral conferido com arquivo (prefixo não é hash): {COLETA}. {REG} Originais relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido. {HIDE} **Duas perguntas novas: Q33 círculo (flat0,5×flat0,7×nenhuma×patch/fenda barriga v8/v9) e Q34 perna (dose da pilha 0/0,5/1)** — decisões realmente novas, sem recomendação; todo o resto mapeia sem duplicar (squeeze v27/v28→Q18, braços v6→Q31, panties v11→Q24, peça v13→Q9, costura v13→Q26, rosto A/B/C→Q13–Q15, infra/slot sem pergunta de corpo). Q1–Q32 preservadas; parcial/adiar vale. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado nas fontes anteriores. Parciais/restart sem trio verificável na hora do build NÃO incorporados como entrega, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

## Folhas v17 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v17 sobre o mestre v16 (sem apagar o registro anterior)
- **Círculo: de causa desconhecida (v16) a causa provada + ajuste medido (folha 19/Q33)** — dent do umbigo por normal/sombreamento; Q20 mantém ressalva viva e barriga v8 não fecha o que o Lucas viu.
- **Perna: diagnóstico (v15) vira duas receitas renderizadas comparáveis (folhas 26/27/Q34)** — dose da pilha é decisão nova do Lucas.
- Squeeze v26→v27 (20, Q18) + v28 offline; braços v5→v6 (21, Q31); panties v10→v11 (22, Q24); peça v12→v13 (23, Q9); costura v12→v13 (24, Q26); rosto A/B/C (25, Q13–Q15).
- Infra checkpoint 1l→1m→1n→1o→1p→1q→1r→1s, slot 2f→2g→2h→2i→2j→2k→2l (cordão real segue NO-GO, fila não é único caminho); 3b já no v15, 3c parcial.
- **H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok; commits graduais 14:50 registrados, esta frente não commita.**
- Cadeia regenerada: folhas 01–18 refeitas das mesmas fontes do v16 (recortes reverificados), mestre v16 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`.

## Índice mestre — entradas v17

### [pacote-decisao-v17-2026-12-14] Registros Lucas 13:08/13:29/13:45/14:50 (sem reabrir o julgado)
- {REG}
- Efeito nas perguntas: Q19 resolvida (H16); Q4/Q16/Q17 dose tL sem objeto; Q20 com ressalva viva do círculo (barriga v8 não fecha o print dele) e Q33 nova para a dose/caminho do círculo; Q29 prioridade perna/braços/mãos/rosto/círculo e Q34 nova para a dose da pilha da perna; commits graduais 14:50 não autorizam commit feio/reshape/tL e esta frente não commita.

### [pacote-decisao-v17-2026-12-14] CÍRCULO PRETO barriga titjob — causa provada + ajuste (Q33 nova; Q20 ressalva viva)
- Veredito preservado: **identificado e ajustado em scratch, dose NÃO decidida** — mancha circular escura difusa no centro da barriga abaixo das mãos nas frontais titjob v25/v26; **causa provada: sombreamento direcional de um dent geométrico largo do umbigo modelado no cage**, lendo como círculo preto. Eliminações medidas: não é objeto/decal/textura/vertex-color, não é sombra da peça/mãos nem AO (presente no OFF), não é morph/shelf/subdiv/casaco, some sem luz direcional (`ambiente_so`), shelf belly amplifica sem ser a causa, não é o disco pálido da barriga v7 eliminado no v8. Ajuste shader (gaussiana centro (0,0,440m), gate fora do peito/H16): fill10+flat0,5 **6438→713 px escuros no zoom (−89%)**, fill7+flat0,7 **245 (−96%, apaga o umbigo junto)**, flat0,5 mantém sombra suave de dent; `max_local` 0,077–0,126. **Decisão nova Q33: flat0,5 × flat0,7 × nenhuma nesta receita, ou caminho pelo patch/fenda da barriga v8/v9 incorporado ao unificado** (dose zD/zM/zE e D2 abertos nas frentes donas, re-medir lá) — sem presumir. V30 f080/f083 parcial forte (umbigo não visível); zoom/perfil sem equivalente direto. **Divergência de hide registrada, não corrigida silenciosamente:** o relatório da frente escreveu `dress.001*`/`panties.001*`/`body.010` (11/pose, 0 `body.010`); o normativo deste pacote é somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo, DIAG separado/rotulado. Relatório `scratch/circulo-preto-barriga-titjob-2026-12-14/RELATORIO.md` sha256 `{before['circulo_rel']['sha256']}`; folha_fix `{before['circulo_fix']['sha256']}`, folha_v30 `{before['circulo_v30']['sha256']}`; manifesto 75/75 OK conferido no build.

### [pacote-decisao-v17-2026-12-14] SQUEEZE v27 + v28 offline — evidência nova para Q18 (sem pergunta nova)
- **v27** (manifesto 9/9): cap tdose suave sem alvo (gradiente rosa difuso, perto do V30 f080/f083 equiv PARCIAL, perfil sem equivalente direto), canal topo feather 80→95mm mais cheio, `max_local` D1 9,71/f0 9,67/f05 5,47, folga ≥1,0, clipping 0. NÃO fecha: topo ainda em V (fundação/rebase), caroço das mãos dela, casaco no perfil DIAG. Hide `dress_001*`+`panties_001*` 11, `body_010*` visível. Relatório sha256 `{before['squeeze27_rel']['sha256']}`.
- **v28 rebase offline sem folha** (sem render, declarado; manifesto 7/10 + DONE/checkpoint/eventos de estado vivo divergentes, registrados): GLB coordenado candidato v11 existe mas não é drop-in; campo v27 nas coordenadas cage sobre H16 estoura `max_local` 19,57 (dose0,5: 9,78), ápice não se move — rebase é re-autoria de centros ancorada no ápice H16, sem shelf/bulge/canal sobre o helper; render depois das prioridades e do fechamento v11/v7/v16. Relatório sha256 `{before['squeeze28_rel']['sha256']}`. Dose/tdose seguem **Q18**, não decididos; H16 não iterado.

### [pacote-decisao-v17-2026-12-14] BRAÇOS titjob v6/v6b — evidência nova para Q31 (sem pergunta nova)
- Veredito preservado: **NÃO fecha, sem decidir OH/OJ nem alta/baixa** — oclusão/projeção + palm_clip na malha: ganho numérico real (visibilidade da palma), ganho visual pequeno (dedos mais juntos/paralelos), ainda não lê dorso/palma plano empilhado do V30, palma oculta atrás de peito/manga, empilhamento ilegível, manga/cotovelo L persiste; cobra contato 60→53 e dedos 10→9 (troca visibilidade×contato). v6/v6b/OH/OJ quase indistinguíveis no olho. V30 equiv PARCIAL. Hide `dress_001*`+`panties_001*` 11; DIAG `body_010*` oculto separado/rotulado. Manifesto 247/249 + checkpoint/eventos estado vivo divergentes declarados. Relatório sha256 `{before['bracos6_rel']['sha256']}`. Julgamento v6×v6b×v5 segue **Q31**.

### [pacote-decisao-v17-2026-12-14] PANTIES/PELE v11 — evidência nova para Q24 (sem pergunta nova)
- Veredito preservado: **NÃO FECHA no normativo — pesos substituem o offset no below e igualam no rear sem estreitar a cunha, furos persistem e duas massas não leem** (v11h rear 1038/below 1531, v11j blend below 1520/rear 1062, v11m offset+pesos empilhado rear 924/below 1344; sem preservar centro rear 737 mas cunha estreita e below explode). Limite D2 inalterado. Família/dose v11h puro × v11j blend × v11m empilhado é julgamento do Lucas (**Q24**+D2/Q5), não presumida. V30 f077/f020 sem equivalente direto da ass. Hide 11 nós, `body_010*` presente; DIAG rotulado. Relatório sha256 `{before['panties11_rel']['sha256']}`; manifesto 454/454 OK.

### [pacote-decisao-v17-2026-12-14] PEÇA v13 — evidência nova para Q9 (sem pergunta nova)
- Veredito preservado: **canal interno agora existe como geometria (288 tris, capacidade 120 mm, raio guiado pela grossura, abertura tangencial sem cratera) e a ponta entra sem cruzar onde cruza a boca, mas distal dentro = 0/4 em tudo** — haste amazon/ride 1/5, ass 2/5; dose de gap 1,0/1,185/1,35 quase não muda contagem: **grossura não é o gargalo, direção/curl do distal e posição são**. Abertura normativa não lê abertura (flare vira protrusão; patch fora da zona em ride/k3). Regressão exata vs v12, `max_local` preservados. Preço/dose/Pareto seguem **Q9**, não decididos. Amazon sem equivalente direto V30 neste enquadramento; DIAG-T rotulado. Relatório sha256 `{before['peca13_rel']['sha256']}`; manifesto 19/19 OK.

### [pacote-decisao-v17-2026-12-14] COSTURA nádegas v13 — evidência nova para Q26 (sem pergunta nova)
- Veredito preservado: **direção posada+inversão funciona e é estável (erro ≤0,13 mm), domos separam, mas o visual da ass ainda não fecha (flap inferior, tom/material, sulco) — não integrar**; ride preservada exata (diff 0,0). Diagnóstico: patch v12 autorado em rest pousava ~50 mm abaixo da superfície posada (cratera) e o skinning amassava a grade. Dose d40/d55/d70 não decidida, corretivo específico da pose sem generalizar. V30 f077 sem equivalente direto. Hide `dress_001*` 1, `panties_001*` ausente declarado. Trio completo com manifesto 37/37, sem DONE (registrado). Relatório sha256 `{before['costura13_rel']['sha256']}`. Direção segue **Q26**.

### [pacote-decisao-v17-2026-12-14] ROSTO prioridade A/B/C — evidência nova para Q13–Q15 (sem pergunta nova)
- Veredito preservado: **não é a pose, é o pacote** — pacote do cabelo 16b perdeu `COLOR_0`/blush, lábio vermelho virou cor de pele, face mais estreita/alongada e boca menor vs pacote M; olhos idênticos. **A_mat** (só material+COLOR_0) já devolve a leitura aprovada (pálido, blush, boca vermelha, cum sem regressão); **B** alarga a boca um pouco (ainda linha fina); **C** enche a bochecha e desalongua. Não fechou: cabelo capacete/bandas, crista do nariz, queixo longo, perfil ocluído, boca fina vs M/V30. Lucas escolhe A/B/C nas **Q13–Q15** existentes, sem duplicar. V30 sem equivalente direto de close. Hide `dress_001*`+`panties_001*` 11, `body_010*` visível. Manifesto 164/166 + 2 estado vivo divergentes (folhas conferem sob `sheets/`). Relatório sha256 `{before['rosto_rel']['sha256']}`.

### [pacote-decisao-v17-2026-12-14] PERNA titjob aplicação + prioridade — dose da pilha (Q34 nova)
- **Aplicação P0–P2** (manifesto 17/17): partilha linha média + desempilhar + suavização mascarada — virilha p99/max 3,175/12,507 → **2,146/2,579** stack0, perna p99 **1,656** (portão ≤1,65 não fechado por 0,006, declarado); no print o rasgo da virilha some, coxa stack0 mais cheia/redonda e joelho mais definido; continuam pose larga/sapo, canela fina/pés virados, centro fundido. A frente registra preferência por stack0 — **não presumida aqui, dose é do Lucas**. Relatório sha256 `{before['perna_ap_rel']['sha256']}`.
- **Prioridade P0–P4** (manifesto 140/140): receita paralela na mesma base — virilha max 12,507→4,654 stack0, perna p99 1,878; portões não fechados, pose sapo/joelho/canela seguem, largura 1,163 m inalterada sem dict (P3 no eixo errado rejeitado como testado). Relatório sha256 `{before['perna_pr_rel']['sha256']}`.
- **Q34 nova: dose da pilha 0 × 0,5 × 1 (× nenhuma/adiar), julgando base×stack0,5×stack0 nas folhas 26/27** — decisão realmente nova (Q29 era só prioridade), sem recomendação presumida; as duas receitas não foram fundidas às cegas. V30 f080 sem equivalente direto de perna inteira. Hide `dress_001*`+`panties_001*`, `body_010*` nunca oculto no normativo.

### [pacote-decisao-v17-2026-12-14] INFRA checkpoint 1m–1s completas (sem pergunta de corpo)
- Auditorias de adoção v3 em sequência, manifesto 15/15 cada, nenhuma adoção sumiu, destino `tools/checkpoint_frentes/` segue pendente, nada integrado: **1m** adoção 43→45 (relatório sha256 `{before['infra1m_rel']['sha256']}`); **1n** 45→49 (`{before['infra1n_rel']['sha256']}`); **1o** 49→50 (`{before['infra1o_rel']['sha256']}`); **1p** 50→53 (`{before['infra1p_rel']['sha256']}`); **1q** 53→58 (`{before['infra1q_rel']['sha256']}`); **1r** 58→60 (`{before['infra1r_rel']['sha256']}`); **1s** 60→64 (`{before['infra1s_rel']['sha256']}`).
- Esta frente e o questionário v18 nasceram pelo kit v3 com biblioteca única e `--validar --estrito` ok.

### [pacote-decisao-v17-2026-12-14] SLOT render 2g–2l completos (sem pergunta de corpo; fila NÃO é único caminho)
- **2g rollback fencing** (17/17): patch do achado da 2f (ROLLBACK não fenceia o dono) em cópia scratch, adoção 0/20 e cordão real NO-GO herdados. Relatório sha256 `{before['slot2g_rel']['sha256']}`.
- **2h ack** (20/20), **2i** (22/22), **2j** (22/22, dono fora do roster virava GO espúrio corrigido), **2k** (22/22), **2l** (22/22): roster/capacidade/adoção atualizados e deriva parser/quorum/rollback ensaiada offline; adoção segue 0 nas vivas auditadas, store real inexistente, **cordão real NO-GO**, nenhum Godot/frente viva tocado, fila não declarada único caminho. Relatórios sha256 2h `{before['slot2h_rel']['sha256']}`, 2i `{before['slot2i_rel']['sha256']}`, 2j `{before['slot2j_rel']['sha256']}`, 2k `{before['slot2k_rel']['sha256']}`, 2l `{before['slot2l_rel']['sha256']}`.
- **Folha/veredito 3b** já incorporada no v15 (18/18), sem duplicar; **3c parcial** sem trio, registrada sem presumir veredito.

## Índice mestre anterior preservado integralmente (pacote v16, sha256 `{before['pacote_v16_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v16 na íntegra (snapshot em `fontes/INDICE_pacote_v16.md`, hash conferido), sem apagar nem reabrir. Em conflito de leitura, as entradas v17 acima são a coleta mais nova; em particular: o círculo de causa desconhecida do v16 ganha causa provada e Q33 (Q20 mantém a ressalva), squeeze v26 ganha v27/v28 (Q18), braços v5 ganha v6 (Q31), e a perna ganha Q34.

{master_old}
## Aprendizado / limites
- Causa provada não decide dose: círculo identificado (dent/normal) ainda pede Q33 flat×patch, e o defeito que o Lucas viu continua valendo sobre o “eliminado” anterior (Q20).
- Duas receitas da mesma perna no disco não se fundem às cegas: Q34 julga dose nas folhas 26/27 antes de qualquer fusão/integração.
- Rebase offline sem folha (squeeze v28) é registro medido, não validação visual; manifesto com estado vivo divergente se declara, não se maquia.
- Checkpoint kit v3 no nascimento (biblioteca única, `--estrito` ok) sem copiar/forkar a biblioteca; estado vivo (`checkpoint.json`/`DONE`/`eventos.jsonl`/`.lock`) fora do manifesto sha256 por mudar a cada retomada — declarado, não escondido.
- DIAG nunca vira validação; equivalência V30 parcial/sem equivalente declarada por frente; parcial sem trio verificável não é entrega (lista no cabeçalho), sem presumir drain. Commits graduais 14:50 registrados; esta frente não commita.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE` nos dois diretórios; brief em `BRIEF.json`, julgamento em `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v17.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V17.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado acima). Próximo passo: Lucas responde `33_`/`34_`/`18_`/`31_` quando quiser (parcial/adiar vale), prioridades perna/braços/mãos/rosto/círculo seguem nas frentes próprias. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v17",meta,"Índice mestre até v17 em INDICE.md. Círculo causa provada Q33 nova, perna Q34 nova; H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok; squeeze v27/v28 Q18, braços v6 Q31, panties v11 Q24, peça v13 Q9, costura v13 Q26, rosto A/B/C Q13-Q15, infra 1m-1s, slot 2g-2l."))
json.dump({"pacote":"pacote-decisao-v17-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"coleta":COLETA,"parciais_nao_incorporados":PARCIAIS,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
NOVAS=[
 {"id":"Q33","frente":"círculo preto barriga titjob — dent do umbigo por normal/sombreamento","pergunta":"dose/caminho do círculo: flat0,5 (fill10, -89%, mantém sombra suave de dent) × flat0,7 (fill7, -96%, apaga umbigo) × nenhuma nesta receita × patch/fenda barriga v8/v9 no unificado (re-medir lá)","opcoes":["33A flat0,5","33B flat0,7","33C nenhuma","33D patch/fenda v8/v9","33_ adiar"],"folhas":["sheets/folha_decisao_19_circulo_preto_Q33.png"],"relatorio_sha256":before["circulo_rel"]["sha256"],"ressalva":"Q20 mantém ressalva viva: barriga v8 não fecha o que Lucas viu; divergência de grafia de hide da frente registrada, normativo dress_001*+panties_001* nunca body_010*"},
 {"id":"Q34","frente":"perna titjob aplicação P0-P2 + prioridade P0-P4","pergunta":"dose da pilha de morphs de coxa (legstack) julgando base×stack0,5×stack0 nas folhas 26/27","opcoes":["34A stack0","34B stack0,5","34C stack1","34D nenhuma","34_ adiar"],"folhas":["sheets/folha_decisao_26_perna_aplicacao_Q34.png","sheets/folha_decisao_27_perna_prioridade_Q34.png"],"relatorio_sha256":before["perna_ap_rel"]["sha256"],"ressalva":"duas receitas paralelas não fundidas; preferência da frente aplicação por stack0 registrada no pacote, não presumida; V30 f080 sem equivalente direto de perna inteira"},
]
SEM=[
 {"frente":"Registros Lucas 13:08/13:29/13:45/14:50","mapeia_para":"Q19 resolvida; Q4/Q16/Q17 dose tL sem objeto; Q20 ressalva viva; Q29 reordenada","motivo":"julgamento registrado, sem reabrir; commits graduais sem commit feio/reshape/tL, esta frente não commita","folhas":[],"relatorio_sha256":None},
 {"frente":"squeeze v27 tdose suave + v28 rebase offline","mapeia_para":"Q18","motivo":"dose já perguntada, evidência nova; v28 sem folha é registro offline","folhas":[],"relatorio_sha256":before["squeeze27_rel"]["sha256"]},
 {"frente":"braços v6/v6b visibilidade×contato","mapeia_para":"Q31","motivo":"julgamento v6×v6b×v5 já perguntado, OH/OJ não decididos","folhas":[],"relatorio_sha256":before["bracos6_rel"]["sha256"]},
 {"frente":"panties v11 pesos×offset","mapeia_para":"Q24","motivo":"família/dose já perguntada","folhas":[],"relatorio_sha256":before["panties11_rel"]["sha256"]},
 {"frente":"peça v13 canal interno","mapeia_para":"Q9","motivo":"gap/Pareto já perguntados; gargalo é direção do distal","folhas":[],"relatorio_sha256":before["peca13_rel"]["sha256"]},
 {"frente":"costura v13 posada+inversão","mapeia_para":"Q26","motivo":"direção/dose já perguntadas","folhas":[],"relatorio_sha256":before["costura13_rel"]["sha256"]},
 {"frente":"rosto prioridade A/B/C","mapeia_para":"Q13–Q15","motivo":"decisão de rosto já perguntada, protótipos novos como evidência","folhas":[],"relatorio_sha256":before["rosto_rel"]["sha256"]},
 {"frente":"infra checkpoint 1m–1s","mapeia_para":"sem pergunta de corpo","motivo":"auditoria de adoção, destino pendente, nada integrado","folhas":[],"relatorio_sha256":before["infra1s_rel"]["sha256"]},
 {"frente":"slot render 2g–2l + folha/veredito 3b já no v15/3c parcial","mapeia_para":"sem pergunta de corpo","motivo":"cordão real NO-GO, fila não é único caminho; 3b sem duplicar, 3c sem trio","folhas":[],"relatorio_sha256":before["slot2l_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v18 (Q33 círculo + Q34 perna novas; Q1–Q32 preservadas) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v18-2026-12-14/` nascido pelo kit checkpoint v3 (biblioteca única, `--validar --estrito` ok; `front.json`=spec, brief=`BRIEF.json`): adendo a Q1–Q32, preservadas sem reabrir nem presumir resposta, **com Q33 e Q34 novas** porque surgiram decisões realmente novas (dose/caminho do círculo identificado; dose da pilha da perna). {REG} Coleta completa até o build incorporada no pacote v17: {COLETA}. Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (folhas 19/26/27 do pacote v17; demais evidências nas folhas 01–18 e 20–25 do pacote). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida, ordem das opções não é preferência. Parciais sem trio verificável não incorporados, sem presumir veredito/causa/dose/drain: {PARCIAIS}.

**Como responder:** ex. `33A` (flat0,5), `33D` (patch/fenda), `34A` (stack0), `18_` (squeeze v27/v28), `31_` (braços v6) — pode responder parcial, fora de ordem, ou “adiar”. Q19 não precisa de resposta (H16 fechado/perfeito 13:08); Q4/Q16/Q17 dose tL sem objeto (tL rejeitado 13:29, pré-tL).

## Perguntas novas
- **Q33 — círculo preto barriga titjob (folha 19):** causa provada dent do umbigo por normal/sombreamento direcional. Opções: `33A` flat0,5 (fill10, 6438→713 px, −89%, mantém sombra suave de dent) · `33B` flat0,7 (fill7, →245 px, −96%, apaga o umbigo junto) · `33C` nenhuma nesta receita · `33D` patch/fenda barriga v8/v9 incorporado ao unificado (re-medir lá; dose zD/zM/zE e D2 abertos) · `33_` adiar. Q20 mantém ressalva viva (barriga v8 não fecha o que você viu). Relatório sha256 `{before['circulo_rel']['sha256']}`.
- **Q34 — perna titjob dose da pilha (folhas 26/27):** julgar base×stack0,5×stack0. Opções: `34A` stack0 · `34B` stack0,5 · `34C` stack1 · `34D` nenhuma · `34_` adiar. Duas receitas paralelas (aplicação P0–P2 e prioridade P0–P4) não fundidas; nenhuma dose presumida. V30 f080 sem equivalente direto de perna inteira. Relatório aplicação sha256 `{before['perna_ap_rel']['sha256']}`, prioridade `{before['perna_pr_rel']['sha256']}`.

## Folhas v18
{sheet_lines(qmeta)}

## Sem pergunta nova (mapeamento, evidência no pacote v17)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q34 (Q1–Q32 preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK (**tL rejeitado 13:29, pré-tL**) · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça (**evidência v13 canal**) · Q10 fluido (v25) · Q11 cabelo (16a–e) · Q12 câmeras · Q13–Q15 rosto (**evidência A/B/C**) · Q16 bdose/Q17 npdose-thdose (**dose tL sem objeto, rejeitado**) · Q18 squeeze (**evidência v27/v28**) · Q19 H16 **RESOLVIDA/FECHADA — perfeito 13:08** · Q20 barriga (v8 + **ressalva viva círculo; dose do círculo é Q33**) · Q21a manga B/C · Q22 boca (v16) · Q23 braços antecipada (substituída Q31) · Q24 panties (**evidência v11**) · Q25 pelve (v13 dose passou) · Q26 costura (**evidência v13**) · Q27/Q28 titjob (protoV histórica) · Q29 prioridade unificado (**reordenada: perna/braços/mãos/rosto/círculo**) · Q30 decurl d50 · Q31 braços (**evidência v6/v6b**) · Q32 dedo mãos v15 · **Q33 círculo flat×patch (nova)** · **Q34 perna dose da pilha (nova)**. Índices anteriores: pacote v16 sha256 `{before['pacote_v16_indice_snapshot']['sha256']}`, questionário v17 sha256 `{before['quest_v17_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q32 nem o já julgado; Q33/Q34 só nasceram porque a decisão é realmente nova (dose/caminho não estava nas opções anteriores). DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Causa provada do círculo não presume dose; duas receitas de perna não se fundem sem julgamento.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE`; brief `BRIEF.json`, julgamento `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v18.py` (mesmo gerador do pacote v17). JSON: `questionario.json`. Manifesto: `MANIFESTO_V18.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado). Próximo passo: Lucas responde `33_`/`34_`/`18_`/`31_` quando quiser (parcial/adiar vale). 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v18 (Q33 círculo + Q34 perna novas)",qmeta,"Responder 33_/34_/18_/31_ (parcial/adiar vale). Círculo causa provada dent do umbigo; perna dose da pilha."))
json.dump({"pacote":"decisoes-lucas-v18-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"registros_lucas":REG,"adendo_de":"Q1–Q32 preservadas sem reabrir; Q19 RESOLVIDA/FECHADA; Q4/Q16/Q17 dose tL sem objeto (rejeitado); Q33/Q34 novas","como_responder":"33_/34_/18_/31_ etc. (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","perguntas_novas":NOVAS,"sem_pergunta_nova":SEM,"parciais_nao_incorporados":PARCIAIS,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v18-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"registros_lucas":REG,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
src=pathlib.Path(__file__).resolve(); dst=(que/"make_decisoes_v18.py").resolve()
if src!=dst: shutil.copy(src,dst)
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
for out,name in [(pac,"MANIFESTO_V17.sha256"),(que,"MANIFESTO_V18.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
            lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos (estado vivo checkpoint fora, declarado)")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
