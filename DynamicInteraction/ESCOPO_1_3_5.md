ROSE — 1.3.5 Adaptive Character Control

Repositório: https://github.com/greenspyder/Blender

Base: última versão integralmente validada da 1.3.4.1.

1. Missão

Transformar o controle corporal da ROSE em uma experiência física intuitiva, natural, responsiva e previsível.

Utilizar Clumsy Ninja, da NaturalMotion, como referência conceitual para equilíbrio, sustentação muscular, respostas procedurais e interação física.

A personagem deve transmitir a sensação de possuir controle sobre o próprio corpo, sem impedir a liberdade de manipulação do jogador.

Preservar a filosofia:

Complexidade por dentro. Simplicidade por fora. Liberdade de desenvolvimento.

Não implementar ainda o Core Gameplay Loop.

2. Protocolo de execução

- Auditar a arquitetura existente.
- Criar uma branch dedicada.
- Salvar integralmente este escopo no repositório.
- Criar CHECKPOINT_1_3_5.md.
- Elaborar o planejamento arquitetural antes da implementação.
- Realizar commits e push após cada etapa funcional validada.
- Preservar as funcionalidades anteriores.
- Não reconstruir sistemas que já funcionam adequadamente.

3. Auditoria do controle corporal

Investigar a integração entre:

- Active Ragdoll.
- Full Body Rig.
- Ground Contact.
- Controle muscular.
- Action Composer.
- Posturas personalizadas.
- Cinemática inversa.
- Interação por touchscreen.
- Restrições articulares.
- Colisões corporais.
- Centro de massa.

Identificar conflitos de autoridade, controladores concorrentes, instabilidades e limitações de movimento.

4. Character Control Authority

Estabelecer uma arquitetura unificada de autoridade corporal.

Separar conceitualmente:

- Intenção postural.
- Sustentação muscular.
- Equilíbrio.
- Ações procedurais.
- Manipulação externa.
- Respostas físicas.
- Recuperação postural.

Permitir que esses sistemas cooperem sem disputar permanentemente o controle dos mesmos membros.

A autoridade deve ser adaptativa, localizada e progressiva.

Não criar um segundo controlador corporal concorrente.

5. Persistent Muscle Authority

Validar a implementação existente e corrigir eventuais deficiências.

Garantir:

- Sustentação muscular independente do contato com o chão.
- Controle ativo da cabeça, pescoço e tronco.
- Manutenção postural durante suspensão.
- Transições suaves entre estados físicos.
- Preservação dos modos de relaxamento.
- Respostas naturais a forças externas.

A personagem não deve se tornar passiva simplesmente por perder contato com o chão.

6. Adaptive Balance

Implementar ou aprimorar:

- Transferência dinâmica de peso.
- Equilíbrio unilateral.
- Compensação pelo tronco e pelos braços.
- Flexão adaptativa dos joelhos.
- Ajustes de apoio dos pés.
- Passos compensatórios quando necessários.
- Recuperação após perturbações.
- Reconhecimento de situações em que recuperar o equilíbrio é fisicamente impossível.

Permitir quedas naturais quando necessário.

Evitar correções instantâneas, teletransportes ou forças desproporcionais.

7. Adaptive Pose Control

Transformar as posturas existentes em referências adaptativas, não configurações rígidas.

Validar especialmente:

- Em pé.
- Sentada.
- Agachada.
- Ajoelhada.
- Deitada.
- De bruços.
- Posturas personalizadas.

Permitir transições intermediárias naturais e combinações compatíveis.

Preservar a intenção postural durante perturbações externas, respeitando as limitações biomecânicas.

8. Cooperative Physical Interaction

Aprimorar a cooperação entre o jogador e o controlador corporal.

Garantir:

- Manipulação precisa por toque direto.
- Resistência muscular proporcional.
- Resposta localizada à manipulação.
- Compensação natural dos membros não manipulados.
- Recuperação progressiva após a liberação.
- Multitouch independente.
- Ausência de conflitos com a câmera.

Evitar tanto a passividade excessiva quanto a resistência exagerada.

9. Action Composer Refinement

Aprimorar a integração entre ações procedurais, posturas e física.

Garantir:

- Combinação de ações compatíveis.
- Controle de ritmo, intensidade e amplitude.
- Transições progressivas.
- Adaptação ao estado físico atual.
- Interrupção e retomada naturais.
- Respeito às restrições articulares.
- Ausência de movimentos abruptos ou deformações anormais.

Preservar o Action Composer como componente central para a futura autonomia corporal.

10. Motor Reflexes

Introduzir respostas motoras procedurais básicas:

- Compensação de desequilíbrio.
- Proteção durante quedas.
- Reorganização dos apoios.
- Ajustes naturais dos membros.
- Estabilização da cabeça.
- Recuperação postural.

Não implementar ainda personalidade, emoções, memória ou inteligência generativa.

11. Experiência do jogador

Preservar a interface minimalista existente.

Não expor parâmetros técnicos desnecessários.

Priorizar:

- Precisão.
- Responsividade.
- Previsibilidade.
- Naturalidade.
- Liberdade de movimento.
- Orientação vertical no Android.
- Compatibilidade com PC.

A complexidade dos controladores deve permanecer interna.

12. Compatibilidade modular

Validar integralmente com Rosé e BUBUROSTO.

Não introduzir dependências específicas de uma personagem no núcleo do controlador.

Utilizar os perfis individuais para diferenças anatômicas, distribuição de massa, proporções e parâmetros musculares.

Preservar a integração futura com o Character Import Wizard.

13. Validação funcional

Executar testes específicos de:

- Apoio unilateral.
- Suspensão corporal.
- Recuperação do equilíbrio.
- Manipulação independente dos membros.
- Transições posturais.
- Combinação de ações.
- Quedas e recuperação.
- Contatos com superfícies.
- Multitouch.
- Interações prolongadas.
- Estabilidade e desempenho.

Comparar os resultados com a versão anterior.

Gerar vídeos reais demonstrando os comportamentos implementados.

14. Critério fundamental de sucesso

A interação física deve ser suficientemente natural, responsiva e interessante para proporcionar uma experiência agradável mesmo sem atividades, objetivos, barras de progressão ou recompensas.

Não considerar a atualização concluída apenas porque os testes automatizados foram aprovados.

Avaliar também a qualidade visual, a estabilidade física e a experiência de controle.

15. Entrega

- Testes de regressão.
- Validação com ambas as personagens.
- Capturas e vídeos reais do Godot.
- Documentação técnica em português.
- Tutorial de utilização.
- Checkpoint atualizado.
- Commits e push.
- ZIP completo da versão.

Não simular resultados.

Diferenciar explicitamente testes desktop, emulação de touchscreen e testes realizados em Android físico.
