extends SceneTree
## E e D continuam estáveis quando dois contatos existem ao mesmo tempo.

func _initialize()->void:
	var failures:PackedStringArray=[]
	var lock=load("res://gameplay/contact_persist.gd").new()
	var left:int=lock.claim(4,-1)
	var right:int=lock.claim(9,-1)
	expect(failures,left==0 and right==1,"contatos simultâneos recebem E e D")
	expect(failures,lock.claim(4,1)==0,"a identidade não segue a posição")
	lock.toggle(0)
	expect(failures,lock.retain(0,true) and not lock.retain(1,true),"só o lado armado segura")
	lock.release_contact(4)
	expect(failures,lock.identity_of(9)==1 and lock.identity_of(4)<0,"soltar E preserva D")
	lock.disarm()
	expect(failures,lock.identity_of(9)<0 and not lock.armed[0] and not lock.armed[1],"a interrupção solta os dois")
	print("Identidade dos contatos · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)

func expect(failures:PackedStringArray,ok:bool,label:String)->void:
	if not ok:failures.append(label)
