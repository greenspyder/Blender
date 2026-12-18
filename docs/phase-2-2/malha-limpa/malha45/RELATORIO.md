# malha45 — franja clumps em camadas + mecha/tronco (2026-12-18 noite)

Base: `0d0d8c4a` (malha44). Cadeia local custo zero, prints p/
pacote, 0.1 aberto. Pesquisa: cabelo anime = clumps como unidade
com bordas da franja controladas e pontas afuniladas; hair cards
em camadas (cap opaco + breakup + pontas), alpha scissor/hash no
Godot, nunca blend (plano malha43, fontes citadas la).

## Variantes (Godot real, mesma camera, funda+rasa)
- A NOTCH 14mm (entalhe V entre 7 clumps na borda da franja):
  pontas legiveis, domo ainda liso. Insuficiente sozinho.
- B A + LAYER=1 (folha tras mais escura, pontas espiando entre
  clumps): separacao de mecha le de verdade, domo quebrou.
  Faixa um pouco forte.
- C NOTCH 10mm + camada suave (COL 0.45/Z 5mm) + LOCK_TAPER
  0.88/GAP 0.70 + EYE_CURVE 8mm: clumps limpos nas duas fases,
  mecha afunila, orelha coberta. Ganho claro.
- D final C + runtime: clavicula curta/suave (0.078->0.064,
  cova fina), areola menor, comissura do anel redonda
  (-0.060->-0.048) sem espinho tao fino. Bico rosa da malha
  segue deslocado (areola desenhada nao le — residual).

## Refatoracao/documentacao
Defaults do bake_rosto_glb.py = malha45 (NOTCH/LAYER novos);
GLB final reproduz por md5 (a1b364a4...) sem envs. Quota de
disco estourou 2x: limpei caches .godot de worktrees velhas e
GLBs candidatos regeneraveis, folhas/relatorios preservados.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
graus inalteradas. Diff final x base >10: 38.665 px funda /
41.366 px rasa. 0 SCRIPT ERROR.
PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
male_body_toggle, pose_registry_contract. Sem S25; 0.1 aberto.

## Residual honesto
Franja em clumps mas ainda alta vs ref (baixar abre escalpo,
cap rejeitado malha43), mecha massa unica afunilando, olho
desenho planar na malha, blush mancha vs rosa largo da ref,
tronco diagonal leve, bico rosa oval deslocado, espinho rosa
menor ainda no contato (runtime). Diferenca ref x jogo ainda
reconhecivel — cadeia segue.
