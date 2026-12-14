class_name ZipperRig
extends RefCounted
## Junta os módulos: superfície + 2 ossos de massa com mola + contenção + painéis.
## Sem nós nem renderização: a cena (main.gd) e o benchmark (tools/bench.gd) usam o
## mesmo objeto, então o que é medido é exatamente o que é desenhado.
##
## Ordem por passo de física:
##   1. cobertura/contenção de cada massa a partir do progresso do zíper
##   2. mola de cada massa (forçante = -aceleração do tronco, alvo = compressão * c)
##   3. LBS de translação na superfície do corpo
##   4. tecido reavaliado sobre o corpo deformado

const SurfaceScript := preload("res://scripts/core/torso_surface.gd")
const OpeningScript := preload("res://scripts/core/panel_opening.gd")
const SpringScript := preload("res://scripts/core/soft_mass_spring.gd")
const ContainmentScript := preload("res://scripts/core/containment.gd")

var surface: SurfaceScript = SurfaceScript.new()
var opening: OpeningScript = OpeningScript.new()
var containment: ContainmentScript = ContainmentScript.new()
var springs: Array = []
var contain := PackedFloat32Array([1.0, 1.0])
var progress := 0.0


func build() -> void:
	surface.build()
	opening.build(surface)
	springs.clear()
	for k: int in 2:
		var sp: SpringScript = SpringScript.new()
		sp.dome_height = surface.mass_height
		sp.setup(surface.mass_frames[k])
		springs.append(sp)
	opening.update(surface, progress)


## Assenta as massas no estado atual (útil ao iniciar fechado).
func settle(steps: int, dt: float) -> void:
	for _i: int in steps:
		step(dt, progress, Vector3.ZERO, false)
	opening.update(surface, progress)


func step(dt: float, new_progress: float, a_local: Vector3, update_cloth: bool = true) -> void:
	progress = clampf(new_progress, 0.0, 1.0)
	for k: int in 2:
		var cov := containment.coverage(surface, opening, progress, k)
		contain[k] = containment.containment(cov)
		var sp: SpringScript = springs[k]
		sp.step(dt, contain[k], a_local)
	var s0: SpringScript = springs[0]
	var s1: SpringScript = springs[1]
	surface.deform(s0.d, s1.d)
	if update_cloth:
		opening.update(surface, progress)


func spring(k: int) -> SpringScript:
	return springs[k]
