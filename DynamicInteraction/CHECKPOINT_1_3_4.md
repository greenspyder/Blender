> Estado: histórico (era 1.3.x, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](../AGENTS.md) e [`docs/INDEX.md`](../docs/INDEX.md).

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

### Complemento solicitado durante a etapa 3

Durante a integração da BUBUROSTO, valide também a calcinha e o sutiã dos modelos existentes, garantindo que ambas as peças estejam disponíveis individualmente no sistema modular de figurinos da ROSE e da BUBUROSTO, com rigging, materiais, deformações e compatibilidade física adequados.

Caso já estejam integradas, apenas valide e documente.

## 3/7 · Pipeline Blender–Godot

Concluída. A receita em `game/authoring/prepare_buburosto.py` prepara `BUBUROSTO_Jogo.blend` e `assets/buburosto.glb`. A derivada editável reabriu no Blender 5.1.2. A importação no Godot 4.7.2 contém uma armature, 124 ossos, 16 malhas com skin e sete imagens incorporadas. O perfil em `rig/buburosto.tres` passou no Character Validator. A leitura gráfica do bind foi feita em X11/OpenGL. Contagens e hashes estão em `validation_modular/importacao.json`.

Os morphs corporais ativos e a transformação facial de autoria foram incorporados ao repouso. Os alvos faciais e os pesos deformadores válidos foram conservados na derivada. O GLB admite até oito influências por vértice. A preparação converteu curvas em malhas e corrigiu pesos de mão em 757 vértices da calça. Na calcinha foi identificada a peça fonte EUNJI. O sutiã é uma derivada curta do top de alça, pois a fonte não contém um sutiã isolado. A fonte da Rosé contém uma calcinha EUNJI preta. Ambas exigem registro individual e validação física na etapa 4.

O original continua no blob registrado na etapa 1. A captura do bind confirma o impacto das duas texturas faciais ausentes, principalmente na íris. O exportador aceita os arquivos de autoria via `--textures`. Pendentes as etapas 4–7. Próxima ação: configurar músculos, solas, figurinos e validar a resposta das duas personagens.

## 4/7 · Integração física e vestuário

Concluída no Godot 4.7.2. O mesmo Active Ragdoll de 16 segmentos usa proporções, músculos, solas, colisor pélvico e lateralidade da personagem. Os pontos de apoio são locais a cada pé. Os parâmetros específicos estão nos perfis e em `rig/active/buburosto_muscles.tres`. Foram ajustados o rig, a referência, o Ground Contact, a câmera, o controlador XPBD, o perfil de peça e a tela de vestuário.

Cada personagem dispõe de calcinha e sutiã com controles independentes. Os recursos estão em `cloth/outfits/`. A receita `authoring/prepare_rose_layers.py` exporta a calcinha rendada de autoria e um sutiã derivado do top da Rosé em `assets/rose_layers.glb`. O importador reaproveita o esqueleto corporal. A BUBUROSTO usa Forro e Sutia da derivada da etapa 3. O teste alternou as peças separadamente e juntas, conferiu skin, materiais, deslocamento de vértices nas seis bases e resposta física. A reconstrução da malha de tecido passou a preservar os atributos extras de UV encontrados na roupa original.

`tests/modular_body_test.gd` passou nas duas personagens. Houve contato com ambos os pés em pé, execução simultânea de ações, justificativa em estado passivo e recuperação progressiva. O erro máximo entre juntas na amostra ao final da recuperação foi de 0,062 mm na Rosé e 1,465 mm na BUBUROSTO. Os dois perfis passaram na validação profunda. Resultados em `validation_modular/corpo_e_figurinos.log` e `perfis_etapa4.log`. O deslocamento de vértices registrado inclui o movimento corporal no espaço do jogo.

Pendentes as etapas 5–7. Próxima ação: ativar a seleção dos dois perfis, a recuperação de falhas e as preferências por figurino.

## 5/7 · Character Manager e seletor

Concluída. O catálogo contém os dois perfis com retratos reais. A miniatura da BUBUROSTO foi capturada no jogo por X11/OpenGL. `gameplay/character_manager.gd` prepara o modelo, valida o bind e as capacidades antes da troca, entrega a instância preparada à nova cena e mantém a atual quando o perfil falha. O menu Personagem continua gerado por catálogo. O modelo corporal é carregado por caminho de recurso quando selecionado. Câmera, qualidades, tecido e sensibilidade são globais. Cada perfil retém seu conjunto e suas camadas. O arquivo legado de preferências continua legível.

Arquivos principais desta etapa: `gameplay/gameplay.gd`, `gameplay/ui/character_catalog.gd`, `characters.tres`, `player_options.gd`, `wardrobe_view.gd`, `rig/full_body_lab.gd`, os perfis e o retrato `gameplay/ui/buburosto.jpg`. A preparação das peças adicionais agora antecede a normalização do modelo. O bind da peça é convertido entre as bases de repouso dos ossos correspondentes.

`player_interface_test`, `character_validator_test` e `character_lifecycle_test` aprovados no Godot 4.7.2. Dez trocas pelos cartões liberaram as referências fracas à cena, corpo e esqueleto anteriores. Sempre houve 16 corpos físicos ativos. Seleção inválida na abertura e durante o jogo, preferências por personagem e cadastro dinâmico de um terceiro perfil foram exercitados. Resultados em `validation_modular/trocas.log` e `perfis_catalogo.log`.

Pendentes as etapas 6–7. Próxima ação: executar a regressão completa, comparar custos com a base e registrar as capturas do jogo.

## 6/7 · Regressão, desempenho e capturas

Concluída. 43 cenários de 43 aprovados, incluindo os 39 da base, e 123 scripts aprovados na análise de sintaxe. O ensaio de vestuário passou a usar uma cópia isolada do catálogo para garantir a execução nos dois modelos. A deformação local máxima medida foi de 15,00 e 12,53 mm para calcinha e sutiã da Rosé, e 15,04 e 12,14 mm para a BUBUROSTO. Ambos tiveram toque contextual, skin, materiais e colisores verificados. O teste do corpo usa a mesma precaução de isolamento.

Arquivos desta etapa em `game/validation_modular/`: regressão e logs, oito capturas gráficas e dados de desempenho. As ferramentas são `tools/modular_benchmark.gd`, `tools/modular_capture.gd` e `tools/validate_gameplay.py`. As comparações de desktop usaram a base e2167ed no mesmo host. Também foram executados 36.000 passos contínuos por personagem, cinco minutos simulados em cada uma. A contagem de objetos se manteve constante durante essas sessões. Toque injetado no software, Linux headless e execução gráfica X11 foram registrados separadamente. Android físico continua sem medição. A falta das duas texturas de autoria continua visível nas capturas.

Próxima ação: fechar os guias, montar os dois ZIPs, extrair e validar a distribuição.

## 7/7 · Ferramentas, documentação e distribuição

Distribuição da implementação modular na mesma branch. O projeto abre pela cena habitual. A versão em `project.godot` é 1.3.4 e o identificador usado nas preferências continua compatível. O guia `GUIA_MODULAR_1_3_4.md` cobre uso, Blender, mapeamento, física, roupas, face, cabelos e diagnóstico. O `RELATORIO_MODULAR_1_3_4.md` detalha os custos, limites das verificações, procedência das peças e evidências dos dois modelos. O README aponta aos pacotes e o arquivo LEIA_PRIMEIRO acompanha o projeto.

Os pacotes ROSE_1_3_4_Modular_Model_Integration.zip e Rose_Mobile_Update.zip têm conteúdo idêntico. Contêm o projeto completo, GLBs, cópia Blender derivada, ferramentas, perfis, testes, documentação e capturas. A conferência da distribuição extraída está registrada em DISTRIBUICAO_1_3_4.md, junto aos pacotes no repositório.

Pendências externas: recuperar as duas texturas faciais da BUBUROSTO para comparar sua aparência final à autoria e testar em um dispositivo Android físico para medir desempenho e entrada nativa. Com as imagens disponíveis, executar a receita com --textures, repetir a inspeção facial e atualizar o retrato. Para validação móvel, abrir o pacote em aparelho físico e repetir seleção, tração, alternância das camadas e medição das duas personagens.
