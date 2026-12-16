# Nádegas — suavização de facetas geométricas (sobre aa270fe)

Lucas, 2026-12-15 22:18: "formas geométricas saltando pra fora ao invés
de estar tudo junto na malha".

Causa: o campo de volume v5 (gaussiana por banda + alargamento lateral)
gravou cada banda como domo-ilha com anel de vinco, linha da dobra reta
e prateleira lateral — visível no zoom posterior de base/amazon/titjob
e mais forte em ride/boner.

Correção (`suavizar_nadega.py`, reaplicável): suavização de Taubin
60 iterações mascarada na região posterior (y 0,78–1,17, z<0,03,
sulco central atenuado), grafo soldado por posição (duplicados de
costura não separam — a primeira tentativa sem solda abriu losangos
brancos e buracos pretos em ride/boner e foi descartada), difusão de
normais no mesmo grafo, deslocamento limitado a 20 mm. Roupa
(body.010/dress.001) acompanha com a mesma máscara. Patch
(body.011 prim3), H16, cintura aa270fe intactos.

Medido: quadril 0,454 → 0,454; profundidade posterior −0,132 →
−0,133; cintura do tronco inalterada. Deslocamento p95 na máscara
8,9 mm, máx. 15,6 mm (body.011 prim0).

Leitura da folha (zoom posterior antes/depois + 8×4 jogo/forma com
print Blender ao lado; blow/boner/cum/titjob sem print Blender):
anel do domo suavizou e a massa lê contínua em base/amazon/titjob,
duas bandas com sulco preservadas. Restam: linha da dobra ainda
legível na base, prateleira/domo geométrico residual em ride/boner
(silhueta posada), rolo da cintura, patch discreto. 0.1 aberto,
S25 não provado.
