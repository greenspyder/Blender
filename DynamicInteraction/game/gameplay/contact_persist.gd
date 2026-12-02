extends RefCounted
## Cadeado aberto repete o gesto. Cadeado fechado segura o contato solto.
var armed:=false

func toggle()->bool:
	armed=not armed
	return armed

func retain(commit:bool)->bool:
	return armed and commit

func disarm()->void:
	armed=false
