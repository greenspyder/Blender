# Julgamento visual saia v7 (eu olhei as folhas)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Folhas olhadas: `folha_semroupa_v6a_v7.png`,
`folha_complemento_saia_v6a_v7_v30.png` (V30 f_020/f_025/f_077 lado a lado,
**sem equivalente direto** de pose/enquadramento, declarado nos rótulos;
base sem equivalente), zoom ride hip_side/hip_back34 v6a×v7a×v7b.
Hide sem-roupa somente `dress_001*+panties_001*` (probe: 11 meshes ocultas);
`body_010*` nunca no normativo (DIAG separado). Probe confirma target novo
importado: meshes com blend `corr_hip_flex_ride` 8 (v6a) → 11 (v7a/v7b),
incluindo `dress_001_hip_ass`, `dress_001_torso`, `dress_001_torso_x_hip_ass`;
driver ride=1, amazon/base=0.

## O que confere
- Sem roupa: colunas v6a/v7a/v7b idênticas a olho nas 4 poses × front/side;
  `max_local` 0,0 em 16/16 — corpo intocado, controle perfeito.
- Amazon com saia idêntica (`max_local` 0,0 exato); base idêntica a olho
  (`max_local` ≤0,0002, ruído) — driver ride=0 preserva as duas, como
  desenhado. Hem frontal e fenda baixa inalterados (prim principal intocada).
- Ride/boner hip_side/hip_back34 mudam onde o driver manda
  (`max_local` 0,45–0,57), sem farpa nova óbvia nem ponte/membrana;
  v7a×v7b quase indistinguíveis a olho (19/22 renders byte-idênticos) —
  o cap 25×50 mm só afeta poucos vértices, em geral ocultos.

## O que NÃO confere / persiste
- **O buraco de pele central continua visível** no ride/boner hip_side e
  hip_back34 nas 3 variantes, v7a inclusive — no zoom, as manchas de pele
  centrais leem praticamente iguais às da v6a, apesar de os pares de
  fronteira melhorarem (ride >20 mm 23→13/11, máx 100→50/75 mm). Ou seja:
  fechar a fenda entre fragmentos torso/hip_ass **não** fecha o buraco
  visível; a causa dominante restante é corpo atravessando o painel
  (pele por cima/fora da saia branca), não a costura entre fragmentos.
  Longe do V30 (saia curta, justa, segue bunda/coxa; sem equivalente direto).
- Defeitos pré-existentes de corpo/pose/cabelo nas folhas não são desta frente.

Veredito visual: v7 é avanço medido na costura da cintura sem regressão
(corpo/base/amazon exatos), mas **não** é avanço visível no buraco central;
não mostrar como conserto visual. Próximo passo sugerido (não feito):
atacar corpo atravessando painel sem ponte feia. Dose/D2 não decididos,
nada integrado/commitado. Lucas/PC/S25 é o portão final.
