extends RefCounted
## O índice E/D nasce com o contato e não segue a posição dele.
var armed:=[false,false]
var owner:=[-1,-1]

func toggle(side:int)->bool:
	armed[side]=not armed[side]
	return armed[side]

func retain(side:int,commit:bool)->bool:
	return side>=0 and side<2 and armed[side] and commit

func preferred()->int:
	var found:=-1
	for side in 2:
		if armed[side] and owner[side]<0:
			if found>=0:return -1
			found=side
	return found

func claim(contact_id:int,preferred_side:int)->int:
	var current:=identity_of(contact_id)
	if current>=0:return current
	var slot:=preferred_side
	if slot<0 or slot>1 or owner[slot]>=0:
		slot=-1
		for side in 2:
			if owner[side]<0:
				slot=side
				break
	if slot<0:return -1
	owner[slot]=contact_id
	return slot

func identity_of(contact_id:int)->int:
	for side in 2:
		if owner[side]==contact_id:return side
	return -1

func release_contact(contact_id:int)->void:
	for side in 2:
		if owner[side]==contact_id:owner[side]=-1

func transfer(old_id:int,new_id:int)->void:
	for side in 2:
		if owner[side]==old_id:owner[side]=new_id

func disarm()->void:
	armed[0]=false
	armed[1]=false
	owner[0]=-1
	owner[1]=-1
