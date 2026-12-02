extends Node3D
## Cena neutra: só a malha importada, sem ragdoll. O slider principal é Mouth_A01.
var face:MeshInstance3D
var label:Label

func _ready()->void:
	var model:Node=load("res://assets/buburosto.glb").instantiate()
	add_child(model)
	for hidden in ["Blusa","Calca","Forro","Sutia","hair11_002"]:
		var piece:=model.find_child(hidden,true,false)
		if piece!=null:piece.visible=false
	face=model.find_child("Rosto",true,false)
	var camera:=Camera3D.new()
	camera.current=true
	camera.fov=32.
	camera.position=Vector3(0,1.48,0.46)
	add_child(camera)
	camera.look_at(Vector3(0,1.45,0.02),Vector3.UP)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-40,25,0)
	add_child(sun)
	var world:=WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(.78,.78,.8)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color(.72,.72,.74)
	env.ambient_light_energy=.85
	world.environment=env
	add_child(world)
	var hud:=CanvasLayer.new()
	add_child(hud)
	label=Label.new()
	label.position=Vector2(16,12)
	label.text="Mouth_A01 0%    Mouth_Open01 0%"
	hud.add_child(label)
	_slider(hud,"Mouth_A01",40)
	_slider(hud,"Mouth_Open01",84)

func _slider(hud:CanvasLayer,shape:String,y:float)->void:
	var caption:=Label.new()
	caption.position=Vector2(16,y-16)
	caption.text=shape
	hud.add_child(caption)
	var slider:=HSlider.new()
	slider.position=Vector2(150,y-8)
	slider.size=Vector2(280,24)
	slider.max_value=1.
	slider.step=.01
	slider.value_changed.connect(func(value:float)->void:
		var index:int=face.find_blend_shape_by_name(shape)
		if index>=0:face.set_blend_shape_value(index,value)
		_refresh())
	hud.add_child(slider)

func _refresh()->void:
	if face==null or label==null:return
	var ah:int=face.find_blend_shape_by_name("Mouth_A01")
	var open:int=face.find_blend_shape_by_name("Mouth_Open01")
	label.text="Mouth_A01 %d%%    Mouth_Open01 %d%%"%[roundi(face.get_blend_shape_value(ah)*100.),roundi(face.get_blend_shape_value(open)*100.)]