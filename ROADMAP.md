> Estado: histórico (era 1.4.10 → transição, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](AGENTS.md) e [`docs/INDEX.md`](docs/INDEX.md).

# ROSE · direção

A numeração não significa etapa encerrada. Versão intermediária só avança com validação do usuário, em primeiro lugar no Android. Para a retomada específica da branch `rose/piece-initial-entry-1.4.10`, ver [NEXT_STEPS.md](NEXT_STEPS.md) e a estratégia mestre por fases em [NEXT_STEPS_3.md](NEXT_STEPS_3.md).

## 1.3 · Physical Intelligence

Inteligência corporal, equilíbrio, física, manipulação, contato e adaptação postural. Está na base do jogo atual: Active Body, compositor, memória postural curta, contato e vestuário XPBD. Não está fechada. A colisão do pano solto continua na investigação interrompida.

## 1.4 · Vitality & Experience

Estabilidade da experiência, qualidade visual, expressão, naturalidade e presença. A 1.4.9 publicou a Vitality da BUBUROSTO. A 1.4.9.1 acrescentou seis apresentações. A 1.4.9.2 separou a câmera do corpo. A 1.4.9.3 apoiou essas poses no editor. A 1.4.10 integrou o contato varrido da roupa solta e ainda deixa penetração residual. Nenhuma foi aprovada como experiência no Galaxy S25. A Vitality não está concluída. O tecido mole de seio e nádega descrito no guideline não existe no código.

Próximas prioridades, nesta ordem:

1. Uso da 1.4.10 no Android pelo usuário. Não antecipar o diagnóstico.
2. O defeito que essa sessão mostrar, com baseline medido como em [VALIDATION.md](VALIDATION.md).
3. Se o defeito for o contato que já está medido: calça no arraste rápido e blusa na queda. Sem repetir as abordagens descartadas em [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md).
4. A postura da 1.4.9.3 continua aberta no aparelho. Não misturar essa correção com o tecido no mesmo commit se os dois defeitos forem independentes.
5. Auditoria arquitetural contra [ARCHITECTURE.md](ARCHITECTURE.md), não contra um desenho futuro.
6. Advanced Vitality, sem reabrir a fundação facial `d8c1236` salvo pedido.

## 1.5 · Behavioral Intelligence

Memória contextual, personalidade, preferências, decisão, variedade e adaptação ao ambiente. `behavioral_intent.gd` só recusa um pedido de cabeça sem apoio. Não guarda preferência nem escolhe ação. A memória postural atual só devolve uma pose que assentou. Não tratar esses arquivos como personalidade já entregue.

## 1.6 · Autonomous Presence

Iniciativa da personagem e ligação entre o corpo e a decisão. Depende de 1.5 e de uma 1.4 aprovada no aparelho.

## 2.0 · Integrated Experience

Consolidação estável e otimizada. Não é um marco de calendário.

As versões intermediárias permanecem flexíveis.
