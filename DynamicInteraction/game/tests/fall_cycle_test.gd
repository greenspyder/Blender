extends "res://tests/player_input_test.gd"
func run()->void:
    root.size=Vector2i(540,800)
    var args:=OS.get_cmdline_user_args()
    for profile in load("res://gameplay/ui/characters.tres").characters:
        if args.size() and args[0]!=profile.character_id:continue
        g=load("res://gameplay/main.tscn").instantiate()
        g.profile=profile
        g.character_catalog=g.character_catalog.duplicate(true)
        g.character_catalog.characters.assign([profile])
        root.add_child(g)
        g.framing.yaw=0.
        g.framing.zoom=3.7
        g.framing.apply(g.camera)
        for i in 200:await physics_frame
        for n in (int(args[1]) if args.size()>1 else 20):
            var start:Vector3=g.core.bodies.chest.global_position
            var p:Vector2=g.camera.unproject_position(start)
            touch(15,p,true)
            check(g.drag_id==15,"pega "+str(n))
            var air:=0
            var suspended_gain_min:=INF
            for i in 190:
                motion(15,g.camera.unproject_position(start+Vector3.UP*g.core.leg*(.63+(n%3)*.26)*smoothstep(0.,1.,i/105.)))
                await physics_frame
                if g.core.active_support.is_empty():
                    air+=1
                    suspended_gain_min=minf(suspended_gain_min,g.core.gain.head)
            touch(15,p,false)
            var axis:Vector3=[Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.ZERO][n%4]
            var omega:=axis*3.8
            for b in g.core.bodies.values():
                var arm:Vector3=b.global_position-g.core.com
                b.apply_central_impulse(omega.cross(arm)*b.mass)
                var inv:Basis=b.get_inverse_inertia_tensor()
                if absf(inv.determinant())>.000001:b.apply_torque_impulse(inv.inverse()*omega)
            var low:=2.
            var stable:=0
            var stages:=PackedStringArray()
            var interrupted:=false
            var release_tick:=-1
            for i in 1100:
                await physics_frame
                var hip:Vector3=g.core.bodies.pelvis.global_position
                var h:float=hip.y/g.core.leg
                var up:float=(g.core.bodies.chest.global_position-hip).normalized().y
                var state:String=g.posture_status() if g.has_method("posture_status") else g.interface.status.text
                if n==0 and not interrupted and state=="Recuperando postura":
                    var pick:Vector2=g.camera.unproject_position(g.core.bodies.chest.global_position)
                    touch(21,pick,true)
                    interrupted=g.drag_id==21
                    release_tick=i+8
                if i==release_tick:touch(21,Vector2.ZERO,false)
                if stages.is_empty() or stages[-1]!=state:
                    stages.append(state)
                    print(profile.character_id," ciclo ",n+1," tick ",i," estado ",state," altura/perna ",h," vertical ",up," ganho_cabeca ",g.core.gain.head," motor ",g.core.state," apoios ",g.core.active_support)
                low=minf(low,h)
                stable=stable+1 if up>.82 and h>.84 and ("foot_l" in g.core.active_support or "foot_r" in g.core.active_support) else 0
                if stable>=60:break
            print(profile.character_id," ciclo ",n+1," ar ",air," ganho_min_suspensa ",suspended_gain_min," altura mínima ",low," estável ",stable," apoios ",g.core.active_support," motor ",g.core.state," ganho ",g.core.gain.head," fases ",stages)
            if n==0:check(interrupted,"interação durante recuperação")
            check(air>32 and suspended_gain_min>.05 and stable>=60,"recuperar "+str(n+1))
            if stable<60:break
            # A câmera de ensaio acompanha a aterrissagem para a próxima seleção por raycast.
            g.framing.target.x=g.core.bodies.pelvis.global_position.x
            g.framing.target.z=g.core.bodies.pelvis.global_position.z
            g.framing.apply(g.camera)
        # Reproduz a perda da sonda da IK com a pelve e os pés físicos intactos.
        g.balance.contacts.clear()
        g.balance.height-=g.core.leg*.7
        g.balance.velocity=-g.core.leg
        var corrections:int=g.reference_floor_corrections
        for i in 100:await physics_frame
        check(g.reference_floor_corrections>corrections and absf(g.balance.height)<g.core.leg*.2,"recuperar a sonda do solo")
        print(profile.character_id," referência reconciliada, altura ",g.balance.height," correções ",g.reference_floor_corrections)
        g.free()
    print("Ciclos · ",failures)
    quit(int(not failures.is_empty()))
