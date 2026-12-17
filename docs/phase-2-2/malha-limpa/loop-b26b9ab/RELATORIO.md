# Loop b26b9ab — sulco continuo suave, patch teardrop, maos cheias

Criterio folha: so sobe o que ganha da base `b26b9ab` na mesma
camera/luz, ref b1/81 em cima, sem roupa. Folha final lida
inteira antes do push.

## Diagnostico

- Sulco quase invisivel na `opening`: dose 0. Ligar dose 0,55
  sem mais nada mudou 0,08% dos pixels da aberta — o importador
  descarta COLOR_0 da skin (AO nunca chegava) e o morph
  `opening` sobrescreve a normal base (gradiente sumia ao abrir).
- Patch: dois lobos com coracao rosa do anus acima e chama
  palida no interior central.
- Maos: pontas abertas x166-167mm, leque em chevron palido.

## O que mudou

1. `buttock_sulco.gd`: `opening` dose 0,38 so normais/AO, sem
   deslocar a casca boa (d=0 nesta pose); recria ARRAY_COLOR
   branco na body_011 e liga vertex_color no material/override;
   gira tambem a normal do blend shape. Variantes lidas: dose
   0,55/AO 0,62 lia sombra larga cinza; 0,42/0,52 ainda larga;
   0,38/0,46/sigma 24mm = sulco continuo suave do topo ao anus.
2. `editar_patch_teardrop.py` (versionado): perfil x por altura
   (topo 0,62, meio 1,00, fundo 0,86), anus estreita/achata/
   clareia, interior central aprofunda. Base+morph juntos.
3. Maos (`hibana_opening.gd`): giro 0,52/+-0,38, aducao maior,
   curl 0,68/0,92/0,68. Pontas abertas x149-154mm agrupadas
   sobre a coroa. Variante giro 0,68/curl menor lia pior
   (pontas x125-133, mao solta no perfil) e foi descartada.

## Leitura da folha

- Aberta/fechada atras: sulco continuo suave ligando topo,
  anus e patch, sem fenda nem pontos; patch teardrop mais
  estreito no topo, interior mais fundo; maos agrupadas.
  Melhor que a base b26b9ab.
- Perfil: silhueta intacta. Palco: sombra do sulco ainda
  larga no 3/4, maos ainda palidas/leves contra b1/81.
- Base/ride/amazon/ass/boner sem roupa: sem regressao visivel
  nova (sulco da base ate le melhor); canal ride 88mm/lateral
  2,5mm, amazon 55/13,7, ass 42/9,6, boner 66/25,1.

## Residuais honestos

- Interior ainda tem chama palida central e fio preto abaixo;
  anus pequeno. Maos longe das maos cheias b1/81. Nao e
  fechamento de bunda/vagina/anus.

Testes PASS: internal_anatomy, teste_controles_02,
blow_grossa_xray, male_body_toggle, v4_contact_limit;
0 SCRIPT ERROR nos renders. Sem prova no S25; 0.1 aberto.
