extends RefCounted
## Volumes convexos no espaço dos ossos apresentados pelo Active Body.
## Cápsulas elípticas acompanham a pele e os morphs nos ossos apresentados.
static var AXES:=[Vector3.RIGHT,Vector3.UP,Vector3.BACK,Vector3(1,1,0).normalized(),Vector3(1,-1,0).normalized(),Vector3(1,0,1).normalized(),Vector3(1,0,-1).normalized(),Vector3(0,1,1).normalized(),Vector3(0,1,-1).normalized()]
static var HULL_AXES:=AXES+[Vector3(1,1,1).normalized(),Vector3(1,1,-1).normalized(),Vector3(1,-1,1).normalized(),Vector3(-1,1,1).normalized()]
var volumes:Array[Dictionary]=[]
var surfaces:Array=[]
var picker
var rig
var adult
var game
var clock:=0.
var initialized:=false
var fit_loose_support := false

func build(game,source_picker)->void:
    self.game=game
    picker=source_picker
    rig=game.core
    adult=game.get("adult")
    for layer in game.profile.layers:
        if layer.loose_contact:fit_loose_support = true
    for outfit in game.profile.outfits:
        for piece in outfit.pieces:
            if piece.loose_contact:fit_loose_support = true
    var names:Array=[game.profile.mesh_roles.skin,game.profile.mesh_roles.face]
    names.append_array(game.profile.collision_skin_parts)
    var bones:Dictionary={}
    for role in rig.ids:bones[rig.ids[role]]=role
    var clouds:Dictionary={}
    for surf in picker.surfaces:
        if str(surf.node.name) not in names or surf.influences==0:continue
        surfaces.append(surf)
        picker.update_surface(surf)
        var roles:=[]
        for slot in surf.slots:
            var b:int=slot[0]
            while b>=0 and not bones.has(b):b=rig.skin.get_bone_parent(b)
            roles.append(bones.get(b,""))
        for i in surf.vertices.size():
            var point:Vector3=picker.vertex(surf,i)
            var weights:Dictionary={}
            for k in surf.influences:
                var index:int=i*surf.influences+k
                var role:String=roles[surf.joints[index]]
                var w:float=surf.weights[index]
                if w>.001 and not role.is_empty():weights[role]=float(weights.get(role,0.))+w
            for role in weights:
                if weights[role]<.12:continue
                if not clouds.has(role):clouds[role]=[]
                clouds[role].append([point,surf,i,weights[role]])
    for role in clouds:
        var bone:int=rig.ids[role]
        var inverse:=frame(bone).affine_inverse()
        var samples:Array=clouds[role]
        # Guarda os extremos em faixas longitudinais. Ao flexionar um joelho, o
        # ponto mais externo numa direção pode passar a outra faixa da articulação.
        var bounds:=AABB(inverse*Vector3(samples[0][0]),Vector3.ZERO)
        for sample in samples:bounds=bounds.expand(inverse*Vector3(sample[0]))
        var longest:=bounds.size.max_axis_index()
        var groups:=[{}, {}, {}]
        var owned:=[{}, {}, {}]
        for sample in samples:
            var point:Vector3=inverse*Vector3(sample[0])
            var band:=clampi(int(3.*(point[longest]-bounds.position[longest])/maxf(.001,bounds.size[longest])),0,2)
            var weighting:float=sample[3]
            var extremes:Dictionary=groups[band]
            var rigid:Dictionary=owned[band]
            for j in AXES.size():
                var coord:float=point.dot(AXES[j])
                if not extremes.has(2*j) or coord<extremes[2*j][0]:extremes[2*j]=[coord,sample]
                if not extremes.has(2*j+1) or coord>extremes[2*j+1][0]:extremes[2*j+1]=[coord,sample]
                # Os volumes rígidos seguem a pele dominada pelo segmento.
                # Pontos de transição continuam na envoltória têxtil.
                if weighting >= .57:
                    if not rigid.has(2*j) or coord<rigid[2*j][0]:rigid[2*j]=[coord,sample]
                    if not rigid.has(2*j+1) or coord>rigid[2*j+1][0]:rigid[2*j+1]=[coord,sample]
        var rigid_points:=PackedVector3Array()
        var seen:Dictionary={}
        for band:Dictionary in owned:
            for entry in band.values():
                var point:Vector3=entry[1][0]
                if not seen.has(point):
                    seen[point]=true
                    rigid_points.append(point)
        var unique:Dictionary={}
        for group:Dictionary in groups:
            for entry in group.values():
                var sample:Array=entry[1]
                unique[Vector3i(sample[1].node.get_instance_id(),sample[1].surface_index,sample[2])]=sample
        var c:={"role":role,"kind":"skin","bone":bone,"witnesses":unique.values(),"rigid_points":rigid_points,"transform":frame(bone),"inverse":inverse,"previous_inverse":inverse,"older_inverse":inverse}
        volumes.append(c)
    update(0.)

func frame(bone:int)->Transform3D:
    return rig.skin.global_transform*rig.skin.get_bone_global_pose(bone)

func update(dt:float)->void:
    clock+=dt
    var refit:=not initialized or clock>=1./18.
    if refit:
        clock=0.
        var frames:Dictionary={}
        for s in surfaces:picker.update_surface(s,frames)
    # R6 G7 (b): o refit le os vertices com os pesos so da pose, sem o
    # dent — o dent visual nao alimenta o contato do tecido. Os overrides
    # sao por superficie (o indice do morph muda por malha) e vem dos
    # pesos de pose que o adulto publica em _dent_write; sem eles, o
    # comportamento e o de antes.
    # O build corre antes de o adulto existir (cloth.configure antes de
    # Adult.new() em gameplay._ready), por isso `adult` ficava nulo; e a
    # leitura original usava `get` com 2 argumentos (Object.get so aceita
    # 1), o que errava a cada refit. Sem as duas correcoes os overrides
    # nunca eram construidos e o dent alimentava o refit.
    # Resolver com preguica aqui; vale tambem se o adulto for recriado.
    if (adult==null or not is_instance_valid(adult)) and game!=null:
        adult=game.get("adult")
    var overrides_by_node:Dictionary={}
    if refit and adult!=null:
        var pose_weights:Dictionary=adult.get("pose_morph_weights")
        if not pose_weights.is_empty():
            for s in surfaces:
                var node=s.node
                if node==null:continue
                var overrides:Dictionary={}
                for morph_name in pose_weights:
                    var idx:int=node.find_blend_shape_by_name(String(morph_name))
                    if idx>=0:overrides[idx]=float(pose_weights[morph_name])
                if not overrides.is_empty():overrides_by_node[node.get_instance_id()]=overrides
    for c in volumes:
        var current:=frame(c.bone)
        var inv:=current.affine_inverse()
        c.previous_frame=c.get("prior_frame",c.transform)
        c.prior_frame=c.transform
        c.older_inverse=c.previous_inverse
        c.previous_inverse=c.inverse
        c.transform=current
        c.inverse=inv
        if refit:
            var witnesses:=PackedVector3Array()
            var low:=Vector3.INF
            var high:=-Vector3.INF
            for sample:Array in c.witnesses:
                var surf:Dictionary=sample[1]
                var node=surf.get("node",null)
                var overrides:Dictionary=overrides_by_node.get(node.get_instance_id(),{}) if node!=null else {}
                var point:Vector3=inv*picker.vertex(surf,sample[2],true,overrides)
                if fit_loose_support and not initialized:witnesses.append(point)
                low=low.min(point)
                high=high.max(point)
            c.box=AABB(low,high-low)
            c.rest_radius=(high-low).length()*.5+.012
            c.local_center=(high+low)*.5
            var radii:Vector3=(high-low).max(Vector3.ONE*.003)*.5
            var axis:=radii.max_axis_index()
            var cap:=minf(radii[axis],(radii[(axis+1)%3]+radii[(axis+2)%3])*.49)
            var shaft:=Vector3.ZERO
            shaft[axis]=radii[axis]-cap
            radii[axis]=cap
            if fit_loose_support:
                if not initialized:c.support = measure_support(witnesses, c.box)
                c.planes = PackedVector3Array()
            c.radii=radii
            c.shaft=shaft
            c.axis=axis
        c.center=current*Vector3(c.local_center)
        var past:Vector3=c.previous_frame*Vector3(c.local_center)
        c.radius=float(c.rest_radius)+past.distance_to(c.center)
    initialized=true

## Interseção contínua em espaço relativo. Preserva a componente tangente.
static func contact(p:Vector3,old:Vector3,c:Dictionary,thickness:float,swept:bool,one_tick:=false)->Vector3:
    var local:Vector3=c.inverse*p
    var from:=local
    if swept:from=c.previous_inverse*old if one_tick else c.older_inverse*old
    var box:AABB=c.box.grow(thickness)
    if not box.has_point(local) and (not swept or not box.intersects_segment(from,local)):return p
    var radii:Vector3=c.radii+Vector3.ONE*thickness
    var center:Vector3=c.local_center
    var u:Vector3=(local-center)/radii
    var v:Vector3=(from-center)/radii
    var axis:int=c.axis
    var half:float=c.shaft[axis]/radii[axis]
    var nearest:=Vector3.ZERO
    nearest[axis]=clampf(u[axis],-half,half)
    var radial:=u-nearest
    if swept:
        var ahead:=Vector3.ZERO
        ahead[axis]=clampf(v[axis],-half,half)
        if (v-ahead).length_squared()>1.00001:
            var movement:=u-v
            var enter:=capsule_entry(v,movement,axis,half)
            if enter<=1.:
                var hit:=v+movement*enter
                var spine:=Vector3.ZERO
                spine[axis]=clampf(hit[axis],-half,half)
                var normal:=((hit-spine)/radii).normalized()
                var world_hit:=center+hit*radii
                return c.transform*(local+normal*maxf(0.,-(local-world_hit).dot(normal)))
    if radial.length_squared()>=1.:return p
    if radial.length_squared()<1e-10:radial[(axis+1)%3]=1.
    return c.transform*(center+(nearest+radial.normalized())*radii)

static func capsule_entry(v:Vector3,movement:Vector3,axis:int,half:float)->float:
    var enter:=INF
    for end:float in [-half,half]:
        var delta:=v
        delta[axis]-=end
        enter=minf(enter,first_root(delta,movement))
    var cross_section:=v
    var cross_motion:=movement
    cross_section[axis]=0.
    cross_motion[axis]=0.
    var side:=first_root(cross_section,cross_motion)
    if side<=1. and absf(v[axis]+movement[axis]*side)<=half:enter=minf(enter,side)
    return enter

static func first_root(start:Vector3,move:Vector3)->float:
    var a:=move.length_squared()
    if a<1e-12:return INF
    var b:=start.dot(move)
    var disc:=b*b-a*(start.length_squared()-1.)
    if disc<0.:return INF
    var t:=(-b-sqrt(disc))/a
    return t if t>=0. and t<=1. else INF

## Menor distância de entrada do raio no volume expandido, no espaço mundial.
static func ray_entry(origin:Vector3,direction:Vector3,c:Dictionary,margin:float)->float:
    var ray:Vector3=c.inverse.basis*direction
    var start:Vector3=c.inverse*origin
    if not c.box.grow(margin).intersects_ray(start,ray) is Vector3:return INF
    var radii:Vector3=c.radii+Vector3.ONE*margin
    var axis:int=c.axis
    var reach:float=origin.distance_to(c.center)+c.radius+margin
    return capsule_entry((start-Vector3(c.local_center))/radii,ray*reach/radii,axis,c.shaft[axis]/radii[axis])*reach

# Signed supporting distances in the normalized, bone-local skin box. The
# first nine directions also form the coarser hull used on long leg panels.
static func measure_support(witnesses:PackedVector3Array,box:AABB)->PackedFloat32Array:
    var points:=PackedVector3Array()
    var size:=box.size.max(Vector3.ONE*.0001)
    for witness in witnesses:points.append((witness-box.get_center())/size)
    var extents:=PackedFloat32Array()
    for direction:Vector3 in HULL_AXES:
        var lower:=INF
        var upper:=-INF
        for point in points:
            var coordinate:=direction.dot(point)
            lower=minf(lower,coordinate)
            upper=maxf(upper,coordinate)
        extents.append(lower)
        extents.append(upper)
    return extents

# Reuse the fitted planes until the next skin box refit. Bone motion between
# refits is handled by the current and previous world-to-bone transforms.
static func prepare_planes(c:Dictionary)->void:
    var normals:=PackedVector3Array()
    var bounds:=PackedFloat32Array()
    var size:Vector3=c.box.size.max(Vector3.ONE*.0001)
    for j in HULL_AXES.size():
        var plane:Vector3=HULL_AXES[j]/size
        var scale_factor:=1./plane.length()
        normals.append(plane*scale_factor)
        bounds.append(c.support[2*j]*scale_factor)
        bounds.append(c.support[2*j+1]*scale_factor)
    c.planes=normals
    c.intervals=bounds

# Regional convex support measured on the presented skin. The swept segment
# and its endpoint use the same planes, expressed in the current bone frame.
static func garment_contact(p:Vector3,old:Vector3,c:Dictionary,margin:float,swept:bool,plane_count:int)->Vector3:
    var end:Vector3=c.inverse*p
    var start:Vector3=c.older_inverse*old if swept else end
    var box:AABB=c.box.grow(margin)
    if not box.has_point(end) and (not swept or not box.intersects_segment(start,end)):return p
    end-=Vector3(c.local_center)
    start-=Vector3(c.local_center)
    var first:=0.
    var last:=1.
    var enter_normal:=Vector3.ZERO
    var separation:=-INF
    var normal:=Vector3.ZERO
    if c.planes.is_empty():prepare_planes(c)
    var planes:PackedVector3Array=c.planes
    var bounds:PackedFloat32Array=c.intervals
    for j in plane_count:
        var n:=planes[j]
        var x:=n.dot(end)
        var lo:=bounds[2*j]-margin
        var hi:=bounds[2*j+1]+margin
        if lo-x>separation:
            separation=lo-x
            normal=-n
        if x-hi>separation:
            separation=x-hi
            normal=n
        if not swept:
            if separation>=0.:return p
            continue
        var y:=n.dot(start)
        if x>=lo and x<=hi and y>=lo and y<=hi:continue
        if (x<lo and y<lo) or (x>hi and y>hi):return p
        var motion:=x-y
        if absf(motion)<1.e-8:
            if y<lo or y>hi:return p
            continue
        var t0:=(lo-y)/motion
        var t1:=(hi-y)/motion
        var entry:=minf(t0,t1)
        if entry>first:
            first=entry
            enter_normal=-n if motion>0. else n
        last=minf(last,maxf(t0,t1))
        if first>last:return p
    if swept and first>0.:
        var residual:=enter_normal.dot((end-start)*(1.-first))
        return p-c.transform.basis*enter_normal*minf(0.,residual)
    return p-c.transform.basis*normal*minf(0.,separation)
