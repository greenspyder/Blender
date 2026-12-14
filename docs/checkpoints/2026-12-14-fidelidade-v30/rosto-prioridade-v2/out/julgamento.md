# Julgamento visual — rosto v2 protótipo D (olhado nas 3 folhas)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento
do vídeo ou declarar sem equivalente direto; print isolado não basta;
portão `max_local`; Lucas/PC/S25 portão final.
Hide normativo somente `dress_001*`+`panties_001*` (hidden=11 em todos os
40 renders, probe_godot.json), `body_010*` MANTIDO (casaco visível).
DIAG separado e rotulado: folha perfil DIAGsemcabelo esconde 8 nós `hair_*`
(front/back/lining/veu/costura/cards/topo) só para provar nariz/lábio/queixo;
a touca do head (prim4) permanece — não é validação normativa.
Folhas: `folha_close8_v30.png` sha256
`c8a432e3131f0fd588bd5989effaca9b42d1c620eef92613a8f4cad611db6bd9`;
`folha_tresquartos_perfil_v30.png` sha256
`fd4d5f3fa98af4cdcc23584bb3f1e643a2c4ed9b908927b26ef1e83e38df2779`;
`folha_perfil_DIAGsemcabelo.png` sha256
`32bf8552b930877b7f873d04996ba253269ea0c886c1d1ce6e847e1f85b14805`.
V30: SEM equivalente direto de close base/cum/titjob/amazon/ride/boner
(contexto f_001/f_045 nas folhas); ass/blow sem rosto no stage.
Colunas A/B/C do close8 são renders da v1 (mesmo GLB/câmera, declarados);
D w50/w100, 3/4, perfil e DIAG são renders novos desta frente (40 PNG,
0 SCRIPT ERROR, morph `expr_rosto_M` encontrado em head_002 com peso lido
de volta 0,5/1,0).

## O que confere (olhado)
- **Boca fina atacada de verdade**: A/B/C leem linha fina vermelha nas 6
  poses de close; D w50 já lê lábio cheio e D w100 lê lábio largo/vermelho
  como a folha M — não é só bbox, é a distribuição autorada (espessura
  central + COLOR_0 dos lábios). Cum não regride: cum D lê pálido, olho
  grande, boca cheia.
- **Crista do nariz**: A/C têm crista vertical marcada e ponta projetada
  (close e 3/4); D suaviza progressivamente w50→w100. No DIAG de perfil,
  C tem nariz longo/pontiagudo e D nariz curto, lábio projetado e queixo
  mais curto/redondo — o perfil que a folha normal não provava.
- **Queixo/bochecha**: D encurta o queixo longo/pontiagudo de A/B/C e enche
  a metade inferior; rosto menos estreito/alongado, sem tocar olhos
  (delta olho = 0,0 mm; olho ciano idêntico nas colunas).
- **3/4 (35°) prova o que o perfil normal não prova**: nariz/lábio/queixo
  legíveis sem esconder cabelo em base/cum/titjob.

## O que NÃO confere / limites
- **Perfil normal continua ocluído** pelos cards laterais nas 3 poses
  (só pontinha de lábio do D aparece) — frente cabelo depois17, dose
  aberta; aqui só DIAG rotulado + 3/4 provam perfil.
- D w100 pode passar do ponto no frontal: nariz quase some e a boca lê
  forte/grande vs V30 contexto; w50 lê intermediário. **Dose A/B/C/D e
  peso do morph NÃO decididos — Lucas julga nos prints.**
- Cabelo capacete/bandas/franja reta inalterado nas 5 colunas (delta
  cabelo = 0 por desenho, sem empilhar com depois17); linha de costura
  pescoço/mandíbula visível no close D base.
- Nada integrado/commitado/pushado; H16 estacionado intocado.
