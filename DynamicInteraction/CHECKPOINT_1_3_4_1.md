> Estado: histórico (era 1.3.x, etiquetado 2026-12-22 sobre
> `fda54382`). Não é instrução vigente: comece por
> [`AGENTS.md`](../AGENTS.md) e [`docs/INDEX.md`](../docs/INDEX.md).

# ROSE 1.3.4.1

Base 567f1e2. O controlador 1.3.4 sempre reinsere as peças do conjunto antes de aplicar as camadas. A tração mantém o deslocamento limitado a poucos centímetros, e soltar só registra o ajuste. Ambas as causas impedem a remoção das peças externas. O catálogo inclui a túnica em passeio.tres. A BUBUROSTO importa seis malhas de cabelo e o material da íris tem referência externa ausente.

O figurino agora trata peças externas e íntimas individualmente. O teste de entrada vertical retirou blusa e short da Rosé e blusa e calça da BUBUROSTO, preservou as peças íntimas, cancelou o arraste sem remover e verificou a peça solta na cena. A túnica saiu do catálogo. A suíte completa segue em execução.

A importação da BUBUROSTO aplica material provisório às íris sem textura, remove o cabelo inacabado e ajusta as quatro peças no bind da personagem. O validador profundo aprovou ambos os perfis. Foi incluído um atalho para deixar somente as peças íntimas e feedback da distância de tração no HUD.

Regressão em Linux Godot 4.7.2 com 44 cenários aprovados e 126 scripts verificados. Os seis cenários mais afetados foram executados outra vez após fechar os recortes. Onze capturas de jogo documentam as verificações visuais. As fontes externas dos dois PNGs e a execução em aparelho Android físico continuam pendentes.

Revisão na mesma branch. Cabelo original hair11.002 integrado com textura própria, figurino inicial ajustado, peça solta simulada com XPBD e pressão bilateral da BUBUROSTO na cena principal. Capturas e vídeos em validation_refinement.
