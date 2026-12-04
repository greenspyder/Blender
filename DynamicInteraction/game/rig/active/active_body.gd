extends Node3D
const Muscle=preload("res://rig/active/muscle_profile.gd")
const Segment=preload("res://rig/active/segment.gd")
var settings:Muscle
var profile:Resource
var reference:Skeleton3D
var skin:Skeleton3D
var ids:Dictionary
var bodies:Dictionary={}
var offsets:Dictionary={}
var inverse_offsets:Dictionary={}
var groups:Dictionary={}
var joints:Dictionary={}
var gain:Dictionary={}
var support_response:=preload("res://rig/active/support_response.gd").new()
var postural_hold:=preload("res://rig/active/postural_hold.gd").new()
var adaptive_stance:=false
var floor_pose:=false
var held_roles:Dictionary={}
var accommodating_legs:Dictionary={}
var local_strength:Dictionary={}
var applied_force:Dictionary={}
var applied_torque:Dictionary={}
var targets:Dictionary={}
var state:=1
var com:=Vector3.ZERO
var rms:=0.
var max_gap:=0.
var active_support:Array=[]
var leg:float
var gravity:float
var recovery_phase:=1.
## Fração da força linear ainda admitida pelo chão. Desce devagar para um
## micro-salto da sola não cortar o tronco no mesmo quadro.
var support_scale:=1.
## Estação em pé ou sentada que precisa da mola mesmo se um pé soltar.
var hold_stance:=false
## Cadeira e frontal baixa pedem flexão de joelho no eixo da dobradiça.
## O reforço genérico de 0,16 não dobra esse eixo; um ganho alto fora dele estica o joelho.
var fold_knees:=false

func build(output:Skeleton3D,reference_:Skeleton3D,character:Resource,muscles:Muscle,length_:float)->void:
 skin=output
 reference=reference_
 profile=character
 settings=muscles
 ids=profile.resolve(skin)
 leg=length_
 gravity=ProjectSettings.get_setting("physics/3d/default_gravity")
 for segment in profile.MASS_SEGMENTS:
  make_segment(segment)
 for role in bodies:
  if profile.PARENTS.has(role):make_joint(role)

func rest(role:String)->Transform3D:
 return skin.global_transform*skin.get_bone_global_rest(ids[role])

func make_segment(segment:Array)->void:
 var role:String=segment[0]
 var kind:String=segment[2]
 var frame:=rest(role)
 var tip:=rest(segment[1]).origin
 var span:=frame.origin.distance_to(tip)
 var center:Vector3=(frame.origin+tip)*0.5
 var rotation:=Basis.IDENTITY
 var shape:Shape3D
 if profile.collider_boxes.has(role):
  var box:=BoxShape3D.new()
  box.size=Vector3(profile.collider_boxes[role])*leg
  center=frame.origin
  span=box.size.length()
  shape=box
 elif kind=="foot":
  var box:=BoxShape3D.new()
  var sole:Vector3=frame*profile.sole_for(role.get_slice("_",1))
  var height:=maxf(absf(sole.y-frame.origin.y),leg*0.035)
  box.size=Vector3(profile.sole_half_width*leg*2,height,profile.sole_half_length*leg*2)
  center=sole+Vector3.UP*height*0.5
  span=box.size.length()
  shape=box
 elif span<leg*0.001:
  var ball:=SphereShape3D.new()
  ball.radius=leg*settings.radius_factor[kind]
  if kind=="head":center+=Vector3.UP*ball.radius*0.5
  span=ball.radius*2
  shape=ball
 else:
  var capsule:=CapsuleShape3D.new()
  capsule.radius=minf(span*settings.radius_factor[kind],span*0.49)
  capsule.height=span
  rotation=Basis(Quaternion(Vector3.UP,(tip-frame.origin).normalized()))
  shape=capsule
 var body:=Segment.new()
 body.name=role
 body.mass=profile.segment_mass(kind)
 body.collision_layer=settings.segment_layer
 body.collision_mask=profile.ground_mask | settings.segment_layer
 body.ground_mask=profile.ground_mask
 body.max_contacts_reported=8
 body.can_sleep=false
 body.continuous_cd=kind in ["foot","head","hand","forearm","shin"]
 body.linear_damp=settings.linear_drag
 body.angular_damp=settings.angular_drag
 var collider:=CollisionShape3D.new()
 collider.shape=shape
 collider.basis=rotation
 body.add_child(collider)
 add_child(body)
 body.global_position=center
 bodies[role]=body
 offsets[role]=frame.affine_inverse()*body.global_transform
 inverse_offsets[role]=Transform3D(offsets[role]).affine_inverse()
 groups[role]=settings.group(role)
 gain[role]=settings.state_strength[state]
 local_strength[role]=1.

func make_joint(role:String)->void:
 var parent:RigidBody3D=bodies[profile.PARENTS[role]]
 var child:RigidBody3D=bodies[role]
 var hinge:=role.begins_with("shin_")
 var joint:Joint3D=HingeJoint3D.new() if hinge else Generic6DOFJoint3D.new()
 joint.name="Joint_"+role
 add_child(joint)
 joint.global_transform=Transform3D(Basis.from_euler(Vector3(settings.joint_axes_degrees.get(role,Vector3.ZERO))*PI/180.),rest(role).origin)
 if hinge:
  # Godot Physics gira a dobradiça no Z do nó, não no X (`m_rbAFrame` assume Z).
  # O yaw de 90° leva esse Z a +X, o eixo lateral dos dois esqueletos medidos
  # (osso X da Rosé, osso Z da BUBUROSTO). Sem ele o Z fica no eixo do mundo
  # e o joelho dobra de lado: a pelve da Rosé cai de ~0,96 m para ~0,68 m
  # enquanto o torque é aplicado no X, que está travado.
  joint.rotate_object_local(Vector3.UP,PI/2.)
  if joint.global_basis.z.dot(Vector3.RIGHT)<0.:
   joint.rotate_object_local(Vector3.UP,PI)
 var axis_world:Vector3=joint.global_basis.z
 if role.begins_with("thigh_"):
  # O 6DOF do quadril não gira num Z privilegiado. O eixo lateral é o do
  # osso mais alinhado a +X, medido no repouso de cada esqueleto.
  axis_world=_lateral_axis(role)
 joint.set_meta("axis_in_parent",parent.global_basis.inverse()*axis_world)
 joint.node_a=joint.get_path_to(parent)
 joint.node_b=joint.get_path_to(child)
 joint.exclude_nodes_from_collision=true
 joints[role]=joint
 update_limits(role)

func _lateral_axis(role:String)->Vector3:
 var basis_:=rest(role).basis
 var best:Vector3=basis_.x
 var score:=absf(best.dot(Vector3.RIGHT))
 for column in [basis_.y,basis_.z]:
  var next:float=absf(column.dot(Vector3.RIGHT))
  if next>score:
   best=column
   score=next
 if best.dot(Vector3.RIGHT)<0.:best=-best
 if best.length_squared()<0.0001:return Vector3.RIGHT
 return best.normalized()

func update_limits(role:String)->void:
 var bounds:=settings.bounds(role,profile)
 if joints[role] is HingeJoint3D:
  var hinge:HingeJoint3D=joints[role]
  hinge.set_flag(HingeJoint3D.FLAG_USE_LIMIT,true)
  # O ângulo da dobradiça cresce para o lado oposto ao do perfil: com o Z do
  # nó em +X, a janela direta (+116°) é hiperextensão e o joelho não dobra
  # para a cadeira. A janela negada deixa 4° para trás e 116° de flexão.
  hinge.set_param(HingeJoint3D.PARAM_LIMIT_LOWER,deg_to_rad(-bounds[1].x))
  hinge.set_param(HingeJoint3D.PARAM_LIMIT_UPPER,deg_to_rad(-bounds[0].x))
  return
 for i in 3:
  var axis:String=["x","y","z"][i]
  var joint:Generic6DOFJoint3D=joints[role]
  joint.set("linear_limit_"+axis+"/enabled",true)
  joint.set("angular_limit_"+axis+"/enabled",true)
  if ProjectSettings.get_setting("physics/3d/physics_engine","DEFAULT")!="Jolt Physics":
   joint.set("angular_limit_"+axis+"/erp",0.12)
  joint.set("angular_limit_"+axis+"/restitution",0.)
  # A junta mede o corpo A em relação ao B; o perfil mede o filho em relação ao pai.
  joint.set("angular_limit_"+axis+"/lower_angle",deg_to_rad(-bounds[1][i]))
  joint.set("angular_limit_"+axis+"/upper_angle",deg_to_rad(-bounds[0][i]))

func select_state(next:int)->void:
 if next==4 and state!=4:recovery_phase=0.
 state=next

func measure()->void:
 com=Vector3.ZERO
 active_support.clear()
 for role in bodies:
  var b:Segment=bodies[role]
  com+=b.global_position*b.mass
  if b.grounded:active_support.append(role)
 com/=profile.mass_kg

func drive(dt:float,stance:Dictionary,support_fraction:float=1.,reference_strength:float=1.)->void:
 measure()
 support_response.advance(self,dt,adaptive_stance and state in [0,1,4],adaptive_stance and state in [0,1] and not hold_stance)
 recovery_phase=move_toward(recovery_phase,1.,dt*0.65)
 var error_sq:=0.
 for role in bodies:
  targets[role]=reference.global_transform*reference.get_bone_global_pose(ids[role])*Transform3D(offsets[role])
 # Assistência de reação do solo, limitada pela capacidade dos contatos reais.
 var reaction:=Vector3.ZERO
 var forces:Dictionary={}
 var support_capacity:=0.
 var held_in_air:=active_support.is_empty() and (held_roles.has("chest") or held_roles.has("lumbar") or held_roles.has("pelvis"))
 for role in bodies:
  var b:Segment=bodies[role]
  var g:int=groups[role]
  var influence:=1.
  if held_roles.has(role):influence=.38
  elif held_roles.has(profile.PARENTS.get(role,"")):influence=.68
  else:
   for held in held_roles:
    if profile.PARENTS.get(held,"")==role:
     influence=.78
     break
  if accommodating_legs.has(role):influence=minf(influence,float(accommodating_legs[role]))
  local_strength[role]=move_toward(local_strength[role],influence,dt*(4.5 if influence<local_strength[role] else 2.5))
  var strength:float=settings.state_strength[state]*reference_strength*float(local_strength[role])
  if state==4:strength*=smoothstep(0.,1.,recovery_phase)
  gain[role]=move_toward(gain[role],strength,dt*settings.recovery_speed[g])
  var authority:=clampf(gain[role],0.,1.)
  if role in active_support:support_capacity+=settings.max_force[g]*authority
  var target:Transform3D=targets[role]
  var delta:=target.origin-b.global_position
  error_sq+=delta.length_squared()
  var k:float=settings.stiffness[g]*gain[role]
  var d:float=2.*sqrt(k)*settings.damping[g]
  var f:=Vector3.ZERO
  var suspended:=active_support.is_empty()
  # A mola de pose continua durante um intervalo curto sem contato. A escala
  # abaixo a leva a zero se o chão não volta. A mão que segura o tronco não
  # recebe essa mola: o grip é o apoio.
  if not suspended or (support_scale>0.02 and not held_in_air):
   f=(delta*k-b.linear_velocity*d+Vector3.UP*gravity*settings.weight_assist*minf(gain[role],1.))*b.mass
   if not floor_pose and role.begins_with("foot_") and not stance.has(role.right(1)):
    var side:String=role.right(1)
    var swing_mass:float=b.mass+bodies["shin_"+side].mass+0.5*bodies["thigh_"+side].mass
    f=(delta*k-b.linear_velocity*d+Vector3.UP*gravity*minf(gain[role],1.))*swing_mass
   f=f.limit_length(settings.max_force[g]*authority)
  if floor_pose and b.grounded:
   var normal:=b.support_normal
   f-=normal*minf(0.,f.dot(normal))
  forces[role]=f
  reaction+=f
  var target_basis:=target.basis.orthonormalized()
  if role=="pelvis" and not floor_pose:
   var bounds:=settings.bounds(role,profile)
   target_basis=Basis.from_euler(target_basis.get_euler().clamp(Vector3(bounds[0])*PI/180.,Vector3(bounds[1])*PI/180.))
  var rel:=target_basis*b.global_basis.inverse()
  var spin:=b.angular_velocity
  var parent:RigidBody3D=bodies.get(profile.PARENTS.get(role,""))
  if parent!=null:
   var parent_goal:Transform3D=targets[profile.PARENTS[role]]
   rel=parent.global_basis*parent_goal.basis.orthonormalized().inverse()*rel
   spin-=parent.angular_velocity
   if role=="head" and active_support.is_empty():
    # Sem o chão o pescoço continua ativo, mas o tom sobe devagar.
    var upright_error:=target_basis*b.global_basis.inverse()
    var share:float=postural_hold.air_share(role)
    rel=rel.orthonormalized().slerp(upright_error.orthonormalized(),share)
    spin+=parent.angular_velocity*share
  var q:=rel.orthonormalized().get_rotation_quaternion()
  if q.w<0.:q=-q
  var axis:=Vector3(q.x,q.y,q.z)
  var rot:=axis.normalized()*2.*atan2(axis.length(),q.w)
  var inverse_inertia:=b.get_inverse_inertia_tensor()
  if parent!=null:
   var other:=parent.get_inverse_inertia_tensor()
   inverse_inertia=Basis(inverse_inertia.x+other.x,inverse_inertia.y+other.y,inverse_inertia.z+other.z)
  var torque:=Vector3.ZERO
  if absf(inverse_inertia.determinant())>0.000001:
   torque=inverse_inertia.inverse()*((rot*k-spin*d)/(1.+d*dt+k*dt*dt))
   torque=torque.limit_length(settings.max_torque[g]*authority)
  if parent!=null and held_in_air:
   var lever:Vector3=b.global_position-physical_pose(role).origin
   torque+=lever.cross(Vector3.UP*gravity*b.mass)*authority
   if role=="head":
    var gaze:Quaternion=(target_basis*b.global_basis.inverse()).orthonormalized().get_rotation_quaternion()
    if gaze.w<0.:gaze=-gaze
    var turn:=Vector3(gaze.x,gaze.y,gaze.z)
    var effort:Vector3=turn.normalized()*2.*atan2(turn.length(),gaze.w)-b.angular_velocity*.15
    torque+=effort*settings.max_torque[g]*authority
   torque=torque.limit_length(settings.max_torque[g]*authority)
  if not floor_pose and (role.begins_with("shin_") or role.begins_with("thigh_")):
   # Parcela curta no mesmo erro da mola. 0,55 do teto esticava o joelho e
   # a pelve livre da BUBUROSTO andava ~0,18 m sem ela. 0,16 segura o ciclo
   # de olhar sem travar a flexão da cadeira.
   var leg_share:=clampf(rot.length()/1.2,0.,1.)
   torque=(torque+rot.limit_length(1.)*settings.max_torque[g]*authority*0.16*leg_share).limit_length(settings.max_torque[g]*authority)
  if parent!=null and (role.begins_with("shin_") or role.begins_with("thigh_")) and joints[role].has_meta("axis_in_parent"):
   # Godot Physics gira a dobradiça no Z do nó. `axis_in_parent` guarda esse Z
   # (ou o eixo lateral do quadril). Na cadeira o reforço entra só nesse eixo.
   # Reservar o teto à extensão (0,50/0,28, ou o teto inteiro) esticava o joelho
   # ou piorava o olhar; ficou só o reforço de flexão que a Fase 2 já tinha.
   var hinge_axis:Vector3=parent.global_basis*joints[role].get_meta("axis_in_parent")
   if hinge_axis.length_squared()>0.0001:
    hinge_axis=hinge_axis.normalized()
    var flex_error:float=rot.dot(hinge_axis)
    if not floor_pose and fold_knees and flex_error>0.25:
     var bend:float=clampf((flex_error-0.25)/0.9,0.,1.)
     torque=(torque+hinge_axis*settings.max_torque[g]*authority*0.50*bend).limit_length(settings.max_torque[g]*authority)
    elif floor_pose and absf(flex_error)>0.20:
     # No chão a perna dobrada segura a pelve perto de 0,35 m. Só o eixo
     # livre, no máximo 0,22 do teto. 0,36 derrubava o bruços vindo de pé.
     # O assistente só segura o joelho com o tronco deitado (D1/R2): com
     # o tronco ainda em pé ele empurra a pelve para cima e dobra o corpo
     # em vez de deixar o joelho acompanhar a descida.
     var trunk_up:float=maxf(bodies["pelvis"].global_basis.y.dot(Vector3.UP),bodies["chest"].global_basis.y.dot(Vector3.UP))
     if trunk_up<0.70:
      var hold:float=clampf((absf(flex_error)-0.20)/0.8,0.,1.)
      torque=(torque+hinge_axis*signf(flex_error)*settings.max_torque[g]*authority*0.22*hold).limit_length(settings.max_torque[g]*authority)
  if role in ["head","chest","lumbar"]:
   var gap:Vector3=b.global_basis.y.cross(target_basis.y)
   var extra:Vector3=postural_hold.effort(role,gap,b.angular_velocity,settings.max_torque[g]*authority,dt)
   torque=(torque+extra).limit_length(settings.max_torque[g]*authority)
  if parent!=null:parent.apply_torque(-torque)
  elif active_support.is_empty():torque=Vector3.ZERO
  if floor_pose and not active_support.is_empty() and role in ["pelvis","chest","lumbar"]:
   # O contato permite um momento externo. Limite pela carga, braço de
   # alavanca corporal e orçamento do grupo; os pares articulares permanecem internos.
   var world_error:Quaternion=(target_basis*b.global_basis.inverse()).orthonormalized().get_rotation_quaternion()
   if world_error.w<0.:world_error=-world_error
   var direction:=Vector3(world_error.x,world_error.y,world_error.z)
   var angle:=2.*atan2(direction.length(),world_error.w)
   var moment:float=minf(settings.max_torque[g],b.mass*gravity*leg)
   # 2,4 com amortecimento 0,34 passava do alvo: o tronco ia a −0,31 e a
   # pelve subia para ~0,31 m, depois voltava. 0,85 segura o deitar em volta
   # da referência sem aumentar o teto.
   var effort:Vector3=(direction.normalized()*angle*2.4-b.angular_velocity*.85)*moment*authority
   torque=(torque+effort).limit_length(settings.max_torque[g]*authority)
  if parent==null:torque*=support_response.traction
  b.apply_torque(torque)
  applied_torque[role]=torque
 var raw_support:=0.
 if support_capacity>0. and reaction.length()>0.0001:
  raw_support=minf(1.,support_capacity/reaction.length())
 elif not active_support.is_empty():
  raw_support=1.
 # Deitar tira os pés do chão de propósito. Sem este piso a mola cai a zero
 # no meio do giro e o corpo desaba antes de alcançar a referência no chão.
 if floor_pose:raw_support=maxf(raw_support,.82)
 var support_rate:=6.5 if raw_support>support_scale else 4.5
 support_scale=move_toward(support_scale,raw_support,dt*support_rate)
 var factor:=support_scale
 for role in bodies:
  var f:=Vector3(forces[role])*factor*support_fraction*support_response.traction
  bodies[role].apply_central_force(f)
  applied_force[role]=f
 rms=sqrt(error_sq/bodies.size())

# Entrada comum ao toque e a futuros efetuadores. A posição é local ao segmento.
func apply_grip(role:String,local_point:Vector3,goal:Vector3,dt:float)->Dictionary:
 var body:RigidBody3D=bodies.get(role)
 if body==null or dt<=0.:return {}
 var group:int=groups[role]
 var arm:=body.global_basis*local_point
 var velocity:=body.linear_velocity+body.angular_velocity.cross(arm)
 var k:float=settings.stiffness[group]
 var d:float=2.*sqrt(k)*settings.damping[group]
 var acceleration:=((goal-body.global_position-arm)*k-velocity*d)/(1.+dt*d)
 var force:Vector3=(acceleration*profile.mass_kg).limit_length(settings.max_force[group])
 var torque:=arm.cross(force)
 if role in ["chest","lumbar","pelvis"] and targets.has(role):
  # A mão que sustenta o tronco também transmite um momento de reação limitado.
  # O peso apoiado na mão controla a transição entre tração pontual e sustentação.
  var weight_share:=smoothstep(.35,.92,force.y/(profile.mass_kg*gravity))
  var grip_authority:float=weight_share*minf(1.,settings.state_strength[state])
  var goal_basis:Basis=targets[role].basis.orthonormalized()
  var error:Quaternion=(goal_basis*body.global_basis.inverse()).orthonormalized().get_rotation_quaternion()
  if error.w<0.:error=-error
  var direction:=Vector3(error.x,error.y,error.z)
  var turn:=direction.normalized()*2.*atan2(direction.length(),error.w)
  var restoring:Vector3=(turn*1.5-body.angular_velocity*.30)*settings.max_torque[group]
  torque=torque.lerp(restoring.limit_length(settings.max_torque[group]),grip_authority)
 torque=torque.limit_length(settings.max_torque[group])
 body.apply_central_force(force)
 body.apply_torque(torque)
 return {"force":force,"torque":torque}

func support_outline(seat:StaticBody3D,load_bearing_only:bool)->PackedVector2Array:
 var points:=PackedVector2Array()
 for role in active_support:
  var body:Segment=bodies[role]
  if role.begins_with("foot_"):
   var collider:CollisionShape3D=body.get_child(0)
   var box:BoxShape3D=collider.shape
   for x in [-.5,.5]:
    for z in [-.5,.5]:
     var corner:=collider.to_global(box.size*Vector3(x,-.5,z))
     points.append(Vector2(corner.x,corner.z))
  elif role=="pelvis" and seat!=null and seat.visible and body.support_body==seat:
   var support:=Vector2(body.support_point.x,body.support_point.z)
   for x in [-1.,1.]:
    for z in [-1.,1.]:points.append(support+Vector2(.13*x,.10*z)*leg)
  elif load_bearing_only and floor_pose and role.begins_with("shin_"):
   # De bruços com apoio nos joelhos (D1/R2): a canela/joelho no chão é
   # apoio efetivo, não só contato — entra no casco de apoio.
   points.append(Vector2(body.support_point.x,body.support_point.z))
  elif not load_bearing_only:points.append(Vector2(body.support_point.x,body.support_point.z))
 return points

func physical_pose(role:String)->Transform3D:
 return bodies[role].global_transform*Transform3D(inverse_offsets[role])

func present()->void:
 # Conserva os comprimentos de repouso. A única translação escrita é a da raiz.
 max_gap=0.
 var world_to_skin:=skin.global_transform.affine_inverse()
 for segment in profile.MASS_SEGMENTS:
  var role:String=segment[0]
  var id:int=ids[role]
  var physical:=physical_pose(role)
  var target:=world_to_skin*physical
  var parent:=skin.get_bone_parent(id)
  if parent>=0:target=skin.get_bone_global_pose(parent).affine_inverse()*target
  skin.set_bone_pose_rotation(id,target.basis.orthonormalized().get_rotation_quaternion())
  if role=="pelvis":skin.set_bone_pose_position(id,target.origin)
  max_gap=maxf(max_gap,physical.origin.distance_to(skin.to_global(skin.get_bone_global_pose(id).origin)))

## Ajusta o volume físico ao bind apresentado usando amostras de pele do perfil.
## Mantém os rigid bodies, máscaras e limites existentes.
func fit_skin_contact(volumes: Array) -> void:
 for volume: Dictionary in volumes:
  var role: String = volume.role
  if role.begins_with("foot_"):continue
  var collider: CollisionShape3D = bodies[role].get_child(0)
  var to_shape := collider.global_transform.affine_inverse()
  var points := PackedVector3Array()
  for point: Vector3 in volume.rigid_points:
   points.append(to_shape * point)
  if points.size()<8:continue
  var fitted := ConvexPolygonShape3D.new()
  fitted.points = points
  fitted.margin = leg * .002
  collider.shape = fitted

## Extremo do volume na direção oposta à normal no mundo.
static func support_coordinate(shape: Shape3D, frame: Transform3D, normal: Vector3) -> float:
 var local := frame.basis.transposed() * normal
 var origin := normal.dot(frame.origin)
 if shape is ConvexPolygonShape3D:
  var lowest := INF
  for point: Vector3 in shape.points:
   lowest = minf(lowest,local.dot(point))
  return origin+lowest
 if shape is CapsuleShape3D:
  return origin-shape.radius*local.length()-absf(local.y)*(shape.height*.5-shape.radius)
 if shape is BoxShape3D:
  return origin-local.abs().dot(shape.size)*.5
 if shape is SphereShape3D:
  return origin-shape.radius*local.length()
 return origin
