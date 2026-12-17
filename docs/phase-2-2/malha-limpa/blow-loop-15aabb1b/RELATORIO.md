# Blow loop 15aabb1b — aba marrom, franja, amarelo, clavicula

Base `15aabb1b`, ref `docs/phase-2-2/reference_frames/blow_novas/folha_d9988248.jpg`.
Folha: `~/workspace/scratch/blow-loop-15aabb1b-2026-12-17/folha_ref_base_candF.jpg`
(ref | base funda | candF funda | base rasa | candF rasa, zoom rosto/peito).

## Diagnostico (sondas renderizadas no Godot real)
- Aba marrom pontuda na funda persiste sem anel/blush/saliva/outline:
  malha deslocada da cavidade (difusao 40 iter + pin sem teto).
- Tracos amarelos na clavicula persistem sem outline e sem mudar albedo
  da pele; somem escondendo `body_006` = choker `clothes.007` amarelo.
  Na ref o choker e preto.
- Outline de clavicula/saboneteira nao aparece em nenhuma variante de
  posicao (z 0,125->0,190, y +0,006->-0,052, largura 2,3->3,2 mm):
  fica atras da prateleira do topo do peito. Residual aberto.

## Variantes
- A teto labio 35 mm: aba menor, ainda pontuda (rejeitada).
- B teto geral 25 mm + difusao 12 iter: aba some, resta risco pequeno.
- C albedo pele blow menor + outline fora: amarelo igual (rejeitada
  como causa; escala mantida menor, peito sem estouro).
- D outline sobe/avanca: invisivel (rejeitada).
- E choker preto + outline baixa: amarelo some, choker preto da ref.
- F outline mais baixa/larga: segue invisivel (residual); ficou E+F.

## Mudancas
- `pose_stage.gd`: teto de deslocamento da cavidade 25 mm, difusao
  40->12 iteracoes.
- `pose_stage_core.gd`: franja plato reto mais largo (ax<105 mm,
  nivel 1,695), choker `clothes.007` preto na blow_grossa, albedo
  pele do corpo menor so nesta pose, outline clavicula reposicionada.

## Medidas/testes
- Funda 142,0 mm, rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6 graus
  (iguais a base). 0 SCRIPT ERROR nos renders.
- PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
  male_body_toggle, pose_registry_contract, erection_model.
- Sem prova no S25; 0.1 aberto. Residual: risco pequeno junto ao
  selo na funda, saboneteira outline invisivel, choker em fragmentos.
