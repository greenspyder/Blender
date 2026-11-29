ROSE — 1.3.4 Modular Model Integration

Repositório: https://github.com/greenspyder/Blender

Commit base: "e2167ed496a5976cb68898613b4eb72fa109fcc0"

1. Missão

Transformar a ROSE em uma plataforma modular de personagens humanoides interativos, utilizando a BUBUROSTO, presente no repositório, como segundo personagem real de validação.

A integração de novos personagens não deve exigir a reconstrução dos sistemas de física, animação, interação, câmera ou interface.

A filosofia permanece:

Complexidade por dentro. Simplicidade por fora. Liberdade de desenvolvimento.

Não desenvolver uma implementação exclusiva para BUBUROSTO. Utilizar sua integração para identificar e eliminar dependências arquiteturais específicas da ROSE.

2. Protocolo obrigatório de execução

Antes de iniciar a implementação:

- Compreender integralmente todos os requisitos deste documento.
- Elaborar um planejamento arquitetural completo.
- Criar uma branch dedicada.
- Salvar este escopo integralmente no repositório.
- Criar o arquivo "CHECKPOINT_1_3_4.md".

Dividir a execução em etapas funcionais.

Após cada etapa:

- Validar as alterações.
- Atualizar o checkpoint.
- Realizar commit.
- Realizar push imediatamente.

O checkpoint deve registrar:

- Etapas concluídas.
- Arquivos modificados.
- Decisões arquiteturais.
- Testes executados e resultados.
- Problemas encontrados.
- Pendências.
- Próxima ação recomendada.

Não acumular todas as alterações para um único commit final.

Em caso de interrupção, permitir a retomada sem repetir auditorias, planejamento ou testes já concluídos, exceto quando alterações posteriores justificarem nova validação.

3. Auditoria arquitetural direcionada

Investigar:

- Character Profile.
- Character Catalog.
- Skeleton3D.
- Full Body Rig.
- Active Ragdoll.
- Ground Contact.
- Dynamic Pose Reference.
- Action Composer.
- Surface Picker.
- Cloth XPBD.
- Sistema de figurinos.
- Gameplay Controller.
- Player Experience UI.
- Contrato Blender–Godot.

Identificar dependências fixas relacionadas a:

- Nomes de ossos.
- Hierarquia esquelética.
- Dimensões corporais.
- Proporções anatômicas.
- Escala.
- Orientação.
- Nomes de malhas.
- Materiais.
- Colisores.
- Posturas de referência.
- Recursos específicos da ROSE.

Reutilizar as auditorias anteriores sempre que possível.

Não reescrever sistemas funcionais sem justificativa técnica.

4. Auditoria completa da BUBUROSTO

Localizar o modelo original no repositório e investigar:

- Armature.
- Hierarquia de objetos.
- Anatomia e proporções.
- Orientação dos ossos.
- Transformações.
- Skin weights.
- Topologia.
- Shape keys.
- Drivers.
- Expressões faciais.
- Materiais.
- Texturas.
- Cabelo.
- Vestuário.
- Modificadores.
- Compatibilidade com exportação GLB.

Comparar sua estrutura com a ROSE.

Determinar quais elementos podem ser reutilizados diretamente, quais precisam de adaptação e quais não são compatíveis com o pipeline atual.

Preservar integralmente o arquivo Blender original.

Criar uma versão derivada para integração, quando necessário.

Não alterar artisticamente a identidade visual da personagem.

5. Character Profile universal

Consolidar o Character Profile como fonte central das características individuais de cada personagem.

O perfil deve permitir configurar:

- Identificador único.
- Nome de exibição.
- Miniatura.
- Modelo 3D.
- Caminho do esqueleto.
- Mapeamento semântico de ossos.
- Escala e orientação.
- Proporções corporais.
- Distribuição de massa.
- Geometria dos colisores.
- Limites articulares.
- Configuração muscular.
- Pontos de contato.
- Posturas de referência.
- Recursos faciais.
- Cabelo.
- Materiais.
- Figurinos.
- Capacidades disponíveis.

Separar configurações individuais de comportamentos compartilhados.

Evitar duplicação de scripts, cenas e controladores.

Não utilizar condicionais específicas de personagens nos sistemas centrais quando uma configuração de perfil puder resolver o problema.

6. Bone Mapping e adaptação anatômica

Implementar ou consolidar um sistema de mapeamento semântico entre esqueletos diferentes.

Considerar:

- Pelve.
- Coluna.
- Tórax.
- Pescoço.
- Cabeça.
- Clavículas.
- Braços.
- Antebraços.
- Mãos.
- Coxas.
- Pernas.
- Pés.
- Ossos auxiliares.
- Twist bones.

Permitir diferenças de nomenclatura, hierarquia e orientação.

Preservar pesos autorais válidos.

Evitar deformações artificiais decorrentes de adaptações automáticas.

Utilizar proporções reais do personagem para calcular referências anatômicas.

O sistema deve identificar incompatibilidades, em vez de ocultá-las com valores genéricos.

7. Pipeline Blender–Godot

Estabelecer um fluxo reproduzível de preparação e exportação de personagens.

Investigar e consolidar:

- Unidades.
- Escala.
- Orientação.
- Transformações.
- Armature.
- Skinning.
- Shape keys.
- Materiais.
- Texturas.
- Exportação GLB.
- Importação no Godot.
- Configuração do Character Profile.

Automatizar etapas repetitivas quando tecnicamente seguro.

Preservar os recursos Blender necessários para futuras animações e expressões.

Documentar quais drivers e modificadores precisam ser convertidos, aplicados ou reproduzidos no Godot.

Não presumir que todos os recursos Blender são exportáveis diretamente.

8. Character Validator

Desenvolver uma ferramenta de validação de personagens integrada ao fluxo de desenvolvimento.

Identificar:

- Ossos obrigatórios ausentes.
- Hierarquias incompatíveis.
- Escalas incorretas.
- Transformações inválidas.
- Pesos problemáticos.
- Colisores inconsistentes.
- Limites articulares inválidos.
- Materiais ausentes.
- Texturas ausentes.
- Recursos incompatíveis.
- Dependências específicas de outros personagens.

Classificar os resultados em:

- Erros impeditivos.
- Avisos.
- Recomendações.
- Recursos opcionais indisponíveis.

Produzir diagnósticos claros em português, indicando como corrigir os problemas.

A ferramenta deve estar disponível ao desenvolvedor, sem poluir a interface do jogador.

9. Integração do Active Ragdoll

Integrar a BUBUROSTO utilizando os mesmos sistemas físicos compartilhados pela ROSE.

Adaptar, quando necessário:

- Distribuição de massa.
- Centro de massa.
- Colisores.
- Restrições articulares.
- Rigidez.
- Amortecimento.
- Controle muscular.
- Equilíbrio.
- Contato com o chão.
- Recuperação postural.
- Interação física direta.

Considerar as diferenças anatômicas entre os personagens.

Não copiar cegamente os parâmetros físicos da ROSE.

Não desenvolver um segundo Active Ragdoll.

Validar estabilidade, deformação visual, limites articulares e resposta a forças externas.

Evitar compensar problemas anatômicos com rigidez excessiva.

10. Compatibilidade de posturas e ações

Garantir que os personagens utilizem a mesma biblioteca de posturas e ações existentes.

Validar:

- Em pé.
- Sentada.
- Agachada.
- Caminhada.
- Inclinação.
- Postura personalizada.
- Agachamento dinâmico.
- Flexão.
- Movimentos de cabeça.
- Movimentos de braços.
- Combinação de ações.
- Ritmo.
- Intensidade.
- Amplitude.
- Pausa.
- Repetição.

Adaptar as referências às proporções individuais.

Preservar os mecanismos existentes de viabilidade física e composição de movimentos.

Uma ação incompatível deve apresentar uma justificativa clara, sem comprometer a estabilidade da personagem.

Não duplicar a biblioteca de ações para cada modelo.

11. Integração de vestuário e materiais

Adaptar os sistemas existentes de vestuário às características individuais de cada personagem.

Validar:

- Associação entre malhas e esqueleto.
- Materiais.
- Texturas.
- Deformação durante movimentos.
- Colisões.
- Física secundária dos tecidos.
- Ajustes locais existentes.
- Figurinos disponíveis.
- Compatibilidade com diferentes proporções.

Utilizar perfis individuais de vestuário e materiais.

Preservar os sistemas compartilhados de simulação.

Não expandir as mecânicas de vestuário nesta versão.

12. Preparação facial e expressividade

Investigar e preservar os recursos faciais disponíveis nos dois modelos.

Estabelecer um contrato semântico para futuras expressões:

- Sorriso.
- Piscada.
- Movimento das sobrancelhas.
- Abertura natural da mandíbula.
- Direção do olhar.
- Expressões emocionais.

Permitir que personagens possuam conjuntos diferentes de shape keys.

Recursos ausentes não devem impedir a integração corporal.

Preparar a arquitetura para a futura versão 1.7 — Anime Character Expressiveness.

Não implementar ainda o sistema completo de expressividade.

13. Preparação para cabelos intercambiáveis

Preservar o cabelo original dos personagens.

Investigar como separar:

- Malha do cabelo.
- Materiais.
- Pontos de fixação.
- Ossos auxiliares.
- Recursos necessários para futura simulação.

Preparar o contrato de integração de cabelos desenvolvidos posteriormente no Blender.

Não remodelar artisticamente o cabelo.

Não implementar ainda o sistema completo de física capilar.

14. Character Manager

Consolidar um controlador responsável pelo ciclo de vida dos personagens.

Deve permitir:

- Carregar um perfil.
- Instanciar o modelo correspondente.
- Inicializar os sistemas compartilhados.
- Configurar a física individual.
- Registrar capacidades.
- Liberar recursos do personagem anterior.
- Alternar personagens.
- Recuperar falhas de carregamento.

Evitar referências obsoletas, colisores residuais, duplicação de controladores e vazamentos de memória.

A troca de personagem deve preservar as preferências globais do jogador.

Estados físicos incompatíveis não devem ser transferidos indiscriminadamente entre personagens.

15. Integração com a Player Experience UI

Reutilizar integralmente a interface da versão 1.3.3.2.4.

O menu Personagem deve apresentar:

- ROSE.
- BUBUROSTO.
- Miniaturas reais.
- Nome.
- Estado de seleção.

Permitir alternar entre os personagens diretamente pelo jogo.

A lista deve ser gerada automaticamente a partir do catálogo.

A inclusão de um terceiro personagem não deve exigir alterações no código da interface.

Não adicionar menus técnicos, configurações avançadas ou ferramentas de desenvolvimento à experiência do jogador.

Preservar a navegação contextual, a câmera, os cartões de ações e as preferências existentes.

16. Ferramentas para integração de novos personagens

Criar um fluxo de desenvolvimento simples e documentado para adicionar personagens posteriormente.

O procedimento ideal deve consistir em:

1. Preparar o modelo no Blender.
2. Exportar o GLB.
3. Importar no Godot.
4. Criar um Character Profile.
5. Mapear os ossos.
6. Configurar as características físicas.
7. Executar o Character Validator.
8. Registrar o perfil no catálogo.
9. Validar o personagem em execução.

Automatizar o preenchimento de configurações quando possível.

Permitir revisão manual dos resultados.

Não criar uma ferramenta excessivamente complexa quando recursos nativos do Godot forem suficientes.

17. Desempenho e estabilidade

Preservar a compatibilidade com Android e PC.

Investigar:

- Tempo de carregamento.
- Consumo de memória.
- Custo da simulação física.
- Custo das deformações.
- Recursos duplicados.
- Liberação de objetos.
- Trocas repetidas de personagens.
- Estabilidade após sessões prolongadas.

Não manter personagens inativos simulando física desnecessariamente.

Comparar o desempenho da ROSE antes e depois das alterações, em condições equivalentes.

Documentar diferenças de custo entre os dois modelos.

Não apresentar medições desktop como desempenho comprovado no Android.

18. Validação obrigatória

Preservar os 39 cenários de regressão da versão anterior.

Adicionar testes específicos para:

- Validação dos dois Character Profiles.
- Mapeamento anatômico.
- Importação dos modelos.
- Inicialização física.
- Equilíbrio.
- Posturas.
- Ações simultâneas.
- Interação contextual.
- Recuperação postural.
- Deformação das malhas.
- Vestuário.
- Troca de personagens.
- Preservação de preferências.
- Liberação de recursos.
- Carregamento de perfis inválidos.
- Cadastro de personagens sem alterações na interface.

Executar testes com os dois modelos reais.

Um perfil sintético não substitui a validação da BUBUROSTO.

Gerar capturas reais da aplicação executada no Godot, mostrando:

- Seletor com os dois personagens.
- ROSE em execução.
- BUBUROSTO em execução.
- Posturas equivalentes.
- Ações simultâneas.
- Interface vertical.
- Interface horizontal.

Não utilizar mockups como evidência de implementação.

Distinguir testes automatizados, testes gráficos, eventos de toque simulados e testes efetivamente realizados em dispositivos físicos.

19. Documentação em português

Produzir um tutorial completo explicando:

- Como utilizar o seletor.
- Como adicionar um novo personagem.
- Como preparar um modelo no Blender.
- Como exportar corretamente.
- Como mapear ossos.
- Como configurar colisores.
- Como ajustar propriedades físicas.
- Como preservar shape keys.
- Como registrar expressões.
- Como integrar materiais e figurinos.
- Como preparar cabelos intercambiáveis.
- Como utilizar o Character Validator.
- Como investigar problemas de integração.

Incluir exemplos reais baseados na ROSE e na BUBUROSTO.

Documentar a arquitetura e os contratos compartilhados.

20. Etapas de execução

Executar na seguinte ordem:

Etapa 1 — Auditoria e planejamento

Auditar os modelos e a arquitetura. Registrar o plano completo e as incompatibilidades encontradas.

Etapa 2 — Fundação modular

Consolidar Character Profile, Bone Mapping, Character Validator e contratos de integração.

Etapa 3 — Pipeline Blender–Godot

Preparar a versão derivada da BUBUROSTO, exportar e validar sua estrutura visual e esquelética.

Etapa 4 — Integração física

Integrar Active Ragdoll, equilíbrio, colisores, posturas, ações e vestuário existente.

Etapa 5 — Character Manager e interface

Implementar o ciclo de vida e validar a alternância real entre os personagens.

Etapa 6 — Regressão e desempenho

Executar os testes, corrigir incompatibilidades e gerar evidências reais.

Etapa 7 — Ferramentas, documentação e distribuição

Finalizar o fluxo de integração, os tutoriais, o relatório técnico e o ZIP.

Realizar commit e push ao concluir cada etapa funcional.

21. Limites de escopo

Não implementar nesta versão:

- Avatar do jogador.
- Mãos virtuais.
- Primeira pessoa.
- Novos sistemas de interação.
- Inteligência comportamental.
- Personalidade.
- Memória.
- Comunicação por voz.
- Novas mecânicas de vestuário.
- Física capilar completa.
- Reformulação da interface.
- Remodelagem artística dos personagens.

Preservar a modularidade necessária para futuras expansões sem implementar funcionalidades antecipadamente.

22. Critérios de aceitação

A versão somente será considerada concluída quando:

- ROSE e BUBUROSTO estiverem disponíveis no mesmo projeto.
- Ambos utilizarem os sistemas compartilhados de gameplay e física.
- A troca de personagens funcionar pela interface.
- Os modelos preservarem suas identidades visuais.
- As ações e posturas existentes estiverem validadas.
- Os testes de regressão estiverem aprovados.
- O processo de integração estiver documentado.
- Um novo personagem puder ser cadastrado sem duplicar controladores ou modificar a interface.
- As limitações restantes estiverem explicitamente registradas.

Caso algum requisito não possa ser atendido, documentar o impedimento técnico e não declarar sucesso artificialmente.

23. Entrega final

Disponibilizar:

- Projeto Godot completo.
- Arquivos Blender derivados necessários.
- Modelos GLB.
- Character Profiles.
- Ferramentas de integração.
- Código-fonte.
- Testes.
- Capturas reais.
- Relatório técnico.
- Tutorial em português.
- Checkpoint final.
- "ROSE_1_3_4_Modular_Model_Integration.zip".
- "Rose_Mobile_Update.zip".

Realizar commit e push final.

Não gerar ZIPs intermediários desnecessários.

Priorizar qualidade arquitetural, estabilidade, reutilização e facilidade de desenvolvimento.

A BUBUROSTO deve representar a primeira demonstração real de que a ROSE deixou de depender de um único personagem.
