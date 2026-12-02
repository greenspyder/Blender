extends Node
var profile
var positions
var adult
var sk:Skeleton3D
var core
var composer
var contact:=""
var grip_active:=false
var present_kind:=""
var ejaculation:=0.
var climax:=0.
var zone_mode:=""
var bodies:Dictionary={}
var ids:Dictionary={"pelvis":0}
var leg:=1.
var grips:Array=[]

func apply_grip(role:String,_local:Vector3,_goal:Vector3,_dt:float)->Dictionary:
	grips.append(role)
	return {}
