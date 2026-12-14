# ROSE 1.3.3.2.4 · Experiência do jogador

Base auditada: `64a5fff5f05b65c219a83f17ffa68eee3480cb7f`. A auditoria física anterior continua em [Ações e vestuário](AUDITORIA_ADAPTATIVA_1_3_3_2_3.md).

| Origem | Situação encontrada | Integração da interface |
|---|---|---|
| Gameplay e Active Ragdoll | O jogo herda a seleção por raio, a mola de arraste e a captura de pose. A escolha corpo/câmera precede o toque. | Classificar uma vez no início do ponteiro. Reutilizar o vínculo físico e soltar em cancelamento ou perda de foco. |
| Câmera e HUD | Painel flutuante, seletor de modo e sliders de órbita disputam área com a personagem. | Órbita contextual, pinça, roda e um único atalho de recentralização. |
| Action Library e Composer | O estado público já fornece disponibilidade, motivo, máscara e parâmetros independentes. O menu mostra uma ação por vez. | Gerar cartões por identificador e usar request_action e action_state. |
| Pose Library | O editor de bancada mistura edição de juntas e gerenciamento de arquivos. | Editar a referência corrente na sessão. Manter o editor técnico acessível pela cena de bancada no Godot. |
| Character Profile | O modelo e o esqueleto já são configuráveis. Não há catálogo visual. | Registrar os perfis de personagem e seus retratos em um recurso consumido pela apresentação. |
| Vestuário | O controlador já oferece perfis, troca de conjunto e ajuste por toque. | Usar os comandos existentes e conservar o modo temporário de tecido. |
| Preferências | ConfigFile guarda a câmera, a modalidade antiga e opções de roupa. | Ler as chaves compatíveis, validar os valores e salvar qualidade e câmera automaticamente. |

Cada checkpoint é publicado na branch `rose/player-experience-1.3.3.2.4`. A validação inclui os comportamentos físicos existentes, entrada pelo viewport, alinhamento das categorias e capturas da cena principal em execução.

## O que mudou para o jogador

A cena principal abre com o corpo disponível ao toque. A navegação apresenta quatro destinos, usa cartões com estado selecionado e recolhe as opções individuais até o jogador pedi-las. O menu de bancada e o painel de câmera deixaram a cena de jogo. O espaço reservado ao painel diminui quando há pouco conteúdo, como no seletor com uma única personagem. O enquadramento acompanha o espaço disponível ao expandir um painel.

## Componentes e contratos

| Componente | Responsabilidade |
|---|---|
| `gameplay/gameplay_ui_controller.gd` e `gameplay/ui/player_theme.tres` | Montar o HUD, respeitar área segura, alternar orientação da navegação, abrir e fechar painéis. O Theme define fonte, estilos e estados. |
| `gameplay/ui/actions_view.gd` | Gerar cartões a partir de `action_state()`, atualizar motivos físicos e emitir `request_action(id, ativo, parâmetros)`. Apenas um conjunto de parâmetros fica expandido. A edição de pose chama a API de referência existente. |
| `gameplay/ui/wardrobe_view.gd` | Consultar `wardrobe_state()`, enviar comandos de conjunto e material e ativar temporariamente a captura de tecido. |
| `gameplay/ui/player_options.gd` e `character_catalog.gd` | Apresentar preferências e perfis cadastrados. O ID é persistente e o retrato é um recurso opcional do Character Profile. A troca usa a cena principal com o perfil selecionado. |
| `gameplay/gameplay.gd` | Arbitrar o início do gesto entre HUD, corpo, tecido e cenário. Registrar o ponteiro até soltar, cancelar ou perder foco. A máscara de obstáculos impede a seleção corporal através do assento. |
| `gameplay/camera_overlay.gd` | Aplicar órbita, limites de zoom e deslocamento de enquadramento. A preferência guarda a orientação escolhida pelo jogador, separada do deslocamento transitório do painel. |

O toque entra por `_unhandled_input` depois da interface. Os controles visíveis também delimitam explicitamente a área bloqueada. Durante o arraste, `_input` acompanha somente o ponteiro já capturado. Na interação corporal o vínculo continua sendo a mola do Active Ragdoll. O teste de silhueta aproveita o Surface Picker existente. No tecido o controlador mantém a mesma seleção localizada e o mesmo solver XPBD.

Nos painéis, a atualização periódica de disponibilidade usa o tempo de apresentação e é limitada a cinco consultas por segundo quando necessária. A alteração direta de uma ação atualiza os cartões no mesmo comando. A UI fica fora do tick do solver. Os recursos de diagnóstico e as cenas de bancada continuam no projeto para abertura pelo editor.

As chaves de `user://gameplay_ui.cfg` mantêm a orientação de câmera e o figurino existentes. A antiga modalidade exclusivamente de câmera passa ao controle contextual. A restauração no menu recupera as qualidades padrão da plataforma, o conjunto, o material Natural, o pano independente, o enquadramento e a sensibilidade.

## Validação no Godot

| Cenário | Evidência |
|---|---|
| Corpo e cenário | Toque e mouse sobre o tórax criaram vínculo. O arraste corporal saiu da silhueta sem girar a câmera. A órbita cruzou o corpo sem criar vínculo. Cancelamento e perda de foco liberaram a captura. [Teste de entrada](validation_player/player_input_test.log) |
| Gestos e painéis | Dois dedos mudaram o zoom. Botão direito e roda atuaram sobre a câmera. Um gesto iniciado no painel foi arrastado para fora sem atingir o corpo ou girar a câmera. [Teste de entrada](validation_player/player_input_test.log) |
| Navegação e ações | Eventos reais do tipo InputEventScreenTouch foram injetados no viewport. Abriram o painel e ativaram duas ações por seus cartões. Ritmo e pausa foram alterados individualmente. Controles recolhidos puderam ser reabertos. [Teste da interface](validation_player/player_interface_test.log) |
| Resoluções | Os retângulos da navegação e do painel foram verificados em 360×640, 486×864, 900×450 e 1280×800. Controles visíveis foram conferidos em relação à largura mínima do texto. [Geometria de cada caso](validation_player/player_interface_test.log) |
| Preferências e catálogo | O teste recriou a cena, conferiu câmera, material e qualidades e restaurou os padrões. Um perfil temporário registrado apenas no teste foi selecionado e carregado pela cena. A distribuição contém somente Rosé. [Teste da interface](validation_player/player_interface_test.log) |
| Física consolidada | Agachar em pé repetiu 23,8 cm de descida com apoio nos 405 ticks. A base sentada elevou a pelve 6,95 cm. A malha deslocou 7,71 mm na alça e 16,72 mm no cós. [Ações](validation_player/adaptive_action_test.log) · [Agachamento original](validation_player/foundation_motion_test.log) · [Vestuário](validation_player/foundation_fit_test.log) |

Os 37 cenários anteriores foram mantidos. Três testes com dependências diretas da interface substituída passaram a verificar o cartão de ação, a navegação contextual e o atalho de câmera. O teste de toque no figurino agora projeta triângulos visíveis, o que permite variar o tamanho da janela. Os limites numéricos da física foram preservados.

## Capturas da aplicação executada

As imagens são leituras do viewport da cena principal, com Godot 4.7.2, X11 e renderizador OpenGL Compatibility em Linux. As orientações de celular usam o leiaute móvel simulado. A área segura de recortes físicos, os gestos do sistema Android, a legibilidade sob iluminação externa e o custo da GPU móvel ainda precisam de validação num aparelho.

| Tela | Captura |
|---|---|
| Desktop 1280×800 | [Jogo com painéis fechados](validation_player/capturas/desktop.jpg) |
| Desktop 1280×800 | [Seletor de personagem](validation_player/capturas/personagem.jpg) · [Ações simultâneas](validation_player/capturas/acoes_simultaneas.jpg) |
| Android vertical simulado 486×864 | [Menu Ações](validation_player/capturas/android_vertical.jpg) · [Parâmetros de uma ação](validation_player/capturas/acao_parametros.jpg) |
| Android horizontal simulado 900×450 | [Ajustes](validation_player/capturas/android_horizontal_ajustes.jpg) · [Vestuário](validation_player/capturas/vestuario.jpg) · [Interface recolhida](validation_player/capturas/recolhida.jpg) |

Execute `python3 tools/validate_gameplay.py` na raiz do projeto para refazer a importação, a verificação de scripts e os testes com dados de usuário isolados. Em uma sessão gráfica, use `godot --rendering-method gl_compatibility --fixed-fps 60 --path . --script tools/player_capture.gd -- /pasta/absoluta` para repetir as capturas. [Suíte completa](validation_player/results.json) · [Verificação dos scripts](validation_player/syntax.json) · [Inventário e abertura das cenas](validation_player/inventory.json) · [Tutorial em português](GUIA_JOGADOR_1_3_3_2_4.md)

## Custo e resultados

Em três pares de execuções headless alternadas no mesmo desktop, a mediana do custo da cena principal com painéis fechados passou de **3,748 para 3,679 ms por tick**. Cada execução usou um diretório de usuário novo, 240 ticks físicos de aquecimento e 720 de medição. A diferença é pequena. O ensaio mede o custo de CPU nessa situação e não mede FPS no celular. [Amostras de desempenho](validation_player/desempenho.json)

A suíte registrou **39/39 testes aprovados**, incluindo os 37 cenários anteriores e dois novos de entrada e interface. Os 114 scripts passaram na verificação de sintaxe e as 15 cenas do inventário abriram. Os arquivos do solver XPBD, da camada vestida e dos figurinos coincidem com o commit base.

Os dois novos testes também foram executados com janela X11 e OpenGL, incluindo os eventos de toque nos cartões e a troca de perfil de teste. [Entrada com janela](validation_player/x11_player_input_test.log) · [Interface com janela](validation_player/x11_player_interface_test.log)
