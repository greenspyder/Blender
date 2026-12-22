> Estado: histórico (era 1.3.x, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](../AGENTS.md) e [`docs/INDEX.md`](../docs/INDEX.md).

# ROSE 1.3.5.1.2.3 · Universal Postural Adaptation — Checkpoint

Base `5cb9d03`, branch `rose/postural-intelligence-1.3.5.1.2`.

## Objetivo e correção

Remover a limitação da 1.3.5.1.2.2: a inteligência postural não atuava nas posturas
controladas pelo `floor_pose` nem na sentada. Agora a acomodação funciona em qualquer
postura inicial (em pé, agachada, sentada, deitada, de bruços).

## Implementação (única autoridade física preservada)

1. `pose_reference.gd` — novo `apply_roles(pose, roles, factor)`: escreve apenas os papéis
   regionais (braços: `upper/fore/palm`; pernas: `thigh/shin/foot`) interpolando (slerp) da
   pose atual em direção à memória. O tronco/pelve do `floor_pose` permanece intacto.
2. `lab.gd`:
   - Porta estendida de `movement==0` para `movement in [0,6]` — inclui a bancada/assento
     (sentada) no envio do tronco e das âncoras de sola.
   - Novo `postural_region(dt)` executado **uma vez por quadro** (após o solver de pose),
     em **qualquer** postura: observa/captura a memória após liberação e aplica a
     acomodação regional de braços e pernas — inclusive no caminho `floor_pose`,
     evitando que este sobrescreva configurações adaptativas.
   - Acomodação regional limitada (`confidence>0.5`, a cada 2 quadros) para não onerar
     sessões prolongadas; tronco e âncoras seguem por quadro.
3. Não foram criados menus/bancadas, nem alterados vestuário/tecido nem a branch do Codex.

## Resultados (resumo dos aprovados)

- Regressão completa: **60/61** verdes; única falha `prolonged_control_test` por tempo
  limite (120 s) do runner — **corrigida** com o throttle acima. Após a correção:
  `prolonged_control_test` verde (90 s físicos, 12/12 pegas, sem vazamento).
- `adaptive_pose_control_test` e `fall_cycle_test` verdes (posturas no chão e quedas).
- `postural_memory_test`, `postural_integration_test` e `gameplay_test` verdes
  (Base 0 · COM 0.989 · RMS 0.0272 — repouso íntegro).

## Limitações

- Validação em Android real pendente (apenas headless).
- Braços em pé permanecem dirigidos pela referência de repouso até serem manipulados; a
  acomodação regional dos braços é ativada após a pega e liberação.

## Commits

- `138f298` — Universalizar adaptação postural 1.3.5.1.2.3.

## Próxima ação

Validação no Android da experiência principal (execução normal, arrastar/soltar em
diferentes posturas e reinício/troca de personagem).
