extends Node3D
const Muscle=preload("res://rig/active/muscle_profile.gd")
const Segment=preload("res://rig/active/segment.gd")
var settings:Muscle
var profile:Resource
var reference:Skeleton3D
var skin:Skeleton3D
var ids:Dictionary
## Ossos opcionais do pescoço no esqueleto visual ([pescoço, pescoço alto]),
## -1 quando o perfil não os tem. Resolvidos no `build()`.
var neck_ids:=PackedInt32Array([-1,-1])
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
## P1 (porte S2): feedforward de carga por perna (compensacao de
## gravidade, `mannequin.gd:1021-1101`). Torque estatico igual e oposto
## nos dois corpos da junta, ganho 1,0, teto `settings.max_torque`.
## Sem forca vertical na pelve nas poses de chao assentadas (o
## `weight_assist` some com `floor_load_ramp` em `drive()`). Os
## torques sao vetores no espaco do mundo, calculados a partir das
## posicoes/massas atuais — nao ha eixo de rig para espelhar (o flip
## +Z da R2 era da referencia de prone, nao do momento gravitacional).
## O ganho 1,0 foi medido a 60 Hz no sandbox; aqui o `drive()` roda
## por passo de fisica e o torque e por passo, nao por segundo — nao
## ha fator dt no feedforward. O ramo de joelho de chao foi
## REMOVIDO em port-31 e RELIGADO em 1x em port-47: a quebra
## medida com ele (joelho -3 graus em low_front->prone) era o
## artefato da chamada 16x por quadro. A carga passa pela rampa
## (o `weight_assist` some) E pelo torque no joelho (0,6–5,6 N.m
## assentado).
const GRAVITY_COMP_GAIN:=1.0
const GRAVITY_COMP_COP_MARGIN:=0.01
const GRAVITY_COMP_COP_LATERAL:=0.5
const GRAVITY_COMP_CONTACT:=0.05
const GRAVITY_COMP_SHIN_CONTACT:=0.10
## Hibrido (ciclo 6, incremento 1): fatores da mola ANGULAR, so com
## profile.gravity_comp_erect. Tronco historico (lombar 6, peito 192,
## cabeca 6, superior 10): sem eles o tracking era 19,39 graus; com
## eles + feed-forward ereto, 3,06 graus. Re-derivado 2026-12-12
## sobre 919403e (sonda probe_hybrid, base): o "superior" cobre a
## cadeia do braco e da perna a x24 e o pe a x48 -- so tronco+upper
## assentava antebraco/palma a 4,9 graus (s=1) e a perna colapsava a
## 21 graus a s=0,6. Resultado: max 2,73 graus (s=1), 7,44 (s=0,6).
## So a mola angular escala (k_ang = k*fator, d_ang = 2*sqrt(k_ang)*damping); a mola
## linear (posicao da origem) fica intacta -- e ela, nao esta, que
## limita o empurrao (1,36 cm vs 3 cm, insensivel ao fator do peito
## x24..x192; investigacao do incremento 2). Flag desligado = fator 1
## para todos os papeis (comportamento atual byte a byte no calculo).
const TRUNK_SPRING_FACTORS:={"lumbar":6.,"chest":192.,"head":6.,"upper_l":24.,"upper_r":24.,"fore_l":24.,"fore_r":24.,"palm_l":24.,"palm_r":24.,"thigh_l":24.,"thigh_r":24.,"shin_l":24.,"shin_r":24.,"foot_l":48.,"foot_r":48.}
## Telemetria do ultimo `drive()`: torque aplicado por papel e se o
## teto cortou. Nao entra em `applied_torque` (o `postural_memory`
## usa aquele dicionario como medidor de saturacao da mola).
var gravity_comp_torque:Dictionary={}
var gravity_comp_capped:Dictionary={}
## P1: rampa de carga no chao. O `weight_assist` so some com o corpo
## assentado e deitado: desligar no meio da descida (canela cruzando
## 0,10 m com o corpo ainda em movimento) destravava o joelho ate o
## limite (-2,8 graus) na transicao low_front->prone (serie port-20).
## Sobe em ~0,5 s de quietude da pelve; zera no ato ao sair da pose
## de chao (port-38). O gate de `reference_strength` foi removido:
## em AUTOMATIC ele fica sempre em 1,0 (nunca sinaliza transicao;
## port-30 reproduziu port-29 byte a byte).
var floor_load_ramp:=0.
## Tempo de quietude acumulado para a rampa: a quietude medida em
## canelas/pes ou na velocidade angular da pelve pisca (picos de
## impulso entre amostras mesmo assentado) e a rampa nunca abria
## (port-25/27/28); a medida atual e so a velocidade linear da
## pelve (< 0,5 m/s). A rampa exige 0,15 s de quietude acumulada
## e decai devagar.
var floor_quiet_time:=0.
## P2 (porte S2): torque de tornozelo do balanco, somado a
## compensacao de gravidade do tornozelo (zero ate a P2 medir).
var _balance_foot_tau:Dictionary={"l":Vector3.ZERO,"r":Vector3.ZERO}
## Fração da força linear ainda admitida pelo chão. Desce devagar para um
## micro-salto da sola não cortar o tronco no mesmo quadro.
var support_scale:=1.
## Estação em pé ou sentada que precisa da mola mesmo se um pé soltar.
var hold_stance:=false
## Transição de pose em andamento (blend de `lab.transition_from`).
## Mantida por `lab.tick_reference`. (R6P3-3: o prone depois de chair
## continuava a 0,508 m porque o pé L já saía da cadeira ~160 mm à
## frente, plantado no transiente do sentar.)
var in_pose_transition:=false
## Cadeira e frontal baixa pedem flexão de joelho no eixo da dobradiça.
## O reforço genérico de 0,16 não dobra esse eixo; um ganho alto fora dele estica o joelho.
var fold_knees:=false

func build(output:Skeleton3D,reference_:Skeleton3D,character:Resource,muscles:Muscle,length_:float)->void:
 skin=output
 reference=reference_
 profile=character
 settings=muscles
 ids=profile.resolve(skin)
 neck_ids=PackedInt32Array([-1,-1])
 if profile.optional_bones.has("neck"):neck_ids[0]=skin.find_bone(str(profile.optional_bones["neck"]))
 if profile.optional_bones.has("neck_upper"):neck_ids[1]=skin.find_bone(str(profile.optional_bones["neck_upper"]))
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
 # P1: a carga so passa para as pernas com o corpo assentado e
 # deitado no chao (tronco |up| < 0,5, mesmo limiar da memoria de
 # perna, e corpo quieto). Durante a descida o `weight_assist`
 # continua segurando o corpo, como no HEAD.
 var floor_trunk_up:float=0.
 if bodies.has("chest") and bodies.has("pelvis"):
  floor_trunk_up=(bodies["chest"].global_position-bodies["pelvis"].global_position).normalized().dot(Vector3.UP)
 var quiet:=true
 # Quietude medida so na velocidade linear da pelve: a velocidade
 # angular da pelve tambem tem picos de impulso (a rampa nunca
 # abria, port-28) e a pelve e o corpo pesado cujo assentamento
 # importa.
 var bp:Segment=bodies.get("pelvis")
 if bp!=null and bp.linear_velocity.length()>0.5:
  quiet=false
 var want_ramp:=floor_pose and absf(floor_trunk_up)<0.5 and quiet
 if not floor_pose or absf(floor_trunk_up)>=0.5:
  # Saida da pose de chao: a rampa zera no ato. Com decaimento
  # lento (1x) o lift ficava parcialmente fora por ~0,65 s dentro
  # da transicao, e a saida do prone assentava as pernas de outro
  # jeito (chest_close com joelhos 21 graus em vez de 39/65, e o
  # prone depois de chest_close com o joelho direito a 74,5 graus
  # — port-36). A transferencia de carga vale so para a pose
  # assentada; na transicao o lift volta na hora, como no HEAD.
  floor_quiet_time=0.
 elif want_ramp:
  floor_quiet_time+=dt
 else:
  floor_quiet_time=maxf(0.,floor_quiet_time-dt)
 floor_load_ramp=clampf((floor_quiet_time-0.15)*2.,0.,1.)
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
  # P1: a forca vertical some nas poses de chao so quando a rampa
  # de carga assentou (ver `floor_load_ramp` no inicio de `drive()`).
  var weight_lift:=settings.weight_assist*(1.-floor_load_ramp) if floor_pose else settings.weight_assist
  if not suspended or (support_scale>0.02 and not held_in_air):
   f=(delta*k-b.linear_velocity*d+Vector3.UP*gravity*weight_lift*minf(gain[role],1.))*b.mass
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
   var k_ang:=k
   var d_ang:=d
   if profile.gravity_comp_erect and TRUNK_SPRING_FACTORS.has(role):
    k_ang=k*float(TRUNK_SPRING_FACTORS[role])
    d_ang=2.*sqrt(k_ang)*settings.damping[g]
   torque=inverse_inertia.inverse()*((rot*k_ang-spin*d_ang)/(1.+d_ang*dt+k_ang*dt*dt))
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
     # P1: o assistente de joelho de chao (0,22 com gate, R2) FICA.
     # Ele nao e um mecanismo de carga — e um hold de ANGULO contra
     # a mola: a referencia de joelho em prone e ~71 graus e o fisico
     # assenta a ~106 graus (geometria de pes plantados + coxas
     # verticais, R2 C4). Sem o hold, a mola estica o joelho ate o
     # limite (-2,8 graus, medido em P1c) e a perna desdobra. O
     # mecanismo de carga e a rampa (o `weight_assist` some e as
     # pernas passam a carregar via contato) + o feedforward de
     # tronco/quadril em pe (`_gravity_compensation`).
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
 # P1/P2: UMA vez por `drive()`, fora do laco. Dentro do laco (como
 # estava ate 95513c9) o feedforward era aplicado 16x por quadro
 # (uma vez por corpo) — foi isso que travou o passeio e destruiu
 # a postural nas medicoes com o ramo ereto ligado (port-33), nao
 # o mecanismo em si. Ver PORT_IMPLEMENTATION.md.
 _gravity_compensation()
 rms=sqrt(error_sq/bodies.size())

## P1 — feedforward de carga por perna (porte S2, `mannequin.gd:1021-1101`).
## Momento gravitacional da massa que cada junta suporta na configuracao
## atual, aplicado igual e oposto nos dois corpos da junta (torque
## interno, sem forca externa resultante). Convivencia com a
## `postural_memory`: a memoria age na REFERENCIA (angulos das pernas,
## `floor_leg_reference`); isto age no TORQUE — nao duplica a memoria,
## e nao escreve em `applied_torque` (medidor de saturacao da mola).
func _gravity_moment(p:Vector3,roles:Array)->Vector3:
 var m:=Vector3.ZERO
 for role in roles:
  var b:RigidBody3D=bodies.get(role)
  if b==null:continue
  m+=(b.global_position-p).cross(Vector3(0.,-gravity*b.mass,0.))
 return m

func _subtree_roles(child:String)->Array:
 var out:Array=[child]
 for role in bodies:
  if profile.PARENTS.get(role,"")==child:
   out.append_array(_subtree_roles(role))
 return out

## Papeis do tronco (o `UPPER_BODY` do sandbox, sem as maos).
func _upper_body_roles()->Array:
 return ["pelvis","lumbar","chest","head","upper_l","upper_r","fore_l","fore_r"]

func _joint_point(child:String)->Vector3:
 return physical_pose(child).origin

func _segment_bottom_y(role:String)->float:
 var body:RigidBody3D=bodies[role]
 var col:CollisionShape3D=body.get_child(0)
 return support_coordinate(col.shape,col.global_transform,Vector3.UP)

## Momento da carga do tronco que uma perna carrega: forca vertical
## (`share` x peso do tronco) no ponto do quadril daquela perna, mais
## `share` x o momento do tronco em torno do ponto medio dos quadris.
func _hip_load_moment(side:String,p:Vector3,share:float)->Vector3:
 var upper:=_upper_body_roles()
 var w:=0.
 for role in upper:
  var b:RigidBody3D=bodies.get(role)
  if b!=null:w+=b.mass
 var hip_p:=_joint_point("thigh_"+side)
 var hip_mid:=(_joint_point("thigh_l")+_joint_point("thigh_r"))*0.5
 return (hip_p-p).cross(Vector3(0.,-gravity*w*share,0.))+_gravity_moment(hip_mid,upper)*share

## Pelve sobre o assento: a pelve esta apoiada e o ponto de apoio esta
## bem acima do chao (o assento). Sem referencia ao `seat` aqui — o
## `active_body` nao o conhece; o limiar 0,20 m separa chao (~0) de
## assento (~0,5).
func _pelvis_on_seat()->bool:
 var pel:Segment=bodies.get("pelvis")
 if pel==null or not pel.grounded:return false
 return pel.support_point.y>0.20

func _apply_load_torque(parent_role:String,child_role:String,tau:Vector3)->void:
 var child:RigidBody3D=bodies.get(child_role)
 if child==null:return
 var budget:float=settings.max_torque[groups[child_role]]*clampf(float(gain.get(child_role,1.)),0.,1.)
 var capped:=false
 if budget>0. and tau.length()>budget:
  tau=tau.normalized()*budget
  capped=true
 gravity_comp_torque[child_role]=tau
 gravity_comp_capped[child_role]=capped
 child.apply_torque(tau)
 var parent:RigidBody3D=bodies.get(parent_role)
 if parent!=null:parent.apply_torque(-tau)

## Tornozelo limitado ao que a sola transmite: o centro de pressao
## `r = (-tau.z, 0, tau.x) / F` e clampado ao retangulo da sola menos
## a margem, com a lateral escalada por 0,5, e o torque e reconstruido
## a partir do COP clampado (`mannequin.gd:1101`).
func _apply_ankle_load_torque(side:String,tau:Vector3,load_n:float)->void:
 if load_n<=1.:return
 var foot:RigidBody3D=bodies["foot_"+side]
 var shin:RigidBody3D=bodies["shin_"+side]
 var a:=_joint_point("foot_"+side)
 var r:=Vector3(-tau.z,0.,tau.x)/load_n
 var b:=foot.global_transform.basis
 var bx:=Vector3(b.x.x,0.,b.x.z)
 var bz:=Vector3(b.z.x,0.,b.z.z)
 if bx.length_squared()<0.0001 or bz.length_squared()<0.0001:return
 bx=bx.normalized()
 bz=bz.normalized()
 var c:=foot.global_position
 var d:=Vector3(a.x+r.x-c.x,0.,a.z+r.z-c.z)
 var hx:float=maxf(profile.sole_half_width*leg-GRAVITY_COMP_COP_MARGIN,0.)*GRAVITY_COMP_COP_LATERAL
 var hz:float=maxf(profile.sole_half_length*leg-GRAVITY_COMP_COP_MARGIN,0.)
 var px:=clampf(d.dot(bx),-hx,hx)
 var pz:=clampf(d.dot(bz),-hz,hz)
 var p:=Vector3(c.x,0.,c.z)+bx*px+bz*pz
 var r2:=Vector3(p.x-a.x,0.,p.z-a.z)
 var tau2:=Vector3(r2.z*load_n,tau.y,-r2.x*load_n)
 var budget:float=settings.max_torque[groups["foot_"+side]]*clampf(float(gain.get("foot_"+side,1.)),0.,1.)
 var capped:=false
 if budget>0. and tau2.length()>budget:
  tau2=tau2.normalized()*budget
  capped=true
 gravity_comp_torque["foot_"+side]=tau2
 gravity_comp_capped["foot_"+side]=capped
 foot.apply_torque(tau2)
 shin.apply_torque(-tau2)

func _gravity_compensation()->void:
 gravity_comp_torque.clear()
 gravity_comp_capped.clear()
 var upper:=_upper_body_roles()
 if floor_pose:
  # Joelho de chao RELIGADO em 1x (port-47). A quebra medida com
  # ele (joelho -3 graus em low_front->prone, port-29/30) era o
  # artefato da chamada 16x por quadro — a 1x ele precisa ser
  # remedido antes de qualquer conclusao. D1: joelhos no chao
  # carregam a coxa + metade da PELVE cada — nao o tronco. No
  # sandbox o kneel carrega metade do tronco no joelho porque la
  # o tronco e ereto e se apoia nos quadris/joelhos; em prone o
  # tronco e horizontal e se apoia no peito e nas maos no chao.
  # A carga que chega ao joelho e a pelve, via quadril: forca
  # vertical (metade do peso da pelve) no ponto do quadril, mais
  # o momento da propria coxa.
  for side in ["l","r"]:
   if _segment_bottom_y("shin_"+side)>GRAVITY_COMP_SHIN_CONTACT:continue
   var knee_p:=_joint_point("shin_"+side)
   var hip_p:=_joint_point("thigh_"+side)
   var pelvis_w:float=bodies["pelvis"].mass*0.5
   var gk:=((hip_p-knee_p).cross(Vector3(0.,-gravity*pelvis_w,0.))+_gravity_moment(knee_p,["thigh_"+side]))*GRAVITY_COMP_GAIN
   # O joelho da ROSE e dobradica de um eixo (HingeJoint3D): o
   # momento gravitacional tem componente de rolamento (eixo Z) que a
   # dobradica nao transmite — aplicado ao corpo, ele abre a perna
   # para o lado, o braco lateral cresce e o torque cresce junto
   # (medido a 16x: perna a x -0,35, joelho -2,8 graus). So o
   # componente no eixo da dobradica e carga do joelho; o resto e
   # da cadeia do quadril/pelve, nao do joelho.
   var hinge_axis:Vector3=(bodies["thigh_"+side].global_basis*joints["shin_"+side].get_meta("axis_in_parent")).normalized()
   gk=hinge_axis*gk.dot(hinge_axis)
   # Rampa de carga: so com o corpo assentado e deitado.
   _apply_load_torque("thigh_"+side,"shin_"+side,gk*floor_load_ramp)
  return
 # Ramo ereto (tronco + quadris): DESLIGADO. Remedido a 1x depois
 # da correcao do call-site (port-46): total 45 falhas/corrida
 # contra 40 da R3 — postural 6 -> 10, buburosto 0 -> 2, present
 # 4 -> 5, contra ganhos de entrada 24 -> 23 e position 2 -> 1.
 # Os torques de tronco/quadril deslocam as alturas assentadas
 # entre visitas e quebram a repetibilidade (limite 0,12 m). A
 # regressao de port-33 (observacao 18, postural 28) era o
 # artefato 16x; a 1x o efeito e menor mas ainda liquido
 # negativo. Ver PORT_IMPLEMENTATION.md.
 # Hibrido (ciclo 6, incremento 1): o ramo ereto volta atras do flag
 # profile.gravity_comp_erect (padrao falso; so a Hibana liga). Na
 # Hibana em pe (pose base, alvo = render de repouso) ele e o que
 # leva o tracking de 19,39 para 3,06 graus junto dos
 # TRUNK_SPRING_FACTORS. A regressao medida acima foi na BUBUROSTO
 # (flag desligado nela: ramo continua morto). O ramo de perna ereta
 # abaixo continua NAO portado nos dois casos.
 if not profile.gravity_comp_erect:
  return
 # Juntas do tronco: cada uma segura a subarvore filha.
 for child in ["lumbar","chest","head"]:
  var parent:String=profile.PARENTS[child]
  var g:=_gravity_moment(_joint_point(child),_subtree_roles(child))*GRAVITY_COMP_GAIN
  _apply_load_torque(parent,child,-g)
 # Bracos: feed-forward so da fracao que a mola linear NAO levanta.
 # A mola linear aplica weight_assist*gain do peso para cima em cada
 # corpo; compensar o momento gravitacional inteiro por cima disso
 # sobrecompensa e a mao sobe 12 cm (antebraco 46 graus, medido).
 # Fracao restante = 1 - weight_assist*gain (s=1: 0,28; s=0,6: 0,57).
 for child in ["upper_l","upper_r","fore_l","fore_r"]:
  var parent:String=profile.PARENTS[child]
  var share:=clampf(1.-settings.weight_assist*clampf(float(gain.get(child,1.)),0.,1.),0.,1.)
  var g:=_gravity_moment(_joint_point(child),_subtree_roles(child))*GRAVITY_COMP_GAIN*share
  _apply_load_torque(parent,child,-g)
 # Quadris: metade do tronco cada.
 for side in ["l","r"]:
  var hip_p:=_joint_point("thigh_"+side)
  _apply_load_torque("pelvis","thigh_"+side,_gravity_moment(hip_p,upper)*0.5*GRAVITY_COMP_GAIN)
 # Perna ereta (joelho/tornozelo com o pe no chao): NAO portado.
 # Medido: na ROSE o ramo desestabiliza o agachamento (low_front):
 # o torque de joelho chega a 50 N.m e o de tornozelo a 32 N.m, o pe
 # sai do chao (0,64 m) e a pelve cai de 0,62 m para 0,14 m em 600 q
 # (serie port-18). No sandbox o agachamento equivalente (squat)
 # tambem nao se sustenta (README S2) — e la o pe tem inercia
 # rotacional x10 (`FOOT_INERTIA_SCALE`), que a ROSE nao tem e que
 # nao se pode portar sem tocar `make_segment`. O ramo fica
 # desligado; a carga em pe continua na mola + `weight_assist`.
 # (Ver PORT_PROBE_RESULTS.md.)
 return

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
 # O pescoço é reescrito a cada quadro em `_present_neck()` a partir da
 # pose de repouso: sem o reset, cada quadro somaria outra fração da
 # rotação da cabeça e o pescoço dobraria sem parar.
 _reset_neck()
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
 _present_neck()

## Devolve os ossos do pescoço à pose de repouso local, para a repartição
## de `_present_neck()` partir sempre da mesma base. Só corre quando o
## perfil reparte; o padrão (0,0,1) não muda nada.
func _reset_neck()->void:
 var split:Vector3=profile.neck_pitch_split
 if split.x<=0.001 and split.y<=0.001:return
 if neck_ids[0]<0 or neck_ids[1]<0:return
 for id in neck_ids:
  skin.set_bone_pose_rotation(id,skin.get_bone_rest(id).basis.get_rotation_quaternion())

## O solver de referência reparte o ângulo da cabeça pelos ossos do pescoço
## (`neck_pitch_split`), mas o `present()` só escrevia os ossos de
## MASS_SEGMENTS: no visual o pescoço ficava rígido e a cabeça pivotava só
## em DEF-spine.006. Aqui a rotação da cabeça relativa ao peito é repartida
## pelos ossos do pescoço no visual, mantendo a orientação global da cabeça
## que a física determinou. Só corre quando o perfil reparte (Burnice
## 0,3/0,3/0,4); o padrão (0,0,1) não muda nada.
func _present_neck()->void:
 var split:Vector3=profile.neck_pitch_split
 if split.x<=0.001 and split.y<=0.001:return
 if neck_ids[0]<0 or neck_ids[1]<0:return
 var chest_id:int=ids.get("chest",-1)
 var head_id:int=ids.get("head",-1)
 if chest_id<0 or head_id<0:return
 var chest_basis:Basis=skin.get_bone_global_pose(chest_id).basis
 var head_basis:Basis=skin.get_bone_global_pose(head_id).basis
 var chest_rest:Basis=skin.get_bone_global_rest(chest_id).basis
 var head_rest:Basis=skin.get_bone_global_rest(head_id).basis
 # Rotação da cabeça relativa ao peito, no espaço do mundo: o quanto a
 # cabeça girou desde o repouso, menos o quanto o peito girou. (A forma
 # anterior conjugava a rotação relativa pelo peito e repartia o eixo
 # errado: o pescoço dobrava ~9° a mais no pescoço alto e ~8° a menos
 # na cabeça.)
 var d_head:Quaternion=(head_basis*head_rest.inverse()).orthonormalized().get_rotation_quaternion()
 var d_chest:Quaternion=(chest_basis*chest_rest.inverse()).orthonormalized().get_rotation_quaternion()
 var q_world:Quaternion=d_head*d_chest.inverse()
 if q_world.get_angle()<0.001:return
 var head_global:=skin.get_bone_global_pose(head_id)
 _rotate_bone_global(neck_ids[0],Quaternion.IDENTITY.slerp(q_world,split.x))
 _rotate_bone_global(neck_ids[1],Quaternion.IDENTITY.slerp(q_world,minf(1.,split.x+split.y)))
 # A cabeça herdou as rotações do pescoço: reescreve a pose dela para
 # manter a orientação global que a física determinou.
 var parent:=skin.get_bone_parent(head_id)
 var target:=skin.get_bone_global_pose(parent).affine_inverse()*head_global
 skin.set_bone_pose_rotation(head_id,target.basis.orthonormalized().get_rotation_quaternion())
 var physical:=physical_pose("head")
 max_gap=maxf(max_gap,physical.origin.distance_to(skin.to_global(skin.get_bone_global_pose(head_id).origin)))

## Gira a orientação global de um osso pela rotação de mundo dada, sem
## mexer na posição. A pose é local absoluta (global = global do pai *
## pose), o mesmo cálculo do laço de segmentos acima.
func _rotate_bone_global(bone:int,q:Quaternion)->void:
 var current:=skin.get_bone_global_pose(bone)
 var desired:=Transform3D(Basis(q)*current.basis,current.origin)
 var parent:=skin.get_bone_parent(bone)
 if parent>=0:desired=skin.get_bone_global_pose(parent).affine_inverse()*desired
 skin.set_bone_pose_rotation(bone,desired.basis.orthonormalized().get_rotation_quaternion())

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
