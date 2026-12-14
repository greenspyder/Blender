# ROSE 1.3.3.2.4 · Guia do jogador

Extraia o ZIP em uma pasta nova. No gerenciador de projetos do Godot, escolha **Importar**, selecione o `project.godot` da raiz e execute o projeto. A cena abre em Rosé, com os painéis fechados.

## Usar a interface

No celular, as quatro categorias ficam na borda inferior. No computador, ficam ao lado da cena. Toque em uma categoria para abrir o painel. Toque novamente na categoria ou no **×** para fechar. Em **Ajustes → Recolher controles**, a navegação desaparece e fica um único botão de menu para recuperá-la.

| Categoria | O que fazer |
|---|---|
| Personagem | Conferir o retrato e o nome da personagem em jogo. A lista desta versão contém Rosé. |
| Ações | Escolher a postura, combinar movimentos e ajustar cada um separadamente. |
| Vestuário | Escolher um conjunto, experimentar um material, ajustar o tecido por toque e controlar o pano independente. |
| Ajustes | Mudar a qualidade gráfica, a qualidade física e a sensibilidade da câmera, recolher os controles ou restaurar os padrões. |

[Desktop](validation_player/capturas/desktop.jpg) · [Celular vertical simulado](validation_player/capturas/android_vertical.jpg) · [Horizontal com ajustes](validation_player/capturas/android_horizontal_ajustes.jpg) · [Interface recolhida](validation_player/capturas/recolhida.jpg)

## Tocar na personagem e mover a câmera

- **Android:** arraste partindo do corpo para puxar a região atingida. O vínculo continua mesmo que o dedo saia da silhueta. Arraste partindo de uma área livre para orbitar. Durante a órbita, aproxime ou afaste um segundo dedo para mudar o zoom. Levantar o dedo encerra o gesto correspondente.
- **PC:** arraste com o botão esquerdo sobre o corpo para interagir ou sobre o cenário para orbitar. O botão direito orbita também sobre a personagem. A roda ajusta o zoom.
- O botão de mira no canto superior direito restaura o enquadramento inicial. A sensibilidade em **Ajustes** controla a velocidade da órbita. A aplicação lembra o enquadramento, as qualidades escolhidas, a sensibilidade e as preferências de vestuário.
- Um gesto iniciado em um painel pertence à interface. Para começar outro gesto na cena, solte o primeiro toque. A perda de foco libera o vínculo físico.

## Combinar movimentos

1. Abra **Ações**. Toque em **Postura** para revelar os seis cartões. Escolha **Sentada** e aguarde a acomodação no banco.
2. Toque em **Agachar** e depois em **Olhar ao redor**. Cada cartão ativo recebe uma marca de seleção. O contador sob o nome ROSE acompanha as ações em execução.
3. Use a seta ao lado de **Olhar ao redor** para alterar só seu ritmo, intensidade ou amplitude. **Pausar** mantém a fase e **Repetir** controla se o movimento recomeça ao concluir o ciclo.
4. Toque em um cartão ativo para desligá-lo. Se o corpo estiver sem apoio ou sem força suficiente, a explicação aparece junto da ação.

Em **Postura → Personalizada**, use **Capturar postura atual** para partir do corpo que está na tela. Selecione a articulação e ajuste os eixos disponíveis. A referência editada fica na sessão e pode ser combinada com as ações adaptativas. Para voltar, escolha outra postura.

[Ações simultâneas](validation_player/capturas/acoes_simultaneas.jpg) · [Parâmetros individuais](validation_player/capturas/acao_parametros.jpg)

## Vestuário e qualidade

Abra **Vestuário → Ajustar tecido por toque**. O painel fecha para liberar o gesto. Arraste sobre a alça, a barra, o cós ou o pano independente. Para retomar o arraste corporal, escolha **Vestuário → Voltar ao corpo**. **Alisar ajustes** desfaz os ajustes locais. **Restaurar figurino** recupera o conjunto original. A interação manual nesta versão permite ajustar as peças dentro do curso de cobertura da versão 1.3.3.2.3.

Em **Ajustes**, a qualidade gráfica troca a suavização de bordas entre desativada, 2× e 4×. A qualidade física chama os três níveis existentes do tecido. Em uma primeira abertura no Android, o jogo seleciona Econômica. O desempenho depende do aparelho e do driver. [Menu de vestuário](validation_player/capturas/vestuario.jpg)

## Alterar a aparência no Godot

1. Abra `gameplay/ui/player_theme.tres` no Inspector. Altere a fonte padrão, as cores, o arredondamento e os estados pressionado e focado. As variações `NavTab` e `ToolIcon` distinguem navegação e ferramentas compactas.
2. Ajuste os pictogramas em `gameplay/ui/icons.gd`. Os ícones são guardados em cache. O retrato atual em `gameplay/ui/rose.jpg` foi capturado da personagem em execução.
3. O dimensionamento, a área segura e a posição dos painéis ficam em `gameplay/gameplay_ui_controller.gd`. Teste em retrato, paisagem curta e janela larga após mudar fontes ou margens.

## Registrar personagens e ações

Para outro personagem, crie um **Character Profile** com identificador único, modelo, rig compatível, nome, miniatura e figurinos. Adicione o recurso à lista **Characters** de `gameplay/ui/characters.tres`. O seletor cria o cartão a partir do registro. Selecionar outro perfil recarrega a cena de jogo com seu modelo e sua simulação. O cadastro de personagens requer validar o rig e as roupas daquele modelo. [Seletor da versão publicada](validation_player/capturas/personagem.jpg)

Uma ação nova entra pela biblioteca e pelo compositor em `gameplay/action_library.gd` e `gameplay/action_composer.gd`. Defina máscara, viabilidade, parâmetros e contribuição física. Assim que a ação aparecer em `action_state().actions`, o painel cria o cartão. A apresentação usa `request_action()` para os comandos. Para uma nova postura, adicione o nome à biblioteca e implemente a seleção correspondente em `gameplay/gameplay.gd`. O cartão de postura também é gerado pela lista.

As configurações de músculo, junta, colisão, câmera e tecido continuam nos recursos e scripts do projeto. Para diagnóstico, abra diretamente no Godot as cenas `rig/active/lab.tscn`, `rig/full_body_lab.tscn` ou `rig/balance_lab.tscn`. Use **Executar cena atual** para abrir a bancada escolhida. [Arquitetura, testes e limitações](AUDITORIA_PLAYER_1_3_3_2_4.md)
