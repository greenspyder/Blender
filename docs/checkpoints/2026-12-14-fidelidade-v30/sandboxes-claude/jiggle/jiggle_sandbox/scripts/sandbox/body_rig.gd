class_name BodyRig
extends RefCounted
## Esqueleto procedural mínimo: Root > Pelvis > Spine > Chest, e quatro ossos de
## jiggle (dois no peito, dois na pelve). O +Z de cada osso de jiggle aponta para
## fora da superfície do tronco (frente no peito, trás na pelve).

const NAMES: Array[String] = ["Root", "Pelvis", "Spine", "Chest", "JiggleChest.L", "JiggleChest.R", "JigglePelvis.L", "JigglePelvis.R"]
const PARENT: Array[int] = [-1, 0, 1, 2, 3, 3, 1, 1]
const JIGGLE: Array[int] = [4, 5, 6, 7]
const ROOT := 0
const PELVIS := 1
const SPINE := 2
const CHEST := 3

## (rx, ry, rz, c) por osso de jiggle.
const SHAPE_CHEST := Vector4(0.075, 0.07, 0.065, 0.035)
const SHAPE_PELVIS := Vector4(0.085, 0.08, 0.065, 0.030)

## Caixas do tronco: [osso, meia-extensão, centro em espaço do esqueleto].
const BOXES := [
	[CHEST, Vector3(0.17, 0.15, 0.10), Vector3(0.0, 1.30, 0.0)],
	[SPINE, Vector3(0.14, 0.06, 0.085), Vector3(0.0, 1.07, 0.0)],
	[PELVIS, Vector3(0.18, 0.11, 0.11), Vector3(0.0, 0.95, 0.0)],
]


static func rest_of(i: int) -> Transform3D:
	var flip := Basis(Vector3.UP, PI)
	match i:
		0:
			return Transform3D(Basis.IDENTITY, Vector3.ZERO)
		1:
			return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.95, 0.0))
		2:
			return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.12, 0.0))
		3:
			return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.23, 0.0))
		4:
			return Transform3D(Basis.IDENTITY, Vector3(0.085, -0.03, 0.10))
		5:
			return Transform3D(Basis.IDENTITY, Vector3(-0.085, -0.03, 0.10))
		6:
			return Transform3D(flip, Vector3(0.095, -0.03, -0.11))
		7:
			return Transform3D(flip, Vector3(-0.095, -0.03, -0.11))
	return Transform3D.IDENTITY


static func shape_of(bone: int) -> Vector4:
	return SHAPE_CHEST if bone == 4 or bone == 5 else SHAPE_PELVIS


## Distância pivô -> ponta simulada: centro da massa + meio raio.
static func rest_length_of(bone: int) -> float:
	var s := shape_of(bone)
	return s.w + 0.5 * s.z


static func build(skeleton: Skeleton3D) -> void:
	skeleton.clear_bones()
	for n in NAMES:
		skeleton.add_bone(n)
	for i in NAMES.size():
		if PARENT[i] >= 0:
			skeleton.set_bone_parent(i, PARENT[i])
	for i in NAMES.size():
		skeleton.set_bone_rest(i, rest_of(i))
	skeleton.reset_bone_poses()
