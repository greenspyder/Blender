extends RigidBody3D
var ground_mask:int
var grounded:=false
var support_body:CollisionObject3D
var support_point:=Vector3.ZERO
var support_normal:=Vector3.UP
var last_valid:=Transform3D.IDENTITY
var has_valid:=false
var fault_count:=0
func _integrate_forces(state:PhysicsDirectBodyState3D)->void:
 if not state.transform.is_finite() or not state.linear_velocity.is_finite() or not state.angular_velocity.is_finite():
  fault_count+=1
  if has_valid:state.transform=last_valid
  state.linear_velocity=Vector3.ZERO
  state.angular_velocity=Vector3.ZERO
  if fault_count==1 or fault_count%120==0:push_warning("Estado físico inválido em "+str(name))
 elif state.linear_velocity.length_squared()>1225. or state.angular_velocity.length_squared()>3600.:
  fault_count+=1
  state.linear_velocity=state.linear_velocity.limit_length(35.)
  state.angular_velocity=state.angular_velocity.limit_length(60.)
  if fault_count==1 or fault_count%120==0:push_warning("Velocidade excepcional em "+str(name))
 if state.transform.is_finite():
  last_valid=state.transform
  has_valid=true
 grounded=false
 support_body=null
 support_point=Vector3.ZERO
 support_normal=Vector3.ZERO
 var count_:=0
 for i in state.get_contact_count():
  var other:=state.get_contact_collider_object(i) as CollisionObject3D
  if other==null or (other.collision_layer & ground_mask)==0:continue
  if state.get_contact_local_normal(i).y<0.45:continue
  support_body=other
  support_point+=state.get_contact_collider_position(i)
  support_normal+=state.get_contact_local_normal(i)
  count_+=1
 if count_>0:
  grounded=true
  support_point/=count_
  support_normal=support_normal.normalized()
