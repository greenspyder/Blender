extends RefCounted
var yaw:=26.
var pitch:=12.
var zoom:=2.62
var height:=1.04
var target:=Vector3(0.,1.04,0.)
var distance:=4.6
var eye:=Vector3.ZERO
var horizontal_share:=0.
var vertical_share:=0.
var scale_factor:=1.
# Estação de posição sexual: olho e alvo vêm do sistema de posições e o jogador
# só inclina poucos graus. Fora da estação a órbita livre continua igual.
var station:=false
var station_eye:=Vector3.ZERO
var station_look:=Vector3.ZERO
var station_yaw:=0.
var station_pitch:=0.
# Desvio vertical da lente na estação, em unidades de mundo. Desce o quadro
# para o rosto inteiro entrar sem tirar o tip de cima da boca.
var station_shift:=0.
# Distância da lente ao tip na estação; a peça é cravada no ponto por ela.
var station_push:=0.
# Deslocamento do tip a partir dos lábios na estação, em metros (positivo é
# fora). Negativo já é introdução: a peça desliza sem mexer a lente.
var station_gap:=0.
# O olhar saiu da estação. A estação continua existindo para a ação.
var view_free:=false
# Corte para close frontal (N2): a lente vai para a frente do rosto sem
# mexer na estacao — o `station_eye` continua sendo a lente da peca e o
# `view_free` continua falso, entao o corpo nao sente o corte. Quando
# ativo, o `apply()` usa olho/alvo do corte em vez do quadro da estacao.
var cut_active:=false
var cut_eye:=Vector3.ZERO
var cut_look:=Vector3.ZERO
const STATION_YAW:=14.
# FOV do corte para close frontal (N2): 55° — o fov da estacao (33°) nao
# cabia o rosto inteiro a 0,45 m (a cabeca ficava fora do quadro).
const CUT_FOV:=55.
# Olhar para baixo mostra o quadril e a peça inteira; para cima basta pouco.
const STATION_PITCH_DOWN:=58.
const STATION_PITCH_UP:=12.
func _init()->void:
    eye=home_eye()
func apply(camera:Camera3D)->void:
    if cut_active:
        # Corte duro: a lente salta para o close e volta sem travelling.
        # O quadro da estacao nao e tocado — a peca fica cravada nele.
        var to_cut:=cut_look-cut_eye
        var base:=Basis.looking_at(Vector3.FORWARD if to_cut.length_squared()<.000001 else to_cut.normalized(),Vector3.UP)
        eye=cut_eye
        distance=maxf(to_cut.length(),.08)
        camera.global_transform=Transform3D(base,eye)
        camera.fov=CUT_FOV
        camera.h_offset=0.
        camera.v_offset=0.
        return
    if station and not view_free:
        var to_target:=station_look-station_eye
        var base:=Basis.looking_at(Vector3.FORWARD if to_target.length_squared()<.000001 else to_target.normalized(),Vector3.UP)
        # Giro no próprio eixo: a lente inclina sem sair do lugar e a peça, presa
        # ao quadril, fica para trás do olhar em vez de colada na tela.
        var turned:=Basis(Vector3.UP,deg_to_rad(station_yaw))*base
        turned=Basis(turned.x,deg_to_rad(-station_pitch))*turned
        eye=station_eye
        distance=maxf(to_target.length(),.08)
        camera.global_transform=Transform3D(turned,eye)
        camera.fov=station_field_of_view()
        camera.h_offset=0.
        camera.v_offset=station_shift
        return
    camera.global_position=eye
    camera.look_at(eye+look_direction(),Vector3.UP)
    camera.fov=field_of_view()
    var rect:=camera.get_viewport().get_visible_rect().size
    var span:=zoom*scale_factor*height/1.04
    if rect.x>1. and rect.y>1.:
        camera.h_offset=horizontal_share*span*rect.aspect()
        camera.v_offset=vertical_share*span
func field_of_view()->float:
    var span:=zoom*scale_factor*height/1.04
    return rad_to_deg(2.*atan((span*.5)/maxf(distance,.2)))
## A estação mantém o mesmo tamanho aparente da visão normal e o zoom dobra o ângulo.
func station_field_of_view()->float:
    return rad_to_deg(2.*atan(tan(deg_to_rad(24.))/maxf(zoom,.2)))
func aim_view(delta:Vector2)->void:
    if not station or view_free:
        orbit(delta)
        return
    # S25 feedback item 4: os ganhos da estacao (0,12/0,10 deg/px) eram
    # ~2,5x mais lentos que a orbita livre (0,30/0,25) — uma varredura
    # de yaw de ponta a ponta pedia ~233 px. Os ganhos passam a ser os
    # da orbita livre; o ALCANCE nao muda (STATION_YAW 14 deg, pitch
    # -12/+58 deg, decisao Q1 do dono).
    station_yaw=clampf(station_yaw-delta.x*.30,-STATION_YAW,STATION_YAW)
    # Arrastar para baixo olha para baixo, igual à órbita livre.
    station_pitch=clampf(station_pitch+delta.y*.25,-STATION_PITCH_UP,STATION_PITCH_DOWN)
func look_direction()->Vector3:
    return Vector3(-sin(deg_to_rad(yaw))*cos(deg_to_rad(pitch)),-sin(deg_to_rad(pitch)),-cos(deg_to_rad(yaw))*cos(deg_to_rad(pitch)))
func home_eye()->Vector3:
    var direction:=Vector3(sin(deg_to_rad(yaw))*cos(deg_to_rad(pitch)),sin(deg_to_rad(pitch)),cos(deg_to_rad(yaw))*cos(deg_to_rad(pitch)))
    return target+direction*distance
func eye_position()->Vector3:
    return eye
func reset()->void:
    station=false
    station_yaw=0.
    station_pitch=0.
    station_shift=0.
    station_push=0.
    station_gap=0.
    view_free=false
    cut_active=false
    cut_eye=Vector3.ZERO
    cut_look=Vector3.ZERO
    yaw=26.
    pitch=12.
    zoom=2.62
    distance=4.6
    target=Vector3(0.,height,0.)
    eye=home_eye()
func orbit(delta:Vector2)->void:
    yaw=wrapf(yaw-delta.x*.3,-180.,180.)
    pitch=clampf(pitch+delta.y*.25,-65.,65.)
