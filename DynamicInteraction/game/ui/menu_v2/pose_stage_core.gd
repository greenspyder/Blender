## pose_stage_core.gd — nucleo do palco de poses (Menu V2).
##
## Cadeia de heranca (NAO quebrar): pose_stage_core -> pose_stage_camera
## -> pose_stage (a cena instancia pose_stage.gd). Stubs vazios aqui
## (_seat_blow_hands, _seal_blow_mouth, _garganta_*, _vmean) sao
## sobrescritos em pose_stage.gd; apagar um stub quebra a chamada.
##
## Mapa rapido: constantes de mira/peca no topo; _setup carrega modelos;
## _apply_base_pose aplica pose autorada; corretivos de forma
## (_apply_*_fix); masculino e peca (_load_male/_load_penis); movimento
## e contato ficam em pose_stage.gd + contact_physics.gd.
## Guia completo pra IA: docs/phase-2-2/GUIA_IA_CODIGO.md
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
const CanalWallScript := preload("res://ui/menu_v2/canal_wall.gd")
const Controles02 := preload("res://ui/menu_v2/controles_02.gd")
const ErectionModel := preload("res://ui/menu_v2/erection_model.gd")
const ContactPhysics := preload("res://ui/menu_v2/contact_physics.gd") ## 0.0.5 fisica de contato do motor
const ExpressionMixerScript := preload("res://ui/menu_v2/hibana_expression_mixer.gd") ## mixer de expressao facelab r3 (Claude), arbitragem max com contato
const EyeLiveScript := preload("res://ui/menu_v2/eye_live.gd") ## porte r4: olhar/piscar (sinal; gaze sem consumidor, olho assado)
const MouthContactScript := preload("res://ui/menu_v2/mouth_contact.gd") ## porte r4: mandibula/lingua por contato (canal runtime)
const SalivaBridgeScript := preload("res://ui/menu_v2/saliva_bridge.gd") ## porte r4: ponte de saliva volume conservado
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
# 2026-12-23: a mistura era TODA a lateral residual (ponta posta no
# eixo misturado; lateral = profundidade x seno do angulo). Sondas
# grade 15 fases: ass 0,25->0,05 lateral media 21,4->4,6 mm (max
# 25,0->5,1), ride 0,20->0,10 (16,2/9,3 -> 8,6/7,0), cum
# 0,30->0,05 (11,5->1,8); amazon 0,10 ja era o otimo (0,05/0
# piores). Folha sem regressao de leitura nem ponte diagonal.
# residuais2026-12-23: ride 0,10->0 lateral media 22,8->14,8 mm
# (max 23,1->15,8), profundidade intacta, selo frontal central na
# folha, sem furo tras/perfil. Amazon variantes piores na media.
const AIM_AXIS_U_MIX := {"ride": 0.0, "amazon": 0.10, "ass": 0.05,
	"boner": 0.80, "cum": 0.05}
## Fracao da rotacao de alinhamento aplicada (1 = eixo da haste no eixo
## do canal). Menor so onde alinhar tudo quebra a leitura do par.
## Ride 0 (loop 124aeb98, sonda tri x tri 4 fases): girar a peca p/ o
## eixo do canal piorava o contato; sem rotacao + follow 0,35 os pares
## peca x parede caem 351 -> 66/fase e a lateral t25 13,6 -> 9,5 mm.
# 2026-12-23 clipping ride: com a casca subdividida (dce468d) a
# glande rosa furava o flanco direito no tras t=1,0 (3068 px na
# regiao); dono provado escondendo penis_001 (some), canal/sleeve/
# plane nao. Alinhar a haste ao eixo (ride 1,0) + dyn 0,35 + dobra
# inserida curvando p/ frente (BEND_U_MIX) + par 15 mm p/ frente
# (BODY_SEP) zera o furo na folha tras/perfil/frente. A lateral da
# ponta sobe (haste larga cobre a entrada; selo lido na folha).
# residuais2-2026-12-23: amazon rot 1,0->0,8 lateral media
# 10,8->10,4 max 16,4->14,4 (prof max 69,2->67,1), glande
# frontal mais centrada, tras/perfil sem furo na folha.
const AIM_ROT_FRAC := {"blow": 1.0, "blow_grossa": 1.0, "ride": 1.0, "amazon": 0.8,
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
	"ride": Vector3(0.0, 0.0, 0.015), "amazon": Vector3(-0.058, -0.045, -0.122), # 0.0.5dq ele menos fundido sem soltar apoio, peca na mira
	"boner": Vector3(-0.006, -0.015, -0.013),
	"ass": Vector3(-0.087, -0.015, 0.002),
	"cum": Vector3(-0.015, 0.005, 0.035),
	"titjob": Vector3(0.32, 0.0, 0.28), "blow": Vector3.ZERO, "blow_grossa": Vector3.ZERO,
}
## Fracao do afastamento que a PECA acompanha (Lucas 2026-12-16,
## ride/amazon): afastar par inteiro pagava em engajamento (amazon
## glande recuou ~41 mm, depth 49/lateral 18,5 mm medidos). O corpo
## dele afasta inteiro (clipping), a peca fica na mira do canal; a
## base descola da pelve dele pelo resto do vetor, atras dela.
## Meta body_sep_piece_frac sobrescreve, para medir variantes.
const BODY_SEP_PIECE_FRAC := {"amazon": 0.0, "ass": 0.0, "boner": 0.0, "cum": 0.0, "titjob": 0.0}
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
## Ride 0,35 medido no loop 124aeb98 (1,0 arrastava o par p/ fora do
## eixo: pares 334/fase com cupula nova; 0,35 -> 149, + rot 0 -> 66).
const PAIR_FOLLOW_GAIN := {"blow": 0.0, "blow_grossa": 0.0, "ride": 0.35, "amazon": 0.95,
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
# 2026-12-23: com follow/mira na mesma fonte do aim (pele do tubo),
# ride 0,7 derruba lateral media 21,1 -> 9,3 mm (max 25,1 -> 16,1);
# ass 0,35 equilibra max/media (0: 23,3/22,5; 0,7: 28,6/20,7).
# 2026-12-23: ride 0,70 girava a glande p/ tras no fundo do ciclo e
# furava o flanco (dyn 1,0 piorava o furo, dyn 0 melhorava); 0,35
# mantem parte do centramento sem varrer a glande pela casca.
const DYN_AIM_GAIN := {"blow": 0.0, "blow_grossa": 0.0, "ride": 0.35, "amazon": 0.0,
	"ass": 0.35, "boner": 0.0, "cum": 0.0}
## Dobra inserida vaginal: mistura do eixo-alvo da metade distal com
## o eixo do corpo dela (pelve->cintura). Sem entrada na tabela vale
## o deep_axis do osso (comportamento anterior). Ride 0,5: o canal
## curva p/ frente; mirar o eixo da pele (inclinado p/ tras no fundo
## do ciclo) punha a glande no flanco. 0,8+ vira disco rosa na
## frente (folha clipping-ride-2026-12-23). Meta bend_umix sobrescreve.
const BEND_U_MIX := {"ride": 0.5}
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
const GROSSA_CAMERA_EYE_LAND := Vector3(0.04, 1.01, -0.86) # loop10 fecha paisagem, perna cortada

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
## Overlay fantasma da peca no raio-X (Lucas 2026-12-22: "Nao
## vejo a peca la dentro" — o tubo desenhado por cima cobria a
## peca ocluida pela cabeca opaca). Copia da malha da peca com
## shader sem teste de profundidade, recortada no plano da boca:
## so a parte inserida pinta (teal), a de fora segue a peca
## original opaca — sem vazar sobre o corpo dele.
var _xray_ghosts: Array = []
var _xray_ghost_mats: Array = []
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
## Lucas 2026-12-27: blow_grossa comeca PARADA e FORA da boca p/
## ele testar a entrada. Hold inicial segura a glande 55 mm antes
## do plano labial; ligar "Animacao" solta o hold e a entrada
## rampa em ~0,9 s ate a profundidade do ciclo (medidas do ciclo
## intactas depois da rampa). Pausar no meio nao rearma o hold.
var _blow_entry_hold := false
var _blow_entry_ramp := 1.0
## Camada translucida de baba ao redor da peca apos a remocao
## (Lucas 2026-12-27): duplicata da malha real deformada, expandida
## pela normal no shader, so no trecho fora da boca. _saliva_wet e
## o estado molhado de contato (sobe na funda, le na retirada).
var _saliva_shells: Array = []
var _saliva_shell_mats: Array = []
var _saliva_wet := 0.0
var _saliva_was_deep := false
## Acumulo da camada (Lucas 2026-12-28): aparece aos poucos por
## penetracao (1a pouco visivel, cada outra mais) e some apos
## tempo fora da boca, bem mais lento que aparecer.
var _saliva_coat := 0.0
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
var _nadega_massa_meshes: Array = [] ## morph nadega_massa (fonte GLB)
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
## malha39: cabelo preto/neutro ja vem do GLB (bake malha34-37); a
## escala lilás antiga re-roxeava a faixa do cabelo de tras. Neutra.
const HAIR_ALBEDO_SCALE := Vector3(1.0, 1.0, 1.0)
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
const NIPPLE_ALBEDO_SCALE := Vector3(1.22, 0.58, 0.72) # 0.0.5cj areola/bico legiveis ref blow, forma H16 intacta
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
const MALE_SKIN_ALBEDO_SCALE := Vector3(0.31, 0.20, 0.155)
const MALE_SKIN_SHADOW_ALBEDO_SCALE := Vector3(0.34, 0.28, 0.24)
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
## Peca dentro da garganta invisivel na visao comum (Lucas
## 2026-12-26): materiais shader da peca (so blow) recortam no
## plano da boca (entry/axis do contato, _update_canal) — o que
## passou do plano esta dentro e nao pinta na comum (sem disco/
## flare/lasca fora da bochecha); no raio-X o cordao fantasma
## mostra a parte inserida curvando. Fora da boca a peca real
## segue opaca com o selo labial ao redor da secao. Fisica x
## pose: contato decide dentro/fora, nada congelado em forma,
## peca nao encolhe. PIECE_CLIP=0 volta ao material padrao;
## PIECE_CLIP_MM ajusta a margem do plano (mm, + = mais fundo).
var _piece_clip_mats: Array = []
var _canal_wall = null ## parede vaginal por contato (canal_wall.gd)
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
var _contact_phys = null ## 0.0.5: sistema fisico de contato (contact_physics.gd)
var _mouth_signed_dist_m := 1.0 ## 0.0.5fr sensor: + antes do plano da boca, - inserido
var _mouth_lateral_m := 0.0 ## 0.0.5fr desalinhamento da ponta vs eixo da boca
var _mouth_prev_dist_m := 1.0
var _mouth_closing_mps := 0.0 ## fechamento suavizado (positivo aproxima)
var _seal_gap_p10_mm := 999.0 ## vao medido; 999 = sem metrica valida
var _mouth_sensor: Dictionary = {} ## diagnostico do sensor (mm/ttc/prox)
var _mouth_shaft_r_m := 0.0 ## 0.0.5ie raio medido no plano labial (telemetria abertura x diametro)
var _phys_prev_depth := 0.0
var _phys_body_prev := Vector3.ZERO
var _phys_body_speed := 0.0
var _lip_ring: MeshInstance3D = null ## anel labial geometrico (loop 02799cd)
var _lip_pads: Array = [] ## 0.0.5: massas labiais superior/inferior por contato
var _oral_cavity: MeshInstance3D = null ## 0.0.5: interior escuro da boca aberta
var _tongue_tip: MeshInstance3D = null ## ponta da lingua geometrica sob a haste
var _lip_seal: MeshInstance3D = null ## selo labial radial de contato sobre a bochecha (2026-12-22)
var _lip_sleeve: MeshInstance3D = null ## manga de contato rim->rosto + fundo oral (2026-12-23, rota Lucas)
var _saliva: Array = [] ## fios/brilho de saliva (Lucas: lubrificacao visivel igual ref)
var _clavicle: Array = [] ## marca bochecha sugando (Lucas 2026-12-17) ## blush translucido nas bochechas (ref d9988248)
var _patch_lineart: Node3D = null ## lineart/entrada vagina+anus (Lucas 2026-12-17)
var _patch_slit: MeshInstance3D = null
var _patch_lips: Array = [] ## [no, x_base] labios externos/internos que abrem
var _patch_interior: MeshInstance3D = null
var _vag_sleeve: MeshInstance3D = null ## manga de contato entrada->haste + fundo (2026-12-23, igual boca)
var _front_outline: Dictionary = {} ## outline frontal boca/clavicula/peitos/maos (Lucas 2026-12-17)
var _opening_amt := 0.0
var _male_finger_base := {} ## rot base dos dedos dele (curl do palco)
var _male_phys_base := {} ## 0.0.5dr base absoluta tronco/perna dele p/ fisica sem acumular
var _brow_seg_base := {} ## base absoluta dos segmentos de sobrancelha (reacao sem acumular)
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
## Cedencia axial do par no limite anatomico: quando o vaivem dela
## levaria a glande alem da capacidade, peca+masculino recuam juntos
## so o excesso ao longo do eixo (contato limita; nao e retracao seca).
var _pair_axial_yield := Vector3.ZERO
var _piece_axis_base := Vector3.ZERO
var _dyn_rot := Basis.IDENTITY
var _aim_caxis_t0 := Vector3.ZERO
var _dyn_pivot := Vector3.ZERO
var _male_shift := Vector3.ZERO
var _gag_cooldown := 0.0
## Mixer de expressao (facelab r3): dirige o unico morph facial real
## (boca_abre) e emite sinais lid/smile/brow/blink/gaze ainda sem
## consumidor. Padrao neutra: na blow_grossa quem manda na boca e o
## contato (max em _update_lip_ring), expressao nunca abaixa a fisica.
var _expr = ExpressionMixerScript.new()
var _expr_sinais: Dictionary = {}
## Porte r4 (2026-12-22, sobre 89fee3f/rosto c1e160d intocado):
## runtime puro, nada de GLB/bake/silhueta. Olho: eye_live manda no
## piscar (parcial/assimetrico colapsado no morph unico
## palpebra_semicerrada via max dos lados) e no acompanhamento da
## palpebra ao olhar p/ baixo; gaze segue SINAL sem consumidor
## (olho assado, sem morph/osso de olhar -- declarado, nao fingido).
## Limite de olhar = 16 graus do mixer (dose do jogo, nao do sandbox).
var _eye_live = EyeLiveScript.new(20261222, {&"limit": Vector2(16.0, 16.0)})
var _eye_out: Dictionary = {}
## Consumidor do gaze (gaze-2026-12-22): o olho visivel e a
## superficie rosto.olho.claude.eye da head_002 (desenho por cor de
## vertice, unlit; a head_009 antiga fica atras -- sonda folha
## provou offset nela sem diff). O olhar desloca so os vertices
## escuros (iris/pupila) sobre o branco via shader, aproximando a
## rotacao do globo (deslocamento = sin(angulo) * raio ~12 mm,
## teto 1,1 mm: a abertura desenhada tem ~8 mm e dose maior esvaziava o olho longe no perfil (folha)). Branco/socket/cilios/
## palpebra nao mexem; semicerrado (morph) manda por cima. Forma
## do rosto intocada: so a iris desliza, como olho de verdade.
var _iris_mat: ShaderMaterial = null
var _iris_busca_feita := false
## Boca: mouth_contact com UM canal real do jogo, tongue_out (avanco
## da ponta runtime sob a haste). Nao ha morph de lingua nem caixas
## de dentes medidas na malha, entao o solver de sondas NAO liga
## (ctx vazio); liga a mola exata da mandibula (jaw, escalar --
## queixo nunca avanca), o teto da ponta por abertura e o sinal
## cheek_hollow (sem consumidor: bochecha_contato ja e dirigido por
## profundidade com dose maior; max seria papel). out_cap e dose da
## geometria runtime existente (avanco 12 mm ja julgado em folha),
## nao copia do sandbox: boca fechada segura a ponta, aberta libera
## ate 0,92 do avanco atual.
var _mouth_contact = MouthContactScript.new({
	&"channels": ["tongue_out"], &"out_channel": 0,
	&"out_cap": [[0.0, 0.0], [0.15, 0.10], [0.30, 0.45],
		[0.50, 0.80], [0.70, 0.92], [1.0, 0.92]]})
var _mouth_out: Dictionary = {}
var _mouth_init := false
## Saliva: ponte fisica labio->haste (substitui fio+gota por fase
## _saliva[1]/[2]); estado e malha ImmediateMesh em pose_stage.gd.
var _saliva_bridge = null
var _saliva_mesh_mi: MeshInstance3D = null
var _saliva_init := false
## Gota pendente (saliva-still 2026-12-22): forma no labio inferior
## alimentada pelo filme molhado, destaca quando o volume vence a
## retencao capilar, cai pela gravidade alongando (volume conservado
## no alongamento) e achata ao tocar o peito. Nada por fase autorada:
## formacao segue saliva fisica, destaque segue volume, queda segue g.
## Comeca com 30 mm3: a boca ja entra molhada na pose (declarado).
var _drop_vol := 30.0 ## mm3
var _drop_mode := 0 ## 0 formando, 1 caindo, 2 achatada no peito
var _drop_pos := Vector3.ZERO
var _drop_vel := 0.0 ## m/s, so gravidade
var _drop_fade := 0.0 ## s no modo achatada
var _face_dt := 1.0 / 60.0 ## dt do quadro p/ selo (sem dt na assinatura)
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
	_anim_button.text = "Animação: ON" if _motion_on else "Animação: OFF"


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
		if _blow_entry_ramp < 1.0:
			_blow_entry_ramp = clampf(_blow_entry_ramp + delta / 0.9, 0.0, 1.0)
	# Expressao base do quadro (neutra por padrao). Na blow o selo
	# reaplica com max(expressao, contato) em _update_lip_ring, entao
	# isto nunca abaixa a boca que a fisica de contato abriu; fora da
	# blow e o que faz fala/bocejo lerem no morph boca_abre.
	_face_dt = clampf(delta, 1.0 / 240.0, 1.0 / 20.0)
	_expr_sinais = _expr.step(delta)
	# Olho vivo (porte r4) depois do mixer: alvo = olhar do mixer;
	# na blow ela olha p/ baixo (peca), palpebra acompanha. O piscar
	# do eye_live substitui o piscar cru do mixer (intervalo natural,
	# parcial/asimetrico); semicerrado de repouso/contato nao e
	# apagado: arbitragem max no apply continua mandando.
	if _is_blow_pose():
		_eye_live.look(_expr.gaze_deg.x, -10.0)
	else:
		_eye_live.look(_expr.gaze_deg.x, _expr.gaze_deg.y)
	_eye_out = _eye_live.step(delta)
	_expr_sinais["blink"] = maxf(float(_eye_out.get("blink_l", 0.0)),
		float(_eye_out.get("blink_r", 0.0)))
	var lid_follow := maxf(0.0, -_eye_live.gaze.y) * 0.75 / 48.0
	_expr_sinais["lid_half"] = maxf(
		float(_expr_sinais.get("lid_half", 0.0)), lid_follow)
	_expr_sinais["gaze_yaw"] = _eye_live.gaze.x / 16.0
	_expr_sinais["gaze_pitch"] = _eye_live.gaze.y / 16.0
	_expr.apply(_expr_sinais)
	_apply_gaze_iris()
	# Drive todo frame (mesmo pausado, com o mesmo _time = congelado):
	# os controles 0.2 compoem SOBRE a pose do frame e precisam da
	# base fresca a cada frame, senao rolamento/giro acumulariam.
	_drive_motion()
	if _controles != null:
		_controles.update(delta)
		_apply_player_controls()
	_update_erection(delta)
	_update_canal(delta) ## fisica de contato anda dentro do canal/drive
	_apply_inserted_bend()
	_update_gag(delta)
	_update_camera()
	_update_status()


## Desloca a iris pelo gaze vivo (atraso/micro-sacada ja vem do
## eye_live). Sinal local conferido na folha: yaw+ (esquerda dela)
## move a iris p/ -x local, pitch+ (cima) p/ +y. cull_disabled e
## obrigatorio: o olho longe e geometria espelhada (winding
## invertido) e some com cull_back (folha gaze-2026-12-22).
func _apply_gaze_iris() -> void:
	if not _iris_busca_feita:
		_iris_busca_feita = true
		var head := find_child("head_002", true, false) as MeshInstance3D
		if head != null and head.mesh != null:
			for i in head.mesh.get_surface_count():
				var m := head.mesh.surface_get_material(i)
				if m != null and m.resource_name == "rosto.olho.claude.eye":
					var sh := Shader.new()
					# Olho desenhado por cor de vertice (unlit, igual
					# ao override de aparencia): so iris/pupila
					# (vertice escuro) deslizam; o branco fica.
					sh.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled;\nuniform vec2 gaze_off = vec2(0.0);\nvoid vertex() { float lum = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114)); float w = 1.0 - smoothstep(0.35, 0.60, lum); VERTEX.xy += gaze_off * w; VERTEX.z -= dot(gaze_off, gaze_off) / 0.024 * w; }\nvoid fragment() { ALBEDO = COLOR.rgb; }\n"
					_iris_mat = ShaderMaterial.new()
					_iris_mat.shader = sh
					head.set_surface_override_material(i, _iris_mat)
					break
	if _iris_mat == null:
		return
	var off := Vector2(-sin(deg_to_rad(_eye_live.gaze.x)),
		sin(deg_to_rad(_eye_live.gaze.y))) * 0.005
	off = off.limit_length(0.0011)
	_iris_mat.set_shader_parameter("gaze_off", off)


## Expressao facial (menu/fala/bocejo): preset do mixer sobre o
## morph real boca_abre. Na blow_grossa o contato continua mandando
## (max), expressao nunca reduz a abertura fisica.
func set_expression(nome: String, intensidade: float = 1.0) -> void:
	_expr.set_expression(nome, intensidade)


func expression_signals() -> Dictionary:
	return _expr_sinais


## Diagnostico do porte r4 p/ folha/sonda: estado olho/boca/saliva.
func face_live_state() -> Dictionary:
	var st := {
		"gaze_deg": _eye_live.gaze,
		"blink_l": float(_eye_out.get("blink_l", 0.0)),
		"blink_r": float(_eye_out.get("blink_r", 0.0)),
		"jaw_open": _mouth_contact.jaw_open,
		"tongue_out": float(_mouth_out.get("tongue_out", 0.0)),
		"cheek_hollow": float(_mouth_out.get("cheek_hollow", 0.0)),
	}
	if _saliva_bridge != null:
		st["saliva_mode"] = int(_saliva_bridge.modes[0])
		st["saliva_thinnest_mm"] = float(_saliva_bridge.thinnest[0])
		st["saliva_breaks"] = _saliva_bridge.breaks.size()
		st["saliva_total_mm3"] = _saliva_bridge.total()
	st["drop_vol_mm3"] = _drop_vol
	st["drop_mode"] = _drop_mode
	return st


func _setup(pose_id: String, script_path: String) -> void:
	_pose_id = pose_id
	if pose_id == "blow_grossa":
		_motion_on = false
		_blow_entry_hold = true
		_blow_entry_ramp = 0.0
		_time = 0.0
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
	_expr.bind(_model) ## cacheia boca_abre; fim da varredura find_children por quadro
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
	_disable_hair_shadow()
	# Redondeza das nádegas por pose (Corpo Redondo): morph analítico
	# da pele + roupas, com peso por pose (0 = sem efeito: ass/ride).
	# Aplica uma vez ao carregar; o skinning carrega o deslocamento.
	# LIMPA-OFF malha limpa v2 integrada (2026-12-15): ButtockRoundnessScript.apply_to_model(_model, _pose_id) # buttock_roundness.gd
	# Divisao das nadegas na flexao (frente C): campo simetrico de
	# repouso (sulco/paredes/coroas + oclusao + normais), peso continuo
	# pelo swing medio das coxas (smoothstep 35-85 graus vs pose base;
	# base = peso 0, sem reconstruir malha). Pele + roupa pelo mesmo
	# campo. Ver buttock_flexion.gd.
	ButtockFlexionScript.apply_to_model(_model, _skeleton, _pose_id) # 0.0.5az corretivo flexao sandbox: so z, X travado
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
	if _is_blow_pose() and _penis_skeleton != null and ErectionModel.POSE_PARAMS.has(_pose_id):
		_erection = ErectionModel.new()
		_erection.reset(_pose_id)
		_apply_erection_geometry()
		_penis_skeleton.force_update_all_bone_transforms()
		_piece_measure_axis()
	_solve_pair_aim()
	# Erecao: nasce no h0 da pose (blow murcho) e endurece no
	# atrito; titjob nao tem canal/aim, mas a dobra rigida de
	# referencia e capturada igual p/ interpolar com h.
	if _pose_id == "titjob":
		_straighten_piece()
	if _penis_skeleton != null and ErectionModel.POSE_PARAMS.has(_pose_id) and _erection == null:
		_erection = ErectionModel.new()
		_erection.reset(_pose_id)
		_apply_erection_geometry()
	if _is_blow_pose():
		_add_blow_bed()
	# Fluido renderizado (cum/blow): o visual do fluido desenhado (um
	# evento crescente) + gozar dentro (vaza/escorre por gravidade).
	# Só quando a pose declara o fluido (fluid_event) e há dados bakados.
	if _pose.has_method("fluid_event") and _pose_id != "blow_grossa":
		# loop8: blow_grossa e loop; deposito de fluido no peito
		# (marcas amarelas) so com ejaculacao por satisfacao (0.4).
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
	_contact_phys = ContactPhysics.new() ## 0.0.5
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
		# 0.0.5dr captura absoluta p/ apoio/jiggle dele compor sem acumular.
		for bn2 in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-thigh.L", "DEF-thigh.R", "DEF-shin.L", "DEF-shin.R"]:
			var bi2 := _male_skeleton.find_bone(bn2)
			if bi2 >= 0:
				_male_phys_base[bn2] = {"rot": _male_skeleton.get_bone_pose_rotation(bi2), "scale": _male_skeleton.get_bone_pose_scale(bi2)}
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
## Profundidade de um osso na hierarquia (0 = raiz). Helper unico dos
## tres esqueletos (dela/dele/peca); wrappers abaixo mantem os nomes
## historicos usados no resto do arquivo.
static func _bone_depth_of(skel: Skeleton3D, idx: int) -> int:
	var depth := 0
	var cur := skel.get_bone_parent(idx)
	while cur >= 0:
		depth += 1
		cur = skel.get_bone_parent(cur)
	return depth


func _bone_depth(idx: int) -> int:
	return _bone_depth_of(_skeleton, idx)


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
	if _pose_id == "titjob":
		# malha78/79/80/81: tronco dela inclina 0,19x3 p/ fora da massa dele (joelhos/
		# quadril parados, rosto/seios saem de tras do tronco dele);
		# gravado no _base_pose p/ o drive nao apagar. Peca mira nos
		# seios e acompanha; sem aperto inicial.
		for spine_bone in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003"]:
			var sbi: int = _bone_index.get(spine_bone, -1)
			if sbi < 0:
				continue
			var g: Transform3D = _skeleton.get_bone_global_pose(sbi)
			var world_axis := Vector3(-0.83, 0.0, 0.56).normalized()
			var local_axis: Vector3 = (g.basis.inverse() * (_skeleton.global_transform.basis.inverse() * world_axis)).normalized()
			var new_rot := _skeleton.get_bone_pose_rotation(sbi) * Quaternion(local_axis, 0.19)
			_skeleton.set_bone_pose_rotation(sbi, new_rot)
			if _base_pose.has(spine_bone):
				_base_pose[spine_bone]["rot"] = new_rot
			_skeleton.force_update_all_bone_transforms()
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
	fixed.blend_shape_mode = src.blend_shape_mode # fonte-morph2026-12-23 RELATIVE do glTF: sem copiar, delta vira posicao absoluta e colapsa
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
		fixed.blend_shape_mode = src.blend_shape_mode # fonte-morph2026-12-23 RELATIVE do glTF: sem copiar, delta vira posicao absoluta e colapsa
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
			if nm.contains("hair_front_005"):
				(node as MeshInstance3D).visible = false
			elif nm.contains("hair_front_004"):
				# malha34: franja/mechas sao geometria do GLB (bake),
				# visiveis em todas as poses; sem molde runtime.
				(node as MeshInstance3D).visible = true
				if _pose_id == "blow_grossa":
					_shape_blow_hair_front_low(node as MeshInstance3D)
			elif _pose_id == "blow_grossa" and (nm.contains("hair_back") or nm.contains("head_003")):
				(node as MeshInstance3D).visible = true
				_shape_blow_hair_back(node as MeshInstance3D)


## noite3: mecha baixa da hair_front_004 desce fina e separada ate
## o peito (espeto preto na folha funda/retirada). Comprime so o
## comprimento abaixo do queixo (y<1,60 no repouso, x0,4) p/ cima, sem
## tocar franja/mecha lateral alta nem a forma do rosto/GLB.
func _shape_blow_hair_front_low(mi: MeshInstance3D) -> void:
	var low_env := OS.get_environment("HAIR_LOW")
	var low_f := float(low_env) if low_env != "" else 0.4 # folha hairD
	var y_env := OS.get_environment("HAIR_Y")
	var y_cut := float(y_env) if y_env != "" else 1.60
	if low_f >= 0.999:
		return
	var src := mi.mesh as ArrayMesh
	if src == null:
		return
	var fixed := ArrayMesh.new()
	fixed.blend_shape_mode = src.blend_shape_mode # fonte-morph2026-12-23 RELATIVE do glTF: sem copiar, delta vira posicao absoluta e colapsa
	for b in src.get_blend_shape_count():
		fixed.add_blend_shape(src.get_blend_shape_name(b))
	for s in src.get_surface_count():
		var arrays: Array = src.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var tuck_env := OS.get_environment("HAIR_LOW_TUCK")
		var tuck := float(tuck_env) if tuck_env != "" else 1.0 # migra-v35 julgada; HAIR_LOW_TUCK=0 volta
		for i in verts.size():
			var v := verts[i]
			if v.y < y_cut:
				var below := y_cut - v.y
				v.y = y_cut - below * low_f
				if tuck > 0.0:
					# migra-v35: comprimir so Y deitava a mecha baixa
					# em fita preta horizontal no perfil; recolhe
					# tambem x/z p/ tras do pescoco conforme desce.
					var w := clampf(below / 0.220, 0.0, 1.0) * clampf(tuck, 0.0, 1.4)
					v.x *= 1.0 - 0.45 * clampf(w, 0.0, 1.0)
					v.z -= 0.085 * clampf(w, 0.0, 1.0)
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
	fixed.blend_shape_mode = src.blend_shape_mode # fonte-morph2026-12-23 RELATIVE do glTF: sem copiar, delta vira posicao absoluta e colapsa
	for b in src.get_blend_shape_count():
		fixed.add_blend_shape(src.get_blend_shape_name(b))
	for s in src.get_surface_count():
		var arrays: Array = src.surface_get_arrays(s)
		if arrays.is_empty():
			continue
		var smat := src.surface_get_material(s)
		var is_hair := smat != null and String(smat.resource_name).contains("hair") # olhos24: material do back nao comecava com hair.
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for i in verts.size():
			var v := verts[i]
			if is_hair and (v.y < 1.760 or (absf(v.x) > 0.085 and v.y < 1.840) or v.z < -0.020): # olhos24: lateral do back era o espinho
				# olhos18: recolhe acima do espinho atras da orelha
				v = Vector3(signf(v.x) * 0.02, 1.765, -0.22) # olhos24: colapso dentro da cabeca, sem espinho atras da orelha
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
		fixed.blend_shape_mode = src.blend_shape_mode # fonte-morph2026-12-23 RELATIVE do glTF: sem copiar, delta vira posicao absoluta e colapsa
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
	for arm_bone in ["DEF-upper_arm.L", "DEF-upper_arm.R", "DEF-forearm.L", "DEF-forearm.R", "DEF-hand.L", "DEF-hand.R"]:
		# 0.0.5ci ride: braco dele nao vira massa
		# 0.0.5cw ele menos emaciado: antebraco entra na escala (era palito)
		var thick := (1.12 if _pose_id == "titjob" else (1.08 if _pose_id == "ride" else (1.08 if arm_bone.contains("forearm") else 1.16))) if arm_bone.contains("upper_arm") or arm_bone.contains("forearm") else (0.92 if _pose_id == "ride" else (0.85 if _pose_id == "titjob" else 0.88)) # 0.0.5dl ride braco/mao dele menos palito sem virar massa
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
				_spin_bone(sbi, Vector3.RIGHT, 1.50) # 0.0.5ee tronco dele recua mais da janela titjob
				# malha77: reclina 0,96x3 + lean -0,64x3 + yaw -0,19x3 (malha76: 0,88/-0,58)
				# abre a janela central (olho/choker/seio dela aparecem);
				# yaw +0,16 fechava e -0,22 apontava o ombro — rejeitados.
				_spin_bone(sbi, Vector3.BACK, -1.20) # 0.0.5ee lean titjob sai do centro direito
				_spin_bone(sbi, Vector3.UP, -0.19)
		# malha77/82/83/84/85: tronco/ombro dele 0,78 (87: pernas assimetricas compensam a janela), coxa 0,68, braco 0,86/0,58 so na titjob (0,40 lia
		# emaciado; reclina/lean compensam a janela) (escala
		# perpendicular, comprimento/pelve/peca intactos) — a massa
		# diagonal dele fechava o centro (peca/rosto dela).
		for thin_bone in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003",
				"DEF-spine.004", "DEF-spine.005", "DEF-shoulder.L", "DEF-shoulder.R",
				"DEF-thigh.L", "DEF-thigh.R", "DEF-shin.L", "DEF-shin.R"]:
			var tbi := _male_skeleton.find_bone(thin_bone)
			if tbi >= 0:
				var ts := _male_skeleton.get_bone_pose_scale(tbi)
				# 0.0.5cw tronco/perna dele mais cheios sem dominar a janela
				var thin := 1.00 if thin_bone.contains("spine") or thin_bone.contains("shoulder") else 1.18 # 0.0.5da perna dele menos palito titjob
				_male_skeleton.set_bone_pose_scale(tbi, Vector3(ts.x * thin, ts.y, ts.z * thin))
	if _pose_id in ["ride", "amazon"]:
		for leg_bone in ["DEF-thigh.L", "DEF-thigh.R", "DEF-shin.L", "DEF-shin.R"]:
			var lbi := _male_skeleton.find_bone(leg_bone)
			if lbi >= 0:
				var ls := _male_skeleton.get_bone_pose_scale(lbi)
				_male_skeleton.set_bone_pose_scale(lbi, Vector3(ls.x * 1.15, ls.y, ls.z * 1.15)) # 0.0.5da perna dele menos palito ride/amazon
	if _pose_id in ["ride", "amazon"]:
		# 0.0.5ds tronco/ombro dele menos massa fundida (amazon cabeca
		# escondida POV: o blob e tronco/ombro); pelve/peca intactas.
		var torso_thin := 0.21 if _pose_id == "amazon" else 0.25 # 0.0.5eg blob tronco dele menor ride/amazon
		for torso_bone in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-spine.004", "DEF-spine.005", "DEF-shoulder.L", "DEF-shoulder.R"]:
			var tbi2 := _male_skeleton.find_bone(torso_bone)
			if tbi2 >= 0:
				var ts2 := _male_skeleton.get_bone_pose_scale(tbi2)
				_male_skeleton.set_bone_pose_scale(tbi2, Vector3(ts2.x * torso_thin, ts2.y, ts2.z * torso_thin))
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



## Declaracoes para o parser. O corpo real esta no filho pose_stage.gd.
func _seat_blow_hands() -> void:
	pass


func _seal_blow_mouth() -> void:
	pass


## O drive grava o morph antes deste passo. O still (um drive + um
## canal) lia boca_abre 0 com mouth_open 1. A folha reaplica aqui,
## depois da fisica, e mostra o mesmo peso do jogo.
func _refresh_blow_mouth() -> void:
	pass


func _blow_lips_snapshot() -> PackedVector3Array:
	return PackedVector3Array()


func _garganta_curve(s_m: float, _depth_m: float) -> Array:
	return [s_m, 0.0, 0.0]


func _garganta_drop(s_m: float) -> float:
	return 0.0


func _garganta_bend_deg(depth_m: float) -> float:
	return 0.0


func _blow_mouth_entry(_caxis: Vector3) -> Vector3:
	return Vector3.ZERO


func _vmean(pts: PackedVector3Array) -> Vector3:
	return Vector3.ZERO



func _seat_male_limbs() -> void:
	if _male_skeleton == null:
		return
	var pel_i := _male_skeleton.find_bone("DEF-spine")
	if pel_i < 0:
		return
	var pel: Vector3 = _male_skeleton.to_global(_male_skeleton.get_bone_global_pose(pel_i).origin)
	if _pose_id == "ride":
		_seat_ride_male(pel)
	elif _pose_id == "titjob":
		# Maos dele nas laterais, na altura dos seios dela e fora do
		# centro (2026-12-16): nos joelhos o braco cruzava a barriga
		# dela e tampava a peca vertical; e o aperto nunca alcancava o
		# seio (punho 194 mm abaixo do osso). Alvo no espaco do load
		# (o aim translada ele -41/-83 mm depois): punho final em
		# (+-0,27, 1,22, 0,22) malha63/71: maos baixas/largas/recuadas (+-0,43/0,90/0,44) sem
		# aperto (largas na altura do seio cruzavam o braco sobre
		# ela); offset do controle sobe ao contato no aperto cheio.
		_ik_hand("L", Vector3(-0.52, 0.82, 0.52)) # 0.0.5dv maos dele largas/baixas fora da janela
		_ik_hand("R", Vector3(0.52, 0.82, 0.52))
		# malha64: joelho dobrado (canela -0,35) — perna reta longa
		# cruzava ela; pe no apoio, pelve/peca intactos.
		for side in ["L", "R"]:
			# malha66/79/80/81/82/83: joelhos dele abertos (yaw +-0,52, canela -0,38 malha83) — coxa nao
			# fecha o centro; pelve/peca intactos, pe segue no apoio.
			var thigh_i := _male_skeleton.find_bone("DEF-thigh." + side)
			if thigh_i >= 0:
				_spin_bone(thigh_i, Vector3.UP, 0.98 if side == "L" else -0.98) # 0.0.5k perna dele sai mais do centro direito, pe no banco
				_spin_bone(thigh_i, Vector3.RIGHT, -0.10 if side == "L" else 0.52) # 0.0.5g perna dele sai do centro (yaw abre, coxa desce), pe no banco; malha87 assimetria mantida
			var shin_i := _male_skeleton.find_bone("DEF-shin." + side)
			if shin_i >= 0:
				_spin_bone(shin_i, Vector3.RIGHT, -0.18 if side == "L" else -0.62)
			_level_toe(side)
	elif _pose_id in ["amazon", "ass"]:
		_plant_foot_limited("L", _foot_bone_target_y())
		_plant_foot_limited("R", _foot_bone_target_y())


## Staging ride (loop 823842a8): sem cadeira ele flutuava sob a mesa
## e a sola media 7 mm abaixo do piso. Variantes medidas: tronco
## ereto/encosto alto e giro lateral cobriam mais as nadegas dela;
## pernas recolhidas punham o pe a -190 mm. Escolhida a reclinada
## sob ela, com encosto baixo: pelve/peca nao se movem, ombros
## descem/recuam, maos ao lado das coxas e sola volta ao piso.
## Meta ride_stage_variant=0 reproduz a base p/ comparacao.
func _seat_ride_male(pel: Vector3) -> void:
	var variant := 1
	if has_meta("ride_stage_variant"):
		variant = int(get_meta("ride_stage_variant"))
	if variant != 0:
		var recline := 1.7 if variant == 2 else 1.38 # 0.0.5dv tronco ride recua, menos massa reclinada
		for item in [["DEF-spine.001", -0.121 * recline],
				["DEF-spine.002", -0.109 * recline],
				["DEF-spine.003", -0.081 * recline]]:
			var bi := _male_skeleton.find_bone(String(item[0]))
			if bi >= 0:
				_spin_bone(bi, Vector3.RIGHT, float(item[1]))
	_ik_hand("L", pel + Vector3(0.30, -0.03, 0.04)) # 0.0.5dv apoio ride lateral/baixo, fora da banda
	_ik_hand("R", pel + Vector3(-0.30, -0.03, 0.04))
	if variant != 0:
		# Giro pequeno da canela levanta a sola sem mover pelve/joelho.
		for side in ["L", "R"]:
			var shin := _male_skeleton.find_bone("DEF-shin." + side)
			if shin >= 0:
				_spin_bone(shin, Vector3.RIGHT, -0.035)
			_level_toe(side)
	_male_skeleton.force_update_all_bone_transforms()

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


## Aim analitico de um passo (opening seat, 2026-12-28): o iterativo
## 4/4/3 chamava force_update_all_bone_transforms (927 ossos) 22x por
## quadro. Um passo com o ganho total equivalente (1-(1-g)^n, teto
## n*0,35 rad) e force so entre estagios da cadeia: mesma leitura na
## folha, seat/drive bem mais baratos (proxy local). Quem chama decide
## o force entre ossos dependentes.
func _aim_bone_once(skel: Skeleton3D, bone_name: String, child_name: String, target: Vector3, frac: float, max_ang: float) -> void:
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
	var ang := clampf(cur.angle_to(want) * frac, -max_ang, max_ang)
	var g: Transform3D = skel.get_bone_global_pose(bi)
	var local_axis: Vector3 = (g.basis.inverse() * (skel.global_transform.basis.inverse() * axis.normalized())).normalized()
	skel.set_bone_pose_rotation(bi, skel.get_bone_pose_rotation(bi) * Quaternion(local_axis, ang))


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
	mat.albedo_color = Color(0.085, 0.08, 0.075) # 0.0.5ek cadeira titjob recua, par manda
	mat.roughness = 0.85
	# Frente 7: SEM bracos da cadeira — as maos dele nao repousam
	# neles (nascem a +-233 mm, y 1,35, z 0,08; braco a x +-0,31,
	# y 1,31) e a barra cruzava as maos dela/a peca na vista lateral
	# e o tronco dele na frontal. Encosto mais baixo/estreito (topo
	# 1,76 -> 1,63) p/ nao virar parede atras dele; apoio de pes
	# largo o bastante p/ os pes dele (x +-0,33, y 0,52, z 0,18).
	var parts := [
		# malha78/79/80/81: cadeira dele acompanha o afastamento do corpo dele
		# (+0,14/+0,11, peca fixa na mira) e encosto mais baixo
		# (topo 1,59->1,47) — assento segue sob a pelve, mesa sai
		# do primeiro plano e encosto nao vira parede atras dele.
		[Vector3(0.16, 0.98, 0.57), Vector3(0.34, 0.05, 0.34)], # assento 0.0.5dz mais estreito/recuado
		[Vector3(0.14, 1.22, 0.77), Vector3(0.40, 0.50, 0.05)], # encosto 0.0.5dq menos parede
		[Vector3(-0.07, 0.50, 0.41), Vector3(0.020, 1.0, 0.020)], # perna frente L
		[Vector3(0.35, 0.50, 0.41), Vector3(0.020, 1.0, 0.020)], # perna frente R
		[Vector3(-0.07, 0.50, 0.77), Vector3(0.020, 1.0, 0.020)], # perna tras L
		[Vector3(0.35, 0.50, 0.77), Vector3(0.020, 1.0, 0.020)], # perna tras R
		[Vector3(0.14, 0.43, 0.36), Vector3(0.40, 0.04, 0.12)], # apoio de pes 0.0.5ec menos placa
		# Plataforma dos joelhos dela: canelas/pes a 0,55-0,61 m no
		# vazio (medido no palco) — tampo a 0,50 sob joelhos/canelas,
		# atras do apoio de pes dele, sem tocar nos corpos.
		[Vector3(0.0, 0.47, -0.20), Vector3(0.42, 0.05, 0.46)], # tampo joelhos 0.0.5ec menos plataforma
		[Vector3(-0.28, 0.22, -0.45), Vector3(0.035, 0.44, 0.035)], # pe plataforma L
		[Vector3(0.28, 0.22, -0.45), Vector3(0.035, 0.44, 0.035)], # pe plataforma R
		[Vector3(-0.28, 0.22, 0.09), Vector3(0.035, 0.44, 0.035)], # pe plataforma L frente
		[Vector3(0.28, 0.22, 0.09), Vector3(0.035, 0.44, 0.035)], # pe plataforma R frente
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
	wood.albedo_color = Color(0.09, 0.10, 0.14) # 0.0.5en mesa ride escura, par manda
	wood.roughness = 0.85
	var top_mat := StandardMaterial3D.new()
	top_mat.albedo_color = Color(0.16, 0.13, 0.10) # 0.0.5en tampo ride recua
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
		[Vector3(0.18, 0.78, 0.62), Vector3(1.16, 0.05, 0.40), top_mat], # tampo 0.0.5ec mais estreito/recuado
		[Vector3(0.82, 0.39, 0.52), Vector3(0.06, 0.78, 0.50), wood], # lateral L
		[Vector3(-0.62, 0.39, 0.52), Vector3(0.06, 0.78, 0.50), wood], # lateral R
		[Vector3(0.10, 0.60, 0.76), Vector3(1.44, 0.32, 0.04), wood], # fundo
		[Vector3(0.52, 1.02, 0.74), Vector3(0.48, 0.30, 0.04), dark], # monitor 0.0.5dz menor/recuado
		[Vector3(0.52, 1.02, 0.715), Vector3(0.42, 0.25, 0.01), screen], # tela 0.0.5dz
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
	# Cadeira dele (loop 823842a8): assento sob a pelve final
	# (y 0,29; topo do assento 0,24), encosto atras do tronco sentado
	# e pes no chao. Sem ela o par flutuava sobre o piso do palco.
	var stage_variant := 1
	if has_meta("ride_stage_variant"):
		stage_variant = int(get_meta("ride_stage_variant"))
	if stage_variant != 0:
		var chair_mat := StandardMaterial3D.new()
		chair_mat.albedo_color = Color(0.13, 0.16, 0.24)
		chair_mat.roughness = 0.9
		var chair_parts := [
			[Vector3(0.0, 0.215, 0.02), Vector3(0.54, 0.05, 0.50)],
			[Vector3(0.0, 0.40, -0.25), Vector3(0.50, 0.30, 0.05)],
			[Vector3(-0.23, 0.10, -0.19), Vector3(0.05, 0.20, 0.05)],
			[Vector3(0.23, 0.10, -0.19), Vector3(0.05, 0.20, 0.05)],
			[Vector3(-0.23, 0.10, 0.21), Vector3(0.05, 0.20, 0.05)],
			[Vector3(0.23, 0.10, 0.21), Vector3(0.05, 0.20, 0.05)],
		]
		for part in chair_parts:
			var mi := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = part[1]
			box.material = chair_mat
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
			if nm.begins_with("rosto."):
				# malha34: geometria do rosto no GLB; material desenhado
				# (unlit + cor por vertice da franja/mecha/blush).
				var dup_rosto := mat.duplicate() as StandardMaterial3D
				dup_rosto.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				dup_rosto.vertex_color_use_as_albedo = true
				dup_rosto.cull_mode = BaseMaterial3D.CULL_DISABLED
				mi.set_surface_override_material(s, dup_rosto)
				continue
			var scale := Vector3.ZERO
			if nm == "skin.face.sam" or nm == "skin.002.sam" or nm == "skin.sam.001":
				# loop-ebfc: ele escuro como na ref d9988248 (cortado a
				# esquerda, nao massa clara dominando a paisagem).
				scale = MALE_SKIN_ALBEDO_SCALE * (0.45 if _pose_id == "blow_grossa" else 1.0)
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
	return _bone_depth_of(_male_skeleton, idx)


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
			# Lavanda do sulco cum (2026-12-23): dono provado
			# escondendo penis_001 (some; pintando todas as
			# prims do body.011 nao pinta) -- e a glande
			# inserida vista pelo vao alto do sulco, nao tinta
			# da pele surf0. Escala antiga (0,88/0,80/0,76)
			# deixava a glande palida lavanda sob o ambiente;
			# aquecer/escurecer p/ rosa quente legivel sem
			# fechar o sulco (opening intacto).
			var pscale := (Vector3(0.24, 0.145, 0.11) if _is_blow_pose() else Vector3(0.46, 0.30, 0.24) * (float(get_meta("glans_scale")) if has_meta("glans_scale") else 1.0)) if is_tip else (Vector3(0.20, 0.115, 0.085) if _is_blow_pose() else PIECE_ALBEDO_SCALE)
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
			if _is_blow_pose() and OS.get_environment("PIECE_CLIP") != "0":
				mi.set_surface_override_material(s,
					_piece_clip_material(dup))
			else:
				mi.set_surface_override_material(s, dup)
			n_shaft += 1
	print("[PoseStage] aparência peça: %d superfície(s) de haste com albedo corrigido" % n_shaft)


## Material da peca na blow com recorte no plano da boca
## (Lucas 2026-12-26): mesmo PBR do override (albedo/veia/
## normal/roughness/specular), mais discard alem do plano
## entry+axis do contato — dentro da garganta nao pinta na
## visao comum, so o cordao do raio-X mostra. Uniforms
## atualizados em _update_canal; clip_enabled 0 = peca inteira.
func _piece_clip_material(dup: StandardMaterial3D) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_back;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_texture : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float normal_scale = 1.0;
uniform sampler2D roughness_texture : filter_linear_mipmap, repeat_enable;
uniform float roughness = 0.9;
uniform float specular = 0.5;
uniform vec3 clip_entry = vec3(0.0);
uniform vec3 clip_axis = vec3(0.0, 0.0, 1.0);
uniform float clip_margin = 0.0;
uniform float clip_enabled = 0.0;
varying vec3 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	if (clip_enabled > 0.5
			&& dot(world_pos - clip_entry, clip_axis) > clip_margin) {
		discard;
	}
	ALBEDO = albedo_color.rgb * texture(albedo_texture, UV).rgb;
	NORMAL_MAP = texture(normal_texture, UV).rgb;
	NORMAL_MAP_DEPTH = normal_scale;
	ROUGHNESS = roughness * texture(roughness_texture, UV).r;
	SPECULAR = specular;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("albedo_color", dup.albedo_color)
	mat.set_shader_parameter("albedo_texture", dup.albedo_texture)
	mat.set_shader_parameter("normal_texture", dup.normal_texture)
	mat.set_shader_parameter("normal_scale", dup.normal_scale)
	mat.set_shader_parameter("roughness_texture", dup.roughness_texture)
	mat.set_shader_parameter("roughness", dup.roughness)
	mat.set_shader_parameter("specular", dup.metallic_specular)
	_piece_clip_mats.append(mat)
	return mat


func _bone_depth_penis(idx: int) -> int:
	return _bone_depth_of(_penis_skeleton, idx)


## Posição no mundo de um osso da peça (esqueleto posado).
func _piece_bone_world(bone_name: String) -> Vector3:
	if _penis_skeleton == null:
		return Vector3.ZERO
	return _bone_world(_penis_skeleton, bone_name)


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


## Overrides de sonda/teste p/ variantes medidas sem editar constante
## entre renders (mesmo padrao de body_sep). Sem meta, vale a tabela.
func _pair_follow_gain() -> float:
	if has_meta("pair_follow_gain"):
		return float(get_meta("pair_follow_gain"))
	return float(PAIR_FOLLOW_GAIN.get(_pose_id, 0.0))


func _aim_rot_frac() -> float:
	if has_meta("aim_rot_frac"):
		return float(get_meta("aim_rot_frac"))
	return float(AIM_ROT_FRAC.get(_pose_id, 1.0))


func _aim_u_mix() -> float:
	if has_meta("aim_u_mix"):
		return float(get_meta("aim_u_mix"))
	return float(AIM_AXIS_U_MIX.get(_pose_id, 0.0))


func _dyn_aim_gain() -> float:
	if has_meta("dyn_aim_gain"):
		return float(get_meta("dyn_aim_gain"))
	return float(DYN_AIM_GAIN.get(_pose_id, 0.0))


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
			* Transform3D(Basis.IDENTITY, _pair_follow + _pair_axial_yield + sep) \
			* _aim_corr * Transform3D(Basis.IDENTITY,
			_piece_node_base + _piece_track_offset
			+ _piece_axis_mount * _piece_depth)
	if _male_model != null:
		# Mesmo deslocamento MUNDO da base da peca (track e profundidade
		# ja girados pelo aim): senao a base desconecta da pelve dele
		# nos extremos (medido 97-190 mm osso-osso antes, frente 4).
		var base_pt := _piece_root_w + _pair_follow + _pair_axial_yield \
			+ _aim_corr.basis * _piece_track_offset \
			+ _piece_axis_base * _piece_depth
		var pivot_m := _dyn_pivot if _dyn_pivot != Vector3.ZERO \
			else _piece_root_w
		var dyn_male_off: Vector3 = _dyn_rot * (base_pt - pivot_m) \
			- (base_pt - pivot_m)
		var sep_m := _body_sep()
		var male_t: Vector3 = _male_shift + _aim_male_delta + _pair_follow + _pair_axial_yield \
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
		if mi.mesh == null or mi.skin == null or String(mi.name) in ["XrayPieceGhost", "SalivaShell"]:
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
			# Perf flush in-place: surface_get_arrays devolve o rest,
			# mas a coleta historica lia a malha deformada reconstruida
			# pela curva. A peca nao vive em _blow_over (modelo dela):
			# o deformado vigente e _piece_snap[id][surf]["cur"].
			# Sem isso a mira lia o repouso e o eixo mudava na folha.
			var _psnap: Dictionary = _piece_snap.get(mi.get_instance_id(), {})
			if _psnap.has(surf) and (_psnap[surf] as Dictionary).has("cur"):
				verts = _psnap[surf]["cur"]
				bones = _psnap[surf]["b"]
				weights = _psnap[surf]["w"]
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
					_aim_u_mix()).normalized()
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
	var frac := _aim_rot_frac()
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
	if _is_blow_pose():
		# Contato manda, nao a garganta inclinada: o eixo da pele
		# descia 28-47 graus e punha a haste no nariz/olho, com a
		# boca/anel/lingua soltos embaixo. Eixo de contato quase
		# horizontal (ref d9988248), entrada no centro dos labios,
		# profundidade pelo engajamento e teto anatomico. O rosto
		# nao e deformado p/ perseguir a peca; quem cede e ela.
		caxis.y = 0.02 # 0.0.5bz eixo contato alto: massa marrom sob mandibula menor
		caxis = caxis.normalized()
		# Entrada no centro da abertura (loop interno da boca.fonte),
		# nao 10 mm abaixo da media dos labios: essa queda punha a
		# haste no queixo, 15 mm fora da boca (folha eixo 2026-12-23).
		var mouth_entry := _blow_mouth_entry(caxis)
		if mouth_entry != Vector3.ZERO:
			entry = mouth_entry
		var eng := 0.5
		if _pose != null and _pose.has_method("engagement_fraction") and _pose.has_method("frame_for_time"):
			eng = clampf(float(_pose.engagement_fraction(_pose.frame_for_time(_time))), 0.0, 1.0)
		# Lucas 2026-12-16: 54 mm lia pouco ("nem entrou"); ciclo
		# aprofunda ate perto do teto anatomico de 60 mm, sem passar
		# (alem dele engasgo+retracao, rosto intacto).
		var depth_raw := lerpf(0.045, 0.153, pow(eng, 1.22))
		# Lucas 2026-12-27: funda 151 mm lia ate as bolas no S25;
		# teto 135 (funda 134,0) ainda lia "ainda ta entrando as
		# bolas"; teto 112 (funda 111,8) deixou haste visivel; as
		# 12:41 ele pediu "Pode ser uns 100 mm a funda". Teto 100
		# com media/retirada redefinidas proporcionalmente abaixo
		# da funda (media 104,7 -> ~93,6; retirada 45,9 -> ~41,0).
		# As 12:55: "o penis pode entrar no maximo 90mm" -- teto
		# 90, media/retirada proporcionais abaixo. Peca nao
		# encolhe, par inteiro recua pela mira. BLOW_DEEP_MM=100
		# volta ao teto anterior, =153 ao endpoint antigo.
		var _deep_env := OS.get_environment("BLOW_DEEP_MM")
		var deep_cap := (float(_deep_env) if _deep_env != "" else 110.0) / 1000.0 # Lucas 2026-12-27 15:17: 90 era limite de entrada, nao encolher dentro; entrada maxima 110, peca tamanho original
		if deep_cap < 0.153:
			var _dscale := minf(deep_cap / 0.121, 1.0) # teto 110: media ~95, retirada ~42 proporcionais
			var _anchor := 0.104706 * _dscale
			if depth_raw > 0.104706:
				var _du := clampf((depth_raw - 0.104706) / (0.153 - 0.104706), 0.0, 1.0)
				depth = _anchor + (deep_cap - _anchor) * pow(_du, 0.8)
			else:
				depth = depth_raw * _dscale
		else:
			depth = depth_raw
	if _is_blow_pose() and _blow_entry_hold:
		depth = -0.055
	elif _is_blow_pose() and _blow_entry_ramp < 1.0:
		var _er := _blow_entry_ramp
		_er = _er * _er * (3.0 - 2.0 * _er)
		depth = lerpf(-0.055, depth, _er)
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
	var base_w := _piece_root_w + _pair_follow + _pair_axial_yield + _aim_corr.basis * _piece_track_offset + _piece_axis * _piece_depth
	var tip_w := _dyn_pivot + _dyn_rot * (_piece_tip_w + _pair_follow + _pair_axial_yield + _aim_corr.basis * _piece_track_offset + _piece_axis_base * _piece_depth - _dyn_pivot) if _dyn_pivot != Vector3.ZERO else _piece_tip_w + _pair_follow + _pair_axial_yield + _aim_corr.basis * _piece_track_offset + _piece_axis * _piece_depth
	if _camera.is_position_behind(base_w) or _camera.is_position_behind(tip_w):
		return Vector2.ZERO
	var shaft := _camera.unproject_position(tip_w) - _camera.unproject_position(base_w)
	if shaft.length_squared() < 16.0:
		return Vector2.ZERO
	return shaft.normalized()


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
		var target := Vector3(sx * (0.158 + 0.012 * amt), 1.122 + 0.006 * amt, -0.132 - 0.010 * amt) # opening-bunda-maos2026-12-26 punho segue a banda (morph move a superficie +2-3mm lateral; +50/+28mm descolava a mao em garra flutuante no pico) # assento-t20-2026-12-23 alvo sobe+parte com amt (y+36/x+10/z-13mm no pico vs 6317e53): maos acompanham a banda na coroa, dedos inteiros agrupados; curl forte virou garra, revertido # maos2026-12-23 assento na coroa (y1,122/z-0,145, wrap desce 60mm): palma+d dedos agrupados na massa, sem garra no vazio; baixo demais lia punho na coxa # fonte-morph2026-12-23 pico: palma banda lateral baixa sem cotovelo/garra (lateral demais virava garra t2) # assimetrica2026-12-23 palma na banda lateral baixa (alto=punho/medial=aranha provados; moderado) # 0.0.5en palma mais lateral/baixa na banda (massa2026-12-23 medial virou aranha, revertido; posespace alto virou punho flutuante, revertido)
		# migra-v13: roll do punho jogava a mao lateral; assento
		# medial/alto compensa. OPEN_HAND_V13=0 reproduz 8e440e3.
		var v13 := OS.get_environment("OPEN_HAND_V13") != "0"
		# migra-v33: maos pendiam ao lado das coxas no pico (amt 1,0),
		# sem agarrar as bandas. Assento medial/alto + wrap medial/alto
		# poe palma/dedos sobre a banda; dose 1,4 cruza no centro e
		# 0,6 ainda pendura. OPEN_SEAT_V33=0 reproduz 69bedb6.
		var v33_dose := float(OS.get_environment("OPEN_SEAT_V33")) if OS.get_environment("OPEN_SEAT_V33") != "" else 1.0
		# migra-v38: assento v33 medial demais lia dedos longos na
		# diagonal sobre a banda. Recuar o alvo p/ dx -20 mm e
		# z -10 mm poe palma na coroa externa e dedos horizontais
		# agarrando, sem soltar no perfil; dx -10 sobe/cruza no
		# topo e dx -30/-40 volta a diagonal longa. OPEN_SEAT_V38=0
		# reproduz db27773; OPEN_SEAT_DX/DZ seguem sobrescrevendo.
		var v38_dose := float(OS.get_environment("OPEN_SEAT_V38")) if OS.get_environment("OPEN_SEAT_V38") != "" else 1.0
		var seat_dx := lerpf(-0.035, -0.055, v33_dose)
		seat_dx = lerpf(seat_dx, -0.020, clampf(v38_dose, 0.0, 1.0)) if v13 else seat_dx
		target.x += sx * (float(OS.get_environment("OPEN_SEAT_DX")) if OS.get_environment("OPEN_SEAT_DX") != "" else (seat_dx if v13 else 0.0))
		target.y += float(OS.get_environment("OPEN_SEAT_DY")) if OS.get_environment("OPEN_SEAT_DY") != "" else (lerpf(0.02, 0.04, v33_dose) if v13 else 0.0)
		if OS.get_environment("OPEN_SEAT_DZ") != "":
			target.z += float(OS.get_environment("OPEN_SEAT_DZ"))
		elif v13:
			target.z += lerpf(0.0, -0.010, clampf(v38_dose, 0.0, 1.0))
		# IK dois ossos analitico com pole (sulco-relief-2026-12-23):
		# o CCD antigo mirava so direcao e deixava o braco 100% reto
		# (cotovelo a 0,2 mm do eixo ombro->punho, punho 62 mm alem
		# do alvo) -- antebraco horizontal lia cunha apontada no t20
		# tras. Alvo a ~353 mm com alcance 415: cotovelo dobra ~107 mm
		# p/ baixo/tras/lateral (pole), punho pousa no alvo da coroa.
		var sh_w := _bone_world(_skeleton, "DEF-upper_arm." + side)
		var el_w := _bone_world(_skeleton, "DEF-forearm." + side)
		var wr_w := _bone_world(_skeleton, "DEF-hand." + side)
		var len_a := sh_w.distance_to(el_w)
		var len_b := el_w.distance_to(wr_w)
		var to_tgt := target - sh_w
		var dist := clampf(to_tgt.length(), 0.05, (len_a + len_b) * 0.999)
		var axis_w := to_tgt.normalized()
		var proj := (len_a * len_a - len_b * len_b + dist * dist) / (2.0 * dist)
		var height := sqrt(maxf(0.0, len_a * len_a - proj * proj))
		var pole := Vector3(sx * 0.15, -0.75, -1.0) # folha var: lateral vira asa de galinha na frente, tras le natural
		var pole_off := (pole - axis_w * pole.dot(axis_w)).normalized()
		var elbow_pos := sh_w + axis_w * proj + pole_off * height
		if OS.get_environment("OPEN_SEAT_ANALYTIC") == "0":
			for _step in 4:
				_aim_bone_skel(_skeleton, "DEF-upper_arm." + side, "DEF-forearm." + side, elbow_pos, 0.9)
			for _step in 4:
				_aim_bone_skel(_skeleton, "DEF-forearm." + side, "DEF-hand." + side, target, 0.9)
		else:
			# Ganho total do iterativo 4x0,9: 1-0,1^4; teto 4*0,35.
			_aim_bone_once(_skeleton, "DEF-upper_arm." + side, "DEF-forearm." + side, elbow_pos, 0.9999, 1.4)
			_skeleton.force_update_all_bone_transforms()
			_aim_bone_once(_skeleton, "DEF-forearm." + side, "DEF-hand." + side, target, 0.9999, 1.4)
			_skeleton.force_update_all_bone_transforms()
		# R10: re-aim da mao apos o IK. Sonda R4/base10: as pontas ficam a
		# 122-160 mm da pele (sinal +, fora) porque os dedos apontam
		# baixo-tras e passam ~130 mm atras da superficie. Gira DEF-hand
		# (punho parado, palma fora) para o f_middle.01 mirar um ponto na
		# banda, medial e a frente da coroa: dedos envolvem a banda.
		var wrap := Vector3(sx * lerpf(0.118, 0.090, v33_dose), target.y + lerpf(-0.078, -0.040, v33_dose), target.z + lerpf(0.040, 0.020, v33_dose)) # migra-v33 wrap medial/alto: dedos sobre a banda, nao pendurados na coxa # opening-maos3-2026-12-27 wrap p/ frente: mao cola na massa no perfil, dedos agrupados atras (E enterrava, F quase igual) # fonte-morph2026-12-23 dedos agrupados na banda, sem garra medial/baixo # assimetrica2026-12-23 dedos agrupados na banda, sem garra medial # 0.0.5bw dedos agrupam na banda, menos garra # opening-maos2-2026-12-27 wrap lateral/baixo: pontas x42->80mm, dedos diagonais na banda (A/B penduravam na coxa, rejeitadas); IK 4/4/3 passos = seat -30% ms, diff folha <=0,35%
		# migra-v13: sonda env wrap/roll (default = vigente, gate).
		if OS.get_environment("OPEN_WRAP_X") != "":
			wrap.x = sx * float(OS.get_environment("OPEN_WRAP_X"))
		if OS.get_environment("OPEN_WRAP_DY") != "":
			wrap.y = target.y + float(OS.get_environment("OPEN_WRAP_DY"))
		if OS.get_environment("OPEN_WRAP_DZ") != "":
			wrap.z = target.z + float(OS.get_environment("OPEN_WRAP_DZ"))
		if OS.get_environment("OPEN_SEAT_ANALYTIC") == "0":
			for _step2 in 3:
				_aim_bone_skel(_skeleton, "DEF-hand." + side, "DEF-f_middle.01." + side, wrap, 0.7)
		else:
			# Ganho total do iterativo 3x0,7: 1-0,3^3; teto 3*0,35.
			_aim_bone_once(_skeleton, "DEF-hand." + side, "DEF-f_middle.01." + side, wrap, 0.973, 1.05)
			_skeleton.force_update_all_bone_transforms()
		# migra-v13: palma plana p/ camera lia garra horizontal;
		# roll 0,45 agrupa dedos p/ baixo (0,6 lateral, dose dedo
		# OPEN_FINGERS=2 piorou). Gate OPEN_HAND_V13=0.
		var roll := float(OS.get_environment("OPEN_HAND_ROLL")) if OS.get_environment("OPEN_HAND_ROLL") != "" else (0.45 if OS.get_environment("OPEN_HAND_V13") != "0" else 0.0)
		# migra-v21: roll 0,62 fecha a mao em agarre (sonda 0,7 leu
		# punho fechado na banda, 0,2 leque/garra). Gate v21.
		# migra-v68: roll 0,78 agrupa os dedos horizontais na banda
		# (0,9 punho, escala de dedo segmentava). OPEN_HAND_ROLL=0.62 volta.
		# migra-v70: dose 1,15 (roll ~0,83) dedos horizontais agrupados
		# agarrando a banda no zoom/tras, sem cruzar no centro (1,3/1,4
		# avancam demais, 0,7 volta a diagonal). OPEN_FINGER_V21_DOSE=1 volta.
		if OS.get_environment("OPEN_HAND_ROLL") == "" and OS.get_environment("OPEN_FINGER_V21") != "0" and OS.get_environment("OPEN_HAND_V13") != "0":
			var rd := float(OS.get_environment("OPEN_FINGER_V21_DOSE")) if OS.get_environment("OPEN_FINGER_V21_DOSE") != "" else 1.15
			roll = lerpf(0.45, 0.78, clampf(rd, 0.0, 1.4))
		if roll != 0.0:
			var hi := _skeleton.find_bone("DEF-hand." + side)
			if hi >= 0:
				_skeleton.set_bone_pose_rotation(hi, _skeleton.get_bone_pose_rotation(hi) * Quaternion(Vector3.UP, roll * sx))
				_skeleton.force_update_all_bone_transforms()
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


func _canal_depth_with_follow(follow: Vector3, entry: Vector3,
		caxis: Vector3, sep_piece: Vector3, len_f: float) -> float:
	# Mesma ponta de _update_canal, prevendo a rotacao dinamica deste
	# frame (o aim a reseta a cada drive e o dyn roda depois do
	# follow): sem isto o limite axial subestimava a profundidade e
	# a ride passava da capacidade (117-118 contra 115 mm medidos).
	var dyn_rot := Basis.IDENTITY
	var gain := _dyn_aim_gain()
	if gain > 0.0 and _aim_caxis_t0 != Vector3.ZERO and _skeleton != null:
		var mixed := caxis
		if AIM_AXIS_U_MIX.has(_pose_id):
			var pelvis_i := _skeleton.find_bone("DEF-spine")
			var waist_i := _skeleton.find_bone("DEF-spine.002")
			if pelvis_i >= 0 and waist_i >= 0:
				var pelvis_w: Vector3 = (_skeleton.global_transform
						* _skeleton.get_bone_global_pose(pelvis_i)).origin
				var waist_w: Vector3 = (_skeleton.global_transform
						* _skeleton.get_bone_global_pose(waist_i)).origin
				var body_up := (waist_w - pelvis_w).normalized()
				if body_up.length() > 0.5:
					mixed = caxis.slerp(body_up, _aim_u_mix()).normalized()
		dyn_rot = Basis(Quaternion.IDENTITY.slerp(
				Quaternion(_aim_caxis_t0, mixed), gain))
	var pivot := _piece_root_w + follow \
			+ _aim_corr.basis * _piece_track_offset
	var tip_full := pivot + dyn_rot * (_piece_tip_w + follow
			+ sep_piece + _aim_corr.basis * _piece_track_offset
			+ _piece_axis_base * _piece_depth - pivot)
	var root_pt := _piece_root_w + follow + sep_piece \
			+ _aim_corr.basis * _piece_track_offset
	var tip_w := root_pt + (tip_full - root_pt) * len_f
	return (tip_w - entry).dot(caxis)


## Follow lateral (frente 6): entrada do canal agora vs t=0, so a
## componente perpendicular ao eixo da haste, ganho/teto por pose.
## Roda depois do movimento dela (sample/tracks/frame) e antes dos
## controles do jogador, que compoem por cima via _apply_pair_transforms.
func _update_pair_follow() -> void:
	var gain := _pair_follow_gain()
	if _penis == null or _piece_axis == Vector3.ZERO \
			or _aim_entry_t0 == Vector3.ZERO:
		if _pair_follow != Vector3.ZERO or _pair_axial_yield != Vector3.ZERO:
			_pair_follow = Vector3.ZERO
			_pair_axial_yield = Vector3.ZERO
			_apply_pair_transforms()
		return
	var canal := InternalAnatomy.canal_for_pose(_pose_id)
	if canal == "" or _skeleton == null:
		return
	# Globais stale logo apos set_bone_pose_* (medido frente 6: sem
	# isto a entrada lida e sempre a de t=0 e o follow fica zero).
	_skeleton.force_update_all_bone_transforms()
	# Fonte = pele do tubo, a MESMA do aim (_solve_pair_aim prefere
	# _canal_skin_target) e da medida (_update_canal). Misturar com
	# target_world (osso) arrastava o par pelo offset osso-x-pele:
	# follow em t=0 media (88,3,-18) mm na amazon e (-43,24,-76) na
	# ass (devia ser 0), lateral da ponta 46-100/22-82 mm no ciclo e
	# a abertura nunca selava sem contato alinhado (2026-12-23).
	# Fallback osso so se a coleta da pele vier vazia (ai o aim
	# tambem caiu no osso e as fontes voltam a coincidir).
	var tw := _canal_skin_target(canal)
	if tw.is_empty():
		tw = InternalAnatomy.target_world(canal, _skeleton)
	if tw.is_empty():
		return
	var lateral := Vector3.ZERO
	if gain > 0.0:
		var delta: Vector3 = (tw["entry"] as Vector3) - _aim_entry_t0
		lateral = delta - _piece_axis * delta.dot(_piece_axis)
	var follow := lateral * gain
	var max_m := float(PAIR_FOLLOW_MAX.get(_pose_id, 0.0))
	if follow.length() > max_m:
		follow = follow.normalized() * max_m
	# Limite anatomico por contato (ride loop 823842a8): em t25 a
	# entrada desce e a profundidade media 118,8 mm contra capacidade
	# 115. O par cede so o excesso ao longo do eixo da haste; a
	# lateral e o vaivem abaixo do teto ficam intactos. Meta
	# axial_limit_on=false reproduz a base p/ variante medida.
	var axial := Vector3.ZERO
	var axial_on := true
	if has_meta("axial_limit_on"):
		axial_on = bool(get_meta("axial_limit_on"))
	if canal == "vaginal":
		var skin_tw := _canal_skin_target(canal)
		var measure_tw := skin_tw if not skin_tw.is_empty() else tw
		var entry: Vector3 = measure_tw["entry"]
		var caxis: Vector3 = (measure_tw["axis"] as Vector3).normalized()
		var sep_piece := _body_sep() * _body_sep_piece_frac()
		var len_f := 1.0
		if _erection != null and _pose_id != "boner":
			len_f = float(ErectionModel.geometry(
				_erection.hardness)["length_factor"])
		var depth := _canal_depth_with_follow(follow, entry, caxis,
			sep_piece, len_f)
		# Contato fundo segue mais a entrada: ganho fixo 0,50 centrava
		# t25 (lateral 9,2 -> 7,4 mm) mas piorava t00/t75 (9,3 ->
		# 11,7/11,9). Na ride o ganho sobe 0,35 -> 0,50 entre 95 e
		# 115 mm de profundidade; meta de sonda fixa o ganho exato.
		if _pose_id == "ride" and not has_meta("pair_follow_gain"):
			var deep := clampf((depth - 0.095) / 0.020, 0.0, 1.0)
			# residuais2-2026-12-23: deep 0,50->0,20 lateral
			# media 14,8->13,2 max 16,2->16,0, folha igual.
			var deep_gain := 0.20
			if has_meta("ride_deep_gain"):
				deep_gain = float(get_meta("ride_deep_gain"))
			follow = lateral * lerpf(gain, deep_gain, deep)
			if follow.length() > max_m:
				follow = follow.normalized() * max_m
			depth = _canal_depth_with_follow(follow, entry, caxis,
				sep_piece, len_f)
		if axial_on:
			var excess := depth - InternalAnatomy.capacity_m(canal)
			if excess > 0.0:
				var denom := maxf(caxis.dot(_piece_axis.normalized()), 0.5)
				axial = -_piece_axis.normalized() \
					* clampf(excess / denom, 0.0, 0.025)
	if follow.distance_squared_to(_pair_follow) > 1e-10 \
			or axial.distance_squared_to(_pair_axial_yield) > 1e-10:
		_pair_follow = follow
		_pair_axial_yield = axial
		_apply_pair_transforms()


## Aim dinamico (frente 6): gira a peca sobre a base p/ o eixo-alvo
## atual do canal (mistura do solver nas vaginais), fracao por pose.
## _piece_axis passa a ser o eixo dinamico: o controle em linha reta
## e o deslocamento do masculino usam o mesmo eixo, entao a base
## continua grudada na pelve dele nos extremos.
func _update_dyn_aim() -> void:
	var gain := _dyn_aim_gain()
	if gain <= 0.0 or _penis == null or _piece_axis_base == Vector3.ZERO \
			or _skeleton == null:
		return
	var canal := InternalAnatomy.canal_for_pose(_pose_id)
	if canal == "":
		return
	_skeleton.force_update_all_bone_transforms()
	# Mesma fonte do aim/medida (pele do tubo; osso so fallback):
	# eixo do osso divergia do eixo medido e a mira dinamica
	# perseguia um alvo que a medida nao via (2026-12-23).
	var tw := _canal_skin_target(canal)
	if tw.is_empty():
		tw = InternalAnatomy.target_world(canal, _skeleton)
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
					_aim_u_mix()).normalized()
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
	_nadega_massa_meshes.clear()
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
		var midx := mi.find_blend_shape_by_name("nadega_massa")
		if midx >= 0:
			_nadega_massa_meshes.append([mi, midx])
	print("[PoseStage] opening morph: %d malhas, nadega_massa: %d" % [_opening_meshes.size(), _nadega_massa_meshes.size()])


## Desenho do zero (Lucas 2026-12-17, refs b1/81): nada de badge
## oval. Labios externos = montes em gota tom de pele afilando nas
## pontas; internos = fitas rosas ao longo da fenda; interior
## recuado escuro atras; lineart em arcos quebrados na borda externa
## (nao oval fechado); anus = anel pequeno separado acima, com
## interior e crescente de lineart. Abre com o morph opening:
## labios separam, interior e fenda alargam.
func _patch_mat(col: Color, rough: float = 0.6) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col; mat.cull_mode = BaseMaterial3D.CULL_DISABLED; mat.roughness = rough
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED # tom exato da ref, luz do palco lavava p/ branco
	if col.a < 0.999:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat

func _patch_mesh(verts: PackedVector3Array, idx: PackedInt32Array, col: Color) -> MeshInstance3D:
	var normals := PackedVector3Array()
	for i in verts.size():
		normals.append(Vector3(0, 0, -1))
	var arr: Array = []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts; arr[Mesh.ARRAY_NORMAL] = normals; arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new(); mi.mesh = mesh
	mi.material_override = _patch_mat(col)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


## Fita com cor por vertice para o gradiente do sulco e dos labios.
func _patch_mesh_vc(verts: PackedVector3Array, idx: PackedInt32Array, cols: PackedColorArray, alpha_fade: bool = false) -> MeshInstance3D:
	var normals := PackedVector3Array()
	for i in verts.size():
		normals.append(Vector3(0, 0, -1))
	var arr: Array = []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts; arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_COLOR] = cols; arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new(); mi.mesh = mesh
	var mat := _patch_mat(Color.WHITE)
	mat.vertex_color_use_as_albedo = true
	if alpha_fade:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## Fita ao longo de uma curva 2D (pontos xy), largura constante, z fixo.
func _patch_curve(points: Array, width: float, z: float, col: Color) -> MeshInstance3D:
	var verts := PackedVector3Array(); var idx := PackedInt32Array()
	for k in points.size():
		var p: Vector2 = points[k]
		var q: Vector2 = points[mini(k + 1, points.size() - 1)]
		var r: Vector2 = points[maxi(k - 1, 0)]
		var tang := (q - r).normalized()
		var nrm := Vector2(tang.y, -tang.x)
		verts.append(Vector3(p.x - nrm.x * width * 0.5, p.y - nrm.y * width * 0.5, z))
		verts.append(Vector3(p.x + nrm.x * width * 0.5, p.y + nrm.y * width * 0.5, z))
	for k in points.size() - 1:
		var a0 := k * 2
		idx.append_array([a0, a0 + 1, a0 + 2, a0 + 1, a0 + 3, a0 + 2])
	return _patch_mesh(verts, idx, col)

## Arco de elipse (lineart quebrado / anel do anus).
func _patch_arc(cx: float, cy: float, rx: float, ry: float, a0: float, a1: float, width: float, z: float, col: Color) -> MeshInstance3D:
	var points: Array = []
	var seg := 40
	for i in seg + 1:
		var a := a0 + (a1 - a0) * float(i) / float(seg)
		points.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	return _patch_curve(points, width, z, col)

## Sulco vaginal (Lucas 2026-12-19): vagina e FENDA que abre pelo
## meio, nao oval/badge. Grade com afinamento vertical nas duas
## pontas (lente), fundo recuado em gradiente escuro->rosa->pele;
## abrir alarga o meio pela escala em x e mantem as pontas.
func _patch_sulcus(half_w: float, half_h: float, depth: float) -> MeshInstance3D:
	var verts := PackedVector3Array(); var idx := PackedInt32Array(); var cols := PackedColorArray()
	# residuais2-2026-12-23: fundo quente marrom-rosa (roxo oval
	# no zoom opening); meta patch_warm=0 reproduz anterior.
	var warm := not has_meta("patch_warm") or float(get_meta("patch_warm")) > 0.5
	var rose := Color(0.82, 0.52, 0.47) if warm else Color(0.80, 0.53, 0.50) # 2026-12-23 borda funde no sulco, sem lingua rosa
	var mid := Color(0.57, 0.29, 0.27) if warm else Color(0.60, 0.34, 0.36) # lineartfino2026-12-23
	var deep := Color(0.40, 0.18, 0.17) if warm else Color(0.48, 0.27, 0.30) # anus-gota2026-12-23 fundo roseo, gota nao le roxa/preta # lineartfino2026-12-23 # 0.0.5en interior fundo, sem badge lavado
	var nv := 41; var nu := 11
	for j in nv:
		var v := -1.0 + 2.0 * float(j) / float(nv - 1)
		var tmode := int(get_meta("patch_taper")) if has_meta("patch_taper") else 0
		var taper := pow(maxf(0.0, 1.0 - v * v), 0.38) * ((0.72 + 0.28 * v) if tmode == 1 else (0.90 if tmode == 2 else (0.72 - 0.28 * v))) # massa2026-12-23 ponta inferior estreita (pendia no vao entre coxas)
		for i in nu:
			var u := -1.0 + 2.0 * float(i) / float(nu - 1)
			var t := absf(u)
			var z := depth * (1.0 - pow(t, 1.6)) + 0.0008 * taper
			var col := deep.lerp(mid, clampf(t / 0.45, 0.0, 1.0))
			if t > 0.45:
				col = mid.lerp(rose, clampf((t - 0.45) / 0.55, 0.0, 1.0))
			# massa2026-12-23: pontas fundem na pele (sem lingua/badge)
			var tip := clampf((absf(v) - 0.72) / 0.28, 0.0, 1.0)
			col = col.lerp(Color(0.93, 0.74, 0.65), tip * tip * 0.85)
			verts.append(Vector3(u * half_w * taper, v * half_h, z))
			cols.append(col)
	for j in nv - 1:
		for i in nu - 1:
			var a0 := j * nu + i
			idx.append_array([a0, a0 + 1, a0 + nu, a0 + 1, a0 + nu + 1, a0 + nu])
	return _patch_mesh_vc(verts, idx, cols)




## Ponto/elipse simples (clitoris, detalhes).
func _patch_dot(rx: float, ry: float, col: Color) -> MeshInstance3D:
	var verts := PackedVector3Array(); var idx := PackedInt32Array()
	verts.append(Vector3(0, 0, 0))
	var seg := 48
	for i in seg + 1:
		var a := TAU * float(i) / float(seg)
		var taper := 0.55 + 0.45 * (0.5 - 0.5 * sin(a))
		verts.append(Vector3(cos(a) * rx * taper, sin(a) * ry, 0.0))
	for i in seg:
		idx.append_array([0, i + 2, i + 1])
	return _patch_mesh(verts, idx, col)


## Labio desenhado: grade do bordo interno (rosa) para o externo
## (pele), com relevo maior na borda e sumindo na banda. Um mesh
## so, para o labio separar do sulco sem fita solta.
func _patch_labium(sx: float, half_w: float, half_h: float, bulge: float) -> MeshInstance3D:
	var verts := PackedVector3Array(); var idx := PackedInt32Array(); var cols := PackedColorArray()
	var warm2 := not has_meta("patch_warm") or float(get_meta("patch_warm")) > 0.5
	var rose := Color(0.81, 0.51, 0.47) if warm2 else Color(0.86, 0.58, 0.54) # 0.0.5eo rosa pele, junta na banda
	var skin := Color(0.93, 0.72, 0.62) if warm2 else Color(0.95, 0.76, 0.66)
	# nadega-beleza6-2026-12-23: labio unshaded palido lia ovo solto
	# no zoom (pele sombreada ao redor ~0,85/0,58/0,50 sRGB).
	# patch_lip_tone: 0 atual, 1 sombra do sulco, 2 mais fundo.
	var ltone := int(get_meta("patch_lip_tone")) if has_meta("patch_lip_tone") else 1 # default sombra; meta 0 reproduz ovo palido anterior
	if ltone == 1:
		rose = Color(0.72, 0.40, 0.37); skin = Color(0.86, 0.58, 0.49)
	elif ltone >= 2:
		rose = Color(0.64, 0.34, 0.32); skin = Color(0.81, 0.52, 0.44)
	# migra-v16: placa rosa vertical = bordo externo duro unshaded
	# sobre pele sombreada. Borda/pontas fundem por alfa, tom vira
	# sombra de pele e largura recolhe; separacao intacta.
	# OPEN_LIP_V16=0 reproduz 209236d.
	var v16 := OS.get_environment("OPEN_LIP_V16") != "0"
	var dose := float(OS.get_environment("OPEN_LIP_DOSE")) if OS.get_environment("OPEN_LIP_DOSE") != "" else 1.0
	if v16:
		rose = rose.lerp(Color(0.76, 0.47, 0.42), clampf(dose, 0.0, 1.4) * 0.7)
		skin = skin.lerp(Color(0.90, 0.66, 0.56), clampf(dose, 0.0, 1.4) * 0.7)
		half_w *= 1.0 - 0.16 * clampf(dose, 0.0, 1.4)
	# migra-v20: contorno palido vertical = banda externa unshaded
	# mais clara que a pele sombreada + arco lineart. Labio vira
	# sulco sombreado: tom da sombra, alfa some cedo no bordo.
	# OPEN_LIP_V20=0 reproduz 220b760; OPEN_LIP_V20_DOSE ajusta.
	var v20 := OS.get_environment("OPEN_LIP_V20") != "0"
	var dose20 := float(OS.get_environment("OPEN_LIP_V20_DOSE")) if OS.get_environment("OPEN_LIP_V20_DOSE") != "" else 1.0
	if v20:
		var k20 := clampf(dose20, 0.0, 1.4)
		rose = rose.lerp(Color(0.70, 0.42, 0.39), k20 * 0.75)
		skin = skin.lerp(Color(0.83, 0.55, 0.47), k20 * 0.85)
	var nv := 33; var nu := 9
	for j in nv:
		var v := -1.0 + 2.0 * float(j) / float(nv - 1)
		var taper := pow(maxf(0.0, 1.0 - v * v), 0.38) * (0.78 - 0.22 * v) # massa2026-12-23 labio nao pende no vao
		for i in nu:
			var u := float(i) / float(nu - 1)
			verts.append(Vector3(sx * (0.0016 + u * half_w) * taper, v * half_h, -bulge * (1.0 - u * u)))
			var lc := rose.lerp(skin, smoothstep(0.06, 0.92, u))
			var ltip := clampf((absf(v) - 0.70) / 0.30, 0.0, 1.0)
			lc = lc.lerp(skin, ltip * ltip * 0.9) # massa2026-12-23 ponta funde na banda
			if v16:
				var fade := smoothstep(0.30, 0.98, u) * clampf(dose, 0.0, 1.4)
				lc.a = clampf(1.0 - fade, 0.0, 1.0) * (1.0 - ltip * ltip * 0.75 * clampf(dose, 0.0, 1.0))
			if v20:
				var fade20 := smoothstep(0.12, 0.72, u) * clampf(dose20, 0.0, 1.4)
				lc.a *= clampf(1.0 - fade20, 0.0, 1.0) * (1.0 - 0.45 * clampf(dose20, 0.0, 1.0))
			cols.append(lc)
	for j in nv - 1:
		for i in nu - 1:
			var a0 := j * nu + i
			idx.append_array([a0, a0 + 1, a0 + nu, a0 + 1, a0 + nu + 1, a0 + nu])
	return _patch_mesh_vc(verts, idx, cols, v16)



## Manga vaginal de contato (Lucas 2026-12-23, mesma rota da
## LipSleeve da boca): saia labio->pele ligando a entrada a
## haste sem vao/anel solto + tubo interno escuro = fundo
## continuo ao redor da haste funda e na retirada. Fisica
## runtime ancorada na entrada/eixo do canal medidos na pele;
## forma/GLB intocados. Raio segue a haste (massa conservada:
## a manga nao afina a peca, so preenche o contato).
func _make_vag_sleeve() -> ArrayMesh:
	var skin := Color(0.93, 0.73, 0.64)
	var lip := Color(0.82, 0.52, 0.50)
	var inner := Color(0.55, 0.29, 0.30)
	# [z ao longo do eixo (negativo = p/ fora), raio, cor]
	var skirt := [
		[-0.18, 0.96, inner], [-0.04, 1.05, lip],
		[0.10, 1.22, lip.lerp(skin, 0.6)], [0.30, 1.42, skin],
	]
	var fundo := [
		[-0.02, 0.90, Color(0.34, 0.15, 0.16)],
		[0.70, 0.97, Color(0.24, 0.09, 0.10)],
		[1.55, 1.02, Color(0.13, 0.04, 0.05)],
		[1.55, 0.30, Color(0.08, 0.02, 0.03)],
	]
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var idx := PackedInt32Array()
	var seg := 48
	for profile in [skirt, fundo]:
		var base: int = verts.size()
		for ring in profile:
			for i in seg + 1:
				var a := TAU * float(i) / float(seg)
				var ca := cos(a)
				var sa := sin(a)
				# Eliptica: mais larga lateral (bandas), menos
				# vertical (nao vira donut/placa no perfil).
				verts.append(Vector3(ca * float(ring[1]) * 1.08,
					sa * float(ring[1]) * 0.82, float(ring[0])))
				normals.append(Vector3(ca, sa, -0.3).normalized())
				colors.append(ring[2])
		for k in profile.size() - 1:
			for i in seg:
				var a0: int = base + k * (seg + 1) + i
				var b0: int = base + (k + 1) * (seg + 1) + i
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


func _update_vag_sleeve(contact_open: float) -> void:
	if _vag_sleeve == null:
		_vag_sleeve = MeshInstance3D.new()
		_vag_sleeve.name = "VaginalSleeve"
		_vag_sleeve.mesh = _make_vag_sleeve()
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.roughness = 0.82
		mat.metallic_specular = 0.08
		_vag_sleeve.material_override = mat
		_vag_sleeve.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_vag_sleeve)
	var show := contact_open > 0.04 and _patch_lineart != null and _patch_lineart.visible
	_vag_sleeve.visible = show
	if not show:
		return
	var entry: Vector3 = _canal_state.get("entry", Vector3.ZERO)
	if entry == Vector3.ZERO:
		_vag_sleeve.visible = false
		return
	# Ancora no cruzamento da haste com a entrada (nao no centroide
	# do canal, que lia abajur acima da haste na cum): eixo = haste
	# base->ponta, origem = ponto da haste mais perto da entrada.
	var p_base := _piece_bone_world("DEF-Bone")
	var p_tip := _piece_bone_world("DEF-Bone.001")
	var seg := p_tip - p_base
	if seg.length() < 0.05:
		_vag_sleeve.visible = false
		return
	var axis := seg.normalized()
	var tseg := clampf((entry - p_base).dot(axis) / seg.length(), 0.0, 1.0)
	entry = p_base + seg * tseg
	var side := axis.cross(Vector3.UP)
	if side.length() < 0.2:
		side = axis.cross(Vector3.RIGHT)
	side = side.normalized()
	var upv := side.cross(axis).normalized()
	# Raio da haste no contato (medido: PIECE_SHAFT_RADIUS 48 mm
	# e teto; manga um pouco menor p/ nao virar donut).
	var r := 0.031 * lerpf(0.8, 1.0, contact_open)
	var basis := Basis(side * r, upv * r, axis * r)
	_vag_sleeve.global_transform = Transform3D(basis, entry - axis * 0.006)


func _update_patch_lineart() -> void:
	if _skeleton == null:
		return
	if _patch_lineart == null:
		_patch_lineart = Node3D.new(); _patch_lineart.name = "PatchLineartEntrada"; add_child(_patch_lineart)
		var line := Color(0.86, 0.66, 0.60) # lineart palida da borda
		var rose := Color(0.84, 0.50, 0.48) # clitoris/capuz
		var ltone2 := int(get_meta("patch_lip_tone")) if has_meta("patch_lip_tone") else 1
		if ltone2 == 1:
			line = Color(0.74, 0.50, 0.45); rose = Color(0.74, 0.42, 0.40)
		elif ltone2 >= 2:
			line = Color(0.68, 0.44, 0.40); rose = Color(0.68, 0.36, 0.35)
		if OS.get_environment("OPEN_LIP_V16") != "0":
			# migra-v16: fita interna/arco reforcavam a placa; viram
			# sombra translucida junto da fenda.
			var ldose := float(OS.get_environment("OPEN_LIP_DOSE")) if OS.get_environment("OPEN_LIP_DOSE") != "" else 1.0
			rose = rose.lerp(Color(0.72, 0.42, 0.38, 0.45), clampf(ldose, 0.0, 1.4) * 0.8)
			line = line.lerp(Color(0.82, 0.58, 0.50, 0.30), clampf(ldose, 0.0, 1.4) * 0.8)
		if OS.get_environment("OPEN_LIP_V20") != "0":
			# migra-v20: arco/fita internos nao desenham capsula.
			var d20 := float(OS.get_environment("OPEN_LIP_V20_DOSE")) if OS.get_environment("OPEN_LIP_V20_DOSE") != "" else 1.0
			var kk := clampf(d20, 0.0, 1.4)
			rose = rose.lerp(Color(0.66, 0.38, 0.36, 0.22), kk * 0.85)
			line = line.lerp(Color(0.70, 0.44, 0.40, 0.10), kk * 0.9)
		var lip_w := float(get_meta("patch_lip_w")) if has_meta("patch_lip_w") else 0.65 # nadega-beleza6: labio estreito, sem ovo; meta 1 reproduz
		var lip_h := float(get_meta("patch_lip_h")) if has_meta("patch_lip_h") else 0.9
		# Sulco: canal estreito do vestibulo ao clitoris, fundo escuro.
		_patch_interior = _patch_sulcus(0.0040, 0.0190, 0.0092) # anus-gota2026-12-23 interior curto assentado no sulco # lineartfino2026-12-23 fenda fina, pele/sulco emoldura # nadega-morph2-2026-12-23 desenho curto: pele SULCO_DEEP=1,5 carrega meio/profundidade, interior so fundo # fonte-morph2026-12-23 # posespace2026-12-23 curto no V, sem lingua pendurada # 0.0.5eo sulco continuo ate o anus
		_patch_interior.position = Vector3(0, 0.007, 0) # anus-gota2026-12-23 centro sobe, ponta nao pende # 0.0.5eo
		_patch_lineart.add_child(_patch_interior)
		_patch_lips = []
		for sx in [-1.0, 1.0]:
			# Labio: borda interna rosa com relevo, sumindo na pele do
			# monte. O canal faz a leitura; o labio emoldura e separa.
			var outer := _patch_labium(sx, 0.0095 * lip_w, 0.0210 * lip_h, 0.0038) # lineartfino2026-12-23 labio estreito preso ao sulco # nadega-morph2-2026-12-23 labio curto preso na pele, relevo da pele emoldura # fonte-morph2026-12-23 # 0.0.5eo labio acompanha sulco longo sem ovo
			outer.position = Vector3(sx * 0.0004, 0, -0.0010)
			_patch_lineart.add_child(outer)
			_patch_lips.append([outer, sx * 0.0015, sx])
			# Labio interno: fita rosa acompanhando a fenda.
			var pts: Array = []
			for k in 21:
				var v := -1.0 + 2.0 * float(k) / 20.0
				var prof := pow(maxf(0.0, 1.0 - v * v), 0.7)
				pts.append(Vector2(sx * (0.0012 + 0.0012 * prof), v * 0.016 * lip_h)) # lineartfino2026-12-23 # nadega-morph2-2026-12-23 fita interna curta
			var inner := _patch_curve(pts, 0.0013, -0.0045, rose) # lineartfino2026-12-23 fita fina
			_patch_lineart.add_child(inner)
			_patch_lips.append([inner, 0.0, sx])
			# Lineart: arco quebrado na borda externa do labio.
			var a_from := -1.15 if sx > 0.0 else PI - 1.95
			var a_to := 1.95 if sx > 0.0 else PI + 1.15
			var arc := _patch_arc(sx * 0.0012, 0, 0.0075 * lip_w, 0.0220 * lip_h, # lineartfino2026-12-23 arco junto ao labio
				 a_from, a_to, 0.0003, -0.0035, line) # nadega-morph2-2026-12-23 lineart curta
			_patch_lineart.add_child(arc)
			_patch_lips.append([arc, 0.0, sx])
		# Fenda central (lineart fina, alarga abrindo).
		# migra-v15: oval roxa no zoom era esta fenda (rx1,2 x2,6 no
		# pico, tom roxo) cobrindo o interior quente. Fenda estreita/
		# curta/marrom-rosa; OPEN_VAG_V15=0 reproduz bc2be8e.
		var _v15 := OS.get_environment("OPEN_VAG_V15") != "0"
		var _sdose := float(OS.get_environment("OPEN_SLIT_DOSE")) if OS.get_environment("OPEN_SLIT_DOSE") != "" else 1.0
		if _v15:
			_patch_slit = _patch_dot(lerpf(0.0012, 0.0007, _sdose), lerpf(0.012, 0.0095, _sdose), Color(0.48, 0.28, 0.31).lerp(Color(0.36, 0.16, 0.15), _sdose))
		else:
			_patch_slit = _patch_dot(0.0012, 0.012, Color(0.48, 0.28, 0.31))
		_patch_slit.position = Vector3(0, -0.002, -0.003)
		_patch_lineart.add_child(_patch_slit)
		# Anus do zero: anel pequeno separado acima da entrada,
		# interior escuro + crescente de lineart embaixo (ref b1).
		var anus_y := 0.042 # vagina-altura2026-12-24 anus dy-82 do assmid = altura da pele; _update move p/ 0,040 no pico opening
		# Anus visivel sem alvo/badge: anel unico de lineart maior e
		# mais grosso que o anterior (sumia no palco/base), centro em
		# tom de pele com fenda minima e crescente rosado inferior.
		var anus_center := _patch_dot(0.0028, 0.0026, Color(0.72, 0.48, 0.44)) # anus-gota2026-12-23 tom do sulco sombreado (unshaded palido lia ponto branco) # lineartfino2026-12-23 # massa2026-12-23 anus sem alvo cum # 0.0.5eo centro tom da banda, sem alvo
		anus_center.position = Vector3(0, anus_y, 0.001)
		anus_center.name = "AnusCenter"
		_patch_lineart.add_child(anus_center)
		var anus_in := _patch_dot(0.0009, 0.0019, Color(0.45, 0.26, 0.28)) # anus-gota2026-12-23 fenda escura legivel # massa2026-12-23 # 0.0.5en fenda minima
		anus_in.position = Vector3(0, anus_y, -0.001)
		anus_in.name = "AnusIn"
		_patch_lineart.add_child(anus_in)
		var anus_rose := _patch_arc(0, anus_y - 0.0008, 0.0066, 0.0054, PI + 0.35, TAU - 0.35, 0.0008, -0.002, Color(0.76, 0.52, 0.48)) # anus-gota2026-12-23 crescente no tom da sombra # massa2026-12-23
		anus_rose.name = "AnusRose"
		_patch_lineart.add_child(anus_rose)
		# fonte-morph2026-12-23: sem anel fechado (lia alvo/badge);
		# centro pele + fenda minima + crescente carregam, relevo
		# do anus mora na pele (SULCO_DEEP).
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
	# fenda-opening2026-12-23: ao abrir (amt do morph, nao contato)
	# o desenho apresenta junto do fundo do sulco (bake
	# OPENING_PRESENT/PART): escala/oz sobem e o centro sobe pro
	# sulco so no pico; fechado/contato intactos (amt 0). Dose
	# maior (oz+40/sc+0,30) virava gota pendurada -- rejeitada.
	var _pres := _opening_amt
	var sc := 0.85 + 0.25 * _pres # pesos2026-12-23 menor: oval assentado na pele, menos badge
	var oz := (float(get_meta("patch_oz")) if has_meta("patch_oz") else 0.085) + 0.040 * _pres # vagina-altura2026-12-24 fechado colado no perineo, pico opening volta ao fundo apresentado (0,125); lineartfino2026-12-23 colada na pele do sulco # pesos2026-12-23 colada na superficie (era 0,118 flutuando no vao)
	var _oy_closed := float(get_meta("patch_oy")) if has_meta("patch_oy") else 0.110
	var oy := lerpf(_oy_closed, 0.006, _pres) # vagina-altura2026-12-24 Lucas: vagina na altura do anus -- desenho estava dy-22 do assmid, pele vagina dy-161/anus dy-82 (base); fechado dy-110 (entrada canal ride/amazon +-6mm), pico opening apresenta no fundo do sulco como antes (dy-6); anus-gota2026-12-23 pico sobe mais p/ fundo do sulco # lineartfino2026-12-23 centro sobe pro sulco, ponta nao pende no vao # posespace2026-12-23 centro no V entre bandas # pesos2026-12-23 sobe p/ o V da pele entre as maos (era 0,072 no vao); 0.0.5bs centro sulco entre bandas # 0.0.5bo entre sulco e dobra # 0.0.5bn lugar exato: abaixo da dobra, entre coxas (bm 0.062 alto, B 0.096 escondia) # 0.0.5bm centro no sulco (era 0.080, lugar errado)
	var tilt := lerpf(float(get_meta("patch_tilt")) if has_meta("patch_tilt") else 0.35, 0.15, _pres) # vagina-altura2026-12-24 plano acompanha perineo fechado, fundo apresentado no opening; leve acompanhamento da pelve sem embutir a entrada (0,38 escondia)
	var upt := (upv * cos(tilt) + post * sin(tilt)).normalized()
	var postt := (post * cos(tilt) - upv * sin(tilt)).normalized()
	var basis := Basis(lateral, upt, -postt).orthonormalized().scaled(Vector3(sc, sc, sc))
	_patch_lineart.global_transform = Transform3D(basis, mid - upv * oy + post * oz)
	# vagina-altura2026-12-24: separacao anus-vagina da pele
	# (~30mm vertical fechado, interior->anus) sem soltar o anus do
	# fundo apresentado no pico do opening (0,040 como antes).
	var _anus_y := lerpf(float(get_meta("patch_anus_y")) if has_meta("patch_anus_y") else 0.042, 0.040, _pres)
	for _an in ["AnusCenter", "AnusIn"]:
		var _anode := _patch_lineart.get_node_or_null(_an) as Node3D
		if _anode: _anode.position.y = _anus_y
	var _arose := _patch_lineart.get_node_or_null("AnusRose") as Node3D
	if _arose: _arose.position.y = _anus_y - 0.042
	# Abrir (Lucas 2026-12-17): o desenho abre junto do morph, na
	# mesma entrada -- labios separam de verdade, interior/fenda
	# alargam e os montes cobrem os fragmentos do patch ao lado.
	# Abertura com peca = fisica de contato igual boca (Lucas
	# 2026-12-23): profundidade+lateral alinhada abrem os labios
	# ao redor da haste; retirada fecha. Sem contato alinhado
	# (amazon lateral 46-100 mm) nao abre nem arrasta o desenho.
	var contact_open := 0.0
	if String(_canal_state.get("canal", "")) == "vaginal":
		var dep := float(_canal_state.get("depth", 0.0))
		var lat := float(_canal_state.get("lateral", 1.0))
		contact_open = clampf((dep - 0.015) / 0.045, 0.0, 1.0) \
			* clampf((0.050 - lat) / 0.030, 0.0, 1.0)
	var amt := maxf(_opening_amt, contact_open * 0.9)
	# residuais2026-12-23: 21 mm soltava os labios em marcas triplas
	# (opening t2 sumiam atras da banda, ride/amazon crescentes soltos);
	# 6 mm emoldura o interior preso ao sulco. Meta sobrescreve.
	var lip_sep := float(get_meta("patch_lip_sep")) if has_meta("patch_lip_sep") else 0.0050 # migra-v15: 0,0035 quebrava sulco abre controlado (7,7<10mm) e ganho era da fenda
	for entry in _patch_lips:
		var node := entry[0] as Node3D
		node.position.x = float(entry[1]) + float(entry[2]) * lip_sep * amt # assimetrica2026-12-23 labios partem com as bandas # labios separam lateralmente, nunca cratera
		node.scale.x = 1.0 + 0.22 * amt
	if _patch_interior != null:
		# residuais2-2026-12-23: *amt estava no comentario (largura
		# constante 1,5 fechado); restaurar escala por abertura.
		_patch_interior.scale.x = 1.0 + (float(get_meta("patch_int_w")) if has_meta("patch_int_w") else (0.10 if OS.get_environment("OPEN_VAG_V15") != "0" else 0.25)) * amt # migra-v15 interior nao alarga p/ oval
		_patch_interior.scale.y = (float(get_meta("patch_int_h")) if has_meta("patch_int_h") else 0.85) * (0.92 + 0.08 * amt) # nadega-beleza6: interior nao pende abaixo dos labios; meta 1,04 reproduz
		_patch_interior.position.y = 0.007 + (float(get_meta("patch_int_y")) if has_meta("patch_int_y") else 0.0)
	if _patch_slit != null:
		_patch_slit.scale.x = 1.0 + (0.80 if OS.get_environment("OPEN_VAG_V15") != "0" else 1.60) * amt # migra-v15 fenda nao vira oval no pico
		_patch_slit.visible = contact_open < 0.35 # com haste, quem fecha e a manga
	_update_vag_sleeve(contact_open)

## Outline frontal desenhado igual ao da entrada (Lucas 2026-12-17):
## boca, clavicula (saboneteira), curva inferior dos peitos, areola
## e separacao dos dedos, em fitas unshaded ancoradas nos ossos e
## no frame do tronco/cabeca -- sem arco flutuante solto no mundo.
func _outline_curve3d(points: Array, width: float, col: Color) -> MeshInstance3D:
	var verts := PackedVector3Array(); var idx := PackedInt32Array()
	for k in points.size():
		var pt: Vector3 = points[k]
		var q: Vector3 = points[mini(k + 1, points.size() - 1)]
		var r: Vector3 = points[maxi(k - 1, 0)]
		var tang := (q - r).normalized()
		var nrm := tang.cross(Vector3(0, 0, 1))
		if nrm.length() < 0.2:
			nrm = tang.cross(Vector3(0, 1, 0))
		nrm = nrm.normalized()
		verts.append(pt - nrm * width * 0.5)
		verts.append(pt + nrm * width * 0.5)
	for k in points.size() - 1:
		var a0 := k * 2
		idx.append_array([a0, a0 + 1, a0 + 2, a0 + 1, a0 + 3, a0 + 2])
	return _patch_mesh(verts, idx, col)


func _build_front_outline() -> void:
	var line := Color(0.55, 0.36, 0.34) # lineart marrom-rosado suave
	var lip_line := Color(0.62, 0.34, 0.36)
	# Boca: linha dos labios + arco inferior curto (nao no blow: o
	# selo/anel ja desenha a boca ocupada).
	var mouth_pts: Array = []
	for k in 25:
		var u := -1.0 + 2.0 * float(k) / 24.0
		mouth_pts.append(Vector3(u * 0.024, -0.0022 * (1.0 - u * u) + 0.0012 * absf(u), 0.0))
	var mouth := _outline_curve3d(mouth_pts, 0.0021, lip_line)
	mouth.name = "OutlineBoca"; add_child(mouth); _front_outline["mouth"] = mouth
	var lower_pts: Array = []
	for k in 17:
		var u := -1.0 + 2.0 * float(k) / 16.0
		lower_pts.append(Vector3(u * 0.014, -0.0075 - 0.0028 * (1.0 - u * u), -0.001))
	var lower := _outline_curve3d(lower_pts, 0.0013, Color(0.78, 0.52, 0.50))
	lower.name = "OutlineLabioInferior"; add_child(lower); _front_outline["mouth_lower"] = lower
	# Clavicula/saboneteira: arco do centro do pescoco ao ombro,
	# mergulhando no meio (cova), z acompanhando a superficie.
	for sx in [-1.0, 1.0]:
		var pts: Array = []
		for k in 25:
			var u := float(k) / 24.0
			var x: float = sx * (0.014 + 0.052 * u) # malha46: clavicula mais curta/suave, nao arranhao
			# loop3d: saboneteira logo abaixo do pescoco (chest+40 mm);
			# o arco antigo (y -52, z 172) flutuava sob o peito, invisivel.
			var y := 0.034 - 0.008 * sin(u * PI * 0.82) + 0.004 * u * u
			var z := 0.108 - 0.020 * u - 0.005 * sin(u * PI)
			pts.append(Vector3(x, y, z))
		# loopdc D: cova sombreada da saboneteira -- faixa larga tom
		# de sombra de pele logo abaixo do arco (ref d9988248).
		var cova_pts: Array = []
		for pt in pts:
			cova_pts.append(pt + Vector3(0, -0.0075, -0.0015))
		var cova := _outline_curve3d(cova_pts, 0.0026, Color(0.94, 0.79, 0.72)) # malha44: cova sutil, nao olho fechado no peito
		cova.name = "CovaSaboneteira"; add_child(cova)
		_front_outline["cova_%d" % int(sx)] = cova
		var clav := _outline_curve3d(pts, 0.0008, Color(0.78, 0.62, 0.58)) # malha47: clavicula mais fina/palida, nao arranhao
		clav.name = "OutlineClavicula"; add_child(clav)
		_front_outline["clav_%d" % int(sx)] = clav
	# Choker preto continuo da ref d9988248: fita eliptica ao redor
	# do pescoco (o body_006 clothes.007 lia em fragmentos no peito).
	var ck_verts := PackedVector3Array(); var ck_idx := PackedInt32Array()
	for k in 33:
		var a := TAU * float(k) / 32.0
		var _ck_r := OS.get_environment("CHOKER_R_MM")
		var _ck_h := OS.get_environment("CHOKER_H_MM")
		var _ck_rx := (float(_ck_r) / 1000.0) if _ck_r != "" else 0.044 # ganho-alto: choker justo/fino da ref, nao retangulo flutuante
		var _ck_hh := (float(_ck_h) / 2000.0) if _ck_h != "" else 0.0065
		var px := cos(a) * _ck_rx
		var pz := sin(a) * (_ck_rx - 0.002)
		ck_verts.append(Vector3(px, -_ck_hh, pz))
		ck_verts.append(Vector3(px, _ck_hh, pz))
	for k in 32:
		var a0 := k * 2
		ck_idx.append_array([a0, a0 + 1, a0 + 2, a0 + 1, a0 + 3, a0 + 2])
	var choker := _patch_mesh(ck_verts, ck_idx, Color(0.04, 0.04, 0.05))
	choker.name = "ChokerPreto"; add_child(choker)
	_front_outline["choker"] = choker
	# Peitos: curva inferior desenhada + contorno da areola.
	for sx in [-1.0, 1.0]:
		var pts: Array = []
		for k in 33:
			var a := PI + PI * float(k) / 32.0 # meia elipse inferior
			var x := cos(a) * 0.067
			var y := sin(a) * 0.054 - 0.002
			var z := -0.030 + 0.028 * absf(sin(a)) - 0.020 * absf(cos(a))
			pts.append(Vector3(x, y, z))
		var under := _outline_curve3d(pts, 0.0017, Color(0.50, 0.32, 0.32)) # 0.0.5cj curva inferior peito ref blow
		under.name = "OutlinePeito"; add_child(under)
		_front_outline["breast_%d" % int(sx)] = under
		# malha48: areola assada na fonte (COLOR_0), outline desenhado removido
	# Dedos: cilindro fino entre juntas, deslocado p/ o dorso.
	var finger_mat := _patch_mat(Color(0.60, 0.42, 0.38))
	for side in ["L", "R"]:
		for finger in ["f_index", "f_middle", "f_ring", "f_pinky"]:
			for seg in 2:
				var cyl := MeshInstance3D.new()
				var cm := CylinderMesh.new()
				cm.top_radius = 0.0006; cm.bottom_radius = 0.0006; cm.height = 1.0
				cm.radial_segments = 6
				cyl.mesh = cm; cyl.material_override = finger_mat
				cyl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				cyl.name = "OutlineDedo"; cyl.visible = seg == 0; add_child(cyl)
				_front_outline["finger_%s_%s_%d" % [side, finger, seg]] = cyl

	# malha34: olho/sobrancelha/nariz sao primitivas do GLB.

func _update_front_outline() -> void:
	if _skeleton == null:
		return
	if _front_outline.is_empty():
		_build_front_outline()
	_skeleton.force_update_all_bone_transforms()
	var sh_l := _bone_world(_skeleton, "DEF-shoulder.L")
	var sh_r := _bone_world(_skeleton, "DEF-shoulder.R")
	var chest := _bone_world(_skeleton, "DEF-spine.004")
	var waist := _bone_world(_skeleton, "DEF-spine.002")
	if sh_l == Vector3.ZERO or chest == Vector3.ZERO:
		return
	var lateral := (sh_l - sh_r).normalized()
	var up0 := (chest - waist).normalized()
	var front := lateral.cross(up0).normalized()
	var upv := front.cross(lateral).normalized()
	var body_basis := Basis(lateral, upv, front).orthonormalized()
	var unclothed := not _clothes_on
	# Boca no frame da cabeca. opening-perf4-2026-12-28: com
	# boca_fonte na malha o outline de boca nunca aparece; nao
	# buscar os ossos do labio/bochecha todo frame.
	var has_boca_fonte := _model != null and _model.find_child("boca_fonte", true, false) != null
	var mouth_on := (not has_boca_fonte) and _pose_id != "blow" and _pose_id != "blow_grossa"
	var lip_t := Vector3.ZERO
	var lip_b := Vector3.ZERO
	var cheek_l := Vector3.ZERO
	var cheek_r := Vector3.ZERO
	var head_top := Vector3.ZERO
	if mouth_on:
		lip_t = (_bone_world(_skeleton, "lip.T.L.001") + _bone_world(_skeleton, "lip.T.R.001")) * 0.5
		lip_b = (_bone_world(_skeleton, "lip.B.L.001") + _bone_world(_skeleton, "lip.B.R.001")) * 0.5
		cheek_l = _bone_world(_skeleton, "DEF-cheek.B.L")
		cheek_r = _bone_world(_skeleton, "DEF-cheek.B.R")
		head_top = _bone_world(_skeleton, "DEF-spine.006")
	for key in ["mouth", "mouth_lower"]:
		var node := _front_outline[key] as Node3D
		node.visible = mouth_on and lip_t != Vector3.ZERO
		if node.visible:
			var hlat := (cheek_l - cheek_r).normalized()
			var hup0 := (head_top - lip_b).normalized()
			var hfront := hlat.cross(hup0).normalized()
			var hup := hfront.cross(hlat).normalized()
			node.global_transform = Transform3D(Basis(hlat, hup, hfront).orthonormalized(),
				(lip_t + lip_b) * 0.5 + hfront * 0.024)

	# Clavicula no frame do tronco. Na blow a altura atual le
	# saboneteira abaixo do choker; na frontal em pe a mesma altura
	# cai sob o queixo e duplica o choker, entao fora da blow o
	# arco desce 26 mm e recua 10 mm (variantes y34/y18/y8 lidas).
	var clav_offset := Vector3.ZERO
	if _pose_id not in ["blow", "blow_grossa"]:
		clav_offset = upv * -0.026 + front * -0.010
	for sx in [-1, 1]:
		var clav := _front_outline["clav_%d" % sx] as Node3D
		clav.visible = unclothed
		var cova := _front_outline["cova_%d" % sx] as Node3D
		cova.visible = unclothed
		if unclothed:
			clav.global_transform = Transform3D(body_basis, chest + clav_offset)
			cova.global_transform = Transform3D(body_basis, chest + clav_offset)
	# Choker preto continuo no eixo do pescoco (spine.005 -> .006)
	# em todas as poses: o body_006 clothes.007 original lia como
	# colar amarelo pontilhado na clavicula fora da blow. Na blow a
	# altura ja julgada fica; nas demais a banda desce um pouco e
	# le reta na frontal, sem efeito gravata-borboleta sob o queixo.
	var choker := _front_outline["choker"] as Node3D
	var neck := _bone_world(_skeleton, "DEF-spine.005")
	var head := _bone_world(_skeleton, "DEF-spine.006")
	choker.visible = neck != Vector3.ZERO and head != Vector3.ZERO
	if choker.visible:
		var naxis := (head - neck).normalized()
		var nfront := lateral.cross(naxis).normalized()
		var nlat := naxis.cross(nfront).normalized()
		var neck_lerp := 0.08 if _pose_id in ["blow", "blow_grossa"] else -0.25
		choker.global_transform = Transform3D(Basis(nlat, naxis, nfront).orthonormalized(),
			neck.lerp(head, neck_lerp) + nfront * 0.018) # malha55 choker encostado
	# Peitos ancorados no osso do bico (breast.*.002), frame do tronco.
	for sx in [-1, 1]:
		var side := "L" if sx > 0 else "R"
		var node := _front_outline["breast_%d" % sx] as Node3D
		node.visible = false
		if unclothed:
			var nip := _bone_world(_skeleton, "breast.%s.004" % side)
			node.visible = nip != Vector3.ZERO
			if node.visible:
				node.global_transform = Transform3D(body_basis, nip + front * 0.072) # 0.0.5cj curva na superficie
	# Dedos: dorso p/ tras nas poses de costas, p/ frente nas demais.
	var dorsal := -front if _pose_id in ["opening", "ass", "amazon", "ride"] else front
	for side in ["L", "R"]:
		for finger in ["f_index", "f_middle", "f_ring", "f_pinky"]:
			# opening-perf4: seg 1 nasce oculto e nunca aparece;
			# nao buscar osso nem montar chave pra ele todo frame.
			for seg in 1:
				var a := _bone_world(_skeleton, "DEF-%s.0%d.%s" % [finger, seg + 1, side])
				var b := _bone_world(_skeleton, "DEF-%s.0%d.%s" % [finger, seg + 2, side])
				var cyl := _front_outline["finger_%s_%s_%d" % [side, finger, seg]] as Node3D
				cyl.visible = a != Vector3.ZERO and b != Vector3.ZERO
				if not cyl.visible:
					continue
				var dir := b - a
				var len := dir.length()
				var yaxis := dir.normalized()
				var xaxis := yaxis.cross(dorsal)
				if xaxis.length() < 0.2:
					xaxis = yaxis.cross(lateral)
				xaxis = xaxis.normalized()
				var zaxis := xaxis.cross(yaxis).normalized()
				cyl.global_transform = Transform3D(
					Basis(xaxis, yaxis * len * 0.35, zaxis),
					a + dir * 0.18 + dorsal * 0.020)

## opening-perf2-2026-12-28: lineart/outline so na chamada final do
## frame (controles, apos o drive): a do drive era sobrescrita no
## mesmo quadro antes do render e custava ~0,17 ms/frame (proxy).
func _apply_opening_amount(t: float, overlays := true) -> void:
	if _opening_meshes.is_empty():
		return
	# Jogador no comando apos pegar uma banda (min(L,R) apos faixa
	# morta); senao o ciclo dela na pose opening; senao fechada.
	var amt := 0.0
	if _controles != null and _controles.opening_manual:
		amt = _controles.opening_morph()
	elif _pose != null and _pose.has_method("opening_amount"):
		amt = clampf(float(_pose.opening_amount(t)), 0.0, 1.0)
	# 0.0.5: abertura e fisica (bandas partem pelo contato/controle,
	# mola-amortecedor), nao morph congelado na fase autorada.
	if _contact_phys != null and (_pose_id == "opening" \
			or (_controles != null and _controles.opening_manual)):
		var phys_open := minf(_contact_phys.value("buttock_l"),
			_contact_phys.value("buttock_r"))
		# posespace2026-12-23: fisica soma ao ciclo dela, nao zera
		# (amt 0 no pico = sulco fechado + desenho pendurado).
		amt = maxf(amt, clampf((phys_open - Controles02.OPENING_DEAD_BAND) \
			/ (1.0 - Controles02.OPENING_DEAD_BAND), 0.0, 1.0))
	_opening_amt = amt
	for entry in _opening_meshes:
		(entry[0] as MeshInstance3D).set_blend_shape_value(int(entry[1]), amt)
	# nadega-fonte-morph2026-12-23: peso do morph da fonte por pose
	# (massa assimetrica centro baixo; x travado, frente/tras
	# preservadas). Resto 0: base/opening/ride/ass/titjob/blow
	# intactos. Contato/abertura seguem fisica runtime.
	var massa_w := 1.0 if _pose_id == "cum" else (0.72 if _pose_id == "amazon" else 0.0)
	for entry in _nadega_massa_meshes:
		(entry[0] as MeshInstance3D).set_blend_shape_value(int(entry[1]), massa_w)
	if overlays:
		_update_patch_lineart()
		_update_front_outline()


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
			# assimetrica2026-12-23 opening: bandas partem pelas maos, fisica por lado L/R (roll sinal medido, _l/_r espelhado ja no controles)
			_skeleton.set_bone_pose_rotation(ass_idx,
				fr["rot"] * Quaternion(Vector3.UP, _controles.buttock_roll(side, _phys_value("buttock_" + side, float(_controles.buttock[side]["value"])) if (_controles.opening_manual or _pose_id == "opening") else float(_controles.buttock[side]["value"]), 1.9 if _pose_id == "opening" else 1.0))
				* Quaternion(Vector3.RIGHT, 0.085 * _phys_value("buttock_jiggle", 0.0))) # 0.0.5cx balanco fisico gira a banda, nao so escala
			# 0.0.5as corretivo flexao sandbox: delta so profundidade na fonte (X travado, frente/tras preservadas); escala do osso so jiggle fisico
			var bjig := (1.0 if _pose_id in ["ride", "ass", "amazon", "titjob"] else 1.0) * (1.0 + 0.070 * _phys_value("buttock_jiggle", 0.0))
			_skeleton.set_bone_pose_scale(ass_idx, (fr["scale"] as Vector3) * Vector3(1.0 / sqrt(bjig), bjig, 1.0 / sqrt(bjig)))
		var br_idx := _skeleton.find_bone("DEF-breast" + sfx)
		if br_idx >= 0:
			var bfr := _frame_bone("DEF-breast" + sfx, offsets)
			_skeleton.set_bone_pose_rotation(br_idx,
				bfr["rot"] * Quaternion(Vector3.UP, _controles.breast_turn(side, _phys_value("breast_" + side, float(_controles.breast[side]["value"]))))
				* Quaternion(Vector3.RIGHT, 0.160 * _phys_value("breast_jiggle", 0.0))) # 0.0.5cj balanco fisico gira, nao so escala
			var dent := 1.0 - 0.12 * _phys_value("hand_mass", 0.0) * _phys_value("breast_" + side, 0.0) # 0.0.5f mao-massa denta
			var jig := 1.0 + 0.080 * _phys_value("breast_jiggle", 0.0) # 0.0.5h balanco fisico, volume conserva
			_skeleton.set_bone_pose_scale(br_idx,
				(bfr["scale"] as Vector3) * _controles.breast_scale(side, _phys_value("breast_" + side, float(_controles.breast[side]["value"]))) * Vector3((1.0 + (1.0 - dent) * 0.5) / sqrt(jig), dent * jig, (1.0 + (1.0 - dent) * 0.5) / sqrt(jig)))
		var arm_idx := _skeleton.find_bone("DEF-upper_arm" + sfx)
		if arm_idx >= 0:
			var afr := _frame_bone("DEF-upper_arm" + sfx, offsets)
			if _pose_id == "amazon":
				# 0.0.5dl/do apoio amazon assimetrico (R-0.78) + settle fisico support/arm_jiggle; garra distante longe do rosto, mao proxima nao afunda
				_skeleton.set_bone_pose_rotation(arm_idx, afr["rot"] * Quaternion(Vector3.RIGHT, (-0.60 if sfx == ".L" else -0.92) - 0.055 * _phys_value("support", 0.0) - 0.028 * _phys_value("arm_jiggle", 0.0)))
			elif _pose_id == "titjob":
				# 0.0.5dm/dn bracos dela descem do rosto pros seios/peca assimetricos (L-0.30/R-0.48, maos em concha sob os seios, areolas visiveis), settle support
				_skeleton.set_bone_pose_rotation(arm_idx, afr["rot"] * Quaternion(Vector3.RIGHT, (-0.30 if sfx == ".L" else -0.48) - 0.095 * _phys_value("support", 0.0))) # 0.0.5ec settle fisico apoio titjob mais presente
			elif _pose_id == "ride":
				_skeleton.set_bone_pose_rotation(arm_idx, afr["rot"] * Quaternion(Vector3.RIGHT, -0.22 - 0.055 * _phys_value("support", 0.0)) * Quaternion(Vector3.BACK, (0.18 if sfx == ".L" else -0.18))) # 0.0.5dx bracos ride descem/abrem pro apoio
			var ajig := 1.0 + 0.015 * _phys_value("arm_jiggle", 0.0) # 0.0.5bl massa do braco fisica, volume conserva
			_skeleton.set_bone_pose_scale(arm_idx, (afr["scale"] as Vector3) * Vector3(ajig, 1.0, 1.0 / ajig))
		var thigh_idx := _skeleton.find_bone("DEF-thigh" + sfx)
		if thigh_idx >= 0:
			var tfr := _frame_bone("DEF-thigh" + sfx, offsets)
			var tjig := 1.0 + 0.040 * _phys_value("thigh_jiggle", 0.0) # 0.0.5cy coxa macia fisica mais presente # 0.0.5l massa da coxa fisica, comprimento/apoio intactos
			_skeleton.set_bone_pose_scale(thigh_idx, (tfr["scale"] as Vector3) * Vector3(tjig, 1.0, 1.0 / tjig))
		var fore_idx := _skeleton.find_bone("DEF-forearm" + sfx)
		if fore_idx >= 0:
			var ffr := _frame_bone("DEF-forearm" + sfx, offsets)
			if _pose_id == "amazon":
				_skeleton.set_bone_pose_rotation(fore_idx, ffr["rot"] * Quaternion(Vector3.RIGHT, (-0.34 if sfx == ".L" else -0.58) - 0.032 * _phys_value("support", 0.0)))
			elif _pose_id == "titjob":
				_skeleton.set_bone_pose_rotation(fore_idx, ffr["rot"] * Quaternion(Vector3.RIGHT, (-0.16 if sfx == ".L" else -0.29) - 0.035 * _phys_value("support", 0.0))) # 0.0.5dq antebraco titjob assenta nos seios
			elif _pose_id == "ride":
				_skeleton.set_bone_pose_rotation(fore_idx, ffr["rot"] * Quaternion(Vector3.RIGHT, -0.14 - 0.032 * _phys_value("support", 0.0)) * Quaternion(Vector3.BACK, (0.12 if sfx == ".L" else -0.12))) # 0.0.5dx antebraco ride pro apoio
			var fjig := 1.0 + 0.012 * _phys_value("forearm_jiggle", 0.0) # 0.0.5bn massa do antebraco fisica, volume conserva
			_skeleton.set_bone_pose_scale(fore_idx, (ffr["scale"] as Vector3) * Vector3(fjig, 1.0, 1.0 / fjig))
		var sh_idx := _skeleton.find_bone("DEF-shoulder" + sfx)
		if sh_idx >= 0:
			var sfr := _frame_bone("DEF-shoulder" + sfx, offsets)
			var sjig := 1.0 + 0.010 * _phys_value("shoulder_jiggle", 0.0) # 0.0.5bo massa do ombro fisica, volume conserva
			_skeleton.set_bone_pose_scale(sh_idx, (sfr["scale"] as Vector3) * Vector3(sjig, 1.0, 1.0 / sjig))
		var calf_idx := _skeleton.find_bone("DEF-shin" + sfx)
		if calf_idx >= 0:
			var cfr := _frame_bone("DEF-shin" + sfx, offsets)
			var cjig := 1.0 + 0.014 * _phys_value("calf_jiggle", 0.0) # 0.0.5bm massa da panturrilha fisica, volume conserva
			_skeleton.set_bone_pose_scale(calf_idx, (cfr["scale"] as Vector3) * Vector3(cjig, 1.0, 1.0 / cjig))
		var neck_idx := _skeleton.find_bone("DEF-spine.005")
		if neck_idx >= 0:
			var nfr := _frame_bone("DEF-spine.005", offsets)
			var njig := 1.0 + 0.008 * _phys_value("neck_jiggle", 0.0) # 0.0.5bp massa do pescoco fisica, volume conserva
			_skeleton.set_bone_pose_scale(neck_idx, (nfr["scale"] as Vector3) * Vector3(njig, 1.0, 1.0 / njig))
			if _pose_id == "ride":
				# 0.0.5dp cabeca dela vira p/ camera: rosto limpa das
				# barras de cabelo, rabo de cavalo legivel atras.
				_skeleton.set_bone_pose_rotation(neck_idx, nfr["rot"] * Quaternion(Vector3.UP, 0.82 + 0.03 * _phys_value("support", 0.0)) * Quaternion(Vector3.RIGHT, -0.08)) # 0.0.5ee rosto ride 3/4 com settle fisico, olho fora das barras
			elif _pose_id == "amazon":
				# 0.0.5du cabeca dela amazon vira p/ camera: rosto limpa
				# das barras de cabelo como na ride.
				_skeleton.set_bone_pose_rotation(neck_idx, nfr["rot"] * Quaternion(Vector3.UP, 0.20 + 0.03 * _phys_value("support", 0.0)) * Quaternion(Vector3.RIGHT, -0.05 - 0.03 * _phys_value("support", 0.0))) # 0.0.5es rosto amazon levanta, sem afundar nos seios 3/4 com settle fisico
				# 0.0.5dv settle fisico pescoco amazon
		var hip_idx := _skeleton.find_bone("DEF-spine")
		if hip_idx >= 0:
			var hfr := _frame_bone("DEF-spine", offsets)
			var hjig := 1.0 + 0.010 * _phys_value("hip_jiggle", 0.0) # 0.0.5bq massa do quadril fisica, volume conserva
			_skeleton.set_bone_pose_scale(hip_idx, (hfr["scale"] as Vector3) * Vector3(hjig, 1.0, 1.0 / hjig))
		var trunk_idx := _skeleton.find_bone("DEF-spine.002")
		if trunk_idx >= 0:
			var trfr := _frame_bone("DEF-spine.002", offsets)
			var trjig := 1.0 + 0.008 * _phys_value("trunk_jiggle", 0.0) # 0.0.5ch massa do tronco fisica, volume conserva
			_skeleton.set_bone_pose_scale(trunk_idx, (trfr["scale"] as Vector3) * Vector3(trjig, 1.0, 1.0 / trjig))
		var hand_idx := _skeleton.find_bone("DEF-hand" + sfx)
		if hand_idx >= 0:
			var hfr2 := _frame_bone("DEF-hand" + sfx, offsets)
			var hjig2 := 1.0 + 0.008 * _phys_value("hand_jiggle", 0.0) # 0.0.5bw massa da mao fisica, volume conserva
			_skeleton.set_bone_pose_scale(hand_idx, (hfr2["scale"] as Vector3) * Vector3(hjig2, 1.0, 1.0 / hjig2))
			if _pose_id == "titjob":
				# 0.0.5dt pulso titjob em concha sob os seios, dedos menos fragmentados
				_skeleton.set_bone_pose_rotation(hand_idx, hfr2["rot"] * Quaternion(Vector3.RIGHT, -0.15 - 0.058 * _phys_value("support", 0.0)) * Quaternion(Vector3.BACK, (0.22 if sfx == ".L" else -0.22) + 0.03 * _phys_value("support", 0.0))) # 0.0.5dv palma titjob assenta sob o seio
			elif _pose_id == "amazon":
				# 0.0.5dp pulso amazon: mao achata na coxa, menos garra.
				_skeleton.set_bone_pose_rotation(hand_idx, hfr2["rot"] * Quaternion(Vector3.RIGHT, (-0.80 if sfx == ".L" else -0.50) - 0.09 * _phys_value("support", 0.0)) * Quaternion(Vector3.BACK, (0.30 if sfx == ".L" else -0.18) + 0.05 * _phys_value("support", 0.0))) # 0.0.5ef palma amazon assenta no apoio
				# 0.0.5dv palma amazon assenta no apoio
		var foot_idx := _skeleton.find_bone("DEF-foot" + sfx)
		if foot_idx >= 0:
			var ffr2 := _frame_bone("DEF-foot" + sfx, offsets)
			var fjig2 := 1.0 + 0.006 * _phys_value("foot_jiggle", 0.0)
			# 0.0.5ci massa do pe fisica, volume conserva, apoio intacto
			_skeleton.set_bone_pose_scale(foot_idx, (ffr2["scale"] as Vector3) * Vector3(fjig2, 1.0, 1.0 / fjig2))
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
					* Quaternion(Vector3.RIGHT, (curl + 0.35 * _phys_value("hand_mass", 0.0)) * seg_factor)) # 0.0.5c mao-massa: dedos fecham pela pressao fisica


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
	_apply_opening_amount(_time, _controles == null)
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


## Declaracoes para o parser. O corpo real esta em pose_stage_camera.gd.
func _frame_camera() -> void:
	pass


func _update_n2_camera() -> void:
	pass


func _update_camera() -> void:
	pass


func _zoom_by(factor: float) -> void:
	pass


func _on_zoom_in_pressed() -> void:
	pass


func _on_zoom_out_pressed() -> void:
	pass


func _on_lock_pressed() -> void:
	pass



## Botão "Animação": liga/desliga o movimento da pose (o tempo congela
## e a personagem fica parada no quadro atual quando desligado).
func _on_anim_pressed() -> void:
	_motion_on = not _motion_on
	if _motion_on and _blow_entry_hold:
		_blow_entry_hold = false
		_blow_entry_ramp = 0.0
		_time = 0.0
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
		var diam := float(g["diameter_factor"]) # Lucas 2026-12-27: peca tamanho original, sem escala oral x0,87
		# Lucas 2026-12-16: peca da blow um pouco menos comprida,
		# como nas referencias (d9988248/V10 hurry up: haste visivel
		# ~1,2x a altura do rosto). So comprimento, so oral: -10%,
		# diametro/mira/profundidade/mecanismo intactos.
		var len_f := float(g["length_factor"]) # Lucas 2026-12-27: sem escala oral x0,77; limite e de entrada (110 mm)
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
		for spec in [["DEF-Bone.002", 1.0], ["DEF-Bone.001", 1.0]]: # Lucas 2026-12-27: glande tamanho original, sem afinamento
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
	if canal == "garganta" and _is_blow_pose():
		# Curva gelatinosa oral e por vertice (_blow_curve_piece):
		# dobrar osso com escala nao-uniforme do pai gerava shear
		# (ponta +33 mm lateral a 80 graus, medido 2026-12-22).
		return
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
		# Em blow_grossa DEF-Bone.002 fica fora da boca (~120 mm antes de lip_c);
		# dobrar 16deg nele jogava a haste -36 mm abaixo dos labios (varando o queixo).
		# Dobrar suavemente na porcao inserida (DEF-Bone.001) mantem a haste
		# centrada em lip_c e curva so a ponta na garganta.
		var _bend_use_env := OS.get_environment("BEND_USE")
		var _bend_use := float(_bend_use_env) if _bend_use_env != "" else 1.0 # 0.0.5ii dobra total gelatinosa
		var use_deg := bend_deg * _bend_use if _pose_id == "blow_grossa" else bend_deg
		var _bend_mid_env := OS.get_environment("BEND_MID")
		var _bend_mid := float(_bend_mid_env) if _bend_mid_env != "" else 0.45 # 0.0.5ii distribuida meio+ponta
		if _pose_id == "blow_grossa" and _bend_mid > 0.001:
			# Dobra gelatinosa distribuida: meio da haste gira uma
			# fracao e a ponta completa, sem vinco num osso so.
			var mid_idx := _penis_skeleton.find_bone("DEF-Bone.002")
			var mid_parent := _penis_skeleton.find_bone("DEF-Bone")
			if mid_idx >= 0 and mid_parent >= 0:
				var gseg1 := (gb1 - gb0).normalized()
				var mid_deg := use_deg * _bend_mid
				var desired_m := (Basis(gside, -deg_to_rad(mid_deg)) * gseg1).normalized()
				var qd_m := Quaternion(gseg1, desired_m)
				var parent_m := _penis_skeleton.get_bone_global_pose(mid_parent).basis.orthonormalized()
				var rest_m := _penis_skeleton.get_bone_rest(mid_idx).basis.orthonormalized()
				var frame_m := parent_m * rest_m
				var q_local_m := Quaternion(frame_m.inverse() * Basis(qd_m) * frame_m)
				_penis_skeleton.set_bone_pose_rotation(mid_idx, q_local_m * base_rot)
				gb1 = _piece_bone_world("DEF-Bone.002")
				gb2 = _piece_bone_world("DEF-Bone.001")
				gseg2 = (gb2 - gb1).normalized()
				use_deg = use_deg * (1.0 - _bend_mid)
		var bend_idx := _penis_skeleton.find_bone("DEF-Bone.001") if _pose_id == "blow_grossa" else _piece_bend_idx
		var parent_idx := _penis_skeleton.find_bone("DEF-Bone.002") if _pose_id == "blow_grossa" else _penis_skeleton.find_bone("DEF-Bone")
		if bend_idx < 0 or parent_idx < 0:
			return
		var desired_g := (Basis(gside, -deg_to_rad(use_deg)) * gseg2).normalized()
		var gqd := Quaternion(gseg2, desired_g)
		var gparent := _penis_skeleton.get_bone_global_pose(parent_idx).basis.orthonormalized()
		var grest := _penis_skeleton.get_bone_rest(bend_idx).basis.orthonormalized()
		var gframe := gparent * grest
		var gq_local := Quaternion(gframe.inverse() * Basis(gqd) * gframe)
		var base_tip := _penis_base_pose.get("DEF-Bone.001", {}).get("rot", Quaternion.IDENTITY) as Quaternion if _pose_id == "blow_grossa" else base_rot
		_penis_skeleton.set_bone_pose_rotation(bend_idx, gq_local * base_tip)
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
	if has_meta("bend_umix") or BEND_U_MIX.has(_pose_id):
		var pelvis_i := _skeleton.find_bone("DEF-spine")
		var waist_i := _skeleton.find_bone("DEF-spine.002")
		if pelvis_i >= 0 and waist_i >= 0:
			var pelvis_w: Vector3 = (_skeleton.global_transform * _skeleton.get_bone_global_pose(pelvis_i)).origin
			var waist_w: Vector3 = (_skeleton.global_transform * _skeleton.get_bone_global_pose(waist_i)).origin
			var body_up := (waist_w - pelvis_w).normalized()
			if body_up.length() > 0.5:
				desired = axis.slerp(body_up, float(get_meta("bend_umix")) if has_meta("bend_umix") else float(BEND_U_MIX[_pose_id])).normalized()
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
		_update_contact_physics(delta) ## titjob/base: contato sem canal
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
	var tip_full := _dyn_pivot + _dyn_rot * (_piece_tip_w + _pair_follow + _pair_axial_yield + sep_piece + _aim_corr.basis * _piece_track_offset + _piece_axis_base * _piece_depth - _dyn_pivot) if _dyn_pivot != Vector3.ZERO else _piece_tip_w + _pair_follow + _pair_axial_yield + sep_piece + _aim_corr.basis * _piece_track_offset + _piece_axis * _piece_depth
	var root_pt := _piece_root_w + _pair_follow + _pair_axial_yield + sep_piece + _aim_corr.basis * _piece_track_offset
	var tip_w := root_pt + (tip_full - root_pt) * len_f
	var ins := InternalAnatomy.insertion(canal, _skeleton, tip_w)
	var skin_tw := _canal_skin_target(canal)
	if canal == "garganta" and _is_blow_pose() and not skin_tw.is_empty():
		# Medida no eixo de contato que o tubo agora segue (centrado
		# na peca, curvando p/ baixo), nao no eixo inclinado da pele
		# autorada: entrada = centro dos labios + 12 mm, eixo quase
		# horizontal (mesma mira de _update_blow_aim), ponta real
		# curvada inserida. Antes: profundidade 25,7 mm e lateral
		# 23,3 mm no maximo, contra 66 mm alem dos labios.
		var caxis: Vector3 = skin_tw["axis"]
		caxis.y = 0.02 # 0.0.5bz eixo contato alto: massa marrom sob mandibula menor
		caxis = caxis.normalized()
		var up_c := caxis.cross(Vector3.UP).cross(caxis).normalized()
		var entry_c: Vector3 = skin_tw["entry"]
		var mouth_entry := _blow_mouth_entry(caxis)
		if mouth_entry != Vector3.ZERO:
			entry_c = mouth_entry
		var raw_c := (tip_w - entry_c).dot(caxis)
		_mouth_signed_dist_m = -raw_c
		_mouth_lateral_m = ((tip_w - entry_c) - caxis * raw_c).length()
		var depth_c := clampf(raw_c, 0.0,
			float(InternalAnatomy.CANALS[canal]["length"]))
		var tip_curved := tip_w - up_c * _garganta_drop(depth_c)
		var path_c := entry_c + caxis * depth_c - up_c * _garganta_drop(depth_c)
		ins = {"depth": depth_c, "lateral": tip_curved.distance_to(path_c),
			"entry": entry_c, "axis": caxis}
	elif not skin_tw.is_empty():
		var rel: Vector3 = tip_w - (skin_tw["entry"] as Vector3)
		var ax: Vector3 = skin_tw["axis"]
		var along := rel.dot(ax)
		if canal == "garganta":
			_mouth_signed_dist_m = -along
			_mouth_lateral_m = (rel - ax * along).length()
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
	if canal == "vaginal" and _model != null:
		# Parede cede/abraca a haste posada (canal_wall.gd): fade pela
		# profundidade inserida; opening sem peca inserida nao deforma.
		if _canal_wall == null:
			_canal_wall = CanalWallScript.new()
			_canal_wall.setup(_model, _skeleton, self)
		# Guarda lateral: amazon/ass com o par fora do furo (lateral
		# grande) nao arrastam a parede para fora da pelve.
		var wall_strength := clampf((depth - 0.020) / 0.040, 0.0, 1.0) \
			* clampf((0.045 - float(ins["lateral"])) / 0.020, 0.0, 1.0)
		if OS.get_environment("CANAL_WALL") == "0":
			wall_strength = 0.0 # sonda esconder bloco rosa amazon
		_canal_wall.update(_skeleton, [_piece_bone_world("DEF-Bone"),
			_piece_bone_world("DEF-Bone.002"),
			_piece_bone_world("DEF-Bone.001")], wall_strength,
			ins.get("entry", Vector3.ZERO),
			ins.get("axis", Vector3.ZERO))
	if not _xray_ghost_mats.is_empty() and canal == "garganta":
		for gmat in _xray_ghost_mats:
			gmat.set_shader_parameter("entry", ins.get("entry", Vector3.ZERO))
			gmat.set_shader_parameter("axis", ins.get("axis", _piece_axis))
	if canal == "garganta" and _is_blow_pose():
		_update_saliva_shell(delta, depth, ins)
	if not _piece_clip_mats.is_empty():
		# Plano da boca do contato: alem dele a peca esta dentro
		# da garganta e some da visao comum (Lucas 2026-12-26).
		var _cm_env := OS.get_environment("PIECE_CLIP_MM")
		var _cm := (float(_cm_env) if _cm_env != "" else 0.0) / 1000.0
		for cmat in _piece_clip_mats:
			cmat.set_shader_parameter("clip_entry",
				ins.get("entry", Vector3.ZERO))
			cmat.set_shader_parameter("clip_axis",
				(ins.get("axis", _piece_axis) as Vector3).normalized())
			cmat.set_shader_parameter("clip_margin", _cm)
			cmat.set_shader_parameter("clip_enabled",
				1.0 if canal == "garganta" else 0.0)
	_update_contact_physics(delta)


## 0.0.5: passo do sistema fisico de contato. Alvos vem do contato
## medido (canal, controles, velocidade do corpo); saidas dirigem
## boca/bochecha/lingua/saliva/palpebra/nadega/seio/mao na aplicacao.
func _update_contact_physics(delta: float) -> void:
	if _contact_phys == null:
		_contact_phys = ContactPhysics.new()
	var canal := String(_canal_state.get("canal", ""))
	var depth := float(_canal_state.get("depth", 0.0))
	var signed_speed := (depth - _phys_prev_depth) / maxf(delta, 1e-4) if delta > 0.0 else 0.0
	_phys_prev_depth = depth
	var pelvis := _bone_world(_skeleton, "DEF-spine") if _skeleton != null else Vector3.ZERO
	if pelvis != Vector3.ZERO and _phys_body_prev != Vector3.ZERO and delta > 0.0:
		_phys_body_speed = lerpf(_phys_body_speed,
			(pelvis - _phys_body_prev).length() / delta, 0.25)
	if pelvis != Vector3.ZERO:
		_phys_body_prev = pelvis
	var authored_open := 0.0
	if _pose != null and _pose.has_method("opening_amount"):
		authored_open = clampf(float(_pose.opening_amount(_time)), 0.0, 1.0)
	if delta > 0.0 and canal == "garganta":
		var closing_raw := -(_mouth_signed_dist_m - _mouth_prev_dist_m) \
			/ maxf(delta, 1e-4)
		_mouth_closing_mps = lerpf(_mouth_closing_mps,
			clampf(closing_raw, -0.6, 0.6), 0.25)
	_mouth_prev_dist_m = _mouth_signed_dist_m
	var inp := {
		"pose_id": _pose_id, "canal": canal, "depth_m": depth,
		# ANTICIP_V22 (principio HyperDeep, sem copiar codigo/assets):
		# antes do contato a secao medida no plano e parcial (17,5mm
		# a 12,7mm da boca) e a abertura antecipatoria saia pela
		# metade; a grossura que vai passar e a da peca original.
		# Inserido, manda a secao medida (squeeze do anel).
		"shaft_r_m": (maxf(_mouth_shaft_r_m, InternalAnatomy.PIECE_SHAFT_RADIUS) if depth <= 0.0 and OS.get_environment("ANTICIP_V22") != "0" else _mouth_shaft_r_m) if canal == "garganta" and _mouth_shaft_r_m > 0.005 else InternalAnatomy.PIECE_SHAFT_RADIUS,
		# Lateral da ponta funda e dobra da garganta, nao
		# desalinhamento: gating usa a lateral so antes do contato.
		"lateral_m": _mouth_lateral_m if canal == "garganta" \
			and depth <= 0.0 else float(_canal_state.get("lateral", 0.0)),
		"signed_dist_m": _mouth_signed_dist_m,
		"approach_speed_mps": _mouth_closing_mps,
		"mouth_was_open": _contact_phys.value("mouth_open") > 0.25,
		"gap_p10_mm": _seal_gap_p10_mm,
		"speed_mps": clampf(signed_speed, -0.6, 0.6),
		"lubrication": float(_canal_state.get("lubrication", 0.15)),
		"friction": float(_canal_state.get("friction", 0.0)),
		"buttock_l": maxf(authored_open, float(_controles.buttock["l"]["value"])) if _controles != null else authored_open,
		"buttock_r": maxf(authored_open, float(_controles.buttock["r"]["value"])) if _controles != null else authored_open,
		"breast_l": float(_controles.breast["l"]["value"]) if _controles != null else 0.0,
		"breast_r": float(_controles.breast["r"]["value"]) if _controles != null else 0.0,
		"body_speed_mps": _phys_body_speed,
		"support": 0.9 if _pose_id in ["ride", "titjob", "amazon", "ass"] else 1.0, # 0.0.5f apoio cadeira/chao medido por pose
		"fluid_amount": float(_pose.fluid_amount(_pose.frame_for_time(_time))) if _pose != null and _pose.has_method("fluid_amount") and _pose.has_method("frame_for_time") else 0.0,
	}
	var targets := ContactPhysics.targets_from_contact(inp)
	_mouth_sensor = {
		"aperture_mm": float(targets.get("_mouth_aperture_mm", 0.0)),
		"prox": float(targets.get("_mouth_prox", 0.0)),
		"ttc_s": float(targets.get("_mouth_ttc_s", 99.0)),
		"signed_dist_mm": float(targets.get("_mouth_signed_dist_mm", 0.0)),
		"closing_mps": _mouth_closing_mps,
		"gap_p10_mm": _seal_gap_p10_mm,
	}
	_contact_phys.step(maxf(delta, 1.0 / 240.0), targets)
	# Palpebra por reacao fisica: semicerrada pelo estimulo, teto
	# no canal (olho grande/visivel nunca apaga). Franja nao cobre:
	# forma da franja e malha, reacao e fisica.
	if _skeleton != null:
		var lid: float = _contact_phys.value("eyelid")
		# migra-v43 (HyperDeep): olho fecha so no fundo do curso.
		# migra-v54: a inversao do osso p/ -0,2 na funda lascava
		# o olho (iris em boto marrom, esclera em lascas na folha);
		# 0/-0,08 idem. Sem inversao o morph semicerrado fecha
		# limpo na funda e media/retirada nao mudam.
		# LID_ROT_DEEP=-0.2 volta a inversao da v43.
		var _lid_deep := float(OS.get_environment("LID_ROT_DEEP")) if OS.get_environment("LID_ROT_DEEP") != "" else 0.16
		var lid_rot := float(OS.get_environment("LID_ROT")) if OS.get_environment("LID_ROT") != "" else lerpf(0.16, _lid_deep, smoothstep(0.090, 0.110, float(_canal_state.get("depth", 0.0)))) if _pose_id == "blow_grossa" else 0.16
		for bn in ["DEF-lid.T.L", "DEF-lid.T.R"]:
			var li := _skeleton.find_bone(bn)
			if li >= 0:
				var q := _skeleton.get_bone_pose_rotation(li)
				_skeleton.set_bone_pose_rotation(li,
					q * Quaternion(Vector3.RIGHT, -lid_rot * lid))


	# 0.0.5e reacao fisica aplicada: sobrancelha sobe e cabeca
	# arqueia pela magnitude do estimulo (comprimento+grossura),
	# nao por tempo/fase autorada. Teto pequeno, rosto intacto.
	if _skeleton != null:
		var react: float = _contact_phys.value("reaction")
		for bi in _skeleton.get_bone_count():
			var bname := _skeleton.get_bone_name(bi)
			if bname.begins_with("DEF-brow.B."):
				# Segmentos .001+ nao sao regravados pelo drive
				# (sample so reseta a raiz DEF-brow.B.L/R): somar
				# q*delta a cada quadro acumulava ~0,02 rad/frame
				# e arrastava nariz/pele em X sobre o rosto a cada
				# penetracao (Lucas 2026-12-27). Segmento aplica
				# absoluto da base capturada; raiz compoe sobre o
				# drive fresco (olhar/sobrancelha autorados).
				var delta_q := Quaternion(Vector3.RIGHT, -0.10 * react)
				if bname == "DEF-brow.B.L" or bname == "DEF-brow.B.R":
					_skeleton.set_bone_pose_rotation(bi,
						_skeleton.get_bone_pose_rotation(bi) * delta_q)
				else:
					if not _brow_seg_base.has(bname):
						_brow_seg_base[bname] = _skeleton.get_bone_pose_rotation(bi)
					_skeleton.set_bone_pose_rotation(bi,
						(_brow_seg_base[bname] as Quaternion) * delta_q)
		var hi2 := _skeleton.find_bone("DEF-spine.006")
		if hi2 >= 0:
			var hq2 := _skeleton.get_bone_pose_rotation(hi2)
			_skeleton.set_bone_pose_rotation(hi2,
				hq2 * Quaternion(Vector3.RIGHT, -0.030 * react))

	# 0.0.5c cabelo/roupa/apoio: lag secundario contra a velocidade
	# do corpo e assentamento no apoio, canais fisicos (nao pose).
	# Rotacao pequena nos ossos de cauda/ombro; teto anatomico no canal.
	# 0.0.5f apoio fisico aplicado: corpo assenta no suporte
	# (cadeira/chao) com mola do canal support + carga da
	# velocidade; sem apoio nao assenta. Blow fora (mira da boca
	# ja compensada; tronco nao gira por apoio ali).
	if _skeleton != null and _pose_id != "blow_grossa":
		var settle: float = _contact_phys.value("support") \
			* (0.014 + 0.05 * clampf(_phys_body_speed, 0.0, 0.4))
		for bn2 in ["DEF-spine.001", "DEF-spine.002"]:
			var si := _skeleton.find_bone(bn2)
			if si >= 0:
				var sq := _skeleton.get_bone_pose_rotation(si)
				_skeleton.set_bone_pose_rotation(si,
					sq * Quaternion(Vector3.RIGHT, settle))
	# 0.0.5dr apoio fisico dele: tronco assenta no suporte e massa da
	# perna oscila pela velocidade dela; base absoluta, pelve/peca intactas.
	if _male_skeleton != null and _pose_id in ["titjob", "ride", "amazon"] and not _male_phys_base.is_empty():
		var male_settle: float = _contact_phys.value("support") * (0.034 + 0.064 * clampf(_phys_body_speed, 0.0, 0.4)) # 0.0.5ed apoio dele assenta mais pela fisica
		var male_sign := -1.0 if _pose_id == "ride" else 1.0
		for bn3 in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003"]:
			var bi3 := _male_skeleton.find_bone(bn3)
			if bi3 >= 0 and _male_phys_base.has(bn3):
				_male_skeleton.set_bone_pose_rotation(bi3, (_male_phys_base[bn3]["rot"] as Quaternion) * Quaternion(Vector3.RIGHT, male_sign * male_settle))
				# 0.0.5ds massa do tronco dele respira/assenta pelo apoio
				# (volume conservado, base absoluta, pelve/peca intactas).
				var tjig: float = 1.0 + 0.022 * _contact_phys.value("support")
				var tbs: Vector3 = _male_phys_base[bn3]["scale"]
				_male_skeleton.set_bone_pose_scale(bi3, Vector3(tbs.x * tjig, tbs.y, tbs.z / tjig))
		for bn4 in ["DEF-thigh.L", "DEF-thigh.R", "DEF-shin.L", "DEF-shin.R"]:
			var bi4 := _male_skeleton.find_bone(bn4)
			if bi4 >= 0 and _male_phys_base.has(bn4):
				var chan: String = "thigh_jiggle" if bn4.contains("thigh") else "calf_jiggle"
				var mjig: float = 1.0 + 0.018 * _contact_phys.value(chan)
				var bs: Vector3 = _male_phys_base[bn4]["scale"]
				_male_skeleton.set_bone_pose_scale(bi4, Vector3(bs.x * mjig, bs.y, bs.z / mjig))
	if _skeleton != null:
		var hair_lag: float = _contact_phys.value("hair")
		var cloth_lag: float = _contact_phys.value("cloth")
		for bn in ["DEF-spine.006"]:
			var hi := _skeleton.find_bone(bn)
			if hi >= 0:
				var hq := _skeleton.get_bone_pose_rotation(hi)
				_skeleton.set_bone_pose_rotation(hi,
					hq * Quaternion(Vector3.RIGHT, 0.032 * hair_lag + 0.012 * cloth_lag))
		# 0.0.5k roupa fisica: cintura/saia atrasa contra a velocidade
		# do corpo pelo canal cloth subamortecido (motor, nao pose).
		var wi := _skeleton.find_bone("DEF-spine.002")
		if wi >= 0:
			var wq := _skeleton.get_bone_pose_rotation(wi)
			_skeleton.set_bone_pose_rotation(wi,
				wq * Quaternion(Vector3.RIGHT, 0.020 * cloth_lag))
		# 0.0.5bk barriga fisica nas outras poses: massa mole
		# assenta contra a velocidade do corpo, volume conserva,
		# apoio/comprimento intactos (motor, nao pose).
		var bjig: float = 1.0 + 0.020 * _contact_phys.value("belly_jiggle")
		var belly_i := _skeleton.find_bone("DEF-spine.001")
		if belly_i >= 0 and _pose_id != "blow_grossa":
			_skeleton.set_bone_pose_scale(belly_i,
				Vector3(1.0 / sqrt(bjig), 1.0, sqrt(bjig)))
	_refresh_blow_mouth()


func _phys_value(name: String, fallback: float) -> float:
	return _contact_phys.value(name) if _contact_phys != null else fallback


func contact_physics_state() -> Dictionary:
	return _contact_phys.state() if _contact_phys != null else {}


func mouth_sensor_state() -> Dictionary:
	return _mouth_sensor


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
## 0.0.5he triangulos escuros sobre os olhos: sombra da franja
## Mint projetada na testa (sondas: sem brow/lash/palpebra/socket/
## escalpo persistem; sem Mint somem). Cabelo nao projeta sombra.
func _disable_hair_shadow() -> void:
	if _model == null:
		return
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if String(mi.name).begins_with("hair."):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _apply_appearance_fixes() -> void:
	_tint_hand_vertex_color()
	_override_skin_hair_albedo()
	_hide_shoes()
	# malha88: amazon curl saturou (3,25 lia gaiola de dedos); volta p/ 2,35/2,50/2,20, mao 3D menos fragmentada sem copiar desenho 2D
	# nesta pose (indicador da pose base segue residual).
	# 0.0.5cx amazon/titjob: mao dela menos garra/apontando
	_curl_fingers(_skeleton, {"01": 1.10, "02": 1.35, "03": 1.15} if _pose_id == "amazon" else ({"01": 1.10, "02": 1.25, "03": 1.10} if _pose_id == "titjob" else FINGER_CURL)) # 0.0.5dl titjob mao dela relaxada/agrupada, sem gaiola/garra
	if _pose_id == "amazon":
		for seg in ["01", "02", "03"]:
			for side in ["L", "R"]:
				var tidx := _skeleton.find_bone("DEF-thumb.%s.%s" % [seg, side])
				if tidx >= 0:
					var tcur: Quaternion = _skeleton.get_bone_pose_rotation(tidx)
					_skeleton.set_bone_pose_rotation(tidx, tcur * Quaternion(Vector3(1, 0, 0), 0.65)) # 0.0.5df polegar menos espalmado
	if _pose_id in ["amazon", "titjob"]:
		# 0.0.5dg aducao agrupa os dedos sem aumentar o curl/gaiola.
		# 0.0.5dl titjob aducao menor; amazon ganha a ponta do dedo.
		var adduct_scale := 1.0 if _pose_id == "amazon" else 0.40
		var adduct := {"f_index": 0.35, "f_middle": 0.11, "f_ring": -0.11, "f_pinky": -0.35}
		for finger in adduct.keys():
			for side in ["L", "R"]:
				for seg in ["01", "02", "03"]:
					var fidx := _skeleton.find_bone("DEF-%s.%s.%s" % [finger, seg, side])
					if fidx >= 0:
						var fcur: Quaternion = _skeleton.get_bone_pose_rotation(fidx)
						var side_sign := 1.0 if side == "L" else -1.0
						var seg_gain := 1.0 if seg == "01" else (0.5 if seg == "02" else 0.25)
						_skeleton.set_bone_pose_rotation(fidx, fcur * Quaternion(Vector3.BACK, float(adduct[finger]) * adduct_scale * seg_gain * side_sign))
	# 0.0.5dc pulso em concha: mao dela menos garra espalmada
	if _pose_id in ["amazon", "titjob"]:
		for side in ["L", "R"]:
			var widx := _skeleton.find_bone("DEF-hand." + side)
			if widx >= 0:
				var wcur: Quaternion = _skeleton.get_bone_pose_rotation(widx)
				var cup := 0.65 if _pose_id == "amazon" else 0.30 # 0.0.5dl pulso titjob mais plano, menos garra
				_skeleton.set_bone_pose_rotation(widx, wcur * Quaternion(Vector3(1, 0, 0), cup))
				var wscale: Vector3 = _skeleton.get_bone_pose_scale(widx)
				_skeleton.set_bone_pose_scale(widx, wscale * ((0.58 if side == "L" else 0.64) if _pose_id == "amazon" else 0.70)) # 0.0.5ee mao dela menor, menos fragmento/garra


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
			if _pose_id == "opening":
				mi.visible = false # opening: bandas e entrada descobertas, sem sombra/remendo da calcinha
				continue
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
## Maos pálidas (opening 2026-12-24): COLOR_0 da mao nao traz o
## tom rosado do corpo (mao 255,208,177 vs nadega 222,150,127 na
## folha tras) e estoura branco. Tint no COLOR_0 por peso dos
## ossos da mao/dedos, suave no pulso; HAND_TINT=1,1,1 volta.
## Tint unico (2026-12-28): palma seguia palida e dedos liam
## vermelhos em garra na folha tras do opening. Dono provado por
## sonda de pesos: palma pesa DEF-palm.* (fora do tint) e dedos
## peso 1. Dividido: palma/dorso (hand+palm) mais forte, dedos
## mais suave; FINGER_TINT ajusta so os dedos.
func _tint_hand_vertex_color() -> void:
	if _model == null:
		return
	var tint := Color(0.94, 0.88, 0.88)
	var env := OS.get_environment("HAND_TINT")
	if env != "":
		var parts := env.split(",")
		if parts.size() == 3:
			tint = Color(float(parts[0]), float(parts[1]), float(parts[2]))
	var finger_tint := Color(0.92, 0.82, 0.82)
	# migra-v21: dedo palido contra banda sombreada; tom pele sombra
	# so no opening (gate OPEN_FINGER_V21=0 reproduz 7a1d7a3).
	if _pose_id == "opening" and OS.get_environment("OPEN_FINGER_V21") != "0":
		var td := float(OS.get_environment("OPEN_FINGER_V21_DOSE")) if OS.get_environment("OPEN_FINGER_V21_DOSE") != "" else 1.0
		finger_tint = Color(0.92, 0.82, 0.82).lerp(Color(0.86, 0.73, 0.71), clampf(td, 0.0, 1.0) * 0.7)
		tint = Color(0.94, 0.88, 0.88).lerp(Color(0.89, 0.79, 0.79), clampf(td, 0.0, 1.0) * 0.7)
	var fenv := OS.get_environment("FINGER_TINT")
	if fenv != "":
		var fparts := fenv.split(",")
		if fparts.size() == 3:
			finger_tint = Color(float(fparts[0]), float(fparts[1]), float(fparts[2]))
	var forearm_tint := Color.WHITE
	var aenv := OS.get_environment("FOREARM_TINT")
	if aenv != "":
		var aparts := aenv.split(",")
		if aparts.size() == 3:
			forearm_tint = Color(float(aparts[0]), float(aparts[1]), float(aparts[2]))
	if tint == Color.WHITE and finger_tint == Color.WHITE and forearm_tint == Color.WHITE:
		return
	for node in _model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or mi.skin == null or not String(mi.name).contains("body_011"):
			continue
		var hand_binds := {}
		var finger_binds := {}
		var forearm_binds := {}
		for bi in mi.skin.get_bind_count():
			var bn := String(mi.skin.get_bind_name(bi))
			if bn.begins_with("DEF-hand") or bn.begins_with("DEF-palm"):
				hand_binds[bi] = true
			elif bn.begins_with("DEF-f_") or bn.begins_with("DEF-thumb"):
				finger_binds[bi] = true
			elif bn.begins_with("DEF-forearm"):
				forearm_binds[bi] = true
		if hand_binds.is_empty() and finger_binds.is_empty() and forearm_binds.is_empty():
			continue
		var mesh := mi.mesh as ArrayMesh
		if mesh == null:
			continue
		var new_mesh := ArrayMesh.new()
		new_mesh.blend_shape_mode = mesh.blend_shape_mode
		for b in mesh.get_blend_shape_count():
			new_mesh.add_blend_shape(mesh.get_blend_shape_name(b))
		for si in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(si)
			var mat := mesh.surface_get_material(si)
			if mat != null and String(mat.resource_name) == "skin.001":
				# Migracao Hibana fonte: importador descarta COLOR_0 da
				# skin, tint era no-op e maos seguiam palidas no opening.
				# Recria branco; sulco/AO leem e multiplicam depois.
				var colors := PackedColorArray()
				if arrays[Mesh.ARRAY_COLOR] != null:
					colors = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
				else:
					colors.resize((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
					colors.fill(Color.WHITE)
				var bidx: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
				var bw: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
				var nv := colors.size()
				var per := bidx.size() / maxi(nv, 1)
				if per > 0:
					for vi in nv:
						var wh := 0.0
						var wf := 0.0
						var wa := 0.0
						for k in per:
							var bi2 := bidx[vi * per + k]
							if hand_binds.has(bi2):
								wh += bw[vi * per + k]
							elif finger_binds.has(bi2):
								wf += bw[vi * per + k]
							elif forearm_binds.has(bi2):
								wa += bw[vi * per + k]
						if wh + wf + wa > 0.001:
							var c := colors[vi]
							var sr := lerpf(1.0, tint.r, wh) * lerpf(1.0, finger_tint.r, wf) * lerpf(1.0, forearm_tint.r, wa)
							var sg := lerpf(1.0, tint.g, wh) * lerpf(1.0, finger_tint.g, wf) * lerpf(1.0, forearm_tint.g, wa)
							var sb := lerpf(1.0, tint.b, wh) * lerpf(1.0, finger_tint.b, wf) * lerpf(1.0, forearm_tint.b, wa)
							colors[vi] = Color(c.r * sr, c.g * sg, c.b * sb, c.a)
					arrays[Mesh.ARRAY_COLOR] = colors
			new_mesh.add_surface_from_arrays(mesh.surface_get_primitive_type(si), arrays, mesh.surface_get_blend_shape_arrays(si))
			new_mesh.surface_set_material(new_mesh.get_surface_count() - 1, mat)
		mi.mesh = new_mesh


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
			if nm.begins_with("rosto.") or nm.begins_with("skin.face.") or nm == "skin.lips":
				# Cena neutra sombreada (2026-12-22): pele/labio
				# SOMBREADOS com normais proxy elipsoide + COLOR_0
				# quente assados na fonte (HF_FACE_SHADE no fix);
				# unshaded lia parede rosada plana e queixo cinza.
				# Sombrear com as normais antigas (cone ny=0,74)
				# nao mudava a folha (sonda) e albedo 0,82 lia
				# cinza / 1,12 estourava: vigente 0,98x tom, wrap,
				# especular leve. Olho/blush/bolsa (rosto.*) seguem
				# unlit + cor por vertice (socket sombreava preto).
				var dup_rosto := mat.duplicate() as StandardMaterial3D
				dup_rosto.vertex_color_use_as_albedo = true
				if nm.begins_with("skin.face.") or nm == "skin.lips":
					dup_rosto.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
					dup_rosto.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
					dup_rosto.albedo_texture = null # textura trazia oval preto do olho antigo
					dup_rosto.cull_mode = BaseMaterial3D.CULL_DISABLED
					if nm == "skin.lips":
						# Albedo branco: COLOR_0 do loop manda; o tom
						# rosa por cima saturava placa vermelha.
						dup_rosto.albedo_color = Color(1.0, 1.0, 1.0)
						dup_rosto.roughness = 0.8
						dup_rosto.metallic_specular = 0.08
					else:
						dup_rosto.albedo_color = Color(0.95, 0.77, 0.69) * 0.98
						dup_rosto.roughness = 0.7
						dup_rosto.metallic_specular = 0.15
				elif nm == "rosto.cabelo.mint":
					# Cabelo Mint sombreado: unshaded + albedo 0,068
					# lia placa preta (franja sem mechas, folha
					# d07771b); COLOR_0 traz tom por lock/stripe/ring
					# e a luz por pixel separa as mechas.
					dup_rosto.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
					dup_rosto.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
					dup_rosto.albedo_color = Color(0.095, 0.09, 0.115)
					dup_rosto.roughness = 0.45
					dup_rosto.metallic_specular = 0.22
					dup_rosto.cull_mode = BaseMaterial3D.CULL_DISABLED
				else:
					dup_rosto.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					if nm == "rosto.blush":
						# ganho-alto: blush metade do alpha; oval rosa
						# forte lia bochecha hamster na funda.
						var _bl_env := OS.get_environment("BLUSH_A")
						dup_rosto.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
						dup_rosto.albedo_color = Color(1, 1, 1, float(_bl_env) if _bl_env != "" else 0.5)
					# 0.0.5hn bolsa single-sided: parede lateral nao vaza como fita rosa na insercao
					if nm.begins_with("rosto.boca."):
						dup_rosto.cull_mode = BaseMaterial3D.CULL_BACK
				mi.set_surface_override_material(s, dup_rosto)
				continue
			if nm == "skin.001":
				# Corpo: tom do rosto (D-N4 revisado, ver BODY_SKIN_ALBEDO_SCALE).
				# loop15: blow sem estouro amarelo no topo do peito/clavicula.
				scale = Vector3(1.02, 0.92, 0.94) if _pose_id == "blow_grossa" else BODY_SKIN_ALBEDO_SCALE # assimetrica2026-12-23 pele opening igual ao corpo (maos palidas)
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
			elif nm == "skin.patch.interior" and _pose_id in ["base", "opening"]:
				scale = Vector3(1.95, 1.80, 1.84) # interior rosa, nao vermelho saturado (ref 81)
			elif nm == "canal.vaginal" and (InternalAnatomy.canal_for_pose(_pose_id) != "vaginal" or _pose_id in ["base", "opening"]):
				# Sem canal vaginal na pose (base/opening/titjob/blow):
				# parede autorada exposta lia badge/trapezio mauve
				# frontal (titjob 2026-12-23, sonda lineartoff/patchoff
				# nao removia). Fundo so existe com contato alinhado;
				# nas poses vaginais quem esconde e o CanalWall.
				# malha60: cunha vermelha era o canal exposto na opening
				var dup_canal := mat.duplicate() as StandardMaterial3D
				dup_canal.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				dup_canal.albedo_color = Color(0, 0, 0, 0)
				mi.set_surface_override_material(s, dup_canal)
				continue
			elif nm == "canal.vaginal" and _pose_id == "opening":
				scale = Vector3(1.02, 0.90, 0.94) # interior rosa claro (ref 81), nao blob violeta
			elif nm == "patch.mesh.anatomica" and _pose_id in ["base", "opening"]:
				# Filete rosa junto da entrada (base/opening): a sonda
				# escondendo esta superficie remove o filete e o
				# desenho procedural da entrada continua limpo, sem
				# buraco visivel. 2026-12-23 (cacos-rosa): aposentada
				# na fonte (PATCH_CACOS=2, alpha 0) -- cacos rosa ao
				# lado da peca no cum eram ela; selo e runtime
				# (sonda surf3off: bandas intactas). Hide = cinto.
				var dup_patch := mat.duplicate() as StandardMaterial3D
				dup_patch.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				dup_patch.albedo_color = Color(0, 0, 0, 0)
				mi.set_surface_override_material(s, dup_patch)
				continue
			elif nm == "clothes.007":
				# Choker preto da ref d9988248 em todas as poses (era
				# colar amarelo pontilhado na clavicula -- body_006
				# clothes.007; a banda continua e desenhada no outline).
				var dup_choker := mat.duplicate() as StandardMaterial3D
				dup_choker.albedo_color = Color(0.05, 0.05, 0.06)
				dup_choker.roughness = 0.55
				mi.set_surface_override_material(s, dup_choker)
				mi.visible = false # loop3d: fragmentos fora; choker continuo desenhado
				continue
			elif nm == "skin.navel.tint":
				scale = Vector3(1.35, 1.15, 1.10)
			elif nm == "skin.nipple.005":
				# V-VAL-26 aparência: ver NIPPLE_ALBEDO_SCALE.
				scale = Vector3(0.95, 0.74, 0.74) if _pose_id == "blow_grossa" else NIPPLE_ALBEDO_SCALE
				n_nipple += 1
			elif nm == "hair.sam.007" or nm == "hair.sam.009":
				scale = HAIR_ALBEDO_SCALE
				n_hair += 1
			if scale == Vector3.ZERO:
				continue
			var dup := mat.duplicate() as StandardMaterial3D
			if nm.begins_with("hair.sam."):
				dup.metallic_specular = 0.12 # cabelo preto sem placa roxa brilhante
				dup.cull_mode = BaseMaterial3D.CULL_DISABLED
			if nm == "skin.nipple.005":
				dup.vertex_color_use_as_albedo = true # malha48: gradiente areola/bico no COLOR_0
			if nm == "skin.lips":
				dup.vertex_color_use_as_albedo = true # 0.0.5fg gradiente do rim fenda/bolsa no COLOR_0
			if nm == "skin.001":
				# COLOR_0 mescla cor nadega/costas/lados (2026-12-16); sem
				# isto o importador ignora a cor por vertice da pele.
				dup.vertex_color_use_as_albedo = true
				# mesma leitura de pele no corpo inteiro: especular baixo
				# (lados da nadega estouravam branco vs centro/costas)
				dup.metallic_specular = 0.02 if _pose_id == "blow_grossa" else 0.22 # 0.0.5cj brilho volume peitos ref blow
				dup.roughness = 0.98 if _pose_id == "blow_grossa" else 0.82 # 0.0.5cj volume sem estourar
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
## ON tambem poe a peca como fantasma sem teste de profundidade
## desenhada DEPOIS do tubo (prioridade 6 > 4): a peca inserida
## era ocluida pela cabeca opaca e o tubo por cima lia placa
## rosa sem peca dentro (Lucas 2026-12-22). OFF restaura o
## material original da peca — modo normal intocado. Render do
## raio-X e runtime (fisica x pose), nao forma congelada.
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
		# Alfa menor que os 0,32 antigos: tubo e contorno da
		# garganta, nao placa sobre a peca. 0,10 ainda empilhava
		# camadas do canal em veu roxo + estrela magenta no peito
		# (folha 2026-12-27, sonda alfa0 diff xray perfil 5,31%);
		# 0,03 mantem o contorno tenue e o fantasma le a peca.
		# XRAY_CANAL_A=0.10 volta.
		var _xa_env := OS.get_environment("XRAY_CANAL_A")
		mat.albedo_color = Color(1.0, 0.45, 0.92, float(_xa_env) if _xa_env != "" else 0.03)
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
	_apply_xray_piece()


## Peca no raio-X (Lucas 2026-12-27): a peca MESMO, nao cordao
## procedural. Duplica cada MeshInstance3D da peca como irmao
## (mesmo pai/esqueleto/skin/transform), compartilha a malha
## deformada que _blow_curve_piece reconstrói a cada drive
## (curva gelatinosa + secao do selo, sem copia congelada e sem
## rebuild extra) e pinta so o trecho alem do plano da boca com
## material translucido sem teste de profundidade. Fora da boca
## o fantasma descarta (peca real opaca manda); dentro, na visao
## comum a peca real ja descarta pelo clip e so o raio-X mostra.
## Desligar remove os duplicados — modo normal intocado.

## Camada de baba ao redor da peca (Lucas 2026-12-27): duplicata
## da malha real deformada (mesma rota do raio-X, sem rebuild
## extra), expandida 1,4 mm pela normal, translucida e brilhante,
## so fora do plano da boca. Estado molhado e de contato: arma na
## funda, le na retirada/remocao, seca devagar. No hold inicial
## (antes da primeira entrada) nao ha baba. SALIVA_SHELL=0 desliga;
## SALIVA_SHELL_A dosa o alfa p/ variante de folha.
func _saliva_shell_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_lambert_wrap, specular_schlick_ggx;
uniform vec3 entry = vec3(0.0);
uniform vec3 axis = vec3(0.0, 0.0, 1.0);
uniform float wet = 0.0;
uniform float alpha = 0.60;
uniform float floor_a = 0.30;
varying vec3 world_pos;
uniform float thick = 0.0022;
void vertex() {
	VERTEX += NORMAL * thick * wet;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	if (dot(world_pos - entry, axis) > 0.002) {
		discard;
	}
	float fres = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.0);
	ALBEDO = vec3(0.90, 0.97, 1.0);
	EMISSION = vec3(0.35, 0.48, 0.58) * (0.18 + 0.82 * fres);
	ALPHA = alpha * wet * (floor_a + (1.0 - floor_a) * fres);
	ROUGHNESS = 0.05;
	SPECULAR = 1.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.render_priority = 7
	# Selo-original2 2026-12-27 sobre ac74b23: peca tamanho
	# original (shaft_r 35,1) + alfa 0,60/piso 0,30/espessura
	# 2,2 mm lia tubo cinza solido cobrindo a peca na retirada
	# frente/perfil/3-4. Variantes renderizadas: shell0 seca,
	# A 0,18/0,05/1,2 mm camada quase some, B 0,28/0,10/1,6 mm
	# camada translucida legivel na borda/brilho sem lavar a cor
	# original. SALIVA_SHELL_A=0.60/FLOOR=0.30/THICK=0.0022 volta.
	var _sa_env := OS.get_environment("SALIVA_SHELL_A")
	mat.set_shader_parameter("alpha", float(_sa_env) if _sa_env != "" else 0.28)
	var _sf_env := OS.get_environment("SALIVA_SHELL_FLOOR")
	mat.set_shader_parameter("floor_a", float(_sf_env) if _sf_env != "" else 0.10)
	var _st_env := OS.get_environment("SALIVA_SHELL_THICK")
	mat.set_shader_parameter("thick", float(_st_env) if _st_env != "" else 0.0016)
	_saliva_shell_mats.append(mat)
	return mat


func _ensure_saliva_shell() -> void:
	if not _saliva_shells.is_empty() or _penis == null:
		return
	if OS.get_environment("SALIVA_SHELL") == "0":
		return
	var mat := _saliva_shell_material()
	for node in _penis.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null or String(mi.name) in ["XrayPieceGhost", "SalivaShell"]:
			continue
		var shell := mi.duplicate() as MeshInstance3D
		shell.name = "SalivaShell"
		shell.set_meta("saliva_source_id", mi.get_instance_id())
		shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shell.material_override = mat
		shell.visible = false
		mi.get_parent().add_child(shell)
		_saliva_shells.append(shell)


func _update_saliva_shell(delta: float, depth: float, ins: Dictionary) -> void:
	# Cap de funda passou para 89,9 mm (c27d65f): limiar 0.090 nunca armava a baba.
	if depth > 0.060:
		_saliva_was_deep = true
	var shallow := 0.0
	if _pose != null and _pose.has_method("engagement_fraction") and _pose.has_method("frame_for_time"):
		shallow = clampf(1.0 - float(_pose.engagement_fraction(_pose.frame_for_time(_time))), 0.0, 1.0)
	var target := 0.0
	if not _blow_entry_hold and (_saliva_was_deep or shallow > 0.5):
		target = smoothstep(0.075, 0.045, depth)
	if _blow_entry_hold:
		_saliva_wet = 0.0
		_saliva_coat = 0.0
		_saliva_was_deep = false
	elif OS.get_environment("SALIVA_COAT") == "0":
		_saliva_wet = clampf(maxf(_saliva_wet - delta * 0.03, target), 0.0, 1.0)
	else:
		# Contato dentro (>60 mm) acumula exponencial: cada
		# penetracao soma ~1/3 do que falta (1a pouco visivel,
		# ciclos seguintes mais). Fora da boca (<20 mm) seca a
		# 0,008/s -- ~40x mais lento que acumular; entre 20-60
		# (retirada) a camada le sem secar. SALIVA_COAT=0 volta
		# ao salto instantaneo anterior.
		if depth > 0.060:
			_saliva_coat += (1.0 - _saliva_coat) * (1.0 - exp(-delta * 0.35))
		elif depth < 0.020:
			_saliva_coat = maxf(_saliva_coat - delta * 0.008, 0.0)
		_saliva_wet = clampf(_saliva_coat * target, 0.0, 1.0)
	if _saliva_wet > 0.03:
		_ensure_saliva_shell()
	for shell in _saliva_shells:
		if is_instance_valid(shell):
			(shell as MeshInstance3D).visible = _saliva_wet > 0.03
	for smat in _saliva_shell_mats:
		smat.set_shader_parameter("entry", ins.get("entry", Vector3.ZERO))
		smat.set_shader_parameter("axis", (ins.get("axis", _piece_axis) as Vector3).normalized())
		smat.set_shader_parameter("wet", _saliva_wet)


func _xray_piece_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode depth_test_disabled, depth_draw_never, cull_back, diffuse_lambert_wrap, specular_disabled;
uniform vec3 entry = vec3(0.0);
uniform vec3 axis = vec3(0.0, 0.0, 1.0);
uniform float alpha = 0.80;
uniform float rim = 1.0;
uniform float long_shade = 1.0;
uniform float curve_shade = 0.0;
uniform float band_shade = 0.0;
uniform float tip_red = 0.0;
varying vec3 world_pos;
varying vec3 world_nrm;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	float along = dot(world_pos - entry, axis);
	if (along < 0.0) {
		discard;
	}
	float fres = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.0);
	vec3 col = mix(vec3(0.42, 0.22, 0.17), vec3(0.85, 0.52, 0.40), 0.35 + 0.65 * fres);
	float a = alpha * (0.55 + 0.45 * fres);
	if (rim > 0.001) {
		// Contorno da peca real no raio-X (2026-12-27): o fresnel
		// antigo clareava a borda e o trecho inserido lia blob
		// salmon sem silhueta na bochecha/pescoco. Borda escura
		// quente + centro mais translucido le a curva descendo
		// como no exemplo, sem cordao procedural. XRAY_RIM=0 volta.
		float edge = pow(fres, 1.5);
		col = mix(vec3(0.62, 0.36, 0.28), vec3(0.23, 0.10, 0.08), edge * rim);
		a = alpha * mix(0.20, 1.0, edge * rim + (1.0 - rim) * 0.55);
		if (long_shade > 0.001) {
			// Baba-xray3 2026-12-27 sobre 7554e9a: centro 0,20
			// lia domo lavado sem direcao (curva s0/L e alfa do
			// canal renderizados quase iguais/veu magenta).
			// Sombra longitudinal da malha real: centro ganha
			// corpo e escurece p/ a ponta, faixa de luz no topo
			// do tubo segue a descida. XRAY_LONG=0 volta.
			float drop = max(entry.y - world_pos.y, 0.0);
			float u = clamp(mix(along, along + drop, curve_shade) / 0.13, 0.0, 1.0);
			float center = 1.0 - edge;
			col = mix(col, vec3(0.30, 0.14, 0.11), center * u * 0.55 * long_shade);
			a = alpha * mix(mix(0.20, 1.0, edge * rim + (1.0 - rim) * 0.55),
				mix(mix(0.52, 0.30, clamp(band_shade, 0.0, 1.0)), 1.0, edge), long_shade);
			if (curve_shade > 0.001) {
				float arc_len = along + drop;
				float root_fade = mix(0.30, 1.0, smoothstep(0.0, 0.055, arc_len));
				a *= mix(1.0, root_fade, curve_shade);
				col = mix(col, vec3(0.16, 0.06, 0.05), smoothstep(0.075, 0.125, arc_len) * 0.65 * curve_shade);
				if (band_shade > 0.001) {
					// Faixas iso-arco na malha real (2026-12-27):
					// tubo grosso dobrado lia domo sem direcao; aneis
					// escuros a cada ~18 mm de arco + calota da ponta
					// mostram a descida sem cordao procedural e sem
					// afinar a peca. XRAY_BAND=0 volta.
					float ph = fract(arc_len / 0.026);
					float band = smoothstep(0.46, 0.50, ph) * (1.0 - smoothstep(0.50, 0.54, ph));
					float tip = smoothstep(0.095, 0.130, arc_len);
					col = mix(col, vec3(0.10, 0.03, 0.03), clamp(band * 0.70, 0.0, 1.0) * band_shade);
					// Migra v12: calota vermelha lia domo de sangue
					// solto no pescoco; ponta escurece marrom como
					// o resto da peca. XRAY_TIP_RED=1 volta.
					vec3 tip_col = mix(vec3(0.24, 0.13, 0.10), vec3(0.38, 0.10, 0.12), tip_red);
					col = mix(col, tip_col, tip * 0.75 * band_shade);
					a = clamp(a + (band * 0.35 + tip * 0.25) * band_shade, 0.0, 1.0);
				}
			}
			float top = pow(max(world_nrm.y, 0.0), 3.0);
			col += vec3(0.30, 0.20, 0.14) * top * center * long_shade;
		}
	}
	ALBEDO = col;
	EMISSION = col * 0.35;
	ALPHA = a;
	ROUGHNESS = 0.9;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.render_priority = 6
	var _xa_env := OS.get_environment("XRAY_REAL_A")
	mat.set_shader_parameter("alpha", float(_xa_env) if _xa_env != "" else 0.80)
	var _xr_env := OS.get_environment("XRAY_RIM")
	mat.set_shader_parameter("rim", float(_xr_env) if _xr_env != "" else 1.0)
	var _xl_env := OS.get_environment("XRAY_LONG")
	mat.set_shader_parameter("long_shade", float(_xl_env) if _xl_env != "" else 1.0)
	var _xc_env := OS.get_environment("XRAY_CURVE")
	mat.set_shader_parameter("curve_shade", float(_xc_env) if _xc_env != "" else 1.0) # peca-continua v11: arco along+drop, raiz some e ponta descendo escurece; XRAY_CURVE=0 volta
	var _xb_env := OS.get_environment("XRAY_BAND")
	mat.set_shader_parameter("band_shade", float(_xb_env) if _xb_env != "" else 1.25) # faixas iso-arco + calota da ponta na malha real; XRAY_BAND=0 volta
	var _xt_env := OS.get_environment("XRAY_TIP_RED")
	mat.set_shader_parameter("tip_red", float(_xt_env) if _xt_env != "" else 0.0) # migra v12: ponta marrom, nao domo vermelho; XRAY_TIP_RED=1 volta
	if not _canal_state.is_empty():
		mat.set_shader_parameter("entry", _canal_state.get("entry", Vector3.ZERO))
		mat.set_shader_parameter("axis", (_canal_state.get("axis", _piece_axis) as Vector3).normalized())
	_xray_ghost_mats.append(mat)
	return mat


func _apply_xray_piece() -> void:
	if not _xray_on or not _is_blow_pose() or _penis == null:
		for ghost in _xray_ghosts:
			if is_instance_valid(ghost):
				ghost.queue_free()
		_xray_ghosts.clear()
		_xray_ghost_mats.clear()
		return
	if not _xray_ghosts.is_empty():
		return
	var mat := _xray_piece_material()
	for node in _penis.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null or String(mi.name) in ["XrayPieceGhost", "SalivaShell"]:
			continue
		var ghost := mi.duplicate() as MeshInstance3D
		ghost.name = "XrayPieceGhost"
		ghost.set_meta("xray_source_id", mi.get_instance_id())
		ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ghost.material_override = mat
		ghost.visible = true
		mi.get_parent().add_child(ghost)
		_xray_ghosts.append(ghost)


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
