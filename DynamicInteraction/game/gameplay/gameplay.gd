extends "res://rig/active/lab.gd"
const Composer=preload("res://gameplay/action_composer.gd")
const Library=preload("res://gameplay/action_library.gd")
const Stimulus=preload("res://gameplay/external_stimulus_controller.gd")
const Customizations=preload("res://gameplay/customization_manager.gd")
const CameraOverlay=preload("res://gameplay/camera_overlay.gd")
const CameraRig=preload("res://gameplay/camera_rig.gd")
const InputContract=preload("res://gameplay/input_contract.gd")
const Intent=preload("res://gameplay/behavioral_intent.gd")
const PlatformProfile=preload("res://gameplay/platform_profile.gd")
const Hands=preload("res://gameplay/procedural_hands.gd")
const Adult=preload("res://gameplay/adult_interaction.gd")
const Player=preload("res://gameplay/player_controller.gd")
const Persist=preload("res://gameplay/contact_persist.gd")
const Gesture=preload("res://gameplay/gesture_kind.gd")
const Interaction=preload("res://gameplay/interaction_mode_manager.gd")
const UI=preload("res://gameplay/gameplay_ui_controller.gd")
const Affordances=preload("res://gameplay/affordances.gd")
const Cloth=preload("res://cloth/controller.gd")
const Positions=preload("res://gameplay/sex_positions.gd")
const Observation=preload("res://gameplay/observation.gd")
const Vitality=preload("res://gameplay/buburosto_vitality.gd")
var character_manager:=preload("res://gameplay/character_manager.gd").new()
var cloth:=Cloth.new()
var composer:=Composer.new()
var positions:=Positions.new()
var observation:=Observation.new()
var vitality:=Vitality.new()
var stimulus:=Stimulus.new()
var customizations:=Customizations.new()
var framing:=CameraOverlay.new()
var interaction_mode:=Interaction.new()
var interface:=UI.new()
var affordances:=Affordances.new()
var hip_contact:=preload("res://gameplay/hip_contact.gd").new()
var camera_rig:=CameraRig.new()
var intent:=Intent.new()
var gestures:=Gesture.new()
var hands:Node3D
var adult:Node3D
var player:=Player.new()
var contacts:=Persist.new()
var stick_id:=-99
var stick_wish:=Vector2.ZERO
var drag_side:=0
var _low_chest_latched:=false
const PINNED_DRAG:=-3
const PINNED_SECOND:=-5
var haptics_enabled:=false
var layout_known:=false
var layout_portrait:=false
var contact_pixels:Dictionary={}
var contact_travel:Dictionary={}
var contact_delta:Dictionary={}
var contact_age:Dictionary={}
var gesture_id:=-2
var camera_gestures:Dictionary={}
var second_grip:Dictionary={}
# S25 feedback item 5: fade de tela nas trocas de pose (decidido em
# 2026-12-06 pelo V1, nunca implementado). O `select_position` fazia
# blend de camera de 2,4 s, nao fade — o re-assentamento do corpo ficava
# visivel e parecia que ela nao segurava a pose. O fade esconde o corte:
# 0,30 s para escurecer, troca da pose no preto, 0,50 s de espera e
# 0,40 s para clarear (total 1,2 s). O blend de camera continua por
# baixo do clarear. A camada fica acima do HUD adulto (camada 5).
var _fade_armed:=false
var _fade_phase:=0 # 0 parado, 1 escurecendo, 2 no preto, 3 clareando
var _fade_t:=0.
var _fade_pending:=""
var _fade_switched:=false
var fade_alpha:=0.
var _fade_rect:ColorRect=null
const FADE_OUT:=0.30
const FADE_HOLD:=0.50
const FADE_IN:=0.40
const FADE_LAYER:=50
var preferences:=ConfigFile.new()
var base_speed:=1.
var base_paused:=false

@export var character_catalog:Resource=preload("res://gameplay/ui/characters.tres")
var graphics_quality:=int(PlatformProfile.recommend(OS.get_name()).graphics)
var camera_sensitivity:=1.
var next_character:=""
const PREF_PATH="user://gameplay_ui.cfg"
# Sinal da frente do rig no espaço do esqueleto (+1: frente = +Z,
# BUBUROSTO; -1: frente = -Z, Rosé). O osso da pelve tem +Z para trás
# nos dois rigs (medido no repouso: BUBUROSTO z.z -0,99; Rosé z.z
# +1,0), então a frente é o oposto desse sinal. Cache por personagem.
# O perfil pode fixar o sinal (`front_sign`): a Burnice tem rest de
# pelve R_x(39°) e o método do osso a classificaria como Rosé, mas a
# malha dela olha para +Z como a BUBUROSTO.
var _front_sign:=0.
var _front_sign_for:=""
func rig_front_sign()->float:
    var who:=str(profile.character_id)
    if _front_sign==0. or _front_sign_for!=who:
        if profile.front_sign!=0.:
            _front_sign=1. if profile.front_sign>0. else -1.
        else:
            var rest_z:float=sk.get_bone_global_rest(solver.bones.pelvis).basis.z.z
            _front_sign=-1. if rest_z>=0. else 1.
        _front_sign_for=who
    return _front_sign

func _is_burnice()->bool:
    return profile!=null and str(profile.character_id)=="burnice"

func _ready()->void:
    affordances.bind(self)
    preferences.load(PREF_PATH)
    var registered:Dictionary=character_catalog.entries()
    var desired=str(preferences.get_value("player","character",profile.character_id))
    if prepared_character.is_empty():prepared_character=character_manager.initial($Model,registered,desired,profile)
    if prepared_character.is_empty():
        show_message(create_panel(),"Nenhum personagem disponível.")
        return
    profile=prepared_character.profile
    character_manager.capabilities=profile.capabilities()
    framing.height=profile.camera_height
    framing.target=Vector3(0.,framing.height,0.)
    framing.eye=framing.home_eye()
    player.adopt(framing.eye.y)
    player.position=framing.eye
    postural_intelligence=true
    super()
    if not ready_to_pose:return
    get_window().title="ROSE · Player Experience"
    for key in draw:draw[key]=false
    draw_reference=false
    display_forces=false
    display_torque=false
    interaction_mode.configure(core.skin.get_parent(),core)
    add_child(cloth)
    cloth.configure(self,interaction_mode.picker)
    core.fit_skin_contact(cloth.envelope.volumes)
    interaction_mode.cloth=cloth
    hip_contact.configure(core.skin.get_parent())
    customizations.load_all()
    if not preferences.get_sections().is_empty():
        var section:="figurino/"+profile.character_id
        var previous=preferences.get_value("cloth","outfit",cloth.default_outfit) if not preferences.has_section("figurinos") else cloth.default_outfit
        cloth.set_outfit(str(preferences.get_value(section,"conjunto",previous)))
        var saved_layers=preferences.get_value(section,"camadas",{})
        if saved_layers is Dictionary:
            for id in cloth.layers:
                if saved_layers.get(id) is bool:cloth.set_layer_enabled(id,saved_layers[id])
        cloth.set_accessory_enabled(bool(preferences.get_value("cloth","accessory",true)))
        var preset=int(preferences.get_value("player","fabric",cloth.preset_index))
        if preset>=0 and preset<4 and preferences.has_section_key("player","fabric"):
            cloth.set_profile(cloth.Profile.preset(preset))
            cloth.preset_index=preset
        interaction_mode.mode=1 if preferences.get_value("ui","mode",0)==1 else 0
        cloth.set_quality(clampi(int(preferences.get_value("player","physics",cloth.quality)),0,2))
        var angles=preferences.get_value("camera","angles",Vector2(26,12))
        if angles is Vector2 and angles.is_finite():
            framing.yaw=wrapf(angles.x,-180.,180.)
            framing.pitch=clampf(angles.y,-65.,65.)
        framing.zoom=read_number("camera","zoom",2.62,1.,5.)
        camera_sensitivity=read_number("camera","sensitivity",1.,.5,2.)
        graphics_quality=clampi(int(preferences.get_value("player","graphics",graphics_quality)),0,2)
        haptics_enabled=bool(preferences.get_value("player","haptics",PlatformProfile.recommend(OS.get_name()).haptics))
        camera_rig.set_mode(CameraRig.ORBITAL)
    else:
        haptics_enabled=bool(PlatformProfile.recommend(OS.get_name()).haptics)
        camera_rig.set_mode(CameraRig.ORBITAL)
    if camera!=null:
        camera_rig.captured_near=camera.near
        camera_rig.captured_far=camera.far
    hands=Hands.new()
    add_child(hands)
    adult=Adult.new()
    add_child(adult)
    adult.configure(self,camera,core,sk,profile,muscles)
    adult.attach_to(camera)
    positions.configure(self)
    apply_graphics()
    interface.bind_game()
    var eye_on:=true
    if preferences.has_section_key("ui","affordances_visible"):eye_on=bool(preferences.get_value("ui","affordances_visible",true))
    affordances.visible=eye_on
    interface.sync_eye()
    if preferences.get_value("ui","minimal",false)==true:interface.set_minimal(true)
    get_window().size_changed.connect(resize_game)
    resize_game()
    interface.refresh_actions()
    var saved_position:=str(preferences.get_value("camera","position","free"))
    if saved_position!="free" and positions.POSITIONS.has(saved_position) and not positions.is_deprecated(saved_position):select_position(saved_position)
    # S25 feedback item 5: o fade nasce aqui, DEPOIS da restauracao da
    # pose salva — armado so no fim do `_ready` para a abertura nao
    # piscar preto. A troca inicial (boot) nao passa pelo fade.
    var fade_layer:=CanvasLayer.new()
    fade_layer.layer=FADE_LAYER
    _fade_rect=ColorRect.new()
    _fade_rect.color=Color(0.,0.,0.,0.)
    _fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    _fade_rect.mouse_filter=Control.MOUSE_FILTER_IGNORE
    fade_layer.add_child(_fade_rect)
    add_child(fade_layer)
    _fade_armed=true

func mobile_layout()->bool:
    var viewport_size:=get_window().size
    return interface.mobile_override or OS.get_name()=="Android" or viewport_size.y>viewport_size.x or viewport_size.y<570

func resize_game()->void:
    var window:=get_window()
    var physical:=Vector2(window.size)
    if physical.x<=0 or physical.y<=0:return
    var portrait:=physical.y>physical.x
    if layout_known and portrait!=layout_portrait and ready_to_pose:cancel_gestures()
    layout_portrait=portrait
    layout_known=true
    var factor:=1.
    if mobile_layout():factor=minf(physical.x,physical.y)/400.
    else:factor=clampf(physical.y/740.,.85,1.65)
    var logical:=Vector2i((physical/factor).round())
    if window.content_scale_size!=logical:window.content_scale_size=logical
    interface.call_deferred("layout")

func select_position(next:String)->void:
    if not ready_to_pose or not positions.POSITIONS.has(next) or positions.is_deprecated(next):return
    # S25 feedback item 5: a troca de pose passa pelo fade (a troca em
    # si acontece no preto, em `_step_fade`). Sem fade armado (boot) ou
    # repetindo a pose atual sem fade em curso, aplica direto.
    if not _fade_armed or _fade_rect==null:
        _apply_position(next)
        return
    if _fade_phase==0:
        if next==positions.id:
            _apply_position(next)
            return
        _fade_pending=next
        _fade_phase=1
        _fade_t=0.
        return
    # Fade em curso: um segundo pedido substitui a pose pendente.
    if next==positions.id:
        # Voltar para a pose atual cancela a troca: clareia de volta
        # a partir do alfa atual. A pose atual TEM de ser re-aplicada:
        # sem o `_apply_position` o `clear_pose_residual` nunca roda
        # e a peça fica com o resíduo da troca — re-selecionar "chair"
        # no meio do fade deixava o AUTO ACAO sem inserir (depth
        # −0,053, sat 0,0).
        _apply_position(next)
        if _fade_phase in [1,2]:
            _fade_pending=""
            _fade_phase=3
            _fade_t=(1.-fade_alpha)*FADE_IN
        return
    _fade_pending=next
    # Recomeca o escurecimento a partir do alfa atual, em qualquer fase.
    # Na fase 2 a pose pendente anterior ja foi aplicada e `_fade_switched`
    # esta true: sem o reinicio a nova pendente nunca seria aplicada (a
    # fase 2 so troca se `_fade_switched` for false) e a troca se perdia
    # em silencio — a suite postural media a pose antiga. Na fase 1 o
    # reinicio e neutro (`fade_alpha*FADE_OUT` e o `_fade_t` atual).
    _fade_phase=1
    _fade_t=fade_alpha*FADE_OUT
    _fade_switched=false

func _apply_position(next:String)->void:
    cancel_gestures()
    observation.bind(self)
    if adult!=null:adult.clear_pose_residual()
    positions.select(next)
    if next=="free":
        positions.leave()
        adult.set_zone("")
        player.position=framing.eye
        player.height=clampf(framing.eye.y,player.crouch_height,player.stand_height)
        player.velocity=Vector3.ZERO
        update_camera()
        set_seat_visible(false)
    else:
        framing.zoom=float(positions.POSITIONS[next].zoom)
        framing.station_yaw=0.
        framing.station_pitch=0.
        adult.set_zone(positions.primary())
        var target_base:=int(positions.POSITIONS[next].base)
        # A recuperação da cadeira não pode continuar na pose seguinte: o
        # motor fraco para no meio do giro e o quadril fica no ar.
        if core!=null and core.state==4 and target_base!=0:
            recovering=false
            recovery_time=0.
            select_state(1)
        select_base(target_base)
        place_pose_support(next)
        update_camera()
    if adult!=null:adult.clear_pose_residual()
    # S25 round 4 (fechamento): a troca de posicao e um corte — como o
    # detach era para a boca. Sem o detach, nada mais limpava o dent
    # oral na saida do oral e a boca ficava aberta ~4 s (o dent so
    # decai a 7 mm/s); o teste de climax oral mede o relaxar em 50
    # ticks. So a boca limpa aqui, como no `_resolve_reset`.
    if adult!=null:adult._resolve_reset()
    save_preferences()
    interface.refresh_actions()

## S25 feedback item 5: a maquina do fade, avancada em `_physics_process`
## (deterministica sob `physics_frame`). Fase 1 escurece em 0,30 s; no
## preto troca a pose; fase 2 segura 0,50 s; fase 3 clareia em 0,40 s.
## A troca acontece no PRIMEIRO quadro da fase 2 (e nao no ultimo da
## fase 1): assim ha ao menos um quadro inteiro de tela preta com a pose
## antiga ainda ativa antes do corte — o fade esconde o corte de fato,
## em vez de trocar no mesmo passo em que o preto aparece.
func _step_fade(dt:float)->void:
    if _fade_phase==0 or _fade_rect==null:return
    _fade_t+=dt
    if _fade_phase==1:
        fade_alpha=clampf(_fade_t/FADE_OUT,0.,1.)
        if _fade_t>=FADE_OUT:
            fade_alpha=1.
            _fade_phase=2
            _fade_t=0.
            _fade_switched=false
    elif _fade_phase==2:
        fade_alpha=1.
        if not _fade_switched and _fade_pending!="":
            _fade_switched=true
            _apply_position(_fade_pending)
        if _fade_t>=FADE_HOLD:
            _fade_phase=3
            _fade_t=0.
    else:
        fade_alpha=1.-clampf(_fade_t/FADE_IN,0.,1.)
        if _fade_t>=FADE_IN:
            fade_alpha=0.
            _fade_phase=0
            _fade_pending=""
    _fade_rect.color=Color(0.,0.,0.,fade_alpha)

## A cadeira é o assento que já existe. A altura é a do chão, não a da pelve:
## copiar a pelve enterrava o banco quando o corpo ainda estava deitado.
## O centro horizontal é o meio dos glúteos em `core.skin` (âncoras da Fase 1),
## não `sk.global_basis.z`. Na BUBUROSTO esse Z aponta para o peito e o banco
## nascia na frente do ventre.
## As outras poses apagam o assento para não herdar um apoio invisível.
## A variante `chair_lean` (N3) soma o encosto na borda anterior do assento.
func place_pose_support(next:String)->void:
    var pose:=str(positions.POSITIONS.get(next,{}).get("pose",""))
    if pose!="chair" and pose!="chair_lean":
        set_seat_visible(false)
        set_backrest_visible(false)
        return
    var length_:=core.leg
    var under:=_seat_anchor()
    var ground_y:float=$Ground.global_position.y
    # Vinda da cadeira o assento ja esta sob o corpo: move-lo sob a pelve
    # assentada o deslocava 0,16 m e tirava o apoio no meio da transicao
    # para o ajoelhar (R6/N3). So o posiciona quando ainda nao esta visivel.
    # S25 rodada 5: na cadeira a pelve assentava 0,069 m à frente do centro
    # do assento (sonda r5: z local -0,0687, fração -0,45 da
    # meia-profundidade; só 0,084 m da borda anterior). O assento nasce
    # 0,03 m à frente do meio dos glúteos, para a pelve assentar mais para
    # trás no assento, como no V2. Só na `chair` — a `chair_lean` (N3,
    # depreciada) não se toca. (Recuar a referência da pelve não funcionou:
    # o assento é reposicionado sob o meio dos glúteos quando o quadril se
    # afasta dele, então o assento seguia o corpo e a posição relativa não
    # mudava.)
    if pose!="chair_lean" or not seat.visible:
        var back:=_seat_back()
        var seat_pos:=Vector3(under.x,ground_y+0.50*length_,under.z)
        if pose=="chair":
            seat_pos-=Vector3(back.x,0.,back.z)*0.03
        seat.global_position=seat_pos
        _aim_seat(back)
    set_seat_visible(true)
    if pose!="chair_lean":
        set_backrest_visible(false)
        return
    # Encosto na borda anterior do assento (lado dos joelhos), subindo do
    # topo do assento; a face volta-se para a personagem. O centro fica
    # meia-espessura alem da borda (0,18 meio-assento + 0,04 meia-espessura)
    # e meia-altura acima do topo (0,55 topo + 0,29 meia-altura, topo a
    # 1,13*leg — na altura da pelve ajoelhada, para os antebracos).
    var anterior:=-_seat_back()
    backrest.global_position=seat.global_position+Vector3(anterior.x,0.,anterior.z)*0.22*length_+Vector3.UP*0.34*length_
    backrest.global_basis=seat.global_basis
    set_backrest_visible(true)

## Ponto de apoio da pelve: meio dos glúteos. Cai na pelve se a âncora falta.
func _seat_anchor()->Vector3:
    var hip:Vector3=core.bodies.pelvis.global_position
    if adult==null or not adult.has_method("anchor"):return hip
    var left:Vector3=adult.anchor("glute_l")
    var right:Vector3=adult.anchor("glute_r")
    if left.length_squared()<.0001 or right.length_squared()<.0001:return hip
    var mid:Vector3=(left+right)*.5
    return Vector3(mid.x,hip.y,mid.z)

## Posterior horizontal usado pelo banco. Na Rosé coincide com `sk.z`.
## Na BUBUROSTO `sk.z` é o peito; o posterior medido é o oposto.
func _seat_back()->Vector3:
    var back:=sk.global_basis.z
    if adult!=null and adult.has_method("rear_horizontal"):
        back=adult.rear_horizontal()
    back.y=0.
    if back.length_squared()<.0001:back=Vector3.BACK
    return back.normalized()

func _aim_seat(back:Vector3)->void:
    var flat:=back
    flat.y=0.
    if flat.length_squared()<.0001:return
    # +Z do banco = posterior. `looking_at` aponta -Z para o argumento.
    seat.global_basis=Basis.looking_at(-flat.normalized(),Vector3.UP)

## Sentar com a pelve já alta não troca a base. Vinda do chão, o banco nasce
## sobre o tronco e a pelve estaciona perto de 0,35 m. A base em pé, com o
## estado de recuperação que já existe, levanta; ao passar da altura do banco
## a cadeira volta ao motor ativo, sem deixar a recuperação no meio do sentar.
func _raise_before_chair()->void:
    if positions.id!="chair" or core==null or not ready_to_pose:
        chair_from_floor=false
        return
    var hip:Vector3=core.bodies.pelvis.global_position
    var seat_top:float=$Ground.global_position.y+0.55*core.leg
    var on_seat:=false
    if seat.visible:
        for role in core.active_support:
            if str(role).begins_with("thigh") and core.bodies[role].support_body==seat:
                on_seat=true
                break
    if not on_seat and not hip_clears_seat(hip.y,seat_top) and not chair_from_floor:
        if composer.base!=0:
            select_base(0)
        return
    chair_from_floor=true
    if recovering or core.state==4:
        stop_recovery()
        if core.state==4:select_state(1)
    if composer.base!=1:
        select_base(1)
    # Um toque da coxa com a pelve ainda alta não mantém o banco. O volume
    # nasce dentro da perna, um joelho vai ao batente reto e a pelve fica
    # em pé sobre o assento com a referência já sentada.
    # REVERSAO R3 (C6): a histerese da C4 (repor so abaixo de +0,30)
    # escondia o assento na entrada normal da cadeira — a pelve chega
    # a 0,78 subindo para o assento de 0,82 e nunca desce abaixo de
    # 0,765, entao o assento nunca aparecia, as coxas flutuavam e o
    # corpo derivava no passeio (observacao: cadeira 10-19). O limiar
    # unico de +0,36 volta: a pelve assenta a 0,818, abaixo dele.
    if hip.y>seat_top+0.36:
        if seat.visible:
            set_seat_visible(false)
        return
    if not seat.visible or hip.distance_to(seat.global_position)>core.leg*0.55:
        place_pose_support("chair")

func hip_clears_seat(hip_y:float,seat_top:float)->bool:
    # 0,44 m ainda é o agachamento baixo. Só conta como de pé acima disso,
    # senão o sentar começa no meio da subida e a pelve volta para baixo do banco.
    return hip_y>=seat_top+0.22

func recenter()->void:
    select_position("free")
    framing.reset()
    player.adopt(framing.eye.y)
    player.position=framing.eye
    player.velocity=Vector3.ZERO
    update_camera()
    save_preferences()

func set_haptics(enabled:bool)->void:
    haptics_enabled=enabled
    save_preferences()

func create_panel()->VBoxContainer:
    return interface.create(self)

func update_camera()->void:
    if camera!=null:camera_rig.apply(camera,framing,framing.target)

var floor_entry_time:=0.
var rise_from_knees:=0.
## Uma vez em pé na altura do banco, não voltar para a subida se o sentar
## desce um pouco. Sem isso a pelve oscila entre a base 0 e a cadeira.
var chair_from_floor:=false

# O compositor guarda a intenção. Estas fases observam o corpo real e só alteram a referência.
var recovery_time:=0.
var down_time:=0.
var upright_time:=0.
var recovery_attempts:=0
var recovering:=false
var recovery_blocked:=false
var prior_motor_state:=1
var reference_floor_corrections:=0

func stop_recovery()->void:
    # O prior pode ja ser 4: select_base(0) forca estado 4 com a pelve
    # baixa antes de observe_recovery capturar o prior (R3). Restaurar 4
    # trava o motor em Recovery para sempre; 1 e o estado ativo.
    if recovering and core.state==4:select_state(1 if prior_motor_state==4 else prior_motor_state)
    recovering=false
    recovery_time=0.
    down_time=0.

func posture_status()->String:
    if positions.active():return positions.name_of(positions.id)
    var supports:Array=core.active_support
    var pelvis:Vector3=core.bodies.pelvis.global_position
    var up:float=(core.bodies.chest.global_position-pelvis).normalized().y
    var low:bool=pelvis.y-$Ground.global_position.y<core.leg*.66
    if drag_id!=-2:return "Em manipulação" if not supports.is_empty() else "Suspensa"
    if supports.is_empty():return "Em queda" if core.bodies.pelvis.linear_velocity.y<-.18*core.leg else "Sem apoio"
    if recovering:return "Reorganizando apoios" if recovery_time<.65 else "Recuperando postura"
    if recovery_blocked:return "Aguardando apoio"
    if composer.base<6 and composer.base!=5 and (up<.50 or (composer.base==0 and low)):return "No chão"
    if not transition_from.is_empty():return "Em transição"
    var relative_height:float=(pelvis.y-$Ground.global_position.y)/core.leg
    if composer.base==0:
        var on_foot:bool="foot_l" in supports or "foot_r" in supports
        if not on_foot or up<.8 or relative_height<.80 or absf(core.bodies.pelvis.linear_velocity.y)>.7*core.leg:return "Ajustando postura"
    if composer.base in [1,2] and (up<.65 or relative_height>.96):return "Ajustando postura"
    if composer.base==6 and (relative_height>.86 or up<.6):return "Ajustando postura"
    if composer.base==5 and core.rms>core.leg*.18:return "Ajustando postura"
    if composer.base in [7,8]:
        var face:=core.physical_pose("pelvis").basis*core.rest("pelvis").basis.inverse()*Vector3.BACK
        if absf(up)>.60 or face.y*(1. if composer.base==7 else -1.)<.40:return "Em transição"
    return Library.BASES[composer.base]

# A altura do Ground Balance é relativa à cena. Se a IK perde um apoio, o
# integrador virtual pode descer mesmo com o pé físico apoiado. Reancorar só a
# referência antes que os raios das solas comecem abaixo da superfície real.
func reconcile_ground_reference()->void:
    if core.active_support.is_empty() or not balance.contacts.is_empty():return
    var model:Node3D=$Model
    var sole:Vector3=sk.to_global((Vector3(rest_soles.l)+Vector3(rest_soles.r))*.5)
    sole.y+=balance.height-model.position.y
    var nearest:=INF
    var floor_y:float=sole.y
    for role in core.active_support:
        var body=core.bodies[role]
        var normal:Vector3=body.support_normal
        if not is_instance_valid(body.support_body) or normal.y<.65:continue
        var offset:Vector3=sole-body.support_point
        var horizontal:=Vector2(offset.x,offset.z).length_squared()
        if horizontal>=nearest:continue
        nearest=horizontal
        floor_y=body.support_point.y-(offset.x*normal.x+offset.z*normal.z)/normal.y
    var depth:float=floor_y-sole.y
    if depth<=core.leg*profile.contact_band:return
    balance.height+=depth
    balance.velocity=maxf(0.,balance.velocity)
    reference_floor_corrections+=1
    if depth>core.leg*.5:push_warning("Referência abaixo do apoio medido: %.3f m"%depth)

func observe_recovery(dt:float)->void:
    var held:=drag_id!=-2 or not second_grip.is_empty()
    var pelvis:Vector3=core.bodies.pelvis.global_position
    var height:float=(pelvis.y-$Ground.global_position.y)/core.leg
    var up:float=(core.bodies.chest.global_position-pelvis).normalized().y
    var target_upright:=composer.base<6
    if mode==ReferenceMode.CUSTOM:
        target_upright=not pose_draft.is_empty() and absf(pose_draft.angles.pelvis.x)<45. and pose_draft.travel.y>-.56
    if held or not target_upright or mode==ReferenceMode.FREE or core.state in [2,3] or movement==7:
        stop_recovery()
        if held:
            recovery_attempts=0
            recovery_blocked=false
        return
    var grounded:=not core.active_support.is_empty()
    var foot:bool="foot_l" in core.active_support or "foot_r" in core.active_support
    var low:bool=up<.52 or (height<.56 and composer.base in [0,3,4])
    var settled:bool=grounded and foot and up>.85 and height>.80 and core.bodies.pelvis.linear_velocity.length()<core.leg*.55
    upright_time=upright_time+dt if settled else maxf(0.,upright_time-2.*dt)
    if upright_time>.45:
        if recovering and recovery_time>.75:stop_recovery()
        if not recovering:
            recovery_blocked=false
            recovery_attempts=0
            # Estado 4 forcado por select_base(0) com a pelve baixa (R3):
            # sem Recovery ativa, ninguem o devolve — com o corpo assentado
            # em pe, o estado 4 forcado e obsoleto e sai para o ativo.
            if core.state==4:select_state(1)
    if recovering:
        recovery_time+=dt
        if recovery_time>5.5:
            stop_recovery()
            recovery_blocked=recovery_attempts>=2
        return
    var count_down:=grounded and low
    # Saida do chao (R3): durante a transicao para uma base de pe, o corpo
    # ainda esta deitado e o gap de pose e grande por construcao — nao e
    # queda, e a Recovery nao pode reiniciar a transicao. A origem e o
    # chao quando a pelve fotografada no inicio da transicao estava baixa
    # (mesmo limiar que forca o estado 4 em select_base); o flag
    # floor_pose nao serve aqui, porque o latch ja o limpou na saida.
    var _from_floor:=false
    if not transition_from.is_empty() and transition_from.has("pelvis"):
        _from_floor=(Vector3(transition_from.pelvis).y-$Ground.global_position.y)<core.leg*.58
    if _from_floor:
        count_down=false
    if positions.active():
        # A estação já pede tronco baixo (`rear`, `stand_lean`). Isso não é
        # queda. Queda é o corpo sair da referência ou perder o chão de fato.
        var ref_delta:Vector3=solver.pose("chest").origin-solver.pose("pelvis").origin
        ref_delta=sk.global_transform.basis*ref_delta
        var ref_up:=1.
        if ref_delta.length_squared()>.0001:ref_up=ref_delta.normalized().y
        var pelvis_vy:float=core.bodies.pelvis.linear_velocity.y
        var falling:bool=not grounded and pelvis_vy<-.45*core.leg
        var pose_gap:=absf(up-ref_up)
        var on_seat:=false
        if seat.visible:
            for role in core.active_support:
                if str(role).begins_with("thigh") and core.bodies[role].support_body==seat:
                    on_seat=true
                    break
        # Sentar dobra o tronco antes da referência. Com o banco ou os pés
        # ainda segurando, e a pelve já na altura do assento, isso não é queda.
        # Abaixo do banco a recuperação continua livre: é ela que levanta.
        var seat_top:float=$Ground.global_position.y+0.55*core.leg
        if positions.id=="chair" and hip_clears_seat(pelvis.y,seat_top) and not falling and (on_seat or (foot and pelvis_vy>-.35*core.leg)):
            count_down=false
        elif pose_gap<.28 and not falling:
            count_down=false
        elif foot and grounded and pelvis_vy>-.20*core.leg and pose_gap<.40:
            count_down=false
        elif falling and pose_gap>.50:
            count_down=true
    down_time=down_time+dt if count_down else maxf(0.,down_time-2.*dt)
    if down_time<.18 or recovery_blocked:return
    upright_time=0.
    recovering=true
    recovery_time=0.
    recovery_attempts+=1
    prior_motor_state=core.state
    select_state(4)
    # Reposicionar só o esqueleto de referência na região onde ocorreu o impacto.
    var shift:=pelvis-sk.to_global(sk.get_bone_global_rest(solver.bones.pelvis).origin)
    shift.y=0.
    sk.global_position+=shift
    balance.contacts.clear()
    start_pose_transition()
    transition_from.pelvis=core.physical_pose("pelvis").origin
    for role in core.ids:
        transition_from.rotations[role]=core.skin.get_bone_pose_rotation(core.ids[role])
    transition_duration=1.25

func select_base(index:int)->void:
    if ready_to_pose:stop_recovery()
    recovery_attempts=0
    recovery_blocked=false
    floor_entry_time=0.
    rise_from_knees=1.15 if composer.base==6 and index in [7,8] else 0.
    if ready_to_pose:start_pose_transition()
    observation_time=0.
    composer.select_base(index)
    if index==0 and ready_to_pose and core.state in [0,1] and core.bodies.pelvis.global_position.y<core.leg*.58:
        select_state(4)
    if index==5:
        select_reference_mode(ReferenceMode.CUSTOM)
    else:
        select_reference_mode(ReferenceMode.AUTOMATIC)
        select_move(6 if index==1 else (1 if index==4 else 0))
    if ready_to_pose and (index>=6 or core.floor_pose):
        var seconds:=1.15
        # Deitada e de bruços, vindas de pé, precisam de tempo para soltar
        # os pés. Sem isso o tronco para dobrado e a pelve não chega ao chão.
        if positions.id=="surface":seconds=3.4
        elif positions.id=="prone":seconds=2.6
        transition_duration=maxf(transition_seconds,seconds)
    interface.refresh_actions()

func tick(dt:float)->void:
    _raise_before_chair()
    if rise_from_knees>0.:
        rise_from_knees=maxf(0.,rise_from_knees-dt)
        super(dt)
        if rise_from_knees==0.:
            start_pose_transition()
            transition_duration=1.2
        return
    if composer.base<6:
        reconcile_ground_reference()
        super(dt)
        return
    # Reutiliza o rig e o compositor. A referência global pode girar no chão;
    # os limites relativos de ombro, quadril, joelho e coluna continuam ativos.
    # A referencia de piso ancora na origem do mundo — menos na variante
    # `chair_lean`, onde o apoio e o assento: ancorar na origem arrastava o
    # corpo 0,35 m para a frente do assento e ele caia sem apoio nenhum
    # (sonda R6-4e: pelve -0,20 -> +0,03, apoios [] desde +120 q). Na variante
    # a origem fica sob o centro do assento; a altura vem do `fit`.
    if positions.id=="chair_lean":
        $Model.position=Vector3(seat.global_position.x,0.,seat.global_position.z)
    else:
        $Model.position=Vector3.ZERO
    floor_entry_time+=dt
    var unloading:=1.-smoothstep(.8,1.85,floor_entry_time)
    # Burnice (R2): este ramo só corre nas bases de piso (base>=6); no boot
    # livre (base 0) ele não roda — o `tick` desvia para `super(dt)` antes
    # daqui. A rampa abaixo vale para a entrada no piso, não para o boot.
    if _is_burnice():
        unloading*=smoothstep(0.,2.,floor_entry_time)
    var kneeling:=composer.base==6
    var prone:=composer.base==8
    # A referência de bruços com apoio nos próprios joelhos (D1/R2) é da
    # BUBUROSTO; na Rosé (legada) a referência fica a original — os
    # sinais de quadril, coluna e balanço de braço invertem com a frente
    # do rig, e espelhar cada um arriscaria a pose legada.
    var bubu:=rig_front_sign()>0.
    var request:=preview.duplicate()
    for key in request:request[key]=Vector3.ZERO
    for side in ["l","r"]:
        request["arm_"+side]=Vector3(24.,48. if prone else 20.,0.)
        # De bruços a BUBUROSTO tem o peito a ~136° da vertical: com o
        # balanço de 42° os braços apontavam para baixo-trás (palmas a
        # 0,25 m, atrás dos ombros). 120° os põe retos para baixo, mãos
        # no chão sob os ombros, escorando o peito.
        request["swing_"+side]=Vector3(((120. if bubu else 42.) if prone else 0.),0.,0.)
        # De bruços com apoio nos próprios joelhos (D1/R2, BUBUROSTO):
        # coxas como escora da pelve, joelhos no chão, canelas deitadas
        # atrás. A referência antiga (perna quase reta, joelho ≈8°)
        # brigava com a geometria que o corpo encontra (joelho assentado
        # ~112°, flex_error −1,82 rad).
        if bubu:
            # Burnice (R2): o request em pé -4°/8° deixava o joelho
            # dobrado 21,6° no assentamento de piso (pelve -19 mm pela
            # física, com pés plantados a perna tem de encurtar). Em pé
            # ela pede 0°/0°; a BUBUROSTO mantém -4°/8°. Vale só para a
            # entrada no piso (base>=6); o boot livre não passa por aqui.
            var stand_hip:=-4. if not _is_burnice() else 0.
            var stand_knee:=8. if not _is_burnice() else 0.
            request["hip_"+side]=Vector3(-12. if kneeling else (-86. if prone else stand_hip-52.*unloading),0.,0.)
            request["knee_"+side]=Vector3(108. if kneeling else ((108.-44.*unloading) if prone else stand_knee+56.*unloading),0.,0.)
            request["ankle_"+side]=Vector3(-20. if kneeling or prone else 0.,0.,0.)
        else:
            request["hip_"+side]=Vector3(-12. if kneeling else -4.-(12. if prone else 52.)*unloading,0.,0.)
            request["knee_"+side]=Vector3(108. if kneeling else 8.+56.*unloading,0.,0.)
            request["ankle_"+side]=Vector3(-20. if kneeling else 0.,0.,0.)
    request.head=Vector3(-8.,20. if prone else 0.,0.)
    if prone and bubu:
        # Tronco estendido para a frente e para baixo, peito apoiado: a
        # coluna desce do quadril elevado até o chão, sem dobra de quadril.
        # Lombar e peito vão ao limite (26°/29°) para o peito chegar
        # perto do chão com a pelve a 0,45 m.
        request.lumbar=Vector3(26.,0.,0.)
        request.chest=Vector3(29.,0.,0.)
        # S25 item 3 (varredura): a cabeca deitada no chao (V4) e os
        # bracos estendidos para a frente, ao lado da cabeca. O default
        # (swing 120, cabeca -8) punha as maos retas para baixo sob os
        # ombros, escorando o peito, e a cabeca pendurada (cabeca_y
        # 0,13-0,14 m). O tronco ja esta no limite da banda postural
        # (-0,51, banda ate -0,55) — a cabeca tem de chegar ao chao por
        # flexao do pescoco e pelos bracos, nao baixando o tronco.
        # P1 (swing 150, cabeca +10): bracos para a frente (maos 29-32 cm
        # em direcao a cabeca) mas a cabeca nao desceu (0,143 m).
        # P2 (swing 150, cabeca +30, limite 28): cabeca 0,124 m.
        # P3: cabeca no limite (28 de pitch, 40 de yaw — virada de lado):
        # bracos ao lado da cabeca (maos 30-33 cm em direcao a cabeca, no
        # chao), rosto de lado (rosto_up 0,08, nao visivel de frente) e
        # cabeca a 0,128 m (antes 0,13-0,14 m, rosto visivel, bracos sob
        # os ombros escorando o peito). P4 (head_limit 28 -> 45 deg) NAO
        # desceu a cabeca (0,127 m) — o pescoco nao era o limite; o piso
        # geometrico e o peito a 0,26 m (tronco -0,53, banda ate -0,55) +
        # o pescoco pendurado. O head_limit foi revertido. A cabeca ficar
        # a 2-3 cm do chao (e nao encostada) e o limite desta geometria:
        # o peito na cama (V4) pediria tronco ~-0,77, fora da banda
        # postural — decisao do dono se quiser ir alem.
        for side in ["l","r"]:
            request["swing_"+side]=Vector3(150.,0.,0.)
        request.head=Vector3(28.,40.,0.)
        if _is_burnice():
            # Measured on this mesh (leg 0.972): lumbar 26/chest 29 left the
            # trunk on the -0.55 edge and the head in active_support.
            # Less flexion keeps the trunk inside the band and lifts the head.
            request.lumbar=Vector3(14.,0.,0.)
            request.chest=Vector3(14.,0.,0.)
            # Yaw +40 left face_up ~ -0.40. The turn that lifts the face is
            # the negative yaw; +100 fights it and the head flips. -70 is
            # the side that clears the floor. Trunk is untouched.
            request.head=Vector3(28.,-70.,0.)
    if positions.id=="chair_lean":
        # Variante da cadeira (N3/V2): ajoelhada, tronco quase horizontal
        # sobre o encosto. O encosto segura os antebracos e o peito. Os
        # bracos vao para a frente para alcancar o topo do encosto antes
        # do tronco terminar de inclinar — sem eles o tronco balanca de
        # volta a 69° porque nao ha apoio a frente (R6/N3).
        # A inclinacao entra em rampa depois do ajoelhar assentar: com a
        # inclinacao total desde a transicao, o tronco puxava os joelhos
        # para tras do assento antes de eles plantarem (um joelho ficava
        # fora, o corpo rolava). A rampa vai de 1 s a 3 s apos a entrada.
        var lean_ramp:=smoothstep(1.0,3.0,floor_entry_time)
        request.lumbar=Vector3(26.,0.,0.)*lean_ramp
        request.chest=Vector3(29.,0.,0.)*lean_ramp
        # A flexao da coluna sozinha inclina o eixo do tronco ~17° (a
        # origem do peito se move pouco com a rotacao da lombar); para o
        # tronco chegar perto da horizontal falta a inclinacao da pelve.
        # R6 parte 3 item 1 (a): a pelve vai ao novo limite da BUBUROSTO
        # (58°, rig/buburosto.tres; a Rosé fica nos 28° do default) e o
        # quadril compensa (-12° -> -70°) para as coxas e os joelhos
        # ficarem no assento. Soma: 58° de pelve + ~17° de coluna sobre
        # os 74° do ajoelhar -> ~-1° da horizontal na referencia, ou
        # seja, tronco ~0° com a folga medida de ~6°. Medir na sonda.
        request["pelvis"]=Vector3(58.,0.,0.)*lean_ramp
        # R6 parte 2 item 2: abertura lateral do quadril (+12 na
        # esquerda, -12 na direita: a BUBUROSTO olha para +Z, o lado
        # esquerdo e +X, e a rotacao em Z move o pe para +X). Medido:
        # sem ela o corpo tomba para a frente e colapsa (tronco ~2°,
        # pelve 0,72, joelhos fora do assento); com ela os joelhos
        # plantam separados e simetricos e a pelve fica em cima
        # (0,97 m). Constante desde a entrada: a dobra acontece nos
        # primeiros ~120q, antes da rampa.
        for side in ["l","r"]:
            var splay:=12. if side=="l" else -12.
            request["hip_"+side]=Vector3(-12.-58.*lean_ramp,0.,splay)
        # Bracos para a frente e para baixo, sobre o topo do encosto. O
        # `swing` gira a direcao do braco em torno do eixo direito do peito:
        # com o tronco ereto, 120° (valor da de brucos) aponta os bracos
        # para cima — na de brucos o tronco esta horizontal e o mesmo valor
        # aponta para o chao; 75° aponta para a frente na horizontal e as
        # maos passavam 0,2 m acima do topo. Aqui o tronco parte ereto:
        # 45° aponta os bracos para a frente e para baixo (~31°), para o
        # topo do encosto (R6/N3).
        for side in ["l","r"]:
            request["arm_"+side]=Vector3(24.,20.,0.)
            request["swing_"+side]=Vector3(0.,0.,0.)
        # Trava de deriva da pelve (N3): o tronco inclinado empurra a pelve
        # fisica 0,17 m para tras do centro do assento e os joelhos
        # escorregam para a borda traseira (sonda R6-4o: referencia em
        # -0,336, fisica em -0,504). O `travel` puxa a referencia para a
        # frente do quanto a pelve esta atras do centro do assento, no
        # espaco do esqueleto; quando a pelve chega ao centro o erro zera.
        # Alvo no centro do assento: um alvo 0,10*leg a frente nao
        # adiantou (sonda R6-4s: pelve so chegou a -0,37, tronco 38,9°) —
        # o atraso de rastreio absorve o deslocamento e o tronco fica
        # pior. O centro e o melhor compromisso medido (R6-4r).
        # R6 parte 2 item 2: limite da trava 0,20*leg -> 0,35*leg,
        # entrando com a rampa. O limite antigo satura (a referencia
        # fica 0,25 m a frente da pelve fisica e nao puxa mais); um
        # limite maior deixa a referencia ir mais a frente e a mola
        # puxar a pelve com mais forca para cima do centro do assento.
        # Com o limite forte desde a entrada o corpo cai de cara na
        # transicao (tronco -71° a +360q: a referencia foge para a
        # frente enquanto as pernas ainda dobram); entrar com a rampa
        # segura a pelve depois do ajoelhar assentar (tronco minimo
        # 24°, sem queda de cara).
        var seat_center:=Vector3(seat.global_position.x,0.,seat.global_position.z)
        var pelvis_err:Vector3=seat_center-core.bodies.pelvis.global_position
        pelvis_err.y=0.
        request["travel"]=sk.global_basis.inverse()*pelvis_err.limit_length((0.20+0.15*lean_ramp)*core.leg)
    if positions.id=="rear":
        # R6 parte 4 item (d): curvada sobre os joelhos (V5-C1/C4) —
        # base 6 em vez de 3. Tronco ~45° com a pelve inclinada (30°)
        # + coluna (12°/14°), joelhos no chão pelo `fit` de ajoelhar,
        # braços no default do piso. A inclinação entra em rampa como
        # no chair_lean (1–3 s), para os joelhos plantarem antes de o
        # tronco inclinar; o quadril compensa (-12° -> -42°) para as
        # coxas ficarem verticais com a pelve inclinada.
        # Medido (sonda r6p4-4-rear2, 2 corridas, 12 visitas): tronco
        # assentado 28–35°, oscilação lenta até ~53°, média ~40°
        # (alvo ~45° no pico/média, não no assentado); joelhos
        # 106–113°, joelho_y 0,07–0,12 m, pés 2, mãos 0.
        # Variantes testadas e descartadas (ver R6P4_4_REAR_GEOMETRY.md):
        # V2 `fore_*` ignorado (apply_arm não lê a chave); V3 cotovelo
        # 90° sobe as mãos 5–15 cm mas não as dobra à frente (o alvo da
        # mão fica na linha do braço); V4 pelve 38°/cotovelo 120°
        # alarga a oscilação (assentado 32–47°) e levanta pés (pes 0–1
        # em amostras) sem centrar o assentado em 45°.
        var rear_ramp:=smoothstep(1.0,3.0,floor_entry_time)
        request["pelvis"]=Vector3(30.,0.,0.)*rear_ramp
        request.lumbar=Vector3(12.,0.,0.)*rear_ramp
        request.chest=Vector3(14.,0.,0.)*rear_ramp
        request.head=Vector3(-10.,0.,0.)*rear_ramp
        for side in ["l","r"]:
            request["hip_"+side]=Vector3(-12.-30.*rear_ramp,0.,0.)
        # S25 item 2: bracos dobrados a frente (V5), sem apoio de peso. O
        # default do piso (24,20,0)/swing 0 os deixava pendurados ao lado
        # do corpo (maos 33-38 cm abaixo do peito, a altura do joelho;
        # sonda s25-probe-arms2-rear-baseline). Varredura: S1 (60,45)
        # maos 17-18 cm abaixo do peito, 26-32 cm a frente, no ar
        # (y 0,34-0,35); S2 (90,90) maos 8 cm ACIMA do peito (alto
        # demais); S3 (75,60) maos 8-9 cm abaixo do peito, 26-33 cm a
        # frente. S3 e o melhor alvo, mas desloca o centro de massa para
        # a frente e amplia a oscilacao lenta da traseira (pelve
        # pico-a-pico 4,0 -> 15,5 mm, acima da barra de 15 mm do teste
        # de tremor). Fica o S1: maos dobradas a frente, sem regredir o
        # tremor. (G1 (40,30) foi tentado na regressao S25: nao recupera
        # o tronco do rear apos transicao e deixa as maos baixas demais,
        # -274/-305 mm — descartado. Bracos em repouso tambem foram
        # testados: o tronco do rear apos transicao quase nao muda
        # (0,21/0,00/0,11 contra 0,23/0,04/0,29) — o alvo de bracos nao
        # e a causa da dobra.)
        for side in ["l","r"]:
            request["arm_"+side]=Vector3(24.,60.,0.)
            request["swing_"+side]=Vector3(45.,0.,0.)
        if _is_burnice():
            # Trunk settled at 57 deg (target ~45). Scale her lean only.
            var rear_k:=0.70
            request["pelvis"]=Vector3(30.,0.,0.)*rear_ramp*rear_k
            request.lumbar=Vector3(12.,0.,0.)*rear_ramp*rear_k
            request.chest=Vector3(14.,0.,0.)*rear_ramp*rear_k
            request.head=Vector3(-10.,0.,0.)*rear_ramp*rear_k
            for side in ["l","r"]:
                request["hip_"+side]=Vector3(-12.-30.*rear_ramp*rear_k,0.,0.)
    if positions.id=="oral":
        # Sob a mesa: o tronco recua um pouco para o queixo poder subir até o
        # limite do pescoço; o grip da estação só refina por cima da referência.
        request.chest=Vector3(-3.,0.,0.)
        request.head=Vector3(-30.,0.,0.)
        # S25 item 2 (varredura): a mao dela na peca (V7, uma mao). O
        # default do piso (24,20,0)/swing 0 deixava a mao L do jogo 48 cm
        # da boca, pendurada ao lado do corpo (sonda
        # s25-probe-arms2-oral-baseline). O1 (120,90,0)/swing 45 subiu a
        # mao 22 cm acima do peito mas 10 cm para tras (o swing gira o
        # braco para tras quando a elevacao e alta) — distancia 38 cm.
        # O2 (150,120,0)/swing 0: mao 18 cm acima do peito, 7,5 cm a
        # frente, 21 cm para o lado — distancia 21 cm (o alvo da mao nao
        # alcanca a linha media: a direcao do braco sempre aponta para
        # fora; 21 cm e o piso do mecanismo). O3 (150,90,0): alcance
        # maior empurra a mao para fora (31 cm) — distancia 33 cm.
        # So a mao L do jogo (= anatomica direita); a outra fica em
        # repouso.
        request["arm_l"]=Vector3(150.,120.,0.)
        request["swing_l"]=Vector3(0.,0.,0.)
    elif positions.id=="surface":
        # Deitada no chão, pernas quase retas. O encolhimento genérico do
        # deitar, somado à cadeira, deixava o quadril dobrado fora do chão.
        request.head=Vector3(-18.,0.,0.)
        request["arm_l"]=Vector3(40.,16.,0.)
        request["arm_r"]=Vector3(40.,16.,0.)
        request["hip_l"]=Vector3(-6.,0.,0.)
        request["hip_r"]=Vector3(-6.,0.,0.)
        request["knee_l"]=Vector3(4.,0.,0.)
        request["knee_r"]=Vector3(4.,0.,0.)
    composer.apply(request,core.leg)
    # C4/R2 — pé no chão por IK, TENTADO e REVERTIDO (três variantes
    # medidas): o IK de perna (solve_leg) foi feito para pelve ereta e
    # com a pelve a ~90° a solução de pitch vira de forma assimétrica
    # (sola REF 0,22/−0,20, pé físico esquerdo a 0,20 m) ou estica o
    # joelho a 4° e derruba a pelve a 0,16 m (peso 1,0). Com peso 0,3 a
    # janela direta melhora, mas o chest_close→prone fica com os pés
    # a 0,20 m e a referência de joelho cai para ~81° (alvo 108°). FK
    # puro + memória de perna (postural_memory) ficam; o alvo de pé no
    # chão precisa de um solver de cadeia fechada de verdade, fora do
    # escopo da R2.
    var plant:=Vector2.ZERO
    solver.apply(request,plant,dt)
    var pelvis:=solver.pose("pelvis")
    if not kneeling:
        var lying:=Basis(Vector3.RIGHT,-PI*.5)
        # Rx(-90°) deita de bruços. O meio-giro põe o peito para cima.
        # −8° deixa o tronco de costas perto de −0,22 e a pelve na faixa.
        # −12° punha a referência em 0,28 m e o corpo oscilava até ~0,35 m.
        if not prone:
            lying=Basis(Vector3.BACK,PI)*lying
            lying=Basis(Vector3.RIGHT,deg_to_rad(-8.))*lying
        else:
            # O Rx(-90°) foi autorado para a Rosé, cuja frente no
            # esqueleto é -Z: nela ele deita de bruços, cabeça para a
            # frente. Na BUBUROSTO a frente é +Z — o mesmo giro a deita
            # de costas, cabeça para trás (medido: peito_alvo_z para
            # cima, cabeça-pelve z -0,33), a origem do corpo "enrolado"
            # do P0. O ramo de bruços espelha o giro pelo sinal da
            # frente do rig (Rosé fica idêntico a antes); o ramo de
            # deitada (base 7) fica como está.
            var s:=rig_front_sign()
            lying=Basis(Vector3.RIGHT,s*PI*.5)
            # A Rosé deita com o tronco 20° acima da horizontal (Rx-70°);
            # na BUBUROSTO o tronco parte da horizontal (Rx+90°) para a
            # flexão da coluna levar o peito ao chão sem baixar a pelve.
            var pitch_deg:=0. if s>0. else 20.
            lying=Basis(Vector3.RIGHT,s*deg_to_rad(-pitch_deg))*lying
        pelvis.basis=lying*pelvis.basis
        sk.set_bone_global_pose(solver.bones.pelvis,pelvis)
    fit_floor_reference(kneeling)
    balance.contacts.clear()

func fit_floor_reference(kneeling:bool,lift_only:=false)->void:
    var pelvis:=solver.pose("pelvis")
    var lowest:=INF
    var ground:Node3D=$Ground
    var normal:=ground.global_basis.y.normalized()
    var prone_fit:=positions.id=="prone" and rig_front_sign()>0.
    for role in core.bodies:
        if kneeling and role not in ["shin_l","shin_r","thigh_l","thigh_r"]:continue
        # De bruços com apoio nos joelhos (D1/R2, só BUBUROSTO): a altura
        # da pelve de referência segue as pernas (canelas no chão), não o
        # tronco — a escora de coxa sustenta o quadril elevado e o peito
        # desce por flexão da coluna, não por baixar a pelve.
        if not kneeling and prone_fit and role not in ["pelvis","shin_l","shin_r"]:continue
        if not kneeling and not prone_fit and role not in ["head","pelvis","lumbar","chest"]:continue
        var shape:CollisionShape3D=core.bodies[role].get_child(0)
        var frame:Transform3D=sk.global_transform*solver.pose(role)*core.offsets[role]*shape.transform
        lowest=minf(lowest,core.support_coordinate(shape.shape,frame,normal))
    var floor_coordinate:=normal.dot(ground.global_position)
    # Na variante `chair_lean` (N3) os joelhos assentam no topo do assento,
    # nao no chao: a referencia sobe o que o assento sobe. O assento ja esta
    # posicionado por `place_pose_support` quando o `tick` de piso roda.
    if positions.id=="chair_lean" and seat.visible:
        floor_coordinate=seat.global_position.y+0.05*core.leg
    var clearance:=0.
    if not transition_from.is_empty() and not kneeling and not lift_only:
        var amplitude:=.16
        if positions.id=="surface":amplitude=.28
        elif positions.id=="prone":amplitude=.42
        clearance=sin(PI*clampf(transition_elapsed/transition_duration,0.,1.))*amplitude*core.leg
    # Se ainda está de bruços quando a pose pedida é de costas, um segundo
    # alívio curto deixa o giro acabar. Não fica ligado depois que o tronco deita.
    if positions.id=="surface" and not kneeling and floor_entry_time>transition_duration and floor_entry_time<transition_duration+2.2:
        var hip:Vector3=core.bodies.pelvis.global_position
        var chest:Vector3=core.bodies.chest.global_position
        if (chest-hip).normalized().dot(Vector3.UP)>0.20:
            clearance=maxf(clearance,.18*core.leg)
    var shift:=floor_coordinate-lowest-core.leg*.002+clearance
    if lift_only:shift=maxf(0.,shift)
    pelvis.origin+=sk.global_basis.inverse()*normal*shift
    sk.set_bone_global_pose(solver.bones.pelvis,pelvis)
    solver.calculate_mass()

func adjust_reference(dt:float)->void:
    super(dt)
    if positions.id!="low_front":
        _low_chest_latched=false
    # S25 feedback item 2: o deslocamento da referencia pelo
    # `support_response` foi desligado (ver o comentario original do item
    # 2: realimentacao que bombeava as poses em pe). Uma restauracao
    # escopada ao piso (base>=6) foi tentada na regressao S25 e
    # descartada: o `adaptive_stance` so e true nas bases [0,2,3]
    # (linha do `core.adaptive_stance=...`), entao o bloco nunca
    # correria no piso — e a suite postural repetiu os mesmos valores.
    # A dobra do tronco do rear apos transicao vem do alvo de bracos
    # do rear (centro de massa para a frente), nao daqui.
    if composer.base==2:preview.travel.y-=balance.length_scale*.27
    if composer.base==3:
        preview.lumbar=Vector3(17.,0.,0.)
        preview.chest=Vector3(12.,0.,0.)
    if recovering:
        var flex:=1.-smoothstep(.35,1.75,recovery_time)
        preview.travel.y-=core.leg*.28*flex
        preview.lumbar.x+=16.*flex
        preview.arm_l+=Vector3(26.,32.,0.)*flex
        preview.arm_r+=Vector3(26.,32.,0.)*flex
    # Na traseira o tronco desce pouco e a bacia recua. O acréscimo antigo
    # (lombar +15 e peito +24 sobre a base 3, mais 5 cm à frente) passava do
    # que o apoio dos pés segura: em menos de 80 quadros a pelve perdia o
    # chão com a referência ainda em pé. A base 3 já inclina; isto só marca
    # a apresentação sem tirar o centro de massa da base.
    if positions.id=="rear" and not recovering:
        preview.lumbar+=Vector3(6.,0.,0.)
        preview.chest+=Vector3(8.,0.,0.)
        preview.head+=Vector3(-6.,0.,0.)
        preview.travel+=Vector3(0.,-.012,.015)*core.leg
    # Mesma inclinação da oral quando a base não é de piso (a base 6 já a
    # resolve em `tick`). Mantida aqui para a referência não brigar com o grip.
    # (A oral é base 6 — os braços dela vão no ramo de piso de `tick`, não
    # aqui: um override de braço aqui não teria efeito.)
    if positions.id=="oral" and not recovering:
        preview.chest+=Vector3(-3.,0.,0.)
        preview.head+=Vector3(-30.,0.,0.)
    # Distinção das apresentações em pé e inclinada. Só a referência do
    # compositor: nenhum deslocamento que tire os pés do chão.
    if positions.id=="stand_lean" and not recovering:
        preview.lumbar+=Vector3(16.,0.,0.)
        preview.chest+=Vector3(18.,0.,0.)
        preview.head+=Vector3(-6.,0.,0.)
        if _is_burnice():
            # Settled at 31 deg (target 45-70) with the arms at rest.
            preview.lumbar+=Vector3(24.,0.,0.)
            preview.chest+=Vector3(22.,0.,0.)
            # Spine flexion saturates near 42 deg. A small pelvis pitch
            # is the remaining request that still leaves the feet planted.
            preview["pelvis"]=Vector3(12.,0.,0.)
            preview.arm_l=Vector3(22.,110.,0.)
            preview.arm_r=Vector3(22.,110.,0.)
            preview["swing_l"]=Vector3(55.,0.,0.)
            preview["swing_r"]=Vector3(55.,0.,0.)
    elif positions.id=="low_front" and _is_burnice() and not recovering:
        # Base 2 stays the squat (feet planted, pelvis ~0.60 m). Both arms
        # rise toward the mouth so a one-sided grip does not yaw the trunk.
        # Same reach that puts the oral hand on the shaft. Both arms, so the
        # trunk is not torqued by a single grip.
        preview.arm_l=Vector3(150.,120.,0.)
        preview.arm_r=Vector3(150.,120.,0.)
        preview["swing_l"]=Vector3(0.,0.,0.)
        preview["swing_r"]=Vector3(0.,0.,0.)
        # Yaw stays 0 until the chin is up. A negative request during
        # entry leaves that basin and the chest runs to +30. Once the
        # face is up the cold hold is about -6°, and it stays latched
        # so a later dip in face_up does not flip the request back to 0.
        preview.chest=Vector3(0.,0.,0.)
        if core!=null and core.bodies.has("head") and core.bodies.head.global_basis.z.dot(Vector3.UP)>0.90:
            _low_chest_latched=true
        if _low_chest_latched:
            preview.chest=Vector3(0.,-6.,0.)
        # Same chin-up request as oral. Without it the neck sits on the
        # +28 stop and the hand never reaches the shaft.
        preview.head=Vector3(-30.,0.,0.)
    elif positions.id=="chest_close" and not recovering:
        preview.head+=Vector3(-14.,0.,0.)
        if _is_burnice():
            # Reference footage does not put her hands on the breasts; those
            # are the partner's floating hands. Game L is her anatomical right
            # (raised beside the head). Game R stays at her side.
            preview.arm_l=Vector3(136.,28.,0.)
            preview.arm_r=Vector3(18.,22.,0.)
            preview["swing_l"]=Vector3(8.,0.,0.)
            preview["swing_r"]=Vector3(0.,0.,0.)
        else:
            # S25 item 2 (varredura): as maos dela nos seios (V11, titjob).
            # O default de repouso as deixava 42 cm dos seios, penduradas ao
            # lado do corpo. C1 (60,90,0)/swing 60 as subiu ate a altura do
            # peito e 16 cm a frente, mas 34 cm para os lados (elevacao alta
            # espalha os bracos) — distancia 40 cm. C2 (20,120,0)/swing 90:
            # 17 cm para os lados, 4 cm acima, 17 cm a frente — distancia
            # 25 cm. C3 (10,128,0)/swing 90: 15 cm para os lados, 3 cm acima,
            # 16 cm a frente — distancia 23 cm (o piso do mecanismo: o
            # ombro esta 15 cm para o lado e a direcao do braco sempre aponta
            # para fora; as maos ficam nas laterais dos seios).
            preview.arm_l=Vector3(10.,128.,0.)
            preview.arm_r=Vector3(10.,128.,0.)
            preview["swing_l"]=Vector3(90.,0.,0.)
            preview["swing_r"]=Vector3(90.,0.,0.)
    var base_height:float=preview.travel.y
    composer.apply(preview,balance.length_scale)
    last_action_height=(preview.travel.y-base_height)/balance.length_scale

var observation_time:=0.
var custom_soles:Dictionary={}
var custom_ik_weight:=0.
var last_action_height:=0.

func observe_actions()->void:
    var leg:float=core.leg
    var pelvis:Vector3=core.physical_pose("pelvis").origin
    var feet:=0
    var down:=1.
    var up:=1.
    for side in ["l","r"]:
        var foot_role:String="foot_"+side
        if not foot_role in core.active_support:continue
        feet+=1
        var hip:Vector3=core.physical_pose("thigh_"+side).origin
        var knee:Vector3=core.physical_pose("shin_"+side).origin
        var foot:Vector3=core.physical_pose(foot_role).origin
        var a:=hip.distance_to(knee)
        var b:=knee.distance_to(foot)
        var horizontal:=Vector2(hip.x-foot.x,hip.z-foot.z).length_squared()
        var limits:Array=pose_reference.limits("shin_"+side)
        var max_angle:=maxf(absf(limits[0].x),absf(limits[1].x))
        var minimum:=a*a+b*b+2.*a*b*cos(deg_to_rad(max_angle))
        var base_height:=hip.y-foot.y-last_action_height*leg
        down=minf(down,(base_height-sqrt(maxf(0.,minimum-horizontal)))/leg)
        up=minf(up,(sqrt(maxf(0.,(a+b)*(a+b)-horizontal))-base_height)/leg)
    var outline:=core.support_outline(seat,true)
    var outside:=0.
    if outline.size()>=3:
        var hull:=Geometry2D.convex_hull(outline)
        var center:=Vector2(core.com.x,core.com.z)
        if not Geometry2D.is_point_in_polygon(center,hull):
            outside=INF
            for i in range(1,hull.size()):outside=minf(outside,center.distance_to(Geometry2D.get_closest_point_to_segment(center,hull[i-1],hull[i]))/leg)
    var seated:=false
    if seat.visible:
        var relative:=seat.to_local(pelvis)/leg
        seated=core.bodies.pelvis.support_body==seat or (absf(relative.x)<.43 and absf(relative.z)<.37 and relative.y<.42)
        if seated:
            var head:Vector3=core.bodies.head.global_position
            var query:=PhysicsRayQueryParameters3D.create(head,head+Vector3.UP*leg*.32,profile.ground_mask)
            var ceiling:=get_world_3d().direct_space_state.intersect_ray(query)
            if not ceiling.is_empty():up=minf(up,maxf(0.,(Vector3(ceiling.position).y-head.y)/leg-.12))
    var upright:float=(core.physical_pose("chest").origin-pelvis).normalized().dot(Vector3.UP)
    var authority:float=muscles.state_strength[core.state]
    if core.state==4:authority*=core.recovery_phase
    composer.context={"feet":feet,"seat":seated,"authority":authority,"upright":upright,"outside":outside,"down":maxf(0.,down),"up":maxf(0.,up),"free":mode==ReferenceMode.FREE}

func step_adjustment(side:String)->Vector3:
    return core.support_response.feet[side] if core.adaptive_stance else Vector3.ZERO

func tick_reference(dt:float)->void:
    observe_recovery(dt)
    var low_custom:bool=mode==ReferenceMode.CUSTOM and not pose_draft.is_empty() and absf(pose_draft.angles.pelvis.x)>48.
    # O latch de chao NAO se quebra na saida (C6 reverte a quebra da C2):
    # com a base-alvo < 6 o latch mantem o motor em modo chao durante a
    # transicao — o hold de chao segura os joelhos enquanto a referencia
    # sobe — e a guarda de Recovery (observe_recovery) impede o restart.
    # Quebrar o latch deslocava a fase do assentamento nas visitas de
    # pose (hotfix: cabeca 0,081 -> 0,196) e deixava o sentar apos prone
    # agachado (BUBUROSTO: chair 0,547). Com latch + guarda, o
    # prone->stand_lean fica em pelve_up 0,987, melhor que com a quebra.
    core.floor_pose=(recovering and (core.bodies.chest.global_position-core.bodies.pelvis.global_position).normalized().y<.78) or low_custom or (mode==ReferenceMode.AUTOMATIC and composer.base>=6) or (core.floor_pose and not transition_from.is_empty())
    core.hold_stance=positions.active() and positions.id in ["rear","stand_lean","chest_close","low_front","chair"]
    core.fold_knees=positions.active() and positions.id in ["chair","low_front"] and composer.base in [1,2]
    core.adaptive_stance=not recovering and mode==ReferenceMode.AUTOMATIC and composer.base in [0,2,3] and movement==0
    observation_time-=dt
    if observation_time<=0.:
        observe_actions()
        observation_time=.05
    composer.advance(dt)
    super(dt)
    # A rotação intermediária muda o ponto mais baixo do volume no piso.
    if mode==ReferenceMode.AUTOMATIC and composer.base in [7,8] and rise_from_knees==0. and not transition_from.is_empty():
        fit_floor_reference(false,true)
    if mode==ReferenceMode.AUTOMATIC and composer.base==1 and seat.visible:
        align_seated_reference()

func align_seated_reference()->void:
    var seat_shape:CollisionShape3D=seat.get_child(0)
    var seat_box:BoxShape3D=seat_shape.shape
    var pelvis:=solver.pose("pelvis")
    var shape:CollisionShape3D=core.bodies.pelvis.get_child(0)
    var frame:Transform3D=sk.global_transform*pelvis*core.offsets.pelvis*shape.transform
    var normal:=seat_shape.global_basis.y.normalized()
    var lateral:=seat_shape.global_basis.x.normalized()
    var forward:=seat_shape.global_basis.z.normalized()
    # O centro da pelve pode ficar à frente do assento com a pele ainda apoiada.
    var seat_center:=seat_shape.global_position
    if core.support_coordinate(shape.shape,frame,forward)>forward.dot(seat_center)+seat_box.size.z*.5:return
    if core.support_coordinate(shape.shape,frame,-forward)>(-forward).dot(seat_center)+seat_box.size.z*.5:return
    if core.support_coordinate(shape.shape,frame,lateral)>lateral.dot(seat_center)+seat_box.size.x*.5:return
    if core.support_coordinate(shape.shape,frame,-lateral)>(-lateral).dot(seat_center)+seat_box.size.x*.5:return
    var top:=normal.dot(seat_center)+seat_box.size.y*.5
    var bottom:float=core.support_coordinate(shape.shape,frame,normal)
    var shift:=clampf(top-bottom-core.leg*.002,0.,core.leg*.20)
    if shift<.0001:return
    pelvis.origin+=sk.global_basis.inverse()*normal*shift
    sk.set_bone_global_pose(solver.bones.pelvis,pelvis)
    for side in ["l","r"]:
        var foot:Transform3D=solver.foot_goals[side]
        solver.solve_leg(side,foot)
    solver.calculate_mass()

func compose_custom_reference(target:Dictionary)->Dictionary:
    custom_soles.clear()
    custom_ik_weight=0.
    if mode!=ReferenceMode.CUSTOM:return target
    var additions:=composer.offsets()
    if additions.is_empty():
        last_action_height=0.
        return target
    var result:=target.duplicate(true)
    var travel:Vector3=additions.get("pelvis",Vector3.ZERO)
    last_action_height=travel.y
    if travel.length_squared()>.00000001:
        pose_reference.apply(target)
        for side in ["l","r"]:
            if not "foot_"+side in core.active_support:continue
            var foot:=solver.pose("foot_"+side)
            custom_soles[side]=Transform3D(foot.basis,foot*profile.sole_for(side))
        result.travel=(Vector3(target.travel)+travel).clamp(Pose.TRAVEL_MIN,Pose.TRAVEL_MAX)
        custom_ik_weight=smoothstep(0.,.04,travel.length())
    for role in additions:
        if role!="pelvis":result.angles[role]=pose_reference.clamp_angles(role,result.angles[role]+additions[role])
    return result

func fit_custom_feet()->void:
    for side in custom_soles:
        var ids:Array=[solver.bones["thigh_"+side],solver.bones["shin_"+side],solver.bones["foot_"+side]]
        var authored:Array[Quaternion]=[]
        for id in ids:authored.append(sk.get_bone_pose_rotation(id))
        solver.solve_leg(side,custom_soles[side])
        for i in ids.size():
            var id:int=ids[i]
            sk.set_bone_pose_rotation(id,authored[i].slerp(sk.get_bone_pose_rotation(id),custom_ik_weight))

func request_action(key:String,enabled:bool,parameters:Dictionary={})->Dictionary:
    if not composer.actions.has(key):return {"accepted":false,"reason":"Ação desconhecida."}
    var before:Dictionary=composer.actions[key].duplicate()
    for field in parameters:
        if not composer.set_parameter(key,field,parameters[field]):
            composer.actions[key]=before
            return {"accepted":false,"reason":"Parâmetro inválido: "+str(field)}
    var accepted:=composer.enable(key,enabled)
    if not accepted:composer.actions[key]=before
    interface.refresh_actions()
    return {"accepted":accepted,"reason":composer.blocked_reason}

func action_state()->Dictionary:
    var result:=composer.snapshot()
    result.transition={"active":not transition_from.is_empty(),"progress":clampf(transition_elapsed/maxf(.001,transition_duration),0.,1.) if not transition_from.is_empty() else 1.}
    return result

func select_reference_mode(value:int)->void:
    super(value)
    observation_time=0.
    if value==ReferenceMode.CUSTOM:composer.select_base(5)
    elif value==ReferenceMode.AUTOMATIC and composer.base==5:composer.base=1 if automatic_movement==6 else (4 if automatic_movement==1 else 0)
    interface.refresh_actions()

func restore_original()->void:
    select_base(0)

func read_number(section:String,key:String,fallback:float,lo:float,hi:float)->float:
    var value=preferences.get_value(section,key,fallback)
    return clampf(value,lo,hi) if (value is float or value is int) and is_finite(float(value)) else fallback

func select_character(id:String)->bool:
    if ready_to_pose:cancel_gestures()
    return character_manager.switch_to(self,id)

func apply_graphics()->void:
    get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][graphics_quality]

func set_graphics(value:int)->void:
    graphics_quality=clampi(value,0,2)
    apply_graphics()
    save_preferences()

func set_physics_quality(value:int)->void:
    cloth.set_quality(value)
    save_preferences()

func select_fabric(index:int)->void:
    if index<0 or index>=4:return
    cloth.set_profile(cloth.Profile.preset(index))
    cloth.preset_index=index
    save_preferences()

func set_sensitivity(value:float)->void:
    camera_sensitivity=clampf(value,.5,2.)
    save_preferences()

func restore_preferences()->void:
    camera_sensitivity=1.
    graphics_quality=0 if OS.get_name()=="Android" else 1
    apply_graphics()
    cloth.set_quality(0 if OS.get_name()=="Android" else 1)
    haptics_enabled=bool(PlatformProfile.recommend(OS.get_name()).haptics)
    camera_rig.set_mode(CameraRig.ORBITAL)
    cloth.reset_outfit()
    select_fabric(1)
    cloth.set_accessory_enabled(true)
    set_interaction(0)
    recenter()
    interface.set_minimal(false)
    save_preferences()

func save_preferences()->void:
    if not ready_to_pose:return
    preferences.set_value("player","character",next_character if next_character!="" else profile.character_id)
    preferences.set_value("player","graphics",graphics_quality)
    preferences.set_value("player","physics",cloth.quality)
    preferences.set_value("player","fabric",cloth.preset_index)
    preferences.set_value("player","haptics",haptics_enabled)
    preferences.set_value("camera","sensitivity",camera_sensitivity)
    preferences.set_value("ui","minimal",interface.minimal)
    preferences.set_value("ui","affordances_visible",affordances.visible)
    preferences.set_value("figurinos","versao",1)
    var section:="figurino/"+profile.character_id
    preferences.set_value(section,"conjunto",cloth.outfit_id)
    preferences.set_value(section,"camadas",cloth.layer_enabled.duplicate())
    preferences.set_value("cloth","accessory",cloth.accessory_enabled)
    preferences.set_value("ui","mode",interaction_mode.mode)
    preferences.set_value("camera","angles",Vector2(framing.yaw,framing.pitch))
    preferences.set_value("camera","zoom",framing.zoom)
    preferences.set_value("camera","position","free" if positions.is_deprecated(positions.id) else positions.id)
    preferences.save(PREF_PATH)

func _exit_tree()->void:
    save_preferences()
    # RefCounted UI closures do not retain the complete scene after switching.
    interface.actions.ui=null
    interface.wardrobe.ui=null
    interface.options.ui=null
    interface.game=null
    super()


func needs_diagnostics()->bool:
    return false

func toggle_observation()->void:
    if observation.detached:observation.restore(self)
    else:observation.release(self)
    update_camera()
    interface.refresh_actions()

func _physics_process(dt:float)->void:
    super(dt)
    if not ready_to_pose:return
    _step_fade(dt)
    if positions.active():
        positions.step(dt)
    if positions.active() and not observation.detached:
        framing.view_free=false
        update_camera()
        player.position=framing.eye
        stimulus.step(core,dt)
        hip_contact.step(dt)
        cloth.step(dt)
        adult.step(dt)
        _drive_form_head(dt)
        return
    stimulus.step(core,dt)
    hip_contact.step(dt)
    cloth.step(dt)
    adult.step(dt)
    _drive_form_head(dt)
    var wish:=Vector2.ZERO
    if observation.returning<=0.:
        wish=stick_wish if stick_wish.length_squared()>0.0001 else keyboard_wish()
    var space=get_world_3d().direct_space_state
    var mask:int=profile.ground_mask if profile!=null else 1
    if observation.returning>0.:player.velocity=Vector3.ZERO
    var moved:=player.step(space,mask,wish,framing.yaw,dt)
    if moved:
        framing.eye.x=player.position.x
        framing.eye.z=player.position.z
    else:
        player.position.x=framing.eye.x
        player.position.z=framing.eye.z
    var floor_y:float=player.ground_y(space,mask,framing.eye)
    var changed:=false
    if absf(player.lift)>.01:
        changed=player.adjust_height(dt)
        player.height=maxf(player.height,floor_y+player.floor_clearance)
        if absf(framing.eye.y-player.height)>.0001:
            framing.eye.y=player.height
            changed=true
    else:
        if framing.eye.y<floor_y+player.floor_clearance:
            framing.eye.y=floor_y+player.floor_clearance
            changed=true
        # A lente não promove a altura em pé. Estação e Soltar olhar acumulavam
        # esse teto e, no ciclo seguinte, o corpo ia atrás do passeio.
        player.height=clampf(framing.eye.y,player.crouch_height,player.stand_height)
    player.position.y=framing.eye.y
    observation.step(self,dt)
    observation.rest(self,dt)
    vitality.step(self,dt)
    if moved or changed or observation.detached or observation.returning>0.:update_camera()
    if observation.detached and framing.station and adult!=null:adult.pin_station_piece()

func _drive_form_head(dt:float)->void:
    if affordances==null or affordances.active!="F3" or absf(affordances.head_shift)<.02:return
    if adult==null or adult.core==null:return
    var local:Vector3=Vector3(0.,.135,0.)*adult.core.leg
    var crown:Vector3=adult._bone_point("head",local)
    var span:float=affordances.HEAD_RANGE
    adult.core.apply_grip("head",local,crown+affordances._facing()*affordances.head_shift*span,dt)

func keyboard_wish()->Vector2:
    var wish:=Vector2.ZERO
    if Input.is_key_pressed(KEY_W):wish.y+=1.
    if Input.is_key_pressed(KEY_S):wish.y-=1.
    if Input.is_key_pressed(KEY_D):wish.x+=1.
    if Input.is_key_pressed(KEY_A):wish.x-=1.
    return wish.limit_length(1.)

func _process(dt:float)->void:
    if ready_to_pose:
        interface.update(dt)
        if hands!=null:hands.sync(camera,camera_rig,hand_contacts(),dt)
        for id in contact_pixels.keys():
            contact_age[id]=float(contact_age.get(id,0.))+dt

func set_interaction(index:int)->void:
    cancel_gestures()
    interaction_mode.mode=1 if index==1 else 0
    interface.refresh_actions()
    save_preferences()

func cancel_gestures()->void:
    if affordances!=null:affordances.release()
    contacts.disarm()
    second_grip.clear()
    end_drag()
    interaction_mode.release(false)
    gesture_id=-2
    camera_gestures.clear()
    hip_contact.held.clear()
    contact_pixels.clear()
    contact_travel.clear()
    contact_delta.clear()
    contact_age.clear()
    release_stick()
    if hands!=null:hands.clear()
    if adult!=null:adult.cancel_touch()

func toggle_contact_lock(side:int)->void:
    if contacts.toggle(side):return
    release_side(side)

func release_side(side:int)->void:
    for id in hip_contact.held.keys():
        if int(hip_contact.held[id].get("identity",-1))==side:
            contacts.release_contact(int(id))
            hip_contact.held.erase(id)
    if not second_grip.is_empty() and int(second_grip.get("identity",-1))==side:
        contacts.release_contact(int(second_grip.id))
        second_grip.clear()
    if drag_id!=-2 and drag_side==side:
        contacts.release_contact(drag_id)
        if second_grip.is_empty():end_drag()
        else:
            drag_id=second_grip.id
            drag_role=second_grip.role
            drag_local=second_grip.local
            drag_goal=second_grip.goal
            drag_plane=second_grip.plane
            drag_side=int(second_grip.get("identity",0))
            second_grip.clear()
    if hands!=null:hands.clear()

func side_busy(side:int)->bool:
    if drag_id!=-2 and drag_side==side:return true
    if not second_grip.is_empty() and int(second_grip.get("identity",-1))==side:return true
    for item in hip_contact.held.values():
        if int(item.get("identity",-1))==side:return true
    return false

func second_live()->bool:
    return not second_grip.is_empty() and int(second_grip.id)>=-1

func hip_live()->bool:
    for item in hip_contact.held.values():
        if not bool(item.get("pinned",false)):return true
    return false

func retarget_contact(old_id:int,new_id:int)->void:
    if old_id==new_id:return
    for table in [contact_pixels,contact_travel,contact_delta,contact_age]:
        if table.has(old_id):
            table[new_id]=table[old_id]
            table.erase(old_id)

func _unhandled_input(event:InputEvent)->void:
    if not ready_to_pose or event.device==InputEvent.DEVICE_ID_EMULATION:return
    if (event is InputEventScreenTouch or event is InputEventMouseButton) and interface.blocks_input(event.position):return
    if (event is InputEventScreenTouch or event is InputEventMouseButton) and adult!=null and adult.blocks_input(event.position):return
    if event is InputEventScreenTouch and event.pressed and not event.canceled:
        if claim_stick(event.index,event.position):
            get_viewport().set_input_as_handled()
            return
        start_gesture(event.index,event.position)
    elif event is InputEventMouseButton and event.pressed:
        match event.button_index:
            MOUSE_BUTTON_LEFT:start_gesture(-1,event.position)
            MOUSE_BUTTON_RIGHT:start_gesture(-4,event.position,true)
            MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
                zoom_view(.90 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1./.90)
                save_preferences()
                get_viewport().set_input_as_handled()

func zoom_view(factor:float)->void:
    # S25 round 3 (itens 2 e 3): o zoom do usuario foi removido — a
    # distancia e o FOV de cada pose sao fixos na tabela de posicoes,
    # e a camera solta tem FOV fixo no release(). A roda e a pinca nao
    # mudam mais o zoom. A funcao fica como ponto unico (os gestos a
    # chamam) para o fluxo de entrada nao quebrar.
    return

func _direct_body(pixel:Vector2)->bool:
    if adult!=null and adult.part_at(pixel)!="":return true
    var probe:=interaction_mode.picker.cast(camera,pixel,0.)
    return not probe.is_empty() and body_point_visible(pixel,probe.p)

func start_gesture(id:int,pixel:Vector2,force_camera:=false)->void:
    if gesture_id!=-2 or camera_gestures.has(id) or (drag_id>=-1 and id==drag_id):return
    if drag_id>=-1 and (force_camera or id<0 or drag_id<0 or second_live()):return
    if camera_gestures.is_empty() and not force_camera:
        if affordances!=null and affordances.active!="":
            if affordances.claims_gesture(pixel):
                affordances.begin_gesture(id,pixel)
                get_viewport().set_input_as_handled()
                return
            var piece:=false
            if adult!=null:piece=bool(adult._penis_hit(pixel))
            if piece or _direct_body(pixel):
                affordances.release()
            else:
                affordances.begin_gesture(id,pixel)
                get_viewport().set_input_as_handled()
                return
        if adult!=null and adult.begin_penis_touch(id,pixel):
            contact_pixels[id]=pixel
            get_viewport().set_input_as_handled()
            return
        if interaction_mode.mode==1 and interaction_mode.begin(camera,pixel):
            gesture_id=id
        else:
            var hit:=interaction_mode.picker.cast(camera,pixel,0.)
            if not hit.is_empty() and body_point_visible(pixel,hit.p):
                if interaction_mode.mode==1:return
                if hip_contact.begin(id,pixel,hit):
                    hip_contact.held[id].identity=contacts.claim(id,contacts.preferred())
                    contact_pixels[id]=pixel
                    pulse_haptic()
                    get_viewport().set_input_as_handled()
                    return
                if hip_live():return
                var role:=body_role_at(pixel,hit.p)
                if intent.evaluate(intent_snapshot(role)).refuse:
                    get_viewport().set_input_as_handled()
                    return
                if drag_id==-2:
                    drag_id=id
                    drag_role=role
                    drag_side=contacts.claim(id,contacts.preferred())
                    drag_local=core.bodies[role].to_local(hit.p)
                    drag_goal=hit.p
                    drag_plane=Plane(camera.global_basis.z.normalized(),drag_goal)
                    pulse_haptic()
                elif role!=drag_role:
                    second_grip={"id":id,"role":role,"identity":contacts.claim(id,contacts.preferred()),"local":core.bodies[role].to_local(hit.p),"goal":hit.p,
                        "plane":Plane(camera.global_basis.z.normalized(),Vector3(hit.p))}
    if hip_live():return
    # S25 feedback item 4: um segundo dedo vira gesto de camera enquanto
    # o primeiro segura a peca/corpo. Antes o `drag_id<0` exigia nao haver
    # arraste nenhum — em close na estacao a personagem enche a tela e
    # quase nao ha fundo vazio para agarrar, entao a camera ficava presa
    # sempre que um dedo segurava a peca. Agora o toque so nao vira
    # camera se ele mesmo for o arraste (`id==drag_id`) ou se virou o
    # segundo grip (`second_live()`); um toque que erra peca/corpo com
    # um arraste ativo vira camera.
    if id!=drag_id and not second_live() and gesture_id==-2:
        if camera_gestures.size()>=2:return
        if not camera_gestures.is_empty() and (id<0 or camera_gestures.keys()[0]<0):return
        camera_gestures[id]=pixel
    contact_pixels[id]=pixel
    get_viewport().set_input_as_handled()

func body_role_at(pixel:Vector2,point:Vector3)->String:
    var origin:=camera.project_ray_origin(pixel)
    var ray:=camera.project_ray_normal(pixel)
    var query:=PhysicsRayQueryParameters3D.create(origin,point+ray*core.leg*.12,muscles.segment_layer)
    var hit:=get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        var role=core.bodies.find_key(hit.collider)
        if role!=null:return role
    var nearest:=""
    var distance:=INF
    for role in core.bodies:
        var d:float=core.bodies[role].global_position.distance_squared_to(point)
        if d<distance:
            nearest=role
            distance=d
    return nearest

func update_held_roles()->void:
    super()
    if not second_grip.is_empty():core.held_roles[second_grip.role]=true

func pull_segment(dt:float)->void:
    super(dt)
    if not second_grip.is_empty():
        var response:=core.apply_grip(second_grip.role,second_grip.local,second_grip.goal,dt)
        grab_force+=Vector3(response.force)

func release_drag(allow_capture:bool)->void:
    contacts.release_contact(drag_id)
    if second_grip.is_empty():
        drag_side=-1
        super(allow_capture)
    else:
        drag_id=second_grip.id
        drag_role=second_grip.role
        drag_local=second_grip.local
        drag_goal=second_grip.goal
        drag_plane=second_grip.plane
        drag_side=int(second_grip.get("identity",drag_side))
        second_grip.clear()

func body_point_visible(pixel:Vector2,point:Vector3)->bool:
    var eye:=camera.project_ray_origin(pixel)
    var query:=PhysicsRayQueryParameters3D.create(eye,point,profile.ground_mask)
    return get_world_3d().direct_space_state.intersect_ray(query).is_empty()

func _input(event:InputEvent)->void:
    if event.device==InputEvent.DEVICE_ID_EMULATION:return
    var id:int
    var pixel:Vector2
    var ended:=false
    var commit:=true
    if event is InputEventScreenTouch:
        if event.pressed and not event.canceled:return
        id=event.index
        pixel=event.position
        ended=true
        commit=not event.canceled
    elif event is InputEventScreenDrag:
        id=event.index
        pixel=event.position
    elif event is InputEventMouseButton:
        if event.pressed or event.button_index not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:return
        id=-4 if event.button_index==MOUSE_BUTTON_RIGHT else -1
        pixel=event.position
        ended=true
    elif event is InputEventMouseMotion:
        id=-4 if camera_gestures.has(-4) else -1
        pixel=event.position
    else:return
    if id==stick_id:
        if ended:release_stick()
        else:move_stick(pixel)
        get_viewport().set_input_as_handled()
        return
    if affordances!=null and affordances.has_gesture(id):
        if ended:affordances.end_gesture(id)
        else:affordances.drag_gesture(pixel)
        get_viewport().set_input_as_handled()
        return
    if adult!=null and adult.has_touch(id):
        if ended:adult.end_touch(id,commit)
        else:adult.drag_penis(id,pixel)
        note_travel(id,pixel)
        contact_pixels[id]=pixel
        get_viewport().set_input_as_handled()
        return
    if hip_contact.held.has(id):
        if ended:
            if contacts.retain(int(hip_contact.held[id].get("identity",-1)),commit):hip_contact.held[id].pinned=true
            else:
                contacts.release_contact(id)
                hip_contact.release(id,commit)
        else:
            hip_contact.held[id].pixel=pixel
            hip_contact.motion(id,pixel)
    elif not second_grip.is_empty() and id==int(second_grip.id):
        if ended:
            note_travel(id,pixel)
            contact_pixels[id]=pixel
            if contacts.retain(int(second_grip.get("identity",-1)),commit):
                contacts.transfer(id,PINNED_SECOND)
                retarget_contact(id,PINNED_SECOND)
                second_grip.id=PINNED_SECOND
            else:
                contacts.release_contact(id)
                second_grip.clear()
            get_viewport().set_input_as_handled()
            return
        var point=second_grip.plane.intersects_ray(camera.project_ray_origin(pixel),camera.project_ray_normal(pixel))
        if point!=null:second_grip.goal=point
    elif id==drag_id and drag_id>=-1:
        if ended:
            note_travel(id,pixel)
            contact_pixels[id]=pixel
            var brief:=float(contact_age.get(id,1.))<0.16 and float(contact_travel.get(id,0.))<14.
            if contacts.retain(drag_side,commit) and not brief:
                contacts.transfer(id,PINNED_DRAG)
                retarget_contact(id,PINNED_DRAG)
                drag_id=PINNED_DRAG
            else:release_drag(commit and not brief)
            get_viewport().set_input_as_handled()
            return
        super(event)
        return
    elif id==gesture_id:
        if ended:
            interaction_mode.release(commit)
            gesture_id=-2
        else:interaction_mode.drag(pixel)
    elif camera_gestures.has(id):
        if ended:
            camera_gestures.erase(id)
            if camera_gestures.is_empty():save_preferences()
        else:
            var previous:Vector2=camera_gestures[id]
            if camera_gestures.size()==1:
                framing.aim_view((pixel-previous)*camera_sensitivity)
                framing.apply(camera)
            else:
                for other in camera_gestures:
                    if other==id:continue
                    var anchor:Vector2=camera_gestures[other]
                    zoom_view(maxf(10.,previous.distance_to(anchor))/maxf(10.,pixel.distance_to(anchor)))
            camera_gestures[id]=pixel
    else:return
    note_travel(id,pixel)
    contact_pixels[id]=pixel
    get_viewport().set_input_as_handled()

func _notification(what:int)->void:
    super(what)
    if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_GO_BACK_REQUEST]:
        cancel_gestures()

func intent_snapshot(role:String)->Dictionary:
    var supports:int=core.active_support.size() if ready_to_pose else 1
    var falling:bool=ready_to_pose and supports==0 and core.bodies.pelvis.linear_velocity.y<-.18*core.leg
    return {"role":role,"supports":supports,"recovering":recovering or core.state==4,"falling":falling}

func hand_contacts()->Array:
    var found:Array=[]
    if drag_id!=-2 and core.bodies.has(drag_role):
        var point:Vector3=core.bodies[drag_role].to_global(drag_local)
        found.append(hand_item(drag_id,point))
    if not second_grip.is_empty() and core.bodies.has(second_grip.role):
        found.append(hand_item(second_grip.id,second_grip.goal))
    for id in hip_contact.held:
        var contact:Dictionary=hip_contact.held[id]
        found.append(hand_item(id,surface_from_pixel(contact.pixel,framing.target)))
    if affordances!=null and affordances.active!="":
        for item in affordances.hands():found.append(item)
    if found.size()>=2:
        var span:float=Vector3(found[0].point).distance_to(Vector3(found[1].point))
        var open:=clampf(span/.14,.28,1.)
        for item in found:item.aperture=open
    if adult!=null:
        found.append_array(adult.hand_points())
    return found

func claim_stick(id:int,pixel:Vector2)->bool:
    if interface.stick==null or not interface.stick.visible:return false
    if not interface.stick.get_global_rect().has_point(pixel):return false
    stick_id=id
    move_stick(pixel)
    return true

func move_stick(pixel:Vector2)->void:
    var rect:=interface.stick.get_global_rect()
    var radius:=rect.size.x*.36
    var offset:=pixel-rect.get_center()
    if offset.length()>radius:offset=offset.limit_length(radius)
    stick_wish=player.from_screen(offset,radius)
    interface.set_knob(stick_wish)

func release_stick()->void:
    stick_id=-99
    stick_wish=Vector2.ZERO
    if interface!=null:interface.set_knob(Vector2.ZERO)

func touching()->bool:
    return drag_id!=-2 or gesture_id!=-2 or not second_grip.is_empty() or not hip_contact.held.is_empty() or (adult!=null and adult.touching())

func hand_item(id:int,point:Vector3)->Dictionary:
    var travel:=float(contact_travel.get(id,0.))
    var age:=float(contact_age.get(id,0.))
    var curl:=clampf(0.20+minf(age,0.28)/0.28*0.72+clampf(travel/180.,0.,0.08),0.12,0.96)
    var normal:=Vector3.UP
    var body:RigidBody3D=null
    if id==drag_id and core.bodies.has(drag_role):body=core.bodies[drag_role]
    elif not second_grip.is_empty() and int(second_grip.get("id",-99))==id and core.bodies.has(second_grip.role):
        body=core.bodies[second_grip.role]
        point=second_grip.goal
    # S25 round 4: `normal` é a direção da PALMA — para DENTRO do corpo
    # onde a mão agarra. O sentido antigo (do corpo para fora, em
    # direção à câmera) virava a palma para a câmera (captura S25:
    # mão no quadril com a palma para o espectador). A posição da mão
    # não muda: `procedural_hands.sync` e `_hand_dent` usam o mesmo
    # `normal` com o sinal do deslocamento invertido.
    if body!=null:normal=body.global_position-point
    elif camera!=null:normal=point-camera.global_position
    if normal.length_squared()<0.0001:normal=Vector3.UP
    normal=normal.normalized()
    var slide:=Vector3.ZERO
    var tangent:=Vector3.RIGHT
    if camera!=null:
        var step:Vector2=contact_delta.get(id,Vector2.ZERO)
        slide=camera.global_basis.x*step.x+camera.global_basis.y*(-step.y)
        tangent=camera.global_basis.x
    # S25 round 3: a mao de toque e a do parceiro (POV, jogador) — malha
    # Sketchfab, nunca a geometrica. O lado vem da metade da tela do
    # toque (esquerda/direita do jogador).
    var side:="l"
    var half:float=get_viewport().get_visible_rect().size.x*0.5
    if pointer_pixel(id).x>=half:side="r"
    return {"id":id,"pixel":pointer_pixel(id),"point":point,"on_surface":true,"curl":curl,"aperture":clampf(1.-curl*.55,.3,1.),"normal":normal,"slide":slide,"tangent":tangent,"side":side,"mesh":"sketchfab"}

func surface_from_pixel(pixel:Vector2,fallback:Vector3)->Vector3:
    if camera==null:return fallback
    var origin:=camera.project_ray_origin(pixel)
    var direction:=camera.project_ray_normal(pixel)
    return origin+direction*maxf(0.2,origin.distance_to(fallback))

func note_travel(id:int,pixel:Vector2)->void:
    if contact_pixels.has(id):
        var step:Vector2=pixel-contact_pixels[id]
        contact_travel[id]=float(contact_travel.get(id,0.))+step.length()
        if step.length_squared()>1.:contact_delta[id]=step
    elif not contact_travel.has(id):
        contact_travel[id]=0.

func pointer_pixel(id:int)->Vector2:
    if contact_pixels.has(id):return contact_pixels[id]
    if camera_gestures.has(id):return camera_gestures[id]
    return get_viewport().get_mouse_position()

func pulse_haptic()->void:
    if haptics_enabled and OS.has_feature("mobile"):
        Input.vibrate_handheld(12)

func reference_time_delta(dt:float)->float:
    return 0. if base_paused else dt*base_speed
