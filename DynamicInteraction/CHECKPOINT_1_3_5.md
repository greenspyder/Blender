> Estado: histórico (era 1.3.x, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](../AGENTS.md) e [`docs/INDEX.md`](../docs/INDEX.md).

# ROSE 1.3.5 · controle corporal adaptativo

Base publicada a106218. A validação da base ocorreu no Godot 4.7.2 em Linux.

## Auditoria e plano anterior à implementação

1. ActiveBody.drive já aplica torques relativos em pares no ar. A força de translação depende de contato, mas qualquer contato ativa molas para todos os segmentos e o mesmo ganho disputa o membro puxado. Preservar juntas, massas, malha e integração. Distribuir a influência da pega por segmento, suavizar soltura e limitar a reação do apoio sob desequilíbrio.
2. GroundBalance estima solas e usa IK da referência. ActiveBody mede contatos físicos e centro de massa. Unificar a decisão de passo sobre a projeção prevista do centro de massa e a geometria real do apoio. Aplicar compensações à referência antes de calcular torques, mantendo a capacidade de queda e os estados relaxados.
3. O modo de corpo da cena principal aceita apenas um drag_id. A câmera, o tecido e o contato local já possuem rotas distintas. Reutilizar a força e a identificação de superfície do primeiro vínculo para uma segunda pega independente. Tratar cancelamento e perda de foco.
4. As bases públicas não incluem joelhos ou decúbito. PoseReference interpola poses e limita ângulos relativos, mas a atitude global da pelve tem um limite pensado para ficar em pé. Permitir orientação global para posturas no chão e manter limites das articulações. ActionComposer continua dono das ações e das fases.
5. Validar as duas personagens em condições equivalentes à base, gerar vídeos da cena principal, inspecionar imagens e reimportar o ZIP. Documentar medições e limites.

Etapa 1 validada. Duas pegas independentes e liberação em ordem inversa no viewport vertical. As duas personagens mantiveram torque cervical durante 200 ticks sem contatos em suspensão por vínculo externo. Regressões de ragdoll, entrada contextual e contato local aprovadas.

Etapa 2 validada. Em cada perfil, o impulso lateral de 0,50 × √(gravidade × perna) acionou um passo com elevação contínua do alvo e retorno ao apoio dos dois pés. O ensaio usa o motor físico real e mede contatos na cena.

Etapa 3 validada. A sequência sentada → agachada → ajoelhada → deitada → de bruços → personalizada → em pé manteve contato físico e a orientação esperada nas duas personagens. O ensaio percorre as bases com olhar e braços ativos e verifica a separação das juntas e a altura final da pelve.

Etapa 4 validada. A primeira gravação expôs rotação livre em suspensão por um pino na pelve. Para o gesto do jogador, a pega no tronco agora transmite momento limitado conforme o peso sustentado e o estado muscular. O novo ensaio mede a orientação física da cabeça em relação à pelve por 209 ticks sem chão. Rosé e BUBUROSTO ficaram acima de 0,99 no eixo vertical durante a janela estável.

A revisão do vídeo mostrou flexão cervical mesmo com o tronco vertical. A pega externa agora permite compensar o peso dos segmentos por pares de torque. Na cabeça, o controlador amortece o desvio angular em relação à referência. Comparadas à 1.3.4.1, as médias do desvio durante a sustentação pelo tórax passaram de 71,54° para 0,17° na Rosé e de 71,59° para 0,83° na BUBUROSTO.

Entrega desktop. A suíte completa teve 50/50 scripts aprovados. As cenas de entrada e layout também passaram no X11. Os dois vídeos e as capturas estão em `game/validation_1_3_5`. O tutorial e a documentação técnica estão em `game/CONTROLE_1_3_5.md`. A evidência distingue Linux, gestos emulados e Android físico. O ensaio prolongado completou 90 segundos de simulação por personagem. Aceite em aparelho físico permanece pendente.
