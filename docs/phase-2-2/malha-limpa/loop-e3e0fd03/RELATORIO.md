# Lineart/entrada vagina+anus (2026-12-17)

Base `e3e0fd03` autorizada por Lucas apos aviso. Pedido: lineart de
contorno nos labios/anus e vagina legivel como entrada com
profundidade/interior, refs b1/81.

## Variantes rejeitadas
- GLB patch (forcas 0,7/1,0/1,3): quase identico ou risco escuro
  assimetrico; patch ocluido por maos/pele. Nao empurrado.
- Overlay alto/caricato e inclinado: fora do lugar / some de tras.

## Entregue
Geometria procedural em `pose_stage.gd` (como anel labial), ancorada
entre `DEF-ass.L/R`: contorno escuro dos labios, labios rosa em
relevo, fenda/interior escuros recuados, anel do anus acima. Escala
0,85, 100 mm abaixo do meio das bandas, 120 mm posterior; abre com
o morph `opening` (largura +45%, fenda +220%). Visivel sem roupa ou
na pose `opening`; roupa cobre nas outras.

## Prova
Folha `folha_final_lineart_entrada.jpg` (scratch): refs b1/81 em
cima, antes/depois mesma camera/tempo/luz. Entrada clara entre as
maos na opening aberta e na base de tras; anus com anel acima.
Residual: no palco 3/4 o overlay fica atras das maos/coxa e le
parcial; forma ainda oval estilizada vs refs.

Testes PASS: internal_anatomy, teste_controles_02,
blow_grossa_xray, male_body_toggle, v4_contact_limit.
Render final 0 SCRIPT ERROR. GLB intacto (md5 base).
