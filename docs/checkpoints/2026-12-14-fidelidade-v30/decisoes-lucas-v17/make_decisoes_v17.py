import hashlib, json, pathlib, html, shutil
from PIL import Image, ImageDraw, ImageFont
W=pathlib.Path.home()/"workspace"; S=W/"scratch"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
HIDE="Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; DIAG separado/rotulado quando houver, nunca é validação. Contagem por padrão com `*` conforme relatório de cada frente."
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
def font(sz,b=False): return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if b else ''}.ttf",sz)
# SRC+SHEETS 01-17 herdados do gerador v15 (definições reutilizadas, recortes refeitos 1:1; prefixo sem escrita)
gen15=(S/"pacote-decisao-v15-2026-12-14/make_pacote_v15.py").read_text()
ns={}
exec(gen15[:gen15.index("\ndef build")],ns)
SRC=ns["SRC"]; SHEETS=ns["SHEETS"]; bands=ns["bands"]
SRC.update({
 "pacote_v15_indice_snapshot":"scratch/pacote-decisao-v16-2026-12-14/fontes/INDICE_pacote_v15.md",
 "quest_v16_indice_snapshot":"scratch/pacote-decisao-v16-2026-12-14/fontes/INDICE_questionario_v16.md",
 "squeeze26_grade":"scratch/titjob-squeeze-v26-2026-12-14/folha_v26_V30f080f083_v25antes_v26depois_grade.png",
 "squeeze26_parte1":"scratch/titjob-squeeze-v26-2026-12-14/folha_v26_parte1.png",
 "squeeze26_rel":"scratch/titjob-squeeze-v26-2026-12-14/RELATORIO_V26.md",
 "infra1j_rel":"scratch/infra-checkpoint-adocao-v3-1j-2026-12-14/RELATORIO.md",
 "infra1k_rel":"scratch/infra-checkpoint-decisao-destino-1k-2026-12-14/RELATORIO.md",
 "infra1l_rel":"scratch/infra-checkpoint-ensaio-destino-1l-2026-12-14/RELATORIO.md",
 "slot2d_rel":"scratch/infra-render-slot-exclusivo-2026-12-14/RELATORIO.md",
 "slot2e_rel":"scratch/infra-render-slot-adocao-2e-2026-12-14/RELATORIO.md",
 "slot2f_rel":"scratch/infra-render-slot-ensaio-2f-2026-12-14/RELATORIO.md",
})
assert sha(W/SRC["pacote_v15_indice_snapshot"])=="5967381f62c59b4b7bc041e8b585711f4504854e2331234299ac1b15d910bce2"
assert sha(W/SRC["quest_v16_indice_snapshot"])=="d22f39079fe5cd982488dfd8fad7c87b19ed28cec8fbfe7c7226150208e94cc5"
before={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
SHEETS=SHEETS+[
 ("folha_decisao_18_squeeze_v26_Q18.png","SQUEEZE v26 — feathering tanh recupera margem f0, canal superior fecha, cap oval spot; topo ainda V, dose Q18 aberta",
  ["max_local ≤10 todos (f0 9,67 margem 0,33), clipping 0; canal superior fecha, cap oval sem disco. NÃO fecha: topo em V, cap alvo, caroço mãos dela. H16 não iterado; Q18 aberta.",
   "V30 f080/f083 equiv PARCIAL declarado na folha-fonte; perfil DIAG sem equivalente direto. Hide dress_001*+panties_001* 11, body_010* nunca escondido."],
  bands("squeeze26_grade",3,"squeeze v26 V30 f080/f083 v25 antes v26 depois grade")+bands("squeeze26_parte1",1,"squeeze v26 parte1")),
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
pac=S/"pacote-decisao-v16-2026-12-14"; que=S/"decisoes-lucas-v17-2026-12-14"
meta,total,ok=build(pac,SHEETS)
QSHEETS=[s for s in SHEETS if s[0].startswith("folha_decisao_18")]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":v,"sha256":sha(W/v)} for k,v in SRC.items()}
assert before==after
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
def sheet_lines(m):
    return "\n".join(f"- `{x['arquivo']}` ({x['tamanho'][0]}×{x['tamanho'][1]}) — {x['titulo']}. sha256 `{x['sha256']}` · recortes {sum(r['pixel_identico'] for r in x['recortes'])}/{len(x['recortes'])} pixel-idênticos" for x in m)
def index_html(title,m,extra):
    figs="\n".join(f"<figure><figcaption>{html.escape(x['titulo'])}<br><code>{x['arquivo']} · sha256 {x['sha256']}</code></figcaption><img src='{x['arquivo']}' alt='{html.escape(x['titulo'])}'></figure>" for x in m)
    return f"<!doctype html><html lang='pt-BR'><meta charset='utf-8'><title>{title} — Hibana 0.0.10</title><style>body{{background:#18181c;color:#eee;font-family:sans-serif;margin:20px}}img{{width:100%;height:auto}}figure{{margin:0 0 40px}}figcaption{{margin:8px 0}}</style><h1>{title} — Hibana 0.0.10</h1><p>{CLAUSE}</p><p>{extra} Uma folha por vez em largura total; abrir em tamanho real para julgar. Nenhuma dose/caminho presumido; resposta parcial/adiar vale.</p>{figs}\n"
PRIO=("Prioridades Lucas: **perna/braços/mãos/rosto/círculo** (13:29 perna/braços/mãos/rosto + 13:45 círculo preto na barriga titjob). "
 "**Círculo: causa DESCONHECIDA** — frente `circulo-preto-barriga-titjob` sem RELATORIO/manifesto/DONE na hora do build, só diagnóstico offline/crop parcial; nenhuma causa/dose presumida, o “círculo eliminado” da barriga v8 (folha 06/Q20) NÃO fecha o defeito que ele viu. "
 "**H16 perfeito/fechado (13:08), Q19 fechada/resolvida** — peito não iterado. **tL rejeitado 13:29, volta ao pré-tL; vestido ok** — Q4/Q16/Q17 dose tL sem objeto.")
COLETA=("squeeze v26 (folha 18, manifesto 17/17), infra checkpoint 1j adoção v3 (15/15), 1k decisão destino (15/15), 1l ensaio destino (15/15), "
 "slot render 2d exclusivo (16/16), 2e adoção offline (17/17), 2f ensaio adoção (17/17); pelve v13 já incorporada no v15 (folha 11, 101/101, Q25) sem duplicar")
PARCIAIS=("circulo-preto-barriga-titjob (causa desconhecida, sem RELATORIO/manifesto/DONE), titjob-squeeze-v27, barriga-umbigo-v9, titjob-bracos-v6 (só RELATORIO_v5_ref), "
 "corpo-unificado-v11, panties-pele-v11, fluido-v26 (só RELATORIO_V25_COPIA), saia-v6, cabelo-depois17, rosto-prioridade, perna-titjob-prioridade, perna-titjob-aplicacao, "
 "nadegas-costura-v13, titjob-protoW, boca-blow-v17, maos-v16, pelve-v14, peca-pelve-v13 (só RELATORIO_V12), infra-checkpoint-auditoria-1m, infra-folha-veredito-id-3c, infra-render-slot-rollback-fencing-2g (RELATORIO sem manifesto/DONE), tM (sem trio localizável)")
master_old=(W/SRC["pacote_v15_indice_snapshot"]).read_text()
indice=f"""# Pacote decisão v16 + índice mestre v5+v6+L+v8+v9+v10+v11+v12+v13+v14+v15+v16 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> Scratch novo `pacote-decisao-v16-2026-12-14/` nascido pelo kit checkpoint v3 (`gerar_frente/3`, biblioteca única via PYTHONPATH, `--validar --estrito` ok nos dois diretórios; `front.json`=spec, brief=`BRIEF.json`) — regenera folhas 01–17 do pacote v15 a partir das fontes (recortes 1:1 refeitos) e incorpora a coleta completa entregue até o build com RELATORIO+folha/manifesto verificáveis por trio/hash: {COLETA}. {PRIO} Originais relidos antes de reutilizar; hashes integrais conferidos com arquivo (antes=depois em `manifesto.json`; prefixo não é hash). Folhas legíveis com quadros maiores: recortes 1:1 em faixas de largura integral das folhas-fonte, **sem resize/interpolação/recolorir**, rótulos fora do recorte; verificação pixel a pixel **{ok}/{total} recortes idênticos**. Sem render/Godot/commit/push/integração; nenhuma dose/caminho recomendado/presumido. {HIDE} **Nenhuma pergunta nova** — squeeze v26→Q18 (dose já perguntada), infra 1j/1k/1l e slot 2d/2e/2f sem pergunta de corpo, círculo causa desconhecida→Q20 ressalva viva, pelve v13 já estava no v15→Q25. Q1–Q32 preservadas; Q33 só se decisão realmente nova surgir. Coletas são bases/frentes diferentes, não um corpo único integrado. Versão 0.0.10; 1.4.10 só caminho/antigo rotulado nas fontes anteriores. Parciais/restart sem trio verificável na hora do build NÃO incorporados como entrega, sem presumir veredito/drain: {PARCIAIS}.

## Folhas v16 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)
{sheet_lines(meta)}

## Atualizações v16 sobre o mestre v15 (sem apagar o registro anterior)
- **Prioridades perna/braços/mãos/rosto/círculo; círculo causa desconhecida** — ressalva viva sobre folha 06/Q20; frente própria parcial sem trio, sem presumir causa/dose.
- **H16 perfeito, Q19 fechada; tL rejeitado/pré-tL, vestido ok** — nada disso reabre; squeeze v26 não itera o peito H16.
- Squeeze v25→v26 (18, Q18), infra checkpoint 1i→1j→1k→1l, slot 2c parcial→2d/2e/2f completos (fila ainda NÃO declarada único caminho); pelve v13 já no v15.
- Cadeia regenerada: folhas 01–17 refeitas das mesmas fontes do v15 (recortes reverificados), mestre v15 preservado integralmente abaixo a partir de snapshot hasheado em `fontes/`.

## Índice mestre — entradas v16

### [pacote-decisao-v16-2026-12-14] Prioridades Lucas + círculo causa desconhecida (registro, sem reabrir o julgado)
- {PRIO}
- Efeito nas perguntas: Q19 resolvida (H16); Q4/Q16/Q17 dose tL sem objeto pela rejeição; Q20 com ressalva do círculo de causa desconhecida; Q29 prioridade reordenada (perna/braços/mãos/rosto/círculo primeiro); nenhuma Q33 — nenhuma decisão nova nesta coleta.

### [pacote-decisao-v16-2026-12-14] SQUEEZE v26 — evidência nova para Q18 (sem pergunta nova)
- Veredito preservado: **melhor variante segura dentro do portão sobre base explícita, não fechamento total** — feathering tanh 60→80mm (close/udx) + indent tanh 40→55/gate z 120–210 recupera a margem do pico f0 (9,99 margem 0,01 → 9,67 margem 0,33; causa era flip tanh na aresta longa de 69,9mm cruzando o centro), canal superior mais fechado (min|x| OFF 59,2→D1 13,8mm), cap oval vertical Rx19/Ry21,5mm com bandas spot t06/t10 sem disco pálido, `max_local` ≤10 em todos (OFF 9,41, CONTACT 9,08, D0/D0,75 7,93, D1 9,41, f025/f075 8,44, f05 5,31), clipping 0, folga ≥1,0mm. NÃO fecha: topo do canal ainda em V vs V30 f080/f083 (limite de fundação/rebase), cap ainda alvo concêntrico de borda definida (tdose aberta), caroço das mãos dela (interface braços v6 sem relatório final + punho/palma mãos v15 ratio 2,931), casaco domina perfil DIAG. Sem GLB coordenado H16+titjob V+unificado no disco — receita de campo re-medível, rebase aguarda GLB coordenado. Dose segue **Q18**, não decidida/presumida; H16 não iterado. V30 f080/f083 equivalência PARCIAL declarada na folha-fonte (mãos dela sem squeeze dele/close torso); perfil DIAG rotulado sem equivalente direto. Hide `dress_001*`+`panties_001*` 11 ocultos, `body_010*` nunca escondido. Relatório `scratch/titjob-squeeze-v26-2026-12-14/RELATORIO_V26.md` sha256 `{before['squeeze26_rel']['sha256']}`; manifesto 17/17 OK conferido no build.

### [pacote-decisao-v16-2026-12-14] INFRA checkpoint 1j/1k/1l completas (sem pergunta de corpo)
- **1j adoção v3** (manifesto 15/15): adoção válida 30→37 (+7), validador v3 37/37, marcador v3 7/7 nas adoções novas desde 1i, sem mudança alheia na janela; destino `tools/checkpoint_frentes/` pendente, nada integrado. Relatório sha256 `{before['infra1j_rel']['sha256']}`.
- **1k decisão destino** (15/15): adoção 37→41, validador 41/41, pacote de decisão executável do destino entregue sem integrar; mudança alheia nomeada (fluido-v26 checkpoint vivo) — `provado_sem_mudanca_alheia: false` declarado. Relatório sha256 `{before['infra1k_rel']['sha256']}`.
- **1l ensaio destino** (15/15): adoção 41→43, validador 43/43, ensaio descartável da receita D1–D7 com folha **simulada** (não é decisão nem autoriza executar); destino segue pendente da folha real. Relatório sha256 `{before['infra1l_rel']['sha256']}`.
- Esta frente e o questionário v17 nasceram pelo kit v3 com biblioteca única e `--validar --estrito` ok.

### [pacote-decisao-v16-2026-12-14] SLOT render 2d/2e/2f completos (sem pergunta de corpo; fila NÃO é único caminho)
- **2d slot exclusivo** (manifesto 16/16; herda a 2c parcial do v15 e fecha o trio): mecanismo projetado e provado em simulação determinística (lease/fencing token monotônico, drenagem cooperativa, critério intacto 0 estrangeiro + load1<2 em 2 checagens ≥10s, tetos drenagem ≤180s/fila ≤600s/exclusivo ≤300s); partida NÃO medida, nenhum Godot/frente viva tocado, **fila NÃO declarada único caminho**. Relatório sha256 `{before['slot2d_rel']['sha256']}`.
- **2e adoção offline** (17/17): gate cliente fail-closed + ponte fila/watchdog simulados, testes 10/10, estresse 20.000 eventos 0 violações; adoção real/cordão real/partida medida pendentes da decisão do coordenador. Relatório sha256 `{before['slot2e_rel']['sha256']}`.
- **2f ensaio adoção** (17/17): ensaio determinístico 9 cenários testes 15/15, auditoria adoção nas vivas 0/20 e store real inexistente — **cordão real agora é NO-GO**, primeiro a rodada de ack; achado ROLLBACK não fenceia o dono vira pré-condição, não conserto silencioso. Relatório sha256 `{before['slot2f_rel']['sha256']}`.

## Índice mestre anterior preservado integralmente (pacote v15, sha256 `{before['pacote_v15_indice_snapshot']['sha256']}`)
> Abaixo, o INDICE.md do pacote v15 na íntegra (snapshot em `fontes/INDICE_pacote_v15.md`, hash conferido), sem apagar nem reabrir. Em conflito de leitura, as entradas v16 acima são a coleta mais nova; em particular: squeeze v25 do mestre anterior ganha a evidência v26 (Q18), a 2c parcial vira 2d/2e/2f completos sem declarar fila único caminho, e o círculo preto segue de causa desconhecida sobre a folha 06/Q20.

{master_old}
## Aprendizado / limites
- Coleta completa ≠ decisão nova: squeeze v26 e infra/slot são evidência/registro de decisões já perguntadas ou sem pergunta de corpo — Q33 não nasce sem decisão realmente nova, e Q1–Q32 ficam preservadas sem reabrir.
- Círculo de causa desconhecida se registra como desconhecido: parcial sem trio não vira causa/dose presumida, e o defeito que o Lucas viu vale mais que o “eliminado” medido antes.
- Simulação provada não é adoção real: slot 2d/2e/2f provam o mecanismo offline e declaram NO-GO do cordão real (0/20 adoção) — fila não vira único caminho por relatório.
- Checkpoint kit v3 no nascimento (biblioteca única, `--estrito` ok) sem copiar/forkar a biblioteca; estado vivo (`checkpoint.json`/`DONE`/`eventos.jsonl`/`.lock`) fora do manifesto sha256 por mudar a cada retomada — declarado, não escondido.
- DIAG nunca vira validação; equivalência V30 parcial/sem equivalente declarada por frente; parcial sem trio verificável não é entrega (lista no cabeçalho), sem presumir drain.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE` nos dois diretórios; brief em `BRIEF.json`, julgamento em `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados; nenhum git/render/Godot/integração nesta frente. Gerador: `make_pacote_v16.py` (regenera folhas+índices+manifestos dos dois diretórios e reverifica recortes/hashes das fontes). Manifesto verificável: `MANIFESTO_V16.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado acima). Próximo passo: Lucas responde `32_`/`20_`/`18_`/`31_` quando quiser (parcial/adiar vale), prioridades perna/braços/mãos/rosto/círculo seguem nas frentes próprias. 0.1 só fecha no print julgado pelo Lucas + S25; não passar ao 0.2.
"""
(pac/"INDICE.md").write_text(indice)
(pac/"index.html").write_text(index_html("Pacote decisão v16",meta,"Índice mestre até v16 em INDICE.md. Prioridades perna/braços/mãos/rosto/círculo (causa desconhecida); H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok; squeeze v26 Q18, infra 1j/1k/1l, slot 2d/2e/2f; nenhuma pergunta nova."))
json.dump({"pacote":"pacote-decisao-v16-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"prioridades_e_registros":PRIO,"coleta":COLETA,"parciais_nao_incorporados":PARCIAIS,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
SEM=[
 {"frente":"Prioridades perna/braços/mãos/rosto/círculo; círculo causa desconhecida","mapeia_para":"Q20 ressalva viva + Q29 reordenada","motivo":"frente circulo-preto sem trio no build; causa/dose não presumidas","folhas":[],"relatorio_sha256":None},
 {"frente":"H16 perfeito Q19 fechada; tL rejeitado/pré-tL, vestido ok","mapeia_para":"Q19 resolvida; Q4/Q16/Q17 dose tL sem objeto","motivo":"julgamento registrado, sem reabrir","folhas":[],"relatorio_sha256":None},
 {"frente":"squeeze v26 feathering/cap oval","mapeia_para":"Q18","motivo":"dose já perguntada, evidência nova; não decidida/presumida","folhas":["sheets/folha_decisao_18_squeeze_v26_Q18.png"],"relatorio_sha256":before["squeeze26_rel"]["sha256"]},
 {"frente":"pelve v13 (já no pacote v15)","mapeia_para":"Q25","motivo":"já incorporada folha 11, sem duplicar","folhas":[],"relatorio_sha256":before["pelve13_rel"]["sha256"]},
 {"frente":"infra checkpoint 1j/1k/1l","mapeia_para":"sem pergunta de corpo","motivo":"registro verificável por trio/hash; destino pendente, nada integrado","folhas":[],"relatorio_sha256":before["infra1l_rel"]["sha256"]},
 {"frente":"slot render 2d/2e/2f","mapeia_para":"sem pergunta de corpo","motivo":"mecanismo simulado provado, cordão real NO-GO, fila não é único caminho","folhas":[],"relatorio_sha256":before["slot2f_rel"]["sha256"]},
]
qindice=f"""# Questionário decisão Lucas v17 (nenhuma pergunta nova; Q1–Q32 preservadas, squeeze v26→Q18) — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)

{CLAUSE}

> {HIDE} Scratch novo `decisoes-lucas-v17-2026-12-14/` nascido pelo kit checkpoint v3 (biblioteca única, `--validar --estrito` ok; `front.json`=spec, brief=`BRIEF.json`): adendo a Q1–Q32, preservadas sem reabrir nem presumir resposta, **sem Q33** — nenhuma decisão realmente nova nesta coleta. {PRIO} Coleta completa até o build incorporada no pacote v16: {COLETA}. Folha legível quadros maiores com recortes 1:1 pixel-idênticos verificados **{qok}/{qtotal}** neste diretório (folha 18 do pacote v16; demais evidências nas folhas 01–17 do pacote). Sem render/Godot/commit/push/integração; nenhuma dose recomendada/presumida. Parciais sem trio verificável não incorporados, sem presumir veredito/drain: {PARCIAIS}.

**Como responder:** ex. `18_` (squeeze, evidência v26), `32B` (dedo08), `20_` (barriga, com a ressalva do círculo de causa desconhecida), `31_` (braços v5) — pode responder parcial, fora de ordem, ou “adiar”. Q19 não precisa de resposta (H16 fechado/perfeito 13:08); Q4/Q16/Q17 dose tL sem objeto (tL rejeitado 13:29, pré-tL).

## Pergunta nova
- Nenhuma. Q33 só nasce se uma decisão realmente nova surgir; squeeze v26 é evidência nova da dose já perguntada em Q18, infra/slot não têm pergunta de corpo e o círculo (causa desconhecida) é ressalva viva de Q20.

## Folhas v17
{sheet_lines(qmeta)}

## Sem pergunta nova (mapeamento, evidência no pacote v16)
"""+"\n".join(f"- **{s['frente']}** → {s['mapeia_para']} — {s['motivo']}."+((" Folhas: "+", ".join(f"`{f}`" for f in s["folhas"])) if s["folhas"] else "")+(f" · relatório sha256 `{s['relatorio_sha256']}`" if s["relatorio_sha256"] else "") for s in SEM)+f"""

## Mapa Q1–Q32 (preservadas, sem reabrir; sem Q33)
Q1 ndose titjob · Q2 força H14 · Q3 OH/OJ v3 · Q4 cap tK (**tL rejeitado 13:29, pré-tL**) · Q5 D2+barriga · Q6 cap janela amazon · Q7 blow v13 · Q8 H15 · Q9 peça (evidência v12) · Q10 fluido (v25) · Q11 cabelo (16a–e) · Q12 câmeras · Q13–Q15 rosto · Q16 bdose/Q17 npdose-thdose (**dose tL sem objeto, rejeitado**) · Q18 squeeze (**evidência v26**) · Q19 H16 **RESOLVIDA/FECHADA — perfeito 13:08** · Q20 barriga (v8 + **ressalva círculo preto causa desconhecida**) · Q21a manga B/C · Q22 boca (v16) · Q23 braços antecipada (substituída Q31) · Q24 panties (v10) · Q25 pelve (v13 dose passou, já no v15) · Q26 costura v12 · Q27/Q28 titjob (protoV histórica) · Q29 prioridade unificado (v10; **reordenada: perna/braços/mãos/rosto/círculo**) · Q30 decurl d50 · Q31 braços v5/v5b · Q32 dedo mãos v15. Índices anteriores: pacote v15 sha256 `{before['pacote_v15_indice_snapshot']['sha256']}`, questionário v16 sha256 `{before['quest_v16_indice_snapshot']['sha256']}`.

## Aprendizado / limites
- Adendo não reabre Q1–Q32 nem o já julgado; círculo de causa desconhecida e prioridades são registros que ressalvam/reordenam sem apagar o anterior. DIAG separado/rotulado nunca vira validação; equivalência V30 declarada por pergunta.
- Sem Q33 porque nenhuma decisão nova surgiu: evidência nova de dose já perguntada (Q18) não duplica pergunta.

## Checkpoint
Checkpoint kit v3 ativo (`front.json`+`checkpoint.json`+`DONE`; brief `BRIEF.json`, julgamento `out/julgamento.md`), aguardando respostas do Lucas (parciais valem)/pai; proj-hibana/protegidos intocados. Gerador: `make_decisoes_v17.py` (mesmo gerador do pacote v16). JSON: `questionario.json`. Manifesto: `MANIFESTO_V17.sha256` + `manifesto.json` (estado vivo do checkpoint fora, declarado). Próximo passo: Lucas responde `18_`/`32_`/`20_`/`31_` quando quiser (parcial/adiar vale). 0.1 só fecha no print julgado + S25; não passar ao 0.2.
"""
(que/"INDICE.md").write_text(qindice)
(que/"index.html").write_text(index_html("Questionário decisão Lucas v17 (sem pergunta nova; squeeze v26 Q18)",qmeta,"Responder 18_/32_/20_/31_ (parcial/adiar vale). Prioridades perna/braços/mãos/rosto/círculo causa desconhecida."))
json.dump({"pacote":"decisoes-lucas-v17-2026-12-14","versao":"0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)","clausula":CLAUSE,"hide_normativo":HIDE,"prioridades_e_registros":PRIO,"adendo_de":"Q1–Q32 preservadas sem reabrir; Q19 RESOLVIDA/FECHADA; Q4/Q16/Q17 dose tL sem objeto (rejeitado); nenhuma Q33","como_responder":"18_/32_/20_/31_ etc. (parcial, fora de ordem e adiar valem; nenhuma recomendação; ordem das opções não é preferência)","perguntas_novas":[],"sem_pergunta_nova":SEM,"parciais_nao_incorporados":PARCIAIS,"fontes":before},open(que/"questionario.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v17-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"prioridades_e_registros":PRIO,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
src=pathlib.Path(__file__).resolve(); dst=(que/"make_decisoes_v17.py").resolve()
if src!=dst: shutil.copy(src,dst)
EXCL={"checkpoint.json","DONE","eventos.jsonl",".lock","verificacao.json"}
for out,name in [(pac,"MANIFESTO_V16.sha256"),(que,"MANIFESTO_V17.sha256")]:
    lines=[]
    for p in sorted(out.rglob("*")):
        if p.is_file() and p.name!=name and p.name not in EXCL and "__pycache__" not in p.parts:
            lines.append(f"{sha(p)}  {p.relative_to(out)}")
    (out/name).write_text("\n".join(lines)+"\n")
    print(out,name,len(lines),"arquivos (estado vivo checkpoint fora, declarado)")
print("INDICE pacote",sha(pac/"INDICE.md"),"questionario",sha(que/"INDICE.md"))
