extends RefCounted
## Intenção complementar. Não aplica força e não escreve em ossos.
## A recusa é um limite de interação, independente da força do jogador.

func evaluate(snapshot:Dictionary)->Dictionary:
	var role:=str(snapshot.get("role",""))
	var supports:=int(snapshot.get("supports",1))
	var recovering:=bool(snapshot.get("recovering",false))
	var falling:=bool(snapshot.get("falling",false))
	var refuse:=role=="head" and (recovering or falling or supports==0)
	return {
		"refuse":refuse,
		"reason":"cabeca_sem_apoio" if refuse else "",
		"bias":Vector3(0.,-0.015,0.02) if refuse else Vector3.ZERO,
		"scales":{},
	}
