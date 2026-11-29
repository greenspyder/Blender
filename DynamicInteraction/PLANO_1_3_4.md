# Arquitetura e plano de integração 1.3.4

Base `e2167ed496a5976cb68898613b4eb72fa109fcc0`. Branch `rose/modular-model-integration-1.3.4`. A matriz de aceitação é o [escopo integral](ESCOPO_1_3_4.md). Os resultados e a próxima etapa ficam no [checkpoint](CHECKPOINT_1_3_4.md).

## Auditoria dirigida

| Componente da base | Dependência encontrada | Decisão |
|---|---|---|
| Character Profile, catálogo e UI | O perfil já mapeia 16 papéis. Os nomes, malhas, lista de morphs e o adaptador do GLB de nove ossos são da Rosé. Os cartões já percorrem o catálogo. | Transferir detalhes individuais para recursos. Registrar o segundo perfil após testar a carga real. |
| Skeleton3D, Full Body Rig, Active Ragdoll | A validação aceita ossos intermediários. A mola e as juntas já usam papéis. O IK assume que o braço esquerdo se estende para X negativo. O recurso muscular vem da cena. | Validar a transformação efetiva e os eixos anatômicos. Obter a lateralidade pela pose de repouso e usar parâmetros físicos por perfil. |
| Ground Contact, Dynamic Pose Reference, Action Composer | O comprimento das pernas já é medido. A sola é um vetor local único para os dois pés. As ações compartilham máscaras e condições de apoio. | Aceitar contatos por lado, inclusive pés com rolls distintos. Reusar composição, limites e recuperação. |
| Surface Picker, XPBD, vestuário | O picker usa binds, morphs e materiais da instância. As regiões de tecido usam coordenadas de bind. O fallback de roupa presume os campos de malha da Rosé. | Declarar peças, capacidades e ajuste em cada perfil. Usar o mesmo solver e limitar o custo das superfícies densas. |
| Gameplay e ciclo de vida | A troca grava a seleção e reinicia a cena antes de saber se o modelo pode abrir. Preferências de roupa compartilham uma chave. A câmera tem alvo de altura fixa. | Validar antes de confirmar a seleção, garantir recuperação, liberar a instância anterior e manter preferências globais separadas das individuais. |
| Pipeline | O GLB da Rosé recebe um adaptador de skin em execução. Pose procedural e bancada física já têm contratos exercitados pelos 39 testes. | Manter compatibilidade com o modelo publicado e exportar a BUBUROSTO com uma armature de deformação preparada no Blender. |

[Contrato Blender–Godot anterior](game/GUIA_RIG_INTEGRACAO_1_3_1.md) · [Ações e figurinos](game/ARQUITETURA_ADAPTATIVA_1_3_3_2_3.md) · [Interface 1.3.3.2.4](game/AUDITORIA_PLAYER_1_3_3_2_4.md)

## Auditoria da fonte

O arquivo `BUBUROSTO.blend` tem 71.403.030 bytes, blob Git `42a1f73abd91dd2de1cd3b81c09c1fb943acfcc7`, cabeçalho Blender 5.1 e unidade de cena 1. A leitura foi feita com Blender 5.1.2 e execução automática de scripts desativada. A cena de autoria inclui variantes, referências, helpers e peças de prova afastadas da personagem.

- A armature corporal `rig` tem 451 ossos. O rig facial `Head_Funingna` tem sete e recebe uma transformação de pose que coloca o rosto na cabeça. Há ossos de twist e cadeias de controle IK/FK desconectadas da hierarquia física esperada. O ponto médio do fêmur contém `thigh_stretch.l`. A articulação do quadril está em `thigh_twist.l`. O mesmo padrão ocorre no braço. A transformação de bind deve ser preservada ao reparentar esses segmentos em uma derivada.
- `_Body` tem 12.737 vértices de base e 24 blocos de shape, incluindo a base. Há morphs corporais com valor inicial diferente de zero. Os grupos incluem máscaras e nomes de outros rigs. A derivada deve manter as influências deformadoras válidas, conservar a mistura visual de repouso e registrar vértices sem influência ou com mais influências que o formato de destino. A base dos pés está cerca de 0,32 m acima do piso da cena de autoria.
- `Face_Eye` possui 34 blocos, `Brow` possui 16. Existem alvos de sorriso, abertura, piscada e sobrancelhas. Os olhos usam ossos próprios. O cabelo posicionado na cabeça inclui a malha `Sphere` e cinco curvas Bézier, com escalas não uniformes. A malha `hair11.002` está em outra posição no estúdio.
- A cena inclui roupa íntima já posicionada, peças de prova em ABU e peças em FIT. `CALCAROSA` contém pesos de tronco e ombros. `HELLOKITTY` inclui pesos de polegar na calça. Preparar o figurino a partir das peças de autoria, alinhar pelos marcos corporais e corrigir apenas influências incompatíveis na derivada. A simulação de roupa utiliza os recursos existentes de vestuário.
- Há 97 imagens cadastradas, 43 empacotadas. Uma imagem externa ausente da cena de trabalho só afeta a distribuição se for usada por um material selecionado. Grupos toon, cages, modificadores de superfície, espessura, curvas e controles Blender precisam de conversão explícita ou limitação documentada. O cage de POPO informa divergência entre 728 e 542 vértices. Os arquivos de autoria permanecem disponíveis para edição.

## Sequência e critérios

1. **Auditoria e planejamento.** Registrar os 23 itens, rastrear o GLB ativo de Rosé e inspecionar a fonte BUBUROSTO no Blender. Conferir a ancestralidade e os dados de autoria.
2. **Fundação modular.** Separar modelo, mapeamento, materiais, expressões, cabelo e física por perfil. Validador de desenvolvimento com erros, avisos, recomendações e opcionais, incluindo casos inválidos. Validar o perfil real de Rosé.
3. **Blender–Godot.** Preparar a cópia com malhas, pesos, morphs, transformações e texturas da fonte. Exportar GLB e manter uma derivada editável. Conferir o original, origem, hierarquia, dados de skin, imagens e aparência na importação.
4. **Física.** Calibrar solas, massas, raios, ganhos e postura com o modelo real. Validar chão, banco, deformação, pegar/soltar, tecido e composição das ações com os mesmos controladores.
5. **Ciclo de vida e interface.** Integrar validação, troca, recuperação, preferências e liberação. Registrar os dois perfis com retratos do jogo. Confirmar alternância pelos cartões e cadastro adicional sem alterar a UI.
6. **Regressão e desempenho.** Executar os 39 cenários anteriores e os novos com os dois GLBs. Medir abertura, CPU, memória e trocas em condições equivalentes. Capturar desktop, retrato e paisagem no Godot. Identificar explicitamente simulação de toque e plataforma.
7. **Ferramentas, documentação e distribuição.** Escrever tutorial e relatório em português. Entregar os dois nomes de ZIP com conteúdo idêntico, conferir arquivos, importar e abrir o projeto extraído. Atualizar o checkpoint com as limitações verificadas.
