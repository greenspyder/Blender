# Loop 9c4c4fc — sulco fenda, patch coracao, maos garra

Criterio folha: so sobe o que ganha da base boa `9c4c4fc` na
mesma camera/luz, ref b1/81 em cima, sem roupa.

## Diagnostico (isolamento de superficie, Godot real)

- Fenda escura grossa no topo do sulco + losango acima do anus =
  `canal.vaginal` vazando pelo sulco (verde no isolamento),
  parede posterior z=-41mm subindo ate y=1127mm. Nao era AO.
- Patch aberto espalhava x 56->85mm no morph: dois lobos =
  coracao, com coracao rosa menor (anus) acima.
- Maos: pontas abertas x212-220mm fora da banda, leque aberto,
  dedos finos em aranha sobre a coroa.

## O que mudou

1. `editar_canal_patch.py` (versionado): canal base recolhe o
   topo p/ dentro (+z ate 75mm suave desde y=940mm, entrada
   intacta); morph opening estreita o canal em x (-55%) e
   recolhe +35mm; patch morph delta x *0,45 (aberto ~69mm).
   Variantes lidas: morph-only 55mm tirou a fenda da aberta mas
   nao da fechada; base 75mm tirou das duas; estreitar no morph
   tirou o losango da aberta.
2. Maos: alvo do seat mais medial/alto/frente
   (x155+22amt, y995-8amt, z-95-10amt mm), curl menor
   (0,80/1,00/0,75), aducao maior, giro da mao ao abrir
   (0,40/+-0,30) p/ palma contra a banda. Pontas abertas
   agrupadas x~200mm sobre a coroa.

## Leitura da folha

- Aberta atras: sem fenda, sem losango; patch folha vertical
  estreita; maos agrupadas pousando na coroa. Melhor que a base.
- Fechada atras: sem a fenda grossa do topo; restam pontos
  pequenos no centro (anus/patch).
- Perfil/palco: silhueta intacta; mao distante ainda garra leve.
- Base/ride/amazon/ass/boner sem roupa: sem regressao visivel
  nova (par quebrado preexistente); canal ride 88mm/lateral
  2,5mm, amazon 55/13,7, ass 42/9,6, boner 66/25,1.

## Residuais honestos

- Sulco agora quase invisivel: falta o sulco continuo suave das
  refs (gradiente, nao fenda). Pontos escuros pequenos no centro
  fechado e coracao rosa pequeno do anus seguem.
- Patch ainda pequeno/teardrop no zoom maximo, interior palido.
- Maos ainda palidas/finas, garra leve no palco, forca fraca
  contra b1/81. Nao e fechamento de bunda/vagina/anus.

Testes PASS: internal_anatomy, teste_controles_02,
blow_grossa_xray (FAILURES 0), male_body_toggle,
v4_contact_limit; 0 SCRIPT ERROR nos renders.
Sem prova no S25; 0.1 segue aberto.
