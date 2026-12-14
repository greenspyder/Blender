# Referências — aplicação P0–P2 perna titjob (2026-12-14)

Pesquisa antes de aplicar (fontes citadas; aplicação declarada):

- Julgar pesos em poses extremas, não no rest; limitar a 4 influências
  cedo (não só no export) para a suavização não espalhar pesos minúsculos
  que o truncamento depois destrói; gradiente largo através do quadril,
  Smooth leve; corretivos onde peso nenhum resolve.
  https://seemerce.com/en/learn/motion-video/three-d-and-blender/rigging-and-animation/skinning/
- Quadril/coxa é das juntas mais difíceis: bloquear por osso mais próximo,
  depois misturar loops vizinhos com o quadril (fade largo), testando em
  abertura extrema (split) — é o nosso P0 na linha média da virilha.
  https://forums.autodesk.com/t5/community-blog-m-e-english/skinning-a-character-in-3ds-max-part-5-hips/ba-p/13893110
- LBS perde volume em twist/flexão; PSD/corretivos corrigem o residual que
  peso não resolve; rasgo na virilha = pesos ausentes/desbalanceados,
  reparo com pintura direcionada ou corretivo — P1 (desempilhar morphs,
  manter grointopo) antes de dose nova.
  https://game-ace.com/blog/game-character-skinning/
- Gradientes suaves nas juntas, separação forte fora delas; testar poses
  extremas; corretivos chaveados por ângulo para o que peso não faz.
  https://semenklenov.com/journal/rigging-in-cgi/
- Do diagnóstico verificado (f7ff2ae3…/RECEITA 0eec8e59…): fade largo do
  quadril, helper antes do PSD, stretch/max_local por região como mapa de
  julgamento; referências completas em
  `../perna-titjob-diagnostico-2026-12-14/REFERENCIAS.md`.

Aplicação aqui: P0 partilha simétrica da linha média com perfil suave em
y/x (pelve/ass ↔ coxa L/R), fundindo pelvis.L/R em DEF-spine (matrizes de
skinning idênticas na pose, verificado — libera slot top-4); P1 pilha de
9 morphs de coxa a dose 0 no render (grointopo mantido); P2 suavização
mascarada perna+virilha + re-perfil, truncamento top-4 re-medido
(max_local virilha/perna) antes do print.
