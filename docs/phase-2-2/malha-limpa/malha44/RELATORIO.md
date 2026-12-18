# malha44 — blush macio, olho largo, clavicula sutil (2026-12-18 noite)

Base: `b6106150` (malha43). Cadeia local custo zero, prints p/
pacote, 0.1 aberto. Pesquisa: cabelo anime = clumps solidos /
hair cards em camadas (cap opaco + breakup + pontas), alpha
scissor/hash no Godot, nunca blend
(bitsoulhosting.com hair cards Godot 4; humgen3d.com haircards).

## Leitura do quadro inteiro (base)
Clavicula/cova lia olho fechado no peito, blush em mancha
saturada, olho triangular alto, franja domo liso, mecha massa,
espinho rosa na comissura, tronco diagonal leve.

## Variantes (Godot real, mesma camera, funda+rasa)
- A FRINGE_H 0.128 + FLAT/CLUMP/TIP: buraco de escalpo no topo
  da franja. Rejeitada (cuidado com o feio) — baixar a folha
  segue bloqueado pela forma, cap ja rejeitado na malha43.
- B BLUSH_A 0.52/POW 2.2 + LOCK_TAPER 0.78/HALFW 0.038:
  blush macio largo sem mancha dura. Ganho claro.
- C EYE_X 1.32/Y 1.12/IRIS 1.05: olho mais largo, menos
  triangular, semicerrado visivel. Ganho claro.
- E final B+C + runtime: clavicula 3.0->1.6mm e cova
  8.5->4.5mm em tom de pele (saboneteira sutil da ref, nao
  olho fechado), areola menor, comissura do anel redonda
  (tubo -0.085->-0.060) sem espinho tao fino.

## Refatoracao/documentacao
Defaults do bake_rosto_glb.py = malha44; GLB reproduz por md5
(fd6b811e...) sem envs.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6
graus inalteradas. Diff final x base >10: 22.056 px funda /
19.198 px rasa. 0 SCRIPT ERROR.
PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
male_body_toggle, pose_registry_contract. Sem S25; 0.1 aberto.

## Residual honesto
Franja ainda domo liso alto (proxima rota: clumps assados em
camadas na forma da folha, nao baixar/cap), mecha massa unica
afunilando, olho desenho planar na malha, tronco diagonal
leve, espinho rosa menor ainda no contato (runtime), bico
rosa oval deslocado. Diferenca ref x jogo reconhecivel.
