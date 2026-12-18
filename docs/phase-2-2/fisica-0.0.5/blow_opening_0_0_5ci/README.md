# Prints 0.0.5ci — antes/depois

Godot 4.7.2, palco `pose_stage.tscn`, 640x760, llvmpipe, commit base
`c561df42` (`base/`) e árvore desta rodada (`variant/`). Sonda:
`DynamicInteraction/game/tests/blow_opening_probe.gd`; medidas no
`RELATORIO_0_0_5CI.md` (pasta acima).

- `blow/`: `blow_full_*` (corpo), `blow_face_*` (boca), `blow_eye_*`
  (olho) em 7 tempos do ciclo (0,05–2,73 s).
- `opening/`: `open_back_*`, `open_zoom_*` (sulco) e `open_side_*`
  (perfil) em 6 fases do ciclo.
- `folha_blow_ref_antes_depois.jpg`: referência blow_novas × antes ×
  depois, zoom olho/boca/parada.
- `folha_opening_ref_antes_depois.jpg`: referência 81209057 × antes ×
  depois, sulco e perfil.
