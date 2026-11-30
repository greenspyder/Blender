# Validação do controle corporal · Godot 4.7.2

## O que foi executado

| Ambiente | Evidência |
|---|---|
| Desktop Linux, física a 120 Hz | 50 scripts de regressão com código de saída zero em processos isolados. A suíte percorre controle, posturas, IK, equilíbrio, contatos, tecidos, troca de modelo e entrada. |
| Desktop com imagem | Cena principal no renderizador OpenGL Compatibility, Mesa llvmpipe. Duas gravações de 31,6 segundos, 474 quadros do Godot cada, H.264, 448 × 608 e 15 fps. O teste de layout também abriu retrato e paisagem no X11. |
| Entrada emulada no desktop | Eventos de mouse, roda, toque, arraste e dois índices de toque pelo viewport do Godot. Verificados troca do dedo principal, soltura parcial, cancelamento, câmera e perda de foco. |
| Android físico | Sem execução em aparelho nesta entrega. Latência do painel, conforto dos gestos, desempenho da GPU móvel e comportamento térmico permanecem sem medição. |

[Saída dos testes](execucao.txt) · [Códigos de saída](regressao.tsv) · [Layout retrato](ui-portrait.jpg) · [Layout paisagem](ui-landscape.jpg)

## Comparação com a 1.3.4.1

Mesma cena, perfis originais, motor, passo físico, impulso normalizado e gesto de elevação do tórax. O desvio da cabeça mede o ângulo entre a orientação física e a referência. O eixo vertical é a projeção do vetor unitário da pelve à cabeça, com 1,0 correspondendo à vertical. A janela estável da pega incluiu 209 ticks sem contato com o chão em cada ensaio.

| Medida | Rosé 1.3.4.1 | Rosé 1.3.5 | BUBUROSTO 1.3.4.1 | BUBUROSTO 1.3.5 |
|---|---:|---:|---:|---:|
| Desvio médio da cabeça em suspensão | 71,54° | 0,17° | 71,59° | 0,83° |
| Menor projeção vertical do tronco em suspensão | 0,779 | 0,998 | 0,664 | 0,998 |
| Contato de um único pé em 160 ticks do ensaio unilateral | 140 | 140 | 142 | 142 |
| Controle corporal, mediana por tick | 0,258 ms | 0,299 ms | 0,279 ms | 0,308 ms |
| Controle corporal, p95 por tick | 0,314 ms | 0,364 ms | 0,366 ms | 0,375 ms |

O tempo foi medido no controlador durante o ensaio unilateral. Cada perfil executou 160 amostras após aquecimento. A variação inclui custo do host. O valor não mede o quadro completo do jogo.

Com impulso lateral de 0,50 × √(gravidade × comprimento da perna), ambas acionaram um passo compensatório e terminaram com os dois pés apoiados. Em 90 segundos físicos por personagem, cada uma completou 12 pegas alternadas e 12 solturas. A separação máxima entre esqueleto exibido e referência articular física ficou abaixo de 0,21% do comprimento da perna nas duas.

## Revisão das gravações

| Personagem | Capturas | Gravação |
|---|---|---|
| Rosé | [Seis momentos](rose.jpg) | [Ver vídeo](rose.mp4) |
| BUBUROSTO | [Seis momentos](buburosto.jpg) | [Ver vídeo](buburosto.mp4) |

As filmagens mostram o segundo dedo continuando ativo após a soltura do primeiro, elevação pelo tórax com os pés livres, aterrissagem, apoio unilateral, impulso lateral e transições entre posturas. O enquadramento muda antes das posturas no chão para mostrar o giro. A suspensão usa o gesto corporal da cena principal. O impulso lateral do ensaio é aplicado pelo roteiro de captura. As legendas identificam a ação solicitada, inclusive durante a transição.

Na primeira revisão, um pino na pelve permitiu que o corpo virasse de cabeça para baixo. O teste desse pino continua útil para verificar os torques internos sem apoio no chão. Na tomada seguinte com a mão sustentando o tórax, o tronco ficou vertical, mas a cabeça ainda pendia. A tomada final incorpora a compensação cervical e mostra a cabeça orientada enquanto os pés estão livres.

A recuperação varia conforme onde estão os apoios. Alguns ângulos escondem os antebraços atrás do tronco na suspensão e a personagem apoia os cotovelos no decúbito. No vídeo da Rosé também há sobreposição entre peças do figurino. O ensaio de estabilidade e as medidas de orientação não equivalem a uma avaliação de conforto por um jogador em aparelho físico.

## Reprodução

Na pasta de `project.godot`, execute o Godot com `--headless --import`. Rode cada `tests/*_test.gd` com `--headless --fixed-fps 120 --script res://tests/NOME.gd` e um diretório de dados de usuário isolado. O script `tools/control_comparison.gd` aceita as duas versões do projeto. Para gravar no desktop, crie uma pasta de destino e execute `godot --rendering-method gl_compatibility --fixed-fps 15 --script res://tools/adaptive_control_capture.gd -- rose /caminho/destino`. Use `buburosto` para a segunda personagem e codifique os JPG em sequência a 15 fps.
