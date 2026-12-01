extends RefCounted
## Volumes convexos no espaço dos ossos apresentados pelo Active Body.
## Cápsulas elípticas acompanham a pele e os morphs nos ossos apresentados.
static var AXES:=[Vector3.RIGHT,Vector3.UP,Vector3.BACK,Vector3(1,1,0).normalized(),Vector3(1,-1,0).normalized(),Vector3(1,0,1).normalized(),Vector3(1,0,-1).normalized(),Vector3(0,1,1).normalized(),Vector3(0,1,-1).normalized()]
var volumes:Array[Dictionary]=[]
var surfaces:Array=[]
var picker
var rig
var clock:=0.
var initialized:=false

func build(game,source_picker)->void:
    picker=source_picker
    rig=game.core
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
            var low:=Vector3.INF
            var high:=-Vector3.INF
            var plane_bounds:=PackedVector2Array()
            if c.role in ["chest","lumbar","pelvis"]:
                plane_bounds.resize(AXES.size())
                plane_bounds.fill(Vector2(INF,-INF))
            for sample:Array in c.witnesses:
                var point:Vector3=inv*picker.vertex(sample[1],sample[2])
                low=low.min(point)
                high=high.max(point)
                for i in plane_bounds.size():
                    var value:=point.dot(AXES[i])
                    var range_:=plane_bounds[i]
                    plane_bounds[i]=Vector2(minf(range_.x,value),maxf(range_.y,value))
            c.plane_bounds=plane_bounds
            c.box=AABB(low,high-low)
            c.rest_radius=(high-low).length()*.5+.012
            c.local_center=(high+low)*.5
            var radii:Vector3=(high-low).max(Vector3.ONE*.003)*.5
            var axis:=radii.max_axis_index()
            var cap:=minf(radii[axis],(radii[(axis+1)%3]+radii[(axis+2)%3])*.49)
            var shaft:=Vector3.ZERO
            shaft[axis]=radii[axis]-cap
            radii[axis]=cap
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
    if not c.plane_bounds.is_empty():
        return torso_contact(p,local,from,c,thickness,swept)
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
    if not c.plane_bounds.is_empty():
        return torso_interval(start,ray,c.plane_bounds,margin,INF).x
    var radii:Vector3=c.radii+Vector3.ONE*margin
    var axis:int=c.axis
    var reach:float=origin.distance_to(c.center)+c.radius+margin
    return capsule_entry((start-Vector3(c.local_center))/radii,ray*reach/radii,axis,c.shaft[axis]/radii[axis])*reach

## Interseção de semiespaços do torso. O reticulado continua usando a
## projeção de cápsula nos membros, onde a seção é aproximadamente circular.
static func torso_interval(origin:Vector3,direction:Vector3,planes:PackedVector2Array,margin:float,length_:float)->Vector3:
    var enter:=0.
    var leave:=length_
    var entering_plane:=-1.
    for i in planes.size():
        var axis:Vector3=AXES[i]
        var coordinate:=origin.dot(axis)
        var velocity:=direction.dot(axis)
        var lo:=planes[i].x-margin
        var hi:=planes[i].y+margin
        if absf(velocity)<.000001:
            if coordinate<lo or coordinate>hi:return Vector3(INF,-1.,0.)
            continue
        var a:=(lo-coordinate)/velocity
        var b:=(hi-coordinate)/velocity
        if minf(a,b)>enter:
            enter=minf(a,b)
            entering_plane=float(i*2+int(velocity<0.))
        leave=minf(leave,maxf(a,b))
        if leave<enter:return Vector3(INF,-1.,0.)
    return Vector3(enter,entering_plane,leave)

static func torso_contact(world:Vector3,point:Vector3,old:Vector3,c:Dictionary,margin:float,swept:bool)->Vector3:
    var planes:PackedVector2Array=c.plane_bounds
    if swept:
        var interval:=torso_interval(old,point-old,planes,margin,1.)
        if interval.x<INF and interval.y>=0.:
            var index:=int(interval.y)
            var normal:Vector3=AXES[index/2]*(-1. if index%2==0 else 1.)
            var hit:=old.lerp(point,interval.x)
            return c.transform*(point+normal*maxf(0.,normal.dot(hit-point)))
    var depth:=INF
    var outward:=Vector3.ZERO
    for i in planes.size():
        var axis:Vector3=AXES[i]
        var value:=point.dot(axis)
        var lower:=value-planes[i].x+margin
        var upper:=planes[i].y+margin-value
        if lower<0. or upper<0.:return world
        if minf(lower,upper)<depth:
            depth=minf(lower,upper)
            outward=-axis if lower<upper else axis
    return c.transform*(point+outward*depth)
