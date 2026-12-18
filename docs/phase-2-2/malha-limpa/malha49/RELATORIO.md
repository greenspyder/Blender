# malha49 — franja 6 clumps, mecha split, olho/blush, bico, tronco/espinho (2026-12-18)

Base `d9966cad` (malha48). Prints guardados pro pacote final (ordem de Lucas).
Folha/renders/variantes em `~/workspace/scratch/malha49-2026-12-18/`
(`base_d9966cad`, `candA_franja5`, `candB_mecha_split`,
`candC_olho_blush`, `candD_bico`, `candE_final`, `candF_final`,
`final_defaults`, cmpABCD/cmpE/cmpEF, folha).

## Pesquisa/rota
Cabelo em tempo real fecha por camadas: cap/base opaca, breakup e detalhe,
com silhueta conferida enquanto as camadas acumulam; pular o estudo da
referência é causa comum de cabelo chapado/capacete
(https://hexarstudios.com/blog/real-time-hair/hair-cards-real-time-characters-guide/).
A mesma rota aparece como hair cap + base/mid/detail cards, com curva/twist
e checagem de silhueta frente/lado/trás
(https://dreamyartworld.com/blog/how-to-make-realistic-hair-cards-for-game-characters).
No Godot, alpha scissor/hash evita sorting de alpha blend; hash é a rota de
cabelo realista e scissor costuma servir melhor ao estilizado
(https://godot.nfalperen.org/tutorials/3d/standard_material_3d.html).
Aplicação aqui: não baixar a folha inteira (escalpo já abriu nas malha43/44/47);
reduzir 7→6 clumps largos, alongar pontas e manter layer traseira alta como
fundo. Mecha lateral vira 2 clumps afunilando na fonte (`LOCK_SPLIT` default),
sem remendo novo. Contato segue runtime.

## Variantes renderizadas/lidas no Godot real (funda+rasa, mesma câmera)
- A franja 5 clumps (`CLUMPS=5`, `TIP=0,034`, drop 4 mm, topo chato):
  clumps largos e pontas baixas, menos pente; mas ponta central cobre
  sobrancelha/olho demais na funda — forte demais, moderado no final.
- B mecha split (2 clumps/lado): massa única quebra em duas pontas
  afunilando; orelha pálida expõe mais — ganho com ressalva.
- C olho/blush (`EYE_X=1,42/Y=1,14/IRIS=1,10`, blush X1,75/Y1,55/A0,32):
  olho maior semicerrado e rosa mais largo/macio — ganho claro.
- D bico/aréola fonte (aréola R48 mm elíptica, gradiente do bico mais
  largo): bico rosa mais legível na paisagem, sem mancha — ganho modesto.
- E combo moderado A+B+C+D + runtime (`TORSO_YAW=0,34`, ORG 0,30,
  comissura −0,052/centro 0,86): franja menos pente, mecha separada,
  olho/blush melhores, tronco mais de frente, espinho menor; orelha ainda
  exposta demais.
- F final E + mecha split larga (`LOCK_CX=0,120`, `LOCK_HALFW=0,044`,
  gaps menores, len 180 mm): duas mechas afunilando cobrindo melhor a
  orelha, sem voltar à massa única. Nenhuma variante feia/engraçada entrou.

## Bake reprodutível/refatoração
Defaults de `bake_rosto_glb.py` = malha49 (`LOCK_SPLIT` default on; CAP segue
experimental off). Base malha48 reproduzida por md5 (`d39f9d45...`) antes de
mexer; GLB final sem envs md5 `11b09bcb...`, igual ao `candF_final`.
Render `final_defaults` igual ao F (0 px >10 nas três vistas).

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° inalteradas;
diff final×base >10: 102.886 px funda / 105.618 px rasa / 81.661 px paisagem.
PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
`male_body_toggle`, `pose_registry_contract`. Sem prova no S25, 0.1 aberto.

## Residual honesto
Franja em 6 clumps mais baixa, mas topo ainda alto/espinhoso vs ref; mecha
split afunilando, ainda com ponta fina; olho desenho planar/triangular na
malha; blush largo mas localizado; bico/aréola na fonte pequenos na
paisagem; tronco diagonal leve; espinho rosa menor no contato (runtime).
Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar.
