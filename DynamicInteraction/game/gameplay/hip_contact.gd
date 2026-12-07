extends RefCounted
## Pressão no espaço da malha antes do skin. Um contato independente por lado.
var held:Dictionary={}
var weight:=[0.,0.]
var velocity:=[0.,0.]
var meshes:Array[MeshInstance3D]=[]
## Pressao por lado vinda do driver da mao (adult_interaction._hand_dent):
## a saida e max(peso da mola do jogador, driver) — com o driver ocioso
## (0,0) o comportamento e byte-identico ao anterior.
var driver_press:=[0.,0.]

func configure(model:Node)->void:
    for node:MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
        if node.find_blend_shape_by_name("contact_left")>=0:meshes.append(node)

func begin(id:int,pixel:Vector2,hit:Dictionary)->bool:
    if hit.is_empty() or hit.surface.node not in meshes:return false
    var s:Dictionary=hit.surface
    var point:=Vector3.ZERO
    for k in 3:point+=Vector3(s.vertices[s.indices[hit.face+k]])*float(hit.bary[k])
    var side:=int(point.x>0.)
    # Elipsoide medido na malha Body da Rosé (espaço da malha, antes do skin):
    # 33 e 35 vértices, vértice mais próximo a 9,5 mm. O mesmo volume cobre
    # Butt_L e Butt_R em Corpo/Quadril da BUBUROSTO. Não é um número novo.
    var distance:=(point-Vector3(.084*signf(point.x),.925,-.133))/Vector3(.103,.132,.085)
    if distance.length()>1.:return false
    for contact in held.values():
        if contact.side==side:return false
    held[id]={"side":side,"pixel":pixel,"travel":0.,"age":0.,"pressure":.72}
    return true

func motion(id:int,pixel:Vector2)->void:
    var c:Dictionary=held[id]
    c.travel=maxf(c.travel,pixel.distance_to(c.pixel))
    c.pressure=clampf(.72+c.travel/200.,.72,1.)

func release(id:int,commit:bool)->void:
    var c:Dictionary=held[id]
    if commit and (c.age<.14 or (c.age<.24 and c.travel>=12.)):
        velocity[c.side]=clampf(c.travel/maxf(c.age,.016)*.022,5.,15.)
    held.erase(id)

func step(dt:float)->void:
    if meshes.is_empty():return
    var targets:=[0.,0.]
    for c in held.values():
        targets[c.side]=c.pressure
        c.age+=dt
    for side in 2:
        velocity[side]+=(230.*(targets[side]-weight[side])-18.*velocity[side])*dt
        weight[side]=clampf(weight[side]+velocity[side]*dt,-.12,1.)
        var out:=maxf(weight[side],clampf(float(driver_press[side]),0.,1.))
        var channel:="contact_left" if side==0 else "contact_right"
        for node in meshes:
            var index:=node.find_blend_shape_by_name(channel)
            if index>=0:node.set_blend_shape_value(index,out)
