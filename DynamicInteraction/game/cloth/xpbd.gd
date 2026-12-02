extends RefCounted
## Distâncias XPBD, massa por área, dobra por vértices opostos e contato analítico.
const BodyEnvelope=preload("res://cloth/body_envelope.gd")
const Profile=preload("res://cloth/material_profile.gd")
const FLOOR_TRANSLATION_SHARE:=.46
const SKIN_TRANSLATION_GAIN:=1.5
const SURFACE_CORRECTION_LIMIT:=.052
# A travessia máxima do reticulado corresponde a cerca de meia célula por
# tick solto de 60 Hz. sample_margin é o comprimento de uma diagonal da célula.
const SURFACE_TRAVEL_RATE:=.34*60.
var material:=Profile.new()
var position:=PackedVector3Array()
var previous:=PackedVector3Array()
var nearby:Array=[]
var lengths:=PackedFloat32Array()
var velocity:=PackedVector3Array()
var rest:=PackedVector3Array()
var areas:=PackedFloat32Array()
var inverse_mass:=PackedFloat32Array()
var triangles:=PackedInt32Array()
var edges:Array=[]
var particle_ids:=PackedInt32Array()
var edge_ids:=PackedInt32Array()
var edge_keys:Dictionary={}
var pins:Dictionary={}
var targets:=PackedVector3Array()
var tether_radius:=0.
var radii:=PackedFloat32Array()
var rest_share:=PackedFloat32Array()
var collider_roles:Array=[]
var particle_materials:Array[Resource]=[]
var particle_damping:=PackedFloat32Array()
var particle_thickness:=PackedFloat32Array()
var particle_friction:=PackedFloat32Array()
var edge_compliance:=PackedFloat32Array()
var edge_strain:=PackedFloat32Array()
var damping_factor:=PackedFloat32Array()
var edge_alpha:=PackedFloat32Array()
var cached_step:=-1.
var candidates_by_role:Dictionary={}
var contact_bounds:Dictionary={}
var constraint_bins:Dictionary={}
var bin_next:=PackedInt32Array()
var iterations:=4
var hold:Dictionary={}
var quiet_steps:=0
var sleeping:=false
var peak_speed:=0.
var contacts:=0
var volume_cells:Array[Vector4i]=[]
var cell_rotation:Array[Basis]=[]
var cell_inverse:Array[Basis]=[]
var shape_rest_centers:=PackedVector3Array()
var stitches:Array=[]
var rest_volumes:=PackedFloat32Array()
var self_distance:=0.
var collision_us:=0
var sample_ids:Array[Vector4i]=[]
var sample_weights:Array[Vector4]=[]
var sample_nearest:=PackedInt32Array()
var skin_planes := 0
var sample_margin:=0.
var sample_mass:Array[float]=[]
var stitch_mass:Array[float]=[]
var surface_weights:Dictionary={}
var plane_distances:=PackedFloat32Array()
var contact_velocities:=PackedVector3Array()
var contact_weights:=PackedFloat32Array()
var contact_normals:=PackedVector3Array()
var fault_count:=0
var last_fault:=""
func diagnose(reason:String)->void:
    fault_count+=1
    last_fault=reason
    if fault_count==1 or fault_count%120==0:push_warning("XPBD · %s (%d)"%[reason,fault_count])

func build(points:PackedVector3Array,faces:PackedInt32Array)->void:
    position=points.duplicate();rest=points.duplicate();triangles=faces.duplicate()
    velocity.resize(points.size());areas.resize(points.size());inverse_mass.resize(points.size())
    var opposites:Dictionary={}
    for f in range(0,faces.size(),3):
        var a:=faces[f];var b:=faces[f+1];var c:=faces[f+2]
        var area:float=(points[b]-points[a]).cross(points[c]-points[a]).length()/6.
        areas[a]+=area;areas[b]+=area;areas[c]+=area
        for pair in [[a,b,c],[b,c,a],[c,a,b]]:
            join(pair[0],pair[1],false)
            var key:=Vector2i(mini(pair[0],pair[1]),maxi(pair[0],pair[1]))
            if opposites.has(key):join(opposites[key],pair[2],true)
            else:opposites[key]=pair[2]
    nearby.clear()
    particle_ids.resize(points.size())
    for i in points.size():
        particle_ids[i]=i
        nearby.append([])
    lengths.resize(edges.size())
    set_material(material)
func join(a:int,b:int,bend_:bool)->void:
    if a==b:return
    var key:=Vector3i(mini(a,b),maxi(a,b),int(bend_))
    if edge_keys.has(key):return
    edge_keys[key]=true
    edge_ids.append(edges.size())
    edges.append([a,b,rest[a].distance_to(rest[b]),bend_,0.])
## A seleção é usada pelas roupas vestidas. As peças soltas mantêm todos os nós.
func select_particles(ids:PackedInt32Array)->void:
    particle_ids=ids
    var included:=PackedByteArray()
    included.resize(position.size())
    for id in ids:included[id]=1
    edge_ids.clear()
    for j in edges.size():
        var edge:Array=edges[j]
        if included[edge[0]] and included[edge[1]]:edge_ids.append(j)
    candidates_by_role.clear()
    wake()

func set_material(profile:Resource)->void:
    if not profile.valid():return
    material=profile
    cached_step=-1.
    candidates_by_role.clear()
    particle_damping.resize(areas.size())
    particle_thickness.resize(areas.size())
    particle_friction.resize(areas.size())
    for i in areas.size():
        var mat:Resource=material if particle_materials.is_empty() else particle_materials[i]
        inverse_mass[i]=0. if pins.has(i) else 1./maxf(.00001,areas[i]*mat.density*.001)
        particle_damping[i]=mat.damping
        particle_friction[i]=mat.friction
        particle_thickness[i]=mat.thickness
    edge_compliance.resize(edges.size())
    edge_strain.resize(edges.size())
    for j in edges.size():
        var edge:Array=edges[j]
        var mat:Resource=material if particle_materials.is_empty() else particle_materials[edge[0]]
        edge_compliance[j]=mat.bend if edge[3] else mat.stretch
        edge_strain[j]=mat.strain_limit
    prepare_contact_masses()
    wake()
func wake()->void:
    sleeping=false;quiet_steps=0
func begin_hold(face:int,bary:Vector3,goal:Vector3)->void:
    if face<0 or face+2>=triangles.size():return
    begin_weighted_hold(triangles.slice(face,face+3),PackedFloat32Array([bary.x,bary.y,bary.z]),goal)
    hold.face=face
    hold.bary=bary

func begin_weighted_hold(ids:PackedInt32Array,weights:PackedFloat32Array,goal:Vector3)->void:
    hold={"ids":ids,"weights":weights,"goal":goal,"lambda":Vector3.ZERO}
    wake()

func grip_position(ids:PackedInt32Array,weights:PackedFloat32Array)->Vector3:
    var p:=Vector3.ZERO
    for j in ids.size():p+=position[ids[j]]*weights[j]
    return p
func release()->void:
    hold.clear();wake()
func step(h:float,colliders:Array=[])->void:
    if not is_finite(h) or h<=0.:
        diagnose("passo de tempo inválido")
        return
    if not hold.is_empty() and not Vector3(hold.goal).is_finite():
        diagnose("alvo da pega inválido")
        release()
    if sleeping and targets.is_empty() and hold.is_empty():return
    if particle_ids.is_empty():return
    var start_contacts:=Time.get_ticks_usec()
    contact_bounds.clear()
    var skin_margin:=material.thickness+minf(.024,sample_margin*.10)
    var bounds:=AABB()
    for i in particle_ids:
        if not position[i].is_finite() or not velocity[i].is_finite() or velocity[i].length_squared()>1225.:
            diagnose("partícula inválida "+str(i))
            position[i]=previous[i] if previous.size()==position.size() and previous[i].is_finite() else rest[i]
            velocity[i]=Vector3.ZERO
        if not targets.is_empty() and not targets[i].is_finite():
            diagnose("referência inválida "+str(i))
            targets[i]=position[i]
        nearby[i].clear()
        bounds=AABB(position[i],Vector3.ZERO) if i==particle_ids[0] else bounds.expand(position[i])
        if not targets.is_empty():bounds=bounds.expand(targets[i])
    var padding:=.12+peak_speed*h+tether_radius+sample_margin
    bounds=bounds.grow(padding)
    for collider in colliders:
        var center:Vector3=collider.center
        if collider.kind=="plane":
            var normal:Vector3=collider.normal
            if (bounds.get_center()-center).dot(normal)>bounds.size.dot(normal.abs())*.5:continue
            for i in particle_ids:
                if (position[i]-center).dot(normal)<padding or (not targets.is_empty() and (targets[i]-center).dot(normal)<padding):nearby[i].append(collider)
            continue
        var radius:float=collider.radius
        if not bounds.grow(radius).has_point(center):continue
        var range_sq:=(radius+padding)*(radius+padding)
        var role:String=collider.get("role","")
        if collider.kind=="skin" and not sample_ids.is_empty():
            var proxy_frame:Transform3D=collider.transform
            contact_bounds[role]=proxy_frame*AABB(collider.box).grow(skin_margin+.00005)
        if not candidates_by_role.has(role):
            var indices:=PackedInt32Array()
            for i in particle_ids:
                if collider_roles.is_empty() or collider_roles[i].is_empty() or role in collider_roles[i]:indices.append(i)
            candidates_by_role[role]=indices
        for i in candidates_by_role[role]:
            if position[i].distance_squared_to(center)<range_sq or (not targets.is_empty() and targets[i].distance_squared_to(center)<range_sq):nearby[i].append(collider)
    collision_us=Time.get_ticks_usec()-start_contacts
    previous=position.duplicate()
    var damp:=exp(-material.damping*h)
    if not particle_materials.is_empty() and cached_step!=h:
        cached_step=h
        damping_factor.resize(position.size())
        edge_alpha.resize(edges.size())
        for i in particle_ids:damping_factor[i]=exp(-particle_damping[i]*h)
        for j in edge_ids:edge_alpha[j]=edge_compliance[j]/(h*h)
    for i in particle_ids:
        if pins.has(i):position[i]=pins[i];velocity[i]=Vector3.ZERO;continue
        velocity[i]=velocity[i]*(damp if particle_materials.is_empty() else damping_factor[i])+Vector3.DOWN*9.81*h
        position[i]+=velocity[i]*h
    var stretch_alpha:float=material.stretch/(h*h)
    var bend_alpha:float=material.bend/(h*h)
    for j in edge_ids:
        var e:Array=edges[j]
        e[4]=0.
        if targets.is_empty():lengths[j]=e[2]
        else:
            var posed:=targets[e[0]].distance_to(targets[e[1]])
            lengths[j]=lerpf(posed,e[2],rest_share[e[0]]) if not rest_share.is_empty() else posed
    if not hold.is_empty():hold.lambda=Vector3.ZERO
    if not sample_ids.is_empty():
        contact_normals.fill(Vector3.ZERO)
        contact_velocities.resize(position.size())
        contact_weights.resize(position.size())
        contact_velocities.fill(Vector3.ZERO)
        contact_weights.fill(0.)
    for pass_ in iterations:
        if not hold.is_empty():solve_hold(h)
        for j in edge_ids:
            var e:Array=edges[j]
            var a:int=e[0];var b:int=e[1]
            var delta:=position[b]-position[a];var length_:=delta.length()
            if length_<.000001:continue
            var rest_length:=lengths[j]
            var alpha:float=edge_alpha[j] if not particle_materials.is_empty() else (bend_alpha if e[3] else stretch_alpha)
            if e[3] and not volume_cells.is_empty():
                rest_length=clampf(length_,rest_length*.92,rest_length*1.01)
            var w:=inverse_mass[a]+inverse_mass[b]
            if w<=0.:continue
            var dl:=(-(length_-rest_length)-alpha*float(e[4]))/(w+alpha)
            e[4]+=dl
            var correction:=delta/length_*dl
            position[a]-=correction*inverse_mass[a];position[b]+=correction*inverse_mass[b]
            if not e[3]:
                delta=position[b]-position[a];length_=delta.length()
                var maximum:=rest_length*(1.+(material.strain_limit if particle_materials.is_empty() else edge_strain[j]))
                if length_>maximum:
                    correction=delta/length_*(length_-maximum)/w
                    position[a]+=correction*inverse_mass[a];position[b]-=correction*inverse_mass[b]
        if not volume_cells.is_empty():
            restrain_shape()
            solve_stitches()
            solve_volumes()
            if pass_==iterations-1:
                separate_folds()
                # O relaxamento interior antecede o último contato. Caso contrário
                # pode cancelar a separação recém-aplicada ao tecido.
                for relax in (4 if not stitches.is_empty() else 2):
                    restrain_shape()
                    solve_stitches()
        if not targets.is_empty():
            for i in particle_ids:
                # Coupling to fitted clothing; no modification of rigid-body bones.
                var offset:=position[i]-targets[i]
                position[i]=targets[i]+offset.limit_length(radii[i] if not radii.is_empty() else tether_radius)
        start_contacts=Time.get_ticks_usec()
        contacts=0
        if not sample_ids.is_empty():
            solve_surface_contacts(pass_==0,h,skin_margin)
            if pass_==iterations-1:
                # A última correção pode ser localizada demais para uma célula.
                # As duas passagens restantes distribuem a deformação na costura.
                for relax in 2:
                    restrain_shape()
                    solve_stitches()
                for collider in colliders:
                    if collider.kind=="plane":solve_surface_plane(collider)
        else:
            for i in particle_ids:
                if pins.has(i):continue
                for collider in nearby[i]:
                    var p:Vector3
                    if pass_==0 and targets.is_empty() and collider.kind=="skin":
                        p=BodyEnvelope.contact(position[i],previous[i],collider,particle_thickness[i],true,true)
                    else:p=project(position[i],collider,particle_thickness[i])
                    if not p.is_equal_approx(position[i]):contacts+=1;position[i]=p
        collision_us+=Time.get_ticks_usec()-start_contacts
    if not sample_ids.is_empty():
        limit_surface_travel(h)
    # Impulsos de restrição internos não criam energia cinética líquida.
    var available:=0.
    var kinetic:=0.
    var surface_speed:=0.
    if not cell_inverse.is_empty():
        for i in velocity.size():
            var mass:=1./maxf(.00001,inverse_mass[i])
            available+=mass*velocity[i].length_squared()
            if contact_weights[i]>0.:
                var speed:=contact_velocities[i]/contact_weights[i]
                surface_speed=maxf(surface_speed,speed.length())
    peak_speed=0.
    for i in particle_ids:
        var v:Vector3=(position[i]-previous[i])/h
        if not sample_ids.is_empty():
            var n:=contact_normals[i].normalized()
            if not n.is_zero_approx():
                # A correção de penetração não injeta velocidade de rebote.
                var surface:=contact_velocities[i]/maxf(contact_weights[i],.00001)
                var relative:=v-surface
                var outward:=maxf(0.,(velocity[i]-surface).dot(n))
                v=surface+relative.slide(n)*(1.-material.friction)+n*clampf(relative.dot(n),0.,outward)
        else:
            for collider in nearby[i]:
                var p:=project(position[i],collider,particle_thickness[i]+.0002)
                var normal:Vector3=p-position[i]
                if normal.length_squared()>1e-12:
                    normal=normal.normalized()
                    var tangent:=v.slide(normal)
                    var friction:float=material.friction if particle_materials.is_empty() else particle_friction[i]
                    v=v-tangent*friction-normal*minf(v.dot(normal),0.)
        velocity[i]=v if not pins.has(i) else Vector3.ZERO
        peak_speed=maxf(peak_speed,velocity[i].length())
    if not cell_inverse.is_empty():
        var moving_mass:=0.
        for i in velocity.size():
            var mass:=1./maxf(.00001,inverse_mass[i])
            moving_mass+=mass
            kinetic+=mass*velocity[i].length_squared()
        var work:=moving_mass*surface_speed*surface_speed
        if not hold.is_empty():
            var current:=grip_position(hold.ids,hold.weights)
            var last:=Vector3.ZERO
            for i in hold.ids.size():last+=previous[hold.ids[i]]*float(hold.weights[i])
            work+=2.*material.grab_force*current.distance_to(last)
        if kinetic>available+work and kinetic>.000001:
            var scale_:=sqrt((available+work)/kinetic)
            for i in velocity.size():velocity[i]*=scale_
            peak_speed*=scale_
    quiet_steps=quiet_steps+1 if peak_speed<.012 and hold.is_empty() else 0
    sleeping=quiet_steps>120 and targets.is_empty()
# Uma correção em uma partícula pode cruzar uma região inteira da pele no
# tick seguinte. Avança a configuração toda pela mesma fração, antes de
# reconstruir as velocidades. A malha recebe o próprio estado do solver.
func limit_surface_travel(h:float)->void:
    var longest_step_sq:=0.
    for i in particle_ids:
        longest_step_sq=maxf(longest_step_sq,position[i].distance_squared_to(previous[i]))
    var travel_limit:=sample_margin*SURFACE_TRAVEL_RATE*h
    if longest_step_sq<=travel_limit*travel_limit:return
    var progress:=travel_limit/sqrt(longest_step_sq)
    for i in particle_ids:
        position[i]=previous[i].lerp(position[i],progress)

# Resolve o contato no tecido visível, inclusive quando os nós do reticulado
# ficam fora da malha. A correção é distribuída pelos pesos do ponto tocado.
func prepare_contact_masses()->void:
    sample_mass.resize(sample_ids.size())
    for i in sample_ids.size():
        var ids:=sample_ids[i]
        var weights:=sample_weights[i]
        var denominator:=0.
        for k in 4:denominator+=inverse_mass[ids[k]]*weights[k]*weights[k]
        sample_mass[i]=denominator
    stitch_mass.resize(stitches.size())
    for i in stitches.size():
        var stitch:Array=stitches[i]
        var a:Vector4i=stitch[0]
        var wa:Vector4=stitch[1]
        var b:Vector4i=stitch[2]
        var wb:Vector4=stitch[3]
        var denominator:=0.
        for k in 4:denominator+=inverse_mass[a[k]]*wa[k]*wa[k]+inverse_mass[b[k]]*wb[k]*wb[k]
        stitch_mass[i]=denominator

func solve_surface_contacts(swept:bool,h:float,skin_margin:float)->void:
    var skin_shift:=Vector3.ZERO
    var skin_contacts:=0
    var correction_limit:=sample_margin*SURFACE_CORRECTION_LIMIT
    for i in sample_ids.size():
        var candidates:Array=nearby[sample_nearest[i]]
        if candidates.is_empty():continue
        var ids:=sample_ids[i]
        var weights:=sample_weights[i]
        var point:=Vector3.ZERO
        var denom:=sample_mass[i]
        for k in 4:point+=position[ids[k]]*weights[k]
        if denom<.000001:continue
        var old:=Vector3.ZERO
        if swept:old=previous[ids.x]*weights.x+previous[ids.y]*weights.y+previous[ids.z]*weights.z+previous[ids.w]*weights.w
        for collider in candidates:
            var correction:=Vector3.ZERO
            if collider.kind=="skin":
                if not swept and not AABB(contact_bounds[collider.role]).has_point(point):continue
                if skin_planes:
                    correction = BodyEnvelope.garment_contact(point, old, collider, skin_margin, swept, skin_planes) - point
                else:
                    correction = BodyEnvelope.contact(point, old, collider, skin_margin, swept) - point
            else:correction=project(point,collider,material.thickness)-point
            if correction.length_squared()<1.e-12:continue
            contacts+=1
            # Limita a correção distribuída para preservar a vizinhança do contato.
            correction=correction.limit_length(correction_limit)
            if collider.kind=="skin":
                skin_shift+=correction
                skin_contacts+=1
            point+=correction
            var normal:=correction.normalized()
            var surface_velocity:=Vector3.ZERO
            if collider.kind=="skin":
                var local:Vector3=collider.inverse*point
                surface_velocity=(point-Vector3(collider.previous_frame*local))/h
            for k in 4:
                position[ids[k]]+=correction*(inverse_mass[ids[k]]*weights[k]/denom)
                contact_normals[ids[k]]+=normal*weights[k]
                contact_velocities[ids[k]]+=surface_velocity*weights[k]
                contact_weights[ids[k]]+=weights[k]
    if skin_contacts>0:
        # Deslocamento comum das amostras que tocam a pele. Vetores opostos se
        # cancelam. A translação conserva arestas e costuras do reticulado.
        var shift:Vector3=(skin_shift*(SKIN_TRANSLATION_GAIN/float(skin_contacts))).limit_length(correction_limit)
        for i in particle_ids:position[i]+=shift

# Um nó do reticulado pode ficar abaixo do piso enquanto a superfície está acima.
# A menor distância baricêntrica em cada tetraedro usa todos os vértices de desenho.
func solve_surface_plane(plane:Dictionary)->void:
    var normal:Vector3=plane.normal
    plane_distances.resize(position.size())
    for i in position.size():
        plane_distances[i]=(position[i]-Vector3(plane.center)).dot(normal)-material.thickness
    var deepest:=0.
    for ids:Vector4i in surface_weights:
        var distances:=Vector4(plane_distances[ids.x],plane_distances[ids.y],plane_distances[ids.z],plane_distances[ids.w])
        if distances[distances.min_axis_index()]>=0.:continue
        for weights:Vector4 in surface_weights[ids]:
            deepest=maxf(deepest,-distances.dot(weights))
    if deepest<=.00005:return

    # Compartilha parte da correção no reticulado inteiro antes da projeção
    # local. A malha preserva as costuras quando poucos vértices tocam o piso.
    var shift:=deepest*FLOOR_TRANSLATION_SHARE
    for i in position.size():
        position[i]+=normal*shift
        plane_distances[i]+=shift
    for ids:Vector4i in surface_weights:
        var d:=Vector4(plane_distances[ids.x],plane_distances[ids.y],plane_distances[ids.z],plane_distances[ids.w])
        if d[d.min_axis_index()]>=0.:continue
        for w:Vector4 in surface_weights[ids]:
            var depth:=-d.dot(w)
            if depth<=.00005:continue
            var denom:=0.
            for k in 4:denom+=inverse_mass[ids[k]]*w[k]*w[k]
            if denom<=.000001:continue
            for k in 4:
                var delta:=depth*inverse_mass[ids[k]]*w[k]/denom
                position[ids[k]]+=normal*delta
                plane_distances[ids[k]]+=delta
                d[k]+=delta
                contact_normals[ids[k]]+=normal*w[k]
                contact_weights[ids[k]]+=w[k]

# Continuidade do tecido nos limites dos reticulados de cada perna.
func solve_stitches()->void:
    for i in stitches.size():
        var stitch:Array=stitches[i]
        var a:Vector4i=stitch[0]
        var wa:Vector4=stitch[1]
        var b:Vector4i=stitch[2]
        var wb:Vector4=stitch[3]
        var rel:=Vector3.ZERO
        var denom:=stitch_mass[i]
        for k in 4:rel+=position[a[k]]*wa[k]-position[b[k]]*wb[k]
        var length_:=rel.length()
        if length_<.000001 or denom<.000001:continue
        var corr:=rel*((length_-float(stitch[4]))/(length_*denom))
        for k in 4:
            position[a[k]]-=corr*(wa[k]*inverse_mass[a[k]])
            position[b[k]]+=corr*(wb[k]*inverse_mass[b[k]])

# Limita deformações locais excessivas com uma rotação própria por célula.
# O centro de massa é conservado e células adjacentes podem dobrar entre si.
func restrain_shape()->void:
    if cell_rotation.size()!=cell_inverse.size():
        cell_rotation.resize(cell_inverse.size())
        cell_rotation.fill(Basis.IDENTITY)
        shape_rest_centers.resize(cell_inverse.size())
        for j in volume_cells.size():
            var t:=volume_cells[j]
            shape_rest_centers[j]=(rest[t.x]+rest[t.y]+rest[t.z]+rest[t.w])*.25
    for j in cell_inverse.size():
        var t:=volume_cells[j]
        var a:=position[t.x]
        var frame:=Basis(position[t.y]-a,position[t.z]-a,position[t.w]-a)*cell_inverse[j]
        var strain:=frame.transposed()*frame
        var determinant:=frame.determinant()
        if strain.x.distance_squared_to(Vector3.RIGHT)<.01 and strain.y.distance_squared_to(Vector3.UP)<.01 and strain.z.distance_squared_to(Vector3.BACK)<.01 and determinant>0.:continue
        var rot:=cell_rotation[j]
        if determinant>.06:
            # Projeção polar com continuidade de orientação no impacto.
            var inv:=frame.inverse().transposed()
            rot=Basis(frame.x+inv.x,frame.y+inv.y,frame.z+inv.z).orthonormalized()
            cell_rotation[j]=rot
        var center:=(a+position[t.y]+position[t.z]+position[t.w])*.25
        var rest_center:=shape_rest_centers[j]
        for k in 4:
            var target:=center+rot*(rest[t[k]]-rest_center)
            position[t[k]]=position[t[k]].lerp(target,.82)

func solve_volumes()->void:
    for j in volume_cells.size():
        var t:=volume_cells[j]
        var a:=position[t.x]
        var b:=position[t.y]-a
        var c:=position[t.z]-a
        var d:=position[t.w]-a
        var rest_v:=rest_volumes[j]
        var gb:=c.cross(d)
        var volume:=b.dot(gb)
        var residual:=volume-rest_v*clampf(volume/rest_v,.68,1.20)
        if absf(residual)<.0000001:continue
        var gc:=d.cross(b)
        var gd:=b.cross(c)
        var ga:=-(gb+gc+gd)
        var denom:=ga.length_squared()+gb.length_squared()+gc.length_squared()+gd.length_squared()
        var lambda:=-residual/maxf(denom,.000000001)
        position[t.x]+=ga*lambda
        position[t.y]+=gb*lambda
        position[t.z]+=gc*lambda
        position[t.w]+=gd*lambda

func separate_folds()->void:
    if self_distance<=0.:return
    constraint_bins.clear()
    bin_next.resize(position.size())
    bin_next.fill(-1)
    var separation_sq:=self_distance*self_distance
    for i in position.size():
        var cell:=Vector3i((position[i]/self_distance).floor())
        for x in range(-1,2):
            for y in range(-1,2):
                for z in range(-1,2):
                    var bucket:=cell+Vector3i(x,y,z)
                    var chain:Vector2i=constraint_bins.get(bucket,Vector2i(-1,-1))
                    var j:=chain.x
                    while j>=0:
                        var delta:=position[i]-position[j]
                        var squared:=delta.length_squared()
                        if squared<separation_sq and squared>=1.e-12 and not edge_keys.has(Vector3i(j,i,0)) and rest[j].distance_squared_to(rest[i])>=separation_sq:
                            var d:=sqrt(squared)
                            var correction:=delta*(.5*(self_distance-d)/d)
                            position[i]+=correction
                            position[j]-=correction
                        j=bin_next[j]
        var own:Vector2i=constraint_bins.get(cell,Vector2i(i,-1))
        if own.y>=0:bin_next[own.y]=i
        constraint_bins[cell]=Vector2i(own.x,i)

func solve_hold(h:float)->void:
    var ids:PackedInt32Array=hold.ids
    var weights:PackedFloat32Array=hold.weights
    var current:=grip_position(ids,weights)
    var weight:=0.
    for j in ids.size():weight+=inverse_mass[ids[j]]*weights[j]*weights[j]
    var alpha:=.0003/(h*h)
    var delta:Vector3=(Vector3(hold.goal)-current-alpha*Vector3(hold.lambda))/(weight+alpha)
    var next:Vector3=(Vector3(hold.lambda)+delta).limit_length(material.grab_force*h*h)
    delta=next-Vector3(hold.lambda);hold.lambda=next
    for j in ids.size():
        position[ids[j]]+=delta*inverse_mass[ids[j]]*weights[j]
static func project(p:Vector3,c:Dictionary,thickness:float)->Vector3:
    if c.kind=="skin":return BodyEnvelope.contact(p,p,c,thickness,false)
    if c.kind=="plane":
        var signed:float=(p-Vector3(c.center)).dot(c.normal)
        return p+Vector3(c.normal)*maxf(0.,thickness-signed)
    if p.distance_squared_to(c.center)>float(c.radius)*float(c.radius):return p
    var local:Vector3=c.inverse*p
    var projected:=local
    if c.kind=="sphere" or c.kind=="capsule":
        var center:=Vector3.ZERO
        if c.kind=="capsule":center.y=clampf(local.y,-c.half,c.half)
        var delta:=local-center
        if delta.length()<float(c.r)+thickness:
            projected=center+(delta.normalized() if delta.length()>.000001 else Vector3.FORWARD)*(float(c.r)+thickness)
    else:
        var half:Vector3=c.half+Vector3.ONE*thickness
        if absf(local.x)<half.x and absf(local.y)<half.y and absf(local.z)<half.z:
            var depth:=half-local.abs();var axis:=depth.min_axis_index()
            projected[axis]=(1. if local[axis]>=0 else -1.)*half[axis]
    return p if projected==local else c.transform*projected
func max_strain()->float:
    var maximum:=0.
    for e in edges:
        if e[3] or e[2]<.000001:continue
        var length_:float=targets[e[0]].distance_to(targets[e[1]]) if not targets.is_empty() else e[2]
        maximum=maxf(maximum,position[e[0]].distance_to(position[e[1]])/maxf(length_,.000001)-1.)
    return maximum
