#!/usr/bin/env python3
"""02_extracao: frames rotulados dos 2 videos + folha de referencia.
Sem presumir pose equivalente do jogo; rotulo = video/timestamp/vista observada."""
import hashlib, json, subprocess
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
BASE=Path(__file__).resolve().parent.parent; HOME=Path.home()
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
V29=HOME/"workspace/user/media_library/video/b1/b1dbcb3ed10323ee9dd14c7a93034176bce10a74353840522ff46d0518d25aa4.mp4"
V25=HOME/"workspace/user/media_library/video/81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4"
# (video, t, rotulo curto, categoria)
FRAMES=[
 ("V29",V29,0.00,"tras aberta: entradas desenhadas","tras/desenho externo"),
 ("V29",V29,0.75,"tras fechada: bandas redondas divisao","tras/outline divisao"),
 ("V29",V29,1.50,"tras: entradas expostas","tras/desenho externo"),
 ("V29",V29,3.25,"tras fechada: outline/sulco","tras/outline divisao"),
 ("V29",V29,5.00,"tras aberta (peca fora)","tras/abertura bandas lateral"),
 ("V29",V29,6.50,"tras: desenho vagina/anus","tras/desenho externo"),
 ("V25",V25,0.50,"tres-quartos/perfil tras: outline","tres-quartos/perfil"),
 ("V25",V25,1.75,"tras: duas bandas divisao sulco","tras/outline divisao"),
 ("V25",V25,3.45,"tres-quartos: banda/perfil","tres-quartos/perfil"),
 ("V25",V25,4.17,"close: fenda + anus acima, pregas","desenho externo/interior visivel"),
 ("V25",V25,4.58,"close: abertura abre ANTES contato","abertura antes penetracao"),
 ("V25",V25,5.00,"close: glande entra, abertura guiada","abertura guiada tamanho"),
 ("V25",V25,5.42,"close: haste entra, fecha parcial","abertura guiada tamanho"),
 ("V25",V25,6.50,"tres-quartos engajada","tres-quartos/engajada"),
]
frames_dir=BASE/"frames"; frames_dir.mkdir(exist_ok=True)
(BASE/"sheets").mkdir(exist_ok=True); (BASE/"out").mkdir(exist_ok=True)
meta=[]
for vid,path,t,rotulo,cat in FRAMES:
    nome=f"{vid.lower()}_t{t:04.2f}.png".replace(".","_",1) if False else f"{vid.lower()}_t{str(t).replace('.','p')}.png"
    dest=frames_dir/nome
    subprocess.run(["ffmpeg","-v","error","-ss",str(t),"-i",str(path),
                    "-frames:v","1",str(dest),"-y"],check=True)
    meta.append({"video":vid,"t_s":t,"rotulo":rotulo,"categoria":cat,
                 "arquivo":f"frames/{nome}","sha256":sha(dest),
                 "bytes":dest.stat().st_size})
# folha: 4 colunas, rotulo acima de cada frame
cols=4; tw=420; th=300; lab=44
rows=(len(meta)+cols-1)//cols
sheet=Image.new("RGB",(cols*tw,rows*(th+lab)+54),"white"); d=ImageDraw.Draw(sheet)
try: font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",17)
except Exception: font=ImageFont.load_default()
try: font2=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",15)
except Exception: font2=font
d.text((8,6),"Referencia nadegas/pelve - V29 (b1dbcb3e) + V25 (81209057) - JA catalogados spec 2.29/2.25",fill="black",font=font)
d.text((8,30),"Sem pose equivalente presumida do jogo. Interior/canal: so pregas no close V25; canal nao visivel.",fill="black",font=font2)
for i,m in enumerate(meta):
    x=(i%cols)*tw; y=54+(i//cols)*(th+lab)
    d.rectangle([x,y,x+tw-1,y+lab-1],fill=(235,235,235))
    d.text((x+6,y+3),f"{m['video']} t={m['t_s']:.2f}s [{m['categoria'][:34]}]",fill="black",font=font)
    d.text((x+6,y+23),m["rotulo"][:52],fill="black",font=font2)
    im=Image.open(BASE/m["arquivo"]).convert("RGB")
    im.thumbnail((tw-8,th-8)); sheet.paste(im,(x+4,y+lab+4))
folha=BASE/"sheets/folha_referencia_v29_v25.png"; sheet.save(folha)
out={"frames":meta,"folha":{"arquivo":"sheets/folha_referencia_v29_v25.png",
     "sha256":sha(folha),"bytes":folha.stat().st_size,"dimensoes":list(sheet.size)},
     "nota":"timestamps por -ss antes do -i (keyframe-seek aprox.); rotulos de vista observada, sem equivalencia de pose"}
(BASE/"out/extracao.json").write_text(json.dumps(out,indent=1,ensure_ascii=False)+"\n")
print(f"frames={len(meta)} folha={folha} sha256={out['folha']['sha256']}")
