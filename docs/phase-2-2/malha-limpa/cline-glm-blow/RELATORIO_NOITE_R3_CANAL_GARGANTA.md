# Noite R3 GLM — canal vaginal dentro dela + garganta por dentro (2026-12-17)

Agente: GLM/Cline. Base lida e ponto de partida: HEAD `6b91db5`
(`rose/menu-v2`, inclui a Noite R1 `c2b9eb7` e a auditoria 0.1). Sem commit
e sem push — diff deixado na árvore para revisão. Nada foi enviado ao
Claude. Uma única rodada, sem loops infinitos: a leva foi medida
antes/depois com o mesmo método e o que não ganhasse seria revertido
(a leva ganhou; §3 e §4).

## 1. Refs, guias e skills lidos (com caminhos) e como apliquei

### 1.1 Referências e documentos versionados

| Ref | Caminho | Como apliquei |
|---|---|---|
| AGENTS/CHECKPOINT/GUIDELINE/VALIDATION | `AGENTS.md`, `CHECKPOINT.md`, `GUIDELINE.md`, `VALIDATION.md` | Regras duras (rosto intocado, peça nunca encolhida, dobra só inserida, teto 60 mm, folha antes/depois, reverter o que não ganhar, sem S25 sem aparelho); baseline antes de mudar (VALIDATION §princípios) |
| Plano GLM blow | `docs/phase-2-2/malha-limpa/cline-glm-blow/PLANO_GLM_BLOW_REFERENCIAS.md` | Guardas de canal (lateral; reverter se piorar), variantes a não repetir, método de folha antes/depois com mesma câmera/luz |
| Relatório camada 2 | `docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_CAMADA2_BLOW_ESSENCIA.md` | Declarou "canal vaginal não entrou — exige rodada própria com medição de canal vaginal antes/depois": é exatamente o escopo desta rodada |
| Relatório noite R1 | `docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` | Estado de partida da garganta (folga 0,8+5,0·frac^1,15 mm, selo, dobra 11,2°, engasgo), formato de relatório e o molde da sonda de bins |
| Auditoria 01 | `docs/phase-2-2/malha-limpa/cline-glm-blow/AUDITORIA_01_CONTEXT_O.md` | §2.2 (canal vaginal sem relatório de fechamento; 2 PNGs de patch não commitados = estado ambíguo, não tomados como aprovados) e §4 itens 5–6 ("canal vaginal — rodada própria com medição antes/depois"; não repetir dívidas) |
| Lista consolidada | `docs/phase-2-2/lista-consolidada-gaps-0.1.md` | §"Ajuste geral do pênis": tamanho normal duro é teto, nunca diminuir; canal/garganta adaptados e dentro do corpo dela; dobra só inserida; mecanismo único |
| Raio-X versionado (doc) | `docs/phase-2-2/malha-limpa/blow-rosto/BLOW_GROSSA_RAIOX_2026-12-16.md` | Estado da garganta/canal na base, método tri×tri e o botão Raio-X (só garganta; "o canal vaginal mantém o material autorado") |
| Bins de canal | `docs/phase-2-2/malha-limpa/blow-rosto/cabeca_*_canal_garganta.bin` (+ `selo/`) | Formato dos bins do pipeline (uint32 n + floats + índices) reutilizado pela sonda desta rodada |
| Pipeline de medição | `docs/phase-2-2/malha-limpa/blow-rosto/blow_frame.gd` + `cross.py` | `cross.py` (triângulo×triângulo, sem teto) usado como está; `blow_frame.gd` é o molde da sonda de bins |
| Pasta canal-adaptado | `docs/phase-2-2/malha-limpa/canal-adaptado/editar_canais.py` | A intenção da adaptação (raio 48–56 mm, linha central, fundo y~1,10) — usada como pista; a verdade medida foi o prim no GLB (§2) |
| Refs blow novas | `docs/phase-2-2/reference_frames/blow_novas/README.md` + `folha_d9988248.jpg`, `folha_5edcd3fc.jpg` (+ 12 frames) | Lidas inteiras; regras que continuam valendo (garganta alarga por dentro, peça curva só inserida, teto com engasgo, rosto intacto) |
| Malha limpa / sandbox boca | `docs/phase-2-2/malha-limpa/README.md`, `blow-rosto/RELATORIO.md`, `blow-rosto/CAVIDADE_BUCAL_2026-12-16.md`, `blow-rosto/ROSTO_PRESERVADO_2026-12-16.md`, `blow-rosto/SANDBOX_BOCA_{CLAUDE,V2,V3}_2026-12-16.md` | Rotas de rosto descartadas (não empilhar campo analítico); decisão `8bc40b1` (face não pinada); smoothstep da fase rasa e limite de olhar 16° não reabertos |
| Doc interno | `DynamicInteraction/game/ui/menu_v2/internal_anatomy.gd` (cabeçalho e comentários) | O contrato do canal ("Peca no tamanho ORIGINAL… quem se adapta e o canal") — a declaração antiga estava em desacordo com o GLB (§2) |

### 1.2 Imagens de raio-X versionadas — AUSÊNCIA declarada

`find` por `*xray*`/`*raio*` no repo inteiro retorna só o documento
`BLOW_GROSSA_RAIOX_2026-12-16.md`, o teste `tests/blow_grossa_xray_test.gd`
(+ `.uid`) e os `.uid` soltos — **não existe nenhuma imagem de raio-X
versionada no repo**. Os prints citados naquele documento ficam fora do repo
(regime do `reference_frames/README.md`). Trabalhei só com docs/bins/testes
de canal existentes e com os renders desta sessão (scratch); nenhuma
referência de imagem foi inventada.

### 1.3 Skills e guias

- Lidos e aplicados: `AGENTS.md`, `GUIDELINE.md`, `VALIDATION.md`,
  `CHECKPOINT.md`; padrão de folha
  `docs/phase-2-2/malha-limpa/folha_base.py` (PIL, colunas rotuladas,
  célula "SEM RENDER" quando falta) — replicado em
  `monta_folha_r3.py` (scratch).
- **Skills do Muse: não existem no repo nem no Codespace** (`find` sem
  resultado; os relatórios sandbox boca v1–v3 são relatos, não skills).
  Declaro e não invento.

## 2. O que mudou (arquivos alterados)

**1 arquivo** — só a tabela de parâmetros do canal no pipeline
(`git diff --stat`: 1 arquivo, 15 inserções, 5 remoções). Nenhum vértice
de rosto, nenhuma malha, nenhuma fonte, nenhum osso H16, nenhuma peça
encolhida, nenhum campo analítico novo, nada de câmera/arte:

- `DynamicInteraction/game/ui/menu_v2/internal_anatomy.gd` —
  `CANALS["vaginal"]` realinhado ao prim `canal.vaginal` do `hibana.glb`
  **medido nesta sessão** (48 anéis × 24 segmentos, anéis lidos pelo
  `TEXCOORD_0.v`, linha central por TLS nos centros dos anéis):
  - `entry` (0, 0.872, −0.004) → **(0, 0.9575, 0.047)** — boca real do tubo;
  - `axis` (0, 0.62, 0.79) → **(0, 0.9962, −0.0874)** — eixo real (quase
    vertical; o declarado era 45° para a frente);
  - `length` 0.253 → **0.140** (fundo real (0, 1.0974, 0.0354));
  - `deep_axis` (0, 0.99, −0.12) → **(0, 0.9966, −0.0827)** — corda medida
    entrada→fundo (o tubo real é retilíneo, desvio ≤ 6 mm);
  - `radius` [[0,.048],[.3,.056],[.7,.052],[1,.042]] →
    **[[0,.0333],[.31,.0432],[.64,.0348],[1,.0282]]** — perfil medido
    (raio médio por anel: 33 mm na boca, pico 43–45 mm a 20–45 mm,
    28 mm no fundo).
  - `friction` 0.55, `bone` DEF-spine e a capacidade vaginal 115 mm
    (`CAPACITY_M`) **intactos**; o dicionário `garganta` **intocado**
    (zero mudança de garganta no código).

**Defeito que a leva corrige (medido, não intuído):** a declaração antiga
descrevia o tubo pré-adaptação. Os vértices do prim começam a ~70 mm da
`entry` antiga ao longo do eixo antigo, então `_collect_canal_skin("vaginal")`
não classificava anel de entrada (`entry_i 0` — reproduzido em sonda:
0/157 verts) e **toda a mira e medição vaginal caíam no fallback
`target_world` (osso DEF-spine)**, ~95 mm abaixo da boca real do tubo.
A coleção de pele agora funciona (`[PoseStage] canal pele vaginal:
entrada 556 verts, meio 161 verts` na ride; 552/183 amazon; 552/183 ass).

## 3. Medidas antes × depois (Godot 4.7.2 real, mesmo método)

Sonda `medida_r3.gd` (scratch, molde `blow_frame.gd` + `medida_noite1.gd`
da R1): fases do ciclo, bins `.bin` da peça/cabeça/canal e `cross.py`
(triângulo×triângulo, o mesmo da CAVIDADE_BUCAL/R1). `ANTES` = base
`6b91db5` (corrida `antes2` com o diff em `git stash`, restaurado e
confirmado); `DEPOIS` = corrida `depois2`. Ritmo **1,10 Hz**
(18 frames @ 19,8 fps), loop contínuo — pose intocada
(`blow_grossa_xray_test` PASS).

### 3.1 Canal vaginal (ride): a peça entrou no canal de verdade

Métrica nova e decisiva — vértices da peça **dentro do furo do tubo**
(distância radial < raio local do tubo a ±8 mm de profundidade; bins
skinned do prim):

| Fase | ANTES dentro/total | DEPOIS dentro/total | ANTES ponta along/radial (mm) | DEPOIS ponta along/radial (mm) |
|---|---|---|---|---|
| t00 | 7/4445 | **461/4445** | 79,1 / 87,6 | 146,1 / 58,8 |
| t25 | 2/4445 | **578/4445** | 72,0 / 96,9 | 146,9 / 31,0 |
| t50 | 0/4445 | **483/4445** | 63,6 / 107,1 | 146,6 / 41,3 |
| t75 | 6/4445 | **299/4445** | 73,5 / 90,7 | 125,0 / 60,6 |

Na base, a ponta ficava **87,6–107,1 mm fora do eixo do tubo real** — a
"penetração" da base era medida contra o canal fantasma; a peça não estava
no canal (0–7 vértices dentro). Depois, a haste/glande ocupam o tubo
(299–578 vértices dentro) e a ponta chega a 125–147 mm do introito
(tubo de 140 mm; teto vaginal 115 mm opera por cima — §3.5).

`canal_state` (agora no eixo de pele real, que antes nem existia p/
vaginal): profundidade 97,6/93,3/92,0/73,6 mm (t00/t25/t50/t75), lateral
24,8/4,1/16,7/30,6 mm — sob o limiar de entrada `ENTRY_ALIGN_MAX_LAT`
(35 mm). O `squeeze_mm` médio subiu 1,5 → ~9,5 mm (o perfil real é mais
estreito que o declarado) e a fricção de palco lê 0,2 → 1,6–1,9 no status —
consequência honesta do tubo real (monotonia/lubrificação: teste PASS).

### 3.2 Clipping peça × canal triângulo×triângulo por fase (ride, `cross.py`)

| Fase | ANTES cruz/verts/pior mm | DEPOIS cruz/verts/pior mm |
|---|---|---|
| t00 | 0 / 0 / 0,0 | 853 / 245 / 141,6 |
| t25 | 0 / 0 / 0,0 | 539 / 185 / 144,4 |
| t50 | 0 / 0 / 0,0 | 573 / 191 / 105,1 |
| t75 | 0 / 0 / 0,0 | 439 / 141 / 120,0 |

Leitura honesta: ANTES = **0 cruzamentos porque a peça estava fora do
canal** (não é mérito). DEPOIS = a peça ocupa o tubo e a parede toca a
haste: o furo real (33–45 mm) é mais estreito que a peça original
(raio 48–55 mm) — é a regra "a peça não se encolhe; quem cede é o canal",
aqui registrada em número. Reduzir esses cruzamentos pede alargar o raio
do prim no GLB (malha/fonte — fora desta rodada por regra; §10).

### 3.3 Guardas das outras poses vaginais (contra o tubo REAL)

A lateral antiga (12,9/12,3 etc.) era medida contra o canal fantasma —
sem significado físico. Radial da ponta ao eixo do tubo real (bins
da sonda `medida_guarda.gd`):

| Pose/fase | ANTES radial (mm) | DEPOIS radial (mm) | ANTES dentro | DEPOIS dentro |
|---|---|---|---|---|
| amazon t00 | 108,3 | **72,9** | 0 | 0 |
| amazon t50 | 156,5 | **136,8** | 0 | 0 |
| ass t00 | 136,1 | **103,1** | 0 | 0 |
| ass t50 | 151,7 | **82,2** | 0 | **135** |
| cum t00/t50 (estado) | lat 10,0 | 11,9 | — | — |
| boner t00/t50 (estado) | lat 41,0/26,3 | **7,3/23,7** | — | — |

Todas as poses ficaram **mais perto do canal real**; nenhuma regressão
contra o tubo verdadeiro. Residual: amazon/ass continuam com o par fora
do furo (o track/sep delas foi afinado contra o canal fantasma) — roda
própria (§10). Folha de composição (`ant/dep_amazon_t00`,
`ant/dep_ass_t00`): ele fica mais junto/abaixo dela; sem quebra de
silhueta nem mão nova no rosto — leitura na §6.

### 3.4 Garganta: mantida com número (zero mudança de código)

O diff não toca `CANALS["garganta"]` nem o remapeamento do tubo. Medido
antes/depois na mesma sonda — **idêntico**:

| Fase | Prof. antes→depois (mm) | Lateral | Dobra (alvo) | Folga do tubo a 55 mm |
|---|---|---|---|---|
| t00 | 31,4 → 31,4 | 0,5 → 0,5 | 4,3° → 4,3° (1,1°) | 8,9 → 8,9 mm |
| t25 | 44,7 → 44,7 | 0,2 → 0,2 | 4,4° → 4,4° (7,1°) | 16,8 → 16,8 mm |
| t45 | 57,3 → 57,3 | 0,0 → 0,0 | 11,1° → 11,1° (11,8°) | 20,2 → 20,2 mm |
| t50 | 57,9 → 57,9 | 0,0 → 0,0 | 11,2° → 11,2° (11,9°) | 19,7 → 19,7 mm |
| t75 | 44,9 → 44,9 | 0,1 → 0,1 | 4,5° → 4,5° (7,2°) | 16,8 → 16,8 mm |

- **Alargamento por dentro com a profundidade** (refs novas): folga
  8,9 → 20,2 mm entre rasa e funda — mantido.
- **Dobra só inserida, reta/dura ao sair**: rasa/saindo 4,3–4,5°, funda
  11,1–11,2°, volta a 4,5° em t75 — mantido.
- **Limite 60 mm com engasgo/retração sem deformar o rosto**: ensaio
  forçado (`--gag=1`) disparou igual nas duas corridas (`fired: true`,
  pico 90,0 mm, `limite garganta: retracao de 25 mm` ×3); rosto sem pino
  por decisão `8bc40b1` (`ROSTO_PRESERVADO_2026-12-16.md`); os
  cruzamentos do fundo forçado são do tipo/magnitude da fase funda
  normal (relato R1 §3.7, método re-executado nesta rodada).
- Clipping peça×garganta: os bins de garganta desta rodada
  (`cabeca_*_canal_garganta.bin`) são comparáveis aos versionados em
  `blow-rosto/`; o estado é o da R1 (canal 43/56/62 por fase — R1 §3.2),
  sem regressão (renders idênticos, §5).

### 3.5 Vaginal também agora respeita teto com retração

Com a peça dentro do canal de verdade, o teto vaginal de 115 mm
(`CAPACITY_M`) ficou alcançável no ciclo e o V4 barrou:
`limite vaginal: retracao de 25 mm` — 1 disparo no ensaio (na base, 0:
a peça nunca chegava perto). É o mecanismo "o canal barra/retrai, nunca
atravessa o corpo" funcionando pela primeira vez na vaginal.

## 4. Renders (Godot real via xvfb-run, mesmo palco/câmera/luz)

- `render_r3.gd` (scratch): ride palco t00/t50, **raio-X interno do canal**
  e blow_grossa com o **raio-X de garganta do palco** (pipeline existente,
  meta `xray_on`) t45 — ANTES (`antes2`) e DEPOIS (`depois2`).
- Como **não há raio-X vaginal no pipeline** (o botão cobre só a garganta,
  por decisão do doc da raio-X: "o canal vaginal mantém o material
  autorado"), o raio-X interno da vaginal desta folha é **override de
  material só na sonda** (pele translúcida + `canal.vaginal` rosa
  destacado) — não entrou no jogo.
- 0 `SCRIPT ERROR` nos dois logs de render.
- Folha montada no padrão `folha_base.py`:
  **`/home/codespace/blow-scratch/r3/folha_r3_antes_depois.png`**
  (1280×3120; ESQ = ANTES `6b91db5`, DIR = DEPOIS r3; 6 linhas: ride
  palco t00, ride raio-X t00/t50, amazon t00, ass t00, blow raio-X t45).

## 5. Leitura visual da folha (lida inteira antes de concluir)

- **Ride raio-X t00/t50 (a prova da rodada):** ANTES — a peça (contorno
  escuro) entra em diagonal por baixo e a ponta fica **fora/abaixo do
  tubo rosa**; o canal vazio. DEPOIS — a haste sobe **dentro do tubo
  rosa** e a glande aparece no fundo do canal nas duas fases; a
  penetração interna finalmente corresponde ao que o status diz.
- **Ride palco t00:** composição mantida (ela na mesa, ele atrás/baixo);
  o corpo dele acompanha o par; sem roupa furada nova; status
  "canal vaginal 98 mm · fricção 1,8".
- **Amazon t00:** ele mais recolhido embaixo dela; perna/silhueta
  legível; sem clipping novo visível.
- **Ass t00:** ele sobe alguns cm junto da nádega dela (o par translada
  com a mira real); leitura ainda de trás com a coxa dela na frente; sem
  mão no rosto, sem furo de pele novo visível a esta escala.
- **Blow raio-X t45:** idêntico antes/depois — a garganta não mudou
  (confirma §3.4).

## 6. Testes (Godot 4.7.2 headless, pós-mudança)

| Suíte | Resultado |
|---|---|
| `internal_anatomy_test` | `RESULT PASS` ("ride ponta dentro do canal (118 mm, lateral 13 mm)", "blow glande dentro da garganta (60 mm, lateral 0 mm)") |
| `v4_contact_limit_test` | `RESULT PASS` (tetos 60/115 mm, estados de contato) |
| `blow_grossa_xray_test` | PASS, `FAILURES 0` |
| `teste_controles_02` | PASS (entrada+grossura, mão dele, toque manual; exit 0) |
| `male_body_toggle_test` | `RESULT PASS` |

Nenhuma asserção afrouxada; nenhum teste editado. `erection_model_test`
continua com as 2 falhas pré-existentes de `d6b9831` (fora do escopo,
pré-condição do 0.2, `PLANO_GLM_BLOW_REFERENCIAS.md` §4.3).

## 7. Variantes rejeitadas / limites

- **Armadilha de método (registrada):** a primeira corrida "depois"
  sobrescreveu os bins da base (mesmos nomes de arquivo) — detectada por
  números idênticos na comparação; refeito com sufixo por tag
  (`peca_<tag>_<fase>.bin`). O `cross.py` nesta sonda é lento com a peça
  dentro do canal (~10 min/fase) — as fases t25–t75 fecham no
  `cross_canal.txt` do scratch.
- Não houve variante de código rejeitada nesta rodada: a leva é uma
  realinhagem medida de tabela; a alternativa "manter a declaração
  antiga" é o estado da base, já medido acima como o defeito.
- **Sem prova no Galaxy S25** (não há aparelho nesta sessão) — critério
  final continua sendo o do Lucas no aparelho (`VALIDATION.md`).
- **Residuais declarados:**
  1. **Cruzamentos peça×parede vaginal** (853 em t00): o furo real
     (33–45 mm) é mais estreito que a peça (48–55 mm). Fundação = alargar
     o raio do prim `canal.vaginal` no GLB em Blender (malha/fonte —
     proibida nesta rodada).
  2. **Amazon/ass fora do furo** (radial 72–137 mm): track/sep delas foi
     afinado contra o canal fantasma; melhoraram contra o tubo real, mas
     ainda não entram. Rodada própria de re-aim por pose (folha ON).
  3. **Cauda do tubo da garganta** ("balão/aba atrás do pescoço") —
     topologia do prim autorado; é malha/fonte, não parâmetro (dívida de
     `garganta-centrar`/`loop-cbb1072`, não repetida aqui).
  4. Os 2 PNGs de patch não commitados
     (`assets/hibana_patch_vagina_anus*.png`) continuam na árvore sem
     relatório que os meça (auditoria §5.7) — não usados como referência.
  5. `pior_mm` do `cross.py` em tubo aberto lê profundo demais (teste de
     plano em superfície côncava aberta); o número primário desta rodada
     é a contagem de cruzamentos + vértices dentro do furo.

## 8. Custo

Nenhum nó, malha, passe ou processo novo no jogo: a leva muda constantes
de uma tabela existente (`CANALS["vaginal"]`), já lidas por
`_collect_canal_skin` / `_update_canal` / mira. A coleção de pele vaginal
passa a executar (antes falhava em silêncio) — uma passada por carga de
pose, mesma ordem da que a garganta já fazia. Tick novo não foi medido;
suítes e renders no mesmo tempo das rodadas anteriores.

## 9. Caminhos do scratch (fora do repo, nada versionado)

- Folha: `/home/codespace/blow-scratch/r3/folha_r3_antes_depois.png`
- Sondas: `r3/medida_r3.gd`, `r3/medida_guarda.gd`, `r3/render_r3.gd`,
  `r3/render_guarda.gd`, `r3/monta_folha_r3.py`
- Medidas: `medida_antes.json`/`medida_antes2.json` (base),
  `medida_depois2.json` (r3); logs `medida_*.log`, `render_*.log`,
  `teste_*.log`, `guarda_{ant,dep}.log`
- Bins: `peca_*`, `cabeca_*`, `vag_*` (sufixo por tag); cross em
  `cross_canal.txt` (peça×canal por fase)
- Renders: `antes2_*` / `depois2_*` (ride/amazon/ass/blow)

## 10. Próxima leva sugerida

1. **Alargar o furo do `canal.vaginal` no GLB** para o calibre da peça
   (raio alvo ~ raio local da haste + folga fina, como a garganta já
   recebeu) e re-medir os cruzamentos peça×parede por fase — fecha o
   residual 1 sem tocar a peça.
2. **Re-aim de amazon/ass** contra o tubo real (folha ON por passo,
   guarda de radial < 35 mm), reaproveitando esta sonda.
3. **Cauda da garganta** (malha/fonte, dívida antiga) e o **zoom de
   garganta no raio-X** só para medir (R1 §11.4).
4. **Versionar as sondas** (`r3/*.gd`) em
   `docs/…/cline-glm-blow/sondas/` — a auditoria §5.1 já pede; esta
   rodada reconstruiu o instrumento porque ele não está versionado.
