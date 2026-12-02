extends RefCounted
var yaw:=26.
var pitch:=12.
var zoom:=2.62
var height:=1.04
var target:=Vector3(0.,1.04,0.)
var distance:=4.6
var horizontal_share:=0.
var vertical_share:=0.
var scale_factor:=1.
func apply(camera:Camera3D)->void:
    camera.global_position=eye_position()
    camera.look_at(target)
    camera.fov=field_of_view()
    var rect:=camera.get_viewport().get_visible_rect().size
    var span:=zoom*scale_factor*height/1.04
    camera.h_offset=horizontal_share*span*rect.aspect()
    camera.v_offset=vertical_share*span
func field_of_view()->float:
    var span:=zoom*scale_factor*height/1.04
    return rad_to_deg(2.*atan((span*.5)/maxf(distance,.2)))
func eye_position()->Vector3:
    var direction:=Vector3(sin(deg_to_rad(yaw))*cos(deg_to_rad(pitch)),sin(deg_to_rad(pitch)),cos(deg_to_rad(yaw))*cos(deg_to_rad(pitch)))
    return target+direction*distance
func reset()->void:
    yaw=26.
    pitch=12.
    zoom=2.62
    distance=4.6
    target=Vector3(0.,height,0.)
func orbit(delta:Vector2)->void:
    yaw=wrapf(yaw-delta.x*.3,-180.,180.)
    pitch=clampf(pitch+delta.y*.25,-65.,65.)
