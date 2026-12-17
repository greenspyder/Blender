# Loop blow sobre 08d3ac71 (2026-12-17)

Refs: docs/phase-2-2/reference_frames/blow_novas/ (d9988248/5edcd3fc).
Folha: scratch/blow-loop-08d3ac71-2026-12-17/folha_ref_base_candF.jpg

## Causas medidas
- Bochecha enrugada: normais recalculadas do outv em repouso (via osso
  dominante) — espaço errado. Face/labio mantem normal autorada (n0 no
  snapshot). Bulge 9->6 mm, queda 80->110 mm smoothstep.
- Olhos laranja: textura iris 199,130,78 x albedo 0,86. Multiplicador
  0,42/0,30/0,26 = castanho escuro da ref.
- Saliva gota: fio 2,0->1,3 mm, gota 2,2/3,8->1,6/2,8 mm, alpha menor.
- Fluido no loop: deposito amarelo no peito aparecia sem ejaculacao;
  blow_grossa nao monta fluid_renderer (volta com satisfacao, 0.4).
- Franja serrilhada: borda nivelada y>=1,690 na janela frontal.
- Especular pele blow_grossa 0,12->0,02, roughness 0,92->0,98.

## Variantes rejeitadas
- A: disp dentro do selo = espinho marrom. B: COLOR_0 off nao era o
  amarelo. C: anel tubo superior 0,078 = aba. D: bulge 3 mm igual.
  Sonda HIDE_LIPS: aba marrom e geometria original da face exposta,
  nao labio nem difusao (hash identico) — residual.

## Medidas/testes
Profundidade funda 142,0 mm, compressao selo 8,2-8,3 mm, lateral 0.
PASS: blow_grossa_xray, erection_model, internal_anatomy,
male_body_toggle, pose_registry_contract (0 SCRIPT ERROR).
Sem prova no S25; 0.1 aberto. Residual: aba marrom funda, tracos
amarelos clavicula menores mas presentes, franja ainda irregular.
