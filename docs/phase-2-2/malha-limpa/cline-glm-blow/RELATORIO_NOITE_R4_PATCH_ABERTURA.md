# Noite R4 GLM — patch vagina/ânus e abertura das nádegas na `opening` (2026-12-17)

Agente: GLM/Cline. Base lida e ponto de partida: HEAD `40e5bba`
(`rose/menu-v2`, inclui a Noite R3 do canal vaginal). Sem commit e sem
push — diff deixado na árvore para revisão. Nada foi enviado ao Claude.
Uma única rodada, sem loops infinitos: a leva foi medida antes/depois com
a mesma sonda e o que não ganhou foi revertido (§6 — as duas variantes de
mão saíram da árvore).

## 1. Refs, guias e skills lidos (com caminhos) e como apliquei

| Ref | Caminho | Como apliquei |
|---|---|---|
| AGENTS / CHECKPOINT / GUIDELINE / VALIDATION | `AGENTS.md`, `CHECKPOINT.md`, `GUIDELINE.md`, `VALIDATION.md` | Regras duras (não tocar malha/fonte/H16/rosto, não encolher peça, não empilhar campo analítico, folha antes/depois com mesma câmera/luz, reverter o que não ganhar, sem S25 sem aparelho); baseline medido antes de editar |
| Plano GLM blow | `docs/phase-2-2/malha-limpa/cline-glm-blow/PLANO_GLM_BLOW_REFERENCIAS.md` | Método de folha antes/depois (mesma câmera/luz, lida inteira), guardas de canal, variantes a não repetir, padrão `folha_base.py` |
| Relatório noite R1 | `docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_NOITE_R1_BLOW_FUNCIONAL.md` | Formato do relatório, disciplina "reverter o que não ganhou", residuais honestos |
| Relatório camada 2 | `docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_CAMADA2_BLOW_ESSENCIA.md` | Estado dos overrides de albedo por pose no palco |
| Auditoria 01 (§2.2 e §5) | `docs/phase-2-2/malha-limpa/cline-glm-blow/AUDITORIA_01_CONTEXT_O.md` | §2.2: patch sem relatório-síntese, 2 PNGs não commitados = estado ambíguo (não tomados como aprovados); §5.7: PNGs órfãos enganam o próximo agente |
| Lista consolidada | `docs/phase-2-2/lista-consolidada-gaps-0.1.md` | Item 12 ("patch pequeno/em gravata no zoom máximo; interior do opening menor que a referência") e adição "Opening: patch da vagina ainda não igual às referências no corpo"; regra do pênis (teto, nunca encolher) |
| Opening (doc da frente) | `docs/phase-2-2/malha-limpa/opening/RELATORIO.md` (+ `editar.py`) | Definição do morph `opening` (bandas afastam LATERAL com tanh, sem cratera), refs b1dbcb3e/81209057 e residuais ("ânus coraçãozinho") |
| Nadega-patch | `docs/phase-2-2/malha-limpa/nadega-patch/RELATORIO.md` | Histórico do patch (prim3 gemeo, material `skin.patch.interior`) — pista do isolamento |
| Loops de opening/patch | `malha-limpa/loop-{7299540,b26b9ab,bac7ac5a,fcf2ef84,5c56036a,0e08dff2}/RELATORIO.md` | Estado exato de cada residual na base, valores vigentes dos parâmetros e o método de isolamento por material que repliquei |
| Índice de refs | `docs/phase-2-2/reference_frames/README.md` | Regime do que está fora do repo; "re-renderizar fresco para julgar a ponta atual" — feito |
| Folhas de referência | `docs/phase-2-2/reference_frames/folha_opening.png`, `folha_diagnostica_9poses_53b148d.jpg`, `reference_frames/folhas_poses/RELATORIO.md` | Lidas: alvo do interior aberto (lábios rosados afastados, fenda central estreita, ânus pequeno acima) e a ressalva de renders antigos |
| Estado da pose/palco | `DynamicInteraction/game/poses/hibana_opening.gd`, `ui/menu_v2/pose_stage.gd` (trechos opening), `ui/menu_v2/buttock_sulco.gd`, `ui/menu_v2/realtime_lineart.gd` (consulta) | Parâmetros existentes disponíveis e onde o ciclo dirige o morph |

### 1.2 Refs b1/81 — AUSÊNCIA confirmada e declarada

`b1`/`81` são os vídeos `b1dbcb3e` (1,17s fechada) e `81209057`
(2,50s mão abrindo / 4,33s interior aberto close), citados em
`opening/RELATORIO.md`, no cabeçalho de `hibana_opening.gd` e nos loops.
`find` no repo inteiro e no scratch (`/home/codespace/blow-scratch`) por
`*b1dbcb3e*`/`*81209057*` não retorna NENHUM arquivo — **não existem
frames ou folhas desses vídeos versionados**. Trabalhei só com
`folha_opening.png` (que traz os 3 frames rotulados), os docs listados e
os renders desta sessão; nenhuma referência foi inventada.

### 1.3 Skills e guias

- Lidos e aplicados: `AGENTS.md`, `GUIDELINE.md`, `VALIDATION.md`,
  `CHECKPOINT.md`; padrão de folha `docs/phase-2-2/malha-limpa/folha_base.py`
  (PIL, colunas rotuladas) — replicado em `monta_folha_r4.py` (scratch).
- **Skills do Muse: não existem no repo nem no Codespace** (`find` por
  `*skill*` sem resultado fora de `.godot`). Declaro e não invento.

## 2. Instrumento (scratch, fora do repo)

- Sonda `medida_r4.gd` (`/home/codespace/blow-scratch/r4/`): instancia o
  palco real (`pose_stage.tscn`, pose `opening`), mede por fase
  (fechada ph0,10 / abrindo ph0,325 / aberta-hold ph0,55 do ciclo 0,25 Hz):
  - **fenda/cola**: rim do buraco da casca (`skin.001`) onde o patch
    assenta, em mundo, via skinning real (binds do recurso `Skin` do GLB,
    não o rest — descoberto nesta rodada);
  - **spread do interior** (`canal.vaginal`);
  - **lábios (morph)**: crista do lábio no repouso (rest |x|≈0,0095)
    deslocada pelo blend, antes/depois;
  - **mãos × pele**: pontas (index/middle/ring/pinky/thumb `.03`) vs
    vértice mais próximo da pele, com sinal por normal
    (negativo = dentro = clipping);
  - **guardas de canal** ride/amazon/ass/boner (`canal_state`) e ritmo.
- Render `render_r4.gd`: palco (câmera do jogo) + zoom posterior/interior
  (câmera própria, igual antes/depois), sem roupa, via `xvfb-run`.
- Isolamento: `diag_iso.gd` (pinta superfície), `diag_hide.gd`
  (esconde superfície), `paint_idx` (cor por índice de superfície).
- Folha: `folha_r4_antes_depois.png` (1240×3700, 5 linhas × 2 colunas,
  padrão `folha_base.py`), lida inteira em duas metades antes de concluir.

## 3. Diagnóstico medido na base `40e5bba` (antes de editar)

- **Abertura (guarda)**: cola do patch na casca 7,0/7,1/7,1 mm
  (fechada/abrindo/aberta); crista dos lábios pelo morph 27,1 → 35,9 mm;
  spread do interior 70,0/60,4/53,6 mm. O morph não foi tocado.
- **Mãos**: palma a ~25 mm da pele (apoiada na banda alta), mas as PONTAS
  ficam a **122–155 mm da pele, sinal + (fora)** — dedos apontam para
  baixo-trás e passam ~130 mm por trás da superfície. É a "garra
  flutuante" dos residuais dos loops, agora com número.
- **Blob marrom no interior (isolamento, 4 renders de diagnóstico)**: não
  é `canal.vaginal`, não é `skin.001` (pintadas/escondidas sem remover o
  disco) — é o **patch.mesh.anatomica com vertex colors assados no GLB
  (salmão 0,87/0,60/0,50) escurecidos pelo AO central da opening no
  `buttock_sulco` (k 0,55) e pela luz da cavidade**. O override
  `skin.patch.interior` (linha 5401) não existe na `body_011` (superfícies
  reais: `skin.001`×2, `skin.nipple.005`, `patch.mesh.anatomica`,
  `skin.navel.tint`, `canal.vaginal`).
- **Lóbulos vermelhos nas coxas internas**: cauda do patch
  (`patch.mesh.anatomica`) com a saturação de albedo da opening
  (2,05/1,88/1,88), como já diagnosticado em `loop-fcf2ef84`/`bac7ac5a`.

## 4. O que mudou (arquivos alterados)

**2 arquivos** (`git diff --numstat`: 9 inserções, 4 remoções). Nenhuma
malha/fonte, nenhum vértice de rosto, nada de H16, peça intocada, nenhum
campo analítico novo (só parâmetros de termos já existentes):

- `DynamicInteraction/game/ui/menu_v2/pose_stage.gd`:
  - `canal.vaginal` (opening): albedo (0,78/0,70/0,74) →
    **(1,02/0,90/0,94)** — entrada rosa claro, não "dente" escuro;
  - `patch.mesh.anatomica` (opening): (2,05/1,88/1,88) →
    **(1,80/1,72/1,76)** — menos saturação vermelha nos lóbulos.
- `DynamicInteraction/game/ui/menu_v2/buttock_sulco.gd` (ramo opening):
  - sombra interna da fenda: lerp 0,96 → **0,72** e cor
    (0,24/0,07/0,08) → **(0,30/0,09/0,10)** — fenda escura estreita, não
    mancha marrom;
  - AO central do sulco: k 0,55 → **0,35** (mesmo sigma 0,013).

`hibana_opening.gd` ficou **byte-idêntico à base** (as duas variantes de
mão testadas foram revertidas, §6).

## 5. Medidas antes × depois (mesma sonda, mesmo palco)

### 5.1 Guardas — nada do ciclo/abertura/canal mudou

| Métrica | Base `40e5bba` | R4 dep3 |
|---|---|---|
| Cola do patch (rim casca) fechada/abrindo/aberta | 7,0 / 7,1 / 7,1 mm | 7,0 / 7,1 / 7,1 mm |
| Lábios (crista, morph) fechada→aberta | 27,1 → 35,9 mm | 27,1 → 35,9 mm |
| Spread do interior fechada/abrindo/aberta | 70,0 / 60,4 / 53,6 mm | idêntico |
| Ritmo | 0,25 Hz, ciclo 4 s | idêntico |
| Guarda ride (prof/lateral, t=0,5) | 111,3 / 24,4 mm | 111,3 / 24,4 mm |
| Guarda amazon | 65,6 / 72,1 mm | 65,6 / 72,1 mm |
| Guarda ass | 84,2 / 35,5 mm | 84,2 / 35,5 mm |
| Guarda boner | 56,2 / 26,1 mm | 56,2 / 26,1 mm |
| Mãos × pele (pontas, aberta) | 121,8–154,5 mm fora | idêntico (mãos revertidas) |

Clipping peça×patch/pele: **na `opening` não há peça** (pose dela
sozinha, sem masculino — cabeçalho da pose); o clipping mensurável nesta
pose é mãos×pele e nenhuma ponta está dentro da pele (sinal + em todas).

### 5.2 Interior do patch (o alvo da rodada) — ganho pequeno e medido

Região do disco interior no palco aberto (recorte x395–583, y112–376):

| Métrica | Base | R4 dep3 |
|---|---|---|
| Luminância média | 0,705 | **0,716** (+1,6%) |
| Pixels escuros (lum<0,40) | 16,56% | **16,01%** |
| Pixels marrom-saturados | 2,82% | **2,72%** |
| Pixels mudando vs base | — | 0,36% (zoom interior), 0,17% (palco), 0,13% (zoom aberto), 0,66% (fechada) |
| "Pontos brancos" na região dos lóbulos | 0,050% | 0,050% (sem retorno) |

Leitura honesta: o disco interno lê menos preto/marrom e mais rosado nos
crops e na folha, e os lóbulos das coxas perdem saturação sem o retorno
dos "pontos brancos". É ganho real porém PEQUENO — não fecha o item 12
da lista consolidada.

## 6. Variantes rejeitadas (medidas e revertidas)

1. **Mãos v1 — curl positivo + alvo mais baixo na coroa**
   (`hibana_opening.gd` curl −0,04/−0,05/−0,04 → +0,10/+0,14/+0,10;
   `_seat_opening_hands` alvo y 1,020→0,995, z −0,115→−0,125): as pontas
   FICARAM MAIS LONGE (médio 146,0 → 153,5 mm; middle 152,9 → 161,4).
   Curl positivo gira as pontas para FORA da banda. Revertido.
2. **Mãos v2 — pitch da mão invertido no `OPEN_PULL`**
   (`DEF-hand.L/R` x −0,18 → +0,15): pior ainda (médio 146,0 → 159,5 mm;
   middle 152,9 → 167,4). Revertido. Conclusão medida: com o punho
   apoiado na banda alta e o alvo do IK na superfície, o comprimento da
   mão (escala 1,38) e a orientação da coroa mandam as pontas para o
   vazio; sentar as pontas exige re-aim com folha por passo (loop
   próprio), não ajuste único.
3. **Alavanca só de albedo** (dep, sem o AO): 0,13–0,36% de pixels
   mudando e métricas quase paradas — mantida dentro da leva, mas o
   diagnóstico mostrou que o escuro do disco é vcol×AO×luz, não albedo.

## 7. Testes (Godot 4.7.2 headless, pós-mudança)

| Suíte | Resultado |
|---|---|
| `internal_anatomy_test` | `RESULT PASS` |
| `v4_contact_limit_test` | `RESULT PASS` |
| `male_body_toggle_test` | `RESULT PASS` |
| `blow_grossa_xray_test` | `FAILURES 0` |
| `teste_controles_02` | PASS (asserções visíveis, exit 0) |

0 `SCRIPT ERROR` nas corridas. Não existe suíte específica da pose
`opening` nem do patch (grep em `tests/` sem resultado) — declarado; as
guardas numéricas (§5.1) cobrem o vão.

## 8. Leitura visual da folha (lida inteira antes de concluir)

`/home/codespace/blow-scratch/r4/folha_r4_antes_depois.png`
(ESQ = base `40e5bba`, DIR = R4 dep3; mesma câmera/luz, sem roupa):
- **zoom fechada / zoom aberta**: lóbulos vermelhos das coxas internas um
  pouco menos saturados na coluna R4; nenhum ponto branco novo; resto
  idêntico.
- **zoom interior aberta / palco aberto**: o disco interno lê menos
  preto/marrom e mais rosado; a fenda estreita continua presente; a
  diferença é visível porém discreta.
- **palco fechada**: sem regressão (silhueta intacta).
- Residuais que PERMANECEM (já nomeados nos loops): mãos em garra
  flutuando nas laterais; diagonal da face inferior no zoom; fio preto
  sob o patch; asa/slab; ânus pequeno lendo losango; disco interno ainda
  mais escuro que a ref 81 (4,33s).

## 9. Custo

Nenhum nó, malha, passe ou processo novo: a leva ajusta constantes de
overrides de material e de dois termos já existentes do `buttock_sulco`,
avaliados uma vez por carga de pose. Tick novo não foi medido; suítes e
renders no mesmo tempo das rodadas anteriores.

## 10. Residuais e próxima leva

1. **Mãos** (contato legível, sem garra): as pontas medem 122–155 mm fora
   da pele. Causa medida: orientação da mão + escala 1,38 + alvo do IK;
   2 variantes de parâmetro pioraram. Próxima leva: varredura de
   alvo/orientação COM folha por passo (molde dos loops), ou decidir
   "mão pousada na banda alta" como estado.
2. **Disco interno escuro**: fundação = repintar o vertex color do patch
   aberto no GLB (pipeline `editar_patch_*.py`, malha/fonte — proibida
   nesta rodada). Os parâmetros de palco estão no limite do que clareiam
   sem estourar os "pontos brancos".
3. **Lóbulos/cauda do patch nas coxas**: geometria da cauda no GLB
   (`loop-bac7ac5a` já levou o palco ao limite).
4. **Diagonal da face inferior, asa/slab, fio preto**: topologia/geom da
   casca (dívida de `loop-a14f316`/`b26b9ab`/`0e08dff2`).
5. **Os 2 PNGs órfãos** (`assets/hibana_patch_vagina_anus.png` e `_5.png`
   + `.import`, não rastreados): NÃO commitados — o pipeline versiona
   patch DENTRO do `hibana.glb` (`editar_patch_*.py`), nenhum
   `.gd`/`.tscn` referencia esses PNGs, e a auditoria §5.7 já os marca
   como estado ambíguo. Recomendo remover da árvore ou versionar com
   relatório que os meça; não é decisão desta rodada.
6. **Sem prova no Galaxy S25** (não há aparelho nesta sessão) — critério
   final continua sendo o do Lucas no aparelho (`VALIDATION.md`).

## 11. Caminhos do scratch (fora do repo, nada versionado)

- Folha: `/home/codespace/blow-scratch/r4/folha_r4_antes_depois.png`
- Sondas: `r4/medida_r4.gd`, `r4/render_r4.gd`, `r4/diag_iso.gd`,
  `r4/diag_hide.gd`, `r4/monta_folha_r4.py`
- Medidas: `medida_r4_{base,dep,mao2,diag}.json`, logs `medida_*.log`,
  crops (`crop_*.png`, `cmp_*.png`, `crops_dep3.png`, `zoomblob.png`,
  `crops_blob.png`)
- Renders: `base_*` (antes), `dep_*`/`dep2_*`/`dep3_*` (depois),
  `iso_*.png`/`hide_*.png`/`paint_idx.png` (isolamento)




