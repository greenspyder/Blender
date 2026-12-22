> Estado: histórico (era 1.3.x, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](../AGENTS.md) e [`docs/INDEX.md`](../docs/INDEX.md).

# ROSE 1.3.5.1.2.1 · Adaptive Postural Refinement — Checkpoint

Refinamento da 1.3.5.1.2 (`rose/postural-intelligence-1.3.5.1.2`), base `55c33bc`.

## Causa identificada (auditoria comportamental)

- A memória rejeitava dobras no fim do range articular (margem rígida), então posturas
  viáveis — ex.: joelho flexionado com pé apoiado — não eram memorizadas e o corpo
  voltava à referência procedural.
- As pernas eram reconstruídas exclusivamente pelo IK de apoio, sem âncora persistente
  da sola, de modo que a configuração modificada não era sustentada após a liberação.

## Correções implementadas

1. `postural_memory.gd`
   - Viabilidade revisada: aceita dobras no fim do range (limites já impostos pelo clamp
     e pelas juntas); rejeita apenas estado não-finito e `travel` fora do alcance.
   - Novas âncoras de sola (`observe_feet`, `has_foot`, `foot_anchor`): gravam a posição
     local do pé apoiado e preservam-na durante a pega.
2. `rig/active/lab.gd` (flag `postural_intelligence`)
   - Só grava âncoras após a memória do tronco se formar; só re-aplica as âncoras com
     confiança alta e avanço amortecido (lerp 0,25), limitado a 0,15×perna — sem snap.
3. Testes determinísticos:
   - `postural_memory_test.gd` — 14 asserções (âncoras, dobra no limite, congelamento, EMA).
   - `postural_integration_test.gd` — persistência, acomodação, erro pivô/pele, continuidade,
     oscilação, perturbação e custo.

## Resultados (headless, NÃO Android)

- Regressão completa: **61 execuções, 0 falhas**; 155 scripts sem erro.
- Integração: maior passo 0,001 m; RMS méd 0,006 m (máx 0,006 m); acomodação 0 quadros;
  ~0,7 ms/tick. Sem teletransporte; após perturbação o corpo permaneceu finito e reacomodado.

## Limitações

- Braços: persistência regional dos braços sobre superfície segue pendente (não mapeada
  nesta versão; os braços permanecem em repouso na referência automática).
- Validação em dispositivo Android real pendente (apenas headless).

## Commits

- `bc4366a` — Refinar adaptação postural 1.3.5.1.2.1: âncoras de pé, dobras viáveis e acomodação.

## Próxima ação

Validação visual/Android em `postural_lab.tscn`; avaliar braços e integração na 1.3.5.1.3.
