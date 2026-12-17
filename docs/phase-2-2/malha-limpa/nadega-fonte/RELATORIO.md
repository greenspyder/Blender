# Nadega redondinha na geometria (2026-12-16, sobre 26b3604)

Lucas: so deixar mais redondinha; parar de empilhar campo.
Fonte limpa conferida no Blender (`hibana_base.blend`, body.011 REST):
perfil de largura redondo (xmax 0,145->0,180->0,158 de baixo p/ cima),
mas o GLB atual ja carrega volume posterior maior que a fonte
(largura 500 mm, profundidade 157 mm) autorado em rodadas que Lucas
pediu — reconstruir a pipeline inteira regrediria H16/rosto/patch/
canal assentados. Entao a forma foi autorada na geometria do GLB
derivado da fonte limpa (base restaurada 6e8ea8b), uma deformacao
simples (`editar_nadega_fonte.py`, forca 0,85), sem camada nova de
campo: topo da esfera cai suave p/ lateral, bojo esferico por banda,
sulco do topo raso (fenda escura so embaixo), asa da coxa afunila,
dobra curva e fundo pendendo no centro, patch folha vertical.
Pele+roupa+panties juntos (vestido nao vaza); morph opening e delta
relativo e carrega a forma. Centro baixo/canal intocados.

Variantes renderizadas e lidas: forca 1,0 sem sulco raso (degrau no
topo, rejeitada), dose de campo 0 (leitura quase identica: forma e
geometria+pose, nao campo), envelope largo (maos atingidas,
rejeitada). Mantida a 0,85 com envelope limitado. Reaplicado sobre
cbb1072 (frentes paralelas) com os mesmos 19020 vertices movidos e
render pos-rebase conferido.

Medidas (repouso, posterior): largura y0,82 427->378 mm, y0,90
493->438, y0,98 500->485, y1,06 407->368; profundidade y0,90
154->166 mm. Patch 70,8x166,5 -> 56,7x175,0 mm (folha vertical).

Folha referencia b1/81 x antes/depois (zoom tras, perfil, palco,
sem roupa, mesma camera) lida inteira: sulco mais fino/curto, patch
mais estreito, asas menores, perfil pendendo redondo. Residual
honesto: topo ainda plano, plano diagonal embaixo, maos em garra —
melhorou, nao fechou contra b1/81. Proximo passo e a casca
topo/baixo na fonte com a pipeline, nao mais campo.

Testes PASS: blow_grossa_xray 14/14, v4_contact_limit,
internal_anatomy, teste_controles_02, male_body_toggle 9/9.
0 SCRIPT ERROR nos renders. Sem prova no S25; 0.1 aberto.
