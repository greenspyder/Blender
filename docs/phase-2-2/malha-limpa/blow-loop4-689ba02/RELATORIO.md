# Blow loop sobre 689ba02 — franja na fonte sem mancha, anel fechado

Base: `689ba02`, refs `blow_novas/d9988248` e `5edcd3fc`.
Folha: `~/workspace/scratch/blow-loop4-689ba02-2026-12-17/folha_ref_antes_depois.jpg`
(ref topo-esquerda; antes/depois mesma câmera/fase; paisagem mesma câmera).

## Diagnóstico
A mancha preta sobre os olhos era a própria `hair_front_004`: os
vértices centrais da franja eram pesados em ossos de sobrancelha/
pálpebra (DEF-brow/DEF-lid) e o stretch runtime de 75 mm os puxava
sobre os olhos, com a testa descoberta. Esconder a 004 no diagnóstico
apagou mancha e faixa do topo juntas.

## Variantes renderizadas no Godot real e lidas inteiras
- A franja fonte larga (reweight + borda 1,688, sem reimport): mancha
  some, testa ainda descoberta — cache de import, refeita.
- B franja fonte |x|<0,105: mecha lateral cobre olho/bochecha direita
  — rejeitada.
- C centro |x|<0,065 borda 1,688: franja baixa sem mancha, entalhe de
  testa à direita — aproveitada.
- D (ficou) |x|<0,075 borda 1,695: franja reta baixa cobrindo a testa,
  olhos livres, sem mancha. Script `editar_franja_fonte.py` reproduz o
  GLB byte a byte da base (md5 confere): reweight p/ DEF-spine.006
  (5532 verts), borda desce 56 mm com fade no topo (4968 verts);
  stretch runtime desligado. Pose `base` renderizada sem regressão.
- E anel tubo 0,088/raio 1,13: anel fechado lê, grande demais
  (arco sobre o nariz, fundo sob o queixo).
- F anel achatado 0,90/0,76: volta a arco só — rejeitada.
- G (ficou) tubo 0,084, base 0,94/0,84, axial 0,98–1,22, projeção
  −7/−14 mm: elipse pálida fechada ao redor da haste na funda e arco
  superior/inferior na rasa, sem argola saliente.
- H paisagem fechada na cintura: perna dele maior — rejeitada.
- I tronco pitch −0,30/yaw 0,20: selo quebra (massa marrom, anel
  vira faixa vertical) — rejeitada e revertida.

## Medidas
Funda 126,0 mm, lateral 0,0; rasa 67,5 mm, lateral 0,2; dobra 12°.
Testes PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
teste_controles_02, male_body_toggle, v4_contact_limit; 0 SCRIPT ERROR
nos renders e testes.

## Residual honesto
Entalhe de testa à direita e borda da franja ainda em zigue-zague;
tronco diagonal e perna dele dominam a paisagem (H/I rejeitadas);
anel fechado lê na funda, na rasa ainda arco; massa marrom sob o
queixo. Sem prova no S25; 0.1 aberto.
