# Loop 7299540 — sombra do sulco, chama/fio, mãos (2026-12-16)

Critério: só sobe se a folha ref b1/81 × antes/depois, mesma
câmera/luz, sem roupa, ficar visivelmente melhor que a base
`7299540`. Folha lida inteira antes do push.

## Diagnóstico por isolamento
- A "chama pálida" central não é o patch: pintando o material
  `patch` de verde, a chama continua — é pele atrás do buraco
  central do patch. Recolorir o patch (variante descartada, GLB
  revertido) não mudava um pixel.
- A sombra larga triangular do palco 3/4 é plano/normal da face
  inferior, não só AO: estreitar o AO mudou 2-4% dos pixels.

## Mudanças
1. `buttock_sulco.gd` (opening): gradiente do sulco estreito
   (parede sigma 0,038→0,024, AO sigma 0,024→0,013 com k 0,55,
   dobra AO 0,18→0,06, coroa/dobra normais ×0,45) — sulco
   contínuo sem sombra larga. Sombra interior estreita na pele
   atrás do patch (sigma 0,006, y 0,795-0,895) apaga a chama
   branca; vira interior escuro. Canal/patch intocados.
2. `hibana_opening.gd`: giro da mão 0,52→0,72, curl
   0,68/0,92/0,68→0,82/1,05/0,78, adução maior — dedos juntos
   pressionando a coroa, menos aranha/pálidos. Pontas abertas
   x149-154→150-158 mm, y 963-972→981-992 mm (sobre a coroa).

## Verificação
- Folha ref × antes/depois lida: chama branca sumiu (interior
  escuro), mãos agrupadas sobre a coroa, sulco contínuo mantido,
  perfil intacto. Base/ride/amazon/ass/boner sem regressão nova
  (pair quebrado pré-existente).
- Canal: ride 88 mm/lateral 2,5; amazon 55/13,7; ass 42/9,6;
  boner 66/25,1 — sem regressão.
- Testes PASS: internal_anatomy, teste_controles_02,
  blow_grossa_xray (FAILURES 0), male_body_toggle,
  v4_contact_limit. 0 SCRIPT ERROR nos renders.

## Residual honesto
Sombra triangular da face inferior ainda larga no palco 3/4
(geometria/normal do morph, não AO); fio preto abaixo do patch
segue (lineart/vão entre coxas); ânus pequeno; mãos ainda
pálidas contra b1/81. Não é fechamento de bunda/vagina/ânus,
sem prova no S25, 0.1 aberto.
