# Estado vigente ROSE

Estado: vigente (2026-12-23 madrugada, atualizado sobre a ponta `7c70064`).
Este documento é o dono único de: ponta/foco, medidas que não
regridem, decisões pendentes e residuais nomeados. Um fato, um dono —
receita de teste mora em `RODAR_E_TESTAR.md`, folha em `FOLHA.md`,
bake em `BAKE_MALHA.md`, código em `phase-2-2/GUIA_IA_CODIGO.md`.
Se o código divergir daqui, o código manda: corrija este documento
no mesmo tipo de commit ou declare a divergência.

## Ponta e foco

- Repo `greenspyder/Blender`, branch `rose/menu-v2`. A ponta muda a
  cada rodada: confira `ls-remote` antes de agir; worktree velha
  não é a ponta. (Ponta ao escrever: `7c70064`.)
- Hibana, Menu V2 (`DynamicInteraction/game/`, Godot 4.7.2).
  V1/BUBUROSTO/Burnice: legado preservado, não é o foco.
- Foco vigente (Lucas, 2026-12-21): terminar só a `blow_grossa`,
  física e aparência, até igual à referência técnica adaptada ao
  3D; `opening`/`amazon`/`ride`/`titjob` só checagem de regressão.
- 0.1/0.0.5 abertos (~65% na última avaliação conjunta). Fecha só
  quando Lucas julgar prints sem roupa fiéis ao lado das
  referências na mesma pose. Sem prova no Galaxy S25, nada está
  aprovado; teste verde e métrica sem ganho visual não contam
  como progresso visual (ganho externo pago integra mesmo interno,
  regressão visual nunca).

## Medidas que não podem regredir (`blow_grossa`)

| Medida | Valor vigente | Leitura |
|---|---|---|
| Funda | 109,6 mm (t=1,40) | Lucas 2026-12-27: sem entrar até as bolas (134,0 e 111,8 ainda demais) e às 12:41 "Pode ser uns 100 mm a funda" — teto 110 (Lucas 15:17: 90 era limite de entrada, peca volta ao tamanho original sem escala oral), média 95,3 (t=1,17) e retirada 41,9 |
| Lateral | 0,0 mm | Desvio lateral da peça no eixo; peça recentraliza, não atravessa |
| Dobra | 90,0° na funda / 2,5° na retirada | Curvatura da peça gelatinosa inserida (reta e dura fora, curva com a garganta dentro, visível no raio-X ancorado nela); medido no canal: `bend_deg` 90,0 em t=1,40 e 2,48 em t=0,95 (2026-12-22) |
| Retirada | 37,0 mm | Fase de retirada: boca acompanha/suga, bochecha afunda, lábios puxados pela peça por física; queixo/mandíbula nunca avançam |
| Fora na funda | haste visível antes das bolas | Lucas 2026-12-27 corrigiu a leitura de 2026-12-22: entrar até as bolas é demais; julgar na folha/S25 se 109,6 mm é o ponto |

Lacuna honesta de glossário: relatórios antigos medem
"profundidade 125,93 mm" na funda com definição diferente da
"funda 150,9 mm" acima. As duas definições (origem, eixo, fase do
ciclo, onde o número é lido no código) ainda não estão escritas
num lugar só — até estarem, não compare números de relatórios de
eras diferentes nem declare regressão/ganho só por eles. Quem
fechar o glossário registra aqui: definição, comando/teste que
mede e relatório que provou o valor.

## Decisões (dono: Lucas)

- **Funda sem ir até as bolas (Lucas, 2026-12-27):** "na
  penetracao total nao deveria entrar ate as bolas, isso é
  demais" — supersede a leitura de 2026-12-22 (29,8 mm fora
  aceito). Endpoint máximo 109,6 mm (teto 110, Lucas 15:17: peca tamanho original, limite de entrada nao encolhimento), média 95,3 e retirada 41,9 proporcionais;
  não encolher além do autorizado nem passar do limite.
- **`blow_grossa` começa parada e fora (Lucas, 2026-12-27):**
  sem animação ativa nem penetração inicial, pra ele testar a
  entrada; botão Animação solta o hold e a entrada rampa ~0,9 s.
  Após a remoção, camada translúcida de baba ao redor da própria
  peça (além dos fios boca→peça), estado molhado de contato.
- **Raio-X mostra a peça mesmo (Lucas, 2026-12-27):** duplicata
  irmã da malha real deformada, não cordão procedural; sonda
  esconder fonte/fantasma provou.
- Prova no Galaxy S25: pendente; sem ela 0.1/0.0.5 seguem abertos.
- **`blow` herdada DEPRECIADA (Lucas, 2026-12-24):** rosto vira
  pra cima sozinho e a peça faz clipping sem sentido. Não
  trabalhar nela até nova ordem; `blow_grossa` é a pose
  principal de boca/inserção. Residuais da herdada (escroto
  frontal na retirada, massa sob mandíbula no perfil, raio-X
  bloco roxo) saem da fila ativa — pose fora de escopo, não
  defeito a corrigir agora. Padronização de contato de
  `73ada87` fica como está, sem iterar nem reverter sem ordem.
- **Altura vagina/ânus (Lucas, 2026-12-24):** desenho runtime
  estava dy-22 mm do meio dos ossos DEF-ass (vagina acima do
  ânus da pele, dy-82; centroide da pele dy-161 base). Fechado
  desce pra dy-110 (entrada do canal ride/amazon a ±6 mm),
  ânus dy-82, separação vertical interior→ânus ~30 mm; pico
  do `opening` apresenta no fundo do sulco como antes.

## Noite 2026-12-22 (cadeia local, rosto forma intocado)

- Rosto revertido pra base `c1e160d` depois que doses de silhueta
  destruíram a forma (julgamento de Lucas); **nenhuma rodada de
  forma do rosto até palavra dele — rosto fica pro Grok**. Porte
  Claude r4 ligado em runtime (`f6517f8`): olho (piscar/pálpebra),
  boca (língua por contato), saliva (ponte física).
- Saliva lê no still (`b80db16`): fio com contas sob a haste +
  gota pendente que forma pelo filme, destaca por volume capilar
  (~55 mm³), cai pela gravidade e achata no peito. Fio deitado na
  haste camufla (diff ~100 px mesmo extremo) — âncora é lábio
  inferior → parte de baixo da haste exposta.
- Gaze tem consumidor (`d6a1f79`): íris desliza sobre o branco na
  superfície `rosto.olho.claude.eye` da `head_002` (a `head_009`
  antiga fica atrás; shader precisa `cull_disabled`, olho longe é
  espelhado). Teto 1,1 mm; semicerrado intacto.
- `blow` herdada padronizada (`b6e7a50`): mesmo perfil de volume
  conservado da `blow_grossa`, compressão antiga (massa sumindo)
  removida; dobra escalada ×0,18 (curva cheia expunha a glande).
- Selo em anel rejeitado na folha: disco radial com perfil de anel
  lê bolha sobre a haste em duas doses; selo vigente segue o disco
  suave combo1. Próxima rota do selo não é dose de disco.
- Noite 2026-12-23 (cadeia local, rosto forma/GLB/bake intocados,
  folha base/atual mesma câmera funda+retirada, medidas canônicas
  intactas 150,9/45,9/0,0/90,0°/2,48°): pad superior ganha massa e
  desce pra haste na retirada (`c890d78`, cobertura radial superior;
  disco de selo maior só manchava a peça e dose nos dois pads lia
  disco rosa — rejeitados); mãos do parceiro assentadas na coxa
  miram pra baixo ao longo da coxa, não pra cabeça dela (`ae54229`,
  garra flutuando na funda amansa); cabelo frontal baixo encurta em
  runtime só na `blow_grossa` (`0897339`, y<1,60 ×0,4 — espeto preto
  no peito some, bob até o pescoço; franja/mecha alta intactas).
  Pads inferiores/língua: doses testadas (língua menor/maior/câmera,
  pad inferior câmera/altura) sem ganho claro ou com oval rosa na
  peça — rejeitadas, valores vigentes ficam. Residual: boca ainda
  estreita na funda frontal, massa marrom cobre a boca, mão ainda
  flutua sem corpo dele (OFF = só mãos+peça), fio fino residual do
  cabelo junto ao pescoço no perfil.
- Runner sem palco: corrida conhecida 91 = 36 PASS / 55 FAIL /
  21 TIMEOUT (2026-12-22/23); lista atual 87 — os 4 diagnósticos
  `*_capture`/`*_diag` saíram do glob padrão (só por argumento).
  Triagem por causa em `RODAR_E_TESTAR.md`: 23/42 FAIL da corrida
  parcial são sparse sem GLB legado, 16 assert legado, 3
  timeout/erro reclassificados um a um (capture = diagnóstico,
  `foundation_fit`/`postural_fidelity` = assert legado nomeado,
  este exit 1 em ~204 s com 11 falhas, TIMEOUT no runner só por
  duração). Guard de asset ausente em `procedural_hands.sync`
  zerou a cascata de `SCRIPT ERROR`.
- Massa labial ancorada no plano de contato (`53b4845`, folha
  base/atual mesma câmera, funda+retirada+perfil): pads viram fita
  fina sem deslocamento pra câmera e o rim encolhe/recua pro plano
  labial — discos rosa sobre a haste na retirada e arco rosa solto
  acima da peça no perfil somem; rosto/GLB intocados, medidas
  canônicas intactas (150,9/45,9/0,0/90,0°/2,48°). Residual do
  selo: cobertura radial superior ainda fraca na retirada e massa
  marrom da peça cobre a boca na funda frontal.

## Residuais nomeados (não redescobrir, não generalizar entre poses)

- `blow_grossa`: boca/rosto quebrando na inserção (julgamento de
  Lucas), cobertura radial aberta, bico no perfil, boca ainda
  estreita/fenda na funda (0.0.5il: altura do rim 43,25 mm,
  +12,2%, lábios mais legíveis, sem fechar), placa lateral,
  bochecha plana longa, franja. Raio-X (2026-12-22): peça
  inserida visível dentro (overlay teal recortado na boca,
  tubo alfa 0,20); residual exposto é o caminho da peça
  horizontal pela bochecha com o tubo descendo vazio pelo
  pescoço — desencontro peça × tubo, geometria/física, não
  render (relatório `RELATORIO_RAIO_X_PECA_2026-12-22.md`).
  Rosto intacto primeiro:
  olho visível e grande, bochecha acompanhando a boca.
- Fora do foco (só regressão até a `blow_grossa` fechar):
  `opening` badge/fenda e vagina fora do meio/abrindo pouco,
  mãos (dedos diagonais/agrupados, ponta da prateleira
  recuada e mão colada na massa no perfil em 2026-12-27;
  prateleira de perfil segue — escala DEF-ass A/B/C não move,
  dono é morph/malha; outline dos dedos encostado quase igual;
  palma pálida era DEF-palm.* fora do tint, tint dividido
  palma/dedos em 2026-12-28; dedos agrupados via aducao/curl do sample da opening em 2026-12-28 — dose no palco diff 0,000%, sample regrava os dedos; garra residual menor; escala de dedo 0,94/segmento no sample em 2026-12-28 encurta a garra longa — 0,88 caco, 0,97 quase igual; pitch DEF-ass ±0,15/+0,30 não fecha a prateleira, rejeitado;
  gota/badge entre as coxas na folha era captura sem
  `_apply_player_controls` — overlay ficava na posição fechada
  enquanto o morph abria; no frame real o desenho assenta no
  sulco, variantes oy/oz mais altas afinam a fenda, rejeitadas
  em 2026-12-28; outline frontal sem trabalho invisível
  0,131→0,086 ms/frame proxy, equivalência 0 px;
  seat das mãos analítico 1 passo/osso em 2026-12-28 —
  iterativo 4/4/3 fazia 22 force_update de 927 ossos/quadro,
  drive opening 0,96→0,41 e process 2,09→1,31 ms/frame proxy,
  folha diff ≤0,055%, OPEN_SEAT_ANALYTIC=0 reproduz base 0 px;
  física de contato com interior em arrays tipados em
  2026-12-28 — dicionário por string 29 canais × 4 subpassos
  custava step 0,140→0,029 e canal opening 0,298→~0,18
  ms/frame proxy, mesma aritmética/ordem, folha diff 0 px;
  parede do canal invisível (strength ≤0,02) não skinna nem
  reconstrói, CANAL_WALL_SKIP=0 volta ao antigo;
  riscos brancos na dobra da coxa ficam sem lineart/outline/
  módulos sulco/flexão, specular/vcol e com abertura 0 —
  dono malha/normais da fonte, não overlay nem material),
  mancha da coxa, massa sob a mandíbula, oval
  escuro na retirada, `amazon` blob.
- Causas já provadas moram nos relatórios
  `phase-2-2/fisica-0.0.5/RELATORIO_005*.md` (mais recente manda)
  e em [`ARMADILHAS.md`](ARMADILHAS.md); não reabra causa provada sem sonda nova.

## Como atualizar este documento

Toda rodada que mudar ponta, medida, decisão ou residual atualiza
a linha correspondente aqui no mesmo commit (ou no commit
só-de-docs seguinte) e ganha uma linha no `INDEX.md`. Medida nova
sem definição não entra: número sem origem vira regressão falsa.
