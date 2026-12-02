extends RefCounted
## Sustenta cabeça e tronco sem desligar quando o chão some.
## O tom sobe e desce devagar. Não trava a junta.
var tone:={"head":0.,"chest":0.,"lumbar":0.}

func effort(role:String,gap:Vector3,spin:Vector3,budget:float,dt:float)->Vector3:
	if not tone.has(role) or budget<=0.:return Vector3.ZERO
	var angle:=gap.length()
	var need:=clampf((angle-.16)/.65,0.,1.)
	var rate:=1.4 if need>float(tone[role]) else .7
	tone[role]=move_toward(float(tone[role]),need,rate*dt)
	var share:=float(tone[role])
	if share<.03:return Vector3.ZERO
	var axis:=gap/maxf(angle,.0001)
	var stiffness:=5.2 if role=="head" else 2.6
	var pull:=axis*minf(angle,.9)*stiffness*share-spin*.38*share
	return pull.limit_length(budget*(.48 if role=="head" else .3)*share)

func air_share(role:String)->float:
	return lerpf(.46,.74,float(tone.get(role,0.)))
