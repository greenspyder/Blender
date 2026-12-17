# Loop 698a181 — tubo sem balao, anel longe do olho, mais fundo, glande proporcional

Residuais da rodada garganta-centrar: tubo balao/aba pontuda atras
do pescoco, topo do anel perto do olho no raio-X, profundidade
54 mm lendo pouco. Pedidos novos do Lucas: glande um pouco menor
como no exemplo de introducao completa (ref 5edcd3fc, ver
`docs/phase-2-2/REFERENCIA_BLOW_INTRODUCAO_5E.md`), introducao
inicial facil e resto por alargamento da garganta; aumento gradual
sem escada ponta->haste, transicao suave.

## Mudanca (`pose_stage.gd`, so oral/blow_grossa)

- Tubo oval: topo achatado (0,62x) p/ nao subir ao olho, fundo 0,82x;
  entrada recolhida atras dos labios com boca do tubo afunilando
  (0,62->1,0 nos primeiros 45 mm) e eixo comprimido (0,85x).
- Cauda curta: avanco 0,20x, queda 1,35x pelo pescoco, raio afina
  ate 9 mm — sem aba pontuda atras do pescoco.
- Raio-X so faces frontais, alpha 0,38->0,32: frente+verso
  empilhados liam balao magenta solido sob a boca no palco.
- Anel labial topo achatado 0,88->0,82 (longe do olho).
- Profundidade do ciclo 30-54 -> 32-58 mm, perto do teto anatomico
  de 60 mm sem passar (alem: engasgo+retracao, rosto intacto).
- Glande proporcional: meio da haste -3% e glande -10% no diametro
  (escala dos ossos DEF-Bone.002/.001, so oral), transicao suave
  pelos pesos entre ossos; comprimento/mira/mecanismo intactos.

## Medidas (Godot real, blow_grossa, raio-X ON, corpo dele OFF)

| fase | profundidade | lateral | dobra |
|---|---|---|---|
| t=0,000 | 31,7 mm | 0,6 mm | 4,2° |
| t=0,250 | 49,6 mm | 0,2 mm | 7,5° |
| t=0,410 (maximo) | 58,0 mm | 0,0 mm | 10,9° |
| t=0,750 (rasa) | 33,1 mm | 0,5 mm | 3,6° |

Perfil de raio da peca (mm, ao longo do eixo a partir dos labios):
antes -100:64,0 -60:59,2 -20:53,3 0:57,2 20:52,8 40:42,1;
depois -100:62,1 -60:55,7 -20:48,7 0:49,4 20:47,1 40:40,2 —
glande 57,2->49,4 mm, haste quase igual, queda gradual sem escada.

Folha lida antes de entregar:
`scratch/loop-698a181-2026-12-16/folha_ref_antes_depois.jpg`
(antes/depois mesma camera, perfil + palco, raio-X).

## Testes

PASS: `blow_grossa_xray_test` (FAILURES 0), `internal_anatomy_test`,
`v4_contact_limit_test`, `teste_controles_02`,
`male_body_toggle_test`. 0 `SCRIPT ERROR` nos renders/testes.
Sem prova no S25; 0.1 segue aberto.

## Residual honesto

Melhorou, nao fechou: tubo ainda le massa magenta compacta sob a
mandibula no perfil (topologia do tubo autorado), anel labial segue
arco vermelho no topo no palco e mecha cobre parte da mandibula.
