ROSE — 1.3.5.1.1 Cloth Collision & Wardrobe Recovery

Repositório: https://github.com/greenspyder/Blender

Commit de referência: 78216b8edb428088a15db468b9baa21a2bb59183

1. Missão

Corrigir dois problemas identificados durante os testes reais da versão 1.3.5.1 no Android:

- As peças de roupa atravessam a superfície corporal durante a manipulação física, como se o corpo não oferecesse resistência volumétrica suficiente.
- Não é possível restaurar corretamente uma peça após sua remoção.

Preservar integralmente os avanços da versão 1.3.5.1.

Não avançar para Character Import Wizard ou Character Vitality.

2. Auditoria técnica

Investigar:

- Solver XPBD.
- Proxies físicos das peças.
- Colisores corporais.
- Atualização dos colisores durante movimentos do Active Ragdoll.
- Espessura e margens de colisão.
- Detecção de penetração.
- Ordem de execução entre física corporal e simulação têxtil.
- Estados das peças no catálogo.
- Eventos de touchscreen.
- Ciclo de vida das instâncias de vestuário.

Identificar as causas reais antes de implementar correções.

Consultar os resultados e as evidências da validação 1.3.5.1.

3. Body–Cloth Collision

Garantir que o corpo apresente uma superfície de colisão coerente com sua geometria visual e suas deformações.

Implementar ou refinar:

- Colisores corporais dinâmicos vinculados ao esqueleto físico.
- Cobertura adequada do tronco, pelve e membros.
- Atualização dos volumes durante mudanças de postura.
- Detecção e resolução de penetrações entre tecido e corpo.
- Prevenção de atravessamento durante movimentos rápidos.
- Espessura física configurável por material.
- Resolução de contatos compatível com o solver XPBD.
- Atrito e deslizamento natural sobre superfícies corporais.

O tecido deve contornar o volume corporal, em vez de atravessá-lo.

Não utilizar forças excessivas, teletransporte de partículas ou congelamento artificial como solução permanente.

Preservar a estabilidade geométrica conquistada na versão anterior.

4. Wardrobe Recovery

Corrigir integralmente a restauração de peças pelo catálogo de vestuário.

Garantir que:

- O catálogo represente o estado real de cada peça.
- Selecionar uma peça ausente restaure corretamente sua configuração vestida.
- Selecionar novamente o conjunto atual reconcilie todas as peças ausentes.
- Instâncias físicas antigas sejam descartadas corretamente.
- Não existam peças duplicadas.
- Materiais, rigging e referências físicas sejam restaurados.
- A restauração funcione por touchscreen no Android.
- A troca de personagens não preserve referências inválidas de vestuário.

Centralizar as transições de estado, evitando controladores concorrentes.

5. Desempenho

Preservar as otimizações implementadas na versão 1.3.5.1.

Avaliar soluções como:

- Colisores simplificados e adaptativos.
- Filtragem espacial de contatos.
- Substeps adaptativos.
- Reutilização de estruturas de colisão.
- Redução de alocações por quadro.

Não aumentar indiscriminadamente a resolução da malha física.

Comparar o custo computacional antes e depois da correção.

6. Validação

Executar nas duas personagens:

- Colisão entre tecido e corpo em diferentes posturas.
- Arraste lento e rápido de peças.
- Contato durante movimentos corporais.
- Contato durante quedas e recuperação.
- Restauração pelo catálogo.
- Vinte ciclos consecutivos de alteração e restauração de figurino.
- Dez trocas de personagem.
- Sessão prolongada de estabilidade.
- Regressão do Active Ragdoll.
- Regressão da câmera e do touchscreen.

Registrar quantitativamente a profundidade de penetração, a frequência de atravessamentos, o custo físico e a integridade das malhas.

Produzir capturas e vídeos reais do Godot.

Diferenciar explicitamente testes desktop, touchscreen emulado e Android físico.

7. Protocolo de entrega

- Criar branch dedicada.
- Criar CHECKPOINT_1_3_5_1_1.md.
- Salvar integralmente este escopo.
- Elaborar planejamento arquitetural.
- Realizar commits e pushes após cada etapa validada.
- Atualizar a documentação.
- Gerar ZIP completo, funcional e pronto para importação no Godot Android.
- Validar a integridade do ZIP após extração.

Não declarar homologação Android sem testes em aparelho físico.

Complexidade por dentro. Simplicidade por fora. Liberdade de desenvolvimento.
