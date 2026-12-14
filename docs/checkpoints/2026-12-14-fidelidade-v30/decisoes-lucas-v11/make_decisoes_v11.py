import hashlib, json, pathlib, html
from PIL import Image, ImageDraw, ImageFont
S=pathlib.Path.home()/"workspace/scratch"
CLAUSE="Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
HIDE="Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*` normativo; DIAG separado/rotulado quando houver, nunca é validação. Contagem por padrão com `*` conforme relatório de cada frente."
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
def font(sz,b=False): return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if b else ''}.ttf",sz)
# sources: rel path -> label
SRC={
 "bracos_v30":"titjob-bracos-v4-2026-12-14/sheets/folha_v30_bracos_v4.png",
 "bracos_var":"titjob-bracos-v4-2026-12-14/sheets/folha_variantes_bracos_v4.png",
 "bracos_rel":"titjob-bracos-v4-2026-12-14/RELATORIO.md",
 "panties":"panties-pele-v8-2026-12-14/folha_ass_antes_v6_v7b_v8abcdefghi_semroupa_comroupa_diag_titjob_base_v30.png",
 "panties_rel":"panties-pele-v8-2026-12-14/RELATORIO.md",
 "sq1":"titjob-squeeze-v23-2026-12-14/folha_v23_parte1.png","sq2":"titjob-squeeze-v23-2026-12-14/folha_v23_parte2.png","sq3":"titjob-squeeze-v23-2026-12-14/folha_v23_parte3.png",
 "sq_rel":"titjob-squeeze-v23-2026-12-14/RELATORIO_V23.md",
 "pelve_amz":"pelve-v12-2026-12-14/out/folha_v12_amazon_variantes_v30.png",
 "pelve_br":"pelve-v12-2026-12-14/out/folha_v12_base_ride_leitura_v30.png",
 "pelve_comb":"pelve-v12-2026-12-14/out/folha_v12_combinada_leitura_v30.png",
 "pelve_rel":"pelve-v12-2026-12-14/RELATORIO_V12.md",
 "costura":"nadegas-costura-v12-2026-12-14/renders12/folha_costura_v12.png",
 "costura_rel":"nadegas-costura-v12-2026-12-14/RELATORIO.md",
 "rosto_mod":"rosto-varianteM-2026-12-14/sheets/folha_decisao_M_moderada_paineis_maiores.png",
 "rosto_forte":"rosto-varianteM-2026-12-14/sheets/folha_decisao_M_forte_paineis_maiores.png",
 "rosto_v30":"rosto-varianteM-2026-12-14/sheets/folha_V30_contexto_M_sem_equivalente.png",
 "rosto_rel":"rosto-varianteM-2026-12-14/RELATORIO_VARIANTE_M.md",
 "pacote_v9_indice":"pacote-decisao-v9-2026-12-14/INDICE.md",
 "quest_v10_indice":"decisoes-lucas-v10-2026-12-14/INDICE.md",
 "quest_v10_json":"decisoes-lucas-v10-2026-12-14/questionario.json",
}
before={k:{"path":"scratch/"+v,"sha256":sha(S/v)} for k,v in SRC.items()}
# sheet spec: filename, title, subtitle lines, crops [(src_key,y0,y1,label)] y1 None=full height; x full width
def bands(key,n,label):
    h=Image.open(S/SRC[key]).height; step=(h+n-1)//n
    return [(key,i*step,min(h,(i+1)*step),f"{label} — faixa {i+1}/{n} (recorte 1:1, y {i*step}–{min(h,(i+1)*step)})") for i in range(n)]
SHEETS=[
 ("folha_decisao_01_bracos_v4_alta_V30.png","DECISÃO Nº1 v10 — BRAÇOS titjob v4 alta: cobre a haste, NÃO lê palma plana (Q23)",
  ["OH/OJ v4 alta × v4b baixa × v3 garra × v5 alvo de palma — nenhuma presumida; ordem não é preferência.",
   "V30 f080/f083 PARCIAL (mesmo close de torso; vídeo mangas justas/peitos/peça maiores e rosa). Hide só dress_001*+panties_001* (hidden 11); DIAG body_010* separado na folha original."],
  bands("bracos_v30",2,"folha_v30_bracos_v4")+bands("bracos_var",2,"folha_variantes_bracos_v4")),
 ("folha_decisao_02_panties_v8_fundacao_ass_tradeoff.png","DECISÃO Nº2 v10 — PANTIES/PELE v8: fundação ass resolvida, casaco/clipping é o tradeoff (Q24)",
  ["v8h/v8i dose-camada (cunha/sulco lê, manchas laterais maiores) × v8d/v8g campo integral (mancha menor, casaco afunda/cunha afina) × nenhuma — nenhuma presumida.",
   "V30 f_077/f_020 SEM equivalente direto da ass. DIAG pele (body_010* oculto só no diagnóstico) rotulado na fonte, nunca validação. D2 segue Q5, não duplicada."],
  bands("panties",3,"folha panties v8")),
 ("folha_decisao_03a_squeeze_v23_parte1_2_Q18.png","SQUEEZE v23 (partes 1–2) — aperto parcial, canal superior aberto; dose/caminho já é Q18, sem pergunta nova",
  ["D0 × D0,75 × D1 dose-guiado: mão pressiona, almofada frontal estufa; canal superior segue aberto (fundação). Nenhuma dose presumida.",
   "V30 f083 PARCIAL (mãos dela, sem squeeze dele); perfil/close SEM equivalente direto. Hide só dress_001*+panties_001* (11 nós); perfil DIAG casaco domina."],
  bands("sq1",2,"folha_v23_parte1")+bands("sq2",2,"folha_v23_parte2")),
 ("folha_decisao_03b_squeeze_v23_parte3_Q18.png","SQUEEZE v23 (parte 3) — aperto parcial, canal superior aberto; dose/caminho já é Q18, sem pergunta nova",
  ["Continuação 1:1 da folha v23 parte 3. Nenhuma dose/caminho presumido; responder na Q18 (v9) com esta evidência nova.",
   "V30 f083 PARCIAL; perfil/close SEM equivalente direto declarado na fonte."],
  bands("sq3",2,"folha_v23_parte3")),
 ("folha_decisao_04_pelve_v12_variantes_integracao.png","DECISÃO Nº4 v10 — PELVE v12: adesivo saiu; vinco/halo/below restam; variantes v12b/v12c/v12d abertas (Q25)",
  ["v12b (geom. v11b) × v12c (mais px) × v12d (contorno mais redondo) × nenhuma — nenhuma presumida; cap/D2 não decididos (D2=Q5, janela amazon=Q6).",
   "V30: base sem equivalente direto; ass f_077/ride f_020 aprox. sem mesmo enquadramento; amazon f_070 mesma pose não provada; cum f_092 pelve fora do quadro."],
  bands("pelve_amz",1,"folha_v12_amazon_variantes")+bands("pelve_br",1,"folha_v12_base_ride")+bands("pelve_comb",2,"folha_v12_combinada")),
 ("folha_decisao_05_costura_v12_ass_melhora_ride_exata.png","DECISÃO Nº5 v10 — COSTURA nádegas v12: ass melhora parcial, não fecha; ride exata preservada (Q26)",
  ["Direção aberta: autorar forma no frame posado e inverter skinning × reconstrução limpa × seguir dosando rest × adiar — nenhuma presumida.",
   "V30 f077 SEM equivalente direto de enquadramento. Hide só dress_001*+panties_001* (dress_001*:1, panties_001*:0 ausente declarado, body_010*:0)."],
  bands("costura",2,"folha_costura_v12")),
 ("folha_decisao_06a_rosto_M_moderada_Q13_Q15.png","ROSTO variante M MODERADA — painéis 390×520, sem regressão; decisão já é Q13–Q15, sem pergunta nova",
  ["K80/K95 × nariz 0,40/0,60/0,80 × moderada/forte: mesma decisão das Q13–Q15, agora legível. Nenhuma dose presumida.",
   "V30 SEM equivalente direto de close facial (contexto na folha 06c). Hide só dress_001*+panties_001* (hidden=11); body_010* visível declarado; sem DIAG."],
  bands("rosto_mod",3,"folha M moderada")),
 ("folha_decisao_06b_rosto_M_forte_Q13_Q15.png","ROSTO variante M FORTE — painéis 390×520, sem regressão; decisão já é Q13–Q15, sem pergunta nova",
  ["K80/K95 × nariz 0,40/0,60/0,80 × moderada/forte: mesma decisão das Q13–Q15, agora legível. Nenhuma dose presumida.",
   "V30 SEM equivalente direto de close facial (contexto na folha 06c). Hide só dress_001*+panties_001* (hidden=11); body_010* visível declarado; sem DIAG."],
  bands("rosto_forte",3,"folha M forte")),
 ("folha_decisao_06c_rosto_M_V30_contexto_sem_equivalente.png","ROSTO M — V30 contexto, SEM equivalente direto de close facial (não decide dose)",
  ["f_001 3/4 vestido, f_080 titjob frontal baixo, f_040 blow boca oclusa: só proporção/tom/cabelo/sombra.",
   "Decisão de bochecha/nariz/base segue Q13–Q15; nenhuma dose presumida/integrada."],
  bands("rosto_v30",1,"folha V30 contexto M")),
]
def build(outdir, sheets):
    outdir.mkdir(parents=True,exist_ok=True); (outdir/"sheets").mkdir(exist_ok=True)
    meta=[]; total=ok=0
    for fname,title,subs,crops in sheets:
        imgs=[]
        for key,y0,y1,label in crops:
            im=Image.open(S/SRC[key]).convert("RGB"); crop=im.crop((0,y0,im.width,y1)); imgs.append((key,y0,y1,label,im,crop))
        W=max(c.width for *_,c in imgs)+40
        head=150+34*len(subs); labh=44
        H=head+sum(c.height+labh+14 for *_,c in imgs)+20
        canvas=Image.new("RGB",(W,H),(24,24,28)); d=ImageDraw.Draw(canvas)
        tsz=30
        while tsz>12 and d.textlength(title,font=font(tsz,True))>W-40: tsz-=1
        d.text((20,14),title,font=font(tsz,True),fill=(255,255,255))
        # clause single line, shrink to fit
        sz=24
        while sz>10 and d.textlength(CLAUSE,font=font(sz))>W-40: sz-=1
        d.text((20,58),CLAUSE,font=font(sz),fill=(255,220,130))
        y=96
        for s in subs: d.text((20,y),s,font=font(23),fill=(210,210,215)); y+=34
        y=head; placements=[]
        for key,y0,y1,label,im,crop in imgs:
            lab=label+f"  ·  fonte {SRC[key]}  ·  sha256 {before[key]['sha256']}"
            lsz=20
            while lsz>9 and d.textlength(lab,font=font(lsz))>W-40: lsz-=1
            d.text((20,y+6),lab,font=font(lsz),fill=(160,220,255)); y+=labh
            x=(W-crop.width)//2; canvas.paste(crop,(x,y)); placements.append((key,y0,y1,x,y,crop)); y+=crop.height+14
        path=outdir/"sheets"/fname; canvas.save(path)
        # verify pixel-identical
        saved=Image.open(path).convert("RGB"); ver=[]
        for key,y0,y1,x,yy,crop in placements:
            region=saved.crop((x,yy,x+crop.width,yy+crop.height))
            same=region.tobytes()==crop.tobytes(); total+=1; ok+=same
            ver.append({"fonte":SRC[key],"fonte_sha256":before[key]["sha256"],"crop_xyxy":[0,y0,crop.width,y1],"dest_xy":[x,yy],"tamanho":[crop.width,crop.height],"pixel_identico":bool(same)})
        meta.append({"arquivo":"sheets/"+fname,"titulo":title,"tamanho":[W,H],"sha256":sha(path),"recortes":ver})
        print(fname,W,H,sha(path))
    return meta,total,ok

pac=S/"pacote-decisao-v10-2026-12-14"; que=S/"decisoes-lucas-v11-2026-12-14"
meta,total,ok=build(pac,SHEETS)
# questionario sheets: first band of each Q23-26 front (legible, 1:1)
QSHEETS=[s for s in SHEETS if s[0].startswith(("folha_decisao_01","folha_decisao_02","folha_decisao_04","folha_decisao_05"))]
qmeta,qtotal,qok=build(que,QSHEETS)
after={k:{"path":"scratch/"+v,"sha256":sha(S/v)} for k,v in SRC.items()}
assert before==after, "fonte mudou durante a geracao"
print(f"recortes pacote {ok}/{total} questionario {qok}/{qtotal} fontes intactas {before==after}")
json.dump({"pacote":"pacote-decisao-v10-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"fontes_antes":before,"fontes_depois":after,"folhas":meta,"recortes_identicos":f"{ok}/{total}"},open(pac/"manifesto.json","w"),ensure_ascii=False,indent=1)
json.dump({"pacote":"decisoes-lucas-v11-2026-12-14","versao":"0.0.10","clausula":CLAUSE,"hide":HIDE,"fontes_antes":before,"fontes_depois":after,"folhas":qmeta,"recortes_identicos":f"{qok}/{qtotal}"},open(que/"manifesto.json","w"),ensure_ascii=False,indent=1)
# store for indice generation
json.dump({"meta":meta,"qmeta":qmeta,"before":before,"ok":ok,"total":total,"qok":qok,"qtotal":qtotal},open("/tmp/v10_meta.json","w"),ensure_ascii=False)
