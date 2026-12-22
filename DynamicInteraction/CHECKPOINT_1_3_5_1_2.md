> Estado: histórico (era 1.3.x, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](../AGENTS.md) e [`docs/INDEX.md`](../docs/INDEX.md).

# ROSE 1.3.5.1.2 · Adaptive Postural Intelligence — Checkpoint

Base: `87cad78` (`rose/cloth-collision-wardrobe-recovery-1.3.5.1.1`).
Branch de trabalho: `rose/postural-intelligence-1.3.5.1.2`.

## Etapas concluídas (etapas 0, 1 e 2 aprovadas)

1. **Baseline (etapa 0)**: referências remotas atualizadas; regressão inicial em `87cad78`
   validada — 56 testes e 152 scripts sem falhas (antes desta entrega).
2. **Criação da branch isolada** `rose/postural-intelligence-1.3.5.1.2`, sem merge
   automático e sem force push.
3. **Postural Memory** (`rig/active/postural_memory.gd`): camada de referência que mantém
   uma postura memorizada apenas quando a configuração é estável, biomecanicamente viável,
   dentro dos limites articulares e com esforço baixo.
4. **Classificação de apoios**: distingue apoios efetivos (solas, mãos, pelve no assento) de
   contatos (joelho, coxa, tórax, coluna, cabeça). No exemplo da personagem deitada, o pé
   apoiado é sustentação; o joelho elevado é apenas contato.
5. **Independência cabeça/pescoço/olhar**: a memória enviesa `travel`, `lumbar` e `chest`,
   preservando `head`/olhar (`active_body.drive()` continua responsável pelo olhar).
6. **Acomodação após manipulação**: após soltar (`held` -> livre), um intervalo de acomodação
   impede gravação imediata; a memória conserva a última configuração válida.
7. **Suspensão**: sem apoio efetivo e sustentada, a memória não é descartada e a autoridade
   muscular da cabeça/pescoço permanece coerente (já suportada por `drive()` em voo).
8. **Integração no Active Ragdoll** (`rig/active/lab.gd`): em modo automático e repouso
   (`movement == 0`), com a flag `postural_intelligence` ativa, a referência procedural é
   enviesada em direção à memória, sem snap e sem teleporte.
9. **Cena dedicada** `rig/active/postural_lab.tscn`: bancada com a flag ativa para validação
   visual e em dispositivo.

## Protocolo (Implantado / Testado / Validado)

- **Implantado**: código acima.
- **Testado automaticamente (headless)**: `tests/postural_memory_test.gd` (12 asserções de
  lógica pura), `tests/postural_integration_test.gd` (continuidade, RMS, oscilação, apoio,
  perturbação, custo) e regressão completa — **61 execuções, 0 falhas**, 155 scripts sem erro.
- **Validado visualmente**: ainda NÃO.
- **Validado em dispositivo Android real**: ainda NÃO.

## Limitações reais

- A conservação da configuração das pernas (ex.: joelho elevado) é **parcial**: a memória
  controla `travel`/coluna; as pernas seguem o IK de apoio (`full_body_pose.gd`). Segurar um
  joelho flexionado após reposicionar exige extensão futura dos alvos de perna.
- A flag `postural_intelligence` permanece **desligada por padrão**; a experiência principal
  (`gameplay/main.tscn`) segue inalterada até validação visual/Android.
- Métricas numéricas exibidas (RMS, ms/tick) são **resultados headless de Codespaces**, não
  desempenho mobile.

## Commits

- `986f41d` — Corrigir invocação de testes parametrizados e tratar timeout no runner.
- `dff88cd` — Adicionar memória postural adaptativa 1.3.5.1.2 com integração no Active Ragdoll.

## Testes executados

- `postural_memory_test.gd` (unitário) e `postural_integration_test.gd` (integração).
- Regressão completa via `tools/validate_gameplay.py` (agora parametrizado:
  `wardrobe_recovery_touch_test`, `loose_integrity_test`, `cloth_skin_sweep_test` em Rosé e
  BUBUROSTO).

## Problemas conhecidos

- Validação em hardware Android pendente (sem aparelho conectado neste ambiente).
- Escopo visual (expressões/olhar contextualizados) pertence às etapas futuras.

## Próxima ação necessária

Validar a bancada `postural_lab.tscn` visualmente e em Android; após aprovação, avaliar
habilitar a flag na experiência principal e estender a memória aos alvos de perna.
