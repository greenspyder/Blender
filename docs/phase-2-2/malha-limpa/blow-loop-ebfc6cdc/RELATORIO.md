# Blow loop ebfc6cdc — sobrancelha fina, masculino escuro

Base `ebfc6cdc`, refs `blow_novas` d9988248/5edcd3fc. Folha/renders em
`~/workspace/scratch/blow-loop-ebfc6cdc-2026-12-17/` (base, candA–F,
final, folha_ref_base_final.jpg com raio-X), lidos no Godot real.

## Diagnostico
Sobrancelha triangular grossa = 2 componentes de 33 verts da superficie
`hair.sam.007` em `head_002` (provado pintando a superficie de vermelho;
x 20–61 mm, y 1,692–1,713 = 21 mm de altura). Perna dele clara
dominando a paisagem: pele do masculino clara demais vs ref (ele
escuro, cortado a esquerda).

## Variantes
- A sobrancelha y x0,45 no GLB (afina, ainda trapezio).
- B y x0,30 +2 mm (mais fina).
- C y x0,22 + inclinacao (interno desce, externo sobe) — ficou: arco
  fino expressivo como a ref, altura ~5 mm.
- D C + ele escuro (pele x0,45 so blow_grossa) + paisagem deslocada
  +60 mm (rejeitada no deslocamento: peito/cabelo cortam).
- E C + ele escuro, camera original — final.
- F projecao do anel na funda +6→+14 mm (sem ganho no risco da
  comissura — rejeitada/revertida).

## Medidas/testes
Funda 142,0 mm, rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6° (iguais a
base). PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
male_body_toggle, pose_registry_contract. 0 SCRIPT ERROR.

## Residual
Risco/pontinha da dobra da comissura continua (geometria do rosto;
projecao do anel nao fechou), perna dele ainda ocupa a esquerda da
paisagem (agora escura como a ref), saboneteira le arco desenhado.
Sem prova no S25; 0.1 aberto.
