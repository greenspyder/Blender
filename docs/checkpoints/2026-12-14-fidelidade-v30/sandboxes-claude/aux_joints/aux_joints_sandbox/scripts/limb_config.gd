extends RefCounted
## Parâmetros do membro procedural. Espelhados em tools/reference_model.py — mudar nos dois.

const Y0 := -1.0
const Y1 := 1.4
const RADIUS := 0.25
const RINGS := 77
const SEGS := 32
## Meia-largura da banda de pesos U<->D no cotovelo (~1 diâmetro para cada lado).
const ELBOW_BAND := 0.45
## Zona onde a torção do punho (E) é distribuída ao longo do antebraço (y de repouso).
const TWIST_ZONE := Vector2(0.5, 1.2)
## Regiões medidas (y de repouso das fatias).
const ELBOW_REGION := Vector2(-0.55, 0.55)
const TWIST_REGION := Vector2(0.5, 1.2)

const TABLE_PATH := "res://data/aux_rig_table.json"
