# Rodar e testar a ROSE

Estado: vigente (2026-12-23, falhas conhecidas registradas sobre `0897339`).
Dono da receita executável de testes. Estado/foco/medidas moram no
[`phase-2-2/GUIA_IA_CODIGO.md`](phase-2-2/GUIA_IA_CODIGO.md); mapa de
docs no [`INDEX.md`](INDEX.md); porta de entrada no
[`../AGENTS.md`](../AGENTS.md).

## Pré-requisitos

- Branch `rose/menu-v2` do repo `greenspyder/Blender`; confira
  `ls-remote` antes da rodada — worktree velha não é a ponta.
- Godot **4.7.2**. Nesta máquina:
  `~/workspace/rose-1.4.10/phase-2-1-2/godot-4.7.2/Godot_v4.7.2-stable_linux.x86_64`
  (`--version` → `4.7.2.stable.official.ed1daf0bf`). Em outra máquina,
  qualquer binário 4.7.2 serve; nos comandos abaixo, `$GODOT` é esse
  caminho.
- Projeto: `DynamicInteraction/game/` (`res://` = essa pasta).
  Checkout sparse pode não materializar `assets/` nem `docs/` — antes
  de declarar caminho ausente, confira `git ls-tree -r HEAD <caminho>`.
- Um Godot por vez no mesmo projeto; um dono por área.

## Import (antes do primeiro teste e após trocar GLB)

`--script` **não reimporta**: o cache `.godot/imported` pode servir
malha velha byte-idêntica depois de trocar um GLB. Após trocar
`assets/hibana.glb` (ou outro asset), reimporte antes de testar/renderizar:

```bash
HOME=/tmp/rose-home timeout 300 "$GODOT" --headless \
  --path DynamicInteraction/game --import
```

Não versione `.godot/`, `__pycache__` nem `*.uid` solto gerados aí.
Restaurar o sparse depois de materializar um asset exige apagar
também o cache `.godot/imported/<asset>.glb-*.scn/.md5`: sem isso o
cache serve o asset removido e o teste "passa no sparse" mentindo
(provado 2026-12-23 com `buburosto`/`rig121`).

## Um teste SceneTree

Testes são SceneTree, não gdUnit4: 102 arquivos `tests/*_test.gd`,
todos com `extends SceneTree`, `quit(1)` se houver falha. Comando
(verificado nesta ponta com `contact_physics`: exit 0, `FAILURES 0`,
0 `SCRIPT ERROR`):

```bash
cd DynamicInteraction/game
HOME=/tmp/rose-home timeout 180 "$GODOT" --headless --path . \
  --audio-driver Dummy --script res://tests/contact_physics_test.gd
```

- `timeout` é obrigatório: SceneTree que erra e não chama `quit()`
  trava a lista sem prazo.
- `HOME=/tmp/...` isola config/cache do Godot da máquina.
- Leitura da saída: linhas `PASS <nome>` / `FAIL <nome>`, fecho
  `FAILURES <n>` e exit code 0 só com `FAILURES 0`. Qualquer
  `SCRIPT ERROR` na saída reprova a rodada, mesmo com `FAILURES 0`.

## Testes mínimos da área (blow/contato)

Rodar os seis, um comando por teste trocando o nome do arquivo:

| Teste | Arquivo |
|---|---|
| `contact_physics` | `tests/contact_physics_test.gd` |
| `blow_grossa_xray` | `tests/blow_grossa_xray_test.gd` |
| `internal_anatomy` | `tests/internal_anatomy_test.gd` |
| `male_body_toggle` | `tests/male_body_toggle_test.gd` |
| `pose_registry_contract` | `tests/pose_registry_contract_test.gd` |
| `blow_opening_contact` | `tests/blow_opening_contact_test.gd` |

Critério: todos PASS, `FAILURES 0`, 0 `SCRIPT ERROR`. Mexeu em outra
área, rode também os `*_test.gd` dessa área — não há mapa completo
área→testes além destes seis; na dúvida, o runner abaixo cobre os
sem-palco.

## Runner sem palco

`tests/run_scenetree_no_stage.sh` roda os SceneTree que **não**
instanciam o palco (primeira declaração `extends SceneTree` e fonte
sem mencionar `pose_stage`): 87 testes nesta ponta (`--list`
2026-12-23; eram 91 com os 4 diagnósticos `*_capture.gd`/
`*_diag.gd` dentro do glob padrão — capture sem pasta de saída é
FAIL garantido e diag sem assert é PASS vazio, então diagnóstico
saiu do glob e só roda passado como argumento, `SKIP diagnostico`
na lista). Atenção: dos seis
mínimos, só `contact_physics` e `pose_registry_contract` entram nele;
os outros quatro mencionam `pose_stage` e são pulados (`SKIP`) — o
runner **não** substitui os seis.

```bash
cd DynamicInteraction/game
GODOT="$GODOT" tests/run_scenetree_no_stage.sh --list   # só lista
GODOT="$GODOT" tests/run_scenetree_no_stage.sh          # roda todos
TIMEOUT_SECS=180 GODOT="$GODOT" tests/run_scenetree_no_stage.sh \
  contact_physics_test.gd                               # subconjunto
```

Saída por teste `RUN`/`PASS`/`FAIL`/`TIMEOUT`/`SKIP` e fecho
`RUNNER ran <n> failed <m>`; exit code = número de falhas (2 se nada
rodou ou falta Godot/`timeout`).

## Falhas conhecidas

**Runner sem palco inteiro NÃO está verde (2026-12-22/23, pontas
`98e48a5`→`0897339`): 91 testes = 36 PASS, 55 FAIL, dos quais 21
TIMEOUT de 180 s** (timeout conta dentro do FAIL). A corrida
completa foi morta por SIGTERM aos ~56 min em
`s25_partner_hands_test.gd` com 74/91 iniciados (31 PASS, 42 FAIL,
14 TIMEOUT nos 73 concluídos); o restante (18) rodou em duas fatias
por argumentos em 2026-12-23 sobre `0897339`: 5 PASS, 13 FAIL,
7 TIMEOUT. `SCRIPT ERROR` em massa nos testes velhos fora da
`blow_grossa` (136 mil linhas na corrida parcial; ~26 mil por fatia
do restante) — teste que erra e não chama `quit()` vira TIMEOUT.
Não rerodar o runner inteiro sem necessidade: use fatias por
argumentos e compare com estes números; falha nova fora desta
contagem é regressão da rodada. **Nenhum teste foi afrouxado pra
registrar isto.** Os seis mínimos + mixer + `face_live_porte`
seguem `FAILURES 0`, 0 `SCRIPT ERROR` (2026-12-23, `0897339`) —
falha do runner é dívida dos testes velhos/legado, não da área
`blow_grossa`, mas também não é "aceita": é conhecida e nomeada.
Teste verde ≠ aprovado: sem prova no Galaxy S25, 0.1/0.0.5 seguem
abertos, e métrica sem ganho visual na folha não conta como
progresso.

**Triagem por causa (2026-12-23, sobre `7c70064`, log da corrida
parcial de 74 testes: 31 PASS / 42 FAIL / 14 TIMEOUT / 1 morto):**

- **23/42 = checkout sparse, não regressão.** O sparse exclui de
  propósito `assets/buburosto.glb`, `rig121.glb`, `rig11.glb`,
  `full.glb`, `burnice*.glb` e `assets/hands/**`; teste que instancia
  personagem legado falha no load (`Failed loading resource:
  res://assets/<legado>.glb`) e cascata em Nil
  (`set_blend_shape_value`/`find_bone`, ~26 mil `SCRIPT ERROR` por
  teste, virando TIMEOUT). Por asset: `rig121` 12, `buburosto` 6,
  `buburosto+rig121` 2, `rig11` 2, `full` 1. Rodar esses exige
  materializar o asset no sparse — não "corrigir" o teste.
- **16/42 = assert legado real, 0 `SCRIPT ERROR`** (física/pose
  velha fora da `blow_grossa`): `active_integration`,
  `active_ragdoll`, `adaptive_action`, `adult_oral_climax`,
  `adult_position`, `adult_underdesk`, `balance`, `cloth_gameplay`,
  `cloth_settling`, `dynamic_pose`, `gameplay`,
  `piece_initial_entry`, `piece_size_deprecation`, `player_input`,
  `player_interface`, `presentation_position`. Dívida nomeada;
  só mexer com a área em foco, nunca afrouxando assert.
- **3/42 = timeout/erro sem asset faltando:** `foundation_fit`,
  `posture_capture` (índice 0 em Array vazia), `postural_fidelity`
  (timeout sem erro). Investigar um por vez se a área voltar.
  **Reclassificado 2026-12-23 sobre `babb7df`, um por vez:**
  `posture_capture` e `stability_capture` (esta nos 18 não
  reclassificados) são diagnóstico, não teste: liam
  `OS.get_cmdline_user_args()[0]` sem argumento, erravam e nunca
  chamavam `quit()` — TIMEOUT de 180 s no runner. Guard de uso
  (pasta após `--`, senão `quit(2)`) leva a exit 2 em ~1,5 s com a
  causa nomeada; nenhum assert afrouxado, e o runner segue contando
  FAIL rápido, não PASS. `foundation_fit` hoje **não** dá índice 0
  nem timeout: exit 1 em ~13 s, 0 `SCRIPT ERROR`, 2 falhas
  (`região visível e selecionável Alça/Cós`) — assert legado real:
  o teste espera regiões de ajuste Alça/Cós, mas o perfil padrão
  Hibana não declara `garment_fit_regions` (só `buburosto`/`rose_131`
  declaram, peças `Blusa`/`Calca`), então `cloth.worn.regions` nasce
  vazia (sonda: 5 records `body_010`/`panties_001`, 0 regions).
  Corrigir é autorar regiões da Hibana com folha visual (roupa é
  0.5, fora do foco) ou aposentar o teste como legado — não
  afrouxar o assert. `postural_fidelity` reclassificado
  2026-12-23 sobre `97ad328`: timeout sem erro era duração, não
  trava — `settle` só encerrava cedo com `pose_ok`, então pose fora
  da banda queimava o teto de 840/900 frames (45 settles; em 180 s
  só chegava a 8/20 voltas, sem imprimir falha). As bandas são da
  era Rose (1.4.9.3) e o perfil padrão hoje é Hibana: direta
  `chair` sem apoio de assento, `prone` y 0,75/tronco −0,73 (banda
  y 0,04–0,22), `low_front` y 0,88 (banda até 0,82) — assert
  legado real, não afrouxar nem copiar banda entre personagens.
  Correção no `settle`: estável (y, tronco e apoio parados por
  90 frames após 240) fora da banda encerra e falha nomeado;
  calma só de y foi rejeitada (sai no meio da transição do
  `prone`: 19 falhas contra 11). Resultado: exit 1 em ~204 s,
  0 `SCRIPT ERROR`, 11 falhas (só `apoia` de chair/prone/low_front;
  dy/dtronco de repetição todos dentro). No runner padrão
  (180 s) segue TIMEOUT por duração conhecida — isolado, usar
  `timeout 300`. Corrigir de verdade é autorar bandas/apoio da
  Hibana com folha, fora do foco `blow_grossa`.
- **Gêmeo `buburosto_postural_fidelity` (2026-12-23):** neste
  checkout sparse ele nem chega ao settle — sem `buburosto.glb`,
  exit 1 em ~13 s com 3 falhas nomeadas pelo guard de personagem.
  Materializando só esse asset + `--import` (removido depois, sparse
  restaurado): base exit 1 em 191 s, 0 `SCRIPT ERROR`, 5 falhas
  (rear/prone em transição e perturbação). O guard copiado ao pé da
  letra do `postural_fidelity` foi **rejeitado**: 217 s e 6 falhas —
  exigir tronco/apoio parados na saída ok faz chair/prone queimarem
  o teto apoiando, e estável sem joelho/peito encerra o rear aos
  241 frames com joelho ainda a caminho. Entrou a variante: saída
  ok original intacta (y calmo 36 + `pose_ok`, bandas idênticas) e
  saída estável-fora-da-banda só com a assinatura inteira parada
  (y, tronco, peito, joelhos, apoio) por 90 frames após 240.
  Resultado em 2 corridas idênticas: exit 1 em 166 s, 0
  `SCRIPT ERROR`, 3 falhas nomeadas (`rear` depois de
  `chest_close`/`low_front`, `prone` depois de `rear`); 6 settles
  ainda queimam o teto porque prone/rear oscilam sem estabilizar —
  assert legado real da BUBUROSTO, não afrouxar banda nem copiar
  banda entre personagens. No runner padrão segue fora do alcance
  prático (asset do sparse + duração); isolado, `timeout 300` com o
  asset materializado.
- **PASS sujo conta como defeito:** `adult_gameplay` passava com
  36 `SCRIPT ERROR` (mão Sketchfab sem `hands_vr.fbx` no sparse);
  guard em `procedural_hands.sync` (asset ausente = sem mão, sem
  cascata) levou a 0 `SCRIPT ERROR` com as mesmas 2 falhas de
  assert da base sem o guard (2026-12-23). `hand_capture` idem.
- Os 18 restantes da fatia foram reclassificados em 2026-12-23 a
  partir dos logs das duas fatias já rodadas (sem rerodar 18×180 s):
  5 PASS (`stability_observation`, `surface_deprecation`,
  `teste_controles_02`, `v4_contact_limit`, `worn_response`) e
  13 FAIL, dos quais 7 TIMEOUT. Dos 13: **11 envolvem asset do
  sparse ausente** — `buburosto.glb`: `s25_partner_hands`,
  `s25_presentation`, `s25_prone_head` (mistos, separados abaixo),
  `s25_piece_lateral` e `s25_tremor` (falha rápida nomeada pelo guard
  de personagem), `stability_hotfix` (boca −1,0 em 5 poses),
  `vitality` (TIMEOUT); `rig121.glb`: `short_pull` e `strap`
  (cascata ~26 mil `SCRIPT ERROR` + TIMEOUT), `support_response`
  (TIMEOUT), `tissue` (293 `SCRIPT ERROR`, 3 falhas). **1 era
  diagnóstico**: `stability_capture`, fora do glob desde `6a3d712`.
  **1 era personagem errado, não assert limpo**: `wardrobe_integration`
  (separado abaixo). Ou seja: na fatia inteira não sobra FAIL novo sem
  causa nomeada; o que resta é sparse, diagnóstico já excluído e
  dívida legada nomeada — nenhum assert afrouxado pra rotular.
- **Mistos separados materializando `buburosto`+`rig121`+`--import`
  (2026-12-23, sobre `0d9e7b6`; sparse e cache restaurados depois):**
  `s25_prone_head` era só sparse — com asset PASS 5/5 em 22 s
  (cabeça_y 0,112 m, rosto_up 0,24). `s25_partner_hands` e
  `s25_presentation` tinham assert obsoleto + crash sem `quit()`:
  assertavam slots `-50/-51` no prone, ramo removido de
  `_presentation_hands()` pelo print do dono de 2026-12-07
  (flutuantes sobre as nádegas liam como mãos no ar) — reprovar a
  decisão não é regressão, e `presentation_position` tinha o mesmo
  assert (restam nele 3 asserts de câmera chair/prone/stand_lean).
  Corrigidos pra vazio (mesma classe do chest_close round 4 já nos
  testes), com guard de personagem e, no partner, guard nomeado do
  `hands_vr.fbx` (sparse `assets/hands/**`; antes crashava em
  `slots[-50]` e queimava o timeout de 300 s). Resultado com asset:
  partner exit 1 em 26 s, 0 `SCRIPT ERROR`, só a falha nomeada do
  `hands_vr.fbx`; presentation exit 1 em 71 s (antes TIMEOUT 420 s),
  0 `SCRIPT ERROR`, 1 falha real restante — palma real a 0,281 m do
  grip na `low_front` (limiar 0,10 m; na oral 0,074 m PASS; 0,281 m
  é a distância sem seguidor do comentário de `_follow_oral_grip`,
  ou seja o seguidor não alcança na low_front — dívida nomeada, não
  afrouxar). A variável morta `partner_hands` (só testes liam) saiu
  de `adult_interaction.gd`. No sparse limpo os três falham nomeados
  em 13–14 s pelo guard, 0 `SCRIPT ERROR`.
- **`wardrobe_integration` era personagem errado (2026-12-23):** o
  figurino arquivado `passeio` é da Rose (`compatible_characters`
  `["rose"]`, meshes Dress/Shorts no `rig121.glb`), mas a suite não
  selecionava personagem e rodava no inicial BUBUROSTO: 3 falhas no
  sparse, 2 com `buburosto` materializado (a de densidade era do
  asset), sonda mostrando `changed []`/picker 12→13 porque Dress/
  Shorts não existem na BUBUROSTO. Selecionando a Rose (guard nomeado
  sem `rig121`, espera de 200 frames pós-troca como nos s25): PASS
  `Figurinos e malha · []` em 21 s, 0 `SCRIPT ERROR`, repetido com a
  troca forçada (resposta dos materiais 0,71 mm vs limiar 0,2 mm;
  com espera curta de 60 frames uma corrida mediu 0,159 mm e
  reprovou — a espera faz parte da correção). No sparse limpo falha
  nomeada em 11 s. Roupa segue 0.5, fora do foco; nenhum assert
  afrouxado.

## Pacote

Só via `DynamicInteraction/package_integration.py`, a partir de um
commit limpo, nunca da árvore suja. Não declare validação no Android
sem o aparelho.
