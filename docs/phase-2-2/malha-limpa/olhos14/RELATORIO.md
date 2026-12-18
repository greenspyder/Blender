# Rosto rodada 14 (2026-12-17)

Base `2c73a9fa` (olhos13), refs blow_novas d9988248/5edcd3fc.
Lucas autorizou processar a ponta apos o aviso e avisou: achou
feio/engracado, cuidado -- so ganho visual claro, rejeitar feio.
Local, sem GLM/Kimi. Residuais: mecha placa cinza, franja
capacete liso, ponto preto no canto externo do olho.

## Variantes renderizadas e lidas (Godot real, zoom rosto funda+rasa)
- A sulcos verticais com relevo + pontas na borda: cortina
  ondulada, borda festonada -- rejeitada (engracado).
- B sulcos finos: capacete nervurado -- rejeitada.
- C sulco fino/denso + preto: nervura continua -- rejeitada.
- D so material mais escuro (0,150 -> 0,095): placa cinza funde
  no preto da ref, mecha/franja unificadas -- ficou.
- E bases orbital/sobrancelha maiores + mecha afunilada: ponto
  some, mas abre fenda palida no cabelo -- afunilamento e base
  da sobrancelha revertidos.
- F afunilamento intermediario: fenda persiste -- revertido.
- G/H final: preto + fio da mecha sutil + so base orbital maior
  (rx 37/33 -> 42/38 mm, deslocada p/ fora): ponto do canto
  some nas duas fases, sem fenda, sem nervura.

## Medidas (mesma camera)
- Ponto preto na caixa do canto (funda): 82 -> 0 px escuros.
- Media RGB da caixa do cabelo: funda (86,0/68,4/66,5) ->
  (78,5/60,8/58,4); rasa (68,9/56,7/56,9) -> (60,5/48,4/48,0).
- Profundidade funda 142,0 mm / rasa 63,3 mm, lateral
  0,0/0,2 mm, dobra 6 graus: inalteradas. 0 SCRIPT ERROR.

Testes PASS: `blow_grossa_xray_test` (FAILURES 0),
`internal_anatomy_test`, `male_body_toggle_test`,
`pose_registry_contract_test`.

Residual honesto: franja ainda domo liso (sulco vira nervura
engracada, rejeitado), mecha ainda massa unica agora preta,
olho desenho planar, nariz lineart sem depth, orelha em
crescente. Sem prova no Galaxy S25; 0.1 aberto.
