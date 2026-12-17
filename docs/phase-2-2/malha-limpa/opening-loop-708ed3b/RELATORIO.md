# Opening loop 708ed3b — anus visivel (Lucas, 2026-12-17)

Base: 708ed3b. Lucas julgou o anus sumido na folha. Medido: anel
13,6x7,8 mm local x escala 0,76 do palco = ~10x6 mm, linha 0,8 mm —
some no palco e na base.

## Correcao (pose_stage_core.gd, _update_patch_lineart)
- Anus desce de +47 para +44 mm locais acima do centro da entrada.
- Anel unico de lineart 19,0x13,6 mm local (~14,4x10,3 mm no palco),
  linha 1,6 mm local; centro em tom de pele, fenda minima escura e
  crescente rosado inferior — sem alvo concentrico nem badge.
- Vagina/morph/malha intocados (GLB byte a byte igual a base).

## Variantes renderizadas/lidas (Godot real, folha antes/depois)
- A anel maior com interior escuro: visivel, mas le alvo.
- B anel rosado grosso + crescentes: donut/badge na base. Rejeitada.
- C arcos laterais quebrados: le chifres. Rejeitada.
- D anel unico + centro pele + fenda: anel claro na base, no zoom
  da opening aberta e no palco. Ficou D.
- E recolore asas rosa do patch p/ pele: cacos brancos/cinza. Rejeitada, GLB restaurado.
- F recolhe patch lateral p/ frente (dz 35 mm fade): quase identica. Rejeitada, GLB restaurado.
- Sonda HIDE_SURF body_011:3 prova que as asas rosa sao a superficie
  patch exposta lateral ao abrir.

## Medidas/testes
- Anus no palco ~14,4x10,3 mm (antes ~10x6), centro 33 mm acima do
  centro da entrada.
- PASS: internal_anatomy, teste_controles_02, blow_grossa_xray
  (FAILURES 0), male_body_toggle, v4_contact_limit,
  pose_registry_contract. Render final identico a variante D por md5,
  0 SCRIPT ERROR. Sem prova no S25; 0.1 aberto.

## Residual honesto
- Asas rosa do patch/morph continuam no zoom; recolore/recolhe nao
  fecharam. Perfil segue com prateleira (morph/malha). Entrada ainda
  procedural no zoom maximo.
