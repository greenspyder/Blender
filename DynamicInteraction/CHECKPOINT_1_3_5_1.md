> Estado: histórico (era 1.3.x, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](../AGENTS.md) e [`docs/INDEX.md`](../docs/INDEX.md).

# ROSE 1.3.5.1 · Auditoria e planejamento

Base cee9b5214c9d557b0d18926fe98149b174e5744e. O escopo original está em ESCOPO_1_3_5_1.md.

1. Reproduzir soltura, queda inclinada e arraste prolongado de uma peça nas duas personagens. Medir o estado corporal e o erro das arestas da superfície, além do custo dos controladores.
2. O ActiveBody tem força condicionada ao contato. O tronco conserva torque em suspensão. A recuperação explícita só entra na seleção de uma base e o HUD lê apenas o índice do compositor. Introduzir observação física e recuperação por fases na mesma referência, com interrupção por toque, limite de tentativas e preservação do relaxamento.
3. A peça solta agrupa vértices em células fixas, exclui faces colapsadas e mantém deslocamentos em eixos globais durante a rotação. O renderizador recalcula normais de toda a malha e cria ArrayMesh a cada atualização. Usar um proxy com vizinhança e suporte para todos os pontos, conservar detalhes em referencial local e reutilizar os buffers. O catálogo reconstrói os vínculos durante uma remoção; separar cancelamento, descarte do recurso e seleção do conjunto.
4. Comparar as coordenadas originais de hair11.002 com a cabeça importada, os materiais do corpo e os do rosto. Corrigir no importador de autoria, preservar UV, rig e expressões. Conferir vistas equivalentes antes e depois.
5. Medir com o mesmo roteiro na base e na candidata. Exercitar 20 solturas e ao menos 15 minutos de física por perfil, anexar provas visuais e testar o pacote extraído. Diferenciar execução Linux, toque emulado e Android físico.

Recuperação corporal validada. Na base, ambas ficaram caídas no primeiro impacto inclinado mesmo em Active com ganho cervical de 1,0. A interface manteve “Em pé”. Na candidata, cada perfil completou 20 ciclos consecutivos de suspensão, soltura e recuperação com inclinações dorsais, ventrais e laterais. Um novo toque durante a reorganização interrompeu a tentativa e a recuperação prosseguiu após a soltura.

Tecido e catálogo validados no Linux com eventos de toque do Godot. Em 260 ticks, as razões P99 de comprimento de aresta foram de 2,090 para 1,020 no short e de 3,896 para 1,020 na calça. Índices e canais UV coincidem com os da peça vestida. A injeção de NaN em uma partícula ficou restrita ao solver da peça. A seleção do conjunto recolocou a peça e removeu a instância solta nas duas personagens.

BUBUROSTO conferida no arquivo de estúdio e em quatro vistas reais de Godot. O módulo hair11.002 mantém 9.845 triângulos e o atlas de 256 px. O teste girou cabeça e pescoço com desvio máximo de 0,000000282 m. O rosto usa o difuso incorporado ao .blend como fonte. Os arquivos externos originais da íris e do rosto específico não estavam incorporados.

O vídeo revelou que a primeira correção ainda dava volume demais à peça no chão. A revisão seguinte distribui o contato pelas coordenadas baricêntricas da superfície desenhada e permite flexão nas diagonais. Ao tocar o piso, os dois figurinos atingiram a espessura configurada de 4 mm. O P99 final foi 1,087 no short e 1,081 na calça. A topologia de autoria agora é reaproveitada nas trocas de figurino. Os controles de catálogo, a verificação de índices e UV e o teste de falha localizada passaram novamente.

Uma segunda reprodução com a instalação limpa encontrou falha no ciclo 12 da Rosé. A referência do Ground Balance passou de −0,75 m a −27,95 m enquanto o corpo já tinha contato. As sondas passavam a começar sob o piso e o motor ativo exercia força para baixo. O controle passou a reconciliar a altura da referência com o ponto e a normal de um apoio físico quando faltam os contatos da IK. A posição dos corpos permanece sob o solver. A reprodução isolada da perda da sonda e 20 novos ciclos ininterruptos por perfil passaram, incluindo toque durante a recuperação. O HUD também considera suporte pelos pés e velocidade vertical ao indicar “Em pé”.

A suíte desktop, a entrada emulada e as capturas de ambas as personagens foram verificadas. Quatro vídeos registram a comparação entre a distribuição 1.3.5 e a candidata. Os relatórios incluem FPS, tempos, partículas, restrições, alocações instrumentadas, memória e limites de medição. A cena opcional de telemetria gravou CSV durante a troca entre personagens e observou dois contatos no ensaio desktop.

## Distribuição para validação em aparelho

- Rosé completou 15 minutos de física em 900.60 s de relógio no Linux. Nós órfãos no último minuto: 0.
- BUBUROSTO completou 15 minutos de física em 900.14 s de relógio no Linux. Nós órfãos no último minuto: 0.

O ZIP contém o projeto importável, o GLB autônomo, a derivada Blender de jogo, o relatório, o tutorial, quatro vídeos e os registros de regressão. O histórico de confirmação do CRC, tamanho e SHA-256 fica em DISTRIBUICAO_1_3_5_1.md, junto ao checkpoint no repositório. Hardware Android ainda pendente. A cena opcional tools/medir_sessao.tscn permite coletar medições no aparelho.
