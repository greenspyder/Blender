# Checkpoint ROSE 1.3.4

Branch `rose/modular-model-integration-1.3.4` · base `e2167ed496a5976cb68898613b4eb72fa109fcc0`.

## 1/7 · Auditoria e planejamento

Concluída. Arquivos publicados: `ESCOPO_1_3_4.md`, `PLANO_1_3_4.md` e este checkpoint. As dependências dos controladores, os achados referentes aos dois modelos e os critérios de cada etapa estão no [plano](PLANO_1_3_4.md).

A fonte BUBUROSTO abriu no Blender 5.1.2. Foram verificados objetos, coleções, hierarquia, transformações, malhas, grupos de vértices, morphs, materiais, imagens e modificadores. O Blender 4.3.2 instalado não lê o formato 5.1. O arquivo original é o blob `42a1f73abd91dd2de1cd3b81c09c1fb943acfcc7`. A integração exige unir as hierarquias de deformação da cabeça e do corpo e separar o figurino das peças de prova.

Pendentes as etapas 2–7. Próxima ação: implementar o contrato universal e o validador, mantendo a compatibilidade do adaptador legado da Rosé.
