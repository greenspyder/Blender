from PIL import Image, ImageDraw
import os
D=os.path.dirname(os.path.abspath(__file__))
BL=os.path.expanduser('~/workspace/scratch/malha-limpa-2026-12-15/harness/wt/docs/phase-2-2/reference_frames/blender_hibana')
poses=['base','ride','boner','amazon','ass','titjob','blow','cum']
def sheet(cols, out, cw=320, ch=400):
    # cols: list of (label, dir_or_None, view) ; rows=poses
    W=cw*len(cols); H=(ch+18)*len(poses)
    im=Image.new('RGB',(W,H),(40,40,40)); dr=ImageDraw.Draw(im)
    for r,p in enumerate(poses):
        for c,(lab,dirp,view) in enumerate(cols):
            x,y=c*cw, r*(ch+18)
            dr.text((x+4,y+3), f"{p} {view} | {lab}", fill=(255,255,0))
            path=None
            if dirp: 
                cand=os.path.join(dirp,f"{p}_{view}.png")
                if os.path.exists(cand): path=cand
            if path:
                t=Image.open(path).convert('RGB'); t.thumbnail((cw,ch))
                im.paste(t,(x+(cw-t.width)//2, y+18))
            else:
                dr.text((x+10,y+60),"SEM PRINT BLENDER",fill=(255,90,90))
    im.save(os.path.join(D,out)); print(out, im.size)
# forma 8 poses: Blender zpost | forma zpost | forma posterior | forma perfil | forma frontal
sheet([('Blender ref',BL,'zpost'),('combinada forma',f'{D}/render_combinada_forma','zpost'),
       ('combinada forma',f'{D}/render_combinada_forma','posterior'),
       ('combinada forma',f'{D}/render_combinada_forma','perfil'),
       ('combinada forma',f'{D}/render_combinada_forma','frontal')], 'folha_combinada_forma_8poses.png')
sheet([('Blender ref',BL,'zpost'),('combinada jogo',f'{D}/render_combinada_jogo','zpost'),
       ('combinada jogo',f'{D}/render_combinada_jogo','tresquartos'),
       ('combinada jogo',f'{D}/render_combinada_jogo','zfrontal'),
       ('combinada jogo',f'{D}/render_combinada_jogo','zbacia')], 'folha_combinada_jogo_8poses.png')
sheet([('vestida',f'{D}/render_combinada_vestida','frontal'),
       ('vestida',f'{D}/render_combinada_vestida','posterior'),
       ('vestida',f'{D}/render_combinada_vestida','perfil'),
       ('vestida',f'{D}/render_combinada_vestida','zpost'),
       ('vestida',f'{D}/render_combinada_vestida','zfrontal')], 'folha_combinada_vestida_8poses.png')
