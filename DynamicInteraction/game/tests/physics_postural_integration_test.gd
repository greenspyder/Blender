extends "res://tests/wardrobe_recovery_touch_test.gd"
## Exercita vestuário e memória postural juntos, pelo viewport da cena principal.
const MAIN_SCENE = "res://gameplay/main.tscn"
const ClothController = preload("res://cloth/controller.gd")

func settle(ticks: int) -> void:
    for tick in ticks:
        await physics_frame

func touch_body(point: Vector2, pressed: bool) -> void:
    var event := InputEventScreenTouch.new()
    event.index = 7
    event.position = point
    event.pressed = pressed
    root.push_input(event, true)

func count_controllers() -> int:
    var controllers := 0
    for node in game.find_children("*", "Node3D", true, false):
        if node is ClothController:
            controllers += 1
    return controllers

func test_profile(model: String) -> void:
    expect(game.profile.character_id == model, "perfil ativo " + model)
    expect(game.postural_intelligence and not game.postural_memory.has_memory, "memória habilitada e limpa " + model)
    expect(game.find_children("*", "RigidBody3D", true, false).size() == 16 and count_controllers() == 1, "controladores únicos " + model)
    game.set_physics_quality(0)
    game.set_interaction(1)
    game.cloth.set_accessory_enabled(false)
    game.cloth.select_catalog_outfit(game.cloth.outfit_id)
    game.framing.yaw = 0.
    game.framing.apply(game.camera)
    await settle(120)
    expect(await remove("blusa"), "remoção por arraste " + model)
    var cloth = game.cloth
    if not cloth.dropped.has("blusa"):
        return
    var item: MeshInstance3D = cloth.dropped.blusa
    var loose: WeakRef = weakref(item)
    var chest_proxy: Dictionary = {}
    for collider in cloth.envelope.volumes:
        if collider.role == "chest":
            chest_proxy = collider
            break
    if chest_proxy.is_empty():
        issues.append("volume têxtil do tronco ausente " + model)
        return

    var chest_before: Transform3D = chest_proxy.transform
    var cloth_before: Vector3 = item.solver.position[0]
    game.select_base(1)
    await settle(180)
    expect(chest_before.origin.distance_to(chest_proxy.transform.origin) > game.core.leg * .05, "volume acompanha postura sentada " + model)
    expect(Transform3D(chest_proxy.transform).is_equal_approx(cloth.envelope.frame(chest_proxy.bone)), "volume segue o esqueleto apresentado " + model)
    expect(cloth.dropped.get("blusa") == item and cloth_before.distance_to(item.solver.position[0]) > .01, "tecido solto avança durante transição " + model)

    game.set_interaction(0)
    var point: Vector2 = game.camera.unproject_position(game.core.bodies.chest.global_position)
    touch_body(point, true)
    await settle(4)
    expect(game.drag_id == 7 and game.postural_memory.armed, "pega corporal arma memória na cena principal " + model)
    var motion := InputEventScreenDrag.new()
    motion.index = 7
    motion.position = point + Vector2(10., -15.)
    root.push_input(motion, true)
    await settle(18)
    touch_body(motion.position, false)
    await settle(200)
    expect(game.drag_id == -2 and game.postural_memory.has_memory, "liberação consolida memória " + model)
    var finite: bool = game.core.com.is_finite() and item.faults == 0
    for particle: Vector3 in item.solver.position:
        finite = finite and particle.is_finite()
    expect(finite, "tecido e corpo finitos durante a pega " + model)

    game.set_interaction(1)
    await open_menu()
    await tap_control(game.interface.wardrobe.options[cloth.outfit_id])
    await process_frame
    expect(visible("blusa") and loose.get_ref() == null, "restauração após acomodação " + model)
    await close_menu()
    print(model, " · postura ", game.posture_status(), " · memória ", game.postural_memory.last_status, " · blusa ", cloth.piece_state("blusa"))

func run() -> void:
    root.size = Vector2i(480, 800)
    if change_scene_to_file(MAIN_SCENE) != OK:
        quit(1)
        return
    await scene_changed
    game = current_scene
    await test_profile("rose")

    var old_cloth: WeakRef = weakref(game.cloth)
    if not game.select_character("buburosto"):
        issues.append("troca para BUBUROSTO")
        quit(1)
        return
    await scene_changed
    game = current_scene
    expect(old_cloth.get_ref() == null, "troca libera o controlador anterior")
    await test_profile("buburosto")

    var old_body: WeakRef = weakref(game.core.bodies.pelvis)
    if reload_current_scene() != OK:
        issues.append("reinicialização da cena")
        quit(1)
        return
    await scene_changed
    game = current_scene
    expect(old_body.get_ref() == null and game.profile.character_id == "buburosto", "reinicialização libera o corpo anterior")
    expect(game.postural_intelligence and not game.postural_memory.has_memory and game.cloth.dropped.is_empty() and count_controllers() == 1, "reinicialização limpa os dois sistemas")
    print("Física e postura · falhas ", issues)
    quit(int(not issues.is_empty()))
