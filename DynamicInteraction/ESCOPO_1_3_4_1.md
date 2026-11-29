ROSE — 1.3.4.1 Character & Clothing Refinement

Repositório: https://github.com/greenspyder/Blender

Commit base: 567f1e28853d4a02d27b366baf9c8f8886b4d559

1. Missão

Corrigir os problemas identificados durante os testes reais da versão 1.3.4 no Android.

Não avançar para a 1.3.5.

Preservar a arquitetura modular, a interface atual e todas as funcionalidades que já funcionam corretamente.

2. BUBUROSTO — Correção dos olhos

A personagem está sem olhos devido à ausência de um arquivo necessário.

- Investigar os arquivos originais do Blender.
- Identificar e recuperar os recursos ausentes.
- Corrigir referências, materiais, texturas e dependências.
- Garantir que todos os recursos necessários estejam incluídos no pacote final.
- Validar visualmente a personagem dentro do Godot.

3. BUBUROSTO — Cabelo

O cabelo atualmente utilizado é um modelo inacabado e não foi aprovado pelo usuário.

- Remover o cabelo atual da configuração padrão da BUBUROSTO.
- Deixar a personagem sem cabelo temporariamente.
- Preservar a arquitetura modular para integração futura de um cabelo definitivo.
- Não criar outro cabelo sem autorização.
- Não excluir os arquivos originais do Blender.

4. BUBUROSTO — Ajuste dos figurinos

Os figurinos atualmente apresentam encaixe corporal insatisfatório.

Realizar uma auditoria individual de cada peça, considerando:

- Proporções anatômicas.
- Posicionamento.
- Escala.
- Rigging.
- Pesos de deformação.
- Clipping.
- Compatibilidade com diferentes posturas.
- Materiais e qualidade visual.

Não presumir que uma roupa corretamente ajustada à ROSE funcionará automaticamente na BUBUROSTO.

Utilizar adaptações específicas por personagem dentro da arquitetura modular existente.

5. ROSE — Remoção da túnica

Remover a túnica do catálogo de figurinos da ROSE.

A peça apresenta problemas visuais e físicos e não deve permanecer disponível na interface do jogador.

Preservar os arquivos originais para eventual recuperação futura.

6. Sistema de figurinos

Auditar integralmente o sistema existente de seleção de roupas e física de tecidos.

Garantir:

- Seleção independente de peças de vestuário.
- Combinação de figurinos compatíveis.
- Ajuste adequado de roupas íntimas como peças independentes.
- Resposta física dos tecidos a contatos e movimentos.
- Ausência de conflitos entre figurinos, rigging e Active Ragdoll.
- Consistência entre ROSE e BUBUROSTO.

Investigar as causas dos problemas recorrentes, em vez de aplicar apenas correções superficiais.

7. Testes obrigatórios

Validar individualmente ambos os personagens.

Testar:

- Aparência inicial.
- Olhos e materiais.
- Figurinos disponíveis.
- Deformações durante movimentos.
- Posturas sentadas, em pé e agachadas.
- Active Ragdoll.
- Action Composer.
- Física de tecidos.
- Troca de personagens.
- Interface vertical.
- Reimportação do projeto a partir do ZIP final.

Gerar capturas reais do Godot para comprovar os resultados visuais.

8. Protocolo de entrega

- Criar branch dedicada.
- Criar CHECKPOINT_1_3_4_1.md.
- Salvar integralmente o escopo.
- Realizar commits e push incrementais.
- Executar testes de regressão.
- Atualizar a documentação em português.
- Disponibilizar o ZIP completo.
- Verificar a integridade do pacote e suas dependências.

Não declarar uma funcionalidade corrigida sem evidências.

Não simular testes nem declarar validação em Android físico quando realizada exclusivamente em desktop.

Não iniciar a 1.3.5.
