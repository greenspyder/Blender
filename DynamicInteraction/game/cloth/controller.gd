extends Node3D
const Profile=preload("res://cloth/material_profile.gd")
const Accessory=preload("res://cloth/accessory.gd")
const Worn=preload("res://cloth/worn_layer.gd")
var material:=Profile.new()
var accessory:=Accessory.new()
var worn:=Worn.new()
var game
var quality:=0 if OS.get_name()=="Android" else 1
var render_clock:=0.
var physics_us:=0
var envelope_us:=0
var worn_us:=0
var render_us:=0
var colliders:Array=[]
var active:=true
var accessory_enabled:=true
var feedback:=""
var body_shapes:Array=[]
var envelope:=preload("res://cloth/body_envelope.gd").new()
var frame_colliders:Array=[]
var ground:Node3D
var hold_plane:=Plane()
var hold_origin:=Vector3.ZERO
var selected_accessory:=false
var selected_worn:=false
var held_piece: String
var pull_offset := Vector3.ZERO
var dropped: Dictionary = {}
var loose_hold:MeshInstance3D
var garment_contact:Dictionary={}
var fresh_release:=false
var camera:Camera3D
var preset_index:=1
const Outfit=preload("res://cloth/outfit_profile.gd")
const Piece=preload("res://cloth/garment_profile.gd")
var outfit_id:=""
var outfits:Dictionary={}
var sources:Dictionary={}
var garment_nodes:Dictionary={}
# Só dados de autoria; os nós e estados físicos continuam pertencendo à cena.
var topology_by_piece:Dictionary={}
var authored_surfaces:Dictionary={}
var wardrobe_picker
var default_outfit:=""
var layers:Dictionary={}
var layer_enabled:Dictionary={}

func prepare_outfits(picker)->void:
    wardrobe_picker=picker
    var choices:Array=game.profile.outfits.duplicate()
    if choices.is_empty():
        var legacy:=Outfit.new()
        legacy.id="original";legacy.label="Original"
        for key in ["upper_clothes","lower_clothes"]:
            var piece:=Piece.new()
            piece.id=key
            piece.meshes=PackedStringArray(game.profile.mesh_roles.get(key,[]))
            # Hibana's wardrobe is the clothed body from the source file.
            # Other legacy outfits stay off until the player dresses them.
            piece.enabled_by_default=game.profile!=null and str(game.profile.character_id)=="hibana"
            if not piece.meshes.is_empty():legacy.pieces.append(piece)
        choices.append(legacy)
    var slots:Dictionary={}
    for outfit in choices:
        if not outfit is Outfit:continue
        for piece in outfit.pieces:
            if piece is Piece:
                layers[piece.id]=piece
                layer_enabled[piece.id]=piece.enabled_by_default
                for slot in piece.meshes:slots[slot]=true
    for layer in game.profile.layers:
        if not layer is Piece or not layer.valid():continue
        layers[layer.id]=layer
        layer_enabled[layer.id]=layer.enabled_by_default
        for slot in layer.meshes:slots[slot]=true
    for surface in picker.surfaces:
        var node:MeshInstance3D=surface.node
        var slot:=str(node.name)
        if not slots.has(slot) or sources.has(slot):continue
        sources[slot]=node.mesh
        garment_nodes[slot]=node
    for outfit in choices:
        if outfit is Outfit and outfit.compatible(game.profile.character_id,sources):
            outfits[outfit.id]=outfit
    if not outfits.is_empty():
        default_outfit=outfits.keys()[0]
        set_outfit(default_outfit)

func set_outfit(id:String,rebuild:=false)->bool:
    if not outfits.has(id):return false
    if id==outfit_id and not rebuild:return true
    var outfit:Resource=outfits[id]
    var pieces:Dictionary={}
    for piece in outfit.pieces + game.profile.layers:
        if layer_enabled.get(piece.id,false):
            for slot in piece.meshes:pieces[slot]=piece
    var fit_state:Dictionary={}
    var velocities:Dictionary={}
    if rebuild:
        for region in worn.regions:
            fit_state[region.label+str(region.center)]=[region.rest_offset,region.adjusted,region.bias]
        velocities=worn.capture_motion()
    release(false)
    if game.interaction_mode!=null:game.gesture_id=-2
    # Restaurar o bind de autoria antes de registrar as superfícies da nova peça.
    wardrobe_picker.surfaces=wardrobe_picker.surfaces.filter(func(s):return not garment_nodes.has(str(s.node.name)))
    for slot in garment_nodes:
        var node:MeshInstance3D=garment_nodes[slot]
        node.visible=pieces.has(slot)
        node.mesh=sources[slot]
        if not node.visible:continue
        var piece:Resource=pieces[slot]
        var original:ArrayMesh=piece.replacements.get(slot,sources[slot])
        var key:=[piece,slot,original]
        if not authored_surfaces.has(key):
            node.mesh=piece.variant(original)
            var first:int=wardrobe_picker.surfaces.size()
            for j in node.mesh.get_surface_count():wardrobe_picker.register(node,j)
            authored_surfaces[key]={"mesh":node.mesh,"surfaces":wardrobe_picker.surfaces.slice(first)}
        else:
            var authored:Dictionary=authored_surfaces[key]
            node.mesh=authored.mesh
            for surface:Dictionary in authored.surfaces:
                surface.erase("display_vertices")
                surface.erase("display_margin")
                wardrobe_picker.surfaces.append(surface)
    worn=Worn.new()
    worn.build(wardrobe_picker,game.profile,game.core.leg,pieces,quality,topology_by_piece)
    worn.solver.iterations=[2,3,4][quality]
    worn.set_material(material)
    worn.update_targets()
    for region in worn.regions:
        var key:=region.label+str(region.center)
        if fit_state.has(key):
            var previous:Array=fit_state[key]
            region.rest_offset=previous[0];region.offset=previous[0];region.adjusted=previous[1];region.bias=previous[2]
    worn.restore_motion(velocities)
    game.interaction_mode.sync_garments(pieces)
    outfit_id=id
    return true

func discard_loose(id:String)->void:
    if not dropped.has(id):return
    var item:MeshInstance3D=dropped[id]
    dropped.erase(id)
    if loose_hold==item:
        loose_hold=null
        fresh_release=false
        game.gesture_id=-2
    item.hide()
    remove_child(item)
    item.queue_free()

func select_catalog_outfit(id:String)->bool:
    if not outfits.has(id):return false
    release(false)
    var selected:Dictionary={}
    for piece in outfits[id].pieces+game.profile.layers:selected[piece.id]=true
    for key in dropped.keys():discard_loose(key)
    for key in layers:layer_enabled[key]=selected.has(key)
    return set_outfit(id,true)

func piece_state(id:String)->String:
    if dropped.has(id):return "Em manipulação" if loose_hold==dropped[id] else "Solta"
    if not layer_enabled.get(id,false):return "Guardada"
    for slot in layers[id].meshes:
        var node:MeshInstance3D=garment_nodes.get(slot)
        if not is_instance_valid(node) or not node.visible or node.mesh==null:return "Guardada"
    return "Vestida"

func catalog_complete(id:String)->bool:
    if id!=outfit_id or not outfits.has(id):return false
    for piece in outfits[id].pieces+game.profile.layers:
        if piece_state(piece.id)!="Vestida":return false
    return true

func toggle_catalog_piece(id:String)->bool:
    if not layers.has(id):return false
    return set_layer_enabled(id,piece_state(id)!="Vestida")

func set_layer_enabled(id:String,enabled:bool)->bool:
    if not layers.has(id) or outfit_id.is_empty():return false
    if layer_enabled[id]==enabled and (not enabled or piece_state(id)=="Vestida"):return true
    for slot in layers[id].meshes:
        if not garment_nodes.has(slot):return false
    if enabled:discard_loose(id)
    layer_enabled[id]=enabled
    return set_outfit(outfit_id,true)

func wear_underlayers()->void:
    for id in layers:
        var enabled:bool=layers[id] in game.profile.layers
        layer_enabled[id]=enabled
        if enabled:discard_loose(id)
    set_outfit(outfit_id,true)

func reset_outfit()->void:
    release(false)
    for id in dropped.keys():discard_loose(id)
    for id in layers:layer_enabled[id]=layers[id].enabled_by_default
    set_outfit(default_outfit,true)

func wardrobe_state()->Dictionary:
    var result:Dictionary={}
    for id in outfits:
        var pieces:Array=[]
        for p in outfits[id].pieces:
            var authored:Dictionary={}
            if p.fabric!=null:
                for field in Profile.FIELDS:authored[field]=p.fabric.get(field)
            pieces.append({"id":p.id,"meshes":p.meshes.duplicate(),"support_band":p.support_band,
                "cell_width":p.cell_width[quality],"quality_cell_widths":p.cell_width,"travel":p.travel,
                "support_travel":p.support_travel,"loose_spring":p.loose_spring,"authored_rest":p.authored_rest,
                "fabric":authored,"colliders":p.collider_roles.duplicate()})
        result[id]={"label":outfits[id].label,"pieces":pieces}
    var properties:Dictionary={}
    for field in Profile.FIELDS:properties[field]=material.get(field)
    return {"layers":layer_enabled.duplicate(),"active":outfit_id,"default":default_outfit,"outfits":result,"quality":quality,"material":properties,"accessory":accessory_enabled}

func configure(owner,picker)->void:
    game=owner;camera=game.camera
    add_child(accessory);accessory.build(Vector3(.82,1.32,.05)*game.core.leg,game.core.leg)
    prepare_outfits(picker)
    ground=game.get_node("Ground")
    envelope.build(game,picker)
    var covered:Dictionary={}
    for c in envelope.volumes:covered[c.role]=true
    for role in game.core.bodies:
        if not covered.has(role):cache_shape(game.core.bodies[role].get_child(0),role)
    cache_shape(game.seat.get_child(0),"seat")
    set_quality(quality)
    load_custom()
    set_profile(material)
func set_profile(value:Resource)->void:
    if not value.valid():return
    material=value;worn.set_material(value);accessory.solver.set_material(value)
func set_quality(index:int)->void:
    var next:=clampi(index,0,2)
    if next!=quality and not outfit_id.is_empty():
        quality=next
        set_outfit(outfit_id,true)
    quality=next
    accessory.solver.iterations=[3,4,6][quality];worn.solver.iterations=[2,3,4][quality]
func cache_shape(shape:CollisionShape3D,role:String)->void:
    var geometry:=shape.shape
    var c:={"source":shape,"role":role}
    if geometry is CapsuleShape3D:
        c.merge({"kind":"capsule","half":geometry.height*.5-geometry.radius,"r":geometry.radius,"radius":geometry.height*.5+.04})
    elif geometry is SphereShape3D:
        c.merge({"kind":"sphere","r":geometry.radius,"radius":geometry.radius+.04})
    elif geometry is BoxShape3D:
        c.merge({"kind":"box","half":geometry.size*.5,"radius":geometry.size.length()*.5+.04})
    else:return
    body_shapes.append(c)

func collision_shapes()->Array:
    if frame_colliders.is_empty():frame_colliders.append({"kind":"plane","role":"ground"})
    frame_colliders.resize(1)
    var plane:Dictionary=frame_colliders[0]
    plane.transform=ground.global_transform
    plane.center=ground.global_position
    plane.normal=ground.global_basis.y
    var result:=frame_colliders
    result.append_array(envelope.volumes)
    for c in body_shapes:
        var source:CollisionShape3D=c.source
        if source.disabled:continue
        var frame:=source.global_transform
        c.center=frame.origin
        c.transform=frame
        c.inverse=frame.affine_inverse()
        result.append(c)
    return result

func set_accessory_enabled(value:bool)->void:
    if not value and selected_accessory:release()
    accessory_enabled=value
    accessory.visible=value
    if value:accessory.solver.wake()

func step(dt:float)->void:
    if not active:return
    var start:=Time.get_ticks_usec()
    envelope.update(dt)
    colliders=collision_shapes()
    envelope_us=Time.get_ticks_usec()-start
    worn_us=0
    if accessory_enabled and accessory.solver.sleeping:
        var bounds:=AABB(accessory.solver.position[0],Vector3.ZERO)
        for p in accessory.solver.position:bounds=bounds.expand(p)
        for c in colliders:
            if c.kind!="plane" and bounds.grow(c.radius+.03).has_point(c.center):accessory.solver.wake();break
    # The host retains 120 Hz; smaller substeps only if a larger dt is supplied.
    var count_:=maxi(1,ceili(dt*120.-.00001))
    for i in count_:
        if accessory_enabled:accessory.solver.step(dt/count_,colliders)
        var worn_start:=Time.get_ticks_usec()
        worn.step(dt/count_,colliders)
        worn_us+=Time.get_ticks_usec()-worn_start
        for item in dropped.values():item.step(dt/count_,colliders)
    physics_us=Time.get_ticks_usec()-start
func _process(dt:float)->void:
    if game==null or not active:return
    render_clock+=dt
    if render_clock<1./[15.,24.,30.][quality]:return
    render_clock=0.
    var start:=Time.get_ticks_usec()
    if accessory_enabled and not accessory.solver.sleeping:accessory.render()
    worn.render()
    for item in dropped.values():
        if not item.solver.sleeping:item.render()
    render_us=Time.get_ticks_usec()-start
func begin(pixel:Vector2,garment_hit:Dictionary)->bool:
    var hit:=accessory.pick(camera,pixel) if accessory_enabled else {}
    var cloth_distance:float=INF if garment_hit.is_empty() else camera.project_ray_origin(pixel).distance_to(garment_hit.p)
    var closest:=minf(cloth_distance,hit.get("distance",INF))
    for key in dropped:
        var candidate:Dictionary=dropped[key].pick(camera,pixel)
        if candidate.is_empty() or candidate.distance>=closest:continue
        closest=candidate.distance
        held_piece=key
        loose_hold=dropped[key]
        garment_contact=candidate
    if loose_hold:
        hold_origin=garment_contact.point
        hold_plane=Plane(camera.global_basis.z,hold_origin)
        var grip_point:Vector3=loose_hold.solver.grip_position(garment_contact.ids,garment_contact.weights)
        loose_hold.solver.begin_weighted_hold(garment_contact.ids,garment_contact.weights,grip_point)
        feedback=layers[held_piece].label
        return true
    if not hit.is_empty() and hit.distance<cloth_distance:
        feedback="Tecido independente"
        selected_accessory=true;hold_origin=hit.point;hold_plane=Plane(camera.global_basis.z,hold_origin)
        accessory.solver.begin_hold(hit.face,hit.bary,hit.point)
        return true
    if garment_hit.is_empty():return false
    if not worn.begin_grip(garment_hit):return false
    garment_contact=garment_hit
    selected_worn=true
    held_piece=worn.piece_map[str(garment_hit.surface.node.name)].id
    pull_offset=Vector3.ZERO
    hold_origin=garment_hit.p
    hold_plane=Plane(camera.global_basis.z,hold_origin)
    feedback=worn.held_region.label if worn.held_region else "Tecido"
    return true
func drag(pixel:Vector2)->void:
    var target=hold_plane.intersects_ray(camera.project_ray_origin(pixel),camera.project_ray_normal(pixel))
    if target==null:return
    if selected_worn or loose_hold:
        # O ponto indicado pelo dedo desliza sobre a primeira superfície visível.
        # O alvo é uma restrição de força do XPBD; a malha não é reposicionada.
        var ray:=camera.project_ray_normal(pixel)
        var origin:=camera.project_ray_origin(pixel)
        var distance:=origin.distance_to(target)
        var margin:float=material.thickness
        if loose_hold:margin=loose_hold.solver.material.thickness
        for c in envelope.volumes:
            var entry:=envelope.ray_entry(origin,ray,c,margin)
            distance=minf(distance,entry)
        target=origin+ray*distance
    if selected_worn:
        pull_offset=target-hold_origin
        if pull_offset.length()>game.core.leg*.09:
            var item:=preload("res://cloth/loose_garment.gd").new()
            add_child(item)
            item.build(worn,held_piece,garment_contact,envelope.volumes)
            selected_worn=false
            worn.release_grip()
            layer_enabled[held_piece]=false
            for slot in layers[held_piece].meshes:garment_nodes[slot].hide()
            worn.retire_piece(held_piece,game.core.leg)
            game.interaction_mode.sync_garments(worn.piece_map)
            dropped[held_piece]=item
            loose_hold=item
            fresh_release=true
            set_loose_goal(target)
        else:worn.move_grip(pull_offset)
        feedback=layers[held_piece].label
    elif loose_hold:
        set_loose_goal(target)
    elif selected_accessory:accessory.solver.hold.goal=hold_origin+(target-hold_origin).limit_length(game.core.leg*.55)
func set_loose_goal(target:Vector3)->void:
    # O alvo da pinça já foi limitado pelo raio. O ponto baricêntrico pode
    # ter se movido desde que o dedo tocou a roupa vestida.
    var normal:=ground.global_basis.y.normalized()
    var gap:float=(target-ground.global_position).dot(normal)
    loose_hold.solver.hold.goal=target+normal*maxf(0.,loose_hold.solver.material.thickness-gap)

func release(commit:=true)->void:
    garment_contact={}
    if selected_accessory:accessory.solver.release()
    if selected_worn:worn.release_grip(commit)
    selected_accessory=false
    selected_worn=false
    feedback=""
    if loose_hold:
        loose_hold.solver.release()
        loose_hold=null
        var restore:=fresh_release and not commit
        fresh_release=false
        if restore:set_layer_enabled(held_piece,true)
        elif commit:game.save_preferences()

func reset()->void:
    release()
    worn.reset()
    accessory.solver.release()
    accessory.solver.position=accessory.solver.rest.duplicate()
    accessory.solver.velocity.fill(Vector3.ZERO)
    if accessory_enabled:accessory.render()
func save_custom()->Error:
    var cfg:=ConfigFile.new()
    for field in Profile.FIELDS:cfg.set_value("cloth",field,material.get(field))
    cfg.set_value("cloth","quality",quality)
    var error:=cfg.save("user://cloth_material.cfg.tmp")
    if error==OK:error=DirAccess.rename_absolute("user://cloth_material.cfg.tmp","user://cloth_material.cfg")
    return error
func load_custom()->void:
    var cfg:=ConfigFile.new()
    if cfg.load("user://cloth_material.cfg")!=OK:return
    var candidate:=Profile.new()
    for field in Profile.FIELDS:
        var value=cfg.get_value("cloth",field,candidate.get(field))
        if not (value is float or value is int):return
        candidate.set(field,value)
    if candidate.valid():material=candidate;preset_index=4;set_quality(int(cfg.get_value("cloth","quality",1)))
