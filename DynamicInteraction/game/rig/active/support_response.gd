extends RefCounted
## Calcula intenção a partir dos contatos medidos. Só o ActiveBody aplica forças.
var offset:=Vector3.ZERO
var predicted_error:=Vector3.ZERO
var brace:=0.
var traction:=1.
var step_side:=""
var step_phase:=0.
var cooldown:=0.
var landing:=Vector3.ZERO
var from:=Vector3.ZERO
var feet:={"l":Vector3.ZERO,"r":Vector3.ZERO}
var steps:=0

func advance(body,dt:float,can_step:bool,allow_fall:bool)->void:
    var velocity:=Vector3.ZERO
    var planted:Array[String]=[]
    for role in body.bodies:
        var segment:RigidBody3D=body.bodies[role]
        velocity+=segment.linear_velocity*(segment.mass/body.profile.mass_kg)
    for side:String in ["l","r"]:
        if ("foot_"+side) in body.active_support:planted.append(side)
    var points:PackedVector2Array=body.support_outline(null,true)
    var error:=Vector2.ZERO
    var predicted:Vector3=body.com+velocity*sqrt(body.leg/body.gravity)*.70
    if points.size()>=3:
        var hull:=Geometry2D.convex_hull(points)
        var p:=Vector2(predicted.x,predicted.z)
        if not Geometry2D.is_point_in_polygon(p,hull):
            var best:=INF
            for i in range(1,hull.size()):
                var candidate:=p-Geometry2D.get_closest_point_to_segment(p,hull[i-1],hull[i])
                if candidate.length_squared()<best:
                    error=candidate
                    best=error.length_squared()
    predicted_error=Vector3(error.x,0.,error.y)/body.leg
    var shift:=-predicted_error.limit_length(.16)
    if planted.size()==1:
        var sole:Vector3=body.bodies["foot_"+planted[0]].support_point
        shift+=(sole-body.com)*Vector3(1,0,1)/body.leg*.35
    offset=offset.lerp(shift.limit_length(.20),1.-exp(-dt*7.))
    var upright:float=(body.bodies.chest.global_position-body.bodies.pelvis.global_position).normalized().y
    var falling:bool=allow_fall and (predicted_error.length()>.45 or (upright<.48 and velocity.y<-.3*body.leg))
    var alarm:=smoothstep(.05,.38,predicted_error.length()) if can_step else 0.
    if falling or (allow_fall and planted.is_empty() and velocity.y < -body.leg):alarm=1.
    brace=move_toward(brace,alarm,dt*(5. if alarm>brace else 2.))
    traction=move_toward(traction,.08 if falling else 1.,dt*(4. if falling else 1.8))
    cooldown=maxf(0.,cooldown-dt)
    if not can_step or falling:
        step_side=""
        for side in feet:feet[side]=Vector3(feet[side]).move_toward(Vector3.ZERO,dt*.4)
        return
    if step_side=="" and cooldown==0. and error.length()>body.leg*.085 and not planted.is_empty():
        var side:="r" if planted[0]=="l" else "l"
        if planted.size()==2:
            var across:Vector3=body.bodies.foot_l.global_position-body.bodies.foot_r.global_position
            side="l" if across.dot(predicted_error)>0. else "r"
        if not body.held_roles.has("foot_"+side):
            step_side=side
            from=feet[side]
            landing=(from+predicted_error.limit_length(.26)).limit_length(.32)
            step_phase=0.
            steps+=1
    if step_side!="":
        step_phase=minf(1.,step_phase+dt/.34)
        feet[step_side]=from.lerp(landing,smoothstep(0.,1.,step_phase))+Vector3.UP*.095*sin(PI*step_phase)
        if step_phase>=1.:
            step_side=""
            cooldown=.32
