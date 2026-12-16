# Anatomia interna — canal vaginal + garganta (frente 5, noite 2026-12-16)

Base `93cb669`. Folha padrao ref x jogo antes: scratch
`frente5-roupa-interna-2026-12-16/folha1_interna_ref_x_jogo_antes.png`
(ref b1dbcb3e/81209057/V30 ato 3 em cima; jogo opening/ride/blow
embaixo): interior era desenho plano, canal 0 faces.

## Autorado no hibana.glb (`editar_interna.py`, reproduzivel)
- Canal vaginal: tubo com rugas, introito (0, 0,872, -0,004) ->
  fundo de saco (0, 1,002, 0,040), 15,2 cm, raio 15,5-18,5 mm
  (peca r=22-24 mm: aperto/friccao), prim nova em body.011 com
  target `opening` (anel alarga com os labios), pesos
  DEF-ass.L/R -> DEF-spine. Furo real no patch (277 tris removidos
  no introito) — sem ele o patch solido cobria o canal.
- Garganta: tubo do fundo da boca (0, 1,598, 0,074) -> (0, 1,465,
  0,002), 17,5 cm, raio ~19-21 mm, prim nova em head.002, pesos
  DEF-spine.006/DEF-jaw_master -> DEF-spine.005.
- Cor por vertice escurece com a profundidade; material fosco.

## Lido em render (sem roupa, luz do jogo)
- opening aberto zoom: interior com profundidade e centro escuro
  no lugar certo, anus acima; anel de lineart no introito (residual).
- base fechada: sem espinha vazando pelo sulco/frente (v1 vazava,
  corrigido em v2-v5: raio menor, curva mais alta, entrada menor).
- blow/base rosto: garganta nao vaza; boca fechada nao mostra
  (lingua cobre no blow — residual de leitura, nao de geometria).

Residuais: lineart desenha o anel do introito; fenda escura fina
na frente da pelve sem roupa; garganta so legivel com boca bem
aberta/sem lingua na frente.
