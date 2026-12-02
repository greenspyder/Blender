extends RefCounted
## E e D prendem lados diferentes. Um não solta o outro.
var armed:=[false,false]

func toggle(side:int)->bool:
	armed[side]=not armed[side]
	return armed[side]

func retain(side:int,commit:bool)->bool:
	return side>=0 and side<2 and armed[side] and commit

func disarm()->void:
	armed[0]=false
	armed[1]=false
