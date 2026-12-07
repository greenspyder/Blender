extends SceneTree
## S25 feedback item 2: tremor nas poses.
## Com a personagem parada, sem toque do jogador e sem acao ligada, a
## posicao da pelve, do peito e da cabeca tem de ficar quieta: mede-se
## pico-a-pico (mm) ao longo de 6 s apos o assentamento, a fps fixo,
## SEM a deriva lenta (reta ajustada e removida — a oral inclinando
## para a peca e o prone afundando no chao sao deriva, nao tremor; a
## deriva aparece como `deriva_pelve` no log).
## Cada pose e medida numa cena nova, a partir de "free" (em pe): o
## `select_position` grava a pose em `user://gameplay_ui.cfg` e o `_ready`
## da cena seguinte a rele (a pose salva vira a pose de entrada) — sem
## apagar o arquivo, cada cena comecaria na pose anterior e a medida
## seria da transicao, nao do regime permanente. O assentamento espera
## a calma (pelve y estavel a <2 mm em 60 quadros, ate 30 s): a subida
## para o chair_lean leva mais de 12 s e um assentamento fixo a mediria
## no meio da subida. O transiente da troca de pose e caotico (a mesma
## troca da 0,5 mm numa corrida e 150 mm noutra — a troca em si e outro
## defeito, nao o tremor em regime permanente) e a troca em si fica
## escondida pelo fade (item 5) — aqui mede-se o regime permanente.
## Reproducao da baseline (cc9f95c): a pelve oscila dezenas de mm em
## regime permanente (o portao G5 mede a mesma oscilacao).
## A rotacao da pelve (tilt) e dado diagnostico, nao barra: o piso de
## ruido do Active Body no rear e ~2-3 deg pico-a-pico com o adulto
## DESLIGADO desde o inicio (sonda s25-probe-rot2) — o adulto, com as
## correcoes, nao soma nada a ele. A altura da cabeca no prone (item 3)
## vive no s25_prone_head_test.
## Uma cena por pose. Nao valida Android.

const Game=preload("res://gameplay/main.tscn")
const POSES=["oral","rear","chair","chair_lean","low_front","prone","stand_lean","chest_close"]
var failures:=PackedStringArray()

func _initialize()->void:call_deferred("run")
func check(ok:bool,title:String)->void:
	if not ok:failures.append(title)
func occupy(ticks:int)->void:
	for i in ticks:await physics_frame

func p2p(values:Array)->float:
	if values.is_empty():return 0.
	return float(values.max())-float(values.min())

## Pico-a-pico SEM a deriva lenta: ajusta uma reta aos 6 s e mede o
## pico-a-pico dos residuos. O defeito e o tremor (sacudir); a deriva
## lenta (a oral inclinando para a peca, o prone afundando no chao,
## ~2-3 mm/s) e outro fenomeno — ela aparece como `deriva` no log e
## nao conta como tremor.
func detrended_p2p(values:Array)->float:
	var n:=values.size()
	if n<2:return 0.
	var mi:=float(n-1)*0.5
	var mv:=0.0
	for v in values:mv+=float(v)
	mv/=float(n)
	var cov:=0.0
	var var_i:=0.0
	for i in n:
		var di:=float(i)-mi
		cov+=di*(float(values[i])-mv)
		var_i+=di*di
	if var_i<=0.:return p2p(values)
	var b:=cov/var_i
	var a:=mv-b*mi
	var lo:=1e9
	var hi:=-1e9
	for i in n:
		var r:=float(values[i])-(a+b*float(i))
		lo=minf(lo,r)
		hi=maxf(hi,r)
	return hi-lo

func drift_mm_s(values:Array)->float:
	var n:=values.size()
	if n<2:return 0.
	var mi:=float(n-1)*0.5
	var mv:=0.0
	for v in values:mv+=float(v)
	mv/=float(n)
	var cov:=0.0
	var var_i:=0.0
	for i in n:
		var di:=float(i)-mi
		cov+=di*(float(values[i])-mv)
		var_i+=di*di
	if var_i<=0.:return 0.
	return cov/var_i*60.0*1000.0

func run()->void:
	for pos in POSES:
		# Sem o arquivo de preferencias a cena nasce em "free".
		DirAccess.remove_absolute("user://gameplay_ui.cfg")
		var g=Game.instantiate()
		var test_path:="user://s25-tremor-%d-%s"%[OS.get_process_id(),pos]
		g.pose_library=preload("res://rig/active/pose_library.gd").new(test_path+"-poses.cfg")
		g.customizations.path=test_path+"-muscles.cfg"
		g.preferences.clear()
		root.add_child(g)
		current_scene=g
		await occupy(200)
		if str(g.profile.character_id)!="buburosto":
			check(g.select_character("buburosto"),"entra na BUBUROSTO")
			await occupy(30)
			g=current_scene
			await occupy(200)
		check(g!=null and str(g.profile.character_id)=="buburosto","a suite roda na BUBUROSTO, nunca silenciosamente na Rose")
		if g==null or str(g.profile.character_id)!="buburosto":
			print("Tremor S25 · falhas ",failures.size()," ",failures)
			quit(1)
			return
		g.select_position(pos)
		# O teste mede o tremor do corpo PARADO: o vaivem ocioso da
		# peca (auto-stroke/oral_feed) e um comportamento desenhado
		# (o ritmo da oral, com a cabeca seguindo a peca) e nao tremor
		# — ele e coberto pelas suites da oral. Sem ele, a cabeca da
		# oral balancaria +-14 mm a 0,5 Hz e contaminaria a medida.
		g.adult.manual_override=true
		# Espera a calma: pelve estavel numa janela de 120 quadros —
		# y a <4 mm (a subida do chair_lean leva >12 s; o prone
		# afunda devagar, ~1 mm/s, e passa) E x/z a <10 mm (o balanco
		# horizontal do chair_lean depois que o y estabiliza). Teto 30 s.
		var calm:=false
		var win:Array=[]
		for i in 1800:
			await physics_frame
			win.append(g.core.bodies.pelvis.global_position)
			if win.size()>120:win.remove_at(0)
			if win.size()==120:
				var lo:=Vector3(1e9,1e9,1e9)
				var hi:=Vector3(-1e9,-1e9,-1e9)
				for v in win:
					lo=Vector3(minf(lo.x,v.x),minf(lo.y,v.y),minf(lo.z,v.z))
					hi=Vector3(maxf(hi.x,v.x),maxf(hi.y,v.y),maxf(hi.z,v.z))
				if hi.y-lo.y<0.004 and Vector2(hi.x-lo.x,hi.z-lo.z).length()<0.010:
					calm=true
					break
		print("tremor ",pos," assentou ",calm)
		var px:Array=[]; var py:Array=[]; var pz:Array=[]
		var cx:Array=[]; var cy:Array=[]; var cz:Array=[]
		var hx:Array=[]; var hy:Array=[]; var hz:Array=[]
		var prot:Array=[]
		for q in 360:
			await physics_frame
			var pel:Vector3=g.core.bodies.pelvis.global_position
			var chest:Vector3=g.core.bodies.chest.global_position
			var head:Vector3=g.core.bodies.head.global_position
			px.append(pel.x); py.append(pel.y); pz.append(pel.z)
			cx.append(chest.x); cy.append(chest.y); cz.append(chest.z)
			hx.append(head.x); hy.append(head.y); hz.append(head.z)
			prot.append(rad_to_deg(g.core.bodies.pelvis.global_basis.y.angle_to(Vector3.UP)))
		var pel_mm:=maxf(maxf(detrended_p2p(px),detrended_p2p(py)),detrended_p2p(pz))*1000.0
		var chest_mm:=maxf(maxf(detrended_p2p(cx),detrended_p2p(cy)),detrended_p2p(cz))*1000.0
		var head_mm:=maxf(maxf(detrended_p2p(hx),detrended_p2p(hy)),detrended_p2p(hz))*1000.0
		var rot_deg:=p2p(prot)
		var pel_drift:=maxf(maxf(absf(drift_mm_s(px)),absf(drift_mm_s(py))),absf(drift_mm_s(pz)))
		var head_y:float=g.core.bodies.head.global_position.y
		var chest_y:float=g.core.bodies.chest.global_position.y
		var pel_y:float=g.core.bodies.pelvis.global_position.y
		print("tremor ",pos," pelve_p2p ",snapped(pel_mm,0.1)," mm peito_p2p ",snapped(chest_mm,0.1)," mm cabeca_p2p ",snapped(head_mm,0.1)," mm rot_p2p ",snapped(rot_deg,0.01)," deg (diag) deriva_pelve ",snapped(pel_drift,0.1)," mm/s cabeca_y ",snapped(head_y,0.001)," peito_y ",snapped(chest_y,0.001)," pelve_y ",snapped(pel_y,0.001))
		check(calm,pos+" assenta antes de medir")
		check(pel_mm<=15.0,pos+" pelve quieta (pico-a-pico %.1f mm)"%pel_mm)
		check(chest_mm<=20.0,pos+" peito quieto (pico-a-pico %.1f mm)"%chest_mm)
		check(head_mm<=20.0,pos+" cabeca quieta (pico-a-pico %.1f mm)"%head_mm)
		g.queue_free()
		await occupy(30)
		for suffix in ["-poses.cfg","-muscles.cfg"]:
			DirAccess.remove_absolute(test_path+suffix)
	DirAccess.remove_absolute("user://gameplay_ui.cfg")
	print("Tremor S25 · falhas ",failures.size()," ",failures)
	for item in failures:print(" - ",item)
	quit(0 if failures.is_empty() else 1)
