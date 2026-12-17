# Opening loop13 sobre b7fef01a (2026-12-17)

Residuais atacados: entrada badge no zoom, polegar pendura,
perfil prateleira. Refs b1/81, folha antes/depois mesma camera
em scratch opening-loop-b7fef01a-2026-12-17/folha_ref_antes_depois.jpg.

## Diagnostico
Sonda sem lineart (escala 0): asas rosa laterais sao fragmentos
do patch/morph da malha, e o retangulo preto e o vao entre
coxas/pelve que os discos cobrem. Recuar os discos (variante A)
expoe o retangulo: rejeitada.

## Variantes renderizadas/lidas
- A entrada recuada/menor: retangulo preto atras. Rejeitada.
- B entrada alta (oy 0,092->0,070) menor (0,72): anus vira ponto
  flutuante. Ajustada.
- C labios em relevo (rotacao y +-0,38, espessura z 0,016),
  escala 0,76, oy 0,080, anus y 0,040, rosa mais pele: entrada
  sobe p/ o sulco, menor, menos badge plano. Ficou.
- D polegar z -+0,30 ao abrir + escala 0,82: espinho pendurado
  some, polegar recolhe contra a banda. Ponta do polegar aberta
  y 0,931->0,967, x 0,044->0,047. Ficou.
- E DEF-ass rot/escala perfil: quase identico. Revertida.
- F morph 0,82: perfil levemente menos pontudo, mas enfraquece
  a abertura contra a ref. Revertida.

## Medidas/testes
Sem mudanca canal/morph/patch. Testes PASS: internal_anatomy,
teste_controles_02, blow_grossa_xray (FAILURES 0),
male_body_toggle, v4_contact_limit, pose_registry_contract;
0 SCRIPT ERROR no render final.

## Residual
Entrada ainda procedural/badge no zoom maximo com asas rosa do
patch/morph; perfil com prateleira (morph/malha, nao escala).
Sem prova S25; 0.1 aberto.
