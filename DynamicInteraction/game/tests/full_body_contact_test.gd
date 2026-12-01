extends "res://tests/horizontal_leg_release_test.gd"
## Compara casco de contato e pele apresentada contra o mesmo plano real.

var model_name := ""
var surface_nodes: Array = []
var normal := Vector3.UP
var plane_height := 0.
var skin_depths := PackedFloat32Array()
var shape_depths := PackedFloat32Array()
var deepest_shapes := {}
var deepest_meshes := {}
var deepest_roles := {}
var tick_cost := PackedFloat32Array()

func new_scenario() -> void:
    skin_depths.clear()
    shape_depths.clear()
    deepest_shapes.clear()
    deepest_meshes.clear()
    deepest_roles.clear()
    tick_cost.clear()

func shape_depth(collider: CollisionShape3D) -> float:
    var frame := collider.global_transform
    var n := frame.basis.transposed() * normal
    var radius := 0.
    if collider.shape is ConvexPolygonShape3D:
        var minimum := INF
        for vertex: Vector3 in collider.shape.points:minimum = minf(minimum,n.dot(vertex))
        radius = -minimum
    elif collider.shape is CapsuleShape3D:
        radius = collider.shape.radius * n.length() + absf(n.y) * (collider.shape.height * .5 - collider.shape.radius)
    elif collider.shape is BoxShape3D:
        radius = n.abs().dot(collider.shape.size) * .5
    elif collider.shape is SphereShape3D:
        radius = collider.shape.radius * n.length()
    return maxf(0., plane_height - normal.dot(frame.origin) + radius)

func sample() -> void:
    var physical := 0.
    for role: String in g.core.bodies:
        for collider in g.core.bodies[role].get_children():
            if collider is CollisionShape3D and not collider.disabled:
                var d := shape_depth(collider)
                physical = maxf(physical,d)
                deepest_shapes[role] = maxf(deepest_shapes.get(role,0.),d * 1000.)
    shape_depths.append(physical * 1000.)
    var frames := {}
    var visual := 0.
    for surface: Dictionary in surface_nodes:
        g.interaction_mode.picker.update_surface(surface,frames)
        var mesh := 0.
        var index := 0
        for vertex in surface.vertices.size():
            var point: Vector3 = g.interaction_mode.picker.vertex(surface,vertex)
            var depth := plane_height - normal.dot(point)
            if depth > mesh:
                mesh = depth
                index = vertex
        var name_: String = surface.node.name
        if mesh * 1000. > float(deepest_meshes.get(name_,-1.)):
            deepest_meshes[name_] = mesh * 1000.
            deepest_roles[name_] = deepest_role(surface,index)
        visual = maxf(visual,mesh)
    skin_depths.append(visual * 1000.)

func deepest_role(surface: Dictionary,index: int) -> String:
    var largest := 0.
    var role := ""
    for i in surface.influences:
        var k: int = index * surface.influences + i
        var amount: float = surface.weights[k]
        if amount <= largest:continue
        largest = amount
        var bone: int = surface.slots[surface.joints[k]][0]
        while bone >= 0:
            var candidate = g.core.ids.find_key(bone)
            if candidate != null:
                role = candidate
                break
            bone = g.core.skin.get_bone_parent(bone)
    return role

func sample_window(label: String, ticks: int) -> void:
    new_scenario()
    for tick in ticks:
        await physics_frame
        tick_cost.append(g.tick_us)
        if tick % 12 == 0:sample()
    report(label)
    if OS.has_environment("ROSE_CONTACT_CAPTURE") and label.begins_with("repouso_"):
        g.framing.yaw = 22.
        g.framing.pitch = 24.
        g.framing.target = g.core.com
        g.framing.apply(g.camera)
        await process_frame
        await RenderingServer.frame_post_draw
        var output := OS.get_environment("ROSE_CONTACT_CAPTURE")
        var name_ := model_name + "-" + label + ".png"
        check(root.get_texture().get_image().save_png(output.path_join(name_)) == OK, name_)

func report(label: String) -> void:
    skin_depths.sort()
    shape_depths.sort()
    tick_cost.sort()
    var count := skin_depths.size()
    var v95 := skin_depths[ceili(count * .95) - 1]
    var s95 := shape_depths[ceili(count * .95) - 1]
    print("CONTACT ", JSON.stringify({"perfil":model_name,"cenario":label,"amostras":count,"visual_max_mm":skin_depths[-1],"visual_p95_mm":v95,"volume_max_mm":shape_depths[-1],"volume_p95_mm":s95,"malhas":deepest_meshes,"segmentos":deepest_shapes,"regioes_visuais":deepest_roles,"desvio_junta_mm":g.core.max_gap*1000.,"ragdoll_p95_us":tick_cost[ceili(tick_cost.size() * .95) - 1],"postura":g.posture_status()}))
    if "base" not in OS.get_cmdline_user_args() and not OS.has_environment("ROSE_CONTACT_CAPTURE"):
        # Um casco pequeno não basta: a pele e o volume são verificados à parte.
        check(s95 < 15., model_name + " volume abaixo de 15 mm " + label)
        check(v95 < 35., model_name + " pele abaixo de 35 mm " + label)
    check(g.core.com.is_finite() and is_finite(v95) and is_finite(s95), model_name + " estado finito " + label)

func prepare_capture(ground: MeshInstance3D) -> void:
    var grid := Image.create_empty(64, 64, false, Image.FORMAT_RGB8)
    grid.fill(Color("#484453"))
    grid.fill_rect(Rect2i(0, 0, 64, 2), Color("#746d81"))
    grid.fill_rect(Rect2i(0, 0, 2, 64), Color("#746d81"))
    var material := StandardMaterial3D.new()
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.albedo_texture = ImageTexture.create_from_image(grid)
    material.uv1_scale = Vector3(32.,32.,1.)
    ground.material_override = material
    g.cloth.accessory.hide()

func exercise(profile: Resource) -> void:
    model_name = profile.character_id
    g = load("res://gameplay/main.tscn").instantiate()
    g.profile = profile
    g.character_catalog = g.character_catalog.duplicate(true)
    g.character_catalog.characters.assign([profile])
    root.add_child(g)
    current_scene = g
    g.interface.set_minimal(true)
    g.set_interaction(0)
    g.cloth.set_quality(0)
    var ground: MeshInstance3D = g.get_node("Ground")
    normal = ground.global_basis.y.normalized()
    plane_height = normal.dot(ground.global_position)
    if OS.has_environment("ROSE_CONTACT_CAPTURE"):
        prepare_capture(ground)
    surface_nodes.clear()
    var included: Array = [profile.mesh_roles.skin,profile.mesh_roles.get("face","")]
    for piece in profile.collision_skin_parts:included.append(piece)
    for surface: Dictionary in g.interaction_mode.picker.surfaces:
        if surface.node.visible and String(surface.node.name) in included:surface_nodes.append(surface)
    check(not surface_nodes.is_empty(), model_name + " superfície corporal")
    await settle(180)
    await sample_window("em_pe",90)
    for posture in [7,8]:
        g.select_base(posture)
        await sample_window("transicao_" + str(posture),210)
        await sample_window("repouso_" + str(posture),120)
    if OS.has_environment("ROSE_CONTACT_CAPTURE"):
        g.free()
        return
    g.framing.yaw = 0.
    g.framing.pitch = 55.
    g.framing.target = g.core.com
    g.framing.apply(g.camera)
    var point := leg_touch("l")
    if point.is_finite():
        new_scenario()
        for tick in 120:
            motion(12, point + Vector2(-60., 24.) * smoothstep(0.,1.,tick / 55.))
            await physics_frame
            tick_cost.append(g.tick_us)
            if tick % 12 == 0:sample()
        touch(12,point,false)
        report("arraste_perto_do_chao")
    else:
        check(false,model_name + " sem pega para o gesto junto ao piso")
    g.select_base(0)
    await settle(240)
    var omega := Vector3.RIGHT * 3.
    for body: RigidBody3D in g.core.bodies.values():
        body.apply_central_impulse((Vector3.UP * 1.5 + omega.cross(body.global_position-g.core.com)) * body.mass)
        var inverse := body.get_inverse_inertia_tensor()
        if absf(inverse.determinant()) > .000001:body.apply_torque_impulse(inverse.inverse() * omega)
    await sample_window("queda",240)
    g.free()
    await exercise_platform(profile)

func exercise_platform(profile: Resource) -> void:
    g = load("res://gameplay/main.tscn").instantiate()
    g.profile = profile
    g.character_catalog = g.character_catalog.duplicate(true)
    g.character_catalog.characters.assign([profile])
    root.add_child(g)
    current_scene = g
    var ground: Node3D = g.get_node("Ground")
    ground.global_position.y -= .22
    var platform := StaticBody3D.new()
    platform.collision_layer = profile.ground_mask
    var box := BoxShape3D.new()
    box.size = Vector3(3., .14, 3.)
    var platform_shape := CollisionShape3D.new()
    platform_shape.shape = box
    platform.add_child(platform_shape)
    g.add_child(platform)
    platform.global_position = Vector3(0., -.07, 0.)
    normal = Vector3.UP
    plane_height = platform.global_position.y + box.size.y * .5
    surface_nodes.clear()
    var included: Array = [profile.mesh_roles.skin,profile.mesh_roles.get("face","")]
    for piece in profile.collision_skin_parts:included.append(piece)
    for surface: Dictionary in g.interaction_mode.picker.surfaces:
        if surface.node.visible and String(surface.node.name) in included:surface_nodes.append(surface)
    g.cloth.set_quality(0)
    await settle(180)
    g.select_base(8)
    await settle(244)
    await sample_window("plataforma",120)
    var supported := false
    for role in g.core.active_support:
        if g.core.bodies[role].support_body == platform:supported = true
    check(supported,model_name + " suporte real na plataforma elevada")
    g.free()

func run() -> void:
    root.size = Vector2i(480,800)
    for profile: Resource in load("res://gameplay/ui/characters.tres").characters:
        var args := OS.get_cmdline_user_args()
        if "rose" in args or "buburosto" in args:
            if profile.character_id not in args:continue
        await exercise(profile)
    print("Corpo e piso · ", failures)
    quit(int(not failures.is_empty()))
