from PIL import Image, ImageDraw, ImageFont
import json, os
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
SMALL = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
BIG = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 20)
M = json.load(open('out/metricas.json'))
def met(lab):
    v = M.get(lab, {})
    if 'largura_perna_m' not in v:
        scan = M.get(lab + '_scan_pitch', [])
        rng = f" pitch scan {scan[0][2]}..{scan[-1][2]}" if scan else ""
        return f"{lab.replace(chr(95)+'tor2eq_yaw20','')} SEM SOLUCAO{rng}"
    curto = lab.replace('_tor2eq_yaw20','').replace('_quad90tor_yaw20','q90y20').replace('_tor2eq','')
    return (f"{curto} L{v['largura_perna_m']:.3f} jY{v['joelho_y_L']:.3f} "
            f"p{v['pitch_pe_deg']:.1f} yF{v['yaw_pe_fora_L_deg']:.1f} p99 {v['perna']['p99']:.3f}")
def sheet(rows, out, cw=470, ch=627, header=None):
    ncol = max(len(r) for r in rows); W = cw*ncol
    hh = 34 if header else 0
    H = hh + (ch+24)*len(rows) + 32
    im = Image.new('RGB', (W, H), (24,24,27)); dr = ImageDraw.Draw(im)
    if header:
        dr.text((8,6), header, fill=(255,255,255), font=BIG)
    for ri,row in enumerate(rows):
        for ci,(label,path) in enumerate(row):
            x,y = ci*cw, hh+ri*(ch+24)
            # rotulo pode ser longo: quebra em 2 linhas
            dr.text((x+6,y+2), label[:58], fill=(255,210,90), font=SMALL)
            if len(label) > 58:
                dr.text((x+6,y+18), label[58:116], fill=(255,210,90), font=SMALL)
            if path and os.path.exists(path):
                p = Image.open(path).convert('RGB')
                p.thumbnail((cw,ch-20)); im.paste(p,(x+(cw-p.width)//2,y+36+(ch-20-p.height)//2))
            else:
                dr.text((x+6,y+60),'SEM RENDER (sem solucao tor2eq ou ausente)',fill=(255,120,120),font=SMALL)
                dr.text((x+6,y+84),str(path),fill=(255,120,120),font=SMALL)
    size = 19
    while size > 8:
        f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", size)
        if dr.textlength(CLAUSE, font=f) < W-16: break
        size -= 1
    dr.text((8,H-26),CLAUSE,fill=(200,220,255),font=f)
    im.save(out); print(out, im.size)
os.makedirs('sheets',exist_ok=True)

# 1) Decisao refino: controles matriz + candidato yaw
sheet([
 [('V30 f080 sem equiv. perna inteira','v30_f080.png'),
  (met('F5_quad90tor_yaw20'),'renders/C_f5y20_front.png'),
  (met('F10_quad90tor_yaw20'),'renders/C_f10q90y20_front.png'),
  (met('F125_quad90tor_yaw20'),'renders/C_f125y20_front.png'),
  (met('F15_quad90tor_yaw20'),'renders/C_f15y20_front.png')],
 [(met('F10_hip50_tor2eq_yaw15'),'renders/R_h50y15_front.png'),
  (met('F10_hip50_tor2eq_yaw20'),'renders/R_h50y20_front.png'),
  (met('F10_hip50_tor2eq_yaw25'),'renders/R_h50y25_front.png'),
  ('candidato quarter yaw20','renders/R_h50y20_quarter.png'),
  ('controle F10q90 quarter','renders/C_f10q90y20_quarter.png')],
],'sheets/folha_decisao_refino_v8.png',
  header='REFINO v8 frontal: controles quad90tor yaw20 x candidato hip50 tor2eq yaw15/20/25; hide dress/panties, casaco visivel excecao (sem-casaco folha5)')

# 2) Perfil/joelho fracao quadril
sheet([
 [('V30 f080 sem equiv. perfil/perna','v30_f080.png'),
  (met('F10_quad90tor_yaw20'),'renders/C_f10q90y20_profile.png'),
  (met('F10_hip25_tor2eq_yaw20'),'renders/R_h25y20_profile.png'),
  (met('F10_hip37_5_tor2eq_yaw20'),'renders/R_h375y20_profile.png'),
  (met('F10_hip50_tor2eq_yaw20'),'renders/R_h50y20_profile.png'),
  (met('F10_hip62_5_tor2eq_yaw20'),'renders/R_h625y20_profile.png'),
  (met('F10_hip75_tor2eq_yaw20'),'renders/R_h75y20_profile.png')],
 [('controle q90 frontal','renders/C_f10q90y20_front.png'),
  ('hip25 frontal','renders/R_h25y20_front.png'),
  ('hip37,5 frontal','renders/R_h375y20_front.png'),
  ('hip50 frontal','renders/R_h50y20_front.png'),
  ('hip62,5 frontal','renders/R_h625y20_front.png'),
  ('hip75 frontal','renders/R_h75y20_front.png'),
  ('hip50 groin inteiro','renders/R_h50y20_groin.png')],
],'sheets/folha_perfil_joelho_v8.png',cw=400,ch=534,
  header='JOELHO fracao quadril tor2eq pitch-7,4 yaw20: perfil q90 x hip25/37,5/50/62,5/75 + frontal')

# 3) P3long em torno de 10 + pitch alvo
sheet([
 [(met('F7_5_hip50_tor2eq_yaw20'),'renders/R_f75h50y20_front.png'),
  (met('F8_75_hip50_tor2eq_yaw20'),'renders/R_f875h50y20_front.png'),
  (met('F10_hip50_tor2eq_yaw20'),'renders/R_h50y20_front.png'),
  (met('F11_25_hip50_tor2eq_yaw20'),'renders/R_f1125h50y20_front.png'),
  (met('F12_5_hip50_tor2eq_yaw20'),'renders/R_f125h50y20_front.png')],
 [(met('F10_hip50_tor2eq_yaw20_pitch12'),'renders/R_h50p12_profile.png'),
  (met('F10_hip50_tor2eq_yaw20'),'renders/R_h50y20_profile.png'),
  (met('F10_hip50_tor2eq_yaw20_pitch5'),'renders/R_h50p5_profile.png'),
  ('pitch-12 frontal','renders/R_h50p12_front.png'),
  ('pitch-5 frontal','renders/R_h50p5_front.png')],
],'sheets/folha_p3_pitch_v8.png',
  header='P3long 7,5/8,75/10/11,25/12,5 hip50 tor2eq yaw20 frontal + pitch alvo -12/-7,4/-5 perfil/frontal')

# 4) Groin inteiro + quarter (centro nao empilhar)
sheet([
 [('candidato groin inteiro','renders/R_h50y20_groin.png'),
  ('hip37,5 groin inteiro','renders/R_h375y20_groin.png'),
  ('hip62,5 groin inteiro','renders/R_h625y20_groin.png'),
  ('controle F12,5q90 groin inteiro','renders/C_f125y20_groin.png')],
 [('candidato quarter','renders/R_h50y20_quarter.png'),
  ('yaw25 quarter','renders/R_h50y25_quarter.png'),
  ('controle F10q90 groin inteiro','renders/C_f10q90y20_groin.png'),
  ('V30 f080 sem equiv. perna inteira','v30_f080.png')],
],'sheets/folha_groin_quarter_v8.png',cw=520,ch=560,
  header='GROIN INTEIRO sem crop + 3/4: candidato x fracao x controles (centro nao empilhar pelve)')

# 5) Sem casaco: sem roupa verdade, afastado
sheet([
 [('candidato frontal SEM CASACO','renders/S_h50y20_front.png'),
  ('candidato 3/4 SEM CASACO','renders/S_h50y20_quarter.png'),
  ('candidato perfil SEM CASACO','renders/S_h50y20_profile.png'),
  ('candidato groin SEM CASACO','renders/S_h50y20_groin.png')],
 [('controle F10q90 frontal SEM CASACO','renders/S_f10q90y20_front.png'),
  ('controle F10q90 perfil SEM CASACO','renders/S_f10q90y20_profile.png'),
  ('controle F10q90 groin SEM CASACO','renders/S_f10q90y20_groin.png'),
  ('V30 f080 sem equiv. perna inteira','v30_f080.png')],
 [('controle F12,5 frontal SEM CASACO','renders/S_f125y20_front.png'),
  ('controle F12,5 3/4 SEM CASACO','renders/S_f125y20_quarter.png'),
  ('controle F12,5 perfil SEM CASACO','renders/S_f125y20_profile.png'),
  ('controle F12,5 groin SEM CASACO','renders/S_f125y20_groin.png')],
],'sheets/folha_sem_casaco_v8.png',cw=520,ch=560,
  header='SEM ROUPA VERDADE body_010 oculto excecao rotulada: frontal/3-4/perfil/groin afastado candidato x controles')
