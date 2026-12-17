# Blow — blush suave e saliva translúcida (regressão Kimi R22/R23)

Lucas julgou: blush regrediu saturado até os olhos, saliva icicle.
Base: `f1865c4` (R23). Referência: `blow_novas/d9988248` (blush rosa
suave abaixo dos olhos, saliva só brilho/fio fino).

## Variantes renderizadas no Godot real e lidas
- Base R23: blush vermelho saturado cobrindo olhos/nariz; saliva branca
  em placas horizontais e gota oval na retirada.
- A: reverte R23 ao nível suave anterior (alpha 0,82→0,44, cor
  (0,99;0,42;0,44)→(0,99;0,58;0,56), tamanhos/offset anteriores,
  CHEEK_OUT 0,056→0,048) e baixa opacidade/emissão da retirada
  (0,58→0,30 / 0,42→0,22). Blush certo, fio ainda grosso.
- B: faixas de brilho mais estreitas/curtas, fio/gota mais finos.
  Melhor, fio do queixo ainda oval solto.
- C (ficou): fio do queixo mais fino/curto e centro alinhado.

## Medidas (mesma câmera/fase)
Funda 126,0 mm, lateral 0,0; rasa 67,5 mm, lateral 0,2; dobra 12°.
Testes PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
teste_controles_02, male_body_toggle, v4_contact_limit. 0 SCRIPT ERROR
nos renders.

## Residual
Anel labial ainda arco pálido, não anel fechado da ref; franja não
reta/baixa; tronco diagonal e perna dele dominam a paisagem; saliva
ainda lê fio fino visível, não o filme quase invisível da ref.
Sem prova no S25; 0.1 aberto.
Folha: `~/workspace/scratch/kimi-blush-saliva-2026-12-17/folha_ref_antes_depois.jpg`
