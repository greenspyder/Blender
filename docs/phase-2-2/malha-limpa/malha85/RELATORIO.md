# malha85 — titjob mesa mais estreita, câmera frontal/alta

Base `82ee0b81` (malha84), ponta conferida por `ls-remote`. Prints guardados pro pacote final (ordem de Lucas); folha interna em `~/workspace/scratch/malha85-2026-12-18/folha_ref_base_final.jpg` (base × final, titjob/blow/amazon/ride, retrato 720×1280).

## Pesquisa
Composição/staging: um ponto focal primário, hierarquia visual e negative space; elemento de primeiro plano grande demais compete com o sujeito e vira o foco — akilima.tech/skills/iart-ai/motion-design-skills/shot-composition, hartswf0.github.io/elsewhere/studio.html. Leitura da folha malha84: a mesa/cadeira à direita era massa escura competindo com o par; rota nova é encolher/recolher o prop e subir/frontalizar a câmera, não afinar ele. Encenação/forma assada, sem remendo novo; contato segue runtime, sem aperto inicial na titjob.

## Variantes renderizadas/lidas no Godot real
- A mesa/cadeira estreita: assento 0,48×0,42→0,42×0,36 recuado, apoio de pés 0,78×0,20→0,54×0,16 recuado, plataforma dos joelhos 0,66×0,70→0,60×0,62 — prateleira escura do canto direito encolhe, apoios seguem sob pelve/pés/joelhos. Ganho modesto.
- B A + câmera titjob (-1,38/1,60/1,85 mira 1,06)→(-1,22/1,64/1,98 mira 1,09): rosto dela mais frontal com os dois olhos, seios/haste legíveis, mesa menos dominante — ganho claro.
- C B + bake franja fecha crescente de escalpo (`FRINGE_H` 0,062→0,064, `LAYER_HM` 3,15→3,30), olho `EYE_Y` 1,22→1,25, blush `EDGE` 0,058/`CURVE` 0,110 — ganho modesto e limpo.
- **D final** = C + tronco/ombro dele 0,66→0,70 (menos emaciado, mesa/câmera compensam a janela); amazon curl dela 3,10/3,25/2,95. Nenhuma variante feia/engraçada entrou.

## Refatoração/documentação
Defaults do `bake_rosto_glb.py` = malha85; GLB sem envs reproduz o final por md5 `9a6f11b4...`.

## Medidas/testes
Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°; ride 92,4–92,5 mm / lateral 9,4 mm inalteradas. Diff final×base >10: titjob 357.776 px (câmera/prop movem o quadro), blow funda 6.233 / rasa 6.651, amazon 8.383, ride 971, base 211, opening 0. PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`, `male_body_toggle`, `pose_registry_contract`. 0 `SCRIPT ERROR`.

## Residual honesto
Titjob rosto frontal e haste entre os seios legíveis, mesa menor, mas tronco/coxa dele ainda fecham o centro à direita; amazon indicador ainda apontando (curl saturou) e massa dele embaixo; ride ele sem rosto/braço legível, peça não lê no contato e resta oval tênue de blush; franja domo alto com crescente pálido pequeno no topo, olho desenho planar na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo ainda reconhecível — cadeia da noite segue sem parar, próximo agente no centro direito da titjob por rota nova ou olho/franja na fonte. Sem prova no S25, 0.1 aberto.
