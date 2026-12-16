# Frente homem — mãos, clipping, peça (2026-12-16)

Ponta de partida `331c7a8`. Integrado no palco (`pose_stage.gd`), malha dela intocada.

## O que a folha mostrou

`folha_perfil_antes_depois.png`: perfil antes × depois, ela sem roupa, ele e a peça no palco real. Sem print Blender do homem (os 56 PNGs são só ela). `lista-consolidada-gaps-0.1.md` não está no repo. Não há comparador Python de diferença ref×jogo; a montagem segue o `folha.py` do harness.

- ride: as mãos saíram de baixo da nádega (y 0,42 / 0,41) para o lado das coxas dele (y 0,26 / 0,24). A pelve dela está em y 0,50. Pelve dele imóvel (peça não foi solta). Os pés seguem em y −0,065.
- titjob: mãos desceram de y 1,33 (peito dela) para y 1,24, na direção dos joelhos, sem aperto inicial. Pés no apoio da cadeira (y 0,48).
- ass / amazon / boner / cum: lugar das mãos não mudou. Dedos ainda leem longos.

## Travado, com medida

- Dedos em fio: uma variante (curl 0,42/0,55/0,40 rad e escala Y 0,45) não tirou a leitura de garra na ass e na ride. Não empilhei a segunda. Suspeito: a malha do dedo não acompanha a escala do osso.
- Pés da amazon: osso do pé em y 0,109 (11 cm acima da origem). CCD de perna mirando y 0,02 levou os pés a y −0,24 (atravessou). Revertido. Apoio da amazon continua 109 mm fora.
- Peça: o mecanismo único de mira não foi alterado. A sonda que pegava o osso mais alto não é a glande (titjob deu y 3,34). Não há número válido de lateral da ponta nesta rodada.
- Superfície amostrada (700×900 verts, não é interseção exata), mínimo antes: ride 50, amazon 22, ass 31, boner 31, cum 43, titjob 19 mm. Não declara zero clipping.

## Aprendizado

Mão dele se corrige por IK de braço com a pelve imóvel. IK de perna no mesmo CCD, sem pólo, empurra o pé para o lado errado — não repetir sem pólo medido. Encurtar o dedo pela escala do osso não muda a imagem se o peso não está nesse osso.

Sem prova no S25. 0.1 segue para o julgamento do Lucas.
