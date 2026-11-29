# Checkpoint ROSE 1.3.4

Branch `rose/modular-model-integration-1.3.4` · base `e2167ed496a5976cb68898613b4eb72fa109fcc0`.

## 1/7 · Auditoria e planejamento

Concluída. Arquivos publicados: `ESCOPO_1_3_4.md`, `PLANO_1_3_4.md` e este checkpoint. As dependências dos controladores, os achados referentes aos dois modelos e os critérios de cada etapa estão no [plano](PLANO_1_3_4.md).

A fonte BUBUROSTO abriu no Blender 5.1.2. Foram verificados objetos, coleções, hierarquia, transformações, malhas, grupos de vértices, morphs, materiais, imagens e modificadores. O Blender 4.3.2 instalado não lê o formato 5.1. O arquivo original é o blob `42a1f73abd91dd2de1cd3b81c09c1fb943acfcc7`. A integração exige unir as hierarquias de deformação da cabeça e do corpo e separar o figurino das peças de prova.

Pendentes as etapas 2–7. Próxima ação: implementar o contrato universal e o validador, mantendo a compatibilidade do adaptador legado da Rosé.

## 2/7 · Fundação modular

Concluída. `rig/character_profile.gd` e `rig/rose_131.tres` separam os dados da Rosé do contrato de anatomia, canais faciais, cabelo, materiais, contato e músculos. `rig/full_body_lab.gd` usa a mesma preparação que `tools/validate_character.gd`. `rig/legacy_rose_skin.gd` implementa o adaptador legado. `rig/character_validator.gd` verifica bind, unidades, regiões de massa, ossos, hierarquia, materiais, texturas, pesos e figurinos.

Validação em Godot 4.7.2 headless. Perfil real da Rosé com zero erros e zero avisos. Os opcionais ausentes foram classificados separadamente. `tests/character_validator_test.gd` passou com perfis inválidos e conversão de escala. `tests/full_body_rig_test.gd` passou carregando explicitamente o perfil real, com os mesmos limites anteriores. Identificadas duas texturas externas do rosto da BUBUROSTO que não estão empacotadas nos arquivos Blender do repositório.

Próxima ação: exportar a derivada em metros e validar seus dados reais na importação. Pendentes as etapas 3–7.
