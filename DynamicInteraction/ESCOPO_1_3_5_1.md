ROSE — 1.3.5.1 Character, Physics & Stability Refinement

Repositório: https://github.com/greenspyder/Blender

Base: cee9b5214c9d557b0d18926fe98149b174e5744e — distribuição da versão 1.3.5 Adaptive Character Control.

1. Missão

Corrigir os problemas identificados durante os testes reais no Android, consolidando a estabilidade corporal, a qualidade visual das personagens, a simulação de tecido e a responsividade da aplicação.

Preservar os avanços da versão 1.3.5.

Utilizar Clumsy Ninja como referência conceitual de controle muscular, equilíbrio e recuperação corporal.

Complexidade por dentro. Simplicidade por fora. Liberdade de desenvolvimento.

Não avançar para Character Import Wizard, Character Vitality ou Core Gameplay Loop.

2. Protocolo de execução

- Auditar a implementação existente.
- Criar uma branch dedicada.
- Salvar integralmente este escopo no repositório.
- Criar CHECKPOINT_1_3_5_1.md.
- Elaborar o planejamento arquitetural antes da implementação.
- Reproduzir os problemas relatados.
- Realizar commits e push após cada etapa funcional validada.
- Não reconstruir sistemas que já funcionam corretamente.
- Priorizar a identificação das causas fundamentais.

3. Correção crítica — Active Ragdoll Recovery

Durante os testes reais no Android, ao levantar a personagem e soltá-la, ela caiu no chão e aparentemente perdeu completamente a sustentação muscular.

A interface continuou indicando a postura "Em pé", apesar de a personagem permanecer caída.

Investigar:

- Persistent Muscle Authority.
- Adaptive Balance.
- Character Control Authority.
- Ground Contact.
- Estados do Active Ragdoll.
- Detecção de quedas.
- Recuperação postural.
- Ativação e suspensão dos corpos físicos.
- Liberação de contatos externos.
- Sincronização entre postura desejada e estado físico real.

Identificar por que a personagem permanece aparentemente passiva após uma queda.

4. Persistent Motor Control

Garantir que a autoridade muscular permaneça funcional durante todo o ciclo de interação:

- Apoio bilateral.
- Apoio unilateral.
- Suspensão.
- Liberação.
- Queda.
- Impacto.
- Recuperação.

A perda de contato com o chão ou a liberação de um toque não deve desativar permanentemente o controle muscular.

A personagem deve continuar apresentando sustentação corporal, ajustes compensatórios e respostas físicas coerentes.

Preservar os modos de relaxamento intencionais.

Não resolver o problema congelando ossos, desativando a gravidade ou aplicando rigidez excessiva.

5. Adaptive Fall & Recovery

Implementar ou corrigir um ciclo completo de recuperação física.

Ao ser levantada e solta, a personagem deve:

1. Reconhecer a perda de apoio.
2. Manter o controle muscular durante a queda.
3. Apresentar ajustes corporais compensatórios.
4. Absorver o impacto de maneira fisicamente coerente.
5. Identificar os apoios disponíveis.
6. Reorganizar os membros.
7. Recuperar progressivamente a postura desejada, quando fisicamente possível.

Caso a personagem caia deitada, implementar uma recuperação compatível com sua posição real, utilizando os controladores existentes.

Evitar:

- Teletransportes.
- Recuperações instantâneas.
- Impulsos artificiais excessivos.
- Membros atravessando o chão.
- Oscilações permanentes.
- Estados passivos involuntários.
- Ciclos infinitos de tentativa de recuperação.

A recuperação não deve impedir o jogador de continuar interagindo.

6. Sincronização postural

Separar claramente:

- Postura desejada.
- Postura física atual.
- Estado de equilíbrio.
- Estado de recuperação.
- Estado de manipulação externa.

Garantir que o controlador reconheça quando a postura desejada ainda não foi alcançada.

A interface não deve apresentar uma postura como efetivamente alcançada quando a personagem estiver em uma condição física incompatível.

Preservar o Action Composer e as posturas personalizadas.

7. BUBUROSTO — Refinamento do cabelo

Preservar o modelo original "hair11.002".

Corrigir:

- Posicionamento excessivamente alto.
- Alinhamento com o crânio.
- Escala e proporções.
- Linha de implantação do cabelo.
- Espaçamentos indevidos.
- Clipping com rosto e orelhas.
- Materiais e texturas.

Investigar os transforms originais do Blender, a vinculação ao esqueleto e a exportação para Godot.

Não substituir o cabelo por outro modelo.

Validar em diferentes ângulos e durante movimentos da cabeça.

8. BUBUROSTO — Qualidade visual

Corrigir:

- Diferença excessiva de tonalidade entre rosto e corpo.
- Aparência excessivamente branca da pele.
- Perda de detalhes das texturas.
- Alinhamento e acabamento dos olhos.
- Materiais inconsistentes.
- Normais e artefatos geométricos.
- Problemas de iluminação.

Utilizar os arquivos originais do Blender como referência.

Preservar a identidade visual da personagem.

9. Auditoria estrutural do Clothing System

Investigar integralmente:

- Solver XPBD.
- Controladores de tecido.
- Malhas renderizadas e malhas de simulação.
- Pesos de deformação.
- Vinculação ao esqueleto.
- Restrições físicas.
- Distâncias de repouso.
- Colisões e autocolisões.
- Transformações entre espaços locais e globais.
- Gerenciamento de estados.
- Ciclo de vida dos recursos físicos.
- Alocação e liberação de memória.

Identificar as causas das deformações graves e dos travamentos observados no Android.

Não mascarar problemas estruturais com ajustes exclusivamente visuais.

10. Cloth Geometry Integrity

Garantir que peças de tecido independentes permaneçam visualmente reconhecíveis durante a simulação.

Preservar:

- Topologia.
- Proporções.
- Coordenadas UV.
- Texturas.
- Distâncias de repouso.
- Estrutura geométrica.
- Continuidade da superfície.

Aprimorar as restrições de alongamento, flexão, amortecimento e estabilidade numérica.

Eliminar:

- Triângulos excessivamente esticados.
- Vértices disparados pelo cenário.
- Colapsos geométricos.
- Deformações irreversíveis.
- Explosões numéricas.
- Malhas visualmente irreconhecíveis.

Validar tecidos independentes durante manipulação física e contato com superfícies.

11. Clothing State Management

Garantir que as configurações de vestuário sejam reversíveis e consistentes pelo catálogo.

Implementar ou corrigir:

- Estados explicitamente definidos.
- Transições válidas.
- Cancelamento seguro de operações.
- Restauração da configuração selecionada.
- Reinicialização localizada de recursos inválidos.
- Limpeza de referências físicas obsoletas.
- Prevenção de controladores duplicados.
- Recuperação de falhas sem reiniciar a aplicação.

Nenhuma operação de vestuário deve comprometer permanentemente a simulação ou impedir o funcionamento do catálogo.

12. Android Performance & Stability

Investigar os travamentos e a perda de responsividade relatados no celular.

Medir:

- FPS.
- Tempo de processamento por frame.
- Tempo de processamento físico.
- Consumo de memória.
- Quantidade de partículas e restrições.
- Custo das colisões.
- Atualizações de malha.
- Alocações durante a execução.
- Crescimento de recursos ao longo da sessão.

Investigar vazamentos de memória, loops excessivos, controladores concorrentes, atualizações redundantes e gargalos na thread principal.

Implementar otimizações fundamentadas em medições.

Considerar níveis adaptativos de qualidade física quando necessário.

Não resolver problemas de desempenho simplesmente desativando funcionalidades.

13. Physics Fault Isolation

Garantir que falhas localizadas em qualquer subsistema não comprometam permanentemente:

- Active Ragdoll.
- Controle muscular.
- Action Composer.
- Simulação de tecido.
- Interface.
- Câmera.
- Touchscreen.
- Multitouch.

Implementar mecanismos de diagnóstico e recuperação localizada.

Detectar valores físicos inválidos, velocidades excessivas e estados inconsistentes.

Não ocultar erros recorrentes por meio de reinicializações silenciosas.

14. Integração Blender–Godot

Consolidar o contrato modular de:

- Geometria.
- Esqueleto.
- Materiais.
- Texturas.
- Cabelo.
- Expressões faciais.
- Vestuário.
- Escala.
- Transforms.
- Dependências externas.
- Perfis físicos.

Preparar a futura implementação do Character Import Wizard, sem antecipá-la.

15. Testes obrigatórios de regressão

Validar com Rosé e BUBUROSTO:

- Equilíbrio sobre uma perna.
- Suspensão pelo tronco.
- Liberação após suspensão.
- Quedas de diferentes alturas moderadas.
- Recuperação após impacto.
- Recuperação a partir de diferentes orientações corporais.
- Repetição de pelo menos 20 ciclos de suspensão, liberação e recuperação.
- Manipulação durante a recuperação.
- Multitouch independente.
- Combinação de ações procedurais.
- Posturas personalizadas.
- Alterações repetidas de figurino pelo catálogo.
- Estabilidade de tecidos independentes.
- Trocas de personagens.
- Sessões prolongadas de pelo menos 15 minutos.

Registrar o estado físico, a autoridade muscular, os contatos e as transições durante os testes.

Comparar os resultados com a versão 1.3.5.

16. Critérios obrigatórios de aprovação

- A personagem não perde permanentemente a autoridade muscular após uma queda.
- A recuperação postural funciona sem reiniciar a cena.
- A interface representa corretamente o estado corporal.
- O jogador consegue continuar interagindo durante a recuperação.
- O cabelo está corretamente posicionado.
- Os materiais apresentam consistência visual.
- Os tecidos preservam sua integridade geométrica.
- O catálogo permanece funcional e reversível.
- A simulação permanece responsiva.
- Os avanços da versão 1.3.5 são preservados.

Não considerar a versão concluída apenas pela aprovação dos testes automatizados.

17. Entrega

- Testes de regressão.
- Relatório das causas fundamentais identificadas.
- Métricas comparativas de desempenho.
- Capturas antes e depois.
- Vídeos reais demonstrando suspensão, queda e recuperação.
- Documentação completa em português.
- Contrato de integração atualizado.
- Checkpoint atualizado.
- Commits e push.
- ZIP completo da versão.

Não simular resultados.

Diferenciar explicitamente testes desktop, emulação de touchscreen e testes realizados em Android físico.

Documentar quaisquer limitações remanescentes.
