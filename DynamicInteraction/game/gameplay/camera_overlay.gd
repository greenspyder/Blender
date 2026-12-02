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
const STATION_YAW:=14.
const STATION_PITCH:=10.
func _init()->void:
    eye=home_eye()
func apply(camera:Camera3D)->void:
    if station:
        var to_target:=station_look-station_eye
        var direction:=Vector3.FORWARD if to_target.length_squared()<.000001 else to_target.normalized()
        var offset:=station_eye-station_look
        offset=Basis(Vector3.UP,deg_to_rad(station_yaw))*offset
        var right:=direction.cross(Vector3.UP)
        if right.length_squared()<.0001:right=Vector3.RIGHT
        offset=Basis(right.normalized(),deg_to_rad(station_pitch))*offset
        eye=station_look+offset
        distance=maxf(offset.length(),.08)
        camera.global_position=eye
        camera.look_at(station_look,Vector3.UP)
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
    if not station:
        orbit(delta)
        return
    station_yaw=clampf(station_yaw-delta.x*.12,-STATION_YAW,STATION_YAW)
    station_pitch=clampf(station_pitch+delta.y*.10,-STATION_PITCH,STATION_PITCH)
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
    yaw=26.
    pitch=12.
    zoom=2.62
    distance=4.6
    target=Vector3(0.,height,0.)
    eye=home_eye()
func orbit(delta:Vector2)->void:
    yaw=wrapf(yaw-delta.x*.3,-180.,180.)
    pitch=clampf(pitch+delta.y*.25,-65.,65.)
