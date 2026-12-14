import hashlib, json, pathlib, html, shutil
from PIL import Image, ImageDraw, ImageFont
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
HIDE="Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; DIAG separado/rotulado quando houver, nunca é validação. Contagem por padrão com `*` conforme relatório de cada frente."
H16=("Registro Lucas 2026-12-14 13:08: ao entender base repouso × titjob espremida, declarou o peito H16 “ótimo/perfeito” — "
 "**peito H16 FECHADO/perfeito, não iterar**; supersede o registro das 13:01 (“direção aprovada/estacionada em ajuste fino”). "
 "Q19 consta RESOLVIDA nesse sentido. Isto NÃO presume integração nem fecho do 0.1, e não é 0.2; foco/render nas outras frentes.")
RESSALVA=("Ressalva manifesto v12 (já registrada no v13, não escondida nem reformatada): MANIFESTO_V12 esperava make_pacote_v12.py "
 "`b7aa67debf60c5ed9cdf0a19aa63dcde46cda1ece255d642c6cf91330f63c897`; arquivo em disco "
 "`c910ce975b56fb1a351cda1dca5f6cd6bba8548c2145a35125fe7a00f382c862`, modificado após o manifesto. "
 "A cadeia v13/v14 e agora v14/v15 foi regenerada em scratch novo a partir das fontes, com manifesto conferindo integralmente — sem reformatar branco antigo como correção silenciosa.")
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
def font(sz,b=False): return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if b else ''}.ttf",sz)
# SRC + SHEETS 01-05 herdados do gerador v13 (fonte lida e hasheada; definições reutilizadas, recortes refeitos)
gen13=(S/"pacote-decisao-v13-2026-12-14/make_pacote_v13.py").read_text()
src_seg=gen13[gen13.index("SRC={"):gen13.index("\nassert sha")]
ns={}; exec(src_seg,ns); SRC=ns["SRC"]
SRC.update({
 "barr8_decisao":"scratch/barriga-umbigo-v8-2026-12-14/sheets/folha_decisao_v8.png",
 "barr8_zoom":"scratch/barriga-umbigo-v8-2026-12-14/sheets/folha_zoom_umbigo_v8.png",
 "barr8_rel":"scratch/barriga-umbigo-v8-2026-12-14/RELATORIO.md",
 "barr8_manifesto":"scratch/barriga-umbigo-v8-2026-12-14/manifesto.json",
 "sq25_p1":"scratch/titjob-squeeze-v25-2026-12-14/folha_v25_parte1.png",
 "sq25_p2":"scratch/titjob-squeeze-v25-2026-12-14/folha_v25_parte2.png",
 "sq25_p3":"scratch/titjob-squeeze-v25-2026-12-14/folha_v25_parte3.png",
 "sq25_p4":"scratch/titjob-squeeze-v25-2026-12-14/folha_v25_parte4.png",
 "sq25_p5":"scratch/titjob-squeeze-v25-2026-12-14/folha_v25_parte5.png",
 "sq25_p6":"scratch/titjob-squeeze-v25-2026-12-14/folha_v25_parte6.png",
 "sq25_p7":"scratch/titjob-squeeze-v25-2026-12-14/folha_v25_parte7.png",
 "sq25_rel":"scratch/titjob-squeeze-v25-2026-12-14/RELATORIO_V25.md",
 "sq25_manifesto":"scratch/titjob-squeeze-v25-2026-12-14/MANIFESTO_V25.txt",
 "pacote_v13_indice_snapshot":"scratch/pacote-decisao-v14-2026-12-14/fontes/INDICE_pacote_v13.md",
 "quest_v14_indice_snapshot":"scratch/pacote-decisao-v14-2026-12-14/fontes/INDICE_questionario_v14.md",
 "gerador_v13":"scratch/pacote-decisao-v13-2026-12-14/make_pacote_v13.py",
})
assert sha(W/SRC["pacote_v13_indice_snapshot"])=="f981c667a0284f1729676564dc631500e4a65413e4397fe94811a7fac3f35f41"
assert sha(W/SRC["quest_v14_indice_snapshot"])=="c1e87132cc4f2b63e06328aa60ccc61fec2675750a31006d12b23c8d347aed2a"
assert sha(W/SRC["barr8_rel"])=="8cc21d8b60abe4032859fd6478005bf87c1fa27a5daf96b4f5899c2170ebff85"
assert sha(W/SRC["barr8_decisao"])=="48c1db3641e144c73f804a2521c8d2033bf4af3a89262d3ea501fb23c1b17383"
assert sha(W/SRC["barr8_zoom"])=="4e34e369aff9d45cc03e7a2687e7be0d67bc75925cb8979c46ac792189e950b9"
assert sha(W/SRC["sq25_rel"])=="e9101d1dfe392ba5bd6f90943503635ea4e3aa7e9c7eea2fce4df1862c770713"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
def bands(key,n,label):
    h=Image.open(W/SRC[key]).height; step=(h+n-1)//n
    return [(key,i*step,min(h,(i+1)*step),f"{label} — faixa {i+1}/{n} (recorte 1:1, y {i*step}–{min(h,(i+1)*step)})") for i in range(n)]
sheets_seg=gen13[gen13.index("SHEETS=["):gen13.index("\ndef build")]
ns2={"bands":bands}; exec(sheets_seg,ns2); SHEETS=ns2["SHEETS"]
# Atualiza só o texto de cabeçalho H16 nas folhas herdadas (recortes intactos)
SHEETS=[(f,t,[s.replace("H16=Q19 direção aprovada 13:01 estacionada em ajuste fino","H16=Q19 FECHADO/perfeito (Lucas 13:08), não iterar").replace("D2 e H16 nas perguntas existentes","D2 na pergunta existente; H16 fechado") for s in subs],c) for f,t,subs,c in SHEETS]
SHEETS+=[
 ("folha_decisao_06_barriga_v8_zD_zE_Q20.png","BARRIGA/UMBIGO v8 — vale/cintura convexo, círculo titjob eliminado, fenda menor/clara (Q20; dose zD×zE aberta)",
  ["Queda vale 14,5→10,9 mm zD / 14,0→9,0 zE; pinça 24,5→20,9 / 23,1→18,1; círculo titjob eliminado; umbigo px escuros −59%/−53%; peito disp 0, pelve disp 0. Nenhuma dose presumida.",
   "Ressalvas: zE cintura mais larga que costela (−2,2 mm), zD déficit de corda 2,0 mm, BLEND risco de ordenação, perfil normativo limite D2. V30 base SEM equivalente direto; titjob f_083 parcial (umbigo não visível). Hide 13–14 ocultos, 0 body_010; DIAG 23–24 rotulado."],
  bands("barr8_decisao",4,"barriga v8 decisão yD×zD×yE×zE×V30")+bands("barr8_zoom",1,"barriga v8 zoom umbigo")),
 ("folha_decisao_07a_squeeze_v25_parte1_3_Q18.png","SQUEEZE v25 (partes 1–3) — gates z largos fecham mais sem clipar; canal ainda aberto (Q18)",
  ["max_local ≤10 em todos (D1 9,23), folga ≥1,0 mm, clip 0; canal superior ainda aberto vs V30 f083 — limite de fundação, dose 0/0,75/1,0 e caminho seguem Q18, sem pergunta nova.",
   "V30 só f083 PARCIAL (mãos dela, sem squeeze dele); perfil/close SEM equivalente direto. Hide dress_001*+panties_001* 11 nós, body_010* visível; perfil DIAG rotulado."],
  bands("sq25_p1",1,"squeeze v25 parte1")+bands("sq25_p2",1,"squeeze v25 parte2")+bands("sq25_p3",1,"squeeze v25 parte3")),
 ("folha_decisao_07b_squeeze_v25_parte4_7_Q18.png","SQUEEZE v25 (partes 4–7) — indent/cap melhores; cap disco pálido frontal, mãos dela caroço (Q18)",
  ["Indent centro/bordas mais legível, cap sem entalhe duro mas ainda disco pálido de frente; caroço central é interface braços/mãos — re-julgar quando fecharem, sem mudar o campo.",
   "Equivalência V30 PARCIAL declarada na folha 07a. DIAG rotulado, nunca validação."],
  bands("sq25_p4",1,"squeeze v25 parte4")+bands("sq25_p5",1,"squeeze v25 parte5")+bands("sq25_p6",1,"squeeze v25 parte6")+bands("sq25_p7",1,"squeeze v25 parte7")),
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
pac=S/"pacote-decisao-v14-2026-12-14"; que=S/"decisoes-lucas-v15-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_06","folha_decisao_07"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"
PARCIAIS=("corpo-unificado-v10 (folhas, sem RELATORIO/manifesto), maos-v15, panties-pele-v10, fluido-v25 (só RELATORIO_V24_COPIA), "
 "pelve-v13 (sem RELATORIO_V13), peca-pelve-v12 (só REPORT_V11), titjob-protoV (só RELATORIO_U), boca-blow-v16, cabelo-depois16, "
 "nadegas-costura-v13, saia-v5, barriga-umbigo-v9, titjob-bracos-v6 (só RELATORIO_v5_ref), tM (sem trio localizável no re-scan)")
master_old=(W/SRC["pacote_v13_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v14 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v14-2026-12-14/` com checkpoint automático (biblioteca `infra-checkpoint-frentes-2026-12-14/`; `front.json`=spec de checkpoint, brief=`BRIEF.json`) — regenera a cadeia do pacote v13/questionário v14 a partir das fontes (folhas 01–05 recortadas de novo, 1:1) e incorpora a coleta completa entregue até o build com RELATORIO+folha+manifesto verificáveis: **barriga/umbigo v8** (folha 06; manifesto da frente 216/216 íntegro) e, do re-scan somente leitura, **squeeze v25** (folhas 07a/07b; MANIFESTO_V25 10/10 OK). {H16} {RESSALVA} Originais relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`; prefixo não é hash). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido. {HIDE} **Nenhuma pergunta nova** (sem Q32): barriga v8 dose zD×zE/D2 → **Q20** existente (herdeiras yD/yE já perguntadas; BLEND/perfil-D2 são ressalvas dentro da mesma decisão), squeeze v25 dose/caminho → **Q18** existente; Q19 resolvida pelo fecho H16 13:08; Q31 braços v5 segue aberta. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado quando citado nas fontes anteriores. Parciais/restart sem RELATORIO+folha+manifesto verificáveis na hora do build NÃO incorporados como entrega, sem presumir veredito: {PARCIAIS}. Infra aplicável registrada sem pergunta de corpo: checkpoint por frente adotado nesta frente (integração/ponte-watchdog/medicao com DONE/relatório próprios; folha-veredito-id parcial).

## Folhas v14 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v14 sobre o mestre v13 (sem apagar o registro anterior)
- **Peito H16 FECHADO/perfeito (Lucas 2026-12-14 13:08)** — supersede 13:01; Q19 resolvida; não iterar no peito, foco/render nas outras frentes; sem presumir integração/fecho 0.1, sem 0.2.
- Barriga/umbigo v7 → v8 (folha 06): vale/cintura convexo + círculo titjob eliminado + fenda menor/clara; dose zD×zE e D2 seguem **Q20/Q5**, sem duplicar.
- Squeeze v24 → v25 (folhas 07a/07b): gates z largos, canal fecha mais sem clipar dentro do `max_local`; canal ainda aberto = limite de fundação; dose/caminho seguem **Q18**.
- Cadeia regenerada: folhas 01–05 refeitas das mesmas fontes do v13 (recortes reverificados), mestre v13 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`.

## Índice mestre — entradas v14

### [pacote-decisao-v14-2026-12-14] H16/Q19 — FECHADO/perfeito (Lucas 2026-12-14 13:08, registro, sem reabrir)
- {H16} A leitura que fechou: base em repouso × titjob espremida são estados diferentes do mesmo peito grande — a forma estática não se “despreme” pelo repouso. Peito não é mais frente de iteração; o que resta dele é integração/unificação pelas outras frentes e o julgamento final no print/S25. 0.1 só fecha no print julgado + S25.

### [pacote-decisao-v14-2026-12-14] BARRIGA/UMBIGO v8 — evidência nova para Q20 (sem pergunta nova)
- Veredito preservado: **vale/cintura convexo, círculo titjob eliminado no print, fenda menor/clara** — queda do vale 14,5→10,9 mm (zD) / 14,0→9,0 (zE), pinça 24,5→20,9 / 23,1→18,1, mínimo local eliminado, px escuros do umbigo −59% (zD) / −53% (zE), peito disp 0 e pelve disp 0, pontinho fechado. Ressalvas declaradas: zE cintura mais larga que a costela (−2,2 mm, dose forte no limite do reto), zD déficit de corda 2,0 mm (convexo suave, não cilindro), material BLEND do patch = risco de ordenação a conferir na integração/S25, perfil normativo ~0,002–0,003 = limite D2 (ganho de perfil medido no DIAG/bellyside), não empilhado no unificado v9 nem com pelve v13 (re-medir na unificação). Dose zD×zE×nenhuma/reautorar segue **Q20**; D2=Q5. V30 base sem equivalente direto; titjob f_083 parcial (umbigo não visível). Hide 13–14 ocultos, 0 `body_010`; DIAG 23–24 rotulado. Relatório `scratch/barriga-umbigo-v8-2026-12-14/RELATORIO.md` sha256 `{before['barr8_rel']['sha256']}`; manifesto da frente `scratch/barriga-umbigo-v8-2026-12-14/manifesto.json` sha256 `{before['barr8_manifesto']['sha256']}` (216/216 íntegro conferido no build).

### [pacote-decisao-v14-2026-12-14] SQUEEZE v25 — evidência nova para Q18 (sem pergunta nova)
- Veredito preservado: **gates z largos fecham mais o canal sem clipar e dentro do portão, mas o canal superior ainda lê aberto vs V30 f083** — `max_local` ≤10 em todos (D1 9,23; ciclo f0 9,99), folga ≥1,0 mm, clipping 0; causa-raiz do pico v24 era o gate z íngreme, não a almofada. Cap sem entalhe duro, ainda disco pálido frontal; indent sob dedos mais legível; mãos dela caroço central (interface braços/mãos, re-julgar quando fecharem). Fechar total exige fundação maior coordenada (limite declarado; base v24, não H16/unificado). Dose 0/0,75/1,0 e caminho seguem **Q18**. V30 f083 PARCIAL; perfil/close sem equivalente direto. Hide 11 nós, `body_010*` visível; perfil DIAG rotulado. Relatório `scratch/titjob-squeeze-v25-2026-12-14/RELATORIO_V25.md` sha256 `{before['sq25_rel']['sha256']}`; manifesto `scratch/titjob-squeeze-v25-2026-12-14/MANIFESTO_V25.txt` sha256 `{before['sq25_manifesto']['sha256']}` (10/10 OK conferido no build).

## Índice mestre anterior preservado integralmente (pacote v13, sha256 `{before['pacote_v13_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v13 na íntegra (snapshot em `fontes/INDICE_pacote_v13.md`, hash conferido), sem apagar nem reabrir (v5+v6+L+v8+v9+v10+v11+v12+v13). Em conflito de leitura, as entradas v14 acima são a coleta mais nova; em particular o registro H16 13:01 do texto v13 está **superseded** pelo fecho das 13:08 acima, e barriga v7/squeeze v24 ganham a evidência v8/v25 sem apagar o anterior.

{master_old}
## Aprendizado / limites
- Fecho por entendimento de estado (repouso × espremida) vale mais que dose nova: H16 fechou quando a leitura certa apareceu, não com mais iteração — registrar supersessão sem apagar o 13:01 preserva a trilha.
- Pergunta nova só onde decisão nova surgiu: zD/zE são herdeiras medidas da mesma dose Q20 e v25 é a mesma dose/caminho Q18 com campo melhor — evidência nova não é pergunta nova (sem Q32). Resposta parcial/fora de ordem/adiar vale; ordem não é preferência.
- Número dentro do portão não fecha leitura: squeeze v25 passa `max_local`/clip e o canal ainda lê aberto (fundação); barriga v8 elimina o círculo e o perfil normativo segue refém do casaco (D2).
- Checkpoint automático adotado: estado vivo (`checkpoint.json`/`DONE`/`eventos.jsonl`/`.lock`) fica fora do manifesto sha256 por mudar a cada retomada — declarado aqui e no CHECKPOINT.md, não escondido; todo o resto confere integralmente.
- DIAG nunca vira validação; equivalência V30 parcial/sem equivalente declarada por frente; parcial sem trio verificável não é entrega (lista no cabeçalho).

## Checkpoint
Checkpoint automático ativo (`front.json`+`checkpoint.json`+`DONE` nos dois diretórios; brief em `BRIEF.json`, relato em `CHECKPOINT.md`/`JULGAMENTO.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v14.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V14.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado acima). Próximo passo: Lucas responde Q20/Q18 com a evidência v8/v25 e Q31/Q30/Q29/Q21a/Q24 quando quiser (parcial/adiar vale); peito H16 não itera mais. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v14",meta,"Índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14 em INDICE.md. Peito H16 fechado/perfeito (Lucas 13:08)."))
json.dump({"pacote":"pacote-decisao-v14-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"h16_fecho_lucas_2026_12_14_1308":H16,"ressalva_manifesto_v12":RESSALVA,"parciais_nao_incorporados":PARCIAIS,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
SEM=[
 {"frente":"H16/Q19 fecho Lucas 2026-12-14 13:08","mapeia_para":"Q19 RESOLVIDA — peito fechado/perfeito, não iterar","motivo":"supersede 13:01 direção aprovada/estacionada; sem presumir integração/fecho 0.1, sem pergunta nova, sem reabrir","folhas":[],"relatorio_sha256":None},
 {"frente":"barriga/umbigo v8 zD×zE","mapeia_para":"Q20 dose barriga (+ D2 Q5)","motivo":"herdeiras medidas yD/yE da mesma decisão já perguntada; ressalvas BLEND/perfil-D2 dentro da Q20, sem duplicar","folhas":["sheets/folha_decisao_06_barriga_v8_zD_zE_Q20.png"],"relatorio_sha256":before["barr8_rel"]["sha256"]},
 {"frente":"squeeze v25 gates z largos","mapeia_para":"Q18a dose 0/0,75/1,0 + Q18b caminho","motivo":"mesma dose/caminho já perguntados, campo melhor medido; canal ainda aberto é limite de fundação registrado","folhas":["sheets/folha_decisao_07a_squeeze_v25_parte1_3_Q18.png","sheets/folha_decisao_07b_squeeze_v25_parte4_7_Q18.png"],"relatorio_sha256":before["sq25_rel"]["sha256"]},
 {"frente":"braços titjob v5/v5b","mapeia_para":"Q31 (aberta, evidência no pacote v14 folha 05)","motivo":"preservada sem reabrir; braços v6 parcial sem trio, não incorporado","folhas":[],"relatorio_sha256":before["bracos5_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v15 (adendo evidência Q20/Q18 + Q19 resolvida; sem pergunta nova) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v15-2026-12-14/` com checkpoint automático (`front.json`=spec, brief=`BRIEF.json`): adendo a Q1–Q31 (v8 Q1–Q15, v9 Q16–Q18, v10 Q19–Q22, v11 Q23–Q26, v12 Q27–Q29, v13 Q30, v14 Q31), preservadas sem reabrir nem presumir resposta. **Sem pergunta nova (sem Q32)** — nenhuma decisão realmente nova surgiu: barriga v8 → Q20, squeeze v25 → Q18. {H16} {RESSALVA} Folhas legíveis quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (folhas 06/07a/07b do pacote v14). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida. Parciais sem trio verificável não incorporados, sem presumir veredito: {PARCIAIS}.

**Como responder:** nos formatos já abertos — ex. `20_` (dose barriga zD/zE/nenhuma/reautorar), `18_` (dose/caminho squeeze), `31_` (braços v5) — pode responder parcial, fora de ordem, ou “adiar”. Q19 não precisa mais de resposta: resolvida pelo fecho H16 das 13:08.

## Folhas v15
{sheet_lines(qmeta)}

## Sem pergunta nova (mapeamento, evidência no pacote v14)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+((" Folhas: "+", ".join(f"`{f}`" for f in s["folhas"])) if s["folhas"] else "")+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q31 (preservadas, sem reabrir)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça · Q10 fluido · Q11 cabelo 14e/14f · Q12 câmeras · Q13–Q15 rosto · Q16 bdose · Q17 npdose/thdose · Q18 squeeze (evidência v25) · Q19 H16 **RESOLVIDA — peito fechado/perfeito (Lucas 2026-12-14 13:08), não iterar; sem presumir integração/fecho 0.1** · Q20 barriga (evidência v8 zD×zE) · Q21a manga B/C (Q21b dose substituída pela Q30) · Q22 boca · Q23 braços v4/v5 antecipada (direção substituída pela Q31) · Q24 panties (evidência v9) · Q25 pelve v12 · Q26 costura v12 · Q27 udose · Q28 vdose · Q29 prioridade unificado (evidência v9) · Q30 decurl d50 · Q31 braços v5/v5b. Índices anteriores: pacote v13 sha256 `{before['pacote_v13_indice_snapshot']['sha256']}`, questionário v14 sha256 `{before['quest_v14_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q31 nem o já julgado; Q19 resolvida é registro de fecho, não dose final/integração. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Sem Q32 porque zD/zE (Q20) e campo v25 (Q18) são evidência nova da mesma decisão — pergunta nova só com decisão realmente nova.

## Checkpoint
Checkpoint automático ativo (`front.json`+`checkpoint.json`+`DONE`; brief `BRIEF.json`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v15.py` (mesmo gerador do pacote v14). JSON: `questionario.json`. Manifesto: `MANIFESTO_V15.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado). Próximo passo: Lucas responde `20_`/`18_`/`31_` quando quiser (parcial/adiar vale). 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v15 (evidência Q20/Q18, Q19 resolvida)",qmeta,"Responder 20_/18_/31_ (parcial/adiar vale). Sem pergunta nova."))
json.dump({"pacote":"decisoes-lucas-v15-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"h16_fecho_lucas_2026_12_14_1308":H16,"ressalva_manifesto_v12":RESSALVA,"adendo_de":"Q1–Q31 preservadas sem reabrir; Q19 RESOLVIDA (peito H16 fechado/perfeito, Lucas 2026-12-14 13:08, não iterar, sem presumir integração/fecho 0.1); sem pergunta nova/Q32","como_responder":"20_/18_/31_ etc. (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","perguntas_novas":[],"sem_pergunta_nova":SEM,"parciais_nao_incorporados":PARCIAIS,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v15-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"h16_fecho_lucas_2026_12_14_1308":H16,"ressalva_manifesto_v12":RESSALVA,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
src=pathlib.Path(__file__).resolve(); dst=(que/"make_decisoes_v15.py").resolve()
if src!=dst: shutil.copy(src,dst)
if (pac/"verificar.py").exists(): shutil.copy(pac/"verificar.py",que/"verificar.py")
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
for out,name in [(pac,"MANIFESTO_V14.sha256"),(que,"MANIFESTO_V15.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
            lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos (estado vivo checkpoint fora, declarado)")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
