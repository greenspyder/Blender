# Melhoria do close N2 (olhar para trás) — relatório final

Data: 2026-12-10 ~02:15 UTC (2026-12-09 ~23:15 America/Sao_Paulo).
Agente: melhoria do N2 (D2/D4). Base de trabalho: remoto `b76b533`
(último estado bom antes do reset — ver §5).

## 1. O que foi feito

Só `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (2 hunks, +14/−2):

- **Novo `N2_POSE_FRAMING`** (dict, após `N2_EYE_DROP`): enquadramento
  por pose — só o que difere do padrão. Só a `ride` tem override:
  `{"fwd": 1.15, "side": 0.55, "look_up": 0.28}`.
- **`_update_n2_camera()`** lê o framing da pose atual
  (`N2_POSE_FRAMING.get(_pose_id, {})`) e usa `fwd`/`side`/`look_up`
  (padrão: `N2_DIST_FWD` / `N2_DIST_SIDE` / `0.0`). O global NÃO mudou:
  `N2_DIST_FWD = 0.80`, `N2_DIST_SIDE = 0.40`, `N2_EYE_DROP = 0.12`.

Patch pronto e verificado (formato git, aplica limpo sobre `b76b533`):

- `~/workspace/rose-1.4.10/phase-2-2/delta-tools/n2fix_ride_d4.patch`
  (index `5388658..fc7114d`; `git apply --check` OK; arquivo
  resultante idêntico a `pose_stage_n2fix.gd` no mesmo diretório).
- Sonda: `~/workspace/rose-1.4.10/phase-2-2/delta-tools/render_n2_fix_check.gd`.
- Renders: `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/n2fix_*.png`
  (última run = probe6, 02:10; log `/tmp/n2fix_probe6.log`).

## 2. D2 — topo do cabelo: JÁ CORRIGIDO com 0,80 m (sem mudança global)

Revalidação no remoto atual confirmou a validação independente do
botão/câmera (`VALIDATION_LOOKBACK_BUTTON.md`, em `cfd9e51`, 0,80 m):
**`ass` PASS — D2 corrigido, topo do cabelo dentro do quadro.**
Meus renders do probe6 (global 0,80 m, sem override) confirmam:
cabelo dentro do quadro em `ass` e `boner`; na `ride` o override
também mantém o cabelo dentro. **Nenhuma mudança global foi feita.**

Nota: na primeira leitura eu interpretei o cabelo como cortado a
0,80 m e cheguei a testar um fix global (fwd 1,00 + look_up 0,14/0,18)
— ele "corrigia" um D2 que já estava corrigido e empurrava a cabeça
para baixo (muito espaço vazio no alto). **Esse fix global foi
descartado**; o fix final mantém o global 0,80 m e só ajusta a `ride`.

## 3. D4 — mãos da `ride`: MELHORADO por enquadramento por pose

Baseline (0,80 m): mãos L (642, 562) / R (309, 627), ~0,86 m da câmera,
~25% da largura do quadro, dominando o primeiro plano (FAIL).

Com o override `ride` (fwd 1,15 / side 0,55 / look_up 0,28;
`dist_head` 0,902 → 1,280 m):

- Mão R: tela (356, 724) — **fora do quadro** (y > 720).
- Mão L: tela (597, 676) — na borda inferior (últimos 44 px),
  parcialmente cortada, **não domina mais o centro nem o rosto**.
- Rosto em 3/4 com os dois olhos; cabelo inteiro no quadro.

Verificado visualmente nos renders do probe6 (`n2fix_ride_close.png`).
**Trade-off:** a cabeça fica mais baixa no quadro (mais espaço vazio
escuro no alto) — é o custo de empurrar as mãos para fora. A mão L
ainda aparece parcialmente na borda inferior; excluir 100% por
enquadramento exigiria look_up ≥ ~0,35 m (cabeça no terço inferior) ou
FOV telefoto (< 30°) — ambos piores que o resíduo. **Limite prático do
enquadramento: a mão L fica na borda, não some.** Se o Lucas julgar
que ainda domina, o próximo passo NÃO é mais enquadramento — é pose
(mover as mãos é trabalho Blender-first, fora deste fix).

`boner`: sem override (global 0,80 m). Uma mão visível embaixo à
direita, menos proeminente + massa da coxa no canto inferior esquerdo
— igual ao PASS* da validação do botão/câmera; sem regressão.
`ass`: sem override. Sem mão dominando. O2 (massa escura à esquerda,
~40% do quadro) persiste — é outra discrepância, não é D2/D3/D4 e não
foi tocada.

## 4. D3 — sem torção do tronco: NÃO corrigido em Godot (documentado)

Conforme a tarefa. D3 é trabalho de pose (~135°, cabeça+tronco) e
poses novas são Blender-first. **Futura pose Blender-first:** a
variante do olhar para trás, com a torção do tronco (linha dos ombros
diagonal, braço direito estendido para trás, como no V15 ~53–57 s).
O enquadramento mais fechado no rosto reduz levemente a visibilidade
dos ombros sem torção, mas não corrige D3.

## 5. BLOQUEADOR — o remoto `rose/menu-v2` foi resetado (NÃO dei push)

Durante o trabalho, o remoto andou `d71f882` → `63e8846` (affordance)
→ `b76b533` (masculino, 23:03) e depois foi **resetado para
`e9fe1c5`** ("Add Hibana blow pose for Menu V2", 2026-12-09 15:31 UTC
— estado ANTES de todo o trabalho da noite). Em `e9fe1c5` nem existe
`pose_stage.gd` (só `pose_registry.gd`); `git log b76b533..e9fe1c5` é
vazio e o diff mostra 6879 deleções. `b76b533` não está em nenhum
branch remoto.

**O trabalho da noite NÃO foi perdido:** os commits existem no
repositório local (`b76b533`, `d71f882`, `63e8846` — `git cat-file -t`
confirma os três) e o branch local `male-poses` contém `b76b533`.

**Não commitei nem dei push.** Um push sobre `e9fe1c5` seria
non-fast-forward e, se forçado, apagaria o estado do reset sem saber
por que ele aconteceu (pode ter sido intencional do Lucas, que está
acordado no PC — confirmou a affordance às 23:08). **Ação necessária
do agente pai / Lucas:** esclarecer o reset e restaurar o branch
(provavelmente force-push de `b76b533` de volta, ou rebase do trabalho
sobre o estado desejado) antes de aplicar o patch deste fix.

## 6. Como aplicar quando o branch for restaurado

Base: o HEAD restaurado que contenha o `pose_stage.gd` do `b76b533`
(ou descendente dele). Aplicar o patch e commitar:

```sh
git apply ~/workspace/rose-1.4.10/phase-2-2/delta-tools/n2fix_ride_d4.patch
# verificar: só pose_stage.gd muda; rodar a sonda/render e olhar
# os 3 closes antes do push (regra do Lucas, 2026-12-09 23:03)
```

Mensagem de commit sugerida (imperativo, inglês):
`Frame N2 look-back close-up per pose to clear ride foreground hands`

## 7. O que falta

- Esclarecer/restaurar o remoto `rose/menu-v2` (bloqueador, §5).
- Aplicar o patch, renderizar e olhar os 3 closes, commitar e push.
- D3 como futura pose Blender-first (§4).
- O2 (massa escura no close da `ass`) e os menores do botão/câmera
  (`blow` longe demais na vista principal etc.) são de outros agentes.
