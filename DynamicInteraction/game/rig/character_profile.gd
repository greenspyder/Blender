extends Resource
## Contrato do esqueleto em espaço local da Godot (metros, +Y acima, +Z frente).

const PARENTS := {
 "lumbar":"pelvis", "chest":"lumbar", "head":"chest",
 "upper_l":"chest", "fore_l":"upper_l", "palm_l":"fore_l",
 "upper_r":"chest", "fore_r":"upper_r", "palm_r":"fore_r",
 "thigh_l":"pelvis", "shin_l":"thigh_l", "foot_l":"shin_l",
 "thigh_r":"pelvis", "shin_r":"thigh_r", "foot_r":"shin_r",
}
const MASS_SEGMENTS := [
 ["pelvis","lumbar","pelvis"], ["lumbar","chest","abdomen"], ["chest","head","chest"],
 ["head","head","head"],
 ["upper_l","fore_l","arm"], ["fore_l","palm_l","forearm"], ["palm_l","palm_l","hand"],
 ["upper_r","fore_r","arm"], ["fore_r","palm_r","forearm"], ["palm_r","palm_r","hand"],
 ["thigh_l","shin_l","thigh"], ["shin_l","foot_l","shin"], ["foot_l","foot_l","foot"],
 ["thigh_r","shin_r","thigh"], ["shin_r","foot_r","shin"], ["foot_r","foot_r","foot"],
]

@export var display_name:String
@export var thumbnail:Texture2D
@export var character_id:String
## Mantida no catálogo, mas fora da abertura e da seleção. Mesmo contrato
## das posições depreciadas (chair_lean, surface): o registro fica.
@export var deprecated:=false
@export var outfits:Array[Resource]=[]
@export var layers:Array[Resource]=[]
@export var garment_models:Array[PackedScene]=[]
## Dimensões de caixas em comprimentos de perna, no referencial anatômico do jogo.
@export var collider_boxes:Dictionary={}
@export var collision_skin_parts:PackedStringArray=PackedStringArray()
@export var camera_height:=1.04
@export_file("*.glb","*.tscn","*.scn") var model_path:String
@export var model:PackedScene:
 get:
  if model!=null or model_path.is_empty():return model
  return load(model_path) as PackedScene if ResourceLoader.exists(model_path) else null
# Compatibilidade com perfis salvos até a versão 1.3.3.2.4.
var add_legacy_rose_bones:bool:
 get:return bind_adapter!=null
 set(value):bind_adapter=load("res://rig/legacy_rose_skin.gd") if value else null
@export_node_path("Skeleton3D") var skeleton_path:NodePath
## Região elipsoidal no bind da peça, curso em comprimentos de perna.
@export var garment_fit_regions:Array[Dictionary]=[]
@export var bones:Dictionary={}
@export var optional_bones:Dictionary={}
@export var shape_keys:PackedStringArray
@export var mesh_roles:Dictionary={}
@export var bind_adapter:Script
@export var model_scale:=1.0
@export var model_orientation_degrees:=Vector3.ZERO
## Sinal da frente do rig no espaço do esqueleto (+1: frente = +Z, -1:
## frente = -Z). 0 = derivar do rest do osso da pelve (comportamento antigo).
## A Burnice precisa de +1 explícito: o rest da pelve dela é R_x(39°) e o
## método do osso a classificaria como Rosé (-1), mas a malha olha para +Z
## como a BUBUROSTO.
@export var front_sign:=0.
@export var muscle_settings:Resource
## Hibrido (ciclo 6, incremento 1): liga o feed-forward de gravidade do
## tronco ereto + fatores de mola angular do tronco no ActiveBody.
## Padrao falso: V1/BUBUROSTO/Burnice inalterados por construcao; so o
## perfil da Hibana liga (hibana.tres). Sem o hibrido ligado no palco,
## o flag sozinho nao muda o visual das poses (o palco nao instancia
## ActiveBody); ele e lido apenas dentro de drive()/_gravity_compensation().
@export var gravity_comp_erect:=false
## Offsets no referencial local de cada pé, em metros após normalização.
@export var sole_offsets:Dictionary={}
@export var neutral_morphs:PackedStringArray
## Cada canal contém entradas Malha/Morph ou @nome_de_osso.
@export var facial_channels:Dictionary={}
@export var hair_parts:PackedStringArray
@export var hair_attachment:String
@export var hair_auxiliary_bones:PackedStringArray
## Malha → nomes dos materiais que exigem textura de cor.
@export var textured_materials:Dictionary={}
@export var source_warnings:PackedStringArray
## Ângulos de repouso por papel, no referencial anatômico da pose.
@export var reference_angles:Dictionary={}
@export_group("Limites articulares · graus")
@export var pelvis_limit:=Vector3(28.,32.,20.)
@export var lumbar_limit:=Vector3(26.,24.,18.)
@export var chest_limit:=Vector3(29.,32.,22.)
@export var head_limit:=Vector3(28.,40.,15.)
# Parcela do ângulo da cabeça distribuída por pescoço / pescoço alto /
# cabeça (x/y/z). Padrão (0,0,1): só a cabeça gira, como antes. A Burnice
# usa (0,3; 0,3; 0,4): o pescoço dela tem 16,6 cm de coluna rígida e
# girar só DEF-spine.006 deixava a cabeça pivotar no topo da coluna.
# A repartição vive em dois lugares: `FullBodyPose.apply` (esqueleto de
# referência) e `ActiveBody._present_neck` (esqueleto visual).
@export var neck_pitch_split:=Vector3(0.,0.,1.)
@export var hip_limit:=Vector3(86.,32.,42.)
@export var knee_limit:=Vector2(4.,116.)
@export var ankle_limit:=Vector3(35.,20.,18.)
@export var arm_rest_angles:=Vector3(13.,24.,0.) # elevação, flexão, rotação axial
@export_range(0.,25.,.5) var walk_arm_swing:=12.
@export var elbow_pole:=Vector3(.40,-.10,-.90) # lado exterior, vertical, frente no tórax
@export var shoulder_limit:=150.
@export var elbow_limit:=Vector2(12.,128.)
@export var wrist_limit:=65.
@export_group("Apoios e massa")
@export var sole_offset:=Vector3(0.,-.077,.035)
@export_range(20.,180.,.5) var mass_kg:=56.
@export var mass_proportions:Dictionary={
 "pelvis":.15,"abdomen":.10,"chest":.20,"head":.08,
 "arm":.027,"forearm":.016,"hand":.006,"thigh":.112,"shin":.046,"foot":.012,
}
@export_range(1.,20.,.1) var pose_response:=8.

@export_group("Equilíbrio e contato · fatores do comprimento da perna")
@export_range(.01,.12,.005) var contact_band:=.045
@export_range(.03,.16,.005) var sole_half_width:=.075
@export_range(.07,.24,.005) var sole_half_length:=.14
@export_range(7.,24.,.5) var support_frequency:=15.
@export_range(.4,1.8,.05) var support_damping:=1.
@export_range(0.,1.,.05) var balance_gain:=.65
@export_flags_3d_physics var ground_mask:=1

func sole_for(side:String)->Vector3:
 return sole_offsets.get(side,sole_offset)

func has_model()->bool:
 return ResourceLoader.exists(model_path) if not model_path.is_empty() else model!=null

func capabilities()->Dictionary:
 return {"body":true,"outfits":not outfits.is_empty(),"facial":facial_channels.keys(),"hair":not hair_parts.is_empty()}

func resolve(sk:Skeleton3D)->Dictionary:
 var ids:Dictionary={}
 for role in PARENTS.keys()+["pelvis"]:
  ids[role]=sk.find_bone(bones[role]) if bones.has(role) else -1
 return ids

func validate(sk:Skeleton3D)->PackedStringArray:
 var ids:=resolve(sk)
 var issues:=PackedStringArray()
 var used:Dictionary={}
 if not is_finite(mass_kg) or mass_kg<=0.:issues.append("Massa corporal inválida")
 for category in mass_proportions:
  var mass:float=mass_proportions[category]
  if not is_finite(mass) or mass<=0.:issues.append("Fração de massa inválida · "+str(category))
 for segment in MASS_SEGMENTS:
  if not mass_proportions.has(segment[2]):issues.append("Falta a fração de massa · "+str(segment[2]))
 for role in PARENTS.keys()+["pelvis"]:
  var bone:int=ids.get(role,-1)
  if bone<0:
   issues.append("Falta %s (%s)"%[role,bones.get(role,"sem nome")])
   continue
  if used.has(bone):
   issues.append("Osso compartilhado por %s e %s"%[used[bone],role])
  used[bone]=role
  if not PARENTS.has(role):continue
  var parent:int=ids.get(PARENTS[role],-1)
  if parent>=0 and not descends_from(sk,bone,parent) and not descends_from_org_family(sk,bone,parent):
   issues.append("Hierarquia inválida · %s deve descender de %s"%[role,PARENTS[role]])
 for pair in [["thigh_l","shin_l"],["shin_l","foot_l"],["thigh_r","shin_r"],["shin_r","foot_r"],
              ["upper_l","fore_l"],["fore_l","palm_l"],["upper_r","fore_r"],["fore_r","palm_r"]]:
  var a:int=ids.get(pair[0],-1)
  var b:int=ids.get(pair[1],-1)
  if a>=0 and b>=0:
   if sk.get_bone_global_rest(a).origin.distance_to(sk.get_bone_global_rest(b).origin)<.01:
    issues.append("Segmento degenerado · %s → %s"%pair)
 return issues

static func descends_from(sk:Skeleton3D,bone:int,ancestor:int)->bool:
 var index:=sk.get_bone_parent(bone)
 while index>=0:
  if index==ancestor:return true
  index=sk.get_bone_parent(index)
 return false

## Rigify: os ossos DEF de um membro podem descer de ossos ORG (a cadeia
## de controle) em vez do osso DEF do tronco — p. ex. DEF-upper_arm.L
## desce de ORG-shoulder.L → ORG-spine.003, e DEF-thigh.L de ORG-spine.
## Aceita como equivalente um ancestral ORG da mesma família da espinha
## ("ORG-"+base, com ou sem sufixo ".NNN", onde base é o nome do osso do
## papel sem o prefixo "DEF-" e sem o sufixo numérico). Personagens sem
## ossos ORG não mudam: a checagem original continua valendo.
static func descends_from_org_family(sk:Skeleton3D,bone:int,parent:int)->bool:
 var pname:String=sk.get_bone_name(parent)
 if not pname.begins_with("DEF-"):
  return false
 var base:String=pname.substr(4)
 var dot:int=base.rfind(".")
 if dot>0 and base.substr(dot+1).is_valid_int():
  base=base.substr(0,dot)
 var prefix:String="ORG-"+base
 var idx:int=sk.get_bone_parent(bone)
 while idx>=0:
  var n:String=sk.get_bone_name(idx)
  if n==prefix or n.begins_with(prefix+"."):
   return true
  idx=sk.get_bone_parent(idx)
 return false

func mass_total()->float:
 var total:=0.
 for segment in MASS_SEGMENTS:total+=maxf(0.,mass_proportions.get(segment[2],0.))
 return total

func segment_mass(kind:String,sum:float=-1.)->float:
 if sum<0.:sum=mass_total()
 if sum<=0.:return 0.
 return mass_kg*maxf(0.,mass_proportions.get(kind,0.))/sum
