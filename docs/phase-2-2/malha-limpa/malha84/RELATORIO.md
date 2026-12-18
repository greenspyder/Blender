# malha84 — titjob câmera mais frontal, haste entre os seios legível

Base `80d6a8c3` (malha83), ponta conferida por `ls-remote`. Prints guardados pro pacote final (ordem de Lucas); folha interna em `~/workspace/scratch/malha84-2026-12-18/folha_ref_base_final.jpg` (base × final, titjob/blow/amazon/ride, retrato 720×1280).

## Pesquisa
Staging de dois personagens = zonas de tela/silhuetas distintas, limite de oclusão e negative space entre os corpos; forma secundária não cobre zona primária (rosto/seios) — magicboat.net/mobile/en/blog/ai-short-drama-character-blocking, bouncingballacademy.net/resources/staging.html, seemerce.com/en/learn/graphic-design/illustration/character-design/silhouette/. Leitura da folha malha83: reclina/lean/mãos dele já saturaram (variantes A/B quase iguais); quem fechava o centro alto era a coxa diagonal dele na projeção da câmera — rota nova é a câmera mais frontal, não afinar/afastar ele. Encenação/forma assada, sem remendo novo; contato segue runtime, sem aperto inicial na titjob.

## Variantes renderizadas/lidas no Godot real
- A reclina/lean dele 0,96/-0,64→1,04/-0,70×3: leitura quase igual — insuficiente sozinha.
- B A + mãos dele ±0,43/0,90/0,44→±0,47/0,86/0,48 (offset do aperto compensado +40/+40 mm em `controles_02.gd`, contato cheio no mesmo lugar): quase igual — antebraço não era quem fechava o centro.
- C B + câmera titjob (-1,62/1,66/1,58 mira 1,08)→(-1,38/1,60/1,85 mira 1,06): rosto frontal com os dois olhos, seios frontais e a haste da peça legível entre eles, coxa dele desce na diagonal — ganho claro.
- **D final** = C + bake franja fecha crescente de escalpo (`FRINGE_H` 0,060→0,062, `LAYER_HM` 3,00→3,15), olho `EYE_Y` 1,19→1,22, blush `EDGE` 0,056/`CURVE` 0,115; tronco/ombro dele 0,62→0,66 (menos emaciado, a câmera compensa a janela); amazon curl dela 2,95/3,10/2,80. Nenhuma variante feia/engraçada entrou.

## Refatoração/documentação
Defaults do `bake_rosto_glb.py` = malha84; GLB sem envs reproduz o final por md5 `3c22b536...`.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,4–92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 336.696 px (câmera move o quadro), blow funda 5.974 / rasa 6.369, amazon 8.523, ride 737, base 201, opening 0. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`, `male_body_toggle`, `pose_registry_contract`. 0 `SCRIPT ERROR`.

## Residual honesto
Titjob haste entre os seios lê e o rosto está frontal, mas tronco/coxa dele ainda fecham o centro à direita e a mesa domina o canto; amazon indicador ainda apontando (curl saturou) e massa dele embaixo; ride ele sem rosto/braço legível, peça não lê no contato e resta oval tênue de blush; franja domo alto com crescente pálido pequeno no topo, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar, próximo agente na mesa/centro direito da titjob por rota nova ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
