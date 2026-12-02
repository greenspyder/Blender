extends SceneTree
## 1.4.9.3: as seis apresentações ficam apoiadas.
## A segunda visita, vinda de cada outra pose, repete a primeira.
## Uma cena só. Não valida Android.

const Game=preload("res://gameplay/main.tscn")
const POSES=["chair","surface","prone","chest_close","low_front","stand_lean"]
var failures:=PackedStringArray()
var direct:Dictionary={}

func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)
func signature(g)->Dictionary:
	var pel:Vector3=g.core.bodies.pelvis.global_position
	var chest:Vector3=g.core.bodies.chest.global_position
	var trunk:float=(chest-pel).normalized().dot(Vector3.UP)
	var seat_thigh:=false
	var floor_pelvis:=false
	var feet:=0
	var hands:=0
	for role in g.core.active_support:
		var body=g.core.bodies[role]
		var name:=str(role)
		if name.begins_with("thigh") and body.support_body==g.seat:seat_thigh=true
		if name=="pelvis" and body.support_body!=g.seat:floor_pelvis=true
		if name.begins_with("foot"):feet+=1
		if name.begins_with("palm") or name.begins_with("fore"):hands+=1
	return {"y":pel.y,"trunk":trunk,"seat":seat_thigh,"floor":floor_pelvis,"feet":feet,"hands":hands,"base":g.composer.base}
func floating(sig:Dictionary)->bool:
	if sig.y>0.5 and sig.feet==0 and not sig.seat and int(sig.hands)==0:return true
	if sig.y>1.05:return true
	return false
func pose_ok(id:String,sig:Dictionary)->bool:
	if floating(sig):return false
	var base:=int(sig.base)
	match id:
		"chair":return sig.seat and sig.y>0.55 and sig.y<0.82 and base==1
		"surface":return sig.y>0.08 and sig.y<0.28 and base==7 and sig.trunk<-0.02 and sig.trunk>-0.5
		"prone":return sig.y>0.04 and sig.y<0.22 and not sig.seat and base==8 and sig.trunk>-0.06 and sig.trunk<0.45
		"low_front":return sig.feet==2 and sig.y>0.45 and sig.y<0.82 and base==2
		"stand_lean":return sig.feet>=1 and sig.y>0.80 and base==0
		"chest_close":return sig.feet>=1 and sig.y>0.80 and base==3
	return false
func settle(g,id:String,most:int)->Dictionary:
	var last:=-999.0
	var calm:=0
	var sig:Dictionary={}
	for _i in most:
		await physics_frame
		sig=signature(g)
		var y:float=sig.y
		if absf(y-last)<0.002 and pose_ok(id,sig):
			calm+=1
			if calm>=36:return sig
		else:calm=0
		last=y
	return sig
func run()->void:
	var g=Game.instantiate()
	var path:="user://fidelity-%d"%OS.get_process_id()
	g.pose_library=preload("res://rig/active/pose_library.gd").new(path+"-poses.cfg")
	g.customizations.path=path+"-muscles.cfg"
	root.add_child(g)
	for _i in 200:await physics_frame
	check(g.ready_to_pose,"jogo inicia")
	for id in POSES:
		g.select_position(id)
		var sig:Dictionary=await settle(g,id,840)
		direct[id]=sig
		print("direta ",id," y ",snapped(sig.y,0.001)," tronco ",snapped(sig.trunk,0.01)," pes ",sig.feet," maos ",sig.hands," assento ",sig.seat," chao ",sig.floor," base ",sig.base)
		check(pose_ok(id,sig),id+" apoia na visita direta")
	check(absf(direct.prone.trunk-direct.surface.trunk)>0.2,"de bruços e deitada não são a mesma pose")
	check(direct.low_front.y<direct.chest_close.y-0.08,"a frontal baixa fica abaixo da inclinada")
	for src in POSES:
		for dst in POSES:
			if src==dst:continue
			g.select_position(src)
			await settle(g,src,840)
			g.select_position(dst)
			var sig:Dictionary=await settle(g,dst,900)
			var was:Dictionary=direct[dst]
			var dy:float=absf(float(sig.y)-float(was.y))
			var dtrunk:float=absf(float(sig.trunk)-float(was.trunk))
			print("volta ",src,"→",dst," dy ",snapped(dy,0.001)," dtronco ",snapped(dtrunk,0.01)," y ",snapped(sig.y,0.001)," assento ",sig.seat," base ",sig.base)
			check(pose_ok(dst,sig),dst+" apoia depois de "+src)
			check(dy<0.12,dst+" depois de "+src+" repete a altura (%.3f)"%dy)
			check(dtrunk<0.28,dst+" depois de "+src+" repete o tronco (%.2f)"%dtrunk)
	print("Postura · ",failures.size())
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
