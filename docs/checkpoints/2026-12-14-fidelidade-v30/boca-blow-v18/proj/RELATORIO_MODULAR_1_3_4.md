# ROSE 1.3.4 · Relatório de integração

Rosé e BUBUROSTO compartilham uma cena de gameplay, uma biblioteca de ações e um Active Ragdoll. O seletor usa o catálogo de Resources. A validação de desenvolvimento e a preparação em execução resolvem os mesmos caminhos, bones e vínculos. A personagem anterior é liberada na troca. Preferências globais continuam no arquivo do jogador e cada conjunto e suas camadas ficam associados ao identificador da personagem.

## Contratos e evidências

| Sistema | Contrato e verificação |
|---|---|
| Perfil e catálogo | O perfil associa malhas, dados físicos, recursos faciais e cabelo. A UI percorre o catálogo, inclusive no teste de cadastro de um terceiro perfil. |
| Referência e física | Os 16 papéis resolvidos pelo perfil alimentam os mesmos segmentos físicos. As proporções são medidas no repouso. A referência de postura move a cópia numérica do esqueleto. As juntas físicas dirigem a skin visível. |
| Chão e ações | Solas por lado, limites, carga e apoios determinam a viabilidade da ação. Foram exercitadas seis bases, tração, recuperação, pausa, repetição e composição. |
| Superfície e tecido | O picker usa morphs e quatro ou oito influências. A malha dinâmica conserva pesos, UV e índices. O proxy XPBD usa tecido, zonas de apoio e colisores configurados por peça. |
| Autoria | A BUBUROSTO foi preparada da fonte Blender 5.1. A cena de jogo tem 124 ossos, 16 malhas, sete imagens incorporadas e 33 alvos na malha do rosto. O estúdio original permanece no repositório. |
| Ciclo de vida | Dez alternâncias pelos cartões liberaram as três referências monitoradas à cena, pele e corpo físico anteriores. Permaneceram 16 segmentos ativos. Perfil inválido foi exercitado na abertura e durante uma sessão válida. |

Os 39 cenários anteriores e quatro novos passaram no Godot 4.7.2 para Linux. Os quatro novos cobrem o validador, corpo dos dois modelos, ciclo de vida e deformação das peças. A análise de sintaxe abrangeu 123 scripts. A entrada contextual e o menu também foram executados com janela X11 e eventos de toque injetados. As oito capturas remontam à aplicação renderizada em OpenGL Compatibility por Mesa/llvmpipe. Os tamanhos de janela em retrato e paisagem exercitam o layout do celular. A execução em Android físico e a medição em GPU móvel permanecem pendentes.

[Resultados de regressão](validation_modular/regressao/results.json) · [Capturas](validation_modular/capturas/) · [Ciclo de vida](validation_modular/trocas.log) · [Fontes, hashes e morphs](validation_modular/importacao.json)

## Calcinha e sutiã

A calcinha rendada da Rosé veio de ROSE_Clipes.blend. A peça Forro da BUBUROSTO veio do objeto EUNJI PANTIES.001. Cada sutiã é uma derivada da roupa superior da própria personagem. Os rigs e materiais foram verificados com as peças ativadas individualmente e juntas. A física usa os colisores segmentados do corpo. A colisão contínua entre todas as camadas de tecido e a ausência de interpenetração em poses arbitrárias extrapolam o que foi ensaiado.

| Maior deslocamento local medido sob tração e caminhada | Rosé | BUBUROSTO |
|---|---:|---:|
| Calcinha | 15,00 mm | 15,04 mm |
| Sutiã | 12,53 mm | 12,14 mm |

Os valores medem o afastamento dos vértices em relação à malha de bind, separadamente do deslocamento corporal no mundo. O cenário verificou UV, pesos, índices, seleção e colisores de cada peça. [Log das quatro peças](validation_modular/regressao/modular_garment_test.log)

## Desempenho medido no desktop

Médias de duas execuções por caso, em ordem invertida na segunda rodada. Mesma máquina Linux AMD EPYC 9V45, modo headless, qualidade equilibrada, processamento fixo em 60 e física em 120 Hz. Após 180 passos de aquecimento, foram medidos 720 passos de caminhada com cabeça e braços ativos. A carga inclui ler o projeto da cena principal e inicializá-la. A memória é a alocação estática monitorada pelo motor, não a memória total do processo nem VRAM.

| Medida | Rosé na base e2167ed | Rosé 1.3.4 | BUBUROSTO 1.3.4 |
|---|---:|---:|---:|
| Carga média | 698 ms | 870 ms | 905 ms |
| Tempo total por passo | 4,12 ms | 4,16 ms | 5,04 ms |
| Física do tecido por passo | 2,58 ms | 2,59 ms | 2,95 ms |
| Última atualização visual do tecido, amostrada por quadro | 5,30 ms | 5,39 ms | 8,57 ms |
| Memória estática ao final | 59,8 MiB | 67,0 MiB | 98,2 MiB |

O custo adicional observado na Rosé concentra-se na entrada e na memória. A BUBUROSTO tem custo maior de deformação. As dez trocas de personagem levaram entre 0,73 e 1,52 s. A estabilidade foi acompanhada separadamente em sessões contínuas com caminhada e duas ações. Contagens de objetos e erros máximos de juntas constam nos arquivos de cada execução. Esses ensaios não estimam duração de bateria, aquecimento ou estabilidade de sessões de horas. [Medições individuais](validation_modular/desempenho/)

## Limitação visual de origem

A fonte aponta para kobeni_eyes.png e Avatar_Girl_Sword_Furina_Tex_Face_Diffuse.png, ausentes nos arquivos disponíveis. Na captura real, a íris aparece branca. A face usa uma camada de cor incorporada do material de autoria. A fidelidade integral dos olhos e do rosto permanece pendente até recuperar as duas imagens. O tutorial descreve a reexportação com os arquivos originais. Cabelo, proporções e figurino derivam das malhas de autoria. O contrato facial expõe os alvos para uso futuro.
