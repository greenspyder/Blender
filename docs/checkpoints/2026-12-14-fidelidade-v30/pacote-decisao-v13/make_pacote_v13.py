import hashlib, json, pathlib, html, shutil
from PIL import Image, ImageDraw, ImageFont
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
HIDE="Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; DIAG separado/rotulado quando houver, nunca é validação. Contagem por padrão com `*` conforme relatório de cada frente."
H16="Registro Lucas 2026-12-14 13:01: H16 “ficou bom, vamos focar nas outras frentes agora” — Q19/H16 direção APROVADA e estacionada em ajuste fino, foco/render para as outras frentes; isto NÃO presume dose final, integração nem fecho do 0.1, e não é 0.2."
RESSALVA=("Ressalva disco da base v12 (registrada, não escondida): MANIFESTO_V12 esperava make_pacote_v12.py "
 "`b7aa67debf60c5ed9cdf0a19aa63dcde46cda1ece255d642c6cf91330f63c897`; arquivo em disco "
 "`c910ce975b56fb1a351cda1dca5f6cd6bba8548c2145a35125fe7a00f382c862`, modificado após o manifesto "
 "(edição posterior já continha o registro H16 13:01; regeneração do v12 em curso às 13:02–13:04 BRT com folhas 01a/01b reescritas). "
 "`sha256sum -c` pacote v12 falhava 1/11 na verificação do pai (só o gerador) e também a folha 01a em regeneração na leitura das 13:03 BRT; questionário v13 OK 7/7. "
 "A cadeia v13/v14 foi regenerada do zero em scratch novo a partir das fontes, com manifesto conferindo integralmente no fim — sem reformatar branco antigo como correção silenciosa.")
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
def font(sz,b=False): return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if b else ''}.ttf",sz)
SRC={
 "uni9_front":"scratch/corpo-unificado-v9-2026-12-14/sheets/folha_frontal_8poses_v9.png",
 "uni9_perfil":"scratch/corpo-unificado-v9-2026-12-14/sheets/folha_perfil_rosto_8poses_v9.png",
 "uni9_tit":"scratch/corpo-unificado-v9-2026-12-14/sheets/folha_titjob_v9.png",
 "uni9_pelve":"scratch/corpo-unificado-v9-2026-12-14/sheets/folha_pelve_rear_v9.png",
 "uni9_diag":"scratch/corpo-unificado-v9-2026-12-14/sheets/folha_DIAG_separado_v9.png",
 "uni9_rel":"scratch/corpo-unificado-v9-2026-12-14/RELATORIO.md",
 "maos14_principal":"scratch/maos-v14-2026-12-14/sheets/folha_principal_v13_v14.png",
 "maos14_decurl":"scratch/maos-v14-2026-12-14/sheets/folha_decurl_titjob.png",
 "maos14_5poses":"scratch/maos-v14-2026-12-14/sheets/folha_5poses_close_v13_v14.png",
 "maos14_v30":"scratch/maos-v14-2026-12-14/sheets/v30_lado_a_lado.png",
 "maos14_diag":"scratch/maos-v14-2026-12-14/sheets/folha_DIAG_nao_normativo.png",
 "maos14_rel":"scratch/maos-v14-2026-12-14/RELATORIO.md",
 "pant9":"scratch/panties-pele-v9-2026-12-14/folha_ass_v8hg_v9acfgh_semroupa_comroupa_diag_titjob_base_v30.png",
 "pant9_rel":"scratch/panties-pele-v9-2026-12-14/RELATORIO.md",
 "sq24_p1":"scratch/titjob-squeeze-v24-2026-12-14/folha_v24_parte1.png",
 "sq24_p2":"scratch/titjob-squeeze-v24-2026-12-14/folha_v24_parte2.png",
 "sq24_p3":"scratch/titjob-squeeze-v24-2026-12-14/folha_v24_parte3.png",
 "sq24_p4":"scratch/titjob-squeeze-v24-2026-12-14/folha_v24_parte4.png",
 "sq24_rel":"scratch/titjob-squeeze-v24-2026-12-14/RELATORIO_V24.md",
 "bracos5_var":"scratch/titjob-bracos-v5-2026-12-14/sheets/folha_variantes_bracos_v5.png",
 "bracos5_v30":"scratch/titjob-bracos-v5-2026-12-14/sheets/folha_v30_bracos_v5.png",
 "bracos5_diag":"scratch/titjob-bracos-v5-2026-12-14/sheets/folha_diag_bracos_v5.png",
 "bracos5_rel":"scratch/titjob-bracos-v5-2026-12-14/RELATORIO.md",
 "bracos5_manifesto":"scratch/titjob-bracos-v5-2026-12-14/MANIFESTO.sha256",
 "pacote_v12_indice_snapshot":"scratch/pacote-decisao-v13-2026-12-14/fontes/INDICE_pacote_v12.md",
 "quest_v13_indice_snapshot":"scratch/pacote-decisao-v13-2026-12-14/fontes/INDICE_questionario_v13.md",
}
assert sha(W/SRC["pacote_v12_indice_snapshot"])=="8f10582a8c97ddc2a7ae1da59378d224b0be078b2a50dcc49578f38a581545c8"
assert sha(W/SRC["quest_v13_indice_snapshot"])=="aae0534d42b78d76559377535995a60bc95b84bbaf8ea57fe26d028bf3c8cef4"
assert sha(W/SRC["bracos5_rel"])=="18c7c5069155e55c80603bd9b23124fdc112484fe77b52d974b2477263417639"
assert sha(W/SRC["bracos5_var"])=="7fed7eb43c0cd7d17f0149f1eb747f4748a2368bde92c43e0b51e9523c6ed646"
assert sha(W/SRC["bracos5_v30"])=="6c7e53a04c0f81c255f57762e6976a0dccd7b0cd2e8a127d019068d7cbade488"
assert sha(W/SRC["bracos5_diag"])=="1549098a0d6ae0ef812b09baccae93e5370a57687eb21d8817b2a9911e802d04"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
def bands(key,n,label):
    h=Image.open(W/SRC[key]).height; step=(h+n-1)//n
    return [(key,i*step,min(h,(i+1)*step),f"{label} — faixa {i+1}/{n} (recorte 1:1, y {i*step}–{min(h,(i+1)*step)})") for i in range(n)]
SHEETS=[
 ("folha_decisao_01a_unificado_v9_8poses_Q29.png","CORPO UNIFICADO v9 8 poses — decal refit/sulco/peito grande, NÃO fecha 0.1 (Q29 prioridade)",
  ["Decal refit mediana 29–40→3–8 mm e ass sem blob rosa (risco enterrado); sulco base ainda covinha, titjob aréola disco, farpas persistem — nenhuma prioridade presumida.",
   "V30: base/cum/boner sem equivalente direto; ride/amazon/ass aprox. enquadramento diferente; titjob f_083/f_080 parcial forte. Hide dress_001*+panties_001* 13–14 ocultos, nunca body_010*."],
  bands("uni9_front",3,"unificado v9 frontal 8 poses")+bands("uni9_perfil",3,"unificado v9 perfil/rosto 8 poses")),
 ("folha_decisao_01b_unificado_v9_titjob_pelve_DIAG_Q29.png","UNIFICADO v9 titjob/pelve/DIAG — OH/OJ, D2 e H16 nas perguntas existentes (Q29 só prioridade)",
  ["OH provisório no principal, OJ ao lado (Q3/Q23 não reabertas); D2=Q5, H16=Q19 direção aprovada 13:01 estacionada em ajuste fino — não duplicados. Peito titjob ainda não lê domo grande vs V30 f_083.",
   "DIAG body_010* oculto (23–24) separado/rotulado, nunca validação. Equivalência V30 declarada na folha 01a."],
  bands("uni9_tit",2,"unificado v9 titjob")+bands("uni9_pelve",2,"unificado v9 pelve rear")+bands("uni9_diag",1,"unificado v9 DIAG")),
 ("folha_decisao_02a_maos_v14_principal_decurl_Q21_Q30.png","DECISÃO v12 — MÃOS v14: d50 decurl50 proposta da frente × o1/o0 (Q30; manga B/C segue Q21a)",
  ["d50 relaxa sem aranha (d65 estica, d50t não ganha); NÃO empilhar decurl sobre dict de braços — d50/o1 só dict titjob antigo. Manga B×C aberta, nenhuma dose presumida.",
   "V30 f080 PARCIAL (manga/mão na haste); idle/amazon/cum/ride/titjob sem roupa SEM equivalente direto. Hide dress_001*+panties_001* hidden 11, nunca body_010*."],
  bands("maos14_principal",2,"mãos v14 principal v13×v14")+bands("maos14_decurl",2,"mãos v14 decurl titjob")),
 ("folha_decisao_02b_maos_v14_5poses_V30_DIAG_Q21_Q30.png","MÃOS v14 5 poses/V30/DIAG — seam quase não lê no print, ganho é a garra (Q21/Q30)",
  ["Split incl. fold + fairing auditado: fold_len_max 22,78→16,21 mm, max_local 8/8 ≤1,7; custo blow p99 1,445→1,506. Dedos distais finos resíduo.",
   "DIAG hidden 21 separado/rotulado NÃO normativo, nunca validação. V30 f080 parcial; demais sem equivalente direto."],
  bands("maos14_5poses",2,"mãos v14 5 poses close")+bands("maos14_v30",1,"mãos v14 V30 lado a lado")+bands("maos14_diag",1,"mãos v14 DIAG")),
 ("folha_decisao_03_panties_v9_offset_campo_Q24.png","PANTIES/PELE v9 — offset ajuda relevo, duas massas ainda não leem no normativo (Q24)",
  ["Cunha larga+manchas (dose-camada+offset v9a/g/h) × bainha fechada+cunha estreita+edge 4,5 (campo integral+offset v9c/f) — tradeoff Q24, nenhuma presumida. D2=Q5.",
   "V30 f_077/f_020 SEM equivalente direto da ass. Hide dress_001*+panties_001* 11 nós; DIAG pele/camadas rotulado, nunca validação. Com roupa = complemento."],
  bands("pant9",4,"panties v9 ass")),
 ("folha_decisao_04a_squeeze_v24_parte1_2_Q18.png","SQUEEZE v24 (partes 1–2) — canal superior parcialmente fechado, limite de fundação (Q18)",
  ["Gate ax+z fecha sem clipar (folga 1,2 mm, clip 0, max_local ≤10); canal ainda aberto vs V30 f083 — dose 0/0,75/1,0 e caminho seguem Q18, sem pergunta nova.",
   "V30 só f083 PARCIAL (mãos dela, sem squeeze dele); perfil/close SEM equivalente direto. Hide dress_001*+panties_001* 11 nós, body_010* visível."],
  bands("sq24_p1",2,"squeeze v24 parte1")+bands("sq24_p2",2,"squeeze v24 parte2")),
 ("folha_decisao_04b_squeeze_v24_parte3_4_Q18.png","SQUEEZE v24 (partes 3–4) — indent de borda e cap oval melhores; mãos dela caroço (Q18)",
  ["Indent sob dedos parcial (borda lê, centro coberto); cap acompanha almofada sem C em D1; caroço central interface braços/mãos, re-julgar quando fecharem.",
   "Perfil DIAG casaco domina, rotulado, nunca validação. Equivalência V30 declarada na folha 04a."],
  bands("sq24_p3",2,"squeeze v24 parte3")+bands("sq24_p4",1,"squeeze v24 parte4")),
 ("folha_decisao_05a_bracos_v5_variantes_V30_Q31.png","DECISÃO v13 — BRAÇOS titjob v5/v5b: dedos juntos, palma encostada mas oculta (Q31 nova)",
  ["v5 polo alto: flexão punho L 98,7°→70,4°, max_local 8,316→7,274, fan 30,0/25,0→21,9/18,2, contato 60 10/10 clip 0; palma contato 52/49 mín. 0,7/1,4 mm — mas dorso plano empilhado ainda não lê, palma L escondida atrás de peito/manga, cotovelo/manga L horizontais; v5b polo intermediário suaviza pouco. Nenhuma variante presumida.",
   "V30 f080/f083 PARCIAL (mesmo close de torso; vídeo mangas justas/peitos/peça maiores e rosa; jogo sem roupa casaco residual, peça escura/estreita). Hide dress_001*+panties_001* hidden 11, nunca body_010*."],
  bands("bracos5_var",1,"braços v5 variantes")+bands("bracos5_v30",1,"braços v5 V30 lado a lado")),
 ("folha_decisao_05b_bracos_v5_DIAG_Q31.png","BRAÇOS v5 DIAG — polo/cotovelo L e empilhamento (Q31; DIAG rotulado)",
  ["DIAG body_010* oculto (hidden 21) separado/rotulado NÃO normativo, nunca validação. palm_clip_e1 36/39 verts na elipse-proxy (proxy superestima a haste; clip de palma 0 NÃO afirmado).",
   "Equivalência V30 PARCIAL declarada na folha 05a. OH×OJ quase idênticos no olho; alta/baixa e OH/OJ seguem abertos dentro da Q31."],
  bands("bracos5_diag",1,"braços v5 DIAG")),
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

pac=S/"pacote-decisao-v13-2026-12-14"; que=S/"decisoes-lucas-v14-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith("folha_decisao_05")]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")

def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"

master_old=(W/SRC["pacote_v12_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v13 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v13-2026-12-14/` — regenera a cadeia do pacote v12/questionário v13 a partir das fontes (folhas 01–04 recortadas de novo, 1:1) e incorpora a coleta entregue até o build com RELATORIO+folha+manifesto verificáveis: **braços titjob v5** (folhas 05a/05b; manifesto da frente 286/286 OK). {H16} {RESSALVA} Originais relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`; prefixo não é hash). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido. {HIDE} Pergunta nova só onde decisão nova surgiu (Q31 braços v5/v5b, no questionário v14; Q23 opção B antecipava a v5, variantes medidas não estavam nas opções); unificado v9→Q29/OH/OJ/D2/H16, mãos manga→Q21a e d50→Q30, panties v9→Q24, squeeze v24→Q18 mapeadas sem duplicar. Peito grande/forte decidido, H16=Q19 aprovado/estacionado (registro acima). Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado quando citado nas fontes anteriores. Parciais/restart sem RELATORIO+folha+manifesto verificáveis na hora do build NÃO incorporados como entrega: corpo-unificado-v10, maos-v15, panties-pele-v10, fluido-v25 (só RELATORIO_V24_COPIA), pelve-v13 (sem RELATORIO_V13), peca-pelve-v12 (só REPORT_V11), titjob-squeeze-v25, titjob-protoV (só RELATORIO_U), boca-blow-v16, cabelo-depois16, barriga-umbigo-v8, nadegas-costura-v13, saia-v5.

## Folhas v13 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v13 sobre o mestre v12 (sem apagar o registro anterior)
- Braços titjob v4 alta → v5/v5b (folhas 05a/05b): alvo de palma/dorso plano + polo/twist lado alto; números melhoram (flexão punho, `max_local`, fan, peito_in, tronco), leitura ainda não fecha (palma oculta, sem empilhamento legível) — **Q31 nova** com as variantes medidas; OH/OJ e alta/baixa seguem abertos dentro dela.
- H16/Q19 (Lucas 2026-12-14 13:01): direção aprovada, estacionada em ajuste fino, foco/render nas outras frentes; sem presumir dose final/integração/fecho 0.1, sem 0.2. Sem pergunta nova, sem reabrir.
- Cadeia regenerada: folhas 01–04 refeitas das mesmas fontes do v12 (recortes reverificados), mestre v12 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`; ressalva disco do gerador v12 registrada no cabeçalho, não corrigida silenciosamente.

## Índice mestre — entradas v13

### [pacote-decisao-v13-2026-12-14] DECISÃO v13 — BRAÇOS titjob v5/v5b palma/polo (Q31 nova)
- Veredito preservado: **NÃO fecha e sem decidir OH/OJ nem alta/baixa** (Lucas julga no print). Ganho real: dedos mais juntos/paralelos para baixo (fan máx. L/R 30,0/25,0→21,9/18,2), menos entrelaçado que a v4, braços não somem no frontal, contato 60 com 10/10 dedos e clip de dedos 0, cover_hi 458→464, palma real encostada (contato L/R 52/49, mín. 0,7/1,4 mm, normal quase para a câmera), flexão punho L 98,7°→70,4°, `max_local` global 8,316→7,274 e p99 braço+mão 2,451→2,283, peito_in 256→232, tronco mín. 16,3→21,8 mm, cotovelo L fora 63→74 mm. Correção de medição: a palma real (`DEF-palm.*`) estava fora da máscara da v4 — o “palma sem contato 10,4 mm” media 4 verts; a palma já encostava na v4 (55/45), o problema é oclusão, não distância. Persistem: **ainda não lê palma/dorso plano empilhado do V30** (palma L escondida atrás de peito/manga, mãos se misturam sem empilhamento legível, polo alto levanta cotovelo/manga L horizontais sobre o peito no gripclose/DIAG; v5b intermediária suaviza pouco), `palm_clip_e1` 36/39 verts na elipse-proxy (proxy superestima a haste; clip de palma 0 não afirmado), `max_local` ainda acima da v3 (7,111) e peito_in alto vs v3 (109). Empilhar baixo para mostrar o dorso mata contato dos dedos nesta geometria (contato ~1, cover_hi ~150). V30 f080/f083 PARCIAL. Hide hidden 11; DIAG hidden 21 rotulado. Relatório `scratch/titjob-bracos-v5-2026-12-14/RELATORIO.md` sha256 `{before['bracos5_rel']['sha256']}`; manifesto da frente `scratch/titjob-bracos-v5-2026-12-14/MANIFESTO.sha256` sha256 `{before['bracos5_manifesto']['sha256']}` (286/286 OK conferido no build). Responder **Q31**; Q23 (direção v4/v5 antecipada) é substituída pela escolha entre variantes medidas, sem reabrir Q3.

### [pacote-decisao-v13-2026-12-14] H16/Q19 — julgamento Lucas 2026-12-14 13:01 (registro, sem reabrir)
- {H16} Peito grande/forte segue decidido; dose final do H16 não presumida por este registro; foco/render nas outras frentes (braços, unificado, mãos, panties, squeeze e parciais quando entregarem). 0.1 só fecha no print julgado + S25.

## Índice mestre anterior preservado integralmente (pacote v12, sha256 `{before['pacote_v12_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v12 na íntegra (snapshot em `fontes/INDICE_pacote_v12.md`, hash conferido), sem apagar nem reabrir (v5+v6+L+v8+v9+v10+v11+v12). Em conflito de leitura, a entrada v13 acima é a coleta mais nova da mesma frente; decisões já julgadas seguem julgadas — inclusive o H16, cujo julgamento de 13:01 está registrado acima e não consta do texto v12 preservado.

{master_old}
## Aprendizado / limites
- Pergunta nova só onde decisão nova surgiu (Q31 v5/v5b, variantes medidas fora das opções da Q23; padrão Q30 d50); H16 aprovado/estacionado entra como registro sem pergunta nova nem dose presumida. Resposta parcial/fora de ordem/adiar vale; ordem não é preferência.
- Número melhor não fecha leitura: polo resolve flexão/`max_local`/fan e cobra cotovelo horizontal no olho; palma encostada e oculta não lê dorso plano — visibilidade ≠ contato, falta métrica de oclusão/projeção (próxima alavanca registrada pela frente, não decisão).
- Manifesto que não confere não se conserta reformatando o branco antigo: ressalva registrada com hashes esperado×atual, cadeia regenerada em scratch novo e manifesto novo conferindo integralmente no fim.
- DIAG nunca vira validação por estar na mesma folha-fonte; equivalência V30 parcial/sem equivalente declarada por frente; contagem hide por padrão com `*` no cabeçalho de cada folha.
- Parcial/restart sem RELATORIO+folha+manifesto verificáveis não é entrega e não entrou (lista no cabeçalho); coleta mais nova substitui leitura, não apaga registro anterior.

## Checkpoint
Checkpoint commitável não commitado (`CHECKPOINT.md` nos dois diretórios, escrito antes do código), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v13.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V13.sha256` + `manifesto.json`. Próximo passo: Lucas responde Q31 (e Q30/Q29/Q21a/Q24/Q18 com a evidência v12/v13) parcial/fora de ordem/adiar; frentes parciais só entram quando entregarem RELATORIO+folha+manifesto. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v13",meta,"Índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13 em INDICE.md."))
json.dump({"pacote":"pacote-decisao-v13-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"h16_julgamento_lucas_2026_12_14_1301":H16,"ressalva_disco_base_v12":RESSALVA,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)

QUEST=[
 {"id":"Q31","titulo":"Braços titjob v5/v5b — qual direção (v5 polo alto, v5b intermediário, v6 oclusão, voltar v4/v3 ou adiar)?","folha":"sheets/folha_decisao_05a_bracos_v5_variantes_V30_Q31.png","relatorio":"scratch/titjob-bracos-v5-2026-12-14/RELATORIO.md",
  "opcoes":{"A":"aceitar direção v5 polo alto (OH ou OJ — dizer qual, ou tanto faz)","B":"aceitar direção v5b polo intermediário (OH ou OJ — dizer qual, ou tanto faz)","C":"v6 métrica de oclusão do dorso + alvo de projeção visível da palma, mantendo clip 0/contato/max_local","D":"voltar à v4 alta ou à garra v3 (dizer qual)","E":"outra direção (descrever)","F":"nenhuma / adiar"},
  "notas":["Decisão realmente nova: a Q23 opção B antecipava “v5 alvo de palma/dorso plano”, mas as variantes medidas v5×v5b e o próximo passo v6-oclusão não estavam nas opções; Q31 substitui a escolha de direção da Q23 com as variantes medidas, sem reabrir Q3 (OH/OJ v3) — OH/OJ e alta/baixa seguem abertos dentro da opção escolhida.","Ganho medido v5 vs v4 alta: flexão punho L 98,7°→70,4°, max_local global 8,316→7,274, fan 30,0/25,0→21,9/18,2, contato 60 10/10 clip 0, palma contato 52/49 mín. 0,7/1,4 mm. Correção: palma já encostava na v4 (máscara antiga media 4 verts); problema é oclusão atrás de peito/manga.","Ainda não lê palma/dorso plano empilhado do V30; cotovelo/manga L horizontais no polo alto (v5b suaviza pouco); palm_clip_e1 36/39 na elipse-proxy, clip de palma 0 não afirmado. V30 f080/f083 PARCIAL. Hide hidden 11; DIAG hidden 21 rotulado."]},
]
for q in QUEST:
    q["folha_sha256"]=next(x["sha256"] for x in qmeta if x["arquivo"]==q["folha"])
    q["relatorio_sha256"]=next(v["sha256"] for v in before.values() if v["path"]==q["relatorio"])
SEM=[
 {"frente":"H16/Q19 julgamento Lucas 2026-12-14 13:01","mapeia_para":"Q19 registro aprovado/estacionado","motivo":"direção aprovada e estacionada em ajuste fino, foco nas outras frentes; sem dose final/integração/fecho 0.1 presumidos, sem pergunta nova, sem reabrir","folhas":[],"relatorio_sha256":None},
 {"frente":"corpo unificado v9","mapeia_para":"Q29 prioridade do resíduo (+ OH/OJ Q3/Q23, D2 Q5, H16 Q19)","motivo":"evidência v12 preservada no pacote v13; nenhuma pergunta nova","folhas":[x["arquivo"] for x in meta if x["arquivo"].startswith("sheets/folha_decisao_01")],"relatorio_sha256":before["uni9_rel"]["sha256"]},
 {"frente":"mãos v14 manga B/C + d50","mapeia_para":"Q21a manga B×C · Q30 decurl d50","motivo":"evidência v12 preservada; Q30 já é a pergunta da dose nova","folhas":["sheets/folha_decisao_02a_maos_v14_principal_decurl_Q21_Q30.png","sheets/folha_decisao_02b_maos_v14_5poses_V30_DIAG_Q21_Q30.png"],"relatorio_sha256":before["maos14_rel"]["sha256"]},
 {"frente":"panties/pele v9","mapeia_para":"Q24 tradeoff casaco/clipping","motivo":"evidência v12 preservada; mesma decisão","folhas":["sheets/folha_decisao_03_panties_v9_offset_campo_Q24.png"],"relatorio_sha256":before["pant9_rel"]["sha256"]},
 {"frente":"squeeze v24","mapeia_para":"Q18a dose 0/0,75/1,0 + Q18b caminho","motivo":"evidência v12 preservada; doses/caminho já perguntados","folhas":["sheets/folha_decisao_04a_squeeze_v24_parte1_2_Q18.png","sheets/folha_decisao_04b_squeeze_v24_parte3_4_Q18.png"],"relatorio_sha256":before["sq24_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v14 (adendo Q31) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v14-2026-12-14/`: adendo a Q1–Q30 (v8 Q1–Q15, v9 Q16–Q18, v10 Q19–Q22, v11 Q23–Q26, v12 Q27–Q29, v13 Q30), preservadas sem reabrir nem presumir resposta. Pergunta nova só onde decisão nova surgiu: Q31 braços v5/v5b (entrega titjob-bracos-v5 verificável; variantes medidas fora das opções da Q23). {H16} **Sem pergunta nova:** unificado v9 → Q29 · manga/d50 → Q21a/Q30 · panties v9 → Q24 · squeeze v24 → Q18 (evidências no pacote v13). Peito grande/forte decidido e H16=Q19 aprovado/estacionado, não duplicados. {RESSALVA} Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (mesmas folhas 05a/05b do pacote v13 para Q31). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida.

**Como responder:** `31_` — pode responder parcial, fora de ordem, ou “adiar”. (Q1–Q30 seguem nos formatos anteriores; Q30/Q29/Q21a/Q24/Q18 ganham a evidência regenerada do pacote v13. Q23 direção é substituída pela Q31 com variantes medidas; Q3 não reaberta.)

## Folhas v14
{sheet_lines(qmeta)}

"""
for q in QUEST:
    qindice+=f"## {q['id']}. {q['titulo']}\nFolha v13: `scratch/pacote-decisao-v13-2026-12-14/{q['folha']}` · sha256 `{q['folha_sha256']}`\nRelatório: `{q['relatorio']}` · sha256 `{q['relatorio_sha256']}`\n"
    for k,v in q["opcoes"].items(): qindice+=f"- **[{k}]** {v}\n"
    for n in q["notas"]: qindice+=f"- nota: {n}\n"
    qindice+="- nota: Nenhuma opção recomendada/presumida/integrada; ordem das letras não é preferência.\n"
qindice+=f"""
## Sem pergunta nova (mapeamento, evidência no pacote v13)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+((" Folhas: "+ ", ".join(f"`{f}`" for f in s["folhas"])) if s["folhas"] else "")+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q30 (preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça · Q10 fluido · Q11 cabelo 14e/14f · Q12 câmeras · Q13–Q15 rosto · Q16 bdose · Q17 npdose/thdose · Q18 squeeze (evidência v24) · Q19 H16 (direção aprovada 2026-12-14 13:01, estacionada em ajuste fino; sem dose final/integração/fecho 0.1 presumidos) · Q20 barriga · Q21a manga B/C (Q21b dose substituída pela Q30) · Q22 boca · Q23 braços v4/v5 antecipada (direção substituída pela Q31 com variantes medidas) · Q24 panties (evidência v9) · Q25 pelve v12 · Q26 costura v12 · Q27 udose · Q28 vdose · Q29 prioridade unificado (evidência v9) · Q30 decurl d50. Índices anteriores: pacote v12 sha256 `{before['pacote_v12_indice_snapshot']['sha256']}`, questionário v13 sha256 `{before['quest_v13_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q30 nem o já julgado; H16 aprovado/estacionado é registro, não dose final. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Q31 só existe porque v5/v5b/v6-oclusão são variantes medidas fora das opções da Q23; prioridade, manga, tradeoff, squeeze e d50 seguem nas perguntas existentes com evidência regenerada.

## Checkpoint
Checkpoint commitável não commitado (`CHECKPOINT.md` nos dois diretórios, escrito antes do código), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v14.py` (mesmo gerador do pacote v13). JSON: `questionario.json`. Manifesto: `MANIFESTO_V14.sha256` + `manifesto.json`. Próximo passo: Lucas responde `31_` (parcial/adiar vale) e, quando quiser, Q30/Q29/Q21a/Q24/Q18 com a evidência v13. 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v14 (Q31)",qmeta,"Responder 31_ (parcial/adiar vale)."))
json.dump({"pacote":"decisoes-lucas-v14-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"h16_julgamento_lucas_2026_12_14_1301":H16,"ressalva_disco_base_v12":RESSALVA,"adendo_de":"Q1–Q30 preservadas sem reabrir (v8 Q1–Q15, v9 Q16–Q18, v10 Q19–Q22, v11 Q23–Q26, v12 Q27–Q29, v13 Q30); peito grande/forte decidido, H16=Q19 direção aprovada por Lucas 2026-12-14 13:01 e estacionada em ajuste fino, foco nas outras frentes, sem presumir dose final/integração/fecho 0.1, sem 0.2","como_responder":"31_ (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","sem_pergunta_nova":SEM,"perguntas":QUEST,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v14-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"h16_julgamento_lucas_2026_12_14_1301":H16,"ressalva_disco_base_v12":RESSALVA,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
shutil.copy(pathlib.Path(__file__),que/"make_decisoes_v14.py")
for out,name in [(pac,"MANIFESTO_V13.sha256"),(que,"MANIFESTO_V14.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name: lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
