import hashlib, json, pathlib, html, shutil
from PIL import Image, ImageDraw, ImageFont
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
HIDE="Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; DIAG separado/rotulado quando houver, nunca é validação. Contagem por padrão com `*` conforme relatório de cada frente."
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
 "pacote_v11_indice":"scratch/pacote-decisao-v11-2026-12-14/INDICE.md",
 "quest_v12_indice":"scratch/decisoes-lucas-v12-2026-12-14/INDICE.md",
 "quest_v12_json":"scratch/decisoes-lucas-v12-2026-12-14/questionario.json",
}
assert sha(W/SRC["pacote_v11_indice"])=="631effe8bb26339f25984f11638e814c510ba0973b7e5cbf889383ee228131df"
assert sha(W/SRC["quest_v12_indice"])=="cad58252dc95af5392db8195ca95c55abc5a941aacb7d75fa844482147858f4e"
assert sha(W/SRC["uni9_rel"])=="92c7a8ff84cf8b8686abb3ed56eb34e965cc0200151bb570553c6c0303c3fb34"
assert sha(W/SRC["maos14_rel"])=="77946a7670912dc15ffad16c52ae72747513b42f07d15f2f56ac2763137f340d"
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
  ["OH provisório no principal, OJ ao lado (Q3/Q23 não reabertas); D2=Q5, H16=Q19 peito grande/forte decidido — não duplicados. Peito titjob ainda não lê domo grande vs V30 f_083.",
   "DIAG body_010* oculto (23–24) separado/rotulado, nunca validação. Equivalência V30 declarada na folha 01a."],
  bands("uni9_tit",2,"unificado v9 titjob")+bands("uni9_pelve",2,"unificado v9 pelve rear")+bands("uni9_diag",1,"unificado v9 DIAG")),
 ("folha_decisao_02a_maos_v14_principal_decurl_Q21_Q30.png","DECISÃO v12 — MÃOS v14: d50 decurl50 proposta da frente × o1/o0 (Q30 nova; manga B/C segue Q21a)",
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

pac=S/"pacote-decisao-v12-2026-12-14"; que=S/"decisoes-lucas-v13-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith("folha_decisao_02")]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")

def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"

master_old=(W/SRC["pacote_v11_indice"]).read_text()
indice=f"""# Pacote decisão v12 + índice mestre v5+v6+L+v8+v9+v10+v11+v12 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v12-2026-12-14/` — atualiza o pacote v11/questionário v12 com coletas posteriores/não presentes no v11: corpo unificado v9, mãos v14, panties/pele v9, squeeze v24. Originais relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`; prefixo não é hash). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido. {HIDE} Pergunta nova só onde decisão nova surgiu (Q30 d50×o1, no questionário v13); unificado v9→Q29/OH/OJ/D2/H16, mãos manga→Q21a, panties v9→Q24, squeeze v24→Q18 mapeadas sem duplicar. Peito grande/forte decidido, H16=Q19. Registro Lucas 2026-12-14 13:01: H16 “ficou bom, vamos focar nas outras frentes agora” — Q19/H16 direção APROVADA e estacionada em ajuste fino, foco/render para as outras frentes; isto NÃO presume dose final, integração nem fecho do 0.1, e não é 0.2. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado quando citado nas fontes anteriores. Parciais/restart sem RELATORIO+folha+manifesto verificáveis na hora do build NÃO incorporados como entrega: corpo-unificado-v10, maos-v15, panties-pele-v10, fluido-v25 (relatório é cópia v24), pelve-v13 (sem RELATORIO_V13), peca-pelve-v12, titjob-bracos-v5, titjob-squeeze-v25, titjob-protoV, boca-blow-v16, cabelo-depois16, barriga-umbigo-v8, nadegas-costura-v13.

## Folhas v12 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v12 sobre o mestre v11 (sem apagar o registro anterior)
- Corpo unificado v8 → v9 (folhas 01a/01b): decal refit geométrico + sulco cleft + peito grande direção H16 + farpas; checkpoint comparável, não fecha 0.1; evidência nova para **Q29** (prioridade) e OH/OJ/D2/H16 nas perguntas existentes, sem duplicar.
- Mãos v13 → v14 (folhas 02a/02b): split incl. fold + fairing auditado + garra d50 proposta; manga B/C segue **Q21a**, dose decurl nova é **Q30** (d50 não estava nas opções o0/o1 da Q21b).
- Panties/pele v8 → v9 (folha 03): offset estrutural do casaco + dose espacial/campo integral; não fecha normativo; tradeoff segue **Q24**.
- H16/Q19 (registro Lucas 2026-12-14 13:01): direção aprovada, estacionada em ajuste fino, foco/render nas outras frentes; sem presumir dose final/integração/fecho 0.1, sem 0.2.
- Squeeze v23 → v24 (folhas 04a/04b): canal superior ax-gated parcialmente fechado dentro do portão; dose/caminho seguem **Q18**.

## Índice mestre — entradas v12

### [pacote-decisao-v12-2026-12-14] CORPO UNIFICADO v9 — evidência nova para Q29/OH/OJ/D2/H16 (sem pergunta nova)
- Veredito preservado: **checkpoint comparável entregue, não fecha 0.1** (49 prints, GLB único). Avanços: decal refit geométrico (mediana à pele base 16,4/25,5/25,8→4,1/7,8/7,7 mm, ass 39,9/39,1/39,4→4,0/2,8/2,6, ride 27,4/31,1/35,9→3,8/3,8/5,1; ride rearwide menor/menos protruso, ass sem blob rosa — risco de ter enterrado demais declarado), base frontal peito um pouco maior/mais presente, rosto legível/olhos ciano sem regressão. Persistem: **peito titjob ainda NÃO lê domo grande vs V30 f_083** (aréola disco rosa grande sobre peito achatado atrás de casaco/mãos, vale linha escura vertical; campo moveu aréola mais que massa), **sulco base rearwide covinha/sombra suave, não cleft fundo vs V30 f_077**, farpas brancas nas inclinadas (amazon/cum/ride), casaco `body_010*` domina normativo (D2), mãos cruzadas sob a peça. `max_local` imagem mede mudança, não fidelidade (gate 0,30 só referência). OH provisório/OJ ao lado, dose H16 provisória não decidida, peito GRANDE/forte decidido. Relatório `scratch/corpo-unificado-v9-2026-12-14/RELATORIO.md` sha256 `{before['uni9_rel']['sha256']}`. Responder **Q29** com esta evidência; OH/OJ (Q3/Q23), D2 (Q5), H16 (Q19) não duplicadas.

### [pacote-decisao-v12-2026-12-14] DECISÃO v12 — MÃOS v14 seam/garra d50 (Q30 nova; manga Q21a)
- Veredito preservado: **ganho visível é a garra (d50 decurl50 proposta da frente); seam/faceta quase não lê no print**. Split auditado incluindo fold divide a aresta crítica (fold_len_max 22,78→16,21 mm, total fold 575,7→505,7 mm) + fairing guloso auditado; `max_local` 8/8 ≤1,7 (titjob o0 1,542/o1 1,556/d50 1,476/d65 1,447), custo blow p99 1,445→1,506 e arestas >1,5 58→94 (nenhuma >1,7). Titjob d50: dedos relaxados/separados, unhas pálidas legíveis, sem aranha do d65; d50t não ganha do d50. **Não empilhar o1/d50 sobre dict de braços** (curl braços v4 8–50° já plano; abriria demais/quebraria contato) — decurl só vale no dict titjob antigo; se OH/OJ v4 adotado, garra se julga naquela pose e proposta cai. Manga B×C dose legível (C mais curta/justa), **não decidida** (Q21a). Dedos distais finos/osseos e aresta 21,85 mm forearm×palm.04.L resíduo. Relatório `scratch/maos-v14-2026-12-14/RELATORIO.md` sha256 `{before['maos14_rel']['sha256']}`.

### [pacote-decisao-v12-2026-12-14] PANTIES/PELE v9 — evidência nova para Q24 (sem pergunta nova)
- Veredito preservado: **NÃO FECHA no normativo** — offset arredonda painéis/reduz manchas laterais rear (v8h 1512→v9a 1341/v9b 1143/v9g 1274 px) sem eliminá-las; campo integral+offset (v9c/v9f) fecha parte do clipping (bainha envolve dobra, Pdom casaco v8g −18,3→v9c +12,8/v9f +24,7 mm) mas cunha estreita, triângulo cinza sob a cunha e edge p95 casaco 4,49/4,59; dose espacial v9g/h não reproduz campo integral. Pele intacta (sulco +21,5/+33,0, edge p95 1,72/1,74), costura 0,0/0,0/0,0 mm, DIAG dois lobos+sulco rotulado. Tradeoff Q24 atualizado: cunha larga+manchas (dose-camada+offset) × bainha fechada+cunha estreita+edge alto (campo integral+offset), junto com D2 (Q5) — nenhuma presumida. Relatório `scratch/panties-pele-v9-2026-12-14/RELATORIO.md` sha256 `{before['pant9_rel']['sha256']}`.

### [pacote-decisao-v12-2026-12-14] SQUEEZE v24 — evidência nova para Q18 (sem pergunta nova)
- Veredito preservado: **canal superior parcialmente fechado dentro do portão, sem clipping** (gate duplo |x| 30–55 mm + z frontal 140–200 mm; folga D1 1,2 mm, clip 0, `max_local` ≤10 todos), indent de borda e cap oval melhores (sem C em D1); **canal ainda aberto vs V30 f083** — limite medido de fundação (fechar mais estoura `max_local` 10,66 ou pede fundação maior H14–H16), não forçado. Indent sob dedos parcial (borda lê, centro coberto), mãos dela caroços (interface braços v5/mãos v14, re-julgar sem mudar campo), perfil DIAG casaco domina. Dose 0/0,75/1,0 e caminho estático×física posterior seguem **Q18a/Q18b** — não duplicar. Relatório `scratch/titjob-squeeze-v24-2026-12-14/RELATORIO_V24.md` sha256 `{before['sq24_rel']['sha256']}`.

## Índice mestre anterior preservado integralmente (pacote v11, sha256 `{before['pacote_v11_indice']['sha256']}`)
> Abaixo, o INDICE.md do pacote v11 na íntegra, sem apagar nem reabrir (v5+v6+L+v8+v9+v10+v11). Em conflito de leitura, a entrada v12 acima é a coleta mais nova da mesma frente; decisões já julgadas seguem julgadas.

{master_old}
## Aprendizado / limites
- Pergunta nova só onde decisão nova surgiu (Q30 d50, dose ausente das opções o0/o1 da Q21b); unificado v9 (Q29/OH/OJ/D2/H16), manga (Q21a), panties v9 (Q24) e squeeze v24 (Q18) entram como evidência nova sem duplicar. Resposta parcial/fora de ordem/adiar vale; ordem não é preferência.
- Número melhor não fecha leitura: decal refit 3–8 mm e sulco segue covinha; fold_len cai e seam não lê no print; offset arredonda painel sem criar nádega; gate fecha canal sem encostar peitos — discrepância ao lado do avanço em cada folha.
- DIAG nunca vira validação por estar na mesma folha-fonte; equivalência V30 parcial/sem equivalente declarada por frente; contagem hide por padrão com `*` no cabeçalho de cada folha.
- Parcial/restart sem RELATORIO+folha+manifesto verificáveis não é entrega e não entrou (lista no cabeçalho); coleta mais nova substitui leitura, não apaga registro anterior.

## Checkpoint
Checkpoint commitável não commitado, aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v12.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V12.sha256` + `manifesto.json`. Próximo passo: Lucas responde Q30 (e Q29/Q21a/Q24/Q18 com evidência nova) parcial/fora de ordem/adiar; frentes parciais só entram quando entregarem RELATORIO+folha+manifesto. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v12",meta,"Índice mestre v5+v6+L+v8+v9+v10+v11+v12 em INDICE.md."))
json.dump({"pacote":"pacote-decisao-v12-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)

QUEST=[
 {"id":"Q30","titulo":"Mãos v14 — qual decurl no dict titjob antigo (o0, o1 decurl35, d50 decurl50, outra ou adiar)?","folha":"sheets/folha_decisao_02a_maos_v14_principal_decurl_Q21_Q30.png","relatorio":"scratch/maos-v14-2026-12-14/RELATORIO.md",
  "opcoes":{"A":"o0 original (sem decurl)","B":"o1 decurl35 (proposta anterior, preservada como dose)","C":"d50 decurl50 (proposta da frente v14, NÃO decisão)","D":"outra dose/orientação (descrever; ex. d65/d50t registrados)","E":"nenhuma / adiar"},
  "notas":["Decisão realmente nova: d50 não estava nas opções da Q21b (o0/o1/outra/adiar); Q30 substitui a escolha de dose da Q21b com as doses medidas, sem reabrir manga B/C (Q21a segue aberta com evidência v14).","Condição registrada: NÃO empilhar o1/d50 sobre dict de braços (curl já 8–50°); decurl só no dict titjob antigo — se OH/OJ v4 adotado, garra se julga naquela pose e esta proposta cai.","d50 max_local titjob 1,476 (o0 1,542, o1 1,556, d65 1,447); d65 estica/expõe unha, d50t não ganha do d50 — registro da frente, não recomendação. V30 f080 PARCIAL; idle/amazon/cum/ride/titjob sem roupa SEM equivalente direto. Hide hidden 11; DIAG hidden 21 rotulado."]},
]
for q in QUEST:
    q["folha_sha256"]=next(x["sha256"] for x in qmeta if x["arquivo"]==q["folha"])
    q["relatorio_sha256"]=next(v["sha256"] for v in before.values() if v["path"]==q["relatorio"])
SEM=[
 {"frente":"corpo unificado v9","mapeia_para":"Q29 prioridade do resíduo (+ OH/OJ Q3/Q23, D2 Q5, H16 Q19)","motivo":"mesma decisão de prioridade com evidência nova (decal refit, sulco covinha, aréola disco, farpas, D2); nenhuma pergunta nova","folhas":[x["arquivo"] for x in meta if x["arquivo"].startswith("sheets/folha_decisao_01")],"relatorio_sha256":before["uni9_rel"]["sha256"]},
 {"frente":"mãos v14 manga B/C","mapeia_para":"Q21a manga B×C","motivo":"mesma decisão, dose legível na v14 (C mais curta/justa), não decidida; só a dose decurl nova virou Q30","folhas":["sheets/folha_decisao_02a_maos_v14_principal_decurl_Q21_Q30.png","sheets/folha_decisao_02b_maos_v14_5poses_V30_DIAG_Q21_Q30.png"],"relatorio_sha256":before["maos14_rel"]["sha256"]},
 {"frente":"panties/pele v9","mapeia_para":"Q24 tradeoff casaco/clipping (atualizado: dose-camada+offset × campo integral+offset)","motivo":"mesma decisão com variantes herdeiras novas; D2 segue Q5","folhas":["sheets/folha_decisao_03_panties_v9_offset_campo_Q24.png"],"relatorio_sha256":before["pant9_rel"]["sha256"]},
 {"frente":"squeeze v24","mapeia_para":"Q18a dose 0/0,75/1,0 + Q18b caminho","motivo":"doses/caminho já perguntados; canal ax-gated é evidência nova","folhas":["sheets/folha_decisao_04a_squeeze_v24_parte1_2_Q18.png","sheets/folha_decisao_04b_squeeze_v24_parte3_4_Q18.png"],"relatorio_sha256":before["sq24_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v13 (adendo Q30) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v13-2026-12-14/`: adendo a Q1–Q29 (v8 Q1–Q15, v9 Q16–Q18, v10 Q19–Q22, v11 Q23–Q26, v12 Q27–Q29), preservadas sem reabrir nem presumir resposta. Pergunta nova só onde decisão nova surgiu: Q30 d50×o1 (mãos v14; d50 ausente das opções da Q21b). **Sem pergunta nova (evidência nova no pacote v12):** corpo unificado v9 → Q29/OH/OJ/D2/H16 · manga B/C → Q21a · panties/pele v9 → Q24 · squeeze v24 → Q18. Peito grande/forte decidido e H16=Q19 não duplicados. Registro Lucas 2026-12-14 13:01: H16 “ficou bom, vamos focar nas outras frentes agora” — Q19/H16 direção APROVADA e estacionada em ajuste fino, foco/render para as outras frentes; isto NÃO presume dose final, integração nem fecho do 0.1, e não é 0.2. Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (mesmas folhas do pacote v12 para Q30; evidências Q29/Q21a/Q24/Q18 no pacote v12). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida.

**Como responder:** `30_` — pode responder parcial, fora de ordem, ou “adiar”. (Q1–Q29 seguem nos formatos anteriores; Q29/Q21a/Q24/Q18 ganham a evidência v12 do pacote v12. Q21b dose é substituída pela Q30 com doses medidas; manga Q21a não reaberta.)

## Folhas v13
{sheet_lines(qmeta)}

"""
for q in QUEST:
    qindice+=f"## {q['id']}. {q['titulo']}\nFolha v12: `scratch/pacote-decisao-v12-2026-12-14/{q['folha']}` · sha256 `{q['folha_sha256']}`\nRelatório: `{q['relatorio']}` · sha256 `{q['relatorio_sha256']}`\n"
    for k,v in q["opcoes"].items(): qindice+=f"- **[{k}]** {v}\n"
    for n in q["notas"]: qindice+=f"- nota: {n}\n"
    qindice+="- nota: Nenhuma opção recomendada/presumida/integrada; ordem das letras não é preferência.\n"
qindice+=f"""
## Sem pergunta nova (mapeamento, evidência no pacote v12)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}. Folhas: "+ ", ".join(f"`{f}`" for f in s["folhas"])+f" · relatório sha256 `{s['relatorio_sha256']}`" for s in SEM)+f"""

## Mapa Q1–Q29 (preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça · Q10 fluido · Q11 cabelo 14e/14f · Q12 câmeras · Q13–Q15 rosto · Q16 bdose · Q17 npdose/thdose · Q18 squeeze (evidência v24 nova) · Q19 H16 (direção aprovada 2026-12-14 13:01, estacionada em ajuste fino; sem dose final/integração/fecho 0.1 presumidos) · Q20 barriga · Q21a manga B/C (evidência v14 nova; Q21b dose substituída pela Q30) · Q22 boca · Q23 braços v4 · Q24 panties (evidência v9 nova) · Q25 pelve v12 · Q26 costura v12 · Q27 udose · Q28 vdose · Q29 prioridade unificado (evidência v9 nova). Índices anteriores: pacote v11 sha256 `{before['pacote_v11_indice']['sha256']}`, questionário v12 sha256 `{before['quest_v12_indice']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q29 nem o já julgado; linguagem de proposta da frente (d50) entra rotulada como registro, não decisão. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Q30 só existe porque d50 é dose nova fora das opções da Q21b; manga, prioridade, tradeoff e squeeze seguem nas perguntas existentes com evidência nova.

## Checkpoint
Checkpoint commitável não commitado, aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v13.py` (mesmo gerador do pacote v12). JSON: `questionario.json`. Manifesto: `MANIFESTO_V13.sha256` + `manifesto.json`. Próximo passo: Lucas responde `30_` (parcial/adiar vale) e, quando quiser, Q29/Q21a/Q24/Q18 com a evidência v12. 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v13 (Q30)",qmeta,"Responder 30_ (parcial/adiar vale)."))
json.dump({"pacote":"decisoes-lucas-v13-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"adendo_de":"Q1–Q29 preservadas sem reabrir (v8 Q1–Q15, v9 Q16–Q18, v10 Q19–Q22, v11 Q23–Q26, v12 Q27–Q29); peito grande/forte decidido, H16=Q19 direção aprovada por Lucas 2026-12-14 13:01 e estacionada em ajuste fino, foco nas outras frentes, sem presumir dose final/integração/fecho 0.1, sem 0.2","como_responder":"30_ (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","sem_pergunta_nova":SEM,"perguntas":QUEST,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v13-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
shutil.copy(pathlib.Path(__file__),que/"make_decisoes_v13.py")
for out,name in [(pac,"MANIFESTO_V12.sha256"),(que,"MANIFESTO_V13.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name: lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
