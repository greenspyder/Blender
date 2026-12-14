## Seletor de nível com histerese (gatilho de Schmitt multinível).
## Sobe do nível i para i+1 quando s > up[i]; desce de i+1 para i quando s < down[i].
## Com up == down vira um limiar simples (sem histerese) — usado como comparação.
extends RefCounted

var up: Array = []
var down: Array = []
var tier: int = 0
var switches: int = 0


func _init(p_up: Array, p_down: Array) -> void:
	up = p_up
	down = p_down


func update(s: float) -> int:
	var old: int = tier
	while tier < up.size() and s > float(up[tier]):
		tier += 1
	while tier > 0 and s < float(down[tier - 1]):
		tier -= 1
	if tier != old:
		switches += 1
	return tier
