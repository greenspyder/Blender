from PIL import Image, ImageDraw
import os
CLAUSE = "Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final."
os.makedirs('sheets', exist_ok=True)
def sheet(name, rows, cw=360, ch=480):
    cols = max(len(r) for r in rows)
    img = Image.new('RGB', (cols*cw, len(rows)*(ch+28)+24), (30, 30, 34)); dr = ImageDraw.Draw(img)
    for ri, row in enumerate(rows):
        for ci, (lab, path) in enumerate(row):
            x, y = ci*cw, ri*(ch+28); dr.text((x+6, y+6), lab, fill=(255, 255, 120))
            if path and os.path.exists(path):
                im = Image.open(path).convert('RGB'); im.thumbnail((cw, ch))
                img.paste(im, (x+(cw-im.width)//2, y+28+(ch-im.height)//2))
    dr.text((6, len(rows)*(ch+28)+6), CLAUSE, fill=(255, 255, 255))
    img.save(f'sheets/{name}'); print(name, img.size)
R = 'renders/'
sheet('folha_v30_bracos_v6.png', [
 [('V30 f080 PARCIAL', 'v30_f080.png'), ('V30 f083 PARCIAL', 'v30_f083.png'),
  ('OH v5 f080close', R+'OHv5_f080close.png'), ('OH v6 f080close', R+'OHv6_f080close.png'),
  ('OJ v6 f080close', R+'OJv6_f080close.png'), ('OH v6b f080close', R+'OHv6b_f080close.png')],
 [('OH v3 garra gripclose', R+'OHv3_gripclose.png'), ('OH v4 alta gripclose', R+'OHv4_gripclose.png'),
  ('OH v5 gripclose', R+'OHv5_gripclose.png'), ('OH v6 gripclose', R+'OHv6_gripclose.png'),
  ('OJ v6 gripclose', R+'OJv6_gripclose.png'), ('OH v6b gripclose', R+'OHv6b_gripclose.png')],
 [('OH v5 front', R+'OHv5_front.png'), ('OH v6 front', R+'OHv6_front.png'),
  ('OJ v6 front', R+'OJv6_front.png'), ('OH v6b front', R+'OHv6b_front.png'),
  ('OJ v6b front', R+'OJv6b_front.png'), ('OH v6 quarter', R+'OHv6_quarter.png')],
])
sheet('folha_variantes_bracos_v6.png', [
 [(t+' front', R+t+'_front.png') for t in ['OHv6', 'OJv6', 'OHv6b', 'OJv6b']],
 [(t+' quarter', R+t+'_quarter.png') for t in ['OHv6', 'OJv6', 'OHv6b', 'OJv6b']],
 [(t+' profile', R+t+'_profile.png') for t in ['OHv6', 'OJv6', 'OHv6b', 'OJv6b']],
 [(t+' gripclose', R+t+'_gripclose.png') for t in ['OHv6', 'OJv6', 'OHv6b', 'OJv6b']],
])
sheet('folha_diag_bracos_v6.png', [
 [('OHv6 normativo front', R+'OHv6_front.png'), ('OHv6 DIAG body010 oculto NAO normativo', R+'OHv6diag_front.png'),
  ('OHv6b normativo front', R+'OHv6b_front.png'), ('OHv6b DIAG body010 oculto NAO normativo', R+'OHv6bdiag_front.png')],
 [('OHv6 normativo gripclose', R+'OHv6_gripclose.png'), ('OHv6 DIAG gripclose NAO normativo', R+'OHv6diag_gripclose.png'),
  ('OHv6b normativo gripclose', R+'OHv6b_gripclose.png'), ('OHv6b DIAG gripclose NAO normativo', R+'OHv6bdiag_gripclose.png')],
 [('V30 f083 PARCIAL', 'v30_f083.png'), ('OHv6 f080close', R+'OHv6_f080close.png'),
  ('OHv6b f080close', R+'OHv6b_f080close.png'), ('OHv6 DIAG f080close NAO normativo', R+'OHv6diag_f080close.png')],
])
