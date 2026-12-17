extends Node3D
## Menu V2 — palco de pose (Hibana only).
##
## Recebe um `pose_id` (via metadata `pose_id` / `pose_script_path`,
## colocada pelo Menu V2 antes de `change_scene_to_node`), carrega a
## Hibana pelo `character_manager` (o mesmo mecanismo do V1 — não há
## carregador próprio aqui), aplica a pose e roda o movimento dela.
## Voltar: botão "Voltar ao Menu V2" (ou a cena inicial é o Menu V2).
##
## Interface das poses (cada arquivo `game/poses/hibana_<id>.gd` expõe
## um subconjunto — o palco testa com `has_method` antes de chamar):
##   - Todas: `apply_to_character(model)`, `piece_available()`,
##     `lineart_available()`, `has_motion()`.
##   - `sample(t)`: ride, amazon, ass — {osso: {"rot": Vector3 (rad),
##     "pos": Vector3 (m)}} no espaço do esqueleto, offsets em torno da
##     pose base. Aplicado com `set_bone_pose_rotation/position`.
##   - `frame_for_time(seconds)` + canais por frame: blow (boca por
##     `jaw_angle_deg`, ~10° no `DEF-jaw`), boner (quadril por
##     `hips_pitch_deg` / `hips_rise_mm` / `hips_depth_mm`, já em
##     espaço Godot — ver o arquivo da pose), cum (corpo congelado,
##     só o fluido, que é estado e não osso).
##   - Câmera: `camera_eye()`/`camera_look()` (base, já em Godot);
##     `camera_pos()` (cum, em coordenadas de MUNDO DO BLENDER —
##     Z é a altura — por isso é convertida (x, z, y) para Godot);
##     senão, derivada do dicionário de enquadramento (`spec()` /
##     `station_spec()`): lado por `face` ("front" → +Z, "back" → −Z),
##     distância 2,4 m / zoom, altura 1,0 m + `height`.
##
## A peça (`penis_hibana.glb`) é mostrada no palco quando a pose a
## declara (`penis_base_pose()`), posada pelo esqueleto no lugar medido
## no .blend da pose. A lineart é em tempo real (screen-space, a partir
## da profundidade): desenha as bordas da visão atual a cada frame — o
## bake do GPencil (`hibana_lineart.glb`) foi removido do palco porque
## só era correto na pose frontal do frame 2. O fluido (blow/cum) é
## estado, não osso: o palco mostra a quantidade no rótulo, e o visual
## é o fluido renderizado (`fluid_renderer.gd`, traços bakados do
## `cum.001` + vazamento por gravidade) — um evento crescente por pose
## (V30-C10), não ondas.

const CharacterManagerScript := preload("res://gameplay/character_manager.gd")
const PelvisPlaneLoaderScript := preload("res://ui/menu_v2/pelvis_plane_loader.gd")
const RealtimeLineartScript := preload("res://ui/menu_v2/realtime_lineart.gd")
const AffordanceLayerScript := preload("res://ui/menu_v2/affordance_layer.gd")
const FluidRendererScript := preload("res://ui/menu_v2/fluid_renderer.gd")
const ButtockRoundnessScript := preload("res://ui/menu_v2/buttock_roundness.gd")
const ButtockFlexionScript := preload("res://ui/menu_v2/buttock_flexion.gd")
const ButtockBonerFormaScript := preload("res://ui/menu_v2/buttock_boner_forma.gd")
const ButtockSulcoScript := preload("res://ui/menu_v2/buttock_sulco.gd")
const RoupaFixScript := preload("res://ui/menu_v2/roupa_fix.gd")
const InternalAnatomy := preload("res://ui/menu_v2/internal_anatomy.gd")
const Controles02 := preload("res://ui/menu_v2/controles_02.gd")
const ErectionModel := preload("res://ui/menu_v2/erection_model.gd")
const PROFILE_PATH := "res://rig/hibana.tres"
const MALE_PROFILE_PATH := "res://rig/male.tres"
const PENIS_PATH := "res://assets/penis_hibana.glb"
## Controle da peça em linha reta (regra do dono): a peça só se move ao
## longo do eixo da haste — afastar/aproximar/introduzir — nunca para os
## lados. `piece_depth` é o deslocamento (m) ao longo desse eixo a partir
## da pose medida (0 = engajada, como no render Blender da pose).
## Limites: para fora, o comprimento da haste (TIP_LENGTH do
## adult_interaction.gd, peça recalibrada em ab1015a); para dentro, o
## INSERT_PAST do V1 (quanto a peça passa do alvo na inserção máxima).
const PIECE_TIP_LENGTH := 0.124
const PIECE_INSERT_PAST := 0.068
## Aim peca x canal (frente 4, 2026-12-16): profundidade-alvo da GLANDE
## (malha, nao o osso DEF-Bone.002 = meio da haste) dentro do canal na
## fase de referencia t=0, por pose. Medido antes: blow glande 147 mm
## abaixo da entrada da garganta e eixo 41-62 graus fora; ride ponta
## 73 mm lateral da linha do canal (encostava sobre a banda); amazon/
## ass/boner/cum 32-157 mm laterais. O solver gira a PECA sobre a base
## (angulo de erecao) ate o eixo da haste alinhar o eixo do canal e
## translada o PAR peca+masculino (orientacao/apoio dele intactos) ate
## a glande no alvo: base continua grudada na pelve dele por construcao,
## inclusive nos extremos do controle (o masculino acompanha a
## profundidade em linha reta). Garganta: entrada fica ~70 mm atras dos
## labios, entao 45 mm passado a entrada = glande profunda com os
## labios selando a haste, sem sair pela nuca (canal 175 mm).
const AIM_GLANDE_DEPTH := {
	"blow": 0.032, "blow_grossa": 0.032, "ride": 0.095, "amazon": 0.090,
	"ass": 0.090, "boner": 0.060, "cum": 0.070,
}
## Peca no tamanho ORIGINAL autorado (Lucas 2026-12-16: nao diminuir
## a peca; adaptar o canal). O calibre 4b35763 que encolhia haste
## p/ 135 mm / diametro 32 mm foi revertido: escala autorada por pose
## intacta (haste 171-362 mm, diametro p50 60-110 mm). Quem se adapta
## e o canal: vaginal raio ~48-56 mm / 253 mm e garganta raio
## ~50-57 mm / 242 mm no hibana.glb (internal_anatomy.gd). So a
## rigidez fica: dobra endireitada p/ erecao rigida (ride nao mole).
const PIECE_RIGID_BEND_DEG := 4.0
## Mistura do eixo-alvo vaginal com o eixo do corpo dela (pelve->cintura
## na fase t=0): o eixo do canal transformado so pelo DEF-spine fica
## horizontal demais nas poses sentadas (ride 79 graus da haste vertical,
## boner 97 — o pitch do quadril gira o osso sem girar a pelve de pele
## igual). Medido: caxis a 28 graus do eixo corporal em ride/ass/cum,
## 7 na amazon, 84 na boner. Misturar traz a haste p/ cima/frente como
## na referencia sem sair da linha da entrada. Blow: 0 (garganta
## validada contra a normal da pele da boca, 20 graus).
const AIM_AXIS_U_MIX := {"ride": 0.20, "amazon": 0.10, "ass": 0.25,
	"boner": 0.80, "cum": 0.30}
## Fracao da rotacao de alinhamento aplicada (1 = eixo da haste no eixo
## do canal). Menor so onde alinhar tudo quebra a leitura do par.
const AIM_ROT_FRAC := {"blow": 1.0, "blow_grossa": 1.0, "ride": 1.0, "amazon": 1.0,
	"ass": 0.7, "boner": 1.0, "cum": 0.45}
## Afastamento do par (mundo), somado na mesma composicao do follow:
## masculino e peca recebem o mesmo vetor, a base nao solta. Zero ate
## a medida sem teto dizer o quanto. Meta body_sep sobrescreve, para o teste.
# Vetores medidos tri x tri sobre bins de 7f950dd (busca em grade,
# peca na mira/frac 0): ass cruz 1289->385 e pior 63,6->18,7 mm;
# boner 937->386, pior 15,7->11,7; cum moderado (-15,+5,+35) cruz
# 948->274/fase sem descolar 90 mm; amazon soma (+10,+10,-30) ao
# vetor antigo: cruz 2841->2469, meio do ciclo continua fundido
# (translacao pura nao fecha pernas/maos entrelacadas).
const BODY_SEP := {
	"ride": Vector3.ZERO, "amazon": Vector3(-0.003, -0.039, -0.051),
	"boner": Vector3(-0.006, -0.015, -0.013),
	"ass": Vector3(-0.087, -0.015, 0.002),
	"cum": Vector3(-0.015, 0.005, 0.035),
	"titjob": Vector3.ZERO, "blow": Vector3.ZERO, "blow_grossa": Vector3.ZERO,
}
## Fracao do afastamento que a PECA acompanha (Lucas 2026-12-16,
## ride/amazon): afastar par inteiro pagava em engajamento (amazon
## glande recuou ~41 mm, depth 49/lateral 18,5 mm medidos). O corpo
## dele afasta inteiro (clipping), a peca fica na mira do canal; a
## base descola da pelve dele pelo resto do vetor, atras dela.
## Meta body_sep_piece_frac sobrescreve, para medir variantes.
const BODY_SEP_PIECE_FRAC := {"amazon": 0.0, "ass": 0.0, "boner": 0.0, "cum": 0.0}
## Afastamento axial do corpo dele (mm ao longo de -eixo da haste):
## ass/boner/cum ele lia fundido atras dela; o corpo recua, a peca
## fica na mira do canal (frac 0 acima), base descola atras dela.
const BODY_SEP_AXIS_MM := {"ass": 30.0, "boner": 25.0, "cum": 20.0}
## Engasgo (blow): glande alem disto na garganta dispara retracao
## automatica de ~25 mm (profundidade maxima com engasgo, regra do
## dono); entrada desalinhada (lateral da ponta > limiar fora do
## canal) bloqueia aprofundar — so alinhada entra.
## Follow lateral do par no ciclo (frente 6, 2026-12-16): o aim da
## frente 4 vale em t=0; no ciclo a entrada do canal se move com o
## bounce/sway dela e a peca parada desalinhava (medido em bff73f8,
## 8 fases: amazon lat max 242 mm, ass 104, ride 102, blow 38,
## boner 41). O par peca+masculino translada junto a componente
## LATERAL (perpendicular ao eixo da haste) do deslocamento da
## entrada desde t=0, com ganho e teto por pose: profundidade ao
## longo do eixo nao muda (o vaivem dela continua sendo o thrust),
## base x pelve dele constante por construcao (mesmo delta nos dois
## nos), controle em linha reta intacto. Blow ganho menor: a cabeca
## dela se move ao redor da peca; seguir metade tira o desalinho sem
## apagar o movimento dela (e a mao dele acompanha a cabeca).
const PAIR_FOLLOW_GAIN := {"blow": 0.0, "blow_grossa": 0.0, "ride": 0.90, "amazon": 0.95,
	"ass": 0.95, "boner": 0.0, "cum": 0.0}
const PAIR_FOLLOW_MAX := {"blow": 0.04, "blow_grossa": 0.04, "ride": 0.12, "amazon": 0.25,
	"ass": 0.14, "boner": 0.0, "cum": 0.0}
## Aim dinamico no ciclo (frente 6): o follow tira o deslocamento da
## entrada, mas o EIXO do canal gira no ciclo (blow ~25 graus, ass
## ~18 no meio) e sobrava lateral 33-35 mm. A peca gira sobre a
## propria base (base nao se move: base x pelve dele constante,
## masculino plantado) uma fracao do caminho p/ o eixo-alvo atual
## (mesma mistura com o eixo do corpo do solver). Boner/cum 0: o
## eixo-alvo da boner ja e mistura forte e o follow/dyn roubava a
## profundidade da erecao; cum e congelada.
const DYN_AIM_GAIN := {"blow": 0.0, "blow_grossa": 0.0, "ride": 0.0, "amazon": 0.0,
	"ass": 0.70, "boner": 0.0, "cum": 0.0}
const GAG_DEPTH := 0.150 # loop9 Lucas: entrar tanto quanto a ref # Lucas 2026-12-16: limite anatomico, alem engasgo+retracao
const GAG_RETRACT_M := 0.025
const ENTRY_ALIGN_MAX_LAT := 0.035
const MENU_V2_SCENE := "res://ui/menu_v2/menu_v2.tscn"

## Enquadramento padrão quando a pose não dá câmera nem enquadramento.
const DEFAULT_EYE := Vector3(0.0, 1.0, 2.4)
const DEFAULT_LOOK := Vector3(0.0, 1.0, 0.0)
const DEFAULT_DIST := 2.4

## GAP 1 (PLANO_GLM_BLOW_REFERENCIAS.md §GAP 1, 2026-12-16): composição
## retrato/paisagem da `blow_grossa` no palco. Retrato espelha as
## constantes GROSSA_CAMERA_EYE/LOOK de `hibana_blow_grossa.gd` (mesmos
## valores; a mira do palco re-mira o par à parte). Paisagem: par
## alternativo na MESMA linha de mira do retrato, recuo curto (1,06× a
## distância do retrato) e alvo baixado para o peito — a referência
## (d9988248) corta na cintura; o pull largo 1,28 antigo enquadrava o
## corpo dele inteiro com faixa preta no topo e o rodapé descia à coxa.
const GROSSA_CAMERA_EYE := Vector3(-0.24, 0.99, -0.98) # loop9: peitos mais de frente/redondos
const GROSSA_CAMERA_LOOK := Vector3(0.42, 0.81, -0.45)
const GROSSA_CAMERA_LOOK_LAND := Vector3(0.46, 0.84, -0.45)
const GROSSA_CAMERA_EYE_LAND := Vector3(0.00, 1.01, -0.86) # loop10 fecha paisagem, perna cortada

## N2 — olhar para trás (V15): o giro de ~180° é impossível por torção,
## então o botão "Olhar" muda a visão para um close frontal do rosto nas
## poses traseiras (face "back" explícita: ass, ride, boner). O close
## mostra o rosto em 3/4 (como as janelas de olhar do V15: rosto em 3/4,
## cabeça e ombros no alto do quadro), com a câmera na frente do rosto.
## É manual: clicar no botão muda a visão na hora (não há contagem de
## segundos). Nas poses frontais a personagem já olha para a câmera — sem corte.
const N2_DIST_FWD := 0.80
const N2_DIST_SIDE := 0.40
const N2_EYE_DROP := 0.12
## N2 — enquadramento por pose (só o que difere do padrão): a `ride`
## tem as mãos junto ao peito, muito perto da lente no close (D4) —
## por isso usa mais distância e olha mais para cima (as mãos descem
## para a borda inferior, sem dominar o primeiro plano). `ass`/`boner`
## usam o padrão (D2 já está corrigido com 0,80 m).
const N2_POSE_FRAMING := {
	"ride": {"fwd": 1.15, "side": 0.55, "look_up": 0.28},
}

var _pose_id: String = ""

## Pose oral (blow herdada ou blow_grossa especifica): mesmo
## mecanismo de mira/selo/mao/cama; a especifica muda a autoria
## da cabeca/boca no arquivo da pose.
func _is_blow_pose() -> bool:
	return _pose_id == "blow" or _pose_id == "blow_grossa"

## Raio-X da garganta (Lucas 2026-12-16): a malha canal.garganta
## aparecia no palco sem controle. Padrao DESLIGADO (superficie
## invisivel); ligado, tubo magenta sem teste de profundidade
## (visivel atraves da cabeca, como nos prints de raio-X).
## Estado preservado entre poses e sessoes (static + ConfigFile
## em user://). Meta "xray_on" no palco sobrescreve sem salvar
## (prints/testes deterministicos).
static var _xray_on: bool = false
static var _xray_loaded: bool = false
const XRAY_CONFIG_PATH := "user://menu_v2_stage.cfg"
var _xray_button: Button = null
## Corpo do homem (Lucas 2026-12-16): toggle esconde so o corpo
## dele, deixando visiveis apenas as maos e a peca (modelo
## separado, intocado). A pele dele e malha unica (body_008,
## maos inclusas): a copia "so maos" e filtrada por peso de osso
## DEF-hand/DEF-f_*/DEF-thumb na carga. Padrao ON (corpo visivel),
## estado preservado entre poses e sessoes (static + ConfigFile,
## mesma cfg do raio-X). Meta "male_body_on" sobrescreve sem salvar.
static var _male_body_on: bool = true
static var _male_body_loaded: bool = false
var _male_body_button: Button = null
var _male_body_pairs: Array = [] ## [{full, hands}] MeshInstance3D
var _pose: RefCounted = null
var _profile: Resource = null
var _skeleton: Skeleton3D = null
var _model: Node3D = null
var _time: float = 0.0
## N2: câmera principal (restaurada fora do corte), se o corte vale
## nesta pose, e se estamos dentro do corte (para restaurar só na saída).
var _main_eye := DEFAULT_EYE
var _main_look := DEFAULT_LOOK
var _n2_applies := false
var _in_n2_cut := false
## Olhar para trás (o corte N2): desligado por padrão (visão normal); o
## botão "Olhar" no canto superior direito (embaixo do botão "Roupa")
## muda a visão na hora — clicar liga o close do rosto, clicar de novo
## volta à visão normal. Não há contagem de segundos.
var _lookback_on: bool = false
## Câmera livre (o padrão e a única): órbita ao redor da personagem —
## arrastar gira, roda/botões dão zoom. O botão "Câmera" (seletor de
## modos) foi removido (Lucas, 2026-12-09 23:33): não há mais Normal
## nem 1ª pessoa. O "Olhar" (close do rosto) continua valendo por cima
## da livre, e o "Travar" segura o ângulo achado.
## Órbita livre: alvo, ângulos e distância (inicializados a partir da
## câmera principal da pose em _frame_camera()).
var _free_target := Vector3.ZERO
var _free_yaw := 0.0
var _free_pitch := 0.0
var _free_dist := 2.4
var _free_dragging := false
## Toque numa bolinha (Android): o arraste de órbita por toque não
## começa quando o toque atingiu uma bolinha.
var _touch_on_ball := false
## Trava da câmera livre: quando ligada, a órbita e o zoom não mexem
## mais (para segurar o ângulo achado). O botão "Travar" liga/desliga.
var _cam_locked := false
## Animação da pose: quando desligada, o tempo não avança e o movimento
## congela no quadro atual (a personagem fica parada). O botão
## "Animação" liga/desliga. A `blow` para o movimento sozinha depois de
## um tempo (no V30 a cabeça para antes do fluido) — com o botão o Lucas
## controla se ela se move ou fica parada.
var _motion_on := true
## Velocidade da animação: fator do tempo (1,0 = normal; 1,25 e 1,5 =
## mais rápido; 0,5 = metade; 0,25 = um quarto). O botão "Velocidade"
## troca entre eles. Vale para qualquer pose (a animação dela pode ser
## ligada/desligada ou ficar mais lenta ou mais rápida — Lucas,
## 2026-12-09 23:25 e 2026-12-10 07:31).
const MOTION_SPEEDS := [1.0, 1.25, 1.5, 0.5, 0.25]
var _motion_speed_idx := 0
var _motion_speed := 1.0
## Affordance (bolinha azul + linha branca): camada visual dos locais
## interagíveis; não move ossos nem toca no Active Body.
var _affordances: Node = null
var _bone_index: Dictionary = {}
## Postura base local por osso ({osso: {"rot": Quaternion, "pos": Vector3,
## "scale"?: Vector3}}), aplicada em _apply_base_pose(); o movimento soma
## por cima dela.
var _base_pose: Dictionary = {}
## Morph "opening" (pose opening): meshes com o blendshape e o indice
## dele; dirigido por opening_amount(t) da pose, em sincronia com o
## sample(t) (maos puxam as bandas). Vazio nas outras poses.
var _opening_meshes: Array = []
## Roupa: malhas de vestuário do perfil (upper/lower clothes), ligadas
## por padrão; o botão "Roupa" no canto superior direito desliga/liga.
## Sapatos escondidos sempre (D-N8: o V30 é descalço, f_080); acessórios
## ficam (como no V1: o choker permanece).
var _clothes_on: bool = true
var _clothes_meshes: Array[MeshInstance3D] = []
## Aparência "Fidelidade V30" (D-N3/D-N4, V-VAL-13/19/22/23): overrides de
## material e luz no palco, sem tocar no GLB nem nas poses. O albedo
## exportado é bege pálido (skin.001 linear 0,704/0,467/0,306) e o cabelo
## quase branco (hair.sam.007); o V30 é pele morena ~#C99B7E e cabelo
## lilás. Escalas medidas nos renders v30fix_ (base front OFF #D9B59B vs
## rear OFF #A78B79 — o tom depende do ângulo, V-VAL-22).
const SKIN_ALBEDO_SCALE := Vector3(0.80, 0.68, 0.62)
## Pele do CORPO (skin.001, body_011/dress_001) — D-N4 REVISADO
## (decisão do dono, 2026-12-11 10:31): o corpo acompanha o tom do
## rosto, não o moreno do V30 ("pode deixar a personagem mais branca,
## da forma que o rosto está"). Medido no HEAD ec31b54 (renders
## pv32_base_after_off_face2.png, scratch/skin-tone-face): o rosto
## renderiza (255,202,170) e o corpo, no MESMO quadro, (208,162,134)
## — os materiais são IDÊNTICOS (skin.001 = skin.face.003, albedo
## efetivo sRGB 0,776/0,599/0,473; a frente do rosto é skin.face.003,
## provado por ID de material — a textura skin.face.002 NÃO cobre o
## rosto). A diferença é luz/geometria (chave de cima + inclinação da
## testa + especular no close), não albedo. A escala leva o corpo ao
## tom renderizado do rosto no enquadramento do close (razão linear
## G 1,60 / B 1,69 / R 1,65 — R estimado pela média, clipado em 255):
## (0,80*1,65, 0,68*1,60, 0,62*1,69) = (1,32, 1,09, 1,05). O rosto
## NÃO muda (mantém SKIN_ALBEDO_SCALE); o mamilo mantém a sua escala.
const BODY_SKIN_ALBEDO_SCALE := Vector3(1.32, 1.09, 1.05)
const HAIR_ALBEDO_SCALE := Vector3(0.82, 0.52, 0.85)
## Mamilo/auréola (V-VAL-26, aparência — "Fidelidade V30"): o albedo
## exportado é rosa claro (skin.nipple.005 linear 0,884/0,550/0,616) e,
## sob a luz do palco (ambiente 1,15 + chave 0,5, V-VAL-22), ele estoura
## para branco-pálido (discos médios 243,225,228, 0% rosa — medido em
## scratch/breasts-nipple-fix, HEAD 1a4b8cb): o canal R clipa primeiro e
## G/B alcançam R, apagando o matiz. Isolamento por variantes: esconder
## os glare (glare.003/glare.014) não muda nada; roughness 1,0 +
## specular off não muda nada; só baixar o ambiente (1,15 -> 0,55) ou
## escurecer o albedo devolve o rosa — a causa é sobre-exposição do
## albedo claro, não decal nem especular. A escala foi resolvida do
## modelo linear v0/v4 para o alvo V30 (auréola f_085: sRGB 226,154,183,
## R-G 72): render com ela 218,152,178 / 228,160,187 (L/R), rosa 89–93%,
## branco 0%. A luz global não muda (V-VAL-22 intacto).
const NIPPLE_ALBEDO_SCALE := Vector3(1.0, 1.0, 1.0) # H16: albedo do GLB ja e o rosa autorado (0.86,0.30,0.40); escala antiga escurecia p/ roxo
## Haste da peça (titjob R5, aparência — "Fidelidade V30"): o albedo
## exportado da haste é bege pálido (skin.coc.001 linear 0,805/0,690/0,524,
## medido no penis_hibana.glb, HEAD 531b294) e, sob a luz do palco
## (ambiente 1,15 + chave 0,5 + rim 1,0, V-VAL-22), ele estoura para
## quase-branco (haste média 252,235,217 no close, R-G 17 — medido em
## scratch/titjob-pale-shaft): o canal R clipa e G/B o alcançam, apagando
## o matiz — a mesma família de sobre-exposição do mamilo (V-VAL-26), mas
## outra malha e outra escala, medida na peça. Isolamento por variantes:
## roughness 1,0 + specular off não muda nada (Δ ≤ 2 níveis); baixar o
## ambiente (1,15 -> 0,55) escurece sem devolver o matiz (R-G 14) e
## escureceria a cena inteira (V-VAL-22 intacto); só a escala de albedo
## devolve o tom. A escala leva a haste ao tom final da pele da cena
## (linear 0,563/0,318/0,190 — o tom que a pele dela e a dele já têm no
## palco): (0,563/0,805, 0,318/0,690, 0,190/0,524) = (0,70, 0,46, 0,36),
## resolvida DO albedo da própria peça, não copiada de outra personagem.
## Alvo V30 (f_080, ato 5): haste sRGB (195,155,154), R-G 40, junto à
## pele dos seios (209-217,162-166,141-142). Render com ela: haste
## (215,167,138) no close / (202,157,130) no front, R-G 45-48 — tom de
## pele, não mais tubo branco. A glande (skin.coc.tip.002, rosa) NÃO é
## tocada: ela já lê rosa (233,193,200, R-G 40) e fica intacta.
## REAVALIAÇÃO DA HASTE (male-body-audit, decisão do dono 2026-12-11
## 16:53): a haste NÃO precisa ser branca/creme — mais escura é
## aceitável; a peça é parte do corpo DELE, e o branco (e4434e9, escala
## 1,15/0,74/0,61) lia desconectado dele: material 1,65x a pele dele
## (0,926 vs 0,563), R clipado em 255 no close e no torso_front do
## titjob, R-G 28 contra 47-48 das mãos dele no mesmo quadro; relação
## haste/peito 1,047 contra a faixa V30 0,90-0,93. O V30 nunca mostra o
## corpo dele (a peça branca/creme é vista só contra ELA), então nada
## na referência contradiz a haste no tom dele. Escala (0,70, 0,46,
## 0,36) = alvo linear (0,563, 0,317, 0,189) / base da haste (0,805,
## 0,690, 0,524) — o tom da pele dele (0,563, 0,320, 0,191). Medido
## antes do e4434e9: haste (239,186,154) no torso_front, entre as mãos
## dele (215) e o peito dela (236), e razão haste/peito 0,890 no close,
## dentro da faixa V30. Glande continua intocada.
const PIECE_ALBEDO_SCALE := Vector3(0.46, 0.29, 0.22) # Lucas 2026-12-16: peca um pouco mais escura
## Pele/roupa do masculino (M-BODY-2/M-BODY-3, "Fidelidade V30"): o D-N4
## só rodava nela — a pele dele ficou no bege pálido exportado
## (skin.*.sam linear 0,866/0,744/0,563) e a calça no cinza-claro
## (clothes.010 linear 0,513/0,537/0,572). O V30 (f_045, f_077) mostra
## a pele dele morena, igual à dela, e o uniforme escuro carvão.
## Pele: mesmo tom final dela (linear 0,563/0,318/0,190 = skin.001 dela
## x SKIN_ALBEDO_SCALE). Roupa: carvão sRGB ~#2E2E33. O tecido principal
## da calça é o clothes.027 (2949 verts; linear 0,255), não o clothes.010
## (45 verts, detalhe) — medido nos primitivos do male.glb.
## PELE DELE NÃO CLAREADA (decisão do dono, 2026-12-11 15:25): o tom
## escuro dele fica como está (até mais escuro, se quiser) — cancela o
## follow-up de re-calibração do §6 da auditoria masculina. As escalas
## abaixo são as do HEAD 110d5eb, intocadas; o tom escuro dele NÃO é
## defeito e não se mede contra o tom novo dela.
## Frente B (2026-12-15): pele dele mais escura (braco claro/fino lia
## desconectado do tronco) — linear final ~(0,35/0,19/0,11). Roupa dele
## removida em 92446eb fica removida; sem escala de tronco-vestuario.
const MALE_SKIN_ALBEDO_SCALE := Vector3(0.40, 0.26, 0.20)
const MALE_SKIN_SHADOW_ALBEDO_SCALE := Vector3(0.40, 0.33, 0.28)
const MALE_NAILS_ALBEDO_SCALE := Vector3(0.42, 0.34, 0.34)
const MALE_CLOTHES_DARK_SCALE := Vector3(0.055, 0.05, 0.055)
const MALE_PANTS_DARK_SCALE := Vector3(0.11, 0.11, 0.11)
## Barra ciano da bermuda (masculino aa270fe, 2026-12-15): o override
## so cobria clothes.010/.027 — os demais clothes.* do male.glb (medidos
## nos primitivos: clothes.020 ciano 0,306/0,678/0,728 e clothes.006
## quase branco 0,870/0,884/0,939 na body_007; clothes.011 marrom
## 0,243/0,165/0,096 e clothes.019 escuro 0,079/0,073/0,085) passavam
## crus. Escalas levam todos ao mesmo carvao do tecido principal
## (~0,028 linear), com leve variacao entre pecas.
const MALE_CLOTHES_CYAN_SCALE := Vector3(0.092, 0.041, 0.038)
const MALE_CLOTHES_WHITE_SCALE := Vector3(0.032, 0.032, 0.032)
const MALE_CLOTHES_BROWN_SCALE := Vector3(0.11, 0.11, 0.11)
const MALE_CLOTHES_TRIM_SCALE := Vector3(0.35, 0.35, 0.35)
## Enrolamento dos dedos (V-VAL-13): as poses trazem os dedos retos
## (quats ~identidade) — o aspecto de ancinho. Ângulos em radianos sobre
## o X local do osso do dedo (mesmo eixo da dobra que já existe na pose).
const FINGER_CURL := {"01": 0.30, "02": 0.45, "03": 0.30}
## Enrolamento dos dedos DELE (MALE-HANDS, Fidelidade V30): o palco
## aplicava o mesmo FINGER_CURL aos dois esqueletos, mas os dicts do
## masculino já trazem os dedos enrolados — os ângulos finais medidos no
## palco (render_male_hands.gd, HEAD f93589d) eram 32°/15°/20° por dedo
## (total ~62–67°) nas 6 poses, e 28°/34°/39° (total ~95–101°) na mão L
## de amazon/ass/cum. Nos closes, isso lê como garra: dedos em gancho
## com o polegar reto e solto (ride/blow/boner, mãos livres) e varetas
## torcidas com vão entre os dedos (amazon/ass/cum L). A referência V30
## (f_045, f_077) mostra a mão dele relaxada: dedos juntos, curva suave
## (~25–35° no total), polegar acompanhando. Para ele, o enrolamento
## adicional é zero — o dict/repouso (totais ~27–37°) já é a mão
## relaxada. Dela não muda (FINGER_CURL intacto).
## Frente B: maos no alvo — curl de agarre fecha dedos sobre o alvo.
const MALE_FINGER_CURL := {"01": 0.18, "02": 0.25, "03": 0.18}
## Reequilíbrio da luz (V-VAL-22): chave frontal 1,2 -> 0,5, ambiente
## 0,7 -> 1,15 — frente menos estourada, traseira menos escura; o V30 é
## cel chapado, quase sem contraste frente/trás. Medido: frente #C4987E
## (alvo #C99B7E) com 0,85/0,85; a traseira precisa de mais ambiente.
const LIGHT_ENERGY := 0.5
const AMBIENT_ENERGY := 1.15
## Rim traseiro (Corpo Redondo, agente 5 — sombreamento; V-VAL-21/22):
## a traseira da `base` é plana no baseline (L_range 4,0, fenda 0,0 —
## face traseira superior ~200 mm quase planar, luz frontal chapada) e lê
## quadrada; as outras poses já modelam (L_range 55–75) pela pelve
## inclinada. Uma chave traseira no lugar da frontal (v1/v2) modela a
## traseira mas escurece a frente (L_mean 172 -> 126, RGB longe do alvo
## Fase A #C99B7E) — rejeitado. O rim ADICIONADO atrás (1,0) modela a
## traseira da `base` (L_range 4,0 -> 42,5; fenda 0,0 -> 17,2; medido no
## HEAD 4a489f0, válido nos 3 GLBs testados: 12a75ce, 2fd5d1d, 4a489f0)
## sem tocar na frente (L_mean 172,4 -> 172,0, sem clip) e sem tirar
## nenhuma pose da faixa boa (mín. 48,9 em `base`/`ass`/`ride` × 3
## ângulos no HEAD atual; 46,7 em 7 poses × 3 ângulos no GLB 12a75ce).
## 1,3 (v9) modela um pouco mais (46,7 no GLB velho) mas estoura pontas
## do cabelo lilás (0,14% px brancos, −17% px lilás); 1,0 é o joelho
## da curva. Sem sombras (custo zero no S25; a modelagem vem do ângulo,
## não da sombra). Só luz — geometria, poses e delta da `ride` intactos.
## Desenhos brancos ride/boner posterior (Lucas 2026-12-16): a franja
## inferior da prim1 (casca do tronco sobreposta as nadegas em flexao)
## + topo das bandas tinham normais p/ cima/tras e o rim 1.0 clipava
## p/ branco-creme serrilhado (ride 6,1% / boner 6,9% px quase-brancos
## no zoom posterior; sem rim 0,2%/0,0%; sem lineart nao mudava).
## Franja recolhida sob a prim0 + normais igualadas no GLB
## (docs/phase-2-2/malha-limpa/brancos-ride-boner/) e rim 1.0 -> 0.4:
## branco 0,2%/0,0% sem escurecer albedo/ambiente da pele.
## Contornos restantes (Lucas, mesma noite): faixa da prim1 estendida
## + pesos copiados da prim0 (senao separava posada) e rim 0.4 -> 0.15
## (docs/phase-2-2/malha-limpa/contornos-brancos/).
## Frente 5 (2026-12-16): com as normais das paredes do sulco
## giradas p/ fora (buttock_sulco.gd) + AO da fenda, o rim traseiro
## volta a modelar sem o clip branco da franja prim1: energia 0,15
## lavava o sulco (diff p99 1,7 nivel no posterior). Angulo rasante
## lateral (155) p/ uma parede acender e a outra sombrear.
const RIM_LIGHT_ENERGY := 0.55
const RIM_LIGHT_ROTATION := Vector3(-38.0, 155.0, 0.0)
## Parceiro masculino (segundo modelo, mesmo palco): só quando a pose
## declara male_base_pose(). O modelo fica na identidade — o deslocamento
## relativo à Hibana está nos locais dos ossos do MALE_BASE_POSE.
var _male_profile: Resource = null
var _male_model: Node3D = null
var _male_skeleton: Skeleton3D = null
var _male_bone_index: Dictionary = {}
## Peça global (penis_hibana.glb): só quando a pose declara
## penis_base_pose(). A peça é posada pelo esqueleto (PENIS_BASE_POSE),
## como um personagem — o nó do modelo fica na identidade. Um transform
## rígido do nó não serve: a haste dobra nas poses e o repouso do GLB
## carrega a escala 0,4158 do nó da armadura.
var _penis: Node3D = null
var _penis_skeleton: Skeleton3D = null
## Postura base da peça (PENIS_BASE_POSE da pose), guardada no _load_penis
## para o acompanhamento por fase (V-VAL-17) compor escala/mira sobre ela.
var _penis_base_pose: Dictionary = {}
## Fluido renderizado (cum/blow): o visual do fluido desenhado (um evento
## crescente por pose, V30-C10) + gozar dentro (vaza/escorre por gravidade).
## Só quando a pose declara o fluido (fluid_event) e há dados bakados
## (fluid_<pose>.json).
var _fluid: Node = null
## Controle da peça: eixo da haste (mundo) e as pontas a profundidade 0,
## medidos no _load_penis() a partir do esqueleto posado (base = DEF-Bone,
## ponta = DEF-Bone.002). O deslocamento é `eixo * profundidade` — por
## construção, sem componente lateral.
var _piece_axis := Vector3.ZERO
var _piece_axis_mount := Vector3.ZERO
var _piece_node_base := Vector3.ZERO
var _piece_root_w := Vector3.ZERO
var _piece_tip_w := Vector3.ZERO
var _piece_depth := 0.0
var _piece_dragging := false
var _piece_drag_last := Vector2.ZERO
var _piece_drag_axis := Vector2.ZERO
var _piece_slider: HSlider = null
## Canal interno alvo da peca nesta pose (frente 5): estado medido por
## frame (profundidade inserida, lateral, friccao, satisfacao acumulada).
var _canal_state: Dictionary = {}
var _canal_prev_depth := 0.0
var _canal_speed := 0.0 ## |d profundidade/dt| suavizada (m/s)
var _satisfaction := 0.0
## Erecao por atrito + lubrificacao (erection_model.gd): estado h/L
## alimentado pelo contato medido; geometria relativa ao tamanho
## NORMAL duro autorado (teto). Dobra: rotacao autorada do osso do
## meio da haste -> rigida do _straighten_piece, por ease(h).
var _erection = null
var _piece_bend_idx := -1
var _piece_bend_base_rot := Quaternion.IDENTITY
var _piece_bend_hard_rot := Quaternion.IDENTITY
## Controles do jogador 0.2 (frente 6, integrados frente 2
## 2026-12-16): abrir bandas por lado, apertar seios na titjob
## (maos dele), peca em linha reta com limite/resistencia. Logica
## pura em controles_02.gd; aqui so fiacao (input + aplicacao).
var _controles = null
var _drag_control := "" ## "", "buttock", "breast", "piece"
var _drag_side := "" ## "l"/"r" (lado dela: l = +x, sonda 2026-12-16)
## Mao dele por lado dela: na titjob ele esta de frente p/ ela, entao
## o lado +x dela e a mao DEF-hand.R dele (sonda: hand.L dele em -x).
## Mapeado por sinal de x no mundo no setup, nao por sufixo.
var _male_hand_suffix_for_side := {}
var _male_hand_base := {} ## pos local base DEF-hand.L/R (sem acumular)
var _male_hand_rot := {} ## rot local autorada da mao, antes do aim
var _blow_snap_done := false
var _blow_snap := {}
var _blow_over := {}
var _blow_bw := {}
var _piece_snap := {} ## verts originais da peca p/ compressao do selo (loop9)
var _blow_compression_mm := 0.0
var _lip_ring: MeshInstance3D = null ## anel labial geometrico (loop 02799cd)
var _tongue_tip: MeshInstance3D = null ## ponta da lingua geometrica sob a haste
var _saliva: Array = [] ## fios/brilho de saliva (Lucas: lubrificacao visivel igual ref)
var _blush: Array = []
var _clavicle: Array = [] ## marca bochecha sugando (Lucas 2026-12-17) ## blush translucido nas bochechas (ref d9988248)
var _patch_lineart: Node3D = null ## lineart/entrada vagina+anus (Lucas 2026-12-17)
var _patch_slit: MeshInstance3D = null
var _opening_amt := 0.0
var _male_finger_base := {} ## rot base dos dedos dele (curl do palco)
## Deslocamento do male_track (amazon/boner) neste frame: sem somar
## isto, reaplicar a profundidade manual apagava o acompanhamento.
var _piece_track_offset := Vector3.ZERO
## Correcao de aim (frente 4): transform rigido aplicado SO na peca
## (rotacao sobre a base + translacao da glande ao alvo) e delta de
## translacao do masculino (mesmo deslocamento da base da peca, sem
## girar o corpo dele). Identidade/zero fora das poses com canal.
var _aim_corr := Transform3D.IDENTITY
var _aim_male_delta := Vector3.ZERO
## Mira dinamica do blow (Lucas 2026-12-16): base/glans/eixo crus (sem
## correcao) medidos no solve estatico t=0 + entrada/eixo do canal na
## fase de referencia. A cabeca dela gira o eixo da garganta ate ~25
## graus e translada ~24 mm no ciclo (medido); a peca parada lia 39 mm
## lateral no meio do ciclo. _update_blow_aim() re-mira a cada frame a
## partir dos crus, preservando a variacao de profundidade do vaivem.
var _aim_raw_base := Vector3.ZERO
var _aim_raw_glans := Vector3.ZERO
var _aim_raw_axis := Vector3.ZERO
var _aim_entry0 := Vector3.ZERO
var _aim_axis0 := Vector3.ZERO
var _aim_entry_t0 := Vector3.ZERO
var _pair_follow := Vector3.ZERO
var _piece_axis_base := Vector3.ZERO
var _dyn_rot := Basis.IDENTITY
var _aim_caxis_t0 := Vector3.ZERO
var _dyn_pivot := Vector3.ZERO
var _male_shift := Vector3.ZERO
var _gag_cooldown := 0.0
## Camada fisica V4 (pose autorada = alvo, fisica por cima):
## mandibula como mola-amortecedor de contato, limite duro de
## abertura; garganta com teto de engasgo+retracao (GAG_DEPTH).
## Rosto nao deforma para caber a peca: contato limita, nao empurra.
var _jaw_phys := 0.0
var _jaw_vel := 0.0
var _jaw_phys_init := false
## Tubo do canal medido na pele posada (frente 4): a ancora do
## internal_anatomy (osso unico DEF-spine) esta velha pos-rebuild —
## medido: ride entrada 63-69 mm FORA da superficie do patch, amazon/
## ass/boner a linha do eixo nem passa a 25 mm do patch, cum 14-136 mm
## dentro. O tubo autorado no GLB (canal.vaginal/garganta) segue os
## pesos da pele: anel de entrada e meio do tubo, identificados no
## repouso, dao entrada/eixo verdadeiros em qualquer fase.
var _canal_skin: Dictionary = {}

@onready var _camera: Camera3D = $Camera3D
@onready var _light: DirectionalLight3D = $Light
@onready var _mount: Node3D = $Model
@onready var _canvas_layer: CanvasLayer = $CanvasLayer
@onready var _status_label: Label = $CanvasLayer/StatusLabel
@onready var _back_button: Button = $CanvasLayer/BackButton
@onready var _clothes_button: Button = $CanvasLayer/ClothesButton
@onready var _lookback_button: Button = $CanvasLayer/LookBackButton
@onready var _affordance_button: Button = $CanvasLayer/AffordanceButton
@onready var _zoom_in_button: Button = $CanvasLayer/ZoomInButton
@onready var _zoom_out_button: Button = $CanvasLayer/ZoomOutButton
@onready var _lock_button: Button = $CanvasLayer/LockButton
@onready var _anim_button: Button = $CanvasLayer/AnimButton
@onready var _speed_button: Button = $CanvasLayer/SpeedButton
@onready var _xray_btn: Button = $CanvasLayer/RaioXButton
@onready var _male_body_btn: Button = $CanvasLayer/MaleBodyButton


func _ready() -> void:
	_back_button.pressed.connect(_on_back_pressed)
	_clothes_button.pressed.connect(_on_clothes_pressed)
	_lookback_button.pressed.connect(_on_lookback_pressed)
	_affordance_button.pressed.connect(_on_affordance_pressed)
	_zoom_in_button.pressed.connect(_on_zoom_in_pressed)
	_zoom_out_button.pressed.connect(_on_zoom_out_pressed)
	_lock_button.pressed.connect(_on_lock_pressed)
	_anim_button.pressed.connect(_on_anim_pressed)
	_speed_button.pressed.connect(_on_speed_pressed)
	_xray_button = _xray_btn
	_load_xray_state()
	_xray_button.pressed.connect(_on_xray_pressed)
	_update_xray_button()
	_male_body_button = _male_body_btn
	_load_male_body_state()
	_male_body_button.pressed.connect(_on_male_body_pressed)
	_update_male_body_button()
	# Luz vindo da frente e de cima, para a personagem não ficar escura.
	_light.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	# V-VAL-22: reequilíbrio da luz (ver constantes acima).
	_light.light_energy = LIGHT_ENERGY
	var env_node := get_node("WorldEnvironment") as WorldEnvironment
	if env_node != null and env_node.environment != null:
		env_node.environment.ambient_light_energy = AMBIENT_ENERGY
	# Rim traseiro (Corpo Redondo, agente 5): luz direcional adicionada
	# atrás, sem sombras — modela a traseira sem tocar na frente.
	var rim := DirectionalLight3D.new()
	rim.name = "RimRear"
	rim.rotation_degrees = RIM_LIGHT_ROTATION
	rim.light_energy = RIM_LIGHT_ENERGY
	rim.shadow_enabled = false
	add_child(rim)
	_add_floor()
	var pose_id := str(get_meta("pose_id", ""))
	var script_path := str(get_meta("pose_script_path", ""))
	if pose_id.is_empty() or script_path.is_empty():
		_fail("Pose não informada.")
		return
	_setup(pose_id, script_path)


## Chão do palco (apoio julgável): sem ele, poses de chão/cama
## (`blow` ajoelhada, `cum` reclinada) e os pés dele flutuavam no
## vazio e o apoio não lia contra as referências. Plano simples em
## y=0, cor neutra quente; não toca corpos nem engajamento.
func _add_floor() -> void:
	var floor_mi := MeshInstance3D.new()
	floor_mi.name = "PalcoChao"
	var plane := PlaneMesh.new()
	plane.size = Vector2(30.0, 30.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.42, 0.38, 0.36)
	mat.roughness = 0.95
	plane.material = mat
	floor_mi.mesh = plane
	floor_mi.position = Vector3(0.0, -0.001, 0.0)
	add_child(floor_mi)


func _process(delta: float) -> void:
	if _pose == null or _skeleton == null:
		return
	if _motion_on:
		_time += delta * _motion_speed
	# Drive todo frame (mesmo pausado, com o mesmo _time = congelado):
	# os controles 0.2 compoem SOBRE a pose do frame e precisam da
	# base fresca a cada frame, senao rolamento/giro acumulariam.
	_drive_motion()
	if _controles != null:
		_controles.update(delta)
		_apply_player_controls()
	_update_erection(delta)
	_update_canal(delta)
	_apply_inserted_bend()
	_update_gag(delta)
	_update_camera()
	_update_status()


func _setup(pose_id: String, script_path: String) -> void:
	_pose_id = pose_id
	var script := load(script_path) as GDScript
	if script == null:
		_fail("Não consegui carregar a pose: %s" % script_path)
		return
	_pose = script.new()
	if _pose == null:
		_fail("Não consegui instanciar a pose: %s" % script_path)
		return
	# The pose declares its own profile (male_base -> res://rig/male.tres);
	# Hibana poses keep the default below. The stage stays character-agnostic.
	var profile_path := PROFILE_PATH
	if _pose.has_method("profile_path"):
		var pose_profile := str(_pose.profile_path())
		if not pose_profile.is_empty():
			profile_path = pose_profile
	var profile := load(profile_path) as Resource
	if profile == null:
		_fail("Não consegui carregar o perfil: %s" % profile_path)
		return
	_profile = profile
	# Mesmo mecanismo do V1 (character_manager.prepare): instancia o
	# modelo do perfil, monta em $Model e valida (o validador exige a
	# instância na árvore — por isso o carregamento é no _ready, e não
	# antes da troca de cena).
	var manager := CharacterManagerScript.new()
	var prepared: Dictionary = manager.prepare(_mount, profile)
	if prepared.is_empty():
		var errors: PackedStringArray = manager.last_errors
		_fail("Não consegui carregar a Hibana: %s" % "; ".join(errors))
		return
	_model = prepared["model"] as Node3D
	_skeleton = prepared["skeleton"] as Skeleton3D
	if _model == null or _skeleton == null:
		_fail("Personagem sem modelo ou esqueleto.")
		return
	if _pose.has_method("apply_to_character"):
		_pose.apply_to_character(_model)
	_cache_bones()
	_collect_clothes_meshes()
	# Postura base ANTES do movimento: sem ela a personagem fica em
	# T-pose e só o jiggle é aplicado por cima. A postura base é a pose
	# LOCAL (rot + pos) medida no Blender; o palco aplica direto.
	_apply_base_pose()
	# Correcao da cauda da amazon ("Corpo Redondo"): delta corretivo em
	# espaco de repouso sobre a malha do corpo (amazon_buttock_corrective.json).
	# A BASE_POSE da amazon uniformizou as escalas da coluna (det^(1/3)),
	# e o delta TRS exato nao pode ser restaurado osso a osso sem quebrar a
	# cadeia (shear 0,42 no DEF-spine.002); o blendshape local move so os
	# verts da banda das nadegas (1035 entradas por posicao) e nao toca
	# nenhum osso. So na amazon.
	# LIMPA-OFF malha limpa v2 integrada (2026-12-15): _apply_buttock_clothes_fix() # buttock_corrective_<pose>_clothes.json
	# Cabelo da frente (D-N5, rota b2): corretivo por pose em espaco de
	# repouso (hair_front_corrective_<pose>.json). Mesma ideia da cauda
	# da amazon, nas mechas da frente + topo do capuz, nunca na cortina.
	# Inclui a camada do couro cabeludo (head_002 superficie 0): a
	# lamina tem duas camadas — o cabelo lilas e a pele da coroa,
	# esticadas pelas mesmas escalas da cabeca; o corretivo remove so
	# a componente de estiramento (.005/.006), o rosto fica ~intacto.
	## Frente B: corretivos regenerados p/ malha limpa — religado.
	## Frente 3 cabelo (2026-12-16): hair.front.004/hair.back.001 sao o
	## mesmo card plano XY deslocado em z (lamina de perfil em toda pose,
	## inclusive base/print Blender fonte). Corretivos regenerados com o
	## card curvado ao redor da cabeca (mechas ao lado das bochechas,
	## franja na testa, topo recolhido na touca; blow/cum abertura
	## lateral + franja levantada). Base/titjob/opening ganharam arquivo
	## (delta so da curvatura, glue do rosto intacto).
	## Blow rosto (2026-12-16): o corretivo antigo aplicava alvo rigido
	## + gravidade 0,6x78deg a TODOS os verts, inclusive o couro
	## (head_002 surf4): centroide do couro +87mm, calota descolada do
	## rosto com buraco no topo (Lucas). Regenerado: couro SEM delta
	## (skinning original + glue ORG, divergencia DEF x ORG 0,0mm nas
	## fases), cabelo com curvatura + queda so nas pontas (peso por
	## altura, topo/franja presos). Cum tem o mesmo defeito (+71mm),
	## ainda nao regenerado.
	_apply_hair_front_fix()
	# Peito centro/underbust (F1e): corretivo por pose desenhado em
	# espaco posado (suavizacao Taubin sobre a superficie posada) e
	# convertido para delta de repouso via J^-1 do skinning da pose
	# (chest_corrective_<pose>.json, mesmo molde do cabelo). So pele
	# (body_011 superficies 0/2/3); forma grossa intacta.
	# _apply_chest_fix() DESLIGADO (frente seios H16): os JSONs chaveiam posicoes da malha amassada antiga (232/2223 aplicavam); o peito agora e o patch H16 no GLB.
	# Aparência "Fidelidade V30": albedo de pele/cabelo, sapatos fora,
	# enrolamento dos dedos. Depois da base (usa o modelo + a pose).
	_apply_appearance_fixes()
	# Redondeza das nádegas por pose (Corpo Redondo): morph analítico
	# da pele + roupas, com peso por pose (0 = sem efeito: ass/ride).
	# Aplica uma vez ao carregar; o skinning carrega o deslocamento.
	# LIMPA-OFF malha limpa v2 integrada (2026-12-15): ButtockRoundnessScript.apply_to_model(_model, _pose_id) # buttock_roundness.gd
	# Divisao das nadegas na flexao (frente C): campo simetrico de
	# repouso (sulco/paredes/coroas + oclusao + normais), peso continuo
	# pelo swing medio das coxas (smoothstep 35-85 graus vs pose base;
	# base = peso 0, sem reconstruir malha). Pele + roupa pelo mesmo
	# campo. Ver buttock_flexion.gd.
	# LIMPA-OFF malha limpa v2 integrada (2026-12-15): ButtockFlexionScript.apply_to_model(_model, _skeleton, _pose_id) # buttock_flexion.gd
	# Forma da boner igual a ride no posterior (Lucas 2026-12-16): so forma.
	ButtockBonerFormaScript.apply_to_model(_model, _pose_id)
	# Sulco legivel na luz do jogo (frente 5): normais das paredes
	# giram p/ fora + AO da fenda + dobra inferior/sino. Centro
	# baixo intocado (patch/engajamento nao se movem).
	ButtockSulcoScript.apply_to_model(_model, _pose_id)
	# Roupa sem fenda/slit (frente 8): casaco fecha no centro das
	# costas e ganha folga no quadril; calcinha cobre o patch.
	RoupaFixScript.apply_to_model(_model, _pose_id)
	# Guarda-roupa V30 (D-N7): calcinha no lugar do vestido, com o
	# estado por pose (cobrindo no ato 1, afastada nos atos 2/4/3/5).
	_apply_wardrobe_v30()
	_collect_opening_meshes()
	_apply_opening_amount(0.0)
	# Desenho da pelve (Plane.001 do hibana_ride.blend): o patch segue a
	# pelve via DEF-spine. Não quebra se o GLB não existir.
	PelvisPlaneLoaderScript.attach_pelvis_plane(_skeleton)
	# Lineart em tempo real (screen-space, profundidade): desenha as
	# bordas da VISÃO atual (pose + câmera) a cada frame. Substitui o
	# bake do GPencil (hibana_lineart.glb), que era correto só para a
	# pose frontal do frame 2 e flutuava nas outras poses (print do
	# Lucas, 2026-12-09). O GLB bakado e o lineart_loader.gd ficam no
	# projeto (não apagados), mas sem ligação no palco. O outline cobre
	# tudo o que está na viewport (Hibana, masculino, peça, patch).
	RealtimeLineartScript.attach(_camera)
	# Parceiro masculino na pose (rig.006 / sam, medido no .blend da
	# pose): segundo modelo no mesmo palco, na posição relativa medida.
	# A peça (penis.001) é posada pelo esqueleto no lugar medido.
	_load_male()
	_load_penis()
	# Aim peca x canal na fase de referencia (t=0 ja dirigido: sample/
	# tracks aplicados, canal medido na pele posada, nao no repouso).
	_drive_motion()
	_solve_pair_aim()
	# Erecao: nasce no h0 da pose (blow murcho) e endurece no
	# atrito; titjob nao tem canal/aim, mas a dobra rigida de
	# referencia e capturada igual p/ interpolar com h.
	if _pose_id == "titjob":
		_straighten_piece()
	if _penis_skeleton != null and ErectionModel.POSE_PARAMS.has(_pose_id):
		_erection = ErectionModel.new()
		_erection.reset(_pose_id)
		_apply_erection_geometry()
	if _is_blow_pose():
		_add_blow_bed()
	# Fluido renderizado (cum/blow): o visual do fluido desenhado (um
	# evento crescente) + gozar dentro (vaza/escorre por gravidade).
	# Só quando a pose declara o fluido (fluid_event) e há dados bakados.
	if _pose.has_method("fluid_event"):
		_fluid = FluidRendererScript.new()
		add_child(_fluid)
		if not _fluid.setup(_pose, _skeleton, _pose_id):
			_fluid.queue_free()
			_fluid = null
	# Affordance: bolinha azul sobre os locais interagíveis + linha
	# branca da direção. A camada descobre o esqueleto da peça sozinha
	# — a ordem aqui não importa.
	_affordances = AffordanceLayerScript.new()
	add_child(_affordances)
	_affordances.setup(_skeleton, _camera, _pose_id)
	# Controles 0.2: nasce com a peca engajada (invariante do
	# controles_02). Captura base das maos/dedos dele DEPOIS do
	# _load_male (curl do palco ja aplicado) p/ compor sem acumular.
	_controles = Controles02.new()
	if _male_skeleton != null:
		var hand_x := {}
		for sfx in [".L", ".R"]:
			var hi := _male_skeleton.find_bone("DEF-hand" + sfx)
			if hi >= 0:
				_male_hand_base[sfx] = _male_skeleton.get_bone_pose_position(hi)
				hand_x[sfx] = (_male_skeleton.global_transform
					* _male_skeleton.get_bone_global_pose(hi)).origin.x
		if hand_x.size() == 2:
			_male_hand_suffix_for_side["l"] = ".L" if hand_x[".L"] >= hand_x[".R"] else ".R"
			_male_hand_suffix_for_side["r"] = ".R" if hand_x[".L"] >= hand_x[".R"] else ".L"
		for finger in ["f_index", "f_middle", "f_ring", "f_pinky"]:
			for seg in ["01", "02", "03"]:
				for sfx in [".L", ".R"]:
					var bn := "DEF-%s.%s%s" % [finger, seg, sfx]
					var fi := _male_skeleton.find_bone(bn)
					if fi >= 0 and not _male_finger_base.has(bn):
						_male_finger_base[bn] = _male_skeleton.get_bone_pose_rotation(fi)
	_apply_xray()
	_apply_male_body()
	_frame_camera()
	_status_label.text = "Pose: %s" % _pose_name()
	print("[PoseStage] pose %s loaded" % _pose_id)


func _cache_bones() -> void:
	_bone_index.clear()
	if _skeleton == null:
		return
	var names: Array = []
	if _pose.has_method("bone_names"):
		names = _pose.bone_names()
	# Canais por frame (blow: mandíbula; boner: quadril) e a cabeça
	# (DEF-spine.006, o alvo do close frontal do N2).
	for extra in ["DEF-jaw", "DEF-jaw_master", "DEF-spine", "DEF-spine.004", "DEF-spine.005", "DEF-spine.006", "ORG-spine.004", "ORG-spine.005", "ORG-spine.006"]:
		if not names.has(extra):
			names.append(extra)
	# Ossos da postura base.
	if _pose.has_method("base_pose"):
		var bp: Dictionary = _pose.base_pose()
		for bone_name in bp.keys():
			if not names.has(bone_name):
				names.append(bone_name)
	for bone_name in names:
		var idx := _skeleton.find_bone(String(bone_name))
		if idx >= 0:
			_bone_index[String(bone_name)] = idx


## Profundidade de um osso na hierarquia (0 = sem pai). Usada para
## ordenar a aplicação da postura base (pais primeiro).
func _bone_depth(idx: int) -> int:
	var depth := 0
	var cur := _skeleton.get_bone_parent(idx)
	while cur >= 0:
		depth += 1
		cur = _skeleton.get_bone_parent(cur)
	return depth


## Aplica a postura base da pose (`base_pose()`: {osso: {"rot":
## Quaternion, "pos": Vector3, "scale"?: Vector3}} em espaço do esqueleto
## — poses LOCAIS já convertidas no Blender (local = G[pai Godot]^-1 *
## G[osso]). Aplica direto via set_bone_pose_*, pais primeiro. Preenche
## _base_pose com a pose local por osso (para o movimento somar por cima).
## A "scale" é opcional e retrocompatível: poses sem ela não mudam. Quando
## presente (ride, tentativa 3 — delta sobre o repouso do GLB), a escala
## por osso é aplicada via set_bone_pose_scale e sobrevive ao _drive_motion
## (que só toca rotação/posição).
func _apply_base_pose() -> void:
	_base_pose.clear()
	if _skeleton == null or _pose == null:
		return
	if not _pose.has_method("base_pose"):
		return
	var base: Dictionary = _pose.base_pose()
	if base.is_empty():
		return
	# Ordena por profundidade (pais primeiro).
	var items: Array = []
	for bone_name in base.keys():
		var idx: int = _bone_index.get(String(bone_name), -1)
		if idx < 0:
			continue
		items.append({"name": String(bone_name), "idx": idx, "depth": _bone_depth(idx)})
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["depth"] < b["depth"])
	for item in items:
		var idx: int = item["idx"]
		var ch: Dictionary = base[item["name"]]
		if not ch.has("rot") or not ch.has("pos"):
			continue
		_skeleton.set_bone_pose_rotation(idx, ch["rot"])
		_skeleton.set_bone_pose_position(idx, ch["pos"])
		var stored: Dictionary = {"rot": ch["rot"], "pos": ch["pos"]}
		if ch.has("scale"):
			_skeleton.set_bone_pose_scale(idx, ch["scale"])
			stored["scale"] = ch["scale"]
		_base_pose[item["name"]] = stored
	print("[PoseStage] base pose aplicada: %d ossos" % _base_pose.size())


## Cauda da amazon: blendshape corretivo local em espaco de repouso
## (amazon_buttock_corrective.json: 1035 entradas por POSICAO, delta max 30,2 mm).
## Origem: residuo full-matrix vs Blender no f686 (pelve p90 28,6 mm,
## 180 verts >20 mm, dois clusters simetricos nas nadegas, coerencia
## 0,96-0,97). Variante suave do delta (difusao gaussiana sigma 25 mm +
## 3 passes de suavizacao): pelve f686 med 4,6->3,23 / p90 28,6->12,46 /
## n>20 180->6, round_xy 0,670->0,694 (B1c 0,693), vinco 0,0/0,0.
## Aplica-se a malha DUPLICADA (o recurso importado e compartilhado entre
## poses: nunca mutar o mesh original). So na amazon; outras poses nao
## passam por aqui.
## ATENCAO — chave por POSICAO, nao por indice: o JSON original (4af074f)
## indexava a ordem do ArrayMesh importado na epoca (27161 verts, GLB
## 2fd5d1d). O importador do Godot PERMUTA a ordem dos vertices vs o
## POSITION do GLB, e a malha mudou no e0b0c45 (27161 -> 27424 verts):
## medido no c22f1a2, 0/915 deltas caiam no vertice certo (erro medio
## 516,9 mm; 915/915 a >20 mm do alvo). O JSON atual e o campo de delta
## reamostrado (IDW gaussiano sigma 25 mm, o kernel do autor) sobre a
## malha atual e chaveado pela posicao de repouso quantizada (0,1 mm),
## no molde do corretivo de cabelo (4eb2057).
const AMAZON_BUTTOCK_FIX_JSON := "res://ui/menu_v2/amazon_buttock_corrective.json"
## Frente C nadegas6 (2026-12-15): mesmo molde por pose p/ cum/titjob/blow
## (buttock_corrective_<pose>.json, campo pose-space mascarado pelos
## vertices visiveis posterior/perfil/tres-quartos, convertido p/ repouso
## via J^-1; ver gerar_corretivos.py no scratch da frente).
## Nadegas7 (2026-12-15): boner/ride (frente1) e ass (frente3) entram;
## amazon_buttock_corrective.json substituido (o antigo casava 0 verts
## no GLB atual, chaves em frame errado) pelo campo pose-space J^-1 novo.
## Chaves remapeadas p/ posicao de repouso do GLB editado da frente2
## (cintura/prateleira assadas na malha fonte); delta inalterado.
const BUTTOCK_FIX_POSES := ["amazon", "cum", "titjob", "blow", "blow_grossa", "boner", "ride", "ass"]


func _apply_amazon_buttock_fix() -> void:
	if not (_pose_id in BUTTOCK_FIX_POSES) or _model == null:
		return
	var body_mi: MeshInstance3D = null
	var body_verts := -1
	for n in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var mesh := mi.mesh as ArrayMesh
		if mesh == null:
			continue
		for s in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(s)
			if arrays.is_empty():
				continue
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			if verts.size() > body_verts:
				body_verts = verts.size()
				body_mi = mi
	if body_mi == null:
		return
	var src := body_mi.mesh as ArrayMesh
	if src == null or src.get_surface_count() == 0:
		return
	var fix_json := AMAZON_BUTTOCK_FIX_JSON if _pose_id == "amazon" \
		else "res://ui/menu_v2/buttock_corrective_%s.json" % ("blow" if _pose_id == "blow_grossa" else _pose_id)
	if not FileAccess.file_exists(fix_json):
		push_warning("[PoseStage] buttock fix: JSON nao encontrado")
		return
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(fix_json))
	var verts_list: Array = data.get("verts", [])
	if verts_list.is_empty():
		return
	# Chave por posicao (0,1 mm, half-away como o r10 do conversor):
	# [[ix, iy, iz, dx, dy, dz], ...], inteiros em unidades de 0,1 mm.
	var per_pos := {}
	for entry in verts_list:
		var k := Vector3i(int(entry[0]), int(entry[1]), int(entry[2]))
		per_pos[k] = Vector3(float(entry[3]), float(entry[4]), float(entry[5])) * 0.0001
	# Todas as superficies: a casca lateral do quadril (asa do titjob)
	# vive na superficie 1; chave por posicao nao casa fora da regiao.
	var applied := 0
	var missed := 0
	var fixed := ArrayMesh.new()
	for b in src.get_blend_shape_count():
		fixed.add_blend_shape(src.get_blend_shape_name(b))
	for s in src.get_surface_count():
		var arr: Array = src.surface_get_arrays(s)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for vi in verts.size():
			var v := verts[vi]
			var k := Vector3i(roundi(v.x * 10000.0), roundi(v.y * 10000.0), roundi(v.z * 10000.0))
			if per_pos.has(k):
				verts[vi] = v + per_pos[k]
				applied += 1
			else:
				missed += 1
		arr[Mesh.ARRAY_VERTEX] = verts
		fixed.add_surface_from_arrays(src.surface_get_primitive_type(s), arr, src.surface_get_blend_shape_arrays(s))
		var ns := fixed.get_surface_count() - 1
		fixed.surface_set_material(ns, src.surface_get_material(s))
		var nm := src.surface_get_name(s)
		if nm != "":
			fixed.surface_set_name(ns, nm)
	body_mi.mesh = fixed
	print("[PoseStage] buttock fix %s aplicado: %d verts, %d sem delta" % [_pose_id, applied, missed])
	# Nadegas7 frente1: roupa acompanha o mesmo campo pose-space
	# (clothes: {nome_malha: [[ix,iy,iz,dx,dy,dz],...]}), senao a pele
	# corrigida atravessa o casaco longo (body_010) em boner/amazon/ride.
	# JSONs antigos sem "clothes" nao passam por aqui.
	var clothes: Dictionary = data.get("clothes", {})
	for role in clothes.keys():
		var cpos := {}
		for entry in clothes[role]:
			cpos[Vector3i(int(entry[0]), int(entry[1]), int(entry[2]))] = \
				Vector3(float(entry[3]), float(entry[4]), float(entry[5])) * 0.0001
		for n in _model.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi == null or not String(mi.name).contains(String(role)):
				continue
			var csrc := mi.mesh as ArrayMesh
			if csrc == null:
				continue
			var capplied := 0
			var cfixed := ArrayMesh.new()
			cfixed.blend_shape_mode = csrc.blend_shape_mode
			for b in csrc.get_blend_shape_count():
				cfixed.add_blend_shape(csrc.get_blend_shape_name(b))
			for s2 in csrc.get_surface_count():
				var arr2: Array = csrc.surface_get_arrays(s2)
				var verts2: PackedVector3Array = arr2[Mesh.ARRAY_VERTEX]
				for vi2 in verts2.size():
					var v2 := verts2[vi2]
					var k2 := Vector3i(roundi(v2.x * 10000.0), roundi(v2.y * 10000.0), roundi(v2.z * 10000.0))
					if cpos.has(k2):
						verts2[vi2] = v2 + cpos[k2]
						capplied += 1
				arr2[Mesh.ARRAY_VERTEX] = verts2
				cfixed.add_surface_from_arrays(csrc.surface_get_primitive_type(s2), arr2, csrc.surface_get_blend_shape_arrays(s2))
				var ns2 := cfixed.get_surface_count() - 1
				cfixed.surface_set_material(ns2, csrc.surface_get_material(s2))
				var nm2 := csrc.surface_get_name(s2)
				if nm2 != "":
					cfixed.surface_set_name(ns2, nm2)
			mi.mesh = cfixed
			print("[PoseStage] buttock fix %s roupa %s aplicado: %d verts" % [_pose_id, role, capplied])


## Companheiro da roupa (nadegas7 residuos, 2026-12-15): o mesmo campo
## extra do corretivo do corpo avaliado nas malhas de roupa
## (buttock_corrective_<pose>_clothes.json: {meshes:{nome:{verts:[...]}}},
## chave por posicao original 0,1 mm), p/ a pele corrigida nao atravessar
## casaco/vestido/calcinha. So nas poses do corretivo; malha duplicada.
func _apply_buttock_clothes_fix() -> void:
	if not (_pose_id in BUTTOCK_FIX_POSES) or _model == null:
		return
	var path := "res://ui/menu_v2/buttock_corrective_%s_clothes.json" % _pose_id
	if not FileAccess.file_exists(path):
		return
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var meshes: Dictionary = data.get("meshes", {})
	var total := 0
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var nm := String(mi.name)
		if not meshes.has(nm):
			continue
		var src := mi.mesh as ArrayMesh
		if src == null:
			continue
		var per_pos := {}
		for entry in meshes[nm].get("verts", []):
			var k := Vector3i(int(entry[0]), int(entry[1]), int(entry[2]))
			per_pos[k] = Vector3(float(entry[3]), float(entry[4]), float(entry[5])) * 0.0001
		var fixed := ArrayMesh.new()
		fixed.blend_shape_mode = src.blend_shape_mode
		for b in src.get_blend_shape_count():
			fixed.add_blend_shape(src.get_blend_shape_name(b))
		for si in src.get_surface_count():
			var arr: Array = src.surface_get_arrays(si)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for vi in verts.size():
				var v := verts[vi]
				var k := Vector3i(roundi(v.x * 10000.0), roundi(v.y * 10000.0), roundi(v.z * 10000.0))
				if per_pos.has(k):
					verts[vi] = v + per_pos[k]
					total += 1
			arr[Mesh.ARRAY_VERTEX] = verts
			fixed.add_surface_from_arrays(src.surface_get_primitive_type(si), arr, src.surface_get_blend_shape_arrays(si))
			var ns := fixed.get_surface_count() - 1
			fixed.surface_set_material(ns, src.surface_get_material(si))
			var snm := src.surface_get_name(si)
			if snm != "":
				fixed.surface_set_name(ns, snm)
		mi.mesh = fixed
	print("[PoseStage] buttock clothes fix %s aplicado: %d verts" % [_pose_id, total])



## Cabelo da frente (D-N5, rota b2): corretivo por pose em espaco de
## repouso (hair_front_corrective_<pose>.json: {meshes: {no: {surfaces:
## [{surface, verts: [[ix, iy, iz, dx, dy, dz], ...]}]}}}, inteiros em
## unidades de 0,1 mm).
## Origem: as mechas da frente (hair_front_004/005, head_002) e o topo do
## capuz (hair_back_001, so o capuz — a cortina nunca e tocada) sao
## esticadas pelas escalas da coluna/cabeca da pose (sv ate 4,15 em
## `boner`): a lamina de ~0,8 m em `ass`/`ride`/`boner`/`cum`, a ponta
## vertical no `blow`, a barbatana Y 2,18 na `base`. O alvo T1' remove
## so o estiramento polar dos ossos DEF-spine.005/.006 (sv -> <= 1,
## rotacao/translacao intactas) e o delta em espaco de repouso resolve
## (soma w_j A_j) d = q - p por vertice (residuo ~1e-16, cond <= 7,2).
## Previsto (distancia a superficie do corpo, media/max): `base` mecha 5
## 0,308/0,602 -> 0,059/0,125; `ass` 0,343/0,700 -> 0,050/0,111; `boner`
## 0,392/0,838 -> 0,047/0,104; `blow` capuz 0,085/0,241 -> 0,025/0,068;
## `cum` capuz 0,178/0,579 -> 0,047/0,071. Aplica-se a malha DUPLICADA
## (o recurso importado e compartilhado entre poses: nunca mutar o mesh
## original), superficie a superficie, no molde de ButtockRoundness
## (preserva tipo primitivo, material, nome e blend shapes).
## ATENCAO — chave por POSICAO, nao por indice: o importador do Godot
## PERMUTA a ordem dos vertices do ArrayMesh em relacao ao POSITION do
## GLB (verificado no import cru: todos os vertices tem correspondencia
## exata por posicao, mas a ordem e outra — passo mediano 2817 — nas
## malhas de cabelo E nas do corpo). Um corretivo por indice (como o da
## amazon) cai nos vertices errados dentro do jogo. Por isso o JSON
## chaveia o delta pela posicao de repouso quantizada (0,1 mm): vertices
## duplicados na mesma posicao tem o mesmo delta (dif. max 0,10 mm
## medida), e a busca e por Vector3i exato. A mesma permuta invalida a
## aplicacao em jogo do amazon_buttock_corrective.json (0 dos 915
## deltas cai na posicao prevista no `amazon` — ver relatorio).
func _apply_hair_front_fix() -> void:
	if _model == null:
		return
	var hair_pose_id := "blow" if _pose_id == "blow_grossa" else _pose_id
	var path := "res://ui/menu_v2/hair_front_corrective_%s.json" % hair_pose_id
	if not FileAccess.file_exists(path):
		return
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var meshes: Dictionary = data.get("meshes", {})
	if meshes.is_empty():
		return
	var applied := 0
	var missed := 0
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var entry: Dictionary = {}
		for key in meshes.keys():
			if String(mi.name).contains(String(key)):
				entry = meshes[key]
				break
		if entry.is_empty():
			continue
		var src := mi.mesh as ArrayMesh
		if src == null or src.get_surface_count() == 0:
			continue
		var deltas := {}
		for surf_entry in entry.get("surfaces", []):
			var sidx := int(surf_entry.get("surface", -1))
			if sidx < 0 or sidx >= src.get_surface_count():
				continue
			var per_pos := {}
			for v in surf_entry.get("verts", []):
				var k := Vector3i(int(v[0]), int(v[1]), int(v[2]))
				per_pos[k] = Vector3(float(v[3]), float(v[4]), float(v[5])) * 0.0001
			deltas[sidx] = per_pos
		if deltas.is_empty():
			continue
		var fixed := ArrayMesh.new()
		for b in src.get_blend_shape_count():
			fixed.add_blend_shape(src.get_blend_shape_name(b))
		for s in src.get_surface_count():
			var arrays: Array = src.surface_get_arrays(s)
			if arrays.is_empty():
				continue
			if deltas.has(s):
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var per_pos: Dictionary = deltas[s]
				for vi in verts.size():
					var v := verts[vi]
					var k := Vector3i(roundi(v.x * 10000.0), roundi(v.y * 10000.0), roundi(v.z * 10000.0))
					if per_pos.has(k):
						verts[vi] = v + per_pos[k]
						applied += 1
					else:
						missed += 1
				arrays[Mesh.ARRAY_VERTEX] = verts
			fixed.add_surface_from_arrays(src.surface_get_primitive_type(s), arrays, src.surface_get_blend_shape_arrays(s))
			var ns := fixed.get_surface_count() - 1
			fixed.surface_set_material(ns, src.surface_get_material(s))
			var nm := src.surface_get_name(s)
			if nm != "":
				fixed.surface_set_name(ns, nm)
		mi.mesh = fixed
	print("[PoseStage] hair front fix aplicado (%s): %d verts, %d sem delta" % [_pose_id, applied, missed])
	if _is_blow_pose():
		# Referencia d9988248 (Lucas 2026-12-16): cabelo preto com
		# franjinha e mechas laterais emoldurando o rosto. Na
		# blow_grossa a hair_front_004 volta visivel e moldada
		# (_shape_blow_hair_front): franja desce no centro e a massa
		# lateral inferior recolhe p/ tras/baixo virando ponta, sem
		# cobrir olho/boca. A 005 continua recolhida (lamina sobre a
		# bochecha) e a cortina de tras fica. Na blow herdada, o
		# recolhimento antigo fica p/ comparacao.
		for node in _model.find_children("*", "MeshInstance3D", true, false):
			var nm := String(node.name)
			if _pose_id == "blow" and (nm.contains("hair_front_004") or nm.contains("hair_back")):
				(node as MeshInstance3D).visible = false
			elif _pose_id == "blow_grossa" and nm.contains("hair_front_005"):
				(node as MeshInstance3D).visible = false
			elif _pose_id == "blow_grossa" and nm.contains("hair_front_004"):
				(node as MeshInstance3D).visible = true
				_shape_blow_hair_front(node as MeshInstance3D)
			elif _pose_id == "blow_grossa" and (nm.contains("hair_back") or nm.contains("head_002") or nm.contains("head_003")):
				(node as MeshInstance3D).visible = true
				_shape_blow_hair_back(node as MeshInstance3D)


## Molde da franja/mechas da blow_grossa sobre a hair_front_004 ja
## corrigida (espaco de repouso do GLB: x lateral, y altura, z frente).
## Variantes renderizadas e lidas (scratch/cabelo-preto-franjinha):
## franja procedural lia viseira retangular e foi rejeitada; a 004
## crua lia arco alto + massa em laco na mandibula. Rodada franja
## reta (Lucas 2026-12-16, ref d9988248): a franja desce em plato
## reto (55 mm no plato |x| < 85 mm, sem o peso no centro que lia
## arco) e avanca 12 mm, borda perto dos olhos sem tocar; a massa
## lateral baixa nao desce mais ate o peito: comprime p/ terminar
## na mandibula/pescoco (y >= ~1,50 m), afasta p/ x +-95 mm
## emoldurando o rosto e recua so 40 mm, sem cobrir bochecha/boca.
## So esta pose; base/H16 e as outras poses intactas.
func _shape_blow_hair_front(mi: MeshInstance3D) -> void:
	var src := mi.mesh as ArrayMesh
	if src == null:
		return
	var fixed := ArrayMesh.new()
	for b in src.get_blend_shape_count():
		fixed.add_blend_shape(src.get_blend_shape_name(b))
	for s in src.get_surface_count():
		var arrays: Array = src.surface_get_arrays(s)
		if arrays.is_empty():
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for i in verts.size():
			var v := verts[i]
			var ax := absf(v.x)
			if v.y > 1.62 and ax < 0.115 and v.z > 0.09:
				# plato reto: a folha inteira desce (borda incluida,
				# sem queda no topo que segurava o arco alto).
				# Baixar so a faixa da borda expos a testa (variante
				# loop-ddd3bcf renderizada e rejeitada).
				# Estica a borda p/ baixo e o topo fica: descer a
				# folha inteira abria faixa de testa entre a franja
				# e o escalpo (lido no retrato 1f06437).
				var f := (1.0 - smoothstep(0.060, 0.100, ax)) \
						* (1.0 - smoothstep(1.72, 1.84, v.y))
				# Borda central medida no GLB em y=1,751 (sobrancelha
				# 1,666-1,696): a janela antiga so aplicava ~18 mm na
				# borda e a testa lia enorme. Stretch cheio ate 1,78:
				# borda desce ~62 mm p/ 1,689, franja reta baixa (ref 5e).
				v.y -= 0.0 * f # franja na fonte GLB (loop4)
				v.z += 0.010 * f
				v.y -= 0.014 * smoothstep(0.070, 0.095, ax) * (1.0 - smoothstep(0.105, 0.130, ax)) * (1.0 - smoothstep(1.72, 1.84, v.y)) # loop9: fecha entalhe lateral
			if v.y < 1.64 and ax > 0.045:
				# lamina: mecha baixa colapsa atras da mandibula (ref bob curto)
				v = Vector3(signf(v.x) * 0.095, 1.66, -0.10)
			elif v.y < 1.60 and ax > 0.060:
				var f2 := clampf((1.60 - v.y) / 0.16, 0.0, 1.0) \
						* smoothstep(0.060, 0.105, ax)
				v.x = lerpf(v.x, signf(v.x) * 0.108, 0.92 * f2)
				# ponta termina na mandibula/pescoco, nao no peito
				if v.y < 1.60:
					v.y = lerpf(v.y, 1.60 + (v.y - 1.60) * 0.10, f2)
				# Recuo z curto: -195 mm virava lamina horizontal
				# pontuda sobre a mandibula; ref = mecha vertical fina.
				v.z -= 0.085 * f2
			verts[i] = v
		arrays[Mesh.ARRAY_VERTEX] = verts
		fixed.add_surface_from_arrays(src.surface_get_primitive_type(s), arrays, src.surface_get_blend_shape_arrays(s))
		var ns := fixed.get_surface_count() - 1
		fixed.surface_set_material(ns, src.surface_get_material(s))
		var snm := src.surface_get_name(s)
		if snm != "":
			fixed.surface_set_name(ns, snm)
	mi.mesh = fixed


## Cortina/rabode cavalo da blow_grossa: ref 5e e bob curto ate
## mandibula/pescoco, nao massa preta descendo ao peito. Comprime
## so o comprimento baixo e estreita, sem cobrir bochecha/boca.
func _shape_blow_hair_back(mi: MeshInstance3D) -> void:
	var src := mi.mesh as ArrayMesh
	if src == null:
		return
	var fixed := ArrayMesh.new()
	for b in src.get_blend_shape_count():
		fixed.add_blend_shape(src.get_blend_shape_name(b))
	for s in src.get_surface_count():
		var arrays: Array = src.surface_get_arrays(s)
		if arrays.is_empty():
			continue
		var smat := src.surface_get_material(s)
		var is_hair := smat != null and String(smat.resource_name).begins_with("hair.")
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for i in verts.size():
			var v := verts[i]
			if is_hair and v.y < 1.64:
				v = Vector3(signf(v.x) * 0.07, 1.66, -0.13)
			elif is_hair and v.y < 1.62:
				var f := clampf((1.62 - v.y) / 0.25, 0.0, 1.0)
				v.y = lerpf(v.y, 1.585 + (v.y - 1.585) * 0.05, f * 0.98)
				v.x *= 1.0 - 0.55 * f
				v.z -= 0.050 * f
			verts[i] = v
		arrays[Mesh.ARRAY_VERTEX] = verts
		fixed.add_surface_from_arrays(src.surface_get_primitive_type(s), arrays, src.surface_get_blend_shape_arrays(s))
		var ns := fixed.get_surface_count() - 1
		fixed.surface_set_material(ns, src.surface_get_material(s))
		var snm := src.surface_get_name(s)
		if snm != "":
			fixed.surface_set_name(ns, snm)
	mi.mesh = fixed


## Peito centro/underbust (F1e): corretivo por pose em espaco de repouso
## (chest_corrective_<pose>.json, mesmo formato/chave por posicao do
## corretivo de cabelo). O delta foi desenhado em espaco POSADO
## (suavizacao Taubin ponderada por 1/aresta sobre a superficie posada
## de cada pose, centro/underbust, flanco -> 0, folha upper-inner fora
## para nao expor rabiscos de lineart) e convertido por vertice
## resolvendo (soma w_j A_j) d_rest = d_posed (residuo max 0,005 mm;
## J bem-condicionado no peito nas 7 poses). Diferenca para o cabelo:
## as normais dos verts tocados (+ vizinhos) sao recalculadas
## (area-weighted, como as do GLB) — sem isso o sombreado do vinco
## persiste mesmo com a geometria lisa. Malha duplicada, como os
## outros corretivos; blend shapes/materiais/nomes preservados.
func _apply_chest_fix() -> void:
	if _model == null:
		return
	var path := "res://ui/menu_v2/chest_corrective_%s.json" % _pose_id
	if not FileAccess.file_exists(path):
		return
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var meshes: Dictionary = data.get("meshes", {})
	if meshes.is_empty():
		return
	var applied := 0
	var missed := 0
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var entry: Dictionary = {}
		for key in meshes.keys():
			if String(mi.name).contains(String(key)):
				entry = meshes[key]
				break
		if entry.is_empty():
			continue
		var src := mi.mesh as ArrayMesh
		if src == null or src.get_surface_count() == 0:
			continue
		var deltas := {}
		for surf_entry in entry.get("surfaces", []):
			var sidx := int(surf_entry.get("surface", -1))
			if sidx < 0 or sidx >= src.get_surface_count():
				continue
			var per_pos := {}
			for v in surf_entry.get("verts", []):
				var k := Vector3i(int(v[0]), int(v[1]), int(v[2]))
				per_pos[k] = Vector3(float(v[3]), float(v[4]), float(v[5])) * 0.0001
			deltas[sidx] = per_pos
		if deltas.is_empty():
			continue
		var fixed := ArrayMesh.new()
		for b in src.get_blend_shape_count():
			fixed.add_blend_shape(src.get_blend_shape_name(b))
		for s in src.get_surface_count():
			var arrays: Array = src.surface_get_arrays(s)
			if arrays.is_empty():
				continue
			if deltas.has(s):
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var per_pos: Dictionary = deltas[s]
				var touched := PackedByteArray()
				touched.resize(verts.size())
				for vi in verts.size():
					var v := verts[vi]
					var k := Vector3i(roundi(v.x * 10000.0), roundi(v.y * 10000.0), roundi(v.z * 10000.0))
					if per_pos.has(k):
						verts[vi] = v + per_pos[k]
						touched[vi] = 1
						applied += 1
					else:
						missed += 1
				arrays[Mesh.ARRAY_VERTEX] = verts
				# Normais recalculadas (area-weighted) nos tocados+vizinhos.
				var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
				var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				if not normals.is_empty() and not index.is_empty():
					var acc := PackedVector3Array()
					acc.resize(verts.size())
					var near := PackedByteArray()
					near.resize(verts.size())
					var t := 0
					while t + 2 < index.size():
						var a := index[t]
						var b := index[t + 1]
						var c := index[t + 2]
						var cr := (verts[c] - verts[a]).cross(verts[b] - verts[a])
						acc[a] += cr
						acc[b] += cr
						acc[c] += cr
						if touched[a] or touched[b] or touched[c]:
							near[a] = 1
							near[b] = 1
							near[c] = 1
						t += 3
					for vi in verts.size():
						if near[vi] and acc[vi].length_squared() > 0.0:
							normals[vi] = acc[vi].normalized()
					arrays[Mesh.ARRAY_NORMAL] = normals
			fixed.add_surface_from_arrays(src.surface_get_primitive_type(s), arrays, src.surface_get_blend_shape_arrays(s))
			var ns := fixed.get_surface_count() - 1
			fixed.surface_set_material(ns, src.surface_get_material(s))
			var nm := src.surface_get_name(s)
			if nm != "":
				fixed.surface_set_name(ns, nm)
		mi.mesh = fixed
	print("[PoseStage] chest fix aplicado (%s): %d verts, %d sem delta" % [_pose_id, applied, missed])


## Poses ajoelhadas/supinas: o corpo apoia no chão (joelhos, canelas,
## costas), não só nos pés. As demais ficam em pé.
func _pose_is_floor_pose() -> bool:
	return _pose_id in ["ride", "blow", "blow_grossa", "cum"]


## Carrega o parceiro masculino na pose, se a pose o declara
## (`male_base_pose()`). Segundo `character_manager.prepare` num segundo
## mount (ModelMale, na identidade, como $Model), mesmo perfil do
## visualizador masculino. Não quebra se o perfil não existir.
func _load_male() -> void:
	if _pose == null or not _pose.has_method("male_base_pose"):
		return
	var male_base: Dictionary = _pose.male_base_pose()
	if male_base.is_empty():
		return
	var male_profile := load(MALE_PROFILE_PATH) as Resource
	if male_profile == null:
		push_warning("[PoseStage] perfil masculino não encontrado: %s" % MALE_PROFILE_PATH)
		return
	_male_profile = male_profile
	var male_mount := Node3D.new()
	male_mount.name = "ModelMale"
	add_child(male_mount)
	var manager := CharacterManagerScript.new()
	var prepared: Dictionary = manager.prepare(male_mount, male_profile)
	if prepared.is_empty():
		var errors: PackedStringArray = manager.last_errors
		push_warning("[PoseStage] não consegui carregar o masculino: %s" % "; ".join(errors))
		return
	_male_model = prepared["model"] as Node3D
	_male_skeleton = prepared["skeleton"] as Skeleton3D
	if _male_model == null or _male_skeleton == null:
		push_warning("[PoseStage] masculino sem modelo ou esqueleto.")
		return
	_male_model.transform = Transform3D.IDENTITY
	if _pose.has_method("male_shift"):
		_male_shift = _pose.male_shift()
		_male_model.transform = Transform3D(Basis.IDENTITY, _male_shift)
	_male_bone_index.clear()
	for bone_name in male_base.keys():
		var idx := _male_skeleton.find_bone(String(bone_name))
		if idx >= 0:
			_male_bone_index[String(bone_name)] = idx
	_apply_male_base_pose(male_base)
	# Cabeça do masculino removida por enquanto (Lucas, 2026-12-09
	# 23:41): as mãos e pernas dele estão erradas em algumas poses e
	# um agente vai focar nesses ajustes. A cabeça é encolhida a
	# 0,1% (escala quase zero no osso DEF-spine.006) — some
	# visualmente, sem tocar na malha. Volta quando as mãos/pernas
	# estiverem certas.
	var head_idx := _male_skeleton.find_bone("DEF-spine.006")
	if head_idx >= 0:
		_male_skeleton.set_bone_pose_scale(head_idx, Vector3(0.001, 0.001, 0.001))
	# V-VAL-12: o cabelo dele (hair_001/hair) é malha ESTÁTICA, sem
	# skinning — fica na posição de repouso (0, 1,66) e flutua como uma
	# massa escura destacada em toda pose que não é em pé. Esconde.
	# V-VAL-14 / BV-06: o rosto barbado dele NÃO some com a escala 0,001
	# no osso (provado: a pele do rosto pesa só 0,05 no osso da cabeça e
	# é dirigida pelos ossos faciais sob o pescoço). O V30 é POV — o
	# parceiro nunca mostra o rosto (§2.30.1) — então a cabeça some
	# escondendo a malha do rosto (head_009: rosto, barba, olhos,
	# dentes e o cabelo com skin, tudo num só nó). O visualizador
	# standalone do masculino não passa por aqui e mantém a cabeça.
	var face_roles: Array = []
	if _male_profile != null:
		face_roles.append(str(_male_profile.mesh_roles.get("face", "")))
	face_roles.append("head_009")
	var hidden_male_head := 0
	for node in _male_model.find_children("*", "MeshInstance3D", true, false):
		var nm := String(node.name)
		var hide := nm == "hair_001" or nm == "hair"
		if not hide:
			for role in face_roles:
				if not String(role).is_empty() and nm.contains(String(role)):
					hide = true
					break
		if hide:
			(node as MeshInstance3D).visible = false
			hidden_male_head += 1
	print("[PoseStage] cabeca do masculino escondida: %d malhas" % hidden_male_head)
	# ride: maos sob as nadegas como no video (Lucas 2026-12-16) — curl
	# menor; retos p/ cima liam garra no zoom posterior.
	# Titjob (frente 7): mao dele em concha ja no repouso (dedos
	# abertos/espalmados liam garra na vista frontal); o aperto
	# fecha o resto (curl do controle compoe sobre esta base).
	var male_curl := {"01": 1.05, "02": 1.15, "03": 0.95}
	if _pose_id in ["ass", "amazon", "boner", "cum", "blow", "blow_grossa"]:
		# Agarre sem garra (loop-4ddd9fe): curl de palco 1,05/1,15/0,95
		# lia dedos em gancho na banda; base menor + fechamento do
		# controle ao agarrar.
		male_curl = {"01": 0.55, "02": 0.65, "03": 0.50}
	elif _pose_id == "ride" or _pose_id == "titjob":
		# ride: mao fora da nadega. titjob: sem aperto inicial.
		male_curl = {"01": 0.35, "02": 0.40, "03": 0.28}
	var curl_mul := 1.0
	if has_meta("male_curl_mul"):
		curl_mul = float(get_meta("male_curl_mul"))
	for seg in male_curl.keys():
		male_curl[seg] = float(male_curl[seg]) * curl_mul
	_snap_finger_to_rest()
	_curl_fingers(_male_skeleton, male_curl)
	# Frente B: braco mais grosso (escala perpendicular; comprimento e
	# cotovelo/mao intactos). Dedo nao se encurta por escala: o osso
	# senta no volume e o fechamento e giro.
	for arm_bone in ["DEF-upper_arm.L", "DEF-upper_arm.R", "DEF-hand.L", "DEF-hand.R"]:
		var thick := 1.26 if arm_bone.contains("upper_arm") else (0.60 if _pose_id == "ride" else 0.79)
		var arm_idx := _male_skeleton.find_bone(arm_bone)
		if arm_idx >= 0:
			var cur_scale := _male_skeleton.get_bone_pose_scale(arm_idx)
			_male_skeleton.set_bone_pose_scale(arm_idx, Vector3(cur_scale.x * thick, cur_scale.y, cur_scale.z * thick))
	if _pose_id == "titjob":
		# Rosto dela colado no peito dele (Lucas 2026-12-16): olho dela a
		# 62 mm do osso do peito dele, tronco quase ereto (9 deg). Reclina
		# a coluna dele ~34 deg p/ tras (ele sentado recuado/deitado, como
		# o comentario da cadeira ja dizia) antes do IK das maos nos
		# joelhos: pelve/peca nao se movem, peito sai da cara dela.
		for spine_bone in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003"]:
			var sbi := _male_skeleton.find_bone(spine_bone)
			if sbi >= 0:
				_spin_bone(sbi, Vector3.RIGHT, 0.20)
	_seat_male_limbs()
	_hide_male_clothes()
	_override_male_albedo()
	# Curl do palco, uma vez, antes de qualquer _drive_motion. O reapply
	# restaura estas rotacoes; capturar depois do drive gravava o curl dobrado.
	for finger in ["f_index", "f_middle", "f_ring", "f_pinky"]:
		for seg in ["01", "02", "03"]:
			for sfx in [".L", ".R"]:
				var bn := "DEF-%s.%s%s" % [finger, seg, sfx]
				var fi := _male_skeleton.find_bone(bn)
				if fi >= 0:
					_male_finger_base[bn] = _male_skeleton.get_bone_pose_rotation(fi)
	for sfx in [".L", ".R"]:
		var hbi := _male_skeleton.find_bone("DEF-hand" + sfx)
		if hbi >= 0:
			_male_hand_rot[sfx] = _male_skeleton.get_bone_pose_rotation(hbi)
	if _pose_id == "titjob":
		_add_titjob_chair()
	if _pose_id == "ride":
		_add_ride_desk()
	_build_male_hands_only()
	print("[PoseStage] masculino carregado: %d ossos na base" % _male_bone_index.size())


## Blow: pulso na nuca, lados de tras. Offsets no DEF-spine.006 dela,
## o ponto da pele mais perto de cada mao em t=0, 40 mm para fora.
## Antes: mao L a 142 mm da pele, R a 376 mm. A malha do braco
## ficou a 46 mm (t=0), sem cruzar. O giro cheio do dedo entrava
## na cabeca; fica um passo de 0,45 a partir da rotacao autorada.
## Nuca: alvo no lado oposto a camera, ~0,20 m do osso da cabeca.
## Se o pulso fica a mais de 80 mm, volta o alvo antigo (lado da camera,
## alcance medido). Nao acumula: a pose do braco e salva e restaurada.
func _seat_blow_hands() -> void:
	if _skeleton == null or _male_skeleton == null:
		return
	var hi := _skeleton.find_bone("DEF-spine.006")
	if hi < 0:
		return
	var head_g := _skeleton.global_transform * _skeleton.get_bone_global_pose(hi)
	var old := {
		"L": Vector3(-0.101, 0.186, 0.113),
		"R": Vector3(0.091, 0.171, 0.130),
	}
	var nuca := {}
	if _camera != null:
		var cam_l: Vector3 = head_g.affine_inverse() * _camera.global_position
		var away: Vector3 = -cam_l
		away.y *= 0.25
		if away.length() < 0.02:
			away = Vector3(0.0, 0.0, -1.0)
		away = away.normalized()
		var side_l := Vector3(-away.z, 0.0, away.x)
		if side_l.length() < 0.1:
			side_l = Vector3(1.0, 0.0, 0.0)
		side_l = side_l.normalized()
		nuca["L"] = away * 0.155 + side_l * 0.09 + Vector3(0.0, -0.02, 0.0)
		nuca["R"] = away * 0.155 - side_l * 0.09 + Vector3(0.0, -0.02, 0.0)
	# blow_grossa: mao do lado da camera sai do rosto (desce p/ a
	# propria coxa dele); a de tras mira a nuca mais perto. Na blow
	# herdada as duas tentam a nuca e a da camera cai no alvo antigo
	# cobrindo a boca (medido 45-58 mm da pele, sem tocar).
	var cam_side := ""
	if _pose_id == "blow_grossa" and _camera != null:
		var to_cam := (_camera.global_position - head_g.origin).normalized()
		var dot_l := ((head_g * (old["L"] as Vector3)) - head_g.origin).dot(to_cam)
		var dot_r := ((head_g * (old["R"] as Vector3)) - head_g.origin).dot(to_cam)
		cam_side = "L" if dot_l >= dot_r else "R"
	for side in ["L", "R"]:
		var use_nuca := nuca.has(side)
		var target: Vector3 = head_g * (nuca[side] as Vector3) if use_nuca else head_g * (old[side] as Vector3)
		if _pose_id == "blow_grossa" and side == cam_side:
			var thigh_w := _bone_world(_male_skeleton, "DEF-thigh." + side)
			if thigh_w != Vector3.ZERO:
				# Mao da camera na propria coxa dele, fora do rosto
				# (alvo baixo/joelho inalcancavel p/ o IK: erro 349-433 mm
				# medido; na coxa o erro fica em 48 mm).
				target = thigh_w + Vector3(0.0, -0.06, 0.06)
				use_nuca = false
				for _pass_t in 2:
					_ik_hand(side, target)
				var hs_t: String = "." + side
				var hand_t := _male_skeleton.find_bone("DEF-hand" + hs_t)
				if hand_t >= 0 and _male_hand_rot.has(hs_t):
					_male_skeleton.set_bone_pose_rotation(hand_t, _male_hand_rot[hs_t])
				if has_meta("seal_log"):
					var wrist_t := _bone_world(_male_skeleton, "DEF-hand." + side)
					print("[seal] mao %s coxa pulso=%s alvo=%s err=%.0fmm" % [side, str(wrist_t), str(target), wrist_t.distance_to(target) * 1000.0])
				continue
		if use_nuca:
			var saved := _arm_rot_save(side)
			for _pass in 2:
				_ik_hand(side, target)
			var err := _bone_world(_male_skeleton, "DEF-hand." + side).distance_to(target)
			if err > (0.16 if _pose_id == "blow_grossa" else 0.12):
				_arm_rot_restore(saved)
				use_nuca = false
				if _pose_id == "blow_grossa":
					# Nuca inalcancavel p/ o IK: alvo antigo lia garra
					# flutuando ao lado da cabeca (pulso a 105 mm do alvo).
					# Desce p/ a propria coxa, fora do rosto dela.
					var thigh_w2 := _bone_world(_male_skeleton, "DEF-thigh." + side)
					target = thigh_w2 + Vector3(0.0, -0.06, 0.06) if thigh_w2 != Vector3.ZERO else head_g * (old[side] as Vector3)
				else:
					target = head_g * (old[side] as Vector3)
				for _pass2 in 2:
					_ik_hand(side, target)
		else:
			for _pass3 in 2:
				_ik_hand(side, target)
		var hs: String = "." + side
		var hand_i := _male_skeleton.find_bone("DEF-hand" + hs)
		if hand_i >= 0 and _male_hand_rot.has(hs):
			_male_skeleton.set_bone_pose_rotation(hand_i, _male_hand_rot[hs])
		var finger: String = "DEF-f_middle.01." + side
		var aim_at: Vector3 = target if use_nuca else head_g.origin
		if _male_skeleton.find_bone(finger) >= 0:
			_aim_bone("DEF-hand." + side, finger, aim_at, 0.70)
		if has_meta("seal_log"):
			var wrist := _bone_world(_male_skeleton, "DEF-hand." + side)
			var cam_dot := 0.0
			if _camera != null:
				var to_cam := (_camera.global_position - head_g.origin).normalized()
				cam_dot = (wrist - head_g.origin).dot(to_cam)
			print("[mao] ", side, " nuca ", use_nuca, " pulso_alvo_mm ", snapped(wrist.distance_to(target) * 1000.0, 1.0), " para_cam_mm ", snapped(cam_dot * 1000.0, 1.0))


func _arm_rot_save(side: String) -> Dictionary:
	var out := {}
	if _male_skeleton == null:
		return out
	for bn in ["DEF-upper_arm.", "DEF-forearm.", "DEF-hand."]:
		var nm: String = String(bn) + side
		var i: int = _male_skeleton.find_bone(nm)
		if i >= 0:
			out[nm] = _male_skeleton.get_bone_pose_rotation(i)
	return out


func _arm_rot_restore(saved: Dictionary) -> void:
	if _male_skeleton == null:
		return
	for nm in saved.keys():
		var i: int = _male_skeleton.find_bone(String(nm))
		if i >= 0:
			_male_skeleton.set_bone_pose_rotation(i, saved[nm])
	_male_skeleton.force_update_all_bone_transforms()

## Maos e pes dele, sem tocar a malha dela. Ride: maos ao lado das
## coxas dele, abaixo da nadega (o video nao poe mao na nadega).
## Titjob: maos nos joelhos dele, sem aperto inicial. Amazon: pes no
## chao — estavam 11 cm no ar. A pelve dele nao translada, entao a
## peca continua ligada.
func _seal_blow_mouth() -> void:
	if _skeleton == null or _penis == null or _piece_axis.length() < 0.5:
		_reapply_male_hands()
		return
	# Mira ANTES de labios/lingua: os ossos do labio movem o anel de
	# entrada da garganta e a remira depois deslocava a glande 5,2 mm
	# do eixo (era 1,1 mm em d6b9831). Depois prende o anel na haste.
	_update_blow_aim()
	_apply_inserted_bend()
	_jaw_physics()
	_shape_blow_lips()
	_press_blow_tongue()
	_skeleton.force_update_all_bone_transforms()
	if _penis_skeleton != null:
		_penis_skeleton.force_update_all_bone_transforms()
	_reapply_male_hands()
	_blow_pin_ring()


## Fisica de contato da mandibula (V4): alvo = abertura autorada
## da pose; mola-amortecedor a 240 Hz (4 subpassos) persegue o
## alvo com atraso/overshoot de contato real, clamp 0..1 = limite
## anatomico. Aplica so o delta fisico-autorado, teto +-0,06 rad,
## no osso da mandibula — nenhum vertice do rosto e empurrado.
func _jaw_physics() -> void:
	if _pose == null or not _pose.has_method("lip_fraction") or not _pose.has_method("frame_for_time"):
		return
	var target: float = clampf(_pose.lip_fraction(_pose.frame_for_time(_time)), 0.0, 1.0)
	if not _jaw_phys_init:
		_jaw_phys = target
		_jaw_phys_init = true
	var dt := 1.0 / 240.0
	for _i in 4:
		var acc := 180.0 * (target - _jaw_phys) - 22.0 * _jaw_vel
		_jaw_vel += acc * dt
		_jaw_phys = clampf(_jaw_phys + _jaw_vel * dt, 0.0, 1.0)
	var delta_rad := clampf((_jaw_phys - target) * 0.10, -0.06, 0.06)
	var ji := _skeleton.find_bone("DEF-jaw")
	if ji >= 0 and absf(delta_rad) > 0.0005:
		var q := _skeleton.get_bone_pose_rotation(ji)
		_skeleton.set_bone_pose_rotation(ji, q * Quaternion(Vector3.RIGHT, delta_rad))
	if has_meta("seal_log"):
		print("[fisica] mandibula alvo ", snapped(target, 0.01), " fisica ", snapped(_jaw_phys, 0.01), " delta_mrad ", snapped(delta_rad * 1000.0, 0.1))


func _shape_blow_lips() -> void:
	if _pose == null or not _pose.has_method("lip_fraction") or not _pose.has_method("frame_for_time"):
		return
	var frac: float = _pose.lip_fraction(_pose.frame_for_time(_time))
	# 0,15 da abertura autorada: o anel existe para dilatar, a boca nao fica aberta.
	var extra := 0.15 * (1.0 - frac)
	if _pose_id == "blow_grossa":
		extra *= 0.25 # boca ja autorada; nao abrir mais o rosto
	if extra < 0.001:
		return
	for bn in ["DEF-lip.B.L", "DEF-lip.B.R"]:
		var i := _skeleton.find_bone(bn)
		if i >= 0:
			var p := _skeleton.get_bone_pose_position(i)
			p.y -= 0.062 * extra
			_skeleton.set_bone_pose_position(i, p)
	for bn in ["DEF-lip.T.L", "DEF-lip.T.R"]:
		var i := _skeleton.find_bone(bn)
		if i >= 0:
			var p := _skeleton.get_bone_pose_position(i)
			p.y += 0.028 * extra
			_skeleton.set_bone_pose_position(i, p)


func _press_blow_tongue() -> void:
	if _pose == null or not _pose.has_method("lip_fraction"):
		return
	var frac: float = _pose.lip_fraction(_pose.frame_for_time(_time))
	# Lingua sob a haste o ciclo inteiro (ref d9988248), ponta visivel
	# na fase rasa: pressao minima mesmo com a boca aberta no pico.
	var press_raw := clampf(1.20 - frac, 0.45, 1.0)
	var press := clampf(press_raw * press_raw * (3.0 - 2.0 * press_raw) / 0.75, 0.35, 1.0)
	var root_i := _skeleton.find_bone("DEF-tongue")
	if root_i < 0:
		return
	# +Y local entra na boca. -Y avanca a ponta. -Z desce ao labio inferior.
	# Noite R1 (refs novas): pressao um pouco maior para a ponta ler
	# junto ao labio inferior na fase rasa (medida ponta->labio 24-27 mm).
	var p := _skeleton.get_bone_pose_position(root_i)
	p += Vector3(0.0, -0.022 * press, -0.012 * press)
	_skeleton.set_bone_pose_position(root_i, p)


func _blow_snapshot() -> void:
	if _blow_snap_done or _model == null:
		return
	_blow_snap_done = true
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		var mesh := mi.mesh as ArrayMesh
		var pack := {}
		for s in mesh.get_surface_count():
			var mat := mesh.surface_get_material(s)
			var nm := String(mat.resource_name) if mat != null else ""
			if nm != "skin.lips" and nm != "skin.face.003" and nm != "canal.garganta" and nm != "mouth" and nm != "teeth.002" and nm != "tongue":
				continue
			var arr: Array = mesh.surface_get_arrays(s)
			var sidx := (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).duplicate()
			var nv: int = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var adj: Array = []
			adj.resize(nv)
			for ai in nv:
				adj[ai] = PackedInt32Array()
			for ti in range(0, sidx.size() - 2, 3):
				for e in 3:
					var va: int = sidx[ti + e]
					var vb: int = sidx[ti + (e + 1) % 3]
					if va < 0 or vb < 0 or va >= nv or vb >= nv:
						continue
					if not (adj[va] as PackedInt32Array).has(vb):
						(adj[va] as PackedInt32Array).append(vb)
					if not (adj[vb] as PackedInt32Array).has(va):
						(adj[vb] as PackedInt32Array).append(va)
			pack[s] = {
				"v": (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate(),
				"b": (arr[Mesh.ARRAY_BONES] as PackedInt32Array).duplicate(),
				"w": (arr[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array).duplicate(),
				"idx": sidx,
				"adj": adj,
				"mat": nm,
			}
		if not pack.is_empty():
			_blow_snap[mi.get_instance_id()] = pack



## Labios da malha original (snapshot) skinados: ler do override fazia o
## centro do anel oscilar (lip_c y 0,43-0,89 entre quadros medidos) e a
## origem da haste ir junto, furando bochecha num quadro e nao no outro.
func _blow_lips_snapshot() -> PackedVector3Array:
	var out := PackedVector3Array()
	if _model == null or _skeleton == null:
		return out
	_blow_snapshot()
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var id := mi.get_instance_id()
		if not _blow_snap.has(id) or mi.skin == null:
			continue
		var xf := _bind_xf(mi, _skeleton)
		var pack: Dictionary = _blow_snap[id]
		for s in pack.keys():
			if String(pack[s]["mat"]) != "skin.lips":
				continue
			var src: PackedVector3Array = pack[s]["v"]
			var bones: PackedInt32Array = pack[s]["b"]
			var weights: PackedFloat32Array = pack[s]["w"]
			var per := bones.size() / maxi(src.size(), 1)
			for vi in src.size():
				out.append(_blow_skin_one(src[vi], bones, weights, per, vi, xf))
	return out

func _blow_frame_basis(piece: PackedVector3Array, lips: PackedVector3Array) -> Dictionary:
	var axis := _piece_axis.normalized()
	var lip_c := _vmean(lips)
	# Origem = centro LOCAL da haste na boca. A linha do eixo global
	# passava 50-84 mm do centro dos labios (dobra/escala da peca) e
	# o anel pinava ao redor do centro errado, furando a bochecha.
	var acc := Vector3.ZERO
	var nacc := 0
	for pp in piece:
		if pp.distance_to(lip_c) < 0.06:
			acc += pp
			nacc += 1
	var pcen := _vmean(piece)
	var origin := acc / float(nacc) if nacc > 8 else pcen + axis * ((lip_c - pcen).dot(axis))
	var side := axis.cross(Vector3.UP)
	if side.length() < 0.2:
		side = axis.cross(Vector3.RIGHT)
	side = side.normalized()
	var upv := side.cross(axis).normalized()
	return {"axis": axis, "origin": origin, "side": side, "up": upv, "lip_c": lip_c}


func _blow_shaft_bins(piece: PackedVector3Array, fr: Dictionary, along_c := 0.0) -> Array:
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	var bins: Array = []
	bins.resize(16)
	for i in 16:
		bins[i] = []
	for p in piece:
		var relp: Vector3 = p - origin
		if absf(relp.dot(axis) - along_c) > 0.035:
			continue
		var radialp := relp - axis * relp.dot(axis)  # raio no plano do anel
		var ang := atan2(radialp.dot(upv), radialp.dot(side))
		var ia := clampi(int(floor((ang + PI) / TAU * 16.0)), 0, 15)
		(bins[ia] as Array).append(radialp.length())
	var rads: Array = []
	rads.resize(16)
	var filled: Array = []
	for i in 16:
		var acc: Array = bins[i]
		if acc.is_empty():
			rads[i] = -1.0
		else:
			acc.sort()
			rads[i] = float(acc[int(float(acc.size() - 1) * 0.95)])
			filled.append(rads[i])
	if filled.is_empty():
		return rads
	filled.sort()
	# Raio circular unico = maior setor: a seccao da haste e redonda e a
	# variacao por setor e dobra/origem fora do centro; meta por setor
	# subestimava e o triangulo vizinho furava (face 2370 cruzamentos
	# em aabb8a0, cavidade v1 por setor piorou p/ 2410).
	var rmax := 0.0
	for v in filled:
		rmax = maxf(rmax, float(v))
	for i in 16:
		rads[i] = rmax
	return rads



## Curva da garganta (Lucas 2026-12-16): o tubo nao e a placa
## diagonal autorada no GLB (ponta 23,3 mm lateral do eixo da pele
## no maximo do ciclo, tubo grosso descendo ate o peito no raio-X).
## A garganta alarga e curva acompanhando a peca: linha central
## entra pelo eixo de contato (quase horizontal, centro dos labios)
## e desce pelo pescoco depois da ponta; raio = raio local da
## haste + folga fina que cresce ao aprofundar (alarga), afinando
## depois da ponta. A peca curva junto so inserida (ver
## _apply_inserted_bend); fora/saindo volta reta e dura.
func _garganta_drop(s_m: float) -> float:
	if s_m <= 0.060:
		var ang := deg_to_rad(6.0) * smoothstep(0.025, 0.060, s_m)
		return 0.065 * sin(ang)
	return 0.0068 + 0.045 * smoothstep(0.060, 0.180, s_m) # continuo c/ sin(6deg)*0,065


# Dobra 6deg (loop7 d887d09): 12deg jogava a ponta sob a mandibula
# (massa marrom separada pelo queixo na funda); 6deg mantem a curva
# da garganta e a haste some dentro da boca. 3/0deg expunham a
# lingua da malha como lamina rosa (pinagem removida abaixo).
func _garganta_bend_deg(depth_m: float) -> float:
	return 6.0 * smoothstep(0.025, 0.060, depth_m)


## Contato real do selo (Lucas 2026-12-17): labios/garganta comprimem
## levemente glande/haste onde selam, sem deformar o rosto. Perfil
## gaussiano ao longo do eixo: aperto maximo no plano dos labios,
## aperto menor na garganta inserida e leve volume deslocado logo
## fora da boca. Delta radial no mundo convertido ao repouso pelo
## osso dominante; snapshot original evita acumular entre frames.
func _blow_compress_piece(fr: Dictionary, canal_depth: float) -> void:
	if _penis == null or _penis_skeleton == null:
		return
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var deep := clampf(canal_depth / 0.126, 0.0, 1.0)
	var seal_amt := lerpf(0.090, 0.130, deep) # loop10 fisica selo comprime mais # rasa glande no selo, funda haste
	var max_mm := 0.0
	for node in _penis.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		var id := mi.get_instance_id()
		var mesh := mi.mesh as ArrayMesh
		if not _piece_snap.has(id):
			var pack := {}
			for si in mesh.get_surface_count():
				var arr0: Array = mesh.surface_get_arrays(si)
				pack[si] = (arr0[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
			_piece_snap[id] = pack
		var xf := _bind_xf(mi, _penis_skeleton)
		var rebuilt := ArrayMesh.new()
		for si in mesh.get_surface_count():
			var arr: Array = mesh.surface_get_arrays(si)
			var src: PackedVector3Array = _piece_snap[id][si]
			var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			if src.is_empty() or bones.is_empty():
				rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
				rebuilt.surface_set_material(rebuilt.get_surface_count() - 1, mesh.surface_get_material(si))
				continue
			var per := bones.size() / src.size()
			var outv := src.duplicate()
			for vi in src.size():
				var world := _blow_skin_one(src[vi], bones, weights, per, vi, xf)
				var rel: Vector3 = world - origin
				var along := rel.dot(axis)
				if along < -0.09 or along > 0.17:
					continue
				var radial := rel - axis * along
				var r := radial.length()
				if r < 0.008:
					continue
				var g_seal := exp(-pow((along - 0.012) / 0.026, 2.0))
				var g_throat := exp(-pow((along - 0.085) / 0.042, 2.0)) * deep
				var g_bulge := exp(-pow((along + 0.038) / 0.020, 2.0))
				var frac := seal_amt * g_seal + 0.040 * g_throat - 0.022 * g_bulge
				if absf(frac) < 0.002:
					continue
				var delta_w := -radial * frac
				max_mm = maxf(max_mm, delta_w.length() * 1000.0)
				var dom := 0
				var best := -1.0
				for k in per:
					if weights[vi * per + k] > best:
						best = weights[vi * per + k]
						dom = bones[vi * per + k]
				var inv_basis := (xf[dom] as Transform3D).basis.inverse()
				outv[vi] = src[vi] + inv_basis * delta_w
			arr[Mesh.ARRAY_VERTEX] = outv
			rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			rebuilt.surface_set_material(rebuilt.get_surface_count() - 1, mesh.surface_get_material(si))
		mi.mesh = rebuilt
	_blow_compression_mm = max_mm
	if has_meta("seal_log"):
		print("[compressao] selo_mm ", snapped(max_mm, 0.1), " fracao ", snapped(seal_amt, 0.001), " profundidade_mm ", snapped(canal_depth * 1000.0, 0.1))


func _blow_pin_ring() -> void:
	_blow_snapshot()
	if _blow_snap.is_empty() or _model == null:
		return
	var piece := _blow_piece_verts()
	var lips := _blow_lips_snapshot()
	if piece.size() < 8 or lips.size() < 8:
		return
	var fr := _blow_frame_basis(piece, lips)
	var rads := _blow_shaft_bins(piece, fr)
	var rads_cache := {0: rads}
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	var lip_c: Vector3 = fr["lip_c"]
	var margin := 0.0012
	var canal_cl := _blow_centerline(piece, fr)
	var canal_tw := _canal_skin_target("garganta")
	var canal_depth := float(_canal_state.get("depth", 0.04))
	_blow_compress_piece(fr, canal_depth)
	var n_pin := 0
	var n_cheek := 0
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var id := mi.get_instance_id()
		if not _blow_snap.has(id) or mi.skin == null:
			continue
		var head_b := -1
		for bb in mi.skin.get_bind_count():
			if mi.skin.get_bind_name(bb) == "DEF-spine.006":
				head_b = bb
				break
		if head_b < 0:
			continue
		var xf := _bind_xf(mi, _skeleton)
		if head_b >= xf.size():
			continue
		var head_xf: Transform3D = xf[head_b]
		var pack: Dictionary = _blow_snap[id]
		for s in pack.keys():
			var mat_name := String(pack[s]["mat"])
			var is_lip := mat_name == "skin.lips"
			var is_canal := mat_name == "canal.garganta"
			var src: PackedVector3Array = pack[s]["v"]
			var bones: PackedInt32Array = (pack[s]["b"] as PackedInt32Array).duplicate()
			var weights: PackedFloat32Array = (pack[s]["w"] as PackedFloat32Array).duplicate()
			if src.is_empty() or bones.is_empty():
				continue
			var per := bones.size() / src.size()
			# Lucas 2026-12-16: nao alterar o rosto p/ caber a peca.
			# Cavidade so labio/lingua; face/boca/dentes intocados,
			# garganta (canal) alarga por dentro no pin abaixo.
			var is_cavity_mat := mat_name == "tongue" or mat_name == "skin.lips" or mat_name == "skin.face.003" # loop9: bochecha propria acompanha o selo
			if is_cavity_mat and _pose_id == "blow_grossa":
				var cav := _blow_cavity(src, bones, weights, per, pack[s]["idx"], pack[s]["adj"], mi.skin, head_b, head_xf, xf, fr, rads_cache, piece, mat_name)
				if not _blow_over.has(id):
					_blow_over[id] = {}
				_blow_over[id][int(s)] = {"v": cav["v"], "n": cav["n"]}
				if not _blow_bw.has(id):
					_blow_bw[id] = {}
				_blow_bw[id][int(s)] = {"b": cav["b"], "w": cav["w"]}
				n_pin += int(cav["n_pin"])
				continue
			if mat_name == "mouth" or mat_name == "teeth.002":
				# Interior da boca nao acompanha a peca grande e vazava
				# placa rosa/branca pela bochecha/nuca com o rosto
				# preservado: esconde so nesta pose, rosto intocado.
				if _pose_id == "blow_grossa" and mi.get_surface_override_material(int(s)) == null:
					var hide := StandardMaterial3D.new()
					hide.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					hide.albedo_color = Color(0, 0, 0, 0)
					hide.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					mi.set_surface_override_material(int(s), hide)
				continue
			if mat_name == "tongue":
				continue
			if _pose_id == "blow_grossa" and not is_lip and not is_canal:
				continue # rosto preservado: so labio sela e canal alarga
			var outv := src.duplicate()
			for vi in outv.size():
				var world := _blow_skin_one(outv[vi], bones, weights, per, vi, xf)
				if is_canal:
					# Tubo fino centrado na peca: cada vertice do tubo
					# autorado vai p/ o anel ao redor da linha central
					# real da haste (curvada inserida), na profundidade
					# de repouso dele; depois da ponta a linha central
					# curva p/ baixo pelo pescoco e o raio afina.
					var cdef: Dictionary = InternalAnatomy.CANALS["garganta"]
					var entry_rest: Vector3 = cdef["entry"]
					var axis_rest: Vector3 = (cdef["axis"] as Vector3).normalized()
					var s_rest := clampf((src[vi] - entry_rest).dot(axis_rest), 0.0, 0.240)
					var center: Vector3
					var tube_r: float
					# Ref 5e: a garganta alarga por dentro conforme a
					# profundidade — folga fina na rasa, abrindo ate
					# ~6 mm no fundo do engasgo (era 0,6-2,0 mm fixo).
					var widen := 0.0008 + 0.0050 * pow(clampf(canal_depth / 0.060, 0.0, 1.0), 1.15)
					# Entrada recolhida atras dos labios e tubo comprimido
					# ao longo do eixo: o anel de entrada no plano da boca
					# lia balao magenta no palco e a cauda autorada (240 mm)
					# virava aba pontuda atras do pescoco no perfil.
					if s_rest <= 0.085:
						var cl := _blow_cl_at(canal_cl, s_rest * 0.85 - 0.002)
						center = cl["center"]
						tube_r = clampf(float(cl["radius"]), 0.020, 0.062) + widen
						# Boca do tubo nasce selando atras do labio, nao
						# circulo cheio na frente do rosto.
						tube_r *= 0.40 + 0.60 * smoothstep(0.0, 0.070, s_rest)
					else:
						var cl85 := _blow_cl_at(canal_cl, 0.070)
						var d := s_rest - 0.085
						center = (cl85["center"] as Vector3) + axis * (d * 0.14) \
							- upv * ((_garganta_drop(s_rest) - _garganta_drop(0.085)) * 1.15)
						tube_r = lerpf(maxf(float(cl85["radius"]), 0.020) + widen,
							0.004, clampf(d / 0.070, 0.0, 1.0))
					# Angulo do anel preservado do tubo original: radial
					# em relacao ao centro autorado na mesma profundidade.
					# Angulo do anel no repouso do tubo (topologia
					# preservada, sem aba pontuda do centro autorado).
					var rel_rest: Vector3 = src[vi] - entry_rest
					var radial_rest: Vector3 = rel_rest - axis_rest * rel_rest.dot(axis_rest)
					var up_rest := Vector3.RIGHT.cross(axis_rest).normalized()
					var dx := 0.0
					var dy := -1.0
					if radial_rest.length() > 0.002:
						var rn := radial_rest.normalized()
						dx = rn.dot(Vector3.RIGHT)
						dy = rn.dot(up_rest)
					# Garganta oval, nao circulo: topo achatado p/ nao
					# subir ao olho no raio-X (raio da haste grossa +
					# folga punha o topo do anel na altura do olho);
					# fundo mantem volume acompanhando a peca.
					var ry := tube_r * (0.26 if dy > 0.0 else 0.30)
					var goal_c := center + side * dx * tube_r * 0.50 + upv * dy * ry
					outv[vi] = head_xf.affine_inverse() * goal_c
					var kc: int = 0
					while kc < per:
						bones[vi * per + kc] = head_b if kc == 0 else bones[vi * per + kc]
						weights[vi * per + kc] = 1.0 if kc == 0 else 0.0
						kc += 1
					n_pin += 1
					continue
				var rel: Vector3 = world - origin
				var along := rel.dot(axis)
				# Banda larga: labio interno/bochecha fora dos +-40 mm
				# antigos furavam no pico aberto (13,2 mm). Canal pinado
				# ao longo da profundidade: tubo estica ao diametro local.
				if is_canal:
					if along < -0.05 or along > 0.19:
						continue
				elif absf(along) > 0.075:
					continue
				if not is_lip and not is_canal:
					# blow_grossa: cavidade da boca autorada p/ a grossura —
					# verts da face mais fundo dentro do raio da haste sao
					# empurrados ao anel (antes so bochecha a <=16 mm do
					# anel; o interior cruzava a haste ~13 mm em toda fase).
					var face_dist := 0.09 if _pose_id == "blow_grossa" else 0.07
					if world.distance_to(lip_c) > face_dist:
						continue
					if _blow_eye_w(bones, weights, per, vi, mi.skin):
						continue
				var radial := rel - axis * along
				var r := radial.length()
				if r < 0.002:
					if not is_lip:
						continue
					radial = -upv
					r = 0.002
				var ang := atan2(radial.dot(upv), radial.dot(side))
				var ia := clampi(int(floor((ang + PI) / TAU * 16.0)), 0, 15)
				var bucket := int(round(along / 0.02))
				if not rads_cache.has(bucket):
					rads_cache[bucket] = _blow_shaft_bins(piece, fr, float(bucket) * 0.02)
				var goal_r: float = float((rads_cache[bucket] as Array)[ia]) + margin
				if goal_r < 0.01:
					continue
				var target_r := r
				var do_pin := false
				# Empurra para fora ate o anel: labio sela, bochecha enche
				# ao redor da haste, tubo estica. Nada e puxado para dentro
				# (o pull antigo da bochecha aumentava o cruzamento).
				var seal_r := goal_r + (0.010 if is_canal else (0.0030 if is_lip else 0.006))
				if is_lip or is_canal:
					if r < seal_r:
						target_r = seal_r
						do_pin = true
				elif _blow_cheek(bones, weights, per, vi, mi.skin) and r >= goal_r - (0.040 if _pose_id == "blow_grossa" else 0.016) and r < seal_r:
					# Bochecha so perto do anel: empurrar a face inteira
					# estica triangulos sobre a haste e cria cruzamento novo.
					target_r = seal_r
					do_pin = true
					n_cheek += 1
				if not do_pin:
					continue
				var goal := origin + axis * along + radial / r * target_r
				if goal.distance_to(world) > 0.30:
					continue
				outv[vi] = head_xf.affine_inverse() * goal
				var kk: int = 0
				while kk < per:
					if kk == 0:
						bones[vi * per] = head_b
						weights[vi * per] = 1.0
					else:
						weights[vi * per + kk] = 0.0
					kk += 1
				n_pin += 1
			if not _blow_over.has(id):
				_blow_over[id] = {}
			_blow_over[id][int(s)] = outv
			if not _blow_bw.has(id):
				_blow_bw[id] = {}
			_blow_bw[id][int(s)] = {"b": bones, "w": weights}
	_blow_flush()
	_update_lip_ring(fr, rads)
	if has_meta("seal_log"):
		_blow_log_gap(rads, fr, n_pin, n_cheek)



## Linha central da haste por fatia ao longo do eixo: centroide dos
## vertices da peca + raio maximo da fatia. A haste dobra inserida
## (segue a garganta); tubo reto ao redor do eixo reto cruzava a parede
## da meia no fundo, onde o centro real ja desviou do eixo.
func _blow_centerline(piece: PackedVector3Array, fr: Dictionary) -> Array:
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var out: Array = []
	for bi in range(-5, 9):
		var a0 := float(bi) * 0.02
		var acc := Vector3.ZERO
		var cnt := 0
		for pp in piece:
			var al := (pp - origin).dot(axis)
			if absf(al - a0) <= 0.02:
				acc += pp
				cnt += 1
		var center := origin + axis * a0
		if cnt > 8:
			center = acc / float(cnt)
			center = center - axis * ((center - origin).dot(axis) - a0)
		var rads: Array = []
		for pp in piece:
			var al2 := (pp - origin).dot(axis)
			if absf(al2 - a0) <= 0.02:
				var rad := pp - center
				rad = rad - axis * rad.dot(axis)
				rads.append(rad.length())
		rads.sort()
		var r90: float = float(rads[int(float(rads.size() - 1) * 0.98)]) if not rads.is_empty() else 0.0
		out.append({"along": a0, "center": center, "radius": r90})
	return out


func _blow_cl_at(cl: Array, along: float) -> Dictionary:
	if cl.is_empty():
		return {}
	if along <= float(cl[0]["along"]):
		return cl[0]
	for i in range(cl.size() - 1):
		var a0: float = cl[i]["along"]
		var a1: float = cl[i + 1]["along"]
		if along <= a1:
			var k := (along - a0) / maxf(a1 - a0, 1e-6)
			return {"center": (cl[i]["center"] as Vector3).lerp(cl[i + 1]["center"], k),
				"radius": lerpf(float(cl[i]["radius"]), float(cl[i + 1]["radius"]), k)}
	return cl[cl.size() - 1]

## Cavidade bucal da blow_grossa: a haste (raio p50 38-61 mm, max ~68)
## dentro da malha fechada do rosto cruzava o interior ~11-15 mm em toda
## fase (2370 cruzamentos em aabb8a0). Empurrar vertice solto ao anel
## radial piorou (2410/2543 medidos): a parede atras da boca e um disco;
## vertice perto do eixo empurrado radial vira espinho e o triangulo
## esticado cruza a haste em outro lugar. Mapeamento certo e meia:
## disco -> tubo. Vertice dentro do cilindro da haste vai p/ a parede do
## tubo (r = selo) e aprofunda proporcional a (selo - r): o centro da
## parede vira fundo da cavidade atras da glande, as linhas radiais do
## disco viram linhas ao longo do tubo, sem cruzar a haste. Vertice
## mapeado fica pinado; vizinho livre difunde (bochecha enche como massa,
## ref d9988248, sem espinho de queixo). Lingua so radial: pressiona sob
## a haste. Olho nao e mapeado direto, so recebe difusao. Normais
## recalculadas da superficie deslocada.
func _blow_cavity(src: PackedVector3Array, bones: PackedInt32Array, weights: PackedFloat32Array, per: int, sidx: PackedInt32Array, adj: Array, skin: Skin, head_b: int, head_xf: Transform3D, xf: Array, fr: Dictionary, rads_cache: Dictionary, piece: PackedVector3Array, mat_name: String) -> Dictionary:
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	var lip_c: Vector3 = fr["lip_c"]
	var cl := _blow_centerline(piece, fr)
	# R6 selo na borda externa (funda): na fase funda o plato da coroa
	# (raio ~68 mm medido) atravessa a pele do labio dos DOIS lados da
	# banda — dentro (along +9..+36) e fora (along -9..-28, onde a
	# coroa avanca alem do plano da boca): os verts alem da banda nao
	# sao pinados e a coroa cruza 12-14 tris (pior 5,3-6,6 mm, R1 §7;
	# localizado in-game na R6: al -14..-3, rad 7-42, peca 64-70).
	# Ate o fim do plato a banda do labio estende dos dois lados e o
	# selo usa o envelope local da coroa (raio da peca na profundidade
	# de chegada do vertice — a rota deep_r da R1 §11). Gate pela
	# profundidade: rasa/meio (t00/t25, 18/41 cruzamentos) ficam
	# byte-identicos; so a funda ativa. Banda ±14 mm simetrica da R1
	# era SEM gate e mediu 42/27 — pior em todas as fases.
	var deep_gate := smoothstep(0.050, 0.058, float(_canal_state.get("depth", 0.0)))
	# Bochecha acompanha o selo (Lucas: overlay e a propria bochecha
	# indo junto): avanco recolhe, retirada/succao projeta com a boca.
	var cheek_shallow := 0.0
	var cheek_suction := 0.0
	if _pose != null and _pose.has_method("engagement_fraction") and _pose.has_method("frame_for_time"):
		cheek_shallow = clampf(1.0 - float(_pose.engagement_fraction(_pose.frame_for_time(_time))), 0.0, 1.0)
		cheek_shallow = cheek_shallow * cheek_shallow * (3.0 - 2.0 * cheek_shallow)
	if _pose != null and _pose.has_method("frame_for_time") and _pose.has_method("_loop_phase"):
		var ccyc: float = float(_pose._loop_phase(_pose.frame_for_time(_time)))
		if ccyc > 0.5:
			cheek_suction = sin(TAU * (ccyc - 0.5))
	var cheek_follow := lerpf(-0.002, -0.015, cheek_shallow) - 0.005 * cheek_suction
	var corona_env := 0.0
	if mat_name == "skin.lips" and deep_gate > 0.0:
		var env_r: Array = []
		for pp in piece:
			var apl: float = (pp - origin).dot(axis)
			if apl > -0.006 and apl < 0.042:
				var rp: Vector3 = pp - origin
				rp = rp - axis * apl
				env_r.append(rp.length())
		if not env_r.is_empty():
			env_r.sort()
			corona_env = float(env_r[int(float(env_r.size() - 1) * 0.98)])
	var n := src.size()
	var worlds := PackedVector3Array()
	worlds.resize(n)
	var disp := PackedVector3Array()
	disp.resize(n)
	var pinned := PackedByteArray()
	pinned.resize(n)
	var active := PackedByteArray()
	active.resize(n)
	for vi in n:
		var world := _blow_skin_one(src[vi], bones, weights, per, vi, xf)
		worlds[vi] = world
		# Lingua da malha nao pina: pinada no raio da haste (~65 mm)
		# ela saia sob o queixo como lamina rosa; a ponta geometrica
		# sob a haste ja le na rasa (loop6).
		if mat_name == "tongue" or world.distance_to(lip_c) > 0.11:
			continue
		if mat_name == "skin.face.003" and _blow_eye_w(bones, weights, per, vi, skin):
			continue # bochecha acompanha, olho/palpebra intactos
		var rel: Vector3 = world - origin
		var along := rel.dot(axis)
		# Labio so perto da boca: banda larga esticava o punho p/ fora;
		# +/-9 mm (medido: +/-14 mm piorava o selo em todas as fases,
		# 42/27 contra 18-20/14 cruzamentos; +/-6 mm deixava a borda
		# externa cruzar na rasa, 48/46).
		var along_min := (-0.009 - 0.030 * deep_gate) if mat_name == "skin.lips" else (-0.02 if mat_name == "tongue" else -0.05)
		var along_max := (0.009 + 0.029 * deep_gate) if mat_name == "skin.lips" else (0.06 if mat_name == "tongue" else 0.10)
		if along < along_min or along > along_max:
			continue
		active[vi] = 1
		var at := _blow_cl_at(cl, along)
		if at.is_empty():
			continue
		var center: Vector3 = at["center"]
		var radial := world - center
		radial = radial - axis * radial.dot(axis)
		var r := radial.length()
		var goal_r: float = float(at["radius"])
		if goal_r < 0.01:
			continue
		# Labio/lingua encostam na haste (anel selado, ref d9988248);
		# parede/bochecha/dentes mantem folga p/ nao recriar cruzamento,
		# e a folga da parede abre com a profundidade (garganta alarga
		# por dentro, ref 5e).
		var deep_frac := clampf(float(_canal_state.get("depth", 0.0)) / 0.060, 0.0, 1.0)
		var seal_off := 0.0015 if mat_name == "skin.lips" else (0.0040 if mat_name == "tongue" else 0.010 + 0.003 * deep_frac)
		var seal_r := goal_r + seal_off
		# R6: na funda o selo do labio nao fica abaixo do envelope da
		# coroa (o plato ~68 mm atravessava a pele interna pinada a
		# ~60 mm — pior 5,3-6,6 mm medido na R1).
		if mat_name == "skin.lips" and corona_env > 0.0:
			seal_r = maxf(seal_r, corona_env + 0.0015)
		if mat_name == "skin.face.003" and r < seal_r + 0.004:
			continue # bochecha nao pina dentro da haste (amassava o rosto, candC)
		if r >= seal_r:
			# Bochecha cheia da referencia: massa ao redor da haste
			# empurrada p/ fora com queda suave (nao so o tubo da
			# cavidade). So face, perto da boca, sem olho (distancia
			# ao lip_c ja limita a 0,20 m; along limita a banda).
			if mat_name == "skin.face.003" and r < seal_r + 0.055 \
					and along > -0.07 and along < 0.09 and r > 0.004:
				var fall := 1.0 - (r - seal_r) / 0.055
				var bulge := 0.016 * deep_frac - 0.004 * cheek_suction
				disp[vi] = radial / r * bulge * fall * fall + axis * cheek_follow * fall
			continue
		var dir := radial / r if r > 0.004 else -upv
		if mat_name == "tongue" and dir.dot(upv) > -0.15:
			active[vi] = 0
			continue # lingua so pressiona por baixo, nao vira punho
		var target: Vector3
		if mat_name == "tongue" or mat_name == "skin.lips" or along > 0.085:
			# Lingua pressiona sob a haste; parede ja funda so abre caminho.
			target = center + dir * seal_r
		else:
			# Meia: parede do tubo seguindo a curva + fundo atras da glande.
			var deep := along + (seal_r - r) * 3.0
			var at_deep := _blow_cl_at(cl, deep)
			var c_deep: Vector3 = at_deep["center"] if not at_deep.is_empty() else center + axis * (deep - along)
			target = c_deep + dir * seal_r
		disp[vi] = target - world
		pinned[vi] = 1
	for _it in 40:
		var nd := disp.duplicate()
		for vi in n:
			if active[vi] == 0 or pinned[vi] == 1:
				continue
			var nb: PackedInt32Array = adj[vi] if vi < adj.size() else PackedInt32Array()
			if nb.is_empty():
				continue
			var acc := Vector3.ZERO
			for vj in nb:
				acc += disp[vj]
			nd[vi] = disp[vi] * 0.25 + (acc / float(nb.size())) * 0.75
		disp = nd
	var outv := src.duplicate()
	var n_pin := 0
	var inv := head_xf.affine_inverse()
	for vi in n:
		if disp[vi].length() < 0.0005:
			continue
		if disp[vi].length() > 0.35:
			disp[vi] = disp[vi].normalized() * 0.35
		if mat_name == "skin.face.003":
			# Bochecha: delta no repouso pelo osso dominante, pesos
			# originais intactos (reweight p/ cabeca amassava, candD).
			var dom := 0
			var best := -1.0
			for k in per:
				if weights[vi * per + k] > best:
					best = weights[vi * per + k]
					dom = bones[vi * per + k]
			outv[vi] = src[vi] + (xf[dom] as Transform3D).basis.inverse() * disp[vi]
		else:
			outv[vi] = inv * (worlds[vi] + disp[vi])
			for k in per:
				if k == 0:
					bones[vi * per] = head_b
					weights[vi * per] = 1.0
				else:
					weights[vi * per + k] = 0.0
		n_pin += 1
	var normals := PackedVector3Array()
	normals.resize(n)
	for ti in range(0, sidx.size() - 2, 3):
		var a: int = sidx[ti]
		var b: int = sidx[ti + 1]
		var c: int = sidx[ti + 2]
		if a < 0 or b < 0 or c < 0 or a >= n or b >= n or c >= n:
			continue
		var fn := (outv[b] - outv[a]).cross(outv[c] - outv[a])
		normals[a] += fn
		normals[b] += fn
		normals[c] += fn
	for vi in n:
		var ln := normals[vi].length()
		normals[vi] = normals[vi] / ln if ln > 1e-9 else Vector3(0, 0, 1)
	return {"v": outv, "n": normals, "b": bones, "w": weights, "n_pin": n_pin}

## Anel labial + ponta da lingua como GEOMETRIA (loop 02799cd): a
## pinagem de vertices selava em numero (labios 0 na maioria das
## fases) mas lia linha vermelha sob a haste, nao anel ao redor
## (ref d9988248: labios como anel selado acompanhando o diametro
## local, lingua por baixo pressionando, ponta visivel na fase
## rasa). Toro achatado no plano dos labios, raio = raio local da
## haste + 4 mm, e elipsoide achatado sob a haste avancando p/
## fora. Segue o frame do selo a cada quadro (desliza com o
## vaivem porque origin/axis sao do quadro). So poses orais.
func _make_unit_torus() -> ArrayMesh:
	# Labios naturais, nao toro: caminho assimetrico (arco superior
	# baixo, inferior mais fundo), tubo fino em cima e nas comissuras,
	# cheio embaixo, secao achatada contra o rosto e gradiente de cor
	# pele (borda externa) -> rosa (contato interno) por vertice.
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var idx := PackedInt32Array()
	var major := 64
	var minor := 20
	var skin := Color(0.94, 0.76, 0.68)
	var lip := Color(0.95, 0.79, 0.73) # palido como ref 5e/d9988248, nao vermelho (camada 2: menos saturado ainda)
	var inner := Color(0.93, 0.73, 0.69)
	for i in major + 1:
		var a := TAU * float(i) / float(major)
		var ca := cos(a)
		var sa := sin(a)
		var tube := 0.084 + 0.070 * pow(maxf(-sa, 0.0), 1.5) \
			 + 0.100 * maxf(sa, 0.0) - 0.014 * pow(absf(ca), 3.0) # loop9: arco superior cheio cobre massa marrom
		var center := Vector3(ca * 0.96, sa * (0.80 if sa > 0.0 else 0.96), 0.0)
		var radial := Vector3(ca, sa, 0.0)
		for j in minor + 1:
			var b := TAU * float(j) / float(minor)
			var cb := cos(b)
			var sb := sin(b)
			var axial := tube * 1.35 * sb
			if sb < 0.0:
				axial *= 0.35 # achata contra o rosto, sem argola saliente
			verts.append(center + radial * (tube * cb) + Vector3(0.0, 0.0, axial))
			normals.append(Vector3(radial.x * cb, radial.y * cb, sb).normalized())
			var col := lip
			if cb > 0.35:
				col = lip.lerp(skin, smoothstep(0.35, 1.0, cb) * 0.85)
			elif cb < -0.25:
				col = lip.lerp(inner, smoothstep(-0.25, -1.0, cb))
			if sa > 0.4:
				col = col.lerp(skin, 0.12 * sa) # loop8: labio superior rosa-palido legivel # labio superior palido sobre a glande (ref: labios palidos selados)
			colors.append(col)
	for i in major:
		for j in minor:
			var a0 := i * (minor + 1) + j
			var b0 := (i + 1) * (minor + 1) + j
			idx.append_array([a0, b0, a0 + 1, b0, b0 + 1, a0 + 1])
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_COLOR] = colors
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh

func _update_lip_ring(fr: Dictionary, rads: Array) -> void:
	if not _is_blow_pose() or rads.is_empty():
		return
	var shaft_r: float = float(rads[0])
	if shaft_r < 0.01:
		return
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	if _lip_ring == null:
		_lip_ring = MeshInstance3D.new()
		_lip_ring.name = "LipRing"
		_lip_ring.mesh = _make_unit_torus()
		var lip_mat := StandardMaterial3D.new()
		lip_mat.albedo_color = Color.WHITE
		lip_mat.vertex_color_use_as_albedo = true
		lip_mat.roughness = 0.74 # camada 2: menos plastico, labio de pele
		lip_mat.metallic_specular = 0.35
		_lip_ring.material_override = lip_mat
		_lip_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_lip_ring)
		_tongue_tip = MeshInstance3D.new()
		_tongue_tip.name = "TongueTip"
		var sph := SphereMesh.new()
		sph.radius = 1.0
		sph.height = 2.0
		sph.radial_segments = 24
		sph.rings = 12
		_tongue_tip.mesh = sph
		var tongue_mat := StandardMaterial3D.new()
		tongue_mat.albedo_color = Color(0.90, 0.52, 0.52)
		tongue_mat.cull_mode = BaseMaterial3D.CULL_DISABLED # base (side,up,axis) determinante negativo: sem isto a esfera some
		tongue_mat.roughness = 0.42
		_tongue_tip.material_override = tongue_mat
		_tongue_tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_tongue_tip)
		# Saliva visivel (ref d9988248): brilho molhado na haste +
		# fios escorrendo da boca. Elipsoides translucidos brilhantes,
		# sem tocar vertice do rosto; comprimento segue o vaivem e a
		# lubrificacao do canal (retirada estica o fio, mergulho recolhe).
		var saliva_mat := StandardMaterial3D.new()
		saliva_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		saliva_mat.cull_mode = BaseMaterial3D.CULL_DISABLED # base (side,up,axis) tem determinante negativo
		saliva_mat.albedo_color = Color(0.94, 0.99, 1.0, 0.07)
		saliva_mat.roughness = 0.03
		saliva_mat.metallic_specular = 1.0
		saliva_mat.emission_enabled = true
		saliva_mat.emission = Color(0.55, 0.72, 0.85)
		saliva_mat.emission_energy_multiplier = 0.025
		saliva_mat.render_priority = 10 # depois do lineart (SCREEN_TEXTURE apagava o transparente)
		var gloss_mat := saliva_mat.duplicate() as StandardMaterial3D
		gloss_mat.albedo_color = Color(0.94, 0.99, 1.0, 0.045)
		gloss_mat.emission_energy_multiplier = 0.015
		for i in 6: # +brilho largo haste +fio queixo (ref: brilho molhado largo)
			var drop := MeshInstance3D.new()
			drop.name = "Saliva%d" % i
			var dsph := SphereMesh.new()
			dsph.radius = 1.0
			dsph.height = 2.0
			dsph.radial_segments = 16
			dsph.rings = 8
			drop.mesh = dsph
			# O fio do queixo ja tem leitura forte: mantem o material original
			# quando os fios labio->glande e a gota ganham opacidade na retirada.
			drop.material_override = gloss_mat if i == 0 or i == 4 else (saliva_mat.duplicate() if i == 5 else saliva_mat)
			drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(drop)
			_saliva.append(drop)
	if _blush.is_empty():
		# Blush da referencia: mancha rosada translucida sobre a
		# bochecha cheia, sem tocar vertice do rosto. Elipsoide
		# achatado encostado na superficie, um por lado.
		# Shader radial: borda macia (elipsoide StandardMaterial lia
		# oval duro colado na bochecha). Camada 2 (refs novas): blush
		# largo e continuo bochechas+nariz, alpha maior — na base ele
		# quase nao lia no palco.
		var blush_shader := Shader.new()
		blush_shader.code = "shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_back, fog_disabled, shadows_disabled;\nvarying vec3 lp;\nvoid vertex() { lp = VERTEX; }\nvoid fragment() { float r = length(lp.xy); ALBEDO = vec3(0.99, 0.58, 0.56); ALPHA = pow(smoothstep(1.0, 0.0, r), 1.4) * 0.44; }"
		var blush_mat := ShaderMaterial.new()
		blush_mat.shader = blush_shader
		blush_mat.render_priority = 10 # depois do lineart (SCREEN_TEXTURE apagava o transparente)
		for i in 3: # bochechas + ponte do nariz (blush grande da ref)
			var cheek := MeshInstance3D.new()
			cheek.name = "Blush%d" % i
			var csph := SphereMesh.new()
			csph.radius = 1.0
			csph.height = 2.0
			csph.radial_segments = 24
			csph.rings = 12
			cheek.mesh = csph
			cheek.material_override = blush_mat
			cheek.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(cheek)
			_blush.append(cheek)
	if _clavicle.is_empty():
		var suck_shader := Shader.new()
		suck_shader.code = "shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_back, fog_disabled, shadows_disabled;\nvarying vec3 lp;\nvoid vertex() { lp = VERTEX; }\nvoid fragment() { float r = length(lp.xy); ALBEDO = vec3(0.72, 0.40, 0.38); ALPHA = pow(smoothstep(1.0, 0.0, r), 1.6) * 0.38; }\n"
		var suck_mat := ShaderMaterial.new()
		suck_mat.shader = suck_shader
		suck_mat.render_priority = 10
		for i in 2:
			var mark := MeshInstance3D.new()
			mark.name = "SuckMark%d" % i
			var msph := SphereMesh.new()
			msph.radius = 1.0
			msph.height = 2.0
			msph.radial_segments = 24
			msph.rings = 12
			mark.mesh = msph
			mark.material_override = suck_mat
			mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mark)
			_clavicle.append(mark)
	# Fase rasa primeiro: ela decide a projecao do anel (sucção).
	var depth := float(_canal_state.get("depth", 0.07))
	var shallow := 0.0
	if _pose != null and _pose.has_method("engagement_fraction") and _pose.has_method("frame_for_time"):
		shallow = clampf(1.0 - float(_pose.engagement_fraction(_pose.frame_for_time(_time))), 0.0, 1.0)
	# Continuidade sem salto (sandbox v2): smoothstep da fase rasa.
	shallow = shallow * shallow * (3.0 - 2.0 * shallow)
	# Succao (ref d9988248, segunda metade do ciclo): no pico de
	# sucção o anel projeta um pouco mais e a boca acompanha a peca
	# (centro puxa para a haste); o raio fecha — sempre sutil, sem
	# circulo solto na frente do rosto.
	var suction := 0.0
	if _pose != null and _pose.has_method("frame_for_time") \
			and _pose.has_method("_loop_phase"):
		var cyc: float = float(_pose._loop_phase(_pose.frame_for_time(_time)))
		if cyc > 0.5:
			suction = sin(TAU * (cyc - 0.5))
	# R8 sucção do fio (refs d9988248 t2.8/t3.4 s: fio estica na retirada
	# e a gota desce; 5edcd3fc t4.4 s: haste sai molhada): na retirada o
	# fio estica sobre a haste recém-exposta, rompe no fim do ciclo
	# (afina/recolhe) e a gota solta continua descendo; no mergulho
	# recolhe. Determinístico pela fase do loop — a sonda R8 mede por
	# fase; nada de vértice de rosto.
	var wet_exit := 0.0
	var snap := 0.0
	var cyc8 := 0.0
	if _pose != null and _pose.has_method("frame_for_time") \
			and _pose.has_method("_loop_phase"):
		cyc8 = float(_pose._loop_phase(_pose.frame_for_time(_time)))
		wet_exit = smoothstep(0.50, 0.78, cyc8) \
			* (1.0 - smoothstep(0.96, 1.00, cyc8)) # recolhe antes do wrap
		snap = smoothstep(0.86, 0.97, cyc8) # fim da retirada: rompe
	# Regra da succao (Lucas 2026-12-16, ref d9988248): o anel so
	# projeta p/ a frente quando a peca e puxada p/ fora — os labios
	# acompanham a retirada selando. No avanco/mergulho o anel
	# recolhe ao plano dos labios (levemente p/ dentro), sem circulo
	# estranho flutuando na frente do rosto. Na retirada o tubo
	# alonga no eixo (labio esticando) e o raio fecha um pouco
	# (succao), sem deformar vertice do rosto.
	# Anel na superficie da haste: fatores antigos punham o topo
	# ~28 mm do centro contra raio ~55 mm (anel dentro da secao,
	# boca lia pontos rosa). Agora sela no diametro local (ref 5e).
	var ring_r := clampf(shaft_r * 1.06, 0.062, 0.072) \
		* (1.0 - 0.03 * shallow - 0.02 * suction)
	var cam_dir0 := -axis
	if _camera != null:
		cam_dir0 = (_camera.global_position - origin).normalized()
	var cam_radial0 := cam_dir0 - axis * cam_dir0.dot(axis)
	cam_radial0 = cam_radial0.normalized() if cam_radial0.length() > 0.2 else side
	var ring_basis := Basis(side * ring_r * 0.94, upv * ring_r * lerpf(0.93, 0.99, shallow), # caminho 0,94/0,70-0,80: fatores levam o labio a superficie
		axis * ring_r * lerpf(0.88, 1.05, shallow)) # loop9: anel encostado na bochecha, sem flutuar
	var ring_c: Vector3 = origin.lerp(fr["lip_c"], 0.92 + 0.05 * suction) # camada 2: centro mais junto da boca; succao acompanha a retirada
	var ring_proj := lerpf(-0.007, -0.020, shallow) - 0.004 * suction # + dentro, - frente; projecao menor na rasa, sobe no pico de sucção (ref d9988248)
	_lip_ring.global_transform = Transform3D(ring_basis, ring_c + axis * ring_proj - upv * lerpf(0.004, 0.012, shallow)) # loop9: centro sobe na funda, arco superior cobre a massa marrom
	if _clavicle.size() == 2 and _skeleton != null:
		for i in 2:
			var cheek_w := _bone_world(_skeleton, "DEF-cheek.B.L" if i == 0 else "DEF-cheek.B.R")
			if cheek_w != Vector3.ZERO:
				var suck_amt := clampf(suction, 0.0, 1.0)
				var mscale := 0.25 + 0.75 * suck_amt
				_clavicle[i].visible = suck_amt > 0.08
				_clavicle[i].global_transform = Transform3D(
					Basis(side * 0.030 * mscale, upv * 0.020 * mscale, cam_dir0 * 0.006),
					cheek_w + cam_dir0 * 0.045 - upv * 0.010)
	# Lingua sob a haste: na fase rasa (profundidade baixa) avanca p/
	# fora do anel e cresce; no pico recolhe sob a haste (ref d9988248).
	# Camada 2: ponta maior e mais a frente na rasa — a ponta tem de
	# ficar visivel sob a haste (refs novas; d9988248 t=1,5 s).
	var tongue_basis := Basis(side * (0.020 + 0.004 * shallow),
		upv * (0.0080 + 0.0050 * shallow), axis * (0.014 + 0.012 * shallow))
	var tongue_pos := ring_c - axis * (0.018 + 0.034 * shallow) \
		- upv * (ring_r * lerpf(0.85, 1.08, shallow))
	_tongue_tip.global_transform = Transform3D(tongue_basis, tongue_pos)
	var cam_dir := -axis
	if _camera != null:
		cam_dir = (_camera.global_position - ring_c).normalized()
	var cam_radial := cam_dir - axis * cam_dir.dot(axis)
	cam_radial = cam_radial.normalized() if cam_radial.length() > 0.2 else side
	if _saliva.size() == 6:
		# Saliva translucida (Lucas julgou icicle branco na R22): retirada
		# so um pouco mais legivel que o filme base, sem placa branca.
		var exit_saliva := _saliva[1].material_override as StandardMaterial3D
		var exit_gloss := _saliva[0].material_override as StandardMaterial3D
		exit_saliva.albedo_color.a = lerpf(0.07, 0.15, wet_exit)
		exit_saliva.emission_energy_multiplier = lerpf(0.025, 0.055, wet_exit)
		exit_gloss.albedo_color.a = lerpf(0.045, 0.09, wet_exit)
		exit_gloss.emission_energy_multiplier = lerpf(0.015, 0.035, wet_exit)
		var lub := clampf(float(_canal_state.get("lubrication", 0.15)), 0.0, 1.0)
		var wet := 0.45 + 0.55 * lub
		# 0: brilho molhado ao longo da haste fora da boca (lubrificacao)
		# Camada 2 (refs novas): brilho mais longo e mais fraco — filme
		# de sheen continuo, nao ovals brancos no zoom.
		# R8: a haste recem-exposta na retirada sai molhada (ref
		# 5edcd3fc t4.4 s) — brilho ganha o termo da retirada.
		var gloss_len := 0.085 + 0.045 * shallow + 0.015 * wet_exit
		_saliva[0].global_transform = Transform3D(
			Basis(side * 0.0032, upv * 0.0009, axis * gloss_len * 0.32), # brilho largo translucido, nao placa
			ring_c - axis * (0.105 + gloss_len * 0.4) + upv * (ring_r * 0.18) + cam_radial * (ring_r * 0.80))
		# 1: fio escorrendo do labio inferior pela haste (estica na retirada)
		# Camada 2: fio mais grosso e mais curto — liga o labio a gota
		# sem o fio invisivel que deixava a gota solta no ar.
		# R8: na retirada o fio ESTICA sobre a haste recem-exposta
		# (+30 mm no pico), ROMPE no fim do ciclo (afina 40% e recolhe
		# metade do esticamento) — d9988248 t2.8→t3.4 s.
		var stretch := 0.030 * wet_exit * (1.0 - 0.5 * snap)
		var strand_len := ((0.014 + 0.028 * shallow) * wet) + stretch * 0.6
		var thin := 1.0 - 0.4 * snap
		_saliva[1].global_transform = Transform3D(
			Basis(side * 0.0020 * thin, upv * strand_len * 0.5, axis * 0.0020 * thin),
			ring_c - axis * (0.040 + 0.014 * shallow) + cam_radial * (ring_r * 0.94) - upv * (ring_r * 0.72 + strand_len * 0.5))
		# 2: gota na ponta do fio (menor, junto do fio — ref: gota no
		# labio inferior na retirada, nao blob flutuante)
		# R8: depois do rompimento a gota solta SEGUE DESCENDO (queda
		# própria +16 mm) e pinga no fim do ciclo (fade antes do wrap,
		# novo ciclo recomeça no lábio) — d9988248 t3.4 s.
		var fall := 0.016 * snap
		var dfade := 1.0 - 0.8 * smoothstep(0.96, 0.995, cyc8)
		_saliva[2].global_transform = Transform3D(
			Basis(side * 0.0022 * dfade, upv * 0.0038 * dfade, axis * 0.0022 * dfade),
			ring_c - axis * (0.040 + 0.014 * shallow) + cam_radial * (ring_r * 0.94) - upv * (ring_r * 0.72 + strand_len + 0.005 + fall))
		# 3: ponte fina de saliva labio->haste no canto da boca
		var bridge_len := 0.020 + 0.030 * shallow
		_saliva[3].global_transform = Transform3D(
			Basis(side * 0.0032, upv * 0.0032, axis * bridge_len * 0.5),
			ring_c - axis * (0.010 + bridge_len * 0.5) + cam_radial * (ring_r * 0.92) - upv * (ring_r * 0.38))
		# 4: segunda faixa de brilho molhado, lado inferior da haste
		_saliva[4].global_transform = Transform3D(
			Basis(side * 0.003, upv * 0.0009, axis * gloss_len * 0.28),
			ring_c - axis * (0.085 + gloss_len * 0.35) - upv * (ring_r * 0.30) + cam_radial * (ring_r * 0.86))
		# 5: fio escorrendo do queixo (ref: saliva pingando do queixo)
		# R8: acompanha a retirada (fio do queixo cresce com a haste
		# recem-exposta e recolhe ao romper).
		var chin_len := ((0.025 + 0.060 * shallow) * wet) \
			+ 0.012 * wet_exit * (1.0 - 0.5 * snap)
		_saliva[5].global_transform = Transform3D(
			Basis(side * 0.0012, upv * chin_len * 0.34, axis * 0.0012),
			ring_c + axis * 0.012 + cam_radial * (ring_r * 0.55) - upv * (ring_r * 1.05 + chin_len * 0.34))
	if _blush.size() == 3 and _skeleton != null:
		for i in 2:
			var side_name := "L" if i == 0 else "R"
			var cheek_b := _bone_world(_skeleton, "DEF-cheek.B." + side_name)
			var cheek_t := _bone_world(_skeleton, "DEF-cheek.T." + side_name)
			if cheek_b == Vector3.ZERO:
				continue
			var cheek_w := cheek_b.lerp(cheek_t, 0.55) if cheek_t != Vector3.ZERO else cheek_b
			var bx := upv.cross(cam_dir).normalized() * 0.074 # blush grande ref: cobre bochecha e ponte
			var by := cam_dir.cross(bx.normalized()).normalized() * 0.046
			_blush[i].global_transform = Transform3D(
				Basis(bx, by, cam_dir * 0.006),
				cheek_w + cam_dir * 0.050 + upv * 0.010 + bx.normalized() * (-0.020 if i == 0 else 0.020)) # bx aponta p/ esquerda da tela: sinal p/ dentro
		# Ponte do nariz: une as bochechas como na ref (blush continuo)
		var nose_w := (_bone_world(_skeleton, "DEF-cheek.T.L") + _bone_world(_skeleton, "DEF-cheek.T.R")) * 0.5
		if nose_w != Vector3.ZERO:
			var nbx := upv.cross(cam_dir).normalized() * 0.050
			var nby := cam_dir.cross(nbx.normalized()).normalized() * 0.031
			_blush[2].global_transform = Transform3D(
				Basis(nbx, nby, cam_dir * 0.006),
				nose_w + cam_dir * 0.050 + upv * 0.004)
	if has_meta("seal_log"):
		print("[anel] raio_mm ", snapped(ring_r * 1000.0, 0.1), " haste_mm ", snapped(shaft_r * 1000.0, 0.1),
			" proj_mm ", snapped(ring_proj * 1000.0, 0.1),
			" profundidade_mm ", snapped(depth * 1000.0, 0.1), " rasa ", snapped(shallow, 0.01))

func _blow_log_gap(rads: Array, fr: Dictionary, n_pin: int, n_cheek: int) -> void:
	var lips := _blow_verts("skin.lips")
	var piece := _blow_piece_verts()
	if lips.size() < 8 or piece.size() < 8:
		return
	var axis: Vector3 = fr["axis"]
	var origin: Vector3 = fr["origin"]
	var side: Vector3 = fr["side"]
	var upv: Vector3 = fr["up"]
	var lip_c: Vector3 = fr["lip_c"]
	var off := lip_c - origin
	off = off - axis * off.dot(axis)
	var gaps: Array = []
	var band: Array = []
	for p in lips:
		var rel: Vector3 = p - origin
		var along := rel.dot(axis)
		if absf(along) > 0.04:
			continue
		var radial := rel - axis * along
		var r := radial.length()
		band.append(r)
		var ang := atan2(radial.dot(upv), radial.dot(side))
		var ia := clampi(int(floor((ang + PI) / TAU * 16.0)), 0, 15)
		var gr: float = float(rads[ia])
		if gr > 0.01:
			gaps.append(r - gr)
	var shaft: Array = []
	for p in piece:
		var relp: Vector3 = p - origin
		if absf(relp.dot(axis)) > 0.035:
			continue
		shaft.append((relp - axis * relp.dot(axis)).length())
	if gaps.is_empty() or shaft.is_empty() or band.is_empty():
		return
	gaps.sort()
	band.sort()
	shaft.sort()
	var frame := _time
	var phase := -1.0
	var frac := -1.0
	if _pose != null and _pose.has_method("frame_for_time"):
		frame = _pose.frame_for_time(_time)
		phase = _pose._loop_phase(frame)
		frac = _pose.lip_fraction(frame)
	var p10g: float = float(gaps[int(float(gaps.size() - 1) * 0.10)])
	var pior: float = float(gaps[0])
	var anel: float = float(band[int(float(band.size() - 1) * 0.10)])
	var p50: float = float(shaft[shaft.size() / 2])
	var p90: float = float(shaft[int(float(shaft.size() - 1) * 0.90)])
	print("[selo] frame ", snapped(frame, 0.1), " fase ", snapped(phase, 0.01), " frac ", snapped(frac, 0.01), " anel_p10_mm ", snapped(anel * 1000.0, 0.1), " haste_p50_mm ", snapped(p50 * 1000.0, 0.1), " haste_p90_mm ", snapped(p90 * 1000.0, 0.1), " vao_p10_mm ", snapped(p10g * 1000.0, 0.1), " vao_pior_mm ", snapped(pior * 1000.0, 0.1), " fora_eixo_mm ", snapped(off.length() * 1000.0, 0.1), " n_pin ", n_pin, " n_cheek ", n_cheek)
	_blow_log_tongue()


func _blow_log_tongue() -> void:
	if _skeleton == null:
		return
	var ti := _skeleton.find_bone("DEF-tongue.002")
	var li := _skeleton.find_bone("DEF-lip.B.L")
	if ti < 0 or li < 0:
		return
	var tip := _skeleton.to_global(_skeleton.get_bone_global_pose(ti).origin)
	var lipb := _skeleton.to_global(_skeleton.get_bone_global_pose(li).origin)
	var lips := _blow_verts("skin.lips")
	var best := tip.distance_to(lipb)
	if lips.size() > 8:
		var c := _vmean(lips)
		for p in lips:
			if p.y > c.y:
				continue
			best = minf(best, tip.distance_to(p))
	print("[lingua] ponta_labio_mm ", snapped(best * 1000.0, 0.1), " ponta_osso_mm ", snapped(tip.distance_to(lipb) * 1000.0, 0.1))


func _blow_flush() -> void:
	if _model == null or _blow_over.is_empty():
		return
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var id := mi.get_instance_id()
		if not _blow_over.has(id) or mi.mesh == null or not (mi.mesh is ArrayMesh):
			continue
		var over: Dictionary = _blow_over[id]
		var bw: Dictionary = _blow_bw[id] if _blow_bw.has(id) else {}
		var mesh := mi.mesh as ArrayMesh
		var rebuilt := ArrayMesh.new()
		for s in mesh.get_surface_count():
			var arr: Array = mesh.surface_get_arrays(s)
			if over.has(s):
				if over[s] is Dictionary:
					arr[Mesh.ARRAY_VERTEX] = over[s]["v"]
					if (over[s] as Dictionary).has("n"):
						arr[Mesh.ARRAY_NORMAL] = over[s]["n"]
				else:
					arr[Mesh.ARRAY_VERTEX] = over[s]
			if bw.has(s):
				var rec: Dictionary = bw[s]
				arr[Mesh.ARRAY_BONES] = rec["b"]
				arr[Mesh.ARRAY_WEIGHTS] = rec["w"]
			rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			rebuilt.surface_set_material(rebuilt.get_surface_count() - 1, mesh.surface_get_material(s))
		mi.mesh = rebuilt


func _blow_skin_one(rest: Vector3, bones: PackedInt32Array, weights: PackedFloat32Array, per: int, vi: int, xf: Array) -> Vector3:
	var p := Vector3.ZERO
	var wsum := 0.0
	for k in per:
		var w := weights[vi * per + k]
		if w < 0.001:
			continue
		p += ((xf[bones[vi * per + k]] as Transform3D) * rest) * w
		wsum += w
	if wsum <= 0.0:
		return rest
	return p / wsum


func _blow_eye_w(bones: PackedInt32Array, weights: PackedFloat32Array, per: int, vi: int, skin: Skin, include_brow := true) -> bool:
	for k in per:
		var w := weights[vi * per + k]
		if w < 0.12:
			continue
		var bi: int = bones[vi * per + k]
		if bi < 0 or bi >= skin.get_bind_count():
			continue
		var nm: String = String(skin.get_bind_name(bi)).to_lower()
		if nm.contains("lid") or nm.contains("eye") or nm.contains("lash") or (include_brow and nm.contains("brow")):
			return true
	return false


func _blow_cheek(bones: PackedInt32Array, weights: PackedFloat32Array, per: int, vi: int, skin: Skin) -> bool:
	var best_w := 0.0
	var best := ""
	for k in per:
		var w := weights[vi * per + k]
		if w <= best_w:
			continue
		best_w = w
		var bi: int = bones[vi * per + k]
		if bi >= 0 and bi < skin.get_bind_count():
			best = skin.get_bind_name(bi).to_lower()
	return best.contains("cheek")


func _blow_verts(mat_name: String) -> PackedVector3Array:
	var out := PackedVector3Array()
	if _model == null or _skeleton == null:
		return out
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		var mesh := mi.mesh as ArrayMesh
		var xf := _bind_xf(mi, _skeleton)
		for s in mesh.get_surface_count():
			var mat := mesh.surface_get_material(s)
			if mat == null or String(mat.resource_name) != mat_name:
				continue
			var arr: Array = mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty():
				continue
			var per := bones.size() / verts.size()
			for vi in verts.size():
				out.append(_blow_skin_one(verts[vi], bones, weights, per, vi, xf))
	return out


func _blow_piece_verts() -> PackedVector3Array:
	var out := PackedVector3Array()
	if _penis == null or _penis_skeleton == null:
		return out
	for node in _penis.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null or not (mi.mesh is ArrayMesh):
			continue
		var xf := _bind_xf(mi, _penis_skeleton)
		var mesh := mi.mesh as ArrayMesh
		for s in mesh.get_surface_count():
			var arr: Array = mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty():
				continue
			var per := bones.size() / verts.size()
			for vi in verts.size():
				out.append(_blow_skin_one(verts[vi], bones, weights, per, vi, xf))
	return out


func _bind_xf(mi: MeshInstance3D, skel: Skeleton3D) -> Array:
	var bone_of := {}
	for i in skel.get_bone_count():
		bone_of[skel.get_bone_name(i)] = i
	var xf: Array = []
	xf.resize(mi.skin.get_bind_count())
	for b in mi.skin.get_bind_count():
		var bi: int = int(bone_of.get(mi.skin.get_bind_name(b), -1))
		xf[b] = Transform3D.IDENTITY if bi < 0 else skel.global_transform * skel.get_bone_global_pose(bi) * mi.skin.get_bind_pose(b)
	return xf


func _vmean(pts: PackedVector3Array) -> Vector3:
	var acc := Vector3.ZERO
	if pts.is_empty():
		return acc
	for p in pts:
		acc += p
	return acc / float(pts.size())

func _seat_male_limbs() -> void:
	if _male_skeleton == null:
		return
	var pel_i := _male_skeleton.find_bone("DEF-spine")
	if pel_i < 0:
		return
	var pel: Vector3 = _male_skeleton.to_global(_male_skeleton.get_bone_global_pose(pel_i).origin)
	if _pose_id == "ride":
		_ik_hand("L", pel + Vector3(0.22, 0.06, 0.02))
		_ik_hand("R", pel + Vector3(-0.22, 0.06, 0.02))
	elif _pose_id == "titjob":
		# Maos dele nas laterais, na altura dos seios dela e fora do
		# centro (2026-12-16): nos joelhos o braco cruzava a barriga
		# dela e tampava a peca vertical; e o aperto nunca alcancava o
		# seio (punho 194 mm abaixo do osso). Alvo no espaco do load
		# (o aim translada ele -41/-83 mm depois): punho final em
		# (+-0,30, 1,38, 0,16), sem aperto inicial; o offset do
		# controle leva ao contato lateral no aperto cheio.
		_ik_hand("L", Vector3(-0.30, 1.42, 0.24))
		_ik_hand("R", Vector3(0.30, 1.42, 0.24))
	elif _pose_id in ["amazon", "ass"]:
		_plant_foot_limited("L", _foot_bone_target_y())
		_plant_foot_limited("R", _foot_bone_target_y())


func _snap_finger_to_rest() -> void:
	# O dict da pose ainda grava a translacao de quando o osso nascia
	# ~13 cm abaixo do dedo. Sem este encaixe o giro explode a mao.
	if _male_skeleton == null:
		return
	for i in _male_skeleton.get_bone_count():
		var name := _male_skeleton.get_bone_name(i)
		if name.begins_with("DEF-f_") or name.begins_with("DEF-thumb") or name.begins_with("DEF-foot") or name.begins_with("DEF-toe"):
			_male_skeleton.set_bone_pose_position(i, _male_skeleton.get_bone_rest(i).origin)


func _bone_world(skel: Skeleton3D, name: String) -> Vector3:
	var idx := skel.find_bone(name)
	if idx < 0:
		return Vector3.ZERO
	return skel.to_global(skel.get_bone_global_pose(idx).origin)


func _ik_hand(side: String, target: Vector3) -> void:
	var upper := "DEF-upper_arm." + side
	var fore := "DEF-forearm." + side
	var hand := "DEF-hand." + side
	for _step in 6:
		_aim_bone(upper, fore, target, 0.55)
		_aim_bone(fore, hand, target, 0.7)
	_male_skeleton.force_update_all_bone_transforms()


## Amazon: o pe estava 109 mm acima da origem. O CCD antigo, sem
## limite, levava o pe a -240 mm. Aqui so o joelho gira, no sinal que
## desce, e para em y=0,02. A pelve nao se move.
## Osso do pe -> sola da malha: ~55-60 mm abaixo do osso nestas
## poses (medido exportando a pele posada); alvo do osso p/ sola ~0.
func _foot_bone_target_y() -> float:
	return float({"amazon": 0.055, "ass": 0.065, "boner": 0.055, "cum": 0.060}.get(_pose_id, 0.02))


func _plant_foot_limited(side: String, target_y: float = 0.02) -> void:
	var skel := _male_skeleton
	var shin := skel.find_bone("DEF-shin." + side)
	var foot := skel.find_bone("DEF-foot." + side)
	if shin < 0 or foot < 0:
		return
	var y0 := _bone_world(skel, "DEF-foot." + side).y
	var pel_before := _bone_world(skel, "DEF-spine")
	var saved: Quaternion = skel.get_bone_pose_rotation(shin)
	if y0 < target_y - 0.025:
		_raise_foot(side, shin, saved, pel_before, target_y)
		_level_toe(side)
		return
	if y0 <= target_y + 0.01:
		_level_toe(side)
		return
	var knee := _bone_world(skel, "DEF-shin." + side)
	var foot_p := _bone_world(skel, "DEF-foot." + side)
	var axis := (foot_p - knee).cross(Vector3(0, -1, 0))
	if axis.length() < 0.0001:
		return
	axis = axis.normalized()
	_spin_bone(shin, axis, 0.06)
	var y_plus := _bone_world(skel, "DEF-foot." + side).y
	skel.set_bone_pose_rotation(shin, saved)
	skel.force_update_all_bone_transforms()
	var sign := 1.0
	if y_plus >= y0 - 0.002:
		sign = -1.0
		_spin_bone(shin, axis, -0.06)
		var y_minus := _bone_world(skel, "DEF-foot." + side).y
		if y_minus >= y0 - 0.002:
			skel.set_bone_pose_rotation(shin, saved)
			skel.force_update_all_bone_transforms()
			print("[PoseStage] pe amazon ", side, " sem sinal que desca, y ", y0)
			return
	var guard := y0
	for _step in 10:
		var y_now := _bone_world(skel, "DEF-foot." + side).y
		if y_now <= target_y:
			break
		_spin_bone(shin, axis, sign * 0.05)
		var y_next := _bone_world(skel, "DEF-foot." + side).y
		if y_next < target_y - 0.03 or y_next > guard + 0.01:
			skel.set_bone_pose_rotation(shin, saved)
			skel.force_update_all_bone_transforms()
			print("[PoseStage] pe amazon ", side, " revertido, y ", y_next)
			return
		guard = y_next
	var pel_after := _bone_world(skel, "DEF-spine")
	if pel_before.distance_to(pel_after) > 0.002:
		skel.set_bone_pose_rotation(shin, saved)
		skel.force_update_all_bone_transforms()
		return
	print("[PoseStage] pe amazon ", side, " y ", y0, " -> ", _bone_world(skel, "DEF-foot." + side).y)


func _raise_foot(side: String, shin: int, saved: Quaternion, pel_before: Vector3, target_y: float = 0.02) -> void:
	var skel := _male_skeleton
	var knee := _bone_world(skel, "DEF-shin." + side)
	var foot_p := _bone_world(skel, "DEF-foot." + side)
	var axis := (foot_p - knee).cross(Vector3(0, 1, 0))
	if axis.length() < 0.0001:
		return
	axis = axis.normalized()
	var y0 := foot_p.y
	_spin_bone(shin, axis, 0.05)
	var sign := 1.0
	if _bone_world(skel, "DEF-foot." + side).y <= y0:
		skel.set_bone_pose_rotation(shin, saved)
		skel.force_update_all_bone_transforms()
		sign = -1.0
	var guard := y0
	for _step in 12:
		var y_now := _bone_world(skel, "DEF-foot." + side).y
		if y_now >= target_y - 0.01:
			break
		_spin_bone(shin, axis, sign * 0.05)
		var y_next := _bone_world(skel, "DEF-foot." + side).y
		if y_next < guard - 0.002:
			skel.set_bone_pose_rotation(shin, saved)
			skel.force_update_all_bone_transforms()
			print("[PoseStage] pe amazon ", side, " nao sobe, y ", y_now)
			return
		guard = y_next
	if pel_before.distance_to(_bone_world(skel, "DEF-spine")) > 0.002:
		skel.set_bone_pose_rotation(shin, saved)
		skel.force_update_all_bone_transforms()
		return
	print("[PoseStage] pe amazon ", side, " sobe ", y0, " -> ", _bone_world(skel, "DEF-foot." + side).y)


func _level_toe(side: String) -> void:
	var skel := _male_skeleton
	var foot := skel.find_bone("DEF-foot." + side)
	var toe := skel.find_bone("DEF-toe." + side)
	if foot < 0 or toe < 0:
		return
	var saved: Quaternion = skel.get_bone_pose_rotation(foot)
	var foot_p := _bone_world(skel, "DEF-foot." + side)
	var toe_p := _bone_world(skel, "DEF-toe." + side)
	var axis := (toe_p - foot_p).cross(Vector3(0, 1, 0))
	if axis.length() < 0.0001:
		return
	axis = axis.normalized()
	for _step in 8:
		toe_p = _bone_world(skel, "DEF-toe." + side)
		foot_p = _bone_world(skel, "DEF-foot." + side)
		if toe_p.y >= foot_p.y - 0.012:
			break
		var before := toe_p.y
		_spin_bone(foot, axis, 0.08)
		if _bone_world(skel, "DEF-toe." + side).y <= before:
			skel.set_bone_pose_rotation(foot, saved)
			skel.force_update_all_bone_transforms()
			_spin_bone(foot, axis, -0.08)
			if _bone_world(skel, "DEF-toe." + side).y <= before:
				skel.set_bone_pose_rotation(foot, saved)
				skel.force_update_all_bone_transforms()
				return


func _spin_bone(bi: int, world_axis: Vector3, ang: float) -> void:
	var skel := _male_skeleton
	var g: Transform3D = skel.get_bone_global_pose(bi)
	var local_axis: Vector3 = (g.basis.inverse() * (skel.global_transform.basis.inverse() * world_axis)).normalized()
	skel.set_bone_pose_rotation(bi, skel.get_bone_pose_rotation(bi) * Quaternion(local_axis, ang))
	skel.force_update_all_bone_transforms()


func _aim_bone(bone_name: String, child_name: String, target: Vector3, gain: float) -> void:
	_aim_bone_skel(_male_skeleton, bone_name, child_name, target, gain)


func _aim_bone_skel(skel: Skeleton3D, bone_name: String, child_name: String, target: Vector3, gain: float) -> void:
	if skel == null:
		return
	var bi := skel.find_bone(bone_name)
	var ci := skel.find_bone(child_name)
	if bi < 0 or ci < 0:
		return
	var origin: Vector3 = skel.to_global(skel.get_bone_global_pose(bi).origin)
	var child: Vector3 = skel.to_global(skel.get_bone_global_pose(ci).origin)
	var cur := child - origin
	var want := target - origin
	if cur.length() < 0.02 or want.length() < 0.02:
		return
	var axis := cur.normalized().cross(want.normalized())
	if axis.length() < 0.0001:
		return
	var ang := clampf(cur.angle_to(want) * gain, -0.35, 0.35)
	var g: Transform3D = skel.get_bone_global_pose(bi)
	var local_axis: Vector3 = (g.basis.inverse() * (skel.global_transform.basis.inverse() * axis.normalized())).normalized()
	var q := Quaternion(local_axis, ang)
	skel.set_bone_pose_rotation(bi, skel.get_bone_pose_rotation(bi) * q)
	skel.force_update_all_bone_transforms()


## Cama do blow (frente 4): com o aim, a pelve dele sobe p/ a altura
## da boca dela (delta +21 cm) e o corpo reclinado flutuava. Plataforma
## sob o quadril/tronco dele (topo y=0,44, pelve dele em y~0,57 apos o
## aim) le como ele sentado/deitado na beira da cama e ela ajoelhada
## no chao ao lado, como na referencia. So nesta pose; nao toca corpos.
func _add_blow_bed() -> void:
	var bed := Node3D.new()
	bed.name = "BlowBed"
	add_child(bed)
	# GAP 1 (PLANO_GLM_BLOW_REFERENCIAS §GAP 1): a referência corta na
	# cintura — na `blow_grossa` a mesa lê recolhida/escura no rodapé
	# (o enquadramento de paisagem novo desce mais que o de retrato).
	# Só cor de material de palco; nem corpos nem engajamento.
	var grossa := _pose_id == "blow_grossa"
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.16, 0.15, 0.14) if grossa else Color(0.27, 0.25, 0.24)
	mat.roughness = 0.9
	var top := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.50, 0.36, 0.54)
	top.mesh = box
	top.material_override = mat
	top.position = Vector3(0.05, 0.18, -1.20)
	bed.add_child(top)
	var sheet := MeshInstance3D.new()
	var sbox := BoxMesh.new()
	sbox.size = Vector3(0.54, 0.05, 0.58)
	sheet.mesh = sbox
	var smat := StandardMaterial3D.new()
	# neutro escuro: roxo lia mesa no rodapé; na grossa, mais escuro ainda
	smat.albedo_color = Color(0.18, 0.17, 0.16) if grossa else Color(0.30, 0.28, 0.26)
	smat.roughness = 0.95
	sheet.material_override = smat
	sheet.position = Vector3(0.05, 0.385, -1.20)
	bed.add_child(sheet)


## Cadeira do titjob (Lucas, 2026-12-15): ele sentado de frente para ela
## ajoelhada, recuado e deitado para tras (sem clipping nela).
## Assento sob a pelve dele (y~1,02, pelve em 1,20 z=0,40 — ela
## ajoelha em superficie a ~0,55 e os seios estao a 1,45, entao a
## cadeira e alta, com apoio de pes a 0,47 onde os pes dele pousam).
## Encosto atras dele (+Z); ele olha -Z, para ela. So nesta pose.
func _add_titjob_chair() -> void:
	var chair := Node3D.new()
	chair.name = "TitjobChair"
	add_child(chair)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.23, 0.15, 0.10)
	mat.roughness = 0.85
	# Frente 7: SEM bracos da cadeira — as maos dele nao repousam
	# neles (nascem a +-233 mm, y 1,35, z 0,08; braco a x +-0,31,
	# y 1,31) e a barra cruzava as maos dela/a peca na vista lateral
	# e o tronco dele na frontal. Encosto mais baixo/estreito (topo
	# 1,76 -> 1,63) p/ nao virar parede atras dele; apoio de pes
	# largo o bastante p/ os pes dele (x +-0,33, y 0,52, z 0,18).
	var parts := [
		[Vector3(0.0, 0.98, 0.42), Vector3(0.48, 0.05, 0.42)], # assento (aim titjob: ele desce 41/recula 63 mm)
		[Vector3(0.0, 1.28, 0.66), Vector3(0.46, 0.62, 0.05)], # encosto
		[Vector3(-0.21, 0.50, 0.30), Vector3(0.05, 1.0, 0.05)], # perna frente L
		[Vector3(0.21, 0.50, 0.30), Vector3(0.05, 1.0, 0.05)], # perna frente R
		[Vector3(-0.21, 0.50, 0.66), Vector3(0.05, 1.0, 0.05)], # perna tras L
		[Vector3(0.21, 0.50, 0.66), Vector3(0.05, 1.0, 0.05)], # perna tras R
		[Vector3(0.0, 0.43, 0.18), Vector3(0.78, 0.04, 0.20)], # apoio de pes (pes dele em cima)
		# Plataforma dos joelhos dela: canelas/pes a 0,55-0,61 m no
		# vazio (medido no palco) — tampo a 0,50 sob joelhos/canelas,
		# atras do apoio de pes dele, sem tocar nos corpos.
		[Vector3(0.0, 0.47, -0.18), Vector3(0.66, 0.06, 0.70)], # tampo joelhos
		[Vector3(-0.28, 0.22, -0.45), Vector3(0.05, 0.44, 0.05)], # pe plataforma L
		[Vector3(0.28, 0.22, -0.45), Vector3(0.05, 0.44, 0.05)], # pe plataforma R
		[Vector3(-0.28, 0.22, 0.09), Vector3(0.05, 0.44, 0.05)], # pe plataforma L frente
		[Vector3(0.28, 0.22, 0.09), Vector3(0.05, 0.44, 0.05)], # pe plataforma R frente
	]
	for part in parts:
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = part[1]
		box.material = mat
		mi.mesh = box
		mi.position = part[0]
		chair.add_child(mi)
	print("[PoseStage] cadeira do titjob adicionada")


## Mesa/PC da ride (Lucas, 2026-12-16, video 659ee4ae): ela sentada de
## costas para a camera sobre ele, tronco ereto de frente para a mesa
## (+Z), monitor a esquerda e celular a direita sobre o tampo.
## So nesta pose; nao toca corpos/engajamento.
func _add_ride_desk() -> void:
	var desk := Node3D.new()
	desk.name = "RideDesk"
	add_child(desk)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.16, 0.20, 0.30)
	wood.roughness = 0.85
	var top_mat := StandardMaterial3D.new()
	top_mat.albedo_color = Color(0.85, 0.72, 0.52)
	top_mat.roughness = 0.8
	var screen := StandardMaterial3D.new()
	screen.albedo_color = Color(0.75, 0.88, 0.95)
	screen.emission_enabled = true
	screen.emission = Color(0.65, 0.82, 0.92)
	screen.emission_energy_multiplier = 1.2
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.05, 0.06, 0.09)
	dark.roughness = 0.6
	var parts := [
		[Vector3(0.10, 0.78, 0.52), Vector3(1.60, 0.05, 0.55), top_mat], # tampo
		[Vector3(0.82, 0.39, 0.52), Vector3(0.06, 0.78, 0.50), wood], # lateral L
		[Vector3(-0.62, 0.39, 0.52), Vector3(0.06, 0.78, 0.50), wood], # lateral R
		[Vector3(0.10, 0.60, 0.76), Vector3(1.44, 0.32, 0.04), wood], # fundo
		[Vector3(0.45, 1.06, 0.68), Vector3(0.62, 0.40, 0.04), dark], # monitor
		[Vector3(0.45, 1.06, 0.655), Vector3(0.56, 0.34, 0.01), screen], # tela
		[Vector3(0.45, 0.83, 0.68), Vector3(0.08, 0.12, 0.04), dark], # pe monitor
		[Vector3(0.38, 0.815, 0.42), Vector3(0.42, 0.02, 0.15), dark], # teclado
		[Vector3(-0.48, 0.92, 0.64), Vector3(0.09, 0.19, 0.02), screen], # celular
		[Vector3(0.45, 1.14, 0.648), Vector3(0.48, 0.03, 0.01), dark], # barra tela
		[Vector3(0.45, 1.06, 0.648), Vector3(0.48, 0.03, 0.01), dark], # barra tela
		[Vector3(0.45, 0.98, 0.648), Vector3(0.48, 0.03, 0.01), dark], # barra tela
	]
	for part in parts:
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = part[1]
		box.material = part[2]
		mi.mesh = box
		mi.position = part[0]
		desk.add_child(mi)
	print("[PoseStage] mesa/PC da ride adicionados")

## Override de albedo na pele e na roupa do masculino (M-BODY-2/M-BODY-3).
## Mesmo padrão do D-N4 dela: o material importado é duplicado por
## superfície (o recurso do GLB não é tocado). Detecção pelo NOME do
## material (valores conferidos no male.glb: skin.*.sam 0,866/0,744/0,563,
## skin.face.shadow.sam 0,651/0,429/0,283, clothes.010 0,513/0,537/0,572,
## tudo linear, sem textura). A escala é aplicada no espaço linear.
func _override_male_albedo() -> void:
	if _male_model == null:
		return
	var n_skin := 0
	var n_cloth := 0
	for node in _male_model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as StandardMaterial3D
			if mat == null:
				continue
			var nm := String(mat.resource_name)
			var scale := Vector3.ZERO
			if nm == "skin.face.sam" or nm == "skin.002.sam" or nm == "skin.sam.001":
				scale = MALE_SKIN_ALBEDO_SCALE
				n_skin += 1
			elif nm == "skin.face.shadow.sam":
				scale = MALE_SKIN_SHADOW_ALBEDO_SCALE
				n_skin += 1
			elif nm == "clothes.010":
				scale = MALE_CLOTHES_DARK_SCALE
				n_cloth += 1
			elif nm == "clothes.027":
				scale = MALE_PANTS_DARK_SCALE
				n_cloth += 1
			elif nm == "clothes.020":
				scale = MALE_CLOTHES_CYAN_SCALE
				n_cloth += 1
			elif nm == "clothes.006":
				scale = MALE_CLOTHES_WHITE_SCALE
				n_cloth += 1
			elif nm == "clothes.011":
				scale = MALE_CLOTHES_BROWN_SCALE
				n_cloth += 1
			elif nm == "clothes.019":
				scale = MALE_CLOTHES_TRIM_SCALE
				n_cloth += 1
			elif nm == "nails.001":
				scale = MALE_NAILS_ALBEDO_SCALE
				n_skin += 1
			if scale == Vector3.ZERO:
				continue
			var dup := mat.duplicate() as StandardMaterial3D
			var lin := mat.albedo_color.srgb_to_linear()
			var scaled := Color(lin.r * scale.x, lin.g * scale.y, lin.b * scale.z, mat.albedo_color.a)
			dup.albedo_color = scaled.linear_to_srgb()
			mi.set_surface_override_material(s, dup)
	print("[PoseStage] aparência masculino: %d superfícies de pele, %d de roupa com albedo corrigido" % [n_skin, n_cloth])


## Aplica o MALE_BASE_POSE da pose no esqueleto do masculino — mesma
## semântica do _apply_base_pose da Hibana (locais delta sobre o repouso
## do male.glb, pais primeiro, escala por osso via set_bone_pose_scale).
func _apply_male_base_pose(male_base: Dictionary) -> void:
	if _male_skeleton == null:
		return
	var items: Array = []
	for bone_name in male_base.keys():
		var idx: int = _male_bone_index.get(String(bone_name), -1)
		if idx < 0:
			continue
		items.append({"name": String(bone_name), "idx": idx, "depth": _bone_depth_male(idx)})
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["depth"] < b["depth"])
	for item in items:
		var idx: int = item["idx"]
		var ch: Dictionary = male_base[item["name"]]
		if not ch.has("rot") or not ch.has("pos"):
			continue
		_male_skeleton.set_bone_pose_rotation(idx, ch["rot"])
		_male_skeleton.set_bone_pose_position(idx, ch["pos"])
		if ch.has("scale"):
			_male_skeleton.set_bone_pose_scale(idx, ch["scale"])


func _bone_depth_male(idx: int) -> int:
	var depth := 0
	var cur := _male_skeleton.get_bone_parent(idx)
	while cur >= 0:
		depth += 1
		cur = _male_skeleton.get_bone_parent(cur)
	return depth


## Roupa do masculino removida (Lucas, 2026-12-15): as malhas de
## vestuário (upper/lower do male.tres: body_005/body_007, só materiais
## clothes.*) ficam ocultas sempre — fora do botão "Roupa", que passa a
## valer só para ela. Embaixo há pele completa (body_008, skin.sam.001
## com o albedo escuro dele, sem clarear).
func _hide_male_clothes() -> void:
	if _male_model == null:
		return
	var roles: Array = []
	if _male_profile != null:
		roles.append_array(_male_profile.mesh_roles.get("upper_clothes", []))
		roles.append_array(_male_profile.mesh_roles.get("lower_clothes", []))
	if roles.is_empty():
		roles = ["body_005", "body_007"]
	for node in _male_model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance == null:
			continue
		for role in roles:
			if String(mesh_instance.name).contains(String(role)):
				mesh_instance.visible = false
				break


## Carrega a peça global na pose, se a pose a declara
## (`penis_base_pose()`): o esqueleto da peça recebe a postura base
## medida no .blend da pose (15 ossos, dobra da haste incluída); o nó do
## modelo fica na identidade. Não quebra se o GLB não existir.
func _load_penis() -> void:
	if _pose == null or not _pose.has_method("penis_base_pose"):
		return
	var penis_base: Dictionary = _pose.penis_base_pose()
	if penis_base.is_empty():
		return
	_penis_base_pose = penis_base
	var scene := load(PENIS_PATH) as PackedScene
	if scene == null:
		push_warning("[PoseStage] peça não encontrada: %s" % PENIS_PATH)
		return
	_penis = scene.instantiate() as Node3D
	if _penis == null:
		return
	_penis.transform = Transform3D.IDENTITY
	if _pose.has_method("male_shift"):
		_penis.transform = Transform3D(Basis.IDENTITY, _pose.male_shift())
	_mount.add_child(_penis)
	_penis_skeleton = _penis.find_child("Skeleton3D", true, false) as Skeleton3D
	if _penis_skeleton == null:
		push_warning("[PoseStage] peça sem esqueleto.")
		return
	var items: Array = []
	for bone_name in penis_base.keys():
		var idx := _penis_skeleton.find_bone(String(bone_name))
		if idx < 0:
			continue
		items.append({"name": String(bone_name), "idx": idx, "depth": _bone_depth_penis(idx)})
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["depth"] < b["depth"])
	for item in items:
		var idx: int = item["idx"]
		var ch: Dictionary = penis_base[item["name"]]
		if not ch.has("rot") or not ch.has("pos"):
			continue
		_penis_skeleton.set_bone_pose_rotation(idx, ch["rot"])
		_penis_skeleton.set_bone_pose_position(idx, ch["pos"])
		if ch.has("scale"):
			_penis_skeleton.set_bone_pose_scale(idx, ch["scale"])
	print("[PoseStage] peça carregada: %d ossos na base" % items.size())
	_piece_measure_axis()
	_override_piece_albedo()
	# O slider da peça foi removido (Lucas, 2026-12-09 23:20). O
	# arraste voltou no 0.2 (2026-12-16) pela bolinha da peça, em
	# linha reta com limite/resistência (controles_02.gd); sem
	# arraste a peça fica engajada (0 mm).


## Textura procedural da peca (Lucas: veias/relevo igual referencias
## V30/amplected/blow). UV da haste: U ao longo do comprimento
## (corr -0,98 com Y), V ao redor. Veias correm em U com ramos em V,
## em varias faixas de V p/ aparecerem de qualquer lado. Multiplica
## o albedo (base branca); normal map do relevo das veias.
static var _piece_tex_cache: Dictionary = {}
func _piece_vein_textures(tip: bool) -> Array:
	var key := "tip" if tip else "shaft"
	if _piece_tex_cache.has(key):
		return _piece_tex_cache[key]
	var out := [load("res://assets/piece_%s_albedo.png" % key),
		load("res://assets/piece_%s_normal.png" % key),
		load("res://assets/piece_%s_roughness.png" % key)]
	_piece_tex_cache[key] = out
	return out


func _override_piece_albedo() -> void:
	if _penis == null:
		return
	var n_shaft := 0
	for node in _penis.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as StandardMaterial3D
			if mat == null:
				continue
			var mname := String(mat.resource_name)
			var is_tip := mname.begins_with("skin.coc.tip")
			if mname != "skin.coc.001" and not is_tip:
				continue
			var dup := mat.duplicate() as StandardMaterial3D
			var lin := mat.albedo_color.srgb_to_linear()
			# Glande rosa palida fora da boca lia punho/manga na blow
			# (folha loop-35c34b8) e mauve com B alto (loop-4ddd9fe):
			# tom quente perto da haste, so oral.
			var pscale := (Vector3(0.46, 0.36, 0.18) if _is_blow_pose() else Vector3(0.88, 0.80, 0.76)) if is_tip else PIECE_ALBEDO_SCALE
			var scaled := Color(lin.r * pscale.x, lin.g * pscale.y, lin.b * pscale.z, mat.albedo_color.a)
			dup.albedo_color = scaled.linear_to_srgb()
			var texs := _piece_vein_textures(is_tip)
			dup.albedo_texture = texs[0]
			dup.normal_enabled = true
			dup.normal_texture = texs[1]
			dup.normal_scale = 3.30 if not is_tip else 1.10 # palco: relevo lia so no zoom OFF # veia so relevo (Lucas): albedo branco puro, normal amplificado # relevo sem linha escura: normal forte lia veia pintada # veia e relevo, quase sem cor (Lucas)
			dup.roughness = 0.95 if not is_tip else 0.70
			dup.roughness_texture = texs[2]
			dup.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED # brilho molhado revela o relevo sem clarear a glande
			dup.metallic_specular = 0.65 if not is_tip else 1.0 # wash branco apagava relevo no palco
			mi.set_surface_override_material(s, dup)
			n_shaft += 1
	print("[PoseStage] aparência peça: %d superfície(s) de haste com albedo corrigido" % n_shaft)


func _bone_depth_penis(idx: int) -> int:
	var depth := 0
	var cur := _penis_skeleton.get_bone_parent(idx)
	while cur >= 0:
		depth += 1
		cur = _penis_skeleton.get_bone_parent(cur)
	return depth


## Posição no mundo de um osso da peça (esqueleto posado).
func _piece_bone_world(bone_name: String) -> Vector3:
	if _penis_skeleton == null:
		return Vector3.ZERO
	var idx := _penis_skeleton.find_bone(bone_name)
	if idx < 0:
		return Vector3.ZERO
	return (_penis_skeleton.global_transform * _penis_skeleton.get_bone_global_pose(idx)).origin


## Mede o eixo da haste a partir do esqueleto posado (base -> ponta) e
## guarda a posição do nó a profundidade 0. Sem ossos de base/ponta, o
## controle fica desligado (eixo zero).
func _piece_measure_axis() -> void:
	_piece_axis = Vector3.ZERO
	_piece_axis_mount = Vector3.ZERO
	if _penis == null or _penis_skeleton == null:
		return
	var base_bone := ""
	var tip_bone := ""
	for pair in [["DEF-Bone", "DEF-Bone.002"], ["Bone", "Bone.002"]]:
		if _penis_skeleton.find_bone(pair[0]) >= 0 and _penis_skeleton.find_bone(pair[1]) >= 0:
			base_bone = pair[0]
			tip_bone = pair[1]
			break
	if base_bone.is_empty():
		push_warning("[PoseStage] peça sem ossos de base/ponta — controle desligado.")
		return
	var base_w := _piece_bone_world(base_bone)
	var tip_w := _piece_bone_world(tip_bone)
	var chord := tip_w - base_w
	if chord.length() < 0.01:
		push_warning("[PoseStage] haste da peça sem comprimento — controle desligado.")
		return
	_piece_axis = chord.normalized()
	_piece_root_w = base_w
	_piece_tip_w = tip_w
	_piece_axis_mount = _mount.global_transform.affine_inverse().basis * _piece_axis
	_piece_node_base = _penis.position
	print("[PoseStage] eixo da peça: %s (haste %.4f m)" % [str(_piece_axis), chord.length()])


## Fixa a profundidade da peça ao longo do eixo da haste (m, com clamp).
## 0 = pose medida (engajada); negativo = para fora (distanciar);
## positivo = para dentro (introduzir). O deslocamento é
## `eixo * profundidade` — por construção, sem componente lateral.
## API pública (sonda + slider + arrasto).
func set_piece_depth(depth_m: float) -> void:
	if _penis == null or _piece_axis_mount == Vector3.ZERO:
		return
	_piece_depth = clampf(depth_m, -PIECE_TIP_LENGTH, PIECE_INSERT_PAST)
	_apply_pair_transforms()
	if _piece_slider != null:
		_piece_slider.set_value_no_signal(_piece_depth)
	_update_status()


## Profundidade atual da peça (m) e eixo da haste (mundo), para a sonda.
func piece_depth() -> float:
	return _piece_depth


func piece_axis() -> Vector3:
	return _piece_axis


func _body_sep() -> Vector3:
	if has_meta("body_sep"):
		return get_meta("body_sep")
	var sep: Vector3 = BODY_SEP.get(_pose_id, Vector3.ZERO)
	if _pose_id == "amazon":
		# Meio do ciclo cruzava 66,8 mm contra 23,8 em t=0 (medido
		# tri x tri): afastamento cresce no meio, volta no inicio.
		var ph := fposmod(_time * 1.2, 1.0)
		sep *= 1.0 + 0.85 * pow(sin(ph * PI), 2.0)
	var axis_mm := float(BODY_SEP_AXIS_MM.get(_pose_id, 0.0))
	if axis_mm > 0.0 and _piece_axis.length() > 0.5:
		sep += -_piece_axis.normalized() * axis_mm / 1000.0
	return sep


func _body_sep_piece_frac() -> float:
	if has_meta("body_sep_piece_frac"):
		return float(get_meta("body_sep_piece_frac"))
	return float(BODY_SEP_PIECE_FRAC.get(_pose_id, 1.0))


## Aplica os transforms do par peca+masculino com o aim composto:
## peca = aim * (base + track + eixo*profundidade); masculino =
## shift + delta_do_aim + track + eixo*profundidade (translacao pura,
## orientacao dele intacta). A base da peca e a pelve dele se movem
## juntas em todo o ciclo e nos extremos -124/+68 mm: sem desconectar.
func _apply_pair_transforms() -> void:
	if _penis != null:
		# Follow em mundo: pre-multiplicar translacao pura (o aim gira
		# so a peca; o follow nao pode girar com ele). Aim dinamico:
		# rotacao sobre o ponto da base atual (root+follow+track+
		# profundidade no eixo dinamico) — a base nao se move.
		# Pivo na ENTRADA do canal (frente 6): girar sobre a base
		# varria a glande (haste longa do blow, lateral 35 -> 80 mm);
		# sobre a entrada a glande acompanha o eixo e a base se move
		# pouco — o masculino translada o mesmo deslocamento da base
		# (abaixo), entao base x pelve dele segue constante.
		var pivot := _dyn_pivot if _dyn_pivot != Vector3.ZERO \
			else _piece_root_w
		var sep := _body_sep() * _body_sep_piece_frac()
		_penis.transform = Transform3D(_dyn_rot,
				pivot - _dyn_rot * pivot) \
			* Transform3D(Basis.IDENTITY, _pair_follow + sep) \
			* _aim_corr * Transform3D(Basis.IDENTITY,
			_piece_node_base + _piece_track_offset
			+ _piece_axis_mount * _piece_depth)
	if _male_model != null:
		# Mesmo deslocamento MUNDO da base da peca (track e profundidade
		# ja girados pelo aim): senao a base desconecta da pelve dele
		# nos extremos (medido 97-190 mm osso-osso antes, frente 4).
		var base_pt := _piece_root_w + _pair_follow \
			+ _aim_corr.basis * _piece_track_offset \
			+ _piece_axis_base * _piece_depth
		var pivot_m := _dyn_pivot if _dyn_pivot != Vector3.ZERO \
			else _piece_root_w
		var dyn_male_off: Vector3 = _dyn_rot * (base_pt - pivot_m) \
			- (base_pt - pivot_m)
		var sep_m := _body_sep()
		var male_t: Vector3 = _male_shift + _aim_male_delta + _pair_follow \
				+ sep_m + dyn_male_off \
				+ _aim_corr.basis * _piece_track_offset \
				+ _piece_axis * _piece_depth
		if _pose_id == "blow_grossa":
			# Encenacao ref d9988248: ele cortado a esquerda. Sem
			# giro, as pernas abertas em X cruzam o rosto dela na
			# camera frontal 3/4 (joelhos x 0,05/0,91, pelve x 0,48
			# medidos). Giro rigido de -60 graus em Y sobre a base
			# da peca: coxa direita vira massa na borda esquerda,
			# esquerda some atras dela, pelve/base intactas (pivo
			# na base), maos re-assentam por IK no mundo.
			var rot_m := Basis(Vector3.UP, -1.02)
			_male_model.transform = Transform3D(rot_m,
					base_pt - rot_m * base_pt + rot_m * male_t)
		else:
			_male_model.transform = Transform3D(Basis.IDENTITY, male_t)


## Ponto mais avancado da MALHA da peca (glande) no mundo, projetado no
## eixo base->ponta: o osso DEF-Bone.002 e o meio da haste (medido
## frente 4: glande 56-106 mm alem dele conforme a pose/escala).
func _piece_glans_world(axis: Vector3, base_w: Vector3) -> Vector3:
	var best := _piece_tip_w
	var best_s := -1e9
	if _penis == null or _penis_skeleton == null:
		return best
	var bone_xf: Array = []
	var near: Array = []
	for node in _penis.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null:
			continue
		if bone_xf.is_empty():
			for i in mi.skin.get_bind_count():
				var bi := _penis_skeleton.find_bone(mi.skin.get_bind_name(i))
				if bi < 0:
					bone_xf.append(Transform3D.IDENTITY)
				else:
					bone_xf.append(_penis_skeleton.global_transform
						* _penis_skeleton.get_bone_global_pose(bi)
						* mi.skin.get_bind_pose(i))
		for surf in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(surf)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty():
				continue
			var per := bones.size() / verts.size()
			for vi in verts.size():
				var p := Vector3.ZERO
				for k in per:
					var w := weights[vi * per + k]
					if w > 0.001:
						p += (bone_xf[bones[vi * per + k]] * verts[vi]) * w
				var s := (p - base_w).dot(axis)
				if s > best_s:
					best_s = s
					best = p
				near.append({"s": s, "p": p})
	# Blow: a glande e o centro do bulbo, nao o vertice extremo.
	# O extremo cai na borda e a mira deixava o centro ~33 mm
	# fora do eixo da garganta.
	if _is_blow_pose() and best_s > -1e8:
		var acc := Vector3.ZERO
		var n := 0
		for item in near:
			if float(item["s"]) > best_s - 0.008:
				acc += item["p"]
				n += 1
		if n > 0:
			best = acc / float(n)
	return best


## Coleta (uma vez) os verts do tubo do canal e classifica anel de
## entrada / meio do tubo pela posicao de REPOUSO no GLB.
func _collect_canal_skin(canal: String) -> void:
	if not _canal_skin.is_empty() or _model == null or _skeleton == null:
		return
	var def: Dictionary = InternalAnatomy.CANALS[canal]
	var entry_rest: Vector3 = def["entry"]
	var mat_name := "canal.vaginal" if canal == "vaginal" else "canal.garganta"
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null:
			continue
		for surf in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(surf)
			if mat == null or String(mat.resource_name) != mat_name:
				continue
			var arr := mi.mesh.surface_get_arrays(surf)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty():
				continue
			var entry_idx: Array = []
			var mid_idx: Array = []
			# Classifica por profundidade ao longo do eixo de repouso,
			# nao por distancia ao centro: o anel de entrada tem raio
			# 30-50mm e a esfera antiga pegava aneis fundos, pondo a
			# "entrada" da garganta ~160mm acima da boca (dentro do
			# rosto). Entrada = primeiro anel; meio = 50-90mm dentro.
			var axis_rest: Vector3 = (def["axis"] as Vector3).normalized()
			var r_max := InternalAnatomy.radius_at(canal, 0.3) + 0.016
			for vi in verts.size():
				var rel: Vector3 = verts[vi] - entry_rest
				var along := rel.dot(axis_rest)
				var radial := (rel - axis_rest * along).length()
				if radial > r_max:
					continue
				if along < 0.014:
					entry_idx.append(vi)
				elif along > 0.050 and along < 0.090:
					mid_idx.append(vi)
			if entry_idx.size() < 4 or mid_idx.size() < 4:
				continue
			var bind_bones: Array = []
			var bind_poses: Array = []
			for i in mi.skin.get_bind_count():
				bind_bones.append(_skeleton.find_bone(mi.skin.get_bind_name(i)))
				bind_poses.append(mi.skin.get_bind_pose(i))
			_canal_skin = {"verts": verts, "bones": bones, "weights": weights,
				"per": bones.size() / verts.size(), "bind_bones": bind_bones,
				"bind_poses": bind_poses, "entry_idx": entry_idx,
				"mid_idx": mid_idx}
			print("[PoseStage] canal pele %s: entrada %d verts, meio %d verts" % [
				canal, entry_idx.size(), mid_idx.size()])
			return


## Entrada/eixo do canal na pele posada AGORA (centroides skinned do
## anel de entrada e do meio do tubo). {} sem coleta.
func _canal_skin_target(canal: String) -> Dictionary:
	_collect_canal_skin(canal)
	if _canal_skin.is_empty() or _skeleton == null:
		return {}
	var verts: PackedVector3Array = _canal_skin["verts"]
	var bones: PackedInt32Array = _canal_skin["bones"]
	var weights: PackedFloat32Array = _canal_skin["weights"]
	var per: int = _canal_skin["per"]
	var bind_bones: Array = _canal_skin["bind_bones"]
	var bind_poses: Array = _canal_skin["bind_poses"]
	var bone_xf: Array = []
	bone_xf.resize(bind_bones.size())
	var centroids := {}
	for key in ["entry_idx", "mid_idx"]:
		var idxs: Array = _canal_skin[key]
		var sum := Vector3.ZERO
		for vi in idxs:
			var p := Vector3.ZERO
			for k in per:
				var w := weights[vi * per + k]
				if w <= 0.001:
					continue
				var bind_i: int = bones[vi * per + k]
				if bone_xf[bind_i] == null:
					var bi: int = bind_bones[bind_i]
					bone_xf[bind_i] = (_skeleton.global_transform
						* _skeleton.get_bone_global_pose(bi)
						* bind_poses[bind_i]) if bi >= 0 else Transform3D.IDENTITY
				p += (bone_xf[bind_i] * verts[vi]) * w
			sum += p
		centroids[key] = sum / float(idxs.size())
	var entry: Vector3 = centroids["entry_idx"]
	var axis: Vector3 = (centroids["mid_idx"] as Vector3) - entry
	if axis.length() < 0.01:
		return {}
	return {"entry": entry, "axis": axis.normalized(),
		"length": float(InternalAnatomy.CANALS[canal]["length"])}


## Solver de aim (frente 4): alinha o eixo da haste ao eixo do canal
## da pose e poe a glande na profundidade-alvo, na fase t=0 ja
## dirigida. So gira a peca (sobre a base); o masculino translada o
## mesmo delta da base (apoio/orientacao/maos dele preservados).
## Sem canal (base/titjob/opening) ou sem peca: identidade.
## Rigidez da erecao (Lucas 2026-12-16: ride lia mole): gira o osso
## do meio da haste (DEF-Bone.002) p/ a segunda metade alinhar a
## primeira, sobrando PIECE_RIGID_BEND_DEG de curva natural. Correcao
## na rotacao LOCAL (persiste no ciclo; track so mexe root/DEF-Bone),
## conjugada p/ o quadro do osso. Chamado no aim, ja com track de t=0
## aplicado (a dobra posada ride/amazon so aparece depois do track).
func _straighten_piece() -> void:
	if _penis_skeleton == null:
		return
	var sk := _penis_skeleton
	var i0 := sk.find_bone("DEF-Bone")
	var i1 := sk.find_bone("DEF-Bone.002")
	var i2 := sk.find_bone("DEF-Bone.001")
	if i0 < 0 or i1 < 0 or i2 < 0:
		return
	var b0 := _piece_bone_world("DEF-Bone")
	var b1 := _piece_bone_world("DEF-Bone.002")
	var b2 := _piece_bone_world("DEF-Bone.001")
	var seg1 := (b1 - b0).normalized()
	var seg2 := (b2 - b1).normalized()
	var bend := rad_to_deg(seg1.angle_to(seg2))
	_piece_bend_idx = i1
	_piece_bend_base_rot = sk.get_bone_pose_rotation(i1)
	_piece_bend_hard_rot = _piece_bend_base_rot
	if bend <= PIECE_RIGID_BEND_DEG + 0.5:
		return
	var desired := Basis(Quaternion.IDENTITY.slerp(
		Quaternion(seg1, seg2), PIECE_RIGID_BEND_DEG / bend)) * seg1
	var qd := Quaternion(seg2, desired.normalized())
	var parent_basis := sk.get_bone_global_pose(i0).basis.orthonormalized()
	var rest_basis := sk.get_bone_rest(i1).basis.orthonormalized()
	var frame := parent_basis * rest_basis
	var q_local := Quaternion(frame.inverse() * Basis(qd) * frame)
	sk.set_bone_pose_rotation(i1, q_local * sk.get_bone_pose_rotation(i1))
	_piece_bend_hard_rot = sk.get_bone_pose_rotation(i1)
	var nb2 := _piece_bone_world("DEF-Bone.001")
	var nb1 := _piece_bone_world("DEF-Bone.002")
	var nb0 := _piece_bone_world("DEF-Bone")
	print("[PoseStage] rigidez peca %s: dobra %.1f -> %.1fdeg" % [
		_pose_id, bend,
		rad_to_deg((nb1 - nb0).normalized().angle_to((nb2 - nb1).normalized()))])

func _solve_pair_aim() -> void:
	_aim_corr = Transform3D.IDENTITY
	_aim_male_delta = Vector3.ZERO
	if _pose_id == "titjob" and _penis != null and _skeleton != null:
		# Mira da titjob (Lucas 2026-12-16, ref V30 ato 5): peca VERTICAL
		# entre os seios, glande visivel acima das maos dela. Antes: eixo
		# a 53 deg da vertical apontando p/ a barriga, glande 99 mm abaixo
		# do meio dos seios e 111 mm atras das maos dela (maos bombeando
		# ar, peca ilegivel no palco). Mesmo mecanismo das poses com
		# canal: _apply_aim gira sobre a base e o masculino translada o
		# mesmo delta (base x pelve dele constante, tamanho intacto).
		# Alvo: meio dos seios + 156 mm p/ a frente (superficie/maos dela
		# em z~0,21), glande 49 mm abaixo do meio dos seios.
		_skeleton.force_update_all_bone_transforms()
		var bl := _bone_world(_skeleton, "DEF-breast.L")
		var br := _bone_world(_skeleton, "DEF-breast.R")
		var base_w := _piece_bone_world("DEF-Bone")
		if bl != Vector3.ZERO and br != Vector3.ZERO and base_w != Vector3.ZERO:
			var entry := (bl + br) * 0.5 + Vector3(0.0, 0.0, 0.156)
			var glans := _piece_glans_world(_piece_axis, base_w)
			var shaft := glans - base_w
			if shaft.length() > 0.03:
				_aim_raw_base = base_w
				_aim_raw_glans = glans
				_aim_raw_axis = shaft.normalized()
				_aim_entry0 = entry
				_aim_axis0 = Vector3.UP
				_apply_aim(entry, Vector3.UP, -0.049)
				print("[PoseStage] aim titjob: glande %s -> %s eixo %s delta_masc %s" % [str(glans), str(_piece_tip_w), str(_piece_axis), str(_aim_male_delta)])
				return
	var canal := InternalAnatomy.canal_for_pose(_pose_id)
	if canal == "" or _penis == null or _skeleton == null \
			or not AIM_GLANDE_DEPTH.has(_pose_id):
		return
	var tw := _canal_skin_target(canal)
	if tw.is_empty():
		tw = InternalAnatomy.target_world(canal, _skeleton)
	if tw.is_empty():
		return
	var entry: Vector3 = tw["entry"]
	_aim_entry_t0 = entry
	_pair_follow = Vector3.ZERO
	var caxis: Vector3 = tw["axis"]
	if canal == "vaginal" and AIM_AXIS_U_MIX.has(_pose_id):
		var pelvis_i := _skeleton.find_bone("DEF-spine")
		var waist_i := _skeleton.find_bone("DEF-spine.002")
		if pelvis_i >= 0 and waist_i >= 0:
			var pelvis_w: Vector3 = (_skeleton.global_transform
				* _skeleton.get_bone_global_pose(pelvis_i)).origin
			var waist_w: Vector3 = (_skeleton.global_transform
				* _skeleton.get_bone_global_pose(waist_i)).origin
			var body_up := (waist_w - pelvis_w).normalized()
			if body_up.length() > 0.5:
				caxis = caxis.slerp(body_up,
					float(AIM_AXIS_U_MIX[_pose_id])).normalized()
	_aim_caxis_t0 = caxis
	_straighten_piece()
	var base_w := _piece_bone_world("DEF-Bone")
	if base_w == Vector3.ZERO:
		base_w = _piece_root_w
	var glans := _piece_glans_world(_piece_axis, base_w)
	# O drive anterior ja somou o afastamento (na peca, so a fracao
	# dela). A mira resolve sem ele; a composicao soma de novo,
	# senao o delta cancela o afastamento.
	var sep_now := _body_sep() * _body_sep_piece_frac()
	base_w -= sep_now
	glans -= sep_now
	var shaft := glans - base_w
	if shaft.length() < 0.03:
		return
	# Crus guardados p/ a mira dinamica do blow re-mirar por frame.
	_aim_raw_base = base_w
	_aim_raw_glans = glans
	_aim_raw_axis = shaft.normalized()
	_aim_entry0 = entry
	_aim_axis0 = caxis
	_apply_aim(entry, caxis, float(AIM_GLANDE_DEPTH[_pose_id]))
	print("[PoseStage] aim %s: canal %s entrada_pele %s eixo %s glande %s -> %s delta_masc %s ang %.1f deg" % [
		_pose_id, canal, str(entry), str(caxis), str(glans), str(_piece_tip_w),
		str(_aim_male_delta), rad_to_deg(_aim_raw_axis.angle_to(caxis))])


## Aplica a correcao de aim p/ entrada/eixo dados, a partir da base e
## da glande CRUS (sem correcao) do solve estatico: gira a peca sobre
## a base ate o eixo do canal e poe a glande em entry + eixo*depth.
## O masculino translada o mesmo delta da base (apoio intacto).
func _apply_aim(entry: Vector3, caxis: Vector3, depth_m: float) -> void:
	var axis := _aim_raw_axis
	var frac := float(AIM_ROT_FRAC.get(_pose_id, 1.0))
	var q := Quaternion.IDENTITY.slerp(Quaternion(axis, caxis), frac)
	var rot := Basis(q)
	var target: Vector3 = entry + caxis * depth_m
	var t := target - rot * _aim_raw_glans
	_aim_corr = Transform3D(rot, t)
	_aim_male_delta = (rot * _aim_raw_base + t) - _aim_raw_base
	# Eixo/pontas de referencia passam a ser os corrigidos (controle em
	# linha reta ao longo do eixo do canal; canal/friccao medem a
	# glande de verdade, nao o meio da haste).
	_piece_axis_mount = axis
	_piece_axis = (rot * axis).normalized()
	_piece_axis_base = _piece_axis
	_dyn_rot = Basis.IDENTITY
	_dyn_pivot = Vector3.ZERO
	_piece_root_w = rot * _aim_raw_base + t
	_piece_tip_w = target
	_apply_pair_transforms()


## Mira dinamica do blow: a cabeca gira/translada a garganta no ciclo
## (ate ~25 graus / ~24 mm medidos) e a peca estatica lia 39 mm
## lateral da boca no meio do ciclo. Re-mira a peca (e o masculino
## junto, pela base) ao canal de pele ATUAL a cada frame, preservando
## a variacao de profundidade do vaivem: a entrada recua ao longo do
## eixo (−27 mm medidos) e a glande aprofunda o mesmo tanto, teto no
## engasgo (GAG_DEPTH). So no blow (garganta); demais poses intactas.
func _update_blow_aim() -> void:
	if not _is_blow_pose() or _aim_raw_base == Vector3.ZERO or _skeleton == null:
		return
	var tw := _canal_skin_target("garganta")
	if tw.is_empty():
		return
	var entry: Vector3 = tw["entry"]
	var caxis: Vector3 = tw["axis"]
	var along := (entry - _aim_entry0).dot(_aim_axis0)
	var depth := clampf(float(AIM_GLANDE_DEPTH["blow"]) - along, 0.018, GAG_DEPTH)
	if _pose_id == "blow_grossa":
		# Contato manda, nao a garganta inclinada: o eixo da pele
		# descia 28-47 graus e punha a haste no nariz/olho, com a
		# boca/anel/lingua soltos embaixo. Eixo de contato quase
		# horizontal (ref d9988248), entrada no centro dos labios,
		# profundidade pelo engajamento e teto anatomico. O rosto
		# nao e deformado p/ perseguir a peca; quem cede e ela.
		caxis.y = clampf(caxis.y, -0.08, 0.02)
		caxis = caxis.normalized()
		var lips := _blow_lips_snapshot()
		if lips.size() >= 8:
			entry = _vmean(lips) + caxis * 0.012
		var eng := 0.5
		if _pose != null and _pose.has_method("engagement_fraction") and _pose.has_method("frame_for_time"):
			eng = clampf(float(_pose.engagement_fraction(_pose.frame_for_time(_time))), 0.0, 1.0)
		# Lucas 2026-12-16: 54 mm lia pouco ("nem entrou"); ciclo
		# aprofunda ate perto do teto anatomico de 60 mm, sem passar
		# (alem dele engasgo+retracao, rosto intacto).
		depth = lerpf(0.045, 0.145, pow(eng, 1.30)) # loop9: funda perto da base como a ref, rasa preservada
	_apply_aim(entry, caxis, depth)


## Limite de canal (V4 motor>pose): glande alem da capacidade
## anatomica retrai a peca ~25 mm sozinha, em qualquer pose com
## canal (garganta=engasgo 60 mm; vaginal=115 mm). Cooldown p/
## nao oscilar. Rosto/corpo intactos: quem cede e a profundidade.
func _update_gag(delta: float) -> void:
	_gag_cooldown = maxf(_gag_cooldown - delta, 0.0)
	if _controles == null or _canal_state.is_empty():
		return
	var cap := InternalAnatomy.capacity_m(String(_canal_state["canal"]))
	if cap <= 0.0 or _gag_cooldown > 0.0 \
			or float(_canal_state["depth"]) <= cap:
		return
	_gag_cooldown = 0.8
	var span := Controles02.PIECE_MAX_M - Controles02.PIECE_MIN_M
	var back := GAG_RETRACT_M / span
	_controles.piece_manual = true
	_controles.piece["value"] = clampf(
		float(_controles.piece["value"]) - back, 0.0, 1.0)
	_controles.piece["target"] = clampf(
		float(_controles.piece["target"]) - back, 0.0, 1.0)
	set_piece_depth(_controles.piece_depth_m())
	print("[PoseStage] limite %s: retracao de %.0f mm" % [_canal_state["canal"], GAG_RETRACT_M * 1000.0])


## Eixo da haste projetado na tela (ponta - base, normalizado), para o
## arrasto — mesma ideia do _depth_axis() do V1. Zero quando a haste está
## de frente para a câmera (menos de 4 px na tela).
func _piece_screen_axis() -> Vector2:
	if _camera == null or _piece_axis == Vector3.ZERO:
		return Vector2.ZERO
	var base_w := _piece_root_w + _pair_follow + _aim_corr.basis * _piece_track_offset + _piece_axis * _piece_depth
	var tip_w := _dyn_pivot + _dyn_rot * (_piece_tip_w + _pair_follow + _aim_corr.basis * _piece_track_offset + _piece_axis_base * _piece_depth - _dyn_pivot) if _dyn_pivot != Vector3.ZERO else _piece_tip_w + _pair_follow + _aim_corr.basis * _piece_track_offset + _piece_axis * _piece_depth
	if _camera.is_position_behind(base_w) or _camera.is_position_behind(tip_w):
		return Vector2.ZERO
	var shaft := _camera.unproject_position(tip_w) - _camera.unproject_position(base_w)
	if shaft.length_squared() < 16.0:
		return Vector2.ZERO
	return shaft.normalized()


## O clique agarra a peça se cair no retângulo da haste na tela (base ->
## ponta, com margem de 40 px para ser agarrável — a peça é fina).
func _piece_grab_at(screen_pos: Vector2) -> bool:
	if _camera == null or _piece_axis == Vector3.ZERO:
		return false
	var base_w := _piece_root_w + _pair_follow + _aim_corr.basis * _piece_track_offset + _piece_axis * _piece_depth
	var tip_w := _dyn_pivot + _dyn_rot * (_piece_tip_w + _pair_follow + _aim_corr.basis * _piece_track_offset + _piece_axis_base * _piece_depth - _dyn_pivot) if _dyn_pivot != Vector3.ZERO else _piece_tip_w + _pair_follow + _aim_corr.basis * _piece_track_offset + _piece_axis * _piece_depth
	if _camera.is_position_behind(base_w) or _camera.is_position_behind(tip_w):
		return false
	var a := _camera.unproject_position(base_w)
	var b := _camera.unproject_position(tip_w)
	return Rect2(a, Vector2.ZERO).expand(b).grow(40.0).has_point(screen_pos)


## Pose local base de um osso (rotação + posição). Identidade quando o
## osso não está na postura base (ex.: pose `base`, sem base_pose()).
func _base_of(bone_name: String) -> Dictionary:
	if _base_pose.has(bone_name):
		return _base_pose[bone_name]
	return {"rot": Quaternion.IDENTITY, "pos": Vector3.ZERO}



## Opening: maos dela agarrando as bandas (Lucas insatisfeito:
## flutuavam ao lado/top shelf). IK CCD no esqueleto dela mirando o
## punho na coroa externa-inferior de cada banda; ao abrir o alvo
## parte lateral com a banda. Dedos/curl vem do sample da pose.
func _seat_opening_hands() -> void:
	if _skeleton == null or _pose == null:
		return
	var amt := 0.0
	if _pose.has_method("opening_amount"):
		amt = clampf(float(_pose.opening_amount(_time)), 0.0, 1.0)
	for side in ["L", "R"]:
		var ass_w := _bone_world(_skeleton, "DEF-ass." + side)
		if ass_w == Vector3.ZERO:
			continue
		var sx := 1.0 if ass_w.x >= 0.0 else -1.0
		# Loop 5cddde0: pontas abertas mediam x 220-242mm, fora da banda
		# (213mm) e atras da superficie = garra flutuando. Alvo mais
		# medial/frente/baixo: palma e dedos pousam na coroa externa.
		# Loop 9c4c4fc: alvo mais medial/alto/frente agrupou as pontas
		# (x212-220 -> ~200mm) sobre a coroa, menos aranha.
		var target := Vector3(sx * (0.128 + 0.008 * amt), 1.020 - 0.004 * amt, -0.115 - 0.006 * amt)
		for _step in 8:
			_aim_bone_skel(_skeleton, "DEF-upper_arm." + side, "DEF-forearm." + side, target, 0.55)
			_aim_bone_skel(_skeleton, "DEF-forearm." + side, "DEF-hand." + side, target, 0.7)
		# R10: re-aim da mao apos o IK. Sonda R4/base10: as pontas ficam a
		# 122-160 mm da pele (sinal +, fora) porque os dedos apontam
		# baixo-tras e passam ~130 mm atras da superficie. Gira DEF-hand
		# (punho parado, palma fora) para o f_middle.01 mirar um ponto na
		# banda, medial e a frente da coroa: dedos envolvem a banda.
		var wrap := Vector3(sx * 0.078, target.y - 0.060, target.z + 0.042)
		for _step2 in 5:
			_aim_bone_skel(_skeleton, "DEF-hand." + side, "DEF-f_middle.01." + side, wrap, 0.7)
	_skeleton.force_update_all_bone_transforms()


func _drive_motion() -> void:
	_drive_motion_inner()
	if _pose_id == "opening":
		_seat_opening_hands()
	_update_pair_follow()
	_update_dyn_aim()
	_glue_org_face_chain()
	_update_blow_aim()
	if _is_blow_pose():
		_seal_blow_mouth()
	else:
		_reapply_male_hands()


func _reapply_male_hands() -> void:
	# O sample do ciclo regrava a pose do dict, inclusive a translacao
	# velha dos dedos e do pe. Sem isto o giro e o apoio somem no quadro.
	# O curl do palco ja esta em _male_finger_base (capturado uma vez).
	# Somar de novo a cada frame girava o dedo ~60 graus por quadro:
	# a mao da blow virava garra conforme o tempo de tela.
	if _male_skeleton == null:
		return
	_snap_finger_to_rest()
	if _male_finger_base.is_empty():
		var male_curl := {"01": 1.05, "02": 1.15, "03": 0.95}
		if _pose_id == "ride" or _pose_id == "titjob":
			male_curl = {"01": 0.35, "02": 0.40, "03": 0.28}
		var curl_mul := 1.0
		if has_meta("male_curl_mul"):
			curl_mul = float(get_meta("male_curl_mul"))
		for seg in male_curl.keys():
			male_curl[seg] = float(male_curl[seg]) * curl_mul
		_curl_fingers(_male_skeleton, male_curl)
	else:
		for bn in _male_finger_base.keys():
			var fi := _male_skeleton.find_bone(String(bn))
			if fi >= 0:
				_male_skeleton.set_bone_pose_rotation(fi, _male_finger_base[bn])
	if _is_blow_pose():
		_seat_blow_hands()
	if _pose_id == "amazon" and _skeleton != null:
		# Maos dele nos quadris dela (loop 02799cd): autoradas ficavam
		# ~220 mm atras da pelve dela e o braco lia massa entrelacada
		# sobre a nadega. Alvo lateral+tras do osso DEF-ass de cada
		# lado, a cada quadro (segue o vaivem sem entrar nela).
		for side in ["L", "R"]:
			var ass_w := _bone_world(_skeleton, "DEF-ass." + side)
			if ass_w == Vector3.ZERO:
				continue
			var out_x := 0.11 if ass_w.x >= 0.0 else -0.11
			_ik_hand(side, ass_w + Vector3(out_x, 0.05, -0.08))
			var hs2: String = "." + side
			var hand_i2 := _male_skeleton.find_bone("DEF-hand" + hs2)
			if hand_i2 >= 0 and _male_hand_rot.has(hs2):
				_male_skeleton.set_bone_pose_rotation(hand_i2, _male_hand_rot[hs2])
	if _pose_id in ["amazon", "ass"]:
		_plant_foot_limited("L", _foot_bone_target_y())
		_plant_foot_limited("R", _foot_bone_target_y())


## Follow lateral (frente 6): entrada do canal agora vs t=0, so a
## componente perpendicular ao eixo da haste, ganho/teto por pose.
## Roda depois do movimento dela (sample/tracks/frame) e antes dos
## controles do jogador, que compoem por cima via _apply_pair_transforms.
func _update_pair_follow() -> void:
	var gain := float(PAIR_FOLLOW_GAIN.get(_pose_id, 0.0))
	if gain <= 0.0 or _penis == null or _piece_axis == Vector3.ZERO \
			or _aim_entry_t0 == Vector3.ZERO:
		if _pair_follow != Vector3.ZERO:
			_pair_follow = Vector3.ZERO
			_apply_pair_transforms()
		return
	var canal := InternalAnatomy.canal_for_pose(_pose_id)
	if canal == "" or _skeleton == null:
		return
	# Globais stale logo apos set_bone_pose_* (medido frente 6: sem
	# isto a entrada lida e sempre a de t=0 e o follow fica zero).
	_skeleton.force_update_all_bone_transforms()
	# Fonte = target_world (osso), a mesma do aim e do canal_state:
	# a coleta da pele do tubo (_collect_canal_skin) esta quebrada
	# desde que o canal foi recolhido/alargado no GLB (vertice mais
	# perto da entrada de repouso a 89 mm, ne=0 — medido frente 6),
	# entao o aim ja cai no fallback de osso; seguir a pele aqui
	# misturaria fontes e deslocaria o par do alvo do aim.
	var tw := InternalAnatomy.target_world(canal, _skeleton)
	if tw.is_empty():
		return
	var delta: Vector3 = (tw["entry"] as Vector3) - _aim_entry_t0
	var lateral := delta - _piece_axis * delta.dot(_piece_axis)
	var follow := lateral * gain
	var max_m := float(PAIR_FOLLOW_MAX.get(_pose_id, 0.0))
	if follow.length() > max_m:
		follow = follow.normalized() * max_m
	if follow.distance_squared_to(_pair_follow) > 1e-10:
		_pair_follow = follow
		_apply_pair_transforms()


## Aim dinamico (frente 6): gira a peca sobre a base p/ o eixo-alvo
## atual do canal (mistura do solver nas vaginais), fracao por pose.
## _piece_axis passa a ser o eixo dinamico: o controle em linha reta
## e o deslocamento do masculino usam o mesmo eixo, entao a base
## continua grudada na pelve dele nos extremos.
func _update_dyn_aim() -> void:
	var gain := float(DYN_AIM_GAIN.get(_pose_id, 0.0))
	if gain <= 0.0 or _penis == null or _piece_axis_base == Vector3.ZERO \
			or _skeleton == null:
		return
	var canal := InternalAnatomy.canal_for_pose(_pose_id)
	if canal == "":
		return
	_skeleton.force_update_all_bone_transforms()
	var tw := InternalAnatomy.target_world(canal, _skeleton)
	if tw.is_empty():
		return
	var caxis: Vector3 = tw["axis"]
	if canal == "vaginal" and AIM_AXIS_U_MIX.has(_pose_id):
		var pelvis_i := _skeleton.find_bone("DEF-spine")
		var waist_i := _skeleton.find_bone("DEF-spine.002")
		if pelvis_i >= 0 and waist_i >= 0:
			var pelvis_w: Vector3 = (_skeleton.global_transform
				* _skeleton.get_bone_global_pose(pelvis_i)).origin
			var waist_w: Vector3 = (_skeleton.global_transform
				* _skeleton.get_bone_global_pose(waist_i)).origin
			var body_up := (waist_w - pelvis_w).normalized()
			if body_up.length() > 0.5:
				caxis = caxis.slerp(body_up,
					float(AIM_AXIS_U_MIX[_pose_id])).normalized()
	# Rotacao do eixo-alvo desde t=0, fracao dela aplicada a peca:
	# em t=0 identidade (aim do solver intacto), no meio do ciclo a
	# haste acompanha a inclinacao do canal sem mover a base.
	if _aim_caxis_t0 == Vector3.ZERO:
		return
	# Pivo por pose (medido frente 6): blow na entrada (haste longa,
	# lateral 35 -> 6 mm); ass na base (entrada piorava 14 -> 33 mm,
	# a base dela ja fica perto da entrada).
	_dyn_pivot = tw["entry"] if _is_blow_pose() else \
		_piece_root_w + _pair_follow \
		+ _aim_corr.basis * _piece_track_offset
	var q := Quaternion.IDENTITY.slerp(
		Quaternion(_aim_caxis_t0, caxis), gain)
	_dyn_rot = Basis(q)
	_piece_axis = (_dyn_rot * _piece_axis_base).normalized()
	_apply_pair_transforms()


## Rosto legível (rodada 5, F2): olhos/cílios/lábios/dentes/boca pendem
## da cadeia ORG (ORG-face <- ORG-spine.006/.005/.004 <- spine_fk.003),
## enquanto couro cabeludo, cabelo e pele do pescoço pendem da cadeia
## DEF (DEF-spine.004/.005/.006). Na BASE_POSE as duas cadeias coincidem
## (0 mm/0° medidos), mas o movimento só dirige ossos DEF (sample():
## DEF-spine/.002; boner: DEF-spine; blow: sample do corpo) — a cadeia
## ORG ficava parada e o rosto descolava do couro/cabelo no ciclo
## (divergência DEF-spine.006 x ORG-spine.006 medida por fase: amazon
## até 244 mm, ass 158 mm, ride 66 mm, boner 67 mm, blow 21 mm).
## Cola: a cada frame de movimento, o global de ORG-spine.004/.005/.006
## é forçado ao global do DEF de mesmo número (override de pose global;
## filhos — ORG-face e todo o rig facial — acompanham). ORG-spine.004
## só tem ORG-spine.005 de filho, então nada fora do rosto é tocado.
func _glue_org_face_chain() -> void:
	if _skeleton == null:
		return
	for suffix in [".004", ".005", ".006"]:
		var def_idx: int = _bone_index.get("DEF-spine" + suffix, -1)
		var org_idx: int = _bone_index.get("ORG-spine" + suffix, -1)
		if def_idx < 0 or org_idx < 0:
			continue
		_skeleton.set_bone_global_pose_override(org_idx, _skeleton.get_bone_global_pose(def_idx), 1.0, true)


## Coleta as MeshInstance3D com blendshape "opening" (body.011 do
## hibana.glb). Depois dos corretivos que reconstroem malha (eles
## preservam blendshapes) e do guarda-roupa.
func _collect_opening_meshes() -> void:
	_opening_meshes.clear()
	# 0.2: o morph vale em toda pose (jogador abre as bandas em
	# qualquer pose), nao so na opening dela.
	if _model == null:
		return
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var idx := mi.find_blend_shape_by_name("opening")
		if idx >= 0:
			_opening_meshes.append([mi, idx])
	print("[PoseStage] opening morph: %d malhas" % _opening_meshes.size())


## Lineart + entrada da vagina/anus (Lucas 2026-12-17): o patch da
## malha fica ocluido pelas maos/pele e nao le entrada; geometria
## procedural ancorada entre as bandas (como o anel labial):
## contorno escuro dos labios, labios rosa em relevo, fenda/interior
## escuros recuados e anel do anus. Abre com o morph opening.
func _patch_ribbon(rx: float, ry: float, width: float, col: Color) -> MeshInstance3D:
	var verts := PackedVector3Array(); var normals := PackedVector3Array(); var colors := PackedColorArray(); var idx := PackedInt32Array()
	var seg := 72
	for i in seg + 1:
		var a := TAU * float(i) / float(seg)
		var taper := 0.58 + 0.42 * (0.5 - 0.5 * sin(a)) # gota: topo estreito no sulco, base larga (ref b1/81, nao oval)
		var c := Vector3(cos(a) * rx * taper, sin(a) * ry, 0.0)
		var tang := Vector3(-sin(a) * rx, cos(a) * ry, 0.0).normalized()
		var nrm := Vector3(tang.y, -tang.x, 0.0)
		verts.append(c - nrm * width * 0.5); verts.append(c + nrm * width * 0.5)
		normals.append(Vector3(0, 0, -1)); normals.append(Vector3(0, 0, -1))
		colors.append(col); colors.append(col)
	for i in seg:
		var a0 := i * 2
		idx.append_array([a0, a0 + 1, a0 + 2, a0 + 1, a0 + 3, a0 + 2])
	var arr: Array = []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts; arr[Mesh.ARRAY_NORMAL] = normals; arr[Mesh.ARRAY_COLOR] = colors; arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new(); mi.mesh = mesh
	var mat := StandardMaterial3D.new(); mat.vertex_color_use_as_albedo = true; mat.cull_mode = BaseMaterial3D.CULL_DISABLED; mat.roughness = 0.65
	mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _patch_disc(rx: float, ry: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var sph := SphereMesh.new()
	sph.radius = 1.0; sph.height = 2.0; sph.radial_segments = 32; sph.rings = 16
	mi.mesh = sph; mi.scale = Vector3(rx, ry, 0.006)
	var mat := StandardMaterial3D.new(); mat.albedo_color = col; mat.cull_mode = BaseMaterial3D.CULL_DISABLED; mat.roughness = 0.55
	mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _update_patch_lineart() -> void:
	if _skeleton == null:
		return
	if _patch_lineart == null:
		_patch_lineart = Node3D.new(); _patch_lineart.name = "PatchLineartEntrada"; add_child(_patch_lineart)
		var line := Color(0.40, 0.20, 0.22); var deep := Color(0.56, 0.27, 0.31); var pink := Color(0.90, 0.63, 0.59) # tons de pele/rosa da ref, nao badge rosa
		var interior := _patch_disc(0.011, 0.030, deep); interior.position = Vector3(0, 0, 0.014); _patch_lineart.add_child(interior)
		for sx in [-1.0, 1.0]:
			var lip := _patch_disc(0.0075, 0.033, pink); lip.position = Vector3(sx * 0.010, 0, -0.004); _patch_lineart.add_child(lip)
		var outline := _patch_ribbon(0.018, 0.037, 0.0018, line); outline.position.z = -0.008; _patch_lineart.add_child(outline)
		_patch_slit = _patch_disc(0.003, 0.032, line); _patch_slit.position.z = -0.002; _patch_lineart.add_child(_patch_slit)
		var anus_in := _patch_disc(0.006, 0.008, deep); anus_in.position = Vector3(0, 0.046, 0.008); _patch_lineart.add_child(anus_in)
		var anus := _patch_ribbon(0.009, 0.011, 0.0016, line); anus.position = Vector3(0, 0.046, -0.006); _patch_lineart.add_child(anus)
	_patch_lineart.visible = (not _clothes_on) or _pose_id == "opening"
	if not _patch_lineart.visible:
		return
	_skeleton.force_update_all_bone_transforms()
	var ai := _skeleton.find_bone("DEF-ass.L"); var aj := _skeleton.find_bone("DEF-ass.R")
	if ai < 0 or aj < 0:
		return
	var ass_l := (_skeleton.global_transform * _skeleton.get_bone_global_pose(ai)).origin
	var ass_r := (_skeleton.global_transform * _skeleton.get_bone_global_pose(aj)).origin
	var mid := (ass_l + ass_r) * 0.5
	var lateral := (ass_l - ass_r).normalized()
	var post := Vector3(0, 0, -1)
	post = (post - lateral * post.dot(lateral)).normalized()
	var upv := lateral.cross(post).normalized()
	var sc := 0.80
	var oz := 0.115
	var oy := 0.092
	var tilt := 0.15 # leve acompanhamento da pelve sem embutir a entrada (0,38 escondia)
	var upt := (upv * cos(tilt) + post * sin(tilt)).normalized()
	var postt := (post * cos(tilt) - upv * sin(tilt)).normalized()
	var basis := Basis(lateral, upt, -postt).orthonormalized().scaled(Vector3(sc * (1.0 + 0.45 * _opening_amt), sc, sc))
	_patch_lineart.global_transform = Transform3D(basis, mid - upv * oy + post * oz)
	if _patch_slit != null:
		_patch_slit.scale.x = 0.003 * (1.0 + 2.2 * _opening_amt)

func _apply_opening_amount(t: float) -> void:
	if _opening_meshes.is_empty():
		return
	# Jogador no comando apos pegar uma banda (min(L,R) apos faixa
	# morta); senao o ciclo dela na pose opening; senao fechada.
	var amt := 0.0
	if _controles != null and _controles.opening_manual:
		amt = _controles.opening_morph()
	elif _pose != null and _pose.has_method("opening_amount"):
		amt = clampf(float(_pose.opening_amount(t)), 0.0, 1.0)
	_opening_amt = amt
	for entry in _opening_meshes:
		(entry[0] as MeshInstance3D).set_blend_shape_value(int(entry[1]), amt)
	_update_patch_lineart()


## Rot/escala do frame (base * sample) de um osso, p/ compor o
## controle por cima do ciclo sem apagar o jiggle nem acumular.
func _frame_bone(bone_name: String, offsets: Dictionary) -> Dictionary:
	var base: Dictionary = _base_of(bone_name)
	var rot: Quaternion = base["rot"]
	var scale: Vector3 = base.get("scale", Vector3.ONE)
	if offsets.has(bone_name):
		var ch: Dictionary = offsets[bone_name]
		if ch.has("rot"):
			rot = rot * Quaternion.from_euler(ch["rot"])
		if ch.has("scale"):
			scale = scale * (ch["scale"] as Vector3)
	return {"rot": rot, "scale": scale}


## Aplica os tres controles sobre a pose do frame (depois do
## _drive_motion, todo frame). Sinais medidos na sonda de eixos
## (frente 2): DEF-ass/breast.L dela em +x; rolamento/giro em
## controles_02 ja corrigidos. Mao dele so se move na titjob (nas
## outras poses ela e apoio — ride sem mao na nadega, regra vigente;
## quem abre e o jogador, a mao dele nao finge agarrar a banda).
func _apply_player_controls() -> void:
	_apply_opening_amount(_time)
	var offsets: Dictionary = {}
	if _pose != null and _pose.has_method("sample"):
		offsets = _pose.sample(_time)
	for side in ["l", "r"]:
		var sfx := ".L" if side == "l" else ".R"
		var ass_idx := _skeleton.find_bone("DEF-ass" + sfx)
		if ass_idx >= 0:
			var fr := _frame_bone("DEF-ass" + sfx, offsets)
			_skeleton.set_bone_pose_rotation(ass_idx,
				fr["rot"] * Quaternion(Vector3.UP, _controles.buttock_roll(side)))
		var br_idx := _skeleton.find_bone("DEF-breast" + sfx)
		if br_idx >= 0:
			var bfr := _frame_bone("DEF-breast" + sfx, offsets)
			_skeleton.set_bone_pose_rotation(br_idx,
				bfr["rot"] * Quaternion(Vector3.UP, _controles.breast_turn(side)))
			_skeleton.set_bone_pose_scale(br_idx,
				(bfr["scale"] as Vector3) * _controles.breast_scale(side))
		if _male_skeleton != null and _pose_id == "titjob":
			_apply_male_hand_contact("breast", side)
		elif _male_skeleton != null and _controles.opening_manual \
				and float(_controles.buttock[side]["value"]) > 0.001 \
				and _pose_id in ["amazon", "ass", "boner", "cum", "base"]:
			# Contato macio/agarre (Lucas: maos aparecem interagindo):
			# ao abrir as bandas pelo jogador, a mao dele acompanha a
			# banda p/ fora e fecha. Ride fica fora (sem mao na
			# nadega) e opening e dela (maos dela abrem).
			_apply_male_hand_contact("buttock", side)
	# Opening dela: maos/braco/pelve seguem a abertura do JOGADOR
	# (OPEN_PULL x morph manual), nao o ciclo dela.
	if _pose_id == "opening" and _controles.opening_manual and _pose != null:
		var script := _pose.get_script() as GDScript
		if script != null:
			var pull: Dictionary = script.get_script_constant_map().get("OPEN_PULL", {})
			for bone_name in pull.keys():
				var idx: int = _bone_index.get(String(bone_name), -1)
				if idx < 0:
					idx = _skeleton.find_bone(String(bone_name))
				if idx >= 0:
					var base: Dictionary = _base_of(String(bone_name))
					_skeleton.set_bone_pose_rotation(idx, base["rot"]
						* Quaternion.from_euler((pull[bone_name] as Vector3)
							* _controles.opening_morph()))
	if _controles.piece_manual:
		set_piece_depth(_controles.piece_depth_m())
	elif _piece_depth != 0.0:
		# Sem manual a peca e engajada (0 mm): nao deixar profundidade
		# velha no no se o controle foi resetado.
		set_piece_depth(0.0)


## Mao dele no contato: acompanha aperto/abertura (offset em
## espaco do palco convertido p/ o espaco local do pai do osso) e
## os dedos fecham ao agarrar, compondo sobre o curl do palco.
func _apply_male_hand_contact(control: String, side: String) -> void:
	var sfx: String = _male_hand_suffix_for_side.get(side, "")
	if control == "buttock" and _skeleton != null:
		# Agarre na banda: a mao dele mais perto da banda daquele
		# lado vai ate ela por IK (offset so em x era o eixo errado
		# na ass, onde o lateral dela e z, e a mao nem chegava).
		var ass_w := _bone_world(_skeleton, "DEF-ass." + ("L" if side == "l" else "R"))
		var pelvis_w := _bone_world(_skeleton, "DEF-spine")
		if ass_w != Vector3.ZERO and pelvis_w != Vector3.ZERO:
			var other_w := _bone_world(_skeleton, "DEF-ass." + ("R" if side == "l" else "L"))
			var lateral := ass_w - other_w
			lateral.y = 0.0
			lateral = lateral.normalized() if lateral.length() > 0.01 else Vector3.RIGHT
			# Mao do mesmo lado lateral da banda (distancia escolhia a
			# mesma mao p/ os dois lados na ass).
			var dot_l := (_bone_world(_male_skeleton, "DEF-hand.L") - pelvis_w).dot(lateral)
			var dot_r := (_bone_world(_male_skeleton, "DEF-hand.R") - pelvis_w).dot(lateral)
			sfx = ".L" if dot_l >= dot_r else ".R"
			var male_pelvis := _bone_world(_male_skeleton, "DEF-spine")
			var posterior := male_pelvis - pelvis_w
			posterior.y = 0.0
			posterior = posterior.normalized() if posterior.length() > 0.01 else -lateral
			var amount := clampf(float(_controles.buttock[side]["value"]), 0.0, 1.0)
			var hand_w := _bone_world(_male_skeleton, "DEF-hand" + sfx)
			var target := ass_w + posterior * 0.22 + lateral * (0.03 + 0.045 * amount) \
				- Vector3.UP * 0.04
			_ik_hand(sfx.substr(1), hand_w.lerp(target, amount))
			var hi2 := _male_skeleton.find_bone("DEF-hand" + sfx)
			if hi2 >= 0:
				var now_w := _bone_world(_male_skeleton, "DEF-hand" + sfx)
				var delta := (target - now_w) * amount
				if delta.length() > 0.22:
					delta = delta.normalized() * 0.22
				var par2 := _male_skeleton.get_bone_parent(hi2)
				var local2 := delta
				if par2 >= 0:
					var pb2: Basis = _male_skeleton.global_transform.basis \
						* _male_skeleton.get_bone_global_pose(par2).basis
					local2 = pb2.inverse() * delta
				_male_skeleton.set_bone_pose_position(hi2,
					_male_skeleton.get_bone_pose_position(hi2) + local2)
	if sfx.is_empty() or not _male_hand_base.has(sfx):
		return
	var hand_idx := _male_skeleton.find_bone("DEF-hand" + sfx)
	if hand_idx < 0:
		return
	if control != "buttock":
		var off_world: Vector3 = _controles.male_hand_offset(control, side)
		var parent_idx := _male_skeleton.get_bone_parent(hand_idx)
		var local_delta := off_world
		if parent_idx >= 0:
			var parent_basis: Basis = _male_skeleton.global_transform.basis \
				* _male_skeleton.get_bone_global_pose(parent_idx).basis
			local_delta = parent_basis.inverse() * off_world
		_male_skeleton.set_bone_pose_position(hand_idx,
			(_male_hand_base[sfx] as Vector3) + local_delta)
	var curl: float = _controles.male_hand_curl(control, side)
	for finger in ["f_index", "f_middle", "f_ring", "f_pinky"]:
		for seg in ["01", "02", "03"]:
			var bn := "DEF-%s.%s%s" % [finger, seg, sfx]
			if not _male_finger_base.has(bn):
				continue
			var fi := _male_skeleton.find_bone(bn)
			if fi >= 0:
				var seg_factor := 0.7 if seg != "02" else 1.0
				_male_skeleton.set_bone_pose_rotation(fi,
					(_male_finger_base[bn] as Quaternion)
					* Quaternion(Vector3.RIGHT, curl * seg_factor))


## Eixo de arraste na tela do controle selecionado: banda = do
## centro p/ fora; seio = do seio p/ o centro; peca = eixo da
## haste (colapsado p/ camera: vertical, p/ cima aprofunda).
func _control_axis_screen() -> Vector2:
	if _drag_control == "piece":
		var ax := _piece_screen_axis()
		return ax if ax != Vector2.ZERO else Vector2(0.0, -1.0)
	var pair := ["buttock_l", "buttock_r"] if _drag_control == "buttock" \
		else ["breast_l", "breast_r"]
	var a: Vector2 = _affordances.ball_screen_position(pair[0])
	var b: Vector2 = _affordances.ball_screen_position(pair[1])
	if a == Vector2.INF or b == Vector2.INF:
		return Vector2.ZERO
	# Par colapsado na tela (titjob lateral: bolinhas dos seios a
	# ~7 px, sonda frente 2): o eixo lateral nao le; convencao
	# vertical como a peca colapsada — arrastar p/ cima abre/aperta.
	if a.distance_to(b) < 48.0:
		return Vector2(0.0, -1.0)
	var outward := (a if _drag_side == "l" else b) - (a + b) * 0.5
	if outward.length_squared() < 1.0:
		return Vector2.ZERO
	return outward.normalized() if _drag_control == "buttock" \
		else -outward.normalized()


func _begin_control_drag() -> bool:
	var sel := String(_affordances.selected_id())
	_drag_control = ""
	_drag_side = ""
	if sel.begins_with("buttock_"):
		_drag_control = "buttock"
		_drag_side = sel.substr(8)
	elif sel.begins_with("breast_"):
		_drag_control = "breast"
		_drag_side = sel.substr(7)
	elif sel == "piece":
		_drag_control = "piece"
	return _drag_control != ""


func _drag_control_by(relative_px: Vector2) -> void:
	if _controles == null:
		return
	var axis := _control_axis_screen()
	match _drag_control:
		"buttock":
			_controles.drag_buttock(_drag_side, relative_px, axis)
		"breast":
			_controles.drag_breast(_drag_side, relative_px, axis)
		"piece":
			var canal := InternalAnatomy.canal_for_pose(_pose_id)
			var squeeze_mm := 0.0
			var depth01 := 1.0
			if canal != "" and not _canal_state.is_empty():
				var depth := float(_canal_state["depth"])
				squeeze_mm = InternalAnatomy.mean_squeeze(canal, depth,
					InternalAnatomy.PIECE_SHAFT_RADIUS) * 1000.0
				depth01 = depth / float(InternalAnatomy.CANALS[canal]["length"])
			# Entrada desalinhada bloqueada (frente 4): ponta fora do
			# canal e lateral alem do limiar -> aprofundar nao entra
			# (desliza/recua livre; alinhada entra). Vale p/ boca e
			# vagina: e a regra de contato, nao so do blow.
			var deepening := Controles02.drag_delta(relative_px, axis) > 0.0001
			var misaligned := canal != "" and not _canal_state.is_empty() \
				and float(_canal_state["depth"]) < 0.01 \
				and float(_canal_state["lateral"]) > ENTRY_ALIGN_MAX_LAT
			var over_cap := canal != "" and not _canal_state.is_empty() \
				and float(_canal_state["depth"]) \
				>= InternalAnatomy.capacity_m(canal)
			if not (deepening and (misaligned or over_cap)):
				_controles.drag_piece(relative_px, axis, squeeze_mm, depth01)


func _drive_motion_inner() -> void:
	_apply_opening_amount(_time)
	# 1. Poses com sample(t) (ride, amazon, ass): offsets por osso,
	# SOMADOS à postura base (rotação: base * offset; posição: base + offset;
	# escala: base * fator, quando o canal traz "scale" -- a escala da
	# cadeia da coluna varia ao longo do ciclo e move o peito, que nao tem
	# canal proprio; sem ela o jiggle do peito fica parcial).
	if _pose.has_method("sample"):
		var offsets: Dictionary = _pose.sample(_time)
		for bone_name in offsets.keys():
			var idx: int = _bone_index.get(String(bone_name), -1)
			if idx < 0:
				continue
			var ch: Dictionary = offsets[bone_name]
			var base: Dictionary = _base_of(String(bone_name))
			if ch.has("rot"):
				var off_rot := Quaternion.from_euler(ch["rot"])
				_skeleton.set_bone_pose_rotation(idx, base["rot"] * off_rot)
			if ch.has("pos"):
				_skeleton.set_bone_pose_position(idx, base["pos"] + ch["pos"])
			if ch.has("scale"):
				var base_scale: Vector3 = base.get("scale", Vector3.ONE)
				_skeleton.set_bone_pose_scale(idx, base_scale * ch["scale"])
	# Acompanhamento por fase da peca (V-VAL-17, amazon): alonga/encurta
	# e mira a peca por fase, seguindo o quique dela. A mira e uma
	# rotacao em quadro MUNDO sobre a origem do root (o armature da peca
	# e escala 0,415777 pura, sem rotacao — entao a rotacao local do root
	# e R_mundo * base_rot). A escala multiplica a escala base do
	# DEF-Bone (a cadeia estica linearmente sobre a origem dele). So a
	# amazon fornece penis_track(); as demais poses nao sao tocadas.
	if _pose.has_method("penis_track") and _penis_skeleton != null:
		var trk: Dictionary = _pose.penis_track(_time)
		var proot_idx := _penis_skeleton.find_bone("root")
		var pbase_root: Dictionary = _penis_base_pose.get("root", {})
		if proot_idx >= 0 and trk.has("rot"):
			var trv: Vector3 = trk["rot"]
			var tang: float = trv.length()
			if tang > 0.0001:
				var trq := Quaternion(trv / tang, tang)
				_penis_skeleton.set_bone_pose_rotation(proot_idx, trq * pbase_root.get("rot", Quaternion.IDENTITY))
		if proot_idx >= 0 and trk.has("pos"):
			var tpv: Vector3 = trk["pos"]
			if tpv.length_squared() > 0.0:
				# Translacao em quadro mundo: o mount come translates
				# (escala 0,415777 do armature) — divide por ela.
				_penis_skeleton.set_bone_pose_position(proot_idx, pbase_root.get("pos", Vector3.ZERO) + tpv / 0.415777)
		var pdef_idx := _penis_skeleton.find_bone("DEF-Bone")
		if pdef_idx >= 0 and trk.has("scale"):
			var pbase_def: Dictionary = _penis_base_pose.get("DEF-Bone", {})
			_penis_skeleton.set_bone_pose_scale(pdef_idx, pbase_def.get("scale", Vector3.ONE) * float(trk["scale"]))
	# Movimento do masculino por fase (V-VAL-17c, amazon): a pelve dele
	# sobe/desce com o ciclo (fonte: pen_base no Blender, 48,9 mm de
	# curso). Translacao de NO em quadro mundo, igual ao male_shift —
	# move o masculino E a peca juntos, entao a peca continua presa a
	# pelve dele. So a amazon fornece male_track(); as demais poses nao
	# sao tocadas.
	if _pose.has_method("male_track") and _male_model != null and _penis != null:
		var moff: Vector3 = _pose.male_track(_time)
		var mshift := Vector3.ZERO
		if _pose.has_method("male_shift"):
			mshift = _pose.male_shift()
		# A peca acompanha a pelve dele E mantem a profundidade
		# manual do jogador (0.2): sem o termo do eixo, o track
		# apagava o arraste a cada frame (amazon/boner). O aim
		# (frente 4) compoe por fora nos dois nos.
		_piece_track_offset = moff
		_apply_pair_transforms()
	# Fluido (blow: sample() + corpo congelado em f694 — o fluido usa o
	# frame linear, não o loop, então cresce uma vez e fica).
	if _fluid != null and _pose.has_method("frame_for_time"):
		_fluid.update_fluid(_pose.frame_for_time(_time), _time)
		return
	# 2. Poses por frame (blow, boner, cum).
	if not _pose.has_method("frame_for_time"):
		return
	var frame: float = _pose.frame_for_time(_time)
	# Blow: abertura da boca por osso (~10° no DEF-jaw).
	if _pose.has_method("jaw_angle_deg"):
		_set_jaw(_pose.jaw_angle_deg(frame))
	# Boner: quadril (pitch em rotX; no quadro local do pai, Z é altura
	# e Y é profundidade — rise vai em Z, depth em Y).
	if _pose.has_method("hips_pitch_deg"):
		var pitch: float = deg_to_rad(float(_pose.hips_pitch_deg(frame)))
		var rise: float = 0.0
		var depth: float = 0.0
		if _pose.has_method("hips_rise_mm"):
			rise = float(_pose.hips_rise_mm(frame)) / 1000.0
		if _pose.has_method("hips_depth_mm"):
			depth = float(_pose.hips_depth_mm(frame)) / 1000.0
		_set_hips(pitch, rise, depth)
	# Boner: crescimento da peca (erecao) — escala do `root` da peca,
	# de murcha para ereta nos primeiros 8,29 s (curva medida no Blender),
	# depois ereta. A escala final bate o PENIS_BASE_POSE.
	if _pose.has_method("piece_root_scale") and _penis_skeleton != null:
		var root_idx := _penis_skeleton.find_bone("root")
		if root_idx >= 0:
			_penis_skeleton.set_bone_pose_scale(root_idx, _pose.piece_root_scale(_time))
	# Cum: corpo congelado — nenhum movimento de osso (só o fluido,
	# que é estado: o evento crescente renderizado + o vazamento por
	# gravidade).
	if _fluid != null:
		_fluid.update_fluid(frame, _time)


func _set_jaw(angle_deg: float) -> void:
	# DEF-jaw é o osso de deformação (tem o peso da pele); DEF-jaw_master
	# é o controle. Girar só um evita dobrar a abertura. O eixo é o X
	# local (dobradiça); o sinal é a melhor leitura do medido no blow
	# (rotX do maxilar aumenta ~10° ao abrir) — se abrir ao contrário no
	# aparelho, é uma inversão de sinal aqui. Soma por cima da postura
	# base do maxilar.
	var idx: int = _bone_index.get("DEF-jaw", -1)
	var bone_name := "DEF-jaw"
	if idx < 0:
		idx = _bone_index.get("DEF-jaw_master", -1)
		bone_name = "DEF-jaw_master"
	if idx < 0:
		return
	var base: Dictionary = _base_of(bone_name)
	_skeleton.set_bone_pose_rotation(idx, base["rot"] * Quaternion(Vector3.RIGHT, deg_to_rad(angle_deg)))


func _set_hips(pitch_rad: float, rise_m: float, depth_m: float) -> void:
	var idx: int = _bone_index.get("DEF-spine", -1)
	if idx < 0:
		return
	# Soma por cima da postura base da coluna.
	var base: Dictionary = _base_of("DEF-spine")
	_skeleton.set_bone_pose_rotation(idx, base["rot"] * Quaternion(Vector3.RIGHT, pitch_rad))
	_skeleton.set_bone_pose_position(idx, base["pos"] + Vector3(0.0, depth_m, rise_m))


func _framing_dict() -> Dictionary:
	if _pose.has_method("spec"):
		var spec: Dictionary = _pose.spec()
		if spec.has("framing") and spec["framing"] is Dictionary:
			return spec["framing"]
	if _pose.has_method("station_spec"):
		return _pose.station_spec()
	return {}


func _face_for(framing: Dictionary) -> String:
	if framing.has("face"):
		return str(framing["face"])
	# Sem "face": o oral é frontal, o vaginal é traseiro.
	var primary := ""
	if _pose.has_method("spec"):
		primary = str(_pose.spec().get("primary", ""))
	if primary.is_empty() and _pose.has_method("station_spec"):
		primary = str(_pose.station_spec().get("primary", ""))
	if primary == "oral":
		return "front"
	return "back"


## AABB dos ossos da pose no espaço do palco (para enquadrar a câmera
## na personagem de verdade). Os ossos são os da pose (_bone_index);
## a margem no enquadramento cobre a malha além dos ossos.
func _skeleton_aabb() -> AABB:
	var aabb := AABB()
	var first := true
	for bone_name in _bone_index.keys():
		var idx := int(_bone_index[bone_name])
		var xf: Transform3D = _skeleton.get_bone_global_pose(idx)
		var p: Vector3 = _skeleton.global_transform * xf.origin
		if first:
			aabb = AABB(p, Vector3.ZERO)
			first = false
		else:
			aabb = aabb.expand(p)
	return aabb


## Fit de perspectiva por osso: para cada ponto da pose (centro dos
## ossos do esqueleto, em mundo), calcula a distância mínima da câmera
## (ao longo de `dir`, a partir de `look`) para que o ponto caiba no
## quadro — levando em conta o ângulo real dele fora do eixo de visão,
## não só a meia-extensão da AABB. A AABB superestima a distância em
## poses horizontais (o `blow` ficava a 2,29 m, altura 0,45 do quadro)
## porque o termo de profundidade (`aabb.size.z * 0,5`) empurrava a
## câmera para trás sem necessidade. `margin` é a folga (1,2 = 20%).
func _fit_distance(points: Array, look: Vector3, dir: Vector3, fov_rad: float, aspect: float, margin: float) -> float:
	var right := dir.cross(Vector3.UP).normalized()
	var up := right.cross(dir).normalized()
	var half_fov_rad := fov_rad
	var tan_v := tan(half_fov_rad)
	var tan_h := tan_v * maxf(aspect, 0.1)
	var max_d := 0.0
	for p in points:
		var pt: Vector3 = p - look
		var z := pt.dot(dir)
		var x := absf(pt.dot(right))
		var y := absf(pt.dot(up))
		# Distância para o ponto caber na horizontal e na vertical:
		# o ponto está a (d - z) da câmera, então d >= x/tan_h + z
		# e d >= y/tan_v + z (z > 0 é para o lado da câmera; um
		# ponto atrás do alvo (z < 0) precisa de MENOS distância).
		var d := maxf(x / tan_h + z, y / tan_v + z)
		max_d = maxf(max_d, d)
	return maxf(max_d, 0.0) * margin


func _frame_camera() -> void:
	_camera.fov = 50.0
	var eye := DEFAULT_EYE
	var look := DEFAULT_LOOK
	if _pose.has_method("camera_eye") and _pose.has_method("camera_look"):
		# Base: já em coordenadas Godot.
		eye = _pose.camera_eye()
		look = _pose.camera_look()
		if _pose_id == "blow_grossa":
			# GAP 1 (PLANO_GLM_BLOW_REFERENCIAS §GAP 1): composição
			# retrato e paisagem com as constantes do palco (acima),
			# escolhidas pelo aspecto da janela.
			var vp := _camera.get_viewport().get_visible_rect().size
			var aspect := vp.aspect() if vp.y > 0.0 else 16.0 / 9.0
			if aspect >= 1.0:
				# Paisagem: par alternativo na mesma linha de mira, recuo
				# curto e alvo no peito — cintura corta o rodapé, sem a
				# faixa preta do pull largo nem o corpo dele inteiro.
				# R13 (2026-12-17): fov 50→42 e alvo 0,72→0,74 — fecha o
				# quadro (menos faixa escura no topo, corte mais perto da
				# cintura como na ref d9988248) com GUARDA NUMERICA de
				# cabeca inteira: margem do topo da cabeca/franja ≥ 20 px
				# medida nas 8 fases (t00..t95) contra o estado GAP1
				# (margem 77–83 px). fov 34 da camada 2 cortava a cabeca
				# (revertido); 42 com mira 0,74 mantém folga medida.
				eye = GROSSA_CAMERA_EYE_LAND
				look = GROSSA_CAMERA_LOOK_LAND
				_camera.fov = 40.0
			else:
				# Retrato (celular): a camera fixa de paisagem virava close
				# gigante com a cabeca cortada (teste do Lucas no aparelho).
				# Recuo curto na linha do retrato: cabeca perto do topo,
				# cintura corta o quadro (ref 5e). O pull 2,05 antigo
				# revelava o corpo inteiro diagonal com a perna dele no
				# quadro. Camada 2: fov 36 fecha no torso — corta na cintura
				# (patch so encosta no canto) sem cortar a cabeca (folha lida;
				# fov 40/dy 0,20 cortava o topo da cabeca).
				# R15 (2026-12-17): mira 0,13 -> 0,065 — sobe o alvo ~65 mm
				# (~140 px no quadro): o sliver do patch.mesh.anatomica no
				# canto inferior (a 50 px da borda, x 549–556, t00/t50/t90)
				# sai do quadro e a cabeca inteira ganha margem de topo
				# medida (0 -> ~30 px, guarda >= 20 px, mesmo criterio da
				# R13). Sonda fov 50 na mesma mira mediu o corte do cabelo
				# (~23 px acima do quadro em 0,13->0,09) para dimensionar
				# o valor unico; 0,095/0,09 deixavam o cabelo cortado.
				look.y -= 0.095 # loop10 peitos no retrato sem patch
				var pull := clampf(0.58 / maxf(aspect, 0.2), 1.0, 1.04)
				eye = look + (GROSSA_CAMERA_EYE - look) * pull
				_camera.fov = 38.0
	elif _pose.has_method("camera_pos"):
		# Cum: camera_pos/hips_pos estão em mundo do Blender (Z é a
		# altura) — converte (x, y, z) Blender -> (x, z, y) Godot.
		eye = _blender_to_godot(_pose.camera_pos())
		if _pose.has_method("hips_pos"):
			look = _blender_to_godot(_pose.hips_pos())
		# A câmera explícita corta o topo da cabeça: o crânio está a
		# 30,3° do eixo de visão (limite 25°; o cabelo, a 33,3°).
		# Sobe o alvo 1/4 do caminho pelve→cabeça e afasta a câmera
		# 1,15× — medido: o crânio fica a 21,8° e o cabelo a 24,5°,
		# a pelve continua a 4,3° do eixo (close-up preservado,
		# distância 0,85 m → 0,94 m).
		var head_idx: int = _bone_index.get("DEF-spine.006", -1)
		if head_idx >= 0:
			var head_xf: Transform3D = _skeleton.get_bone_global_pose(head_idx)
			var head_pos: Vector3 = _skeleton.global_transform * head_xf.origin
			look = look + (head_pos - look) * 0.25
			eye = look + (eye - look) * 1.15
	else:
		var framing := _framing_dict()
		if not framing.is_empty():
			var face := _face_for(framing)
			var zoom := float(framing.get("zoom", 1.0))
			var height := float(framing.get("height", 0.10))
			var side := 1.0 if face == "front" else -1.0
			# Enquadra a AABB da pose: a câmera fica na frente/atrás,
			# olhando para o centro da personagem, à distância que cabe
			# a altura e a largura dela no quadro (com margem para a
			# malha além dos ossos). Antes era um ponto fixo (0,1,0) e
			# uma distância fixa (2,4/zoom) para todas as poses — por
			# isso umas ficavam longe demais e outras perto demais.
			var aabb := _skeleton_aabb()
			var center := aabb.get_center()
			if _pose_id == "ass":
				# Centro da AABB caia longe da pelve (cam x 0,264 vs
				# pelve -0,020 medidos): par pequeno no canto. Alvo
				# puxado p/ a pelve, onde banda/mao dele acontecem.
				var pelvis_w := _bone_world(_skeleton, "DEF-spine")
				if pelvis_w != Vector3.ZERO:
					center = pelvis_w.lerp(center, 0.50)
			var vp_size := _camera.get_viewport().get_visible_rect().size
			var aspect := 16.0 / 9.0
			if vp_size.x > 0.0 and vp_size.y > 0.0:
				aspect = vp_size.aspect()
			var fov_rad := deg_to_rad(_camera.fov * 0.5)
			# Fit de perspectiva por osso (não AABB): a câmera fica na
			# frente/atrás, olhando para o centro, à distância mínima
			# para que todos os ossos caibam no quadro. A AABB
			# superestimava a distância em poses horizontais (o `blow`
			# ficava a 2,29 m, altura 0,45 do quadro) e o termo de
			# profundidade (`aabb.size.z * 0,5`) empurrava a câmera
			# para trás sem necessidade. Margem 1,2 para a malha além
			# dos ossos (vestido/saia da `ass` estende além da AABB
			# dos ossos).
			var dir := Vector3(0.0, 0.0, side).normalized()
			var look0 := Vector3(center.x, center.y + height, center.z)
			# Ossos de deformação (DEF-*): são os que movem a malha,
			# incluindo pontas (dedos/pés/cabelo) que a `_bone_index`
			# (só os ossos que a pose define) não cobre — por isso
			# pés/cabelo ficavam cortados. ORG/MCH são controles
			# fora do corpo e não entram (eles empurrariam a câmera
			# para longe, como no fit por todos os ossos).
			var points: Array = []
			for i in range(_skeleton.get_bone_count()):
				var bn := _skeleton.get_bone_name(i)
				if bn.begins_with("DEF-"):
					points.append(_skeleton.global_transform * _skeleton.get_bone_global_pose(i).origin)
			# O masculino também entra no enquadramento (quando presente):
			# as pernas/braços dele estendem além dos ossos dela e
			# ficavam cortados na borda (ride/ass/boner).
			if _male_skeleton != null:
				for i in range(_male_skeleton.get_bone_count()):
					var mbn := _male_skeleton.get_bone_name(i)
					if mbn.begins_with("DEF-"):
						points.append(_male_skeleton.global_transform * _male_skeleton.get_bone_global_pose(i).origin)
			var dist := _fit_distance(points, look0, dir, fov_rad, aspect, 1.2) / maxf(zoom, 0.1)
			eye = Vector3(center.x, center.y + height, center.z + side * dist)
			look = look0
	_camera.position = eye
	_camera.look_at(look, Vector3.UP)
	# N2: guarda a câmera principal e decide se o corte vale nesta pose
	# (só poses traseiras com face "back" explícita — base/blow/cum/amazon
	# não têm face "back" e ficam sem corte).
	_main_eye = eye
	_main_look = look
	_n2_applies = str(_framing_dict().get("face", "")) == "back"
	_in_n2_cut = false
	# Câmera livre: começa no enquadramento principal da pose.
	_enter_free_camera()


## N2 — corte para o close frontal do rosto. Chamado todo frame depois
## de _drive_motion(): durante 4 s a cada 20 s (janelas do V15: ~0–5,
## ~20–23, ~40–47 s), a câmera corta para a frente do rosto em 3/4;
## fora da janela, volta à câmera principal. É um corte (troca
## instantânea), não um movimento de câmera.
func _update_n2_camera() -> void:
	if not _n2_applies or not _lookback_on:
		if _in_n2_cut:
			_camera.position = _main_eye
			_camera.look_at(_main_look, Vector3.UP)
			_in_n2_cut = false
		return
	var head_idx: int = _bone_index.get("DEF-spine.006", -1)
	if head_idx < 0:
		return
	# Rosto no espaço do palco (a pele recebe a pose; com o híbrido ela é
	# sincronizada a partir da referência, então o valor é o visível).
	var head_xf: Transform3D = _skeleton.get_bone_global_pose(head_idx)
	var head_pos: Vector3 = _skeleton.global_transform * head_xf.origin
	# Direção do rosto = eixo Z local da cabeça (na base, ereta e de
	# frente para +Z, é o +Z — medido na sonda probe_n2.gd). Só a
	# componente horizontal: a câmera fica na altura do rosto.
	var face_dir: Vector3 = _skeleton.global_transform.basis * head_xf.basis.z
	face_dir.y = 0.0
	if face_dir.length() < 0.01:
		# Rosto na vertical (olhando para cima/baixo): usa a frente do
		# corpo (da câmera principal ao rosto, no plano horizontal).
		face_dir = head_pos - _main_eye
		face_dir.y = 0.0
		if face_dir.length() < 0.01:
			face_dir = Vector3(0.0, 0.0, 1.0)
	face_dir = face_dir.normalized()
	# 3/4 pela direita dela (~30°): frente + lateral; câmera levemente
	# abaixo do rosto (POV baixo do V15 — rosto no alto do quadro).
	var right := face_dir.cross(Vector3.UP).normalized()
	var framing: Dictionary = N2_POSE_FRAMING.get(_pose_id, {})
	var fwd := float(framing.get("fwd", N2_DIST_FWD))
	var side := float(framing.get("side", N2_DIST_SIDE))
	var look_up := float(framing.get("look_up", 0.0))
	var eye := head_pos + face_dir * fwd + right * side
	eye.y = head_pos.y - N2_EYE_DROP
	_camera.position = eye
	_camera.look_at(head_pos + Vector3(0.0, look_up, 0.0), Vector3.UP)
	_in_n2_cut = true


## Câmera: livre por padrão. Chamado todo frame depois de _drive_motion().
## O Olhar (close do rosto) tem prioridade sobre a livre; fora dele, a
## órbita livre ao redor da personagem.
func _update_camera() -> void:
	if _lookback_on and _n2_applies:
		_update_n2_camera()
		return
	_in_n2_cut = false
	_update_free_camera()


func _update_free_camera() -> void:
	var dir := Vector3(
		sin(_free_yaw) * cos(_free_pitch),
		sin(_free_pitch),
		cos(_free_yaw) * cos(_free_pitch)
	)
	_camera.position = _free_target + dir * _free_dist
	_camera.look_at(_free_target, Vector3.UP)


func _enter_free_camera() -> void:
	_free_target = _main_look
	var dir := _camera.position - _free_target
	_free_dist = clampf(dir.length(), 0.3, 8.0)
	if _free_dist > 0.01:
		var d := dir / _free_dist
		_free_yaw = atan2(d.x, d.z)
		_free_pitch = clampf(asin(clampf(d.y, -1.0, 1.0)), -1.2, 1.2)


## Zoom: roda do mouse e botões +/−. Afasta/aproxima a órbita livre.
func _zoom_by(factor: float) -> void:
	if _cam_locked:
		return
	_free_dist = clampf(_free_dist * factor, 0.3, 8.0)


func _on_zoom_in_pressed() -> void:
	_zoom_by(0.9)


func _on_zoom_out_pressed() -> void:
	_zoom_by(1.0 / 0.9)


## Botão "Travar": trava/destrava a câmera (órbita e zoom não mexem
## quando travada). Para segurar o ângulo achado na câmera livre.
func _on_lock_pressed() -> void:
	_cam_locked = not _cam_locked
	_lock_button.text = "Travar: ON" if _cam_locked else "Travar: OFF"
	print("[PoseStage] trava da câmera %s" % ("ON" if _cam_locked else "OFF"))


## Botão "Animação": liga/desliga o movimento da pose (o tempo congela
## e a personagem fica parada no quadro atual quando desligado).
func _on_anim_pressed() -> void:
	_motion_on = not _motion_on
	_anim_button.text = "Animação: ON" if _motion_on else "Animação: OFF"
	print("[PoseStage] animação %s" % ("ON" if _motion_on else "OFF"))


## Botão "Velocidade": troca a velocidade da animação (1× -> 1,25× ->
## 1,5× -> 0,5× -> 0,25× -> 1×). A animação fica mais lenta ou mais
## rápida sem parar.
func _on_speed_pressed() -> void:
	_motion_speed_idx = (_motion_speed_idx + 1) % MOTION_SPEEDS.size()
	_motion_speed = float(MOTION_SPEEDS[_motion_speed_idx])
	_speed_button.text = "Velocidade: %s×" % _speed_text(_motion_speed)
	print("[PoseStage] velocidade %s×" % _speed_text(_motion_speed))


func _speed_text(speed: float) -> String:
	if speed >= 1.49:
		return "1,5"
	if speed >= 1.24:
		return "1,25"
	if speed >= 0.99:
		return "1"
	if speed >= 0.49:
		return "0,5"
	return "0,25"


func _blender_to_godot(v: Vector3) -> Vector3:
	return Vector3(v.x, v.z, v.y)


func _pose_name() -> String:
	if _pose == null:
		return _pose_id
	if _pose.has_method("display_name"):
		return str(_pose.display_name())
	# Poses sample(t) (ride, amazon, ass) expõem o nome na constante
	# POSE_NAME, não num método display_name().
	var script := _pose.get_script() as GDScript
	if script != null and script.has_method("get_script_constant_map"):
		var constants: Dictionary = script.get_script_constant_map()
		if constants.has("POSE_NAME"):
			return str(constants["POSE_NAME"])
	return _pose_id


## Erecao por atrito + lubrificacao: alimenta o modelo com o
## contato medido do frame anterior (profundidade/velocidade/
## aperto do canal ou garganta; seios+maos na titjob, velocidade
## do bombeamento dela 2,4 Hz V30 como proxy declarado) e aplica
## a geometria. Boner: a curva de crescimento do root ja e o
## visual da erecao gradual — o estado acompanha, a geometria nao
## dobra o crescimento.
func _update_erection(delta: float) -> void:
	if _erection == null or _penis_skeleton == null or delta <= 0.0:
		return
	var params: Dictionary = ErectionModel.params_for(_pose_id)
	var canal := InternalAnatomy.canal_for_pose(_pose_id)
	var pressure := float(params.get("pressure", 0.0))
	var speed := 0.0
	var frac := float(params.get("contact_frac", 0.0))
	if canal != "" and not _canal_state.is_empty():
		# A profundidade medida e quase estatica no palco (ponta
		# engajada, quem se move e o corpo dela) — a velocidade
		# axial do vaivem vem do ciclo da pose (freq/v_pico do
		# modelo), com PORTAO pelo contato real medido: sem
		# profundidade ou desalinhado, nao ha atrito. Murcho
		# alcanca menos fundo (portao menor); conforme endurece,
		# entra mais e o atrito sobe — realimentacao do mecanismo.
		var depth := float(_canal_state["depth"])
		var lateral := float(_canal_state["lateral"])
		var squeeze_mm := InternalAnatomy.mean_squeeze(canal, depth,
			InternalAnatomy.PIECE_SHAFT_RADIUS) * 1000.0
		var gate := clampf(depth / 0.03, 0.0, 1.0) \
			* (1.0 - clampf(lateral / 0.08, 0.0, 1.0))
		pressure = clampf(pressure + squeeze_mm / 20.0, 0.0, 1.0)
		speed = absf(sin(TAU * float(params.get("freq", 0.0)) * _time)) \
			* float(params.get("v_peak", 0.0)) + _canal_speed
		frac = frac * gate
	elif _pose_id == "titjob":
		var squeeze01 := 0.0
		if _controles != null:
			squeeze01 = maxf(_controles.breast_squeeze("l"),
				_controles.breast_squeeze("r"))
		pressure = 0.35 + 0.55 * squeeze01
		frac = 0.45 + 0.30 * squeeze01
		speed = absf(sin(TAU * 2.40 * _time)) * 0.18
	else:
		return
	_erection.step(delta, pressure, speed, frac)
	_apply_erection_geometry()


## Geometria da erecao sobre o autorado (teto = tamanho normal
## duro): escala do DEF-Bone = base autorada x track da fase x
## (diametro, comprimento, diametro) — Y local e o eixo da haste.
## O track continua sendo alcance/engajamento da fase; a erecao e
## rigidez sobre ele. Dobra: rotacao do meio da haste da autorada
## p/ a rigida (4deg) por ease(h) — blow nasce dobrado/murcho e
## endireita duro igual as outras conforme o atrito sobe h.
func _apply_erection_geometry() -> void:
	if _erection == null or _penis_skeleton == null:
		return
	if _pose_id == "boner":
		return
	var g: Dictionary = ErectionModel.geometry(_erection.hardness)
	var def_idx := _penis_skeleton.find_bone("DEF-Bone")
	if def_idx >= 0:
		var base_def: Dictionary = _penis_base_pose.get("DEF-Bone", {})
		var track_s := 1.0
		if _pose != null and _pose.has_method("penis_track"):
			track_s = float(_pose.penis_track(_time).get("scale", 1.0))
		var diam := float(g["diameter_factor"])
		# Lucas 2026-12-16: peca da blow um pouco menos comprida,
		# como nas referencias (d9988248/V10 hurry up: haste visivel
		# ~1,2x a altura do rosto). So comprimento, so oral: -10%,
		# diametro/mira/profundidade/mecanismo intactos.
		var len_f := float(g["length_factor"]) * (0.90 if _is_blow_pose() else 1.0)
		_penis_skeleton.set_bone_pose_scale(def_idx,
			(base_def.get("scale", Vector3.ONE) as Vector3) * track_s
			* Vector3(diam, len_f, diam))
	# Glande proporcional ao exemplo (Lucas 2026-12-16): um pouco
	# menor p/ a introducao inicial ser facil, aumento gradual sem
	# escada ponta->haste — degraus de diametro uniformes nos pesos
	# abaixo, transicao suave entre os ossos; o resto do caminho e
	# a garganta alargando por dentro. So oral.
	if _is_blow_pose():
		# Glande proporcional sem escada (ref 5e: aumento gradual
		# ponta->haste): degraus de diametro mais uniformes entre os
		# ossos (2,5% / 4,5% em vez de 3% / 7%); a glande segue "um
		# pouco menor que a haste", sem banda distinta na juncao.
		# R14: 0,98/0,95 medido — degrau 5,1 -> 5,2 mm (sem ganho) e
		# raios da glande +1,4 mm; revertido. Restante e costura de
		# textura (asset), fora do codigo.
		for spec in [["DEF-Bone.002", 0.975], ["DEF-Bone.001", 0.93]]:
			var bidx := _penis_skeleton.find_bone(String(spec[0]))
			if bidx < 0:
				continue
			var bbase: Dictionary = _penis_base_pose.get(String(spec[0]), {})
			var bf := float(spec[1])
			_penis_skeleton.set_bone_pose_scale(bidx,
				(bbase.get("scale", Vector3.ONE) as Vector3)
				* Vector3(bf, 1.0, bf))
	if _piece_bend_idx >= 0:
		_penis_skeleton.set_bone_pose_rotation(_piece_bend_idx,
			_piece_bend_base_rot.slerp(_piece_bend_hard_rot,
				float(g["ease"])))


## Dobra so inserido (Lucas 2026-12-16): fora do canal a peca fica
## reta e dura (rotacao da erecao/rigidez, sem dobra extra); inserida,
## a segunda metade da haste dobra seguindo a curva do canal (eixo da
## entrada -> eixo profundo) proporcional a profundidade, sem
## atravessar a parede/rosto. Garganta: o tubo na pele e reto
## (aneis <=17 mm, raio 22-44 mm). O deep_axis autoral esta 59 graus
## fora e a curva punha a glande 26-63 mm na parede baixa; girar o
## osso distal "para o eixo" por quaternion local abria 13 graus e
## 35 mm. Na garganta nao ha curva extra: haste reta no eixo da pele
## (centro da glande a 1,1 mm com h=1, medido). Sem canal
## (base/titjob) ou profundidade zero: nenhuma dobra.
func _apply_inserted_bend() -> void:
	if _penis_skeleton == null or _piece_bend_idx < 0:
		return
	var canal := InternalAnatomy.canal_for_pose(_pose_id)
	var depth := 0.0
	if canal != "" and not _canal_state.is_empty():
		depth = float(_canal_state["depth"])
	# Rotacao base: a da geometria da erecao (murcho dobrado -> duro
	# reto); boner/sem modelo: a rigida do _straighten_piece.
	var base_rot := _piece_bend_hard_rot
	if _erection != null and _pose_id != "boner":
		var g: Dictionary = ErectionModel.geometry(_erection.hardness)
		base_rot = _piece_bend_base_rot.slerp(_piece_bend_hard_rot,
			float(g["ease"]))
	_penis_skeleton.set_bone_pose_rotation(_piece_bend_idx, base_rot)
	if canal == "garganta":
		# Curva so inserida, junto da garganta: rasa/saindo (<=25 mm
		# da entrada interna) reta e dura; aprofundando ate o teto
		# de 60 mm a metade distal desce ate 12 graus seguindo a
		# curva do tubo. Fora da boca nada curva.
		var bend_deg := _garganta_bend_deg(depth)
		if bend_deg < 0.1 or _piece_axis.length() < 0.5:
			return
		var gaxis := _piece_axis.normalized()
		var gside := gaxis.cross(Vector3.UP)
		if gside.length() < 0.2:
			return
		gside = gside.normalized()
		var gb0 := _piece_bone_world("DEF-Bone")
		var gb1 := _piece_bone_world("DEF-Bone.002")
		var gb2 := _piece_bone_world("DEF-Bone.001")
		if gb0 == Vector3.ZERO or gb1 == Vector3.ZERO or gb2 == Vector3.ZERO:
			return
		var gseg2 := (gb2 - gb1).normalized()
		# A partir da direcao distal atual (reta dura fora): girar
		# p/ baixo so o trecho inserido. Mirar no eixo de contato
		# endireitava a curva natural (dobra medida caia ao fundo).
		var desired_g := (Basis(gside, -deg_to_rad(bend_deg)) * gseg2).normalized()
		var gqd := Quaternion(gseg2, desired_g)
		var gi0 := _penis_skeleton.find_bone("DEF-Bone")
		if gi0 < 0:
			return
		var gparent := _penis_skeleton.get_bone_global_pose(gi0).basis.orthonormalized()
		var grest := _penis_skeleton.get_bone_rest(_piece_bend_idx).basis.orthonormalized()
		var gframe := gparent * grest
		var gq_local := Quaternion(gframe.inverse() * Basis(gqd) * gframe)
		_penis_skeleton.set_bone_pose_rotation(_piece_bend_idx, gq_local * base_rot)
		return
	var ins := smoothstep(0.0, 0.045, depth)
	if canal == "" or ins <= 0.001 or _skeleton == null:
		return
	var tw := _canal_skin_target(canal)
	var bw := InternalAnatomy.target_world(canal, _skeleton)
	if tw.is_empty():
		tw = bw
	if tw.is_empty() or bw.is_empty():
		return
	var axis: Vector3 = tw["axis"]
	var deep: Vector3 = bw["deep_axis"]
	var length := float(InternalAnatomy.CANALS[canal]["length"])
	var depth01 := clampf(depth / maxf(length, 0.01), 0.0, 1.0)
	var desired := axis.slerp(deep, depth01 * 0.85).normalized()
	var b0 := _piece_bone_world("DEF-Bone")
	var b1 := _piece_bone_world("DEF-Bone.002")
	var b2 := _piece_bone_world("DEF-Bone.001")
	if b0 == Vector3.ZERO or b1 == Vector3.ZERO or b2 == Vector3.ZERO:
		return
	var seg2 := (b2 - b1).normalized()
	if seg2.length() < 0.5 or desired.length() < 0.5:
		return
	var qd := Quaternion.IDENTITY.slerp(Quaternion(seg2, desired), ins)
	var i0 := _penis_skeleton.find_bone("DEF-Bone")
	if i0 < 0:
		return
	var parent_basis := _penis_skeleton.get_bone_global_pose(i0).basis.orthonormalized()
	var rest_basis := _penis_skeleton.get_bone_rest(_piece_bend_idx).basis.orthonormalized()
	var frame := parent_basis * rest_basis
	var q_local := Quaternion(frame.inverse() * Basis(qd) * frame)
	_penis_skeleton.set_bone_pose_rotation(_piece_bend_idx, q_local * base_rot)


## Estado da erecao p/ sonda/teste/status.
func erection_state() -> Dictionary:
	if _erection == null:
		return {}
	return _erection.state()


## Mede a peca contra o canal interno da pose (alvo + friccao).
## Ponta no mundo = ponta medida + eixo * profundidade do slider.
func _update_canal(delta: float) -> void:
	var canal := InternalAnatomy.canal_for_pose(_pose_id)
	if canal == "" or _skeleton == null or _piece_axis == Vector3.ZERO:
		_canal_state = {}
		return
	# Ponta dinamica: murcho nao alcanca tao fundo; duro (h=1) a
	# glande esta no alvo autorado. Boner/sem modelo: fator 1.
	# Composta com follow/aim dinamico da frente 6 (rebase bc50c1f):
	# ponta cheia pelo transform dinamico, encurtada em direcao a
	# base pelo fator de comprimento da erecao.
	var len_f := 1.0
	if _erection != null and _pose_id != "boner":
		len_f = float(ErectionModel.geometry(
			_erection.hardness)["length_factor"])
	var sep_piece := _body_sep() * _body_sep_piece_frac()
	var tip_full := _dyn_pivot + _dyn_rot * (_piece_tip_w + _pair_follow + sep_piece + _aim_corr.basis * _piece_track_offset + _piece_axis_base * _piece_depth - _dyn_pivot) if _dyn_pivot != Vector3.ZERO else _piece_tip_w + _pair_follow + sep_piece + _aim_corr.basis * _piece_track_offset + _piece_axis * _piece_depth
	var root_pt := _piece_root_w + _pair_follow + sep_piece + _aim_corr.basis * _piece_track_offset
	var tip_w := root_pt + (tip_full - root_pt) * len_f
	var ins := InternalAnatomy.insertion(canal, _skeleton, tip_w)
	var skin_tw := _canal_skin_target(canal)
	if canal == "garganta" and _pose_id == "blow_grossa" and not skin_tw.is_empty():
		# Medida no eixo de contato que o tubo agora segue (centrado
		# na peca, curvando p/ baixo), nao no eixo inclinado da pele
		# autorada: entrada = centro dos labios + 12 mm, eixo quase
		# horizontal (mesma mira de _update_blow_aim), ponta real
		# curvada inserida. Antes: profundidade 25,7 mm e lateral
		# 23,3 mm no maximo, contra 66 mm alem dos labios.
		var caxis: Vector3 = skin_tw["axis"]
		caxis.y = clampf(caxis.y, -0.08, 0.02)
		caxis = caxis.normalized()
		var lips_s := _blow_lips_snapshot()
		var entry_c: Vector3 = skin_tw["entry"]
		if lips_s.size() >= 8:
			entry_c = _vmean(lips_s) + caxis * 0.012
		var up_c := caxis.cross(Vector3.UP).cross(caxis).normalized()
		var depth_c := clampf((tip_w - entry_c).dot(caxis), 0.0,
			float(InternalAnatomy.CANALS[canal]["length"]))
		var tip_curved := tip_w - up_c * _garganta_drop(depth_c)
		var path_c := entry_c + caxis * depth_c - up_c * _garganta_drop(depth_c)
		ins = {"depth": depth_c, "lateral": tip_curved.distance_to(path_c),
			"entry": entry_c, "axis": caxis}
	elif not skin_tw.is_empty():
		var rel: Vector3 = tip_w - (skin_tw["entry"] as Vector3)
		var ax: Vector3 = skin_tw["axis"]
		var along := rel.dot(ax)
		ins = {"depth": clampf(along, 0.0,
				float(InternalAnatomy.CANALS[canal]["length"])),
			"lateral": (rel - ax * along).length(),
			"entry": skin_tw["entry"], "axis": ax}
	var depth := float(ins["depth"])
	var speed := absf(depth - _canal_prev_depth) / maxf(delta, 1e-4) if delta > 0.0 else 0.0
	_canal_prev_depth = depth
	_canal_speed = lerpf(_canal_speed, speed, 0.20)
	# Lubrificacao do modelo de erecao entra na friccao/satisfacao:
	# lubrificado reduz mu (desliza), mas sustenta velocidade.
	var lub: float = _erection.lubrication if _erection != null else 0.0
	var hard: float = _erection.hardness if _erection != null else 1.0
	var fric := InternalAnatomy.friction_force(canal, depth,
		InternalAnatomy.PIECE_SHAFT_RADIUS, lub)
	_satisfaction += InternalAnatomy.satisfaction_rate(canal, depth,
		InternalAnatomy.PIECE_SHAFT_RADIUS, speed, lub) * delta
	_canal_state = {"canal": canal, "depth": depth, "lateral": float(ins["lateral"]),
		"friction": fric, "satisfaction": _satisfaction,
		"hardness": hard,
		"lubrication": lub,
		"capacity": InternalAnatomy.capacity_m(canal),
		"contact": InternalAnatomy.contact_state(canal, depth,
			float(ins["lateral"])),
		"squeeze_mm": InternalAnatomy.mean_squeeze(canal, depth,
			InternalAnatomy.PIECE_SHAFT_RADIUS) * 1000.0,
		"entry": ins.get("entry", Vector3.ZERO),
		"axis": ins.get("axis", _piece_axis),
		"bend_deg": _garganta_bend_deg(depth) if canal == "garganta" else 0.0}


func canal_state() -> Dictionary:
	return _canal_state


func _update_status() -> void:
	var text := "Pose: %s" % _pose_name()
	if not _canal_state.is_empty() and float(_canal_state["depth"]) > 0.002:
		text += "  · canal %s %.0f mm · fricção %.1f" % [_canal_state["canal"],
			float(_canal_state["depth"]) * 1000.0, float(_canal_state["friction"])]
	if _erection != null:
		text += "  · rigidez %.0f%%" % (_erection.hardness * 100.0)
	if _controles != null and _controles.status_text() != "":
		text += "  · " + _controles.status_text()
	if _pose.has_method("fluid_amount") and _pose.has_method("frame_for_time"):
		var fluid: float = _pose.fluid_amount(_pose.frame_for_time(_time))
		if fluid > 0.0:
			text += "  · fluido %.0f%%" % (fluid * 100.0)
	_status_label.text = text


## Malhas de vestuário do perfil (upper/lower clothes — `body_010` e
## `panties_001` no `hibana.tres`; o vestido `dress_001` e legado e
## nunca e vestido). Sapatos (`body_009`) e acessórios ficam.
## Os nomes dos nós do GLB podem ter sufixo, por isso a busca é por
## "contém o nome do papel".
func _collect_clothes_meshes() -> void:
	_clothes_meshes.clear()
	if _model == null:
		return
	# Garment meshes come from the profile (upper/lower clothes), not
	# hardcoded names, so the toggle works for any character.
	var roles: Array = []
	if _profile != null:
		roles.append_array(_profile.mesh_roles.get("upper_clothes", []))
		roles.append_array(_profile.mesh_roles.get("lower_clothes", []))
	if roles.is_empty():
		roles = ["body_010", "dress_001"]
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance == null:
			continue
		for role in roles:
			if String(mesh_instance.name).contains(String(role)):
				_clothes_meshes.append(mesh_instance)
				break
	print("[PoseStage] malhas de roupa: %d" % _clothes_meshes.size())


## Aparência "Fidelidade V30" (D-N3/D-N4/D-N8, V-VAL-13/19/22/23).
func _apply_appearance_fixes() -> void:
	_override_skin_hair_albedo()
	_hide_shoes()
	_curl_fingers(_skeleton, FINGER_CURL)


## Guarda-roupa V30 (D-N7): o vestido branco comprido sai — no V30 nao ha
## vestido. A peca inferior e a calcinha branca (`panties_001`, malha
## propria no `hibana.glb`, 6,0 mm sobre a pele + push-out ate 1,0 mm
## de folga nas dobras — o offset sozinho atravessava a pele nas
## dobras concavas e deixava manchas cor-de-pele no frontal; ver
## dn7_build_panties.py): cobrindo as nadegas no ato 1 (`base`, 0,0)
## cobrindo as nadegas no ato 1 (`base`, 0,0) e afastada — deslizada
## para a meia-coxa pelo blend shape `pulled_down` — nos atos 2/4
## (`ride`/`boner`/`amazon`/`ass`) e 3/5 (`blow`/`cum`). E movimento
## real da peca (blend shape), nao alternancia de visibilidade. O
## vestido (`dress_001`) fica no GLB como legado (depreciado, como a
## Burnice) mas nunca e vestido: escondido aqui, fora do toggle.
## O casaco (`body_010`) tambem muda por pose: no V30 a blusa termina
## na cintura (ato 1), mas os paineis compridos escondiam a calcinha
## por tras e liam como casaco longo de lado — o blend shape `shortened`
## (barra para y=1,00 em toda a volta, 2.834 verts) deixa a blusa na
## cintura em pe (`base`/`blow`/`cum`) e comprida nas curvadas
## (`ass`/`ride`/`boner`/`amazon`), onde o corte direto virava uma
## "asa" rigida no corpo dobrado (D-N7b).
const PANTIES_PULLED_DOWN := {
	"base": 0.0,
	"ass": 1.0,
	"ride": 1.0,
	"amazon": 1.0,
	"boner": 1.0,
	"cum": 1.0,
	"blow": 1.0,
	"blow_grossa": 1.0,
	"titjob": 1.0,
	"opening": 1.0,
}
const COAT_SHORTENED := {
	"base": 1.0,
	"ass": 0.0,
	"ride": 0.0,
	"amazon": 0.0,
	"boner": 0.0,
	"cum": 1.0,
	"blow": 1.0,
	"blow_grossa": 1.0,
	"titjob": 1.0,
	"opening": 1.0,
}
## D-N7b: `pulled_down` re-autorado por pose (o original desloca em
## espaco de rest e balona para o torso/costas com a pelve rodada).
## Nas 3 poses de pelve rodada o original zera e o target proprio
## (transporte rigido do drape de `ass` pelo quadro do par de coxas)
## vai a 1,0, por NOME — o Godot expoe os nomes dos targets da
## calcinha. `ass`/`ride`/`titjob`/`base` mantem o original, que passa
## nessas poses. `amazon` tambem mantem o original: o A/B (2026-12-11)
## mostrou o original como faixa horizontal no quadril, melhor que o
## triangulo pendurado do transporte rigido nas coxas divergentes.
const PANTIES_PULLED_DOWN_SHAPE := {
	"cum": "pulled_down_cum",
	"blow": "pulled_down_blow",
	"blow_grossa": "pulled_down_blow",
	"boner": "pulled_down_boner",
}


func _apply_wardrobe_v30() -> void:
	if _model == null:
		return
	var pulled := float(PANTIES_PULLED_DOWN.get(_pose_id, 1.0))
	var shortened := float(COAT_SHORTENED.get(_pose_id, 0.0))
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null:
			continue
		var mname := String(mi.name)
		if mname.contains("dress_001"):
			# Vestido depreciado (D-N7): nunca vestido, mas mantido no GLB.
			mi.visible = false
			continue
		if mname.contains("panties_001"):
			# Malha limpa v2: fonte sem calcinha/morphs de roupa; guarda
			# evita erro de blendshape ausente (roupa e frente separada).
			if mi.mesh == null or mi.mesh.get_blend_shape_count() == 0:
				continue
			var shape_idx := maxi(mi.find_blend_shape_by_name("pulled_down"), 0)
			mi.set_blend_shape_value(shape_idx, pulled)
			var own := String(PANTIES_PULLED_DOWN_SHAPE.get(_pose_id, ""))
			if own != "" and mi.mesh != null:
				var own_idx := mi.find_blend_shape_by_name(own)
				if own_idx >= 0:
					mi.set_blend_shape_value(shape_idx, 0.0)
					mi.set_blend_shape_value(own_idx, 1.0)
					print("[PoseStage] calcinha %s=1.0 (%s)" % [own, _pose_id])
				else:
					print("[PoseStage] AVISO calcinha %s nao encontrado (%s)" % [own, _pose_id])
			else:
				print("[PoseStage] calcinha pulled_down=%.1f (%s)" % [pulled, _pose_id])
		if mname.contains("body_010"):
			# O GLB nao nomeia targets: o unico blend shape do casaco
			# e o `shortened` (indice 0). Malha limpa v2 nao traz morph
			# de roupa: sem target, nao chama set_blend_shape_value.
			if mi.mesh == null or mi.mesh.get_blend_shape_count() == 0:
				print("[PoseStage] casaco sem morph shortened na malha limpa (%s)" % _pose_id)
				continue
			mi.set_blend_shape_value(0, shortened)
			print("[PoseStage] casaco shortened=%.1f (%s)" % [shortened, _pose_id])


## Override de albedo nas malhas de pele e cabelo dela (D-N4, D-N3 cor).
## O material importado é duplicado por superfície (o recurso do GLB não
## é tocado). Detecção pelo NOME do material (valores conferidos no
## probe_mats: albedo_color do importador é sRGB). A escala é aplicada
## no espaço linear (srgb_to_linear -> escala -> linear_to_srgb).
## Pele: skin.001 / skin.face.003 / skin.face.004 / skin.lips (bege) e
## skin.face.002 (textura de pele, albedo branco). Cabelo: hair.sam.007
## (claro, quase branco) / hair.sam.009 (escuro, lilás acinzentado).
func _override_skin_hair_albedo() -> void:
	if _model == null:
		return
	var n_skin := 0
	var n_hair := 0
	var n_nipple := 0
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as StandardMaterial3D
			if mat == null:
				continue
			var nm := String(mat.resource_name)
			var scale := Vector3.ZERO
			var textured := false
			if nm == "skin.001":
				# Corpo: tom do rosto (D-N4 revisado, ver BODY_SKIN_ALBEDO_SCALE).
				scale = BODY_SKIN_ALBEDO_SCALE
				n_skin += 1
			elif nm == "skin.face.003" or nm == "skin.face.004" or nm == "skin.lips":
				# Lábios pálidos da referência: mesmo tratamento da pele do
				# rosto, sem a linha vermelha separada do selo no blow.
				scale = SKIN_ALBEDO_SCALE
				n_skin += 1
			elif nm == "skin.face.002":
				scale = SKIN_ALBEDO_SCALE
				textured = true
				n_skin += 1
			elif nm == "skin.patch.interior" and _pose_id == "opening":
				scale = Vector3(1.95, 1.80, 1.84) # interior rosa, nao vermelho saturado (ref 81)
			elif nm == "canal.vaginal" and _pose_id == "opening":
				scale = Vector3(1.02, 0.90, 0.94) # interior rosa claro (ref 81), nao blob violeta
			elif nm == "patch.mesh.anatomica" and _pose_id == "opening":
				scale = Vector3(1.80, 1.72, 1.76) # rosa menos saturado: lobos vermelhos nas coxas (r4)
			elif nm == "skin.nipple.005":
				# V-VAL-26 aparência: ver NIPPLE_ALBEDO_SCALE.
				scale = NIPPLE_ALBEDO_SCALE
				n_nipple += 1
			elif nm == "hair.sam.007" or nm == "hair.sam.009":
				scale = HAIR_ALBEDO_SCALE
				n_hair += 1
			elif (nm == "eye.white.002" or nm.begins_with("glare.")) and _pose_id == "blow_grossa":
				# Branco/glare estouravam no palco e apagavam a iris
				# castanha (ref 5e: olho semicerrado, iris visivel).
				var dup_white := mat.duplicate() as StandardMaterial3D
				dup_white.albedo_color = Color(0.80, 0.78, 0.76, 0.45 if nm.begins_with("glare.") else 1.0)
				if nm.begins_with("glare."):
					dup_white.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				dup_white.roughness = 0.50
				dup_white.metallic_specular = 0.20
				mi.set_surface_override_material(s, dup_white)
				continue
			elif nm == "eyes.002" and _pose_id == "blow_grossa":
				# Iris castanha clara da ref d9988248 (Lucas
				# 2026-12-16): textura recolorida por matiz
				# (teal 91,162,178 -> castanho claro 199,130,78,
				# brilho quente), so nesta pose.
				var dup_eye := mat.duplicate() as StandardMaterial3D
				dup_eye.albedo_texture = load("res://assets/hibana_eyes_castanho_claro.png")
				dup_eye.albedo_color = Color(0.86, 0.82, 0.80) # sem estourar branco no palco
				dup_eye.roughness = 0.38
				dup_eye.metallic_specular = 0.35
				mi.set_surface_override_material(s, dup_eye)
				continue
			if scale == Vector3.ZERO:
				continue
			var dup := mat.duplicate() as StandardMaterial3D
			if _pose_id == "blow_grossa" and (nm == "hair.sam.007" or nm == "hair.sam.009"):
				# Cabelo preto da referencia d9988248 (Lucas
				# 2026-12-16), so nesta pose: preto azulado com
				# brilho, nao preto chapado. Pega franja, mechas,
				# cortina e o couro cabeludo (head_002 superficie
				# hair.sam.007 — sem ele ficava faixa lilas no topo,
				# medido nas variantes). A 009 e a camada sombra.
				dup.albedo_color = Color(0.035, 0.030, 0.052) if nm == "hair.sam.009" \
						else Color(0.016, 0.015, 0.026)
				dup.roughness = 0.60 if nm == "hair.sam.009" else 0.58
				dup.metallic_specular = 0.40 if nm == "hair.sam.009" else 0.45
				dup.cull_mode = BaseMaterial3D.CULL_DISABLED
				mi.set_surface_override_material(s, dup)
				continue
			if nm == "skin.001":
				# COLOR_0 mescla cor nadega/costas/lados (2026-12-16); sem
				# isto o importador ignora a cor por vertice da pele.
				dup.vertex_color_use_as_albedo = true
				# mesma leitura de pele no corpo inteiro: especular baixo
				# (lados da nadega estouravam branco vs centro/costas)
				dup.metallic_specular = 0.12
				dup.roughness = 0.92
			if textured:
				# Albedo branco x textura: a escala multiplica a textura.
				dup.albedo_color = Color(scale.x, scale.y, scale.z, 1.0).linear_to_srgb()
			else:
				var lin := mat.albedo_color.srgb_to_linear()
				var scaled := Color(lin.r * scale.x, lin.g * scale.y, lin.b * scale.z, mat.albedo_color.a)
				dup.albedo_color = scaled.linear_to_srgb()
			mi.set_surface_override_material(s, dup)
	print("[PoseStage] aparência: %d superfícies de pele, %d de cabelo, %d de mamilo com albedo corrigido" % [n_skin, n_hair, n_nipple])


## D-N8/V-VAL-19: o V30 é descalço (f_080) — o salto alto (papel
## "shoes": body_009) some sempre. Não há botão de sapato.
func _hide_shoes() -> void:
	if _model == null:
		return
	var roles: Array = []
	if _profile != null:
		roles.append_array(_profile.mesh_roles.get("shoes", []))
	if roles.is_empty():
		roles = ["body_009"]
	var n := 0
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		for role in roles:
			if String(node.name).contains(String(role)):
				(node as MeshInstance3D).visible = false
				n += 1
				break
	print("[PoseStage] sapatos escondidos: %d" % n)


## V-VAL-13: enrolamento leve dos dedos (dela e dele — o mesmo fix vale
## para os dois esqueletos). As poses trazem os dedos retos/espalmados;
## o enrolamento sobrevive ao _drive_motion (só toca os canais do
## sample()) e não edita os arquivos de pose. O `curl` é o dict por
## segmento (FINGER_CURL para ela, MALE_FINGER_CURL para ele — zero:
## os dicts dele já trazem a curva relaxada).
func _curl_fingers(skel: Skeleton3D, curl: Dictionary) -> void:
	if skel == null:
		return
	var n := 0
	for finger in ["f_index", "f_middle", "f_ring", "f_pinky"]:
		for seg in ["01", "02", "03"]:
			for side in ["L", "R"]:
				var idx := skel.find_bone("DEF-%s.%s.%s" % [finger, seg, side])
				if idx < 0:
					continue
				var cur: Quaternion = skel.get_bone_pose_rotation(idx)
				var add := Quaternion(Vector3(1, 0, 0), float(curl[seg]))
				skel.set_bone_pose_rotation(idx, cur * add)
				n += 1
	print("[PoseStage] dedos enrolados: %d ossos" % n)


## Arrasto da peça: só a projeção no eixo da haste (na tela) move a
## peça — o componente lateral do arraste é descartado (regra do dono;
## mesmo corte do V1 em drag_penis, que não deixa o lateral virar mira).
## Arrastar ao longo da haste (base->ponta na tela) aprofunda; ao
## contrário, afasta — mesma convenção do V1.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var btn := event as InputEventMouseButton
		if btn.button_index == MOUSE_BUTTON_WHEEL_UP and btn.pressed:
			_zoom_by(0.9)
			get_viewport().set_input_as_handled()
			return
		if btn.button_index == MOUSE_BUTTON_WHEEL_DOWN and btn.pressed:
			_zoom_by(1.0 / 0.9)
			get_viewport().set_input_as_handled()
			return
		if btn.button_index != MOUSE_BUTTON_LEFT:
			return
		if btn.pressed:
			# Affordance primeiro (D1): clicar numa bolinha seleciona
			# o local (a bolinha some e a linha aparece); clicar fora
			# dispensa a seleção. Só começa a órbita livre quando o
			# clique não atingiu uma bolinha. (O arrasto da peça foi
			# desligado junto com o slider — Lucas, 2026-12-09 23:20 —
			# então não há prioridade da peça aqui.)
			if _affordances != null and _affordances.handle_click(btn.position):
				# 0.2: bolinha de controle comeca o arraste do
				# controle (prioridade sobre a orbita). Toque sem
				# arraste nao vira manual (guarda no controles_02).
				_begin_control_drag()
				get_viewport().set_input_as_handled()
			elif not _cam_locked:
				_free_dragging = true
				get_viewport().set_input_as_handled()
		else:
			_piece_dragging = false
			_free_dragging = false
			_drag_control = ""
			_drag_side = ""
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if _drag_control != "":
			_drag_control_by(motion.relative)
			get_viewport().set_input_as_handled()
		elif _free_dragging:
			_free_yaw -= motion.relative.x * 0.005
			_free_pitch = clampf(_free_pitch - motion.relative.y * 0.005, -1.2, 1.2)
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if _affordances != null and _affordances.handle_click(touch.position):
				_touch_on_ball = true
				_begin_control_drag()
				get_viewport().set_input_as_handled()
		else:
			_touch_on_ball = false
			_drag_control = ""
			_drag_side = ""
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if _drag_control != "":
			_drag_control_by(sd.relative)
			get_viewport().set_input_as_handled()
		elif not _piece_dragging and not _cam_locked and not _touch_on_ball:
			_free_yaw -= sd.relative.x * 0.005
			_free_pitch = clampf(_free_pitch - sd.relative.y * 0.005, -1.2, 1.2)
			get_viewport().set_input_as_handled()


## Raio-X da garganta: carrega o estado salvo (padrao OFF na
## primeira vez). Meta "xray_on" sobrescreve sem salvar.
func _load_xray_state() -> void:
	if has_meta("xray_on"):
		_xray_on = bool(get_meta("xray_on"))
		_xray_loaded = true
		return
	if _xray_loaded:
		return
	_xray_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(XRAY_CONFIG_PATH) == OK:
		_xray_on = bool(cfg.get_value("palco", "raio_x", false))
	else:
		_xray_on = false


func _save_xray_state() -> void:
	var cfg := ConfigFile.new()
	cfg.load(XRAY_CONFIG_PATH)
	cfg.set_value("palco", "raio_x", _xray_on)
	cfg.save(XRAY_CONFIG_PATH)


func _update_xray_button() -> void:
	if _xray_button != null:
		_xray_button.text = "Raio-X: ON" if _xray_on else "Raio-X: OFF"


func _on_xray_pressed() -> void:
	_xray_on = not _xray_on
	_save_xray_state()
	_update_xray_button()
	_apply_xray()
	print("[PoseStage] raio-x garganta %s" % ("ON" if _xray_on else "OFF"))


## Aplica o estado na superficie canal.garganta do modelo dela:
## OFF = invisivel (a garganta nao aparece no palco); ON = tubo
## magenta sem teste de profundidade, visivel atraves da cabeca.
## So a garganta: o canal vaginal mantem o material autorado
## (interior do opening/ride nao e raio-X). O override sobrevive
## ao _blow_flush (material da superficie e preservado la).
func _apply_xray() -> void:
	_update_xray_button()
	if _model == null:
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if _xray_on:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		# So faces frontais: frente+verso empilhados liam balao
		# magenta solido sob a boca no palco.
		mat.cull_mode = BaseMaterial3D.CULL_BACK
		mat.albedo_color = Color(1.0, 0.45, 0.92, 0.32)
		mat.no_depth_test = true
		mat.render_priority = 4
	else:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mat.render_priority = -2
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for surf in mi.mesh.get_surface_count():
			var smat := mi.mesh.surface_get_material(surf)
			if smat != null and String(smat.resource_name) == "canal.garganta":
				mi.set_surface_override_material(surf, mat)


## Corpo do homem: estado salvo (padrao ON = corpo visivel).
## Meta "male_body_on" sobrescreve sem salvar (prints/testes).
func _load_male_body_state() -> void:
	if has_meta("male_body_on"):
		_male_body_on = bool(get_meta("male_body_on"))
		_male_body_loaded = true
		return
	if _male_body_loaded:
		return
	_male_body_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(XRAY_CONFIG_PATH) == OK:
		_male_body_on = bool(cfg.get_value("palco", "corpo_dele", true))
	else:
		_male_body_on = true


func _save_male_body_state() -> void:
	var cfg := ConfigFile.new()
	cfg.load(XRAY_CONFIG_PATH)
	cfg.set_value("palco", "corpo_dele", _male_body_on)
	cfg.save(XRAY_CONFIG_PATH)


func _update_male_body_button() -> void:
	if _male_body_button != null:
		_male_body_button.text = "Corpo dele: ON" if _male_body_on else "Corpo dele: OFF"


func _on_male_body_pressed() -> void:
	_male_body_on = not _male_body_on
	_save_male_body_state()
	_apply_male_body()
	print("[PoseStage] corpo dele %s (OFF = so maos + peca)" % ("ON" if _male_body_on else "OFF"))


## Aplica o toggle: ON = pele inteira dele; OFF = so a copia
## filtrada das maos. A peca e modelo separado e nunca some.
## Roupa/cabelo/rosto dele ja estao escondidos e nao voltam.
func _apply_male_body() -> void:
	_update_male_body_button()
	for pair in _male_body_pairs:
		var full := pair["full"] as MeshInstance3D
		var hands := pair["hands"] as MeshInstance3D
		if full != null:
			full.visible = _male_body_on
		if hands != null:
			hands.visible = not _male_body_on


## Constroi, para cada malha visivel dele com skin (pele body_008),
## uma copia so com triangulos de mao/dedos: peso somado dos ossos
## DEF-hand/DEF-f_*/DEF-thumb >= 0,4 nos tres vertices (pulso
## fecha sem puxar antebraco). Mesmo material/skin/esqueleto da
## original, entao a mao segue pose, curl e IK identicos.
func _build_male_hands_only() -> void:
	_male_body_pairs.clear()
	if _male_model == null or _male_skeleton == null:
		return
	for node in _male_model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.skin == null:
			continue
		var hand_binds := {}
		for b in mi.skin.get_bind_count():
			var bn := String(mi.skin.get_bind_name(b))
			if bn.begins_with("DEF-hand") or bn.begins_with("DEF-f_") or bn.begins_with("DEF-thumb"):
				hand_binds[b] = true
		if hand_binds.is_empty():
			continue
		var new_mesh := ArrayMesh.new()
		var kept_total := 0
		for surf in mi.mesh.get_surface_count():
			var arrays: Array = mi.mesh.surface_get_arrays(surf)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			if verts.is_empty() or bones.is_empty() or weights.is_empty():
				continue
			var per := bones.size() / verts.size()
			if per <= 0:
				continue
			var hand_w := PackedFloat32Array()
			hand_w.resize(verts.size())
			for v in verts.size():
				var acc := 0.0
				for k in per:
					if hand_binds.has(bones[v * per + k]):
						acc += weights[v * per + k]
				hand_w[v] = acc
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var tri_count := (indices.size() / 3) if not indices.is_empty() else (verts.size() / 3)
			var remap := {}
			var order: Array[int] = []
			var new_indices := PackedInt32Array()
			for t in tri_count:
				var tri := [0, 0, 0]
				for k in 3:
					tri[k] = indices[t * 3 + k] if not indices.is_empty() else t * 3 + k
				if hand_w[tri[0]] < 0.4 or hand_w[tri[1]] < 0.4 or hand_w[tri[2]] < 0.4:
					continue
				for k in 3:
					var old_v: int = tri[k]
					if not remap.has(old_v):
						remap[old_v] = order.size()
						order.append(old_v)
					new_indices.append(remap[old_v])
			if new_indices.is_empty():
				continue
			var new_arrays: Array = []
			new_arrays.resize(Mesh.ARRAY_MAX)
			for a in Mesh.ARRAY_MAX:
				var src = arrays[a]
				if src == null:
					continue
				if a == Mesh.ARRAY_INDEX:
					new_arrays[a] = new_indices
					continue
				var stride := 1
				if a == Mesh.ARRAY_TANGENT:
					stride = 4
				elif a == Mesh.ARRAY_BONES or a == Mesh.ARRAY_WEIGHTS:
					stride = per
				var dst = src.duplicate()
				dst.resize(0)
				for old_v in order:
					for k in stride:
						dst.append(src[old_v * stride + k])
				new_arrays[a] = dst
			var flags := Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if per == 8 else 0
			new_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arrays, [], {}, flags)
			var mat := mi.get_surface_override_material(surf)
			if mat == null:
				mat = mi.mesh.surface_get_material(surf)
			if mat != null:
				new_mesh.surface_set_material(new_mesh.get_surface_count() - 1, mat)
			kept_total += new_indices.size() / 3
		if kept_total == 0:
			continue
		var hands := MeshInstance3D.new()
		hands.name = String(mi.name) + "_maos"
		hands.mesh = new_mesh
		hands.skin = mi.skin
		hands.skeleton = mi.skeleton
		hands.transform = mi.transform
		hands.cast_shadow = mi.cast_shadow
		mi.get_parent().add_child(hands)
		_male_body_pairs.append({"full": mi, "hands": hands, "kept": kept_total})
		print("[PoseStage] maos dele filtradas: %s %d triangulos" % [mi.name, kept_total])
	_apply_male_body()


func _on_clothes_pressed() -> void:
	_clothes_on = not _clothes_on
	for mesh_instance in _clothes_meshes:
		mesh_instance.visible = _clothes_on
	_clothes_button.text = "Roupa: ON" if _clothes_on else "Roupa: OFF"
	print("[PoseStage] roupa %s" % ("ON" if _clothes_on else "OFF"))
	_update_patch_lineart()


## Olhar para trás (N2): muda a visão na hora — clicar liga o close do
## rosto, clicar de novo volta à visão normal.
func _on_lookback_pressed() -> void:
	_lookback_on = not _lookback_on
	_lookback_button.text = "Olhar: ON" if _lookback_on else "Olhar: OFF"
	_update_n2_camera()
	print("[PoseStage] olhar para trás %s" % ("ON" if _lookback_on else "OFF"))


## Affordance: interruptor no canto (como o toggle do olho na V1) —
## liga/desliga a camada das bolinhas e da linha. Com a camada
## desligada as interações continuam existindo (agarre direto); só o
## indicador some. A seleção é preservada (semântica da V1).
func _on_affordance_pressed() -> void:
	if _affordances == null:
		return
	var show: bool = not _affordances.layer_visible()
	_affordances.set_layer_visible(show)
	_affordance_button.text = "Affordances: ON" if show else "Affordances: OFF"
	print("[PoseStage] affordances %s" % ("ON" if show else "OFF"))


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MENU_V2_SCENE)


func _fail(message: String) -> void:
	_status_label.text = message
	push_warning("[PoseStage] %s" % message)
	print("[PoseStage] FAILED: %s" % message)
