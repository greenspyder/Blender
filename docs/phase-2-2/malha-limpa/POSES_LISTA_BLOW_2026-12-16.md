# Poses da lista + blow_grossa — 2026-12-16 (sobre 55dc6a3)

Prints nossos (Godot real, sem roupa/UI) lidos antes/depois; medidas
exportando a pele posada (osso e sola da malha, canal por fase).

## Ajustes
- **Amazon clipping meio do ciclo**: `BODY_SEP` cresce até +85% no meio
  do ciclo (cruzamento medido antes: 23,8 mm em t=0, 66,8 mm no meio),
  peça continua na mira (frac 0). Canal t=0: depth 68 mm, lateral 13 mm.
- **Ass/boner/cum**: corpo dele recua axialmente (-eixo da haste)
  30/25/20 mm, peça na mira; canal sem regressão (ass 89→22 mm no
  vaivém, boner 10→95 mm na ereção, cum 69 mm/lateral 10 mm).
- **Pés amazon/ass plantados pela sola**: alvo do osso do pé por pose
  (sola ~55–65 mm abaixo do osso). Sola dele amazon: −42…+22 →
  −4…+13 mm; ass: −54…−15 → −16…+1 mm. Boner/cum fora do plantar
  (girar a canela balançava a perna; sola já perto de 0).
- **Opening/base**: câmera mais perto (patch e corpo legíveis).
- **Blow_grossa**: câmera do outro lado (perfil/boca expostos, massa
  dele fora do rosto), língua mais à frente/pressionando (45 mm +
  press maior), lábio rosado saturado só na blow para o anel ler.
  Garganta depth ~84 mm, lateral ~0; rosto zerado não regrediu
  (cavidade intacta).

## Residuais honestos
- Homem ainda torcido/fundido em amazon/ass/boner no ON (OFF resolve
  a leitura); clipping exato do meio da amazon não remedido tri×tri
  nesta rodada (custo do medidor na malha densa).
- Selo ainda não lê como anel fechado em zoom; língua pequena.
- Opening: mãos não abrem as bandas de forma legível; patch pequeno.
- Base: pernas finas/quadril em sino seguem (forma da malha).
- Cum: corpo dela flutuando diagonal, fluido fora do ato 5.
- Sem prova no S25; 0.1 aberto.

Testes: blow_grossa_xray 14/14, internal_anatomy PASS,
teste_controles_02 20/20, male_body_toggle 9/9, 0 SCRIPT ERROR.
