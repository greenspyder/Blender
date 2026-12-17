# Salto de largura da nádega

Causa, medida na pose base (skinning do palco, não o arquivo cru):

- DEF-ass não gira em relação ao bind (delta 0). DEF-thigh gira 16°,
  mas a casca ponderada na coxa só anda ~6 mm em |x|. Não é helper
  nem escala de osso.
- O contorno posterior do repouso já salta: max |x| 152 mm em y0,78,
  248 em y0,94, 257 em y0,98, 184 em y1,10. É a massa da pele.
- Por cima, `buttock_boner_forma.gd` somava +35 mm em X na dobra em
  toda pose. Isso voltava a abrir o que a malha fechasse.

Correção na massa, não na borda: cada vértice posterior fora da fenda
(|x| 0,13–0,36, y 0,82–1,08, peso dominante ass/pelve/coxa/coluna)
aproxima do centro da banda (x=±0,09) na proporção em que o contorno
passa da curva lisa. O fundo da dobra (y~0,91) vem um pouco para
frente. O morph `opening` perde 75% do delta X que aumenta |x|; Y/Z
ficam. Patch, fenda, barriga e cintura: delta 0.

Contorno max |x| mm depois: y0,82 180, y0,88 195, y0,94 210, y0,98 211,
y1,04 198, y1,10 184. Sem o degrau 226→257.

O lateral da dobra no corretivo cai de 35 mm para 8 mm. O selo em Z
fica.

Folha (luz do jogo, pose base, sem roupa): no zoom posterior a massa
fica mais pera e a linha da coxa menos cortada; a fenda continua.
Perfil ainda lê prateleira, só um pouco mais suave. Frente: a barriga
e a cintura da malha não moveram; o que muda é o quadril lateral.
