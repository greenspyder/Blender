extends "res://tests/player_input_test.gd"
## Exercita uma velocidade excepcional sem injetar NaN no servidor de física.
func run()->void:
    for profile in load("res://gameplay/ui/characters.tres").characters:
        g=load("res://gameplay/main.tscn").instantiate()
        g.profile=profile
        g.character_catalog=g.character_catalog.duplicate(true)
        g.character_catalog.characters.assign([profile])
        root.add_child(g)
        g.interface.set_minimal(true)
        for i in 80:await physics_frame
        var arm:RigidBody3D=g.core.bodies.fore_l
        var previous:int=arm.get("fault_count")
        arm.angular_velocity=Vector3(0.,150.,0.)
        for i in 90:await physics_frame
        var faults:int=arm.get("fault_count")-previous
        check(faults>0 and arm.angular_velocity.length()<60. and arm.global_transform.is_finite(),"limite local de velocidade")
        check(g.core.com.is_finite() and g.core.gain.head>.05,"autoridade e centro de massa")
        var pixel:Vector2=g.camera.unproject_position(g.core.bodies.chest.global_position)
        touch(27,pixel,true)
        check(g.drag_id==27,"pega após falha")
        touch(27,pixel,false)
        check(g.drag_id==-2 and is_instance_valid(g.camera) and g.cloth.select_catalog_outfit(g.cloth.outfit_id),"soltura e catálogo após falha")
        print(profile.character_id," falhas locais detectadas ",faults," velocidade final ",arm.angular_velocity.length()," estado ",g.posture_status())
        g.free()
    print("Isolamento de segmento · ",failures)
    quit(int(not failures.is_empty()))
