# Física de contato ROSE

Estado: vigente (2026-12-22, rascunhado sobre a ponta `fda54382`).
Dono único de: o que é contato runtime, quem alimenta/lê os canais
e as regras que os canais obedecem. Medidas moram em `ESTADO.md`,
receita de teste em `RODAR_E_TESTAR.md`, onde mora o código em
`phase-2-2/GUIA_IA_CODIGO.md`. Os números de rigidez/amortecimento
de cada canal moram no código (`contact_physics.gd`) — este
documento não os copia: número duplicado diverge. Se o código
divergir daqui, o código manda e este documento se corrige.

## Princípio (decidir antes de qualquer alteração)

Contato é física do motor em runtime, nunca forma congelada nem
pose autorada: selo labial, bochecha acompanhando a boca, língua,
saliva, garganta/canal esticando ao diâmetro da peça, peça
gelatinosa curvando inserida e reta/dura fora, massa abrindo onde
penetra, jiggle e apoio. Pose autorada (`poses/hibana_*.gd`) é só o
alvo; a camada de contato decide contato, limite e reação por
cima. Boca congelada sem ler aberta foi o erro que criou esta
regra. Rosto intacto primeiro: nunca deformar o rosto só pra
inserir a peça; queixo/mandíbula nunca avançam — quem puxa os
lábios na retirada é a peça, por física.

## Onde mora e fluxo de um quadro

- `DynamicInteraction/game/ui/menu_v2/contact_physics.gd` — canais
  mola-amortecedor, passo fixo de 240 Hz. É biblioteca pura: recebe
  contato medido, devolve alvos e valores suavizados; não conhece
  cena nem malha.
- Quem alimenta: `_update_contact_physics(delta)` no
  `pose_stage_core.gd` mede o contato real da peça por quadro
  (profundidade, raio da haste no plano do lábio, lateral,
  velocidade, aproximação, controles) e chama
  `ContactPhysics.targets_from_contact({...})`; em seguida
  `_contact_phys.step(delta, targets)` avança o acumulador de
  passo fixo 240 Hz (teto anti-espiral de 50 ms por quadro;
  nasce no alvo, sem salto no primeiro quadro).
- Quem lê: o palco lê `value("<canal>")` já suavizado pela mola
  e aplica em osso/morph/vértice. O selo é híbrido na ponta
  `fda54382`: morph `boca_abre`/bolsa oral na malha fonte **e**
  helpers runtime em `pose_stage.gd` — `LipRing` toroidal no eixo
  da haste (ligado por padrão; `RIM_TORUS=0` desliga),
  `LipPadTop/Bottom` visíveis quando o rim está desligado e
  `OralCavity` como fundo. Não declare anel/pads/cavidade
  aposentados sem conferir o código. Nenhuma pose lê canal
  direto; pose que
  precisa de reação pede contato medido, não fase autorada:
  a boca responde ao contato, não ao relógio da pose.

## Entradas de `targets_from_contact` (contato medido)

| Chave | Significado |
|---|---|
| `pose_id`, `canal` | Pose e canal anatômico (`garganta` no foco atual, `vaginal`, ou `""` sem canal) |
| `depth_m` | Profundidade inserida (m); além do limite anatômico não entra |
| `shaft_r_m` | **Raio** real da haste no plano do lábio (m) — diâmetro usado como raio saturou a abertura (0.0.5ie) |
| `lateral_m` | Desvio lateral do eixo; fora do eixo abre parcial, além do limite bloqueia a entrada |
| `speed_mps` | Velocidade da peça: avanço antecipa abertura/língua/saliva, retirada puxa lábio (`lip_pull`) |
| `signed_dist_m`, `approach_speed_mps`, `mouth_was_open`, `gap_p10_mm` | Sensor de aproximação: distância com sinal + tempo-até-contato + alinhamento + histerese; parado a 2 cm abre só um pouco, rápido longe abre antes. `gap_p10_mm` é o vão lábio–superfície medido que realimenta a abertura (só engajado e com métrica sã) |
| `lubrication`, `friction` | Lubrificação/atrito do contato (satisfação ≡ fricção, só depois de boca/canal/clipping lerem certo) |
| `body_speed_mps` | Velocidade do corpo: jiggle só com movimento, parado é zero |
| `buttock_l/r`, `breast_l/r` | Controle do jogador por lado (0–1); nádega também recebe a abertura autorada da pose |
| `support`, `fluid_amount` | Apoio (0–1, por pose) e quantidade de fluido depositado (0–1) |
| `hand_pressure` | Pressão de mão (0–1) aceita por `targets_from_contact`; o palco ainda não a alimenta — `hand_mass` hoje deriva de nádega/seio |

## Canais de saída (alvo 0–1 salvo nota; valor lido via `value()`)

Lista completa conferida contra `CHANNELS` na ponta `fda54382`
(31 canais). Com sinal (−1 a 1): `cheek`, `hair`, `cloth`,
`lip_pull` e todos os `*_jiggle`.

- Boca/garganta (`blow_grossa`, foco vigente): `mouth_open`
  (abre pelo diâmetro/profundidade e por antecipação),
  `_mouth_aperture_mm` (abertura em mm, alvo medido — não
  confundir com a fração), `cheek` (bochecha acompanha o selo;
  boca solta é defeito), `tongue` (pressiona sob a haste),
  `saliva`, `lip_pull` (com sinal: retirada > 0, avanço < 0,
  parado = 0), `throat_widen` e `throat_bend` (garganta estica e
  curva pra baixo antes do pescoço; peça curva dentro, nunca sai
  pela nuca), `eyelid` (semicerrada com teto — olho visível e
  grande, nunca apaga), `hair`.
- Corpo (só regressão até a `blow_grossa` fechar): `buttock_l`/
  `buttock_r` (cada lado separado, bandas partem lateralmente,
  nunca cratera/afundar; atenção: "_l"/"_r" do jogo é espelhado
  vs esqueleto), `breast_l`/`breast_r` (sem aperto inicial
  forçado — titjob começa sem aperto, aperto é do jogador),
  `cloth` (lag da roupa), `support` (apoio), `hand_mass`
  (mão-massa/agarre), `fluid` (escorrimento por gravidade após o
  depósito), `reaction` (reação por magnitude do estímulo:
  comprimento + grossura, não tempo) e jiggle por região
  (`breast/buttock/thigh/belly/arm/calf/forearm/shoulder/neck/
  hip/hand/trunk/foot_jiggle`), todos zero com corpo parado.
- Diagnóstico fora dos canais: `targets_from_contact` também
  devolve `_mouth_aperture_mm`, `_mouth_prox`, `_mouth_ttc_s` e
  `_mouth_signed_dist_mm` (sensor), lidos pelo palco para
  medição — não são canais de mola.

## Regras que não regridem

- Medidas e os 29,8 mm fora aceitos por Lucas: ver `ESTADO.md`. Não
  encolher a peça além do autorizado nem passar do limite
  anatômico pra "resolver" no canal.
- Nada de colisão peça × corpo inteiro (performance dura):
  corpo reage nos contatos reais; penetração abre onde penetra,
  guiada por tamanho/grossura até a capacidade; peça que
  cliparia desliza sobre a pele até a abertura e recentraliza.
- Canal novo nasce com: entrada medida nomeada, teto anatômico,
  teste em `contact_physics_test.gd` provando resposta ao contato
  (e zero/parado quando for o caso) e linha neste documento.
  Parâmetro sem teste de contato vira dose — dose saturando é
  sinal de ir à topologia/fonte, não de apertar mais o canal.

## Prova

Testes mínimos da área (receita em `RODAR_E_TESTAR.md`):
`contact_physics` (canais/alvos/limites, sem palco),
`blow_opening_contact` (selo e abertura no palco real),
`blow_grossa_xray`, `internal_anatomy`, `male_body_toggle`,
`pose_registry_contract` — PASS, FAILURES 0, 0 `SCRIPT ERROR`,
mais folha lida no Godot real. Sem prova no Galaxy S25, nada
está aprovado.

Conferido ao aplicar (2026-12-22, ponta `fda54382`): lista de
canais/entradas contra o cabeçalho e `CHANNELS` de
`contact_physics.gd`, fluxo contra `_update_contact_physics` no
core e selo contra `pose_stage.gd`.
