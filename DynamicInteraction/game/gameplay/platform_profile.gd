extends RefCounted
## Recomenda qualidade sem bifurcar a simulação.

static func recommend(os_name:String)->Dictionary:
	if os_name=="Android":
		return {"graphics":0,"physics":0,"haptics":true}
	return {"graphics":1,"physics":1,"haptics":false}
