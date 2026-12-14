#!/usr/bin/env python3
# Pacote decisao v9 - ROSE/Hibana 0.0.10 (NAO 0.1, NAO 0.2). Sem render/commit/integracao.
# Atualiza indice mestre v8 com H16, barriga v6, maos v13, boca/blow v14.
# Recortes 1:1 direto dos renders-fonte (sem resize/interpolacao/recoloracao); rotulos fora.
CLAUSULA = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
import hashlib, json, os
from PIL import Image, ImageDraw, ImageFont
ROOT = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(ROOT, "sheets"); os.makedirs(OUT, exist_ok=True)
SCRATCH = os.path.dirname(ROOT)
V30 = "/home/hatch/workspace/rose-1.4.10/phase-2-2/reference_frames/hibana_code_arct_main"
H16 = "/home/hatch/workspace/rose-1.4.10/phase-2-2/scratch/reconstrucao-malha/helper-domo-h16-2026-12-14"
F = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"; FB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
def font(sz, bold=False): return ImageFont.truetype(FB if bold else F, sz)
def sha_file(p):
    h = hashlib.sha256()
    with open(p, "rb") as fh:
        for ch in iter(lambda: fh.read(1 << 20), b""): h.update(ch)
    return h.hexdigest()
ANTERIORES = {
 "pacote-decisao-v8-2026-12-14/INDICE.md": f"{SCRATCH}/pacote-decisao-v8-2026-12-14/INDICE.md",
 "pacote-decisao-v8-2026-12-14/manifesto.json": f"{SCRATCH}/pacote-decisao-v8-2026-12-14/manifesto.json",
 "helper-domo-h16-2026-12-14/RELATORIO_H16.md": f"{H16}/RELATORIO_H16.md",
 "barriga-umbigo-v6-2026-12-14/RELATORIO.md": f"{SCRATCH}/barriga-umbigo-v6-2026-12-14/RELATORIO.md",
 "maos-v13-2026-12-14/RELATORIO.md": f"{SCRATCH}/maos-v13-2026-12-14/RELATORIO.md",
 "boca-blow-v14-2026-12-14/RELATORIO.md": f"{SCRATCH}/boca-blow-v14-2026-12-14/RELATORIO.md",
}
hash_antes = {k: sha_file(p) for k, p in ANTERIORES.items()}
def P(rot, tipo, fonte, box): return (rot, tipo, fonte, box)

HR = f"{H16}/renders"
def h_row(view, box):
    return [P("H15A mod antes\ntitjob "+view,"norm",f"{HR}/H15A_mod_underside_arco_titjob_{view}_semroupa.png",box),
            P("H16A mod (comparação)\ntitjob "+view,"norm",f"{HR}/H16A_mod_topo_vinco_titjob_{view}_semroupa.png",box),
            P("H15B forte antes\ntitjob "+view,"norm",f"{HR}/H15B_forte_underside_arco_titjob_{view}_semroupa.png",box),
            P("H16B forte GRANDE\ntitjob "+view,"norm",f"{HR}/H16B_forte_topo_vinco_titjob_{view}_semroupa.png",box)]
BAR = f"{SCRATCH}/barriga-umbigo-v6-2026-12-14/renders"
def bar_row(pose_view, box, tipo="norm", pre=""):
    return [P(f"{pre}{v} {pose_view}\n{'médio' if v in ('wD','xD') else 'forte'}",tipo,f"{BAR}/{pre}{v}_{pose_view}.png",box) for v in ("wD","xD","wE","xE")]
MAO = f"{SCRATCH}/maos-v13-2026-12-14"
BOC = f"{SCRATCH}/boca-blow-v14-2026-12-14/renders"

SHEETS = [
 dict(file="folha_decisao_01_H16_topo_vinco_H15_H16_V30.png",
  title="DECISÃO Nº1 v9 — H16 topo/rampa+vinco: H15A/H16A mod × H15B/H16B forte GRANDE (titjob)",
  sub="Sem roupa: hide somente dress_001*+panties_001* (panties ausente na malha H16, declarado), nunca body_010* normativo (casaco/cunha visíveis = D2/frente própria). Base disp 0,0 mm (só morph titjob muda). Nenhuma dose presumida/integrada neste pacote. V30 f_080/f_083 frontal baixo = família titjob, SEM equivalente direto de base/perfil.",
  sections=[
   ("titjob chestfront — frontal grande, bico/cap", h_row("chestfront",(40,60,680,780))),
   ("titjob chesttq — 3/4, topo em domo × rampa, faixa/vinco no topo", h_row("chesttq",(40,60,680,780))),
   ("titjob chestsidewide (chestside_fix 0,95 m) — perfil, SEM equivalente V30", h_row("chestsidewide",(140,60,720,780))),
   ("V30 lado a lado — família frontal titjob, SEM equivalente direto base/perfil",
    [P("V30 f_080 integral 1:1\nfrontal baixo, sem equiv. perfil","v30",f"{V30}/f_080.png",(0,0,1280,720)),
     P("V30 f_083 integral 1:1\nfrontal baixo, sem equiv. perfil","v30",f"{V30}/f_083.png",(0,0,1280,720))]),
  ],
  decisions=[
   "Decisão Lucas, NADA presumido/integrado: julgar H16 (mod comparação × forte grande) — aceitar como fundação titjob, seguir refinando topo/perfil, ou outra direção; ordem não é preferência. Registro da frente: Lucas 10:09/10:10 BRT 'segue refinando'/'quero o grande' — menor só em comprimento/projeção, volume grande preservado.",
   "Avanço registrado forte: torpedo 1,126→1,072, largura260 249,8→258,9 mm, vinco_topo p95 58,61→39,61°, bico protrusão 13,8→15,3 mm, base disp 0,0, driver×manual max_local 0 nas 16 vistas; custo crease p95 25,31→26,87°.",
   "Não fechou: perfil ainda lê alongado (massa horizontal longa), faixa de sombra/vinco transversal no meio do topo no 3/4, vinco sob o peito perto do tronco persiste; braço atrás do tronco + cunha body_010 seguem (frentes próprias/D2). Não lê 'todo redondo' ainda."]),
 dict(file="folha_decisao_02_barriga_v6_wD_xD_wE_xE_DIAG_V30.png",
  title="DECISÃO Nº2 v9 — BARRIGA/UMBIGO v6: wD×xD (médio) × wE×xE (forte), vale + pontinho",
  sub="Sem roupa normativo: hide somente dress_001*+panties_001*, nunca body_010* normativo (casaco cobre a região no perfil normativo). DIAG (moldura laranja) oculta body_010* só no diagnóstico, separado/rotulado, nunca validação; D2 não decidida. Dose xD×xE NÃO decidida/recomendada/presumida. V30 base SEM equivalente direto; titjob f_083 parcial (umbigo não visível).",
  sections=[
   ("base belly — umbigo/pontinho (base SEM equivalente V30)", bar_row("base_belly",(60,0,660,720))),
   ("titjob belly — pontinho no close (V30 f_083 parcial, umbigo não visível)", bar_row("titjob_belly",(60,0,660,720))),
   ("DIAG base bellyside — body_010* oculto SÓ no DIAG (vale sob o peito/contorno; não é validação)",
    bar_row("base_bellyside",(60,120,660,840),"diag","diag_")),
   ("V30 lado a lado — base SEM equivalente; titjob parcial",
    [P("V30 f_083 integral 1:1\nparcial titjob, sem equiv. base","v30",f"{V30}/f_083.png",(0,0,1280,720))]),
  ],
  decisions=[
   "Decisão Lucas, NENHUMA dose presumida/integrada: xD médio × xE forte × nenhuma/reautorar na malha reconstruída; D2 (casaco oculto) segue pendente e atravessa a leitura do vale.",
   "Avanço registrado: pontinho claro do forte sumiu no zoom base/titjob (gap corpo−patch máx −0,046 mm, 0 vértices positivos; v5 wE +2,66 mm), oval enfraqueceu; fundo do vale 77,2→81,7 mm (xD), domo H14 disp 0,0 mm; max_local w×x belly 0,025/0,050, DIAG bellyside 0,254/0,291 perto do gate 0,30.",
   "Não fechou: vale melhorou sem fechar (dobra underbust ainda o ponto mais escavado; ganho corpo-inteiro modesto; no normativo o casaco cobre e o perfil quase não muda, max_local 0,001); círculo fraco residual no close titjob; xE lê maior/mais escuro (herdado)."]),
 dict(file="folha_decisao_03_maos_v13_v12_v13BC_o1_V30.png",
  title="DECISÃO Nº3 v9 — MÃOS v13 entalhe/faceta + orientação titjob o1: v12 × v13 manga B/C",
  sub="Sem roupa: hide somente dress_001*+panties_001*, nunca body_010* normativo (manga/casaco visíveis são a dose B/C em julgamento). Manga B×C NÃO decidida/recomendada/presumida; o1 decurl35 é proposta da frente, não integração. V30 f_080 equivalente parcial (manga/faixa/mão na haste); idle/titjob sem roupa SEM equivalente direto.",
  sections=[
   ("base idle unhaL — v12B antes × v13B × v13C (sem equivalente V30)",
    [P("v12 mangaB antes\nbase unhaL","norm",f"{MAO}/renders_antes_v12/base_v12mangaB_unhaL.png",(0,120,640,840)),
     P("v13 mangaB\nbase unhaL","norm",f"{MAO}/renders/base_v13mangaB_unhaL.png",(0,120,640,840)),
     P("v13 mangaC\nbase unhaL","norm",f"{MAO}/renders/base_v13mangaC_unhaL.png",(0,120,640,840))]),
   ("base idle palmaL — entalhe base palma/polegar (sem equivalente V30)",
    [P("v12 mangaB antes\nbase palmaL","norm",f"{MAO}/renders_antes_v12/base_v12mangaB_palmaL.png",(80,0,720,720)),
     P("v13 mangaB\nbase palmaL","norm",f"{MAO}/renders/base_v13mangaB_palmaL.png",(80,0,720,720)),
     P("v13 mangaC\nbase palmaL","norm",f"{MAO}/renders/base_v13mangaC_palmaL.png",(80,0,720,720))]),
   ("titjob unhaL — garra v12 × o0 original × o1 decurl35 (proposta da frente)",
    [P("v12 mangaB antes\ntitjob unhaL garra","norm",f"{MAO}/renders_antes_v12/titjob_v12mangaB_unhaL.png",(0,120,640,840)),
     P("v13 o0 original\ntitjob unhaL","norm",f"{MAO}/renders/titjob_v13_o0_original_unhaL.png",(0,120,640,840)),
     P("v13 o1 decurl35\ntitjob unhaL","norm",f"{MAO}/renders/titjob_v13_o1_decurl35_unhaL.png",(0,120,640,840)),
     P("v13 mangaC o1\ntitjob unhaL","norm",f"{MAO}/renders/titjob_v13mangaC_unhaL.png",(0,120,640,840))]),
   ("V30 lado a lado — equivalente PARCIAL",
    [P("V30 f_080 integral 1:1\nparcial: manga/mão na haste","v30",f"{V30}/f_080.png",(0,0,1280,720))]),
  ],
  decisions=[
   "Decisão Lucas, NADA presumido/integrado: manga B × C × nenhuma; orientação titjob o1 decurl35 (proposta da frente) × o0 × outra — sem transformar a escolha da frente em decisão. Rotação de mão o2/o3/o4 registrada como rejeitada pela frente (abre entalhe).",
   "Avanço registrado: subdivisão auditada por aresta (1340 splits, 249 podas), normais p90 35,7→29,6°, diedral p90 40,5→29,0°, max_local 8/8 ≤1,7 (titjob o1 1,556); unhas pálidas leem em 3–4 dedos no zoom, garra virou mão relaxada. Custo: blow p99 1,373→1,445, arestas >1,5 12→58 (nenhuma >1,7).",
   "Não fechou: entalhe base palma/polegar mais suave mas presente (seam >110° + aresta crítica 22,78 mm = topologia/peso da fonte), dedos distais finos/osseos, mãos dela nas laterais na titjob vs enroladas em contato no V30 (pose/contato, outra frente)."]),
 dict(file="folha_decisao_04_boca_blow_v14_V13D_V14ACE_V30.png",
  title="DECISÃO Nº4 v9 — BOCA/BLOW v14 estabilizar extensão + âncora/anel: V13D × V14A/C/E × V30 t36–37",
  sub="Sem roupa normativo: hide somente dress_001*+panties_001* (panties_001* inexistente, 0 achados no probe), nunca body_010* normativo (casaco D2 visível; nenhum DIAG body_010 feito). Dose k/extensão e D2 NÃO decididas/recomendadas/presumidas. Wide SEM equivalente direto (V30 é close cabeça+torso); v30roll é o quadro comparável.",
  sections=[
   ("contato/selo v30roll (up=canal) — anel abaixo da boca × na boca",
    [P("ANTES V13D\nv30roll contato","norm",f"{BOC}/antes_v13d/v13d_depois_v30roll_2_contato.png",(0,0,720,720)),
     P("V14A estabilização\nv30roll contato","norm",f"{BOC}/v14a_depois_v30roll_2_contato.png",(0,0,720,720)),
     P("V14C âncora +28\nv30roll contato","norm",f"{BOC}/v14c_depois_v30roll_2_contato.png",(0,0,720,720)),
     P("V14E âncora +42\nv30roll contato","norm",f"{BOC}/v14e_depois_v30roll_2_contato.png",(0,0,720,720))]),
   ("contato wide/widefront — wide fixo volta a perfil/ocluído (SEM equivalente V30)",
    [P("ANTES V13D\nwide contato","norm",f"{BOC}/antes_v13d/v13d_depois_wide_2_contato.png",(0,0,720,720)),
     P("V14E\nwide contato","norm",f"{BOC}/v14e_depois_wide_2_contato.png",(0,0,720,720)),
     P("V14E\nwidefront contato","norm",f"{BOC}/v14e_depois_widefront_2_contato.png",(0,0,720,720))]),
   ("V14E fases v30roll — antecipação × retirada/sucção × bloqueio × limite",
    [P("V14E antecipação\nv30roll","norm",f"{BOC}/v14e_depois_v30roll_1_antecipacao.png",(0,0,720,720)),
     P("V14E retirada/sucção\nv30roll","norm",f"{BOC}/v14e_depois_v30roll_3_retirada_succao.png",(0,0,720,720)),
     P("V14E bloqueio a=45\nv30roll","norm",f"{BOC}/v14e_depois_v30roll_4_bloqueio.png",(0,0,720,720)),
     P("V14E limite clamp\nv30roll","norm",f"{BOC}/v14e_depois_v30roll_5_limite.png",(0,0,720,720))]),
   ("V30 lado a lado — close cabeça+torso t36,5",
    [P("V30 t=36,5 integral 1:1\nclose, sem equiv. wide","v30",f"{SCRATCH}/boca-blow-v14-2026-12-14/v30/v30_t36.5.png",(0,0,1280,720))]),
  ],
  decisions=[
   "Decisão Lucas, NADA presumido/integrado: julgar V14A/C/E (âncora +28 encosta × +42 funde anel/boca no v30roll) e o próximo passo registrado pela frente (drift-comp sem perseguir y na antecipação + selo nos lábios da malha); dose de k/extensão e D2 seguem sem decidir.",
   "Avanço registrado V14E: âncora y 344–437→493–541 mm, mismatch colo contato −93,5→−11,3 mm, servo retirada 80 saturado→34,6, max_local limite 74,1/61,7→39,5/30,5, contato preservado (perp 1,0, centerline 5,5, sucção 1,0, bloqueio fora sem saturar).",
   "Não fechou: boca visual pequena/deslocada à direita da ponta (selo lê pelo anel autorado, não pelos lábios), haste fina/escura vs clara/grossa V30, roll ~20°, wide fixo perfil com haste quase ocluída, retirada sem a boca acompanhar visualmente, mismatch antecipação −71,2 mm e max_local antecipação 51,8/44,2."]),
]

FRAME = {"v30": (80,200,230), "norm": (90,200,120), "diag": (240,140,40), "comp": (200,170,80), "texto": (200,80,80)}
BG=(20,22,26); FG=(240,240,240); MUT=(190,195,205); ACC=(255,210,80); PAD=28; GAP=14; FRAMEW=4
def wrap(draw, text, fnt, width):
    lines=[]
    for para in text.split("\n"):
        cur=""
        for w in para.split():
            t=(cur+" "+w).strip()
            if draw.textlength(t,font=fnt)<=width: cur=t
            else: lines.append(cur); cur=w
        lines.append(cur)
    return lines
recortes=[]; folhas=[]; fontes_set={}
for sh in SHEETS:
    sections=sh["sections"]; row_ws=[]; row_hs=[]
    for _,panels in sections:
        ws=[]; hs=[]
        for rot,tipo,fonte,box in panels:
            if tipo=="texto": ws.append(box[0]); hs.append(box[1])
            else: ws.append(box[2]-box[0]); hs.append(box[3]-box[1])
        row_ws.append(sum(ws)+GAP*(len(ws)-1)+2*FRAMEW*len(ws)); row_hs.append(max(hs))
    tmp=ImageDraw.Draw(Image.new("RGB",(10,10))); csz=20
    content_w=max(max(row_ws), int(tmp.textlength(CLAUSULA,font=font(csz,True)))+4,
                  int(tmp.textlength(sh["title"],font=font(34,True)))+4)
    W=content_w+2*PAD
    sub_lines=wrap(tmp,sh["sub"],font(24),content_w)
    dec_lines=[]
    for d in sh["decisions"]: dec_lines+=wrap(tmp,"• "+d,font(26),content_w-8)
    H=PAD+44+34+len(sub_lines)*30+4
    for rh in row_hs: H+=40+66+rh+2*FRAMEW+18
    H+=44+len(dec_lines)*34+PAD
    img=Image.new("RGB",(W,H),BG); dr=ImageDraw.Draw(img); y=PAD
    dr.text((PAD,y),sh["title"],font=font(34,True),fill=ACC); y+=44
    dr.text((PAD,y),CLAUSULA,font=font(csz,True),fill=FG); y+=34
    for ln in sub_lines: dr.text((PAD,y),ln,font=font(24),fill=MUT); y+=30
    y+=4
    for (sec,panels),rw,rh in zip(sections,row_ws,row_hs):
        dr.text((PAD,y),sec,font=font(25,True),fill=FG); y+=40
        x=PAD+(content_w-rw)//2
        for rot,tipo,fonte,box in panels:
            pw,ph=(box if tipo=="texto" else (box[2]-box[0],box[3]-box[1]))
            for i,ln in enumerate(wrap(dr,rot,font(24,True),pw+2*FRAMEW)[:2]):
                dr.text((x,y+i*28),ln,font=font(24,True),fill=FRAME[tipo])
            py=y+66
            dr.rectangle([x,py,x+pw+2*FRAMEW-1,py+ph+2*FRAMEW-1],outline=FRAME[tipo],width=FRAMEW)
            crop=Image.open(fonte).convert("RGB").crop(box)
            assert crop.size==(pw,ph), (fonte,box,crop.size)
            img.paste(crop,(x+FRAMEW,py+FRAMEW)); fontes_set[fonte]=True
            recortes.append(dict(folha=sh["file"],rotulo=rot.replace("\n"," "),tipo=tipo,fonte=fonte,box=list(box),
                                 destino=[x+FRAMEW,py+FRAMEW],tamanho=list(crop.size),
                                 sha256_pixels=hashlib.sha256(crop.tobytes()).hexdigest()))
            x+=pw+2*FRAMEW+GAP
        y+=66+rh+2*FRAMEW+18
    dr.text((PAD,y),"DECISÃO LUCAS — NÃO PRESUMIDA (nenhuma dose integrada):",font=font(27,True),fill=ACC); y+=44
    for ln in dec_lines: dr.text((PAD,y),ln,font=font(26),fill=FG); y+=34
    path=os.path.join(OUT,sh["file"]); img.save(path)
    folhas.append(dict(file="sheets/"+sh["file"],bytes=os.path.getsize(path),sha256=sha_file(path),
                       tamanho=list(img.size),titulo=sh["title"],decisoes=sh["decisions"]))
    print(sh["file"],img.size)

ok=0; _f={}
for rec in recortes:
    if rec["folha"] not in _f: _f[rec["folha"]]=Image.open(os.path.join(OUT,rec["folha"])).convert("RGB")
    x,y=rec["destino"]; w,h=rec["tamanho"]
    assert hashlib.sha256(_f[rec["folha"]].crop((x,y,x+w,y+h)).tobytes()).hexdigest()==rec["sha256_pixels"], rec
    assert hashlib.sha256(Image.open(rec["fonte"]).convert("RGB").crop(tuple(rec["box"])).tobytes()).hexdigest()==rec["sha256_pixels"], rec
    ok+=1
print(f"recortes verificados 1:1: {ok}/{len(recortes)}")

# mestre: v5+v6+L+v8 do manifesto v8 (relido) + atualizacoes v9 nos itens tocados + novas v9
m8=json.load(open(f"{SCRATCH}/pacote-decisao-v8-2026-12-14/manifesto.json"))
assert m8["clausula"]==CLAUSULA
UPD=[("H15 FORTE GRANDE","ATUALIZAÇÃO v9: H16 topo/rampa+vinco entregue (folha v9 01) — torpedo forte 1,126→1,072, base disp 0,0; perfil ainda alongado + faixa/vinco registrados. Julgamento H16 pendente, nada presumido/integrado; H15 direção aprovada segue valendo como registro."),
     ("BARRIGA","ATUALIZAÇÃO v9: barriga v6 (folha v9 02) — pontinho resolvido, vale 77,2→81,7 mm sem fechar; dose xD×xE e D2 seguem abertas."),
     ("D2 / CASACO","ATUALIZAÇÃO v9: barriga v6 xD/xE (folha v9 02) entra no lugar de wD/wE como variantes vivas (pontinho resolvido, vale melhorou sem fechar); D2 segue NÃO decidida."),
     ("TITJOB MÃOS/BRAÇOS","ATUALIZAÇÃO v9: mãos v13 (folha v9 03) — subdivisão auditada + o1 decurl35 proposta da frente; manga B×C e orientação seguem sem decidir; mãos nas laterais vs contato V30 segue pose/contato."),
     ("BLOW/BOCA v13","ATUALIZAÇÃO v9: blow v14 (folha v9 04) — extensão estabilizada, anel/ponta na boca no v30roll (âncora +42), wide fixo ainda perfil/ocluído; dose k/extensão e D2 seguem sem decidir.")]
mestre=[]
for item in m8["decisoes_mestre_v5_v6_L_v8"]:
    item=dict(item); item["decisoes"]=list(item["decisoes"])
    for chave,txt in UPD:
        if chave in item["titulo"] and txt not in item["decisoes"]:
            item["decisoes"].append(txt); item["atualizacao_v9"]=txt
    mestre.append(item)
for f in folhas:
    mestre.append(dict(pacote="pacote-decisao-v9-2026-12-14",folha=f["file"],titulo=f["titulo"],sha256=f["sha256"],
                       tamanho=f["tamanho"],decisoes=f["decisoes"],
                       verificacao_recortes_pacote=f"{ok}/{len(recortes)} identicos"))

fontes=[dict(path=p,bytes=os.path.getsize(p),sha256=sha_file(p)) for p in sorted(fontes_set)]
prov=[]
for p in [f"{H16}/sheets/folha_h16_h15_h16_base_titjob_v30.png", f"{H16}/sheets/folha_h16_driver_8poses.png",
          f"{SCRATCH}/barriga-umbigo-v6-2026-12-14/sheets/folha_decisao_v6.png",
          f"{SCRATCH}/barriga-umbigo-v6-2026-12-14/sheets/folha_zoom_umbigo_v6.png",
          f"{SCRATCH}/maos-v13-2026-12-14/sheets/folha_principal_v12_v13.png",
          f"{SCRATCH}/maos-v13-2026-12-14/sheets/folha_orient_titjob.png",
          f"{SCRATCH}/maos-v13-2026-12-14/sheets/v30_lado_a_lado.png",
          f"{SCRATCH}/boca-blow-v14-2026-12-14/sheets/folha_blow_v14_v30.png"]:
    prov.append(dict(path=p,bytes=os.path.getsize(p),sha256=sha_file(p)))
hash_depois={k:sha_file(p) for k,p in ANTERIORES.items()}
assert hash_antes==hash_depois, "anterior alterado!"

manifesto=dict(pacote="pacote-decisao-v9-2026-12-14",versao="0.0.10",nao_e_0_1=True,nao_e_0_2=True,clausula=CLAUSULA,
 hide_normativo="somente dress_001*+panties_001*, nunca body_010* normativo; DIAG separado/rotulado (barriga v6 bellyside), nunca validacao; panties ausente/inexistente declarado onde a frente mediu (H16, boca v14)",
 metodo="recortes fieis 1:1 direto dos renders-fonte (720x960; boca 720x720) e frames V30 integrais 1280x720, sem resize/interpolacao/recoloracao; rotulos/molduras fora do recorte; verificacao pixel a pixel folha x fonte",
 verificacao_recortes=f"{ok}/{len(recortes)} identicos",
 atualizacoes_v9=["H16 topo/rampa+vinco H15A/H16A x H15B/H16B titjob (folha 01; item H15 do mestre atualizado)",
                  "barriga/umbigo v6 wD/xD x wE/xE + DIAG bellyside (folha 02; itens D2/barriga atualizados)",
                  "maos v13 v12 x v13 manga B/C + o1 decurl35 (folha 03; item maos/bracos titjob atualizado)",
                  "boca/blow v14 V13D x V14A/C/E (folha 04; item blow v13 atualizado)"],
 anteriores_preservados=dict(hash_antes=hash_antes,hash_depois=hash_depois,intactos=True),
 sem_render=True,sem_commit=True,sem_integracao=True,sem_dose_decidida=True,sem_recomendacao=True,
 folhas=folhas,fontes=fontes,folhas_originais_proveniencia=prov,
 decisoes_mestre_v5_v6_L_v8_v9=mestre,recortes=recortes)
with open(os.path.join(ROOT,"manifesto.json"),"w") as fh: json.dump(manifesto,fh,ensure_ascii=False,indent=1)

L=[]
L.append("# Pacote decisão v9 + índice mestre v5+v6+L+v8+v9 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)\n")
L.append(CLAUSULA+"\n")
L.append(f"> Scratch novo `pacote-decisao-v9-2026-12-14/` — atualiza o índice mestre v8 com H16, barriga v6, mãos v13 e boca/blow v14, nenhuma dose/caminho recomendado/presumido/integrado. Originais relidos antes de reutilizar (RELATORIO_H16, RELATORIO barriga v6/mãos v13/boca v14, INDICE/manifesto v8; hashes antes=depois em `manifesto.json`). Recortes fiéis 1:1 direto dos renders-fonte, frames V30 integrais, **sem alterar pixels internos** — sem resize, sem interpolação, sem recolorir; rótulos/molduras fora do recorte; folhas originais só proveniência hasheada. Verificação pixel a pixel folha×fonte: **{ok}/{len(recortes)} recortes idênticos**. Sem render (não compete com o Godot), sem commit, sem integração. Hide normativo somente `dress_001*`+`panties_001*`, nunca `body_010*` normativo; DIAG separado/rotulado (barriga v6 bellyside) nunca é validação. As coletas são bases/frentes diferentes, não um corpo único integrado.\n")
L.append("## Folhas v9 (abrir em tamanho real; `index.html` mostra uma por vez em largura total)")
for f in folhas: L.append(f"- `{f['file']}` ({f['tamanho'][0]}×{f['tamanho'][1]}) — {f['titulo']}. sha256 `{f['sha256']}`")
L.append("\n## Atualizações v9 sobre o mestre v8 (sem apagar o registro anterior)")
L.append("- H15 → H16 (folha v9 01): topo/rampa em domo convexo + vinco do topo reduzido mantendo peito grande; perfil ainda alongado/faixa/vinco registrados; julgamento pendente, nada presumido.")
L.append("- Barriga wD/wE → v6 xD/xE (folha v9 02): pontinho resolvido com causa/clearance medidos, vale melhorou sem fechar; dose e D2 abertas.")
L.append("- Mãos titjob → v13 (folha v9 03): subdivisão auditada por aresta + o1 decurl35 como proposta da frente; manga B×C aberta, entalhe residual registrado.")
L.append("- Blow v13 → v14 (folha v9 04): extensão estabilizada e anel/ponta na boca no v30roll; wide fixo, lábios da malha e antecipação seguem abertos; dose/D2 abertas.")
L.append("\n## Índice mestre de decisões — v5 + v6 + L + v8 + v9 (nenhuma presumida, nenhuma dose integrada)")
for item in mestre:
    L.append(f"\n### [{item['pacote']}] `{item['folha']}` — {item['titulo']}")
    L.append(f"sha256 `{item['sha256']}` · {item['tamanho'][0]}×{item['tamanho'][1]} · recortes do pacote: {item['verificacao_recortes_pacote']}")
    for d in item["decisoes"]: L.append(f"- {d}")
L.append("\n## Aprendizado / limites")
L.append("- Escolha da frente ≠ decisão do Lucas: o1 decurl35 (mãos), V14E âncora +42 (boca) e forte grande (H16) entram rotulados como registro/proposta da frente, com as alternativas ao lado na mesma folha e nenhuma dose presumida/integrada.")
L.append("- Número melhor não fecha leitura: H16 torpedo/vinco melhoram e o perfil ainda lê alongado; barriga vale sobe e o normativo quase não muda (casaco cobre); boca mismatch cai e o wide fixo continua perfil/ocluído — discrepância registrada ao lado do avanço em cada folha.")
L.append("- DIAG não vira validação por estar na mesma folha: barriga bellyside (body_010* oculto só no diagnóstico) vai em moldura laranja e seção própria; H16/boca declaram panties ausente/inexistente em vez de presumir o hide.")
L.append("- V30 integral 1:1 ao lado, sem equivalente direto declarado onde não há (H16 base/perfil, barriga base, mãos idle, boca wide) e parcial declarado onde é parcial (mãos/titjob f_080/f_083, boca close t36,5).")
L.append("\n## Checkpoint")
L.append(f"Scratch commitável aguardando pai/Lucas; nenhum git/render/integração executado nesta frente. Gerador: `make_pacote_v9.py` (regenera folhas+`manifesto.json`+`INDICE.md`+`index.html`+`MANIFESTO_V9.sha256`, reverifica {ok}/{len(recortes)} e os hashes dos anteriores). Índice navegável: `index.html`. Próximo loop: julgamento do Lucas (folhas v9 01–04) com render priorizado nas outras frentes; 0.1 só fecha no print dele, 0.2 só depois.")
with open(os.path.join(ROOT,"INDICE.md"),"w") as fh: fh.write("\n".join(L)+"\n")

def esc(s): return s.replace("&","&amp;").replace("<","&lt;")
html=["<!DOCTYPE html><html lang='pt-BR'><head><meta charset='utf-8'>",
 "<title>Pacote decisão v9 + mestre v5+v6+L+v8+v9 — Hibana 0.0.10 (não 0.1, não 0.2)</title>",
 "<style>body{background:#14161a;color:#f0f0f0;font-family:sans-serif;margin:24px}img{width:100%}a{color:#ffd250}li{margin:4px 0}</style></head><body>",
 "<h1>Pacote decisão v9 + índice mestre v5+v6+L+v8+v9 — Hibana 0.0.10 (explicitamente NÃO é 0.1, NÃO é 0.2)</h1>",
 f"<p>{esc(CLAUSULA)}</p>",
 f"<p>Recortes 1:1 verificados {ok}/{len(recortes)} · sem render/commit/integração/dose presumida · hide somente dress_001*+panties_001*, nunca body_010* normativo; DIAG separado/rotulado.</p>"]
for f in folhas:
    html.append(f"<h2>{esc(f['titulo'])}</h2><p><a href='{f['file']}'>{f['file']}</a> {f['tamanho'][0]}×{f['tamanho'][1]} sha256 {f['sha256']}</p><img src='{f['file']}'>")
html.append("<h2>Índice mestre de decisões v5+v6+L+v8+v9 (nenhuma presumida)</h2>")
for item in mestre:
    href=item["folha"] if item["pacote"].startswith("pacote-decisao-v9") else f"../{item['pacote'].split(' ')[0]}/{item['folha']}"
    html.append(f"<h3>[{esc(item['pacote'])}] <a href='{href}'>{esc(item['folha'])}</a> — {esc(item['titulo'])}</h3><ul>")
    for d in item["decisoes"]: html.append(f"<li>{esc(d)}</li>")
    html.append("</ul>")
html.append("</body></html>")
with open(os.path.join(ROOT,"index.html"),"w") as fh: fh.write("\n".join(html)+"\n")
alvos=["INDICE.md","index.html","manifesto.json","make_pacote_v9.py"]+[f["file"] for f in folhas]
with open(os.path.join(ROOT,"MANIFESTO_V9.sha256"),"w") as fh:
    for rel in alvos: fh.write(f"{sha_file(os.path.join(ROOT,rel))}  {rel}\n")
print("manifesto.json + INDICE.md + index.html + MANIFESTO_V9.sha256 ok; anteriores intactos",hash_antes==hash_depois)
