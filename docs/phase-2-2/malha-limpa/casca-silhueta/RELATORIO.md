# Casca silhueta + mao palco (2026-12-16, sobre cd044c9)

Lucas autorizou processar mesmo com o aviso; melhorar a partir
da base boa, sem empilhar campo. Residual de cd044c9: topo
largo/prateleira de tras, baixo asa curta na fechada, mao
distante do palco garra leve.

Medido no GLB (posterior z<-40mm): xmax 193mm em y0,90 ->
232 em y0,94 -> 224 em y0,98 -> 188 em y1,06 (degrau de
quadril); baixo xmax 176 em y0,82 com canto para fora (asa).
Uma deformacao simples de silhueta na geometria
(`editar_casca_silhueta.py`, forca 1,6; variante 1,0 lida no
print e reforcada): x externo recolhe no degrau do topo e no
canto de baixo, fundo sobe um pouco. Pele+roupa+panties;
patch/canal/centro/profundidade intocados; morph carrega.
Depois: xmax y0,90 181, y0,94 206, y0,98 199, y1,02 194,
y1,06 184; baixo y0,82 160, y0,86 167. 2.743 vertices,
max 25,8mm.

Mao do palco: aducao e curl um pouco mais fortes em
`hibana_opening.gd` (alvo do seat intacto). Pontas abertas:
indicador x195mm, mindinho x202mm, leque 12->7mm.

Folha ref b1/81 x antes/depois (zoom tras aberta/fechada,
perfil, palco, sem roupa, mesma camera) lida inteira: topo
mais pera/redondo, asa menor, perfil intacto. Base/ride/
amazon renderizadas sem regressao visivel. Residual honesto:
melhorou, nao fechou — de tras ainda slab retangular com
cantos baixos, maos ainda leem garra palida contra b1/81.
Proximo passo segue casca na fonte com pipeline, nao campo.

Testes: v4_contact_limit, internal_anatomy, teste_controles_02,
male_body_toggle PASS; blow_grossa_xray 1 FAIL na frente
paralela da blow na mesma worktree (boca alvo 84 vs 96mm,
arquivos nao tocados aqui). 0 SCRIPT ERROR nos renders.
Sem prova no S25; 0.1 aberto.
