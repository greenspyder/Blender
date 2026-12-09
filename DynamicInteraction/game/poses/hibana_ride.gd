extends RefCounted
## Menu V2 pose: ride — Hibana cavalgando (traseira / vaginal).
##
## Fonte: blender-models/hibana_ride.blend, acao kat.001, armature rig.002.
## Frames de foco 221-261: um ciclo de thrust completo, medido na matriz
## avaliada (pb.matrix). Tudo keyframed — sem fisica, mola, driver, shape
## keys, soft body ou cloth em body.011. A replicacao no Godot e um
## movimento secundario com atraso, travado no ciclo de thrust.
##
## Ciclo: 40 frames a 24 fps = 0,6 Hz (periodo 1,667 s).
## Quadril (hips): rotX 13,9 deg, locZ 51 mm (sobe/desce), locX 31 mm.
## Peitos (DEF-breast.L/R): rotX ~13,6 deg, locX ~78 mm, locZ ~32 mm;
## o pico de rotX cai ~17 frames DEPOIS do quadril (lag de 0,425 ciclo).
## Nadegas (DEF-ass.L/R): locZ ~84-100 mm, locX ~20-26 mm. A rotacao
## em Euler das nadegas nao e confiavel (volta de angulo: 354/192 deg),
## por isso as nadegas sao dirigidas so por translacao.
##
## Eixos: medicao do Blender em espaco de mundo, mapeada para o espaco do
## esqueleto do Godot (Blender X -> Godot X lateral; Blender Y -> Godot Z
## profundidade; Blender Z -> Godot Y altura). Na cavalgada o movimento
## dominante e vertical (sobe/desce) com balanco lateral; quase nao ha
## avancado/recuo em profundidade.
##
## Peca: o penis novo do agente 2 (penis.001 do hibana_blow),
## res://assets/penis_hibana.glb, engajado na ancora vaginal da Hibana
## (adult_interaction.HIBANA_ANCHORS["vaginal"]).
## Lineart: malha bakada do Line Art do agente 3, seguida pelo rig.
## Este arquivo nao carrega nenhum dos dois (sao verificados com
## ResourceLoader.exists); o Menu V2 os resolve na integracao.

const POSE_ID := "ride"
const POSE_NAME := "Cavalgada (traseira)"
const PRIMARY_ZONE := "vaginal"
const CHARACTER := "hibana"

## Frames de foco no hibana_ride.blend (um ciclo de thrust).
const FOCUS_START := 221
const FOCUS_END := 261
const CYCLE_FRAMES := 40
const CYCLE_FPS := 24.0
const CYCLE_HZ := 0.6
const CYCLE_PERIOD := 1.0 / CYCLE_HZ

## Enquadramento da estacao traseira (mesmo da "rear" legada):
## base 6, zoom 1,00, reach 0,60, altura 0,10, chao 0,10, push 0,090,
## pull 0,50, shift 0,03, de costas.
const FRAMING := {"base": 6, "zoom": 1.0, "reach": 0.60, "height": 0.10, "floor": 0.10, "push": 0.090, "pull": 0.50, "shift": 0.03, "face": "back", "pose": "rear"}

const PENIS_PATH := "res://assets/penis_hibana.glb"
const LINEART_PATH := "res://assets/hibana_lineart.glb"
## Chave da ancora vaginal em adult_interaction.HIBANA_ANCHORS.
const ANCHOR_KIND := "vaginal"

## Canais de movimento. Cada canal: osso do esqueleto Godot, amplitude de
## rotacao (radianos, por eixo) e de translacao (metros, por eixo), e a
## fase de pico (em ciclos, 0-1) de cada eixo, medida a partir do inicio
## do ciclo (frame 221). O valor de um eixo e amp * cos(TAU * (fase - pico)):
## maximo na fase de pico medida, minimo meio ciclo depois.
## "assumido" = sem pico medido para o eixo; usa o pico do canal principal
## do mesmo osso (rotX para os peitos, locZ para as nadegas, 0 para o quadril).
const CHANNELS := [
	{
		"bone": "DEF-spine", "label": "hips",
		"amp_rot": Vector3(0.12139, 0.0, 0.0),
		"peak_rot": Vector3(0.0, 0.0, 0.0),
		"amp_pos": Vector3(0.01535, 0.0256, 0.00185),
		"peak_pos": Vector3(0.0, 0.0, 0.0),
	},
	{
		"bone": "DEF-breast.L", "label": "breast_l",
		"amp_rot": Vector3(0.11878, 0.0, 0.0),
		"peak_rot": Vector3(0.425, 0.0, 0.0),
		"amp_pos": Vector3(0.03885, 0.0168, 0.00015),
		"peak_pos": Vector3(0.425, 0.925, 0.425),
	},
	{
		"bone": "DEF-breast.R", "label": "breast_r",
		"amp_rot": Vector3(0.11791, 0.0, 0.0),
		"peak_rot": Vector3(0.425, 0.0, 0.0),
		"amp_pos": Vector3(0.03975, 0.01565, 0.00015),
		"peak_pos": Vector3(0.425, 0.925, 0.425),
	},
	{
		"bone": "DEF-ass.L", "label": "ass_l",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.01315, 0.0422, 0.00595),
		"peak_pos": Vector3(0.9, 0.9, 0.9),
	},
	{
		"bone": "DEF-ass.R", "label": "ass_r",
		"amp_rot": Vector3.ZERO,
		"peak_rot": Vector3.ZERO,
		"amp_pos": Vector3(0.0099, 0.04985, 0.0038),
		"peak_pos": Vector3(0.075, 0.075, 0.075),
	},
]

## Fase do ciclo de thrust (0-1) para o tempo t em segundos.
func cycle_phase(t: float) -> float:
	return fposmod(t * CYCLE_HZ, 1.0)

func _chan(phase: float, amp: float, peak: float) -> float:
	return amp * cos(TAU * (phase - peak))

## Amostra do movimento no tempo t (segundos): {nome do osso: {"rot": Vector3
## (radianos), "pos": Vector3 (metros)}}. Offsets em torno da pose base da
## cavalgada, no espaco do esqueleto. O integrador aplica com
## Skeleton3D.set_bone_pose_rotation/position (ou soma ao pose do Active Body).
func sample(t: float) -> Dictionary:
	var phase: float = cycle_phase(t)
	var out: Dictionary = {}
	for ch in CHANNELS:
		var rot := Vector3(
			_chan(phase, ch["amp_rot"].x, ch["peak_rot"].x),
			_chan(phase, ch["amp_rot"].y, ch["peak_rot"].y),
			_chan(phase, ch["amp_rot"].z, ch["peak_rot"].z)
		)
		var pos := Vector3(
			_chan(phase, ch["amp_pos"].x, ch["peak_pos"].x),
			_chan(phase, ch["amp_pos"].y, ch["peak_pos"].y),
			_chan(phase, ch["amp_pos"].z, ch["peak_pos"].z)
		)
		out[ch["bone"]] = {"rot": rot, "pos": pos}
	return out

## Ossos dirigidos por esta pose, na ordem dos canais.
func bone_names() -> Array:
	var out: Array = []
	for ch in CHANNELS:
		out.append(ch["bone"])
	return out

## A peca nova (agente 2) ja esta no projeto?
func penis_available() -> bool:
	return ResourceLoader.exists(PENIS_PATH)

## A lineart bakada (agente 3) ja esta no projeto?
func lineart_available() -> bool:
	return ResourceLoader.exists(LINEART_PATH)

## Especificacao completa da pose para o Menu V2 consumir.
## Postura base medida no Blender (media nos frames de foco, frames 221-261 (1 ciclo, 0,6 Hz)),
## relativa ao osso "root" (remove o posicionamento da personagem na cena),
## em espaco do esqueleto Godot (rot como Quaternion, pos como Vector3).
## O palco aplica antes do movimento; o movimento (sample/mandibula/quadril)
## soma POR CIMA desta postura (nao por cima da T-pose).
const BASE_POSE := {
	"DEF-ass.L": {"rot": Quaternion(0.443650, -0.507678, -0.407286, -0.616081), "pos": Vector3(0.177112, 0.410488, -0.064160)},
	"DEF-ass.R": {"rot": Quaternion(0.468521, -0.428818, 0.378163, 0.673496), "pos": Vector3(-0.146951, 0.394014, -0.042103)},
	"DEF-breast.L": {"rot": Quaternion(0.002607, 0.060522, -0.736641, 0.673566), "pos": Vector3(0.061194, 0.754290, -0.333907)},
	"DEF-breast.R": {"rot": Quaternion(0.034410, 0.024456, -0.738605, 0.672815), "pos": Vector3(-0.127950, 0.738428, -0.328408)},
	"DEF-brow.B.L": {"rot": Quaternion(0.235328, 0.577455, 0.741652, -0.247223), "pos": Vector3(0.071953, 0.788848, -0.635554)},
	"DEF-brow.B.L.001": {"rot": Quaternion(0.352008, 0.502190, 0.670110, -0.418148), "pos": Vector3(0.050835, 0.785689, -0.661080)},
	"DEF-brow.B.L.002": {"rot": Quaternion(0.438449, 0.366534, 0.560200, -0.599659), "pos": Vector3(0.020615, 0.778679, -0.674719)},
	"DEF-brow.B.L.003": {"rot": Quaternion(0.464067, 0.227183, 0.461892, -0.720892), "pos": Vector3(0.002544, 0.771875, -0.672707)},
	"DEF-brow.B.L.004": {"rot": Quaternion(0.375369, -0.203940, 0.457752, -0.779724), "pos": Vector3(-0.014349, 0.761709, -0.662206)},
	"DEF-brow.B.R": {"rot": Quaternion(0.227715, 0.641141, -0.702693, 0.208102), "pos": Vector3(-0.163917, 0.770608, -0.627313)},
	"DEF-brow.B.R.001": {"rot": Quaternion(0.359639, 0.566587, -0.641268, 0.372040), "pos": Vector3(-0.144386, 0.770592, -0.654259)},
	"DEF-brow.B.R.002": {"rot": Quaternion(0.463581, 0.429263, -0.545218, 0.550966), "pos": Vector3(-0.114468, 0.768233, -0.669999)},
	"DEF-brow.B.R.003": {"rot": Quaternion(0.501873, 0.287058, -0.458887, 0.674644), "pos": Vector3(-0.095471, 0.764296, -0.669282)},
	"DEF-brow.B.R.004": {"rot": Quaternion(0.418170, -0.140792, -0.484896, 0.755107), "pos": Vector3(-0.076530, 0.756901, -0.660033)},
	"DEF-brow.T.L": {"rot": Quaternion(0.414914, 0.825802, -0.338436, -0.177082), "pos": Vector3(0.077751, 0.772530, -0.602061)},
	"DEF-brow.T.L.001": {"rot": Quaternion(0.326157, -0.879053, 0.166955, 0.304982), "pos": Vector3(0.076979, 0.826028, -0.641462)},
	"DEF-brow.T.L.002": {"rot": Quaternion(0.458572, -0.677036, 0.175923, 0.548075), "pos": Vector3(0.022639, 0.786304, -0.692105)},
	"DEF-brow.T.L.003": {"rot": Quaternion(0.688213, -0.435702, -0.059332, 0.577068), "pos": Vector3(-0.017994, 0.767051, -0.691145)},
	"DEF-brow.T.R": {"rot": Quaternion(0.438856, 0.802932, 0.386411, 0.115727), "pos": Vector3(-0.164803, 0.753773, -0.593587)},
	"DEF-brow.T.R.001": {"rot": Quaternion(0.295676, -0.873658, -0.245447, -0.298418), "pos": Vector3(-0.174990, 0.806543, -0.632658)},
	"DEF-brow.T.R.002": {"rot": Quaternion(0.408573, -0.680136, -0.243426, -0.557877), "pos": Vector3(-0.118841, 0.775363, -0.687162)},
	"DEF-brow.T.R.003": {"rot": Quaternion(0.643348, -0.458804, 0.001587, -0.612862), "pos": Vector3(-0.075765, 0.762583, -0.689126)},
	"DEF-cheek.B.L": {"rot": Quaternion(0.799020, 0.413683, -0.409024, 0.152091), "pos": Vector3(-0.002497, 0.658458, -0.587396)},
	"DEF-cheek.B.L.001": {"rot": Quaternion(0.364156, 0.845426, -0.344094, -0.185054), "pos": Vector3(0.082413, 0.716919, -0.552197)},
	"DEF-cheek.B.R": {"rot": Quaternion(0.798680, 0.375390, 0.411618, -0.227517), "pos": Vector3(-0.067168, 0.653457, -0.585137)},
	"DEF-cheek.B.R.001": {"rot": Quaternion(0.389090, 0.822327, 0.395328, 0.126897), "pos": Vector3(-0.157398, 0.698374, -0.543818)},
	"DEF-cheek.T.L": {"rot": Quaternion(0.655347, -0.537064, 0.470479, -0.246438), "pos": Vector3(0.077751, 0.772530, -0.602061)},
	"DEF-cheek.T.L.001": {"rot": Quaternion(0.479109, -0.307306, 0.782168, 0.253439), "pos": Vector3(0.052738, 0.706021, -0.603453)},
	"DEF-cheek.T.R": {"rot": Quaternion(0.655609, -0.490309, -0.532994, 0.213756), "pos": Vector3(-0.164803, 0.753773, -0.593587)},
	"DEF-cheek.T.R.001": {"rot": Quaternion(0.430633, -0.254759, -0.819726, -0.278750), "pos": Vector3(-0.130030, 0.691887, -0.597067)},
	"DEF-chin": {"rot": Quaternion(0.075836, -0.996222, -0.039773, 0.014446), "pos": Vector3(-0.029956, 0.619839, -0.526660)},
	"DEF-chin.001": {"rot": Quaternion(0.465332, 0.884124, 0.026009, -0.033378), "pos": Vector3(-0.030458, 0.616484, -0.548430)},
	"DEF-chin.L": {"rot": Quaternion(0.175422, -0.868374, 0.448831, 0.117068), "pos": Vector3(0.029129, 0.675953, -0.507536)},
	"DEF-chin.R": {"rot": Quaternion(0.150147, -0.834755, -0.520243, -0.099934), "pos": Vector3(-0.095487, 0.666316, -0.503182)},
	"DEF-ear.L": {"rot": Quaternion(0.415817, 0.904763, -0.092005, -0.005944), "pos": Vector3(0.088631, 0.786727, -0.518786)},
	"DEF-ear.L.001": {"rot": Quaternion(0.723646, 0.643061, -0.162096, 0.191137), "pos": Vector3(0.091802, 0.819721, -0.547315)},
	"DEF-ear.L.002": {"rot": Quaternion(0.884965, -0.080343, -0.195923, 0.414723), "pos": Vector3(0.105736, 0.844919, -0.543823)},
	"DEF-ear.L.003": {"rot": Quaternion(0.645065, -0.619594, -0.109921, 0.433488), "pos": Vector3(0.116977, 0.832692, -0.507295)},
	"DEF-ear.L.004": {"rot": Quaternion(0.278390, -0.910828, -0.047248, 0.301097), "pos": Vector3(0.103325, 0.801798, -0.500111)},
	"DEF-ear.R": {"rot": Quaternion(0.417921, 0.894656, 0.146988, -0.057673), "pos": Vector3(-0.171928, 0.766577, -0.509683)},
	"DEF-ear.R.001": {"rot": Quaternion(0.711970, 0.621614, 0.185873, -0.268601), "pos": Vector3(-0.182100, 0.798540, -0.537745)},
	"DEF-ear.R.002": {"rot": Quaternion(0.856661, -0.109590, 0.158220, -0.478632), "pos": Vector3(-0.199463, 0.821317, -0.533159)},
	"DEF-ear.R.003": {"rot": Quaternion(0.613181, -0.640936, 0.039328, -0.460069), "pos": Vector3(-0.206131, 0.807705, -0.496006)},
	"DEF-ear.R.004": {"rot": Quaternion(0.255836, -0.921690, -0.032797, -0.289759), "pos": Vector3(-0.187431, 0.779313, -0.489952)},
	"DEF-eye.L": {"rot": Quaternion(0.025356, 0.016685, -0.944155, 0.328099), "pos": Vector3(0.011430, 0.774500, -0.604914)},
	"DEF-eye.R": {"rot": Quaternion(0.032785, -0.067566, 0.941188, -0.329432), "pos": Vector3(-0.099930, 0.765888, -0.601024)},
	"DEF-eye_iris.L": {"rot": Quaternion(0.025356, 0.016685, -0.944155, 0.328099), "pos": Vector3(0.013502, 0.753204, -0.631791)},
	"DEF-eye_iris.R": {"rot": Quaternion(0.032785, -0.067566, 0.941188, -0.329432), "pos": Vector3(-0.100567, 0.744383, -0.627806)},
	"DEF-eye_master.L": {"rot": Quaternion(0.003940, 0.009109, -0.943718, 0.330603), "pos": Vector3(0.011430, 0.774500, -0.604915)},
	"DEF-eye_master.R": {"rot": Quaternion(0.011242, -0.075167, 0.940912, -0.330013), "pos": Vector3(-0.099930, 0.765889, -0.601024)},
	"DEF-f_index.01.L": {"rot": Quaternion(0.561965, -0.567586, 0.540757, 0.263863), "pos": Vector3(0.027226, 0.544288, -0.629509)},
	"DEF-f_index.01.R": {"rot": Quaternion(0.371600, 0.871102, 0.320562, 0.018309), "pos": Vector3(-0.236379, 0.596297, -0.513961)},
	"DEF-f_index.02.L": {"rot": Quaternion(0.629553, -0.505902, 0.498728, 0.314637), "pos": Vector3(-0.020606, 0.525702, -0.641589)},
	"DEF-f_index.02.R": {"rot": Quaternion(0.476481, 0.817407, 0.321562, -0.037538), "pos": Vector3(-0.248102, 0.633721, -0.555019)},
	"DEF-f_index.03.L": {"rot": Quaternion(0.722641, -0.349724, 0.412460, 0.430534), "pos": Vector3(-0.048218, 0.516273, -0.641861)},
	"DEF-f_index.03.R": {"rot": Quaternion(0.485447, 0.816299, 0.310941, -0.036231), "pos": Vector3(-0.259658, 0.657406, -0.572059)},
	"DEF-f_middle.01.L": {"rot": Quaternion(0.545414, -0.533511, 0.598591, 0.244084), "pos": Vector3(0.028600, 0.520474, -0.619830)},
	"DEF-f_middle.01.R": {"rot": Quaternion(0.396261, 0.843518, 0.355981, 0.068781), "pos": Vector3(-0.256713, 0.583324, -0.527281)},
	"DEF-f_middle.02.L": {"rot": Quaternion(0.619693, -0.480377, 0.533181, 0.317705), "pos": Vector3(-0.028728, 0.502288, -0.637773)},
	"DEF-f_middle.02.R": {"rot": Quaternion(0.482723, 0.805697, 0.343260, -0.001730), "pos": Vector3(-0.267945, 0.631821, -0.573008)},
	"DEF-f_middle.03.L": {"rot": Quaternion(0.713155, -0.314529, 0.467964, 0.416522), "pos": Vector3(-0.054157, 0.495534, -0.638565)},
	"DEF-f_middle.03.R": {"rot": Quaternion(0.497959, 0.787450, 0.363168, 0.008225), "pos": Vector3(-0.277421, 0.653819, -0.588128)},
	"DEF-f_pinky.01.L": {"rot": Quaternion(0.531068, -0.535180, 0.605166, 0.255584), "pos": Vector3(0.039042, 0.488855, -0.600791)},
	"DEF-f_pinky.01.R": {"rot": Quaternion(0.405828, 0.843410, 0.342916, 0.079821), "pos": Vector3(-0.283490, 0.555438, -0.541085)},
	"DEF-f_pinky.02.L": {"rot": Quaternion(0.567053, -0.436443, 0.611853, 0.337052), "pos": Vector3(-0.003524, 0.476819, -0.614972)},
	"DEF-f_pinky.02.R": {"rot": Quaternion(0.515611, 0.769521, 0.366037, 0.089442), "pos": Vector3(-0.290681, 0.592425, -0.573997)},
	"DEF-f_pinky.03.L": {"rot": Quaternion(0.643577, -0.279705, 0.551390, 0.451159), "pos": Vector3(-0.023894, 0.475118, -0.617646)},
	"DEF-f_pinky.03.R": {"rot": Quaternion(0.537386, 0.741257, 0.387347, 0.108243), "pos": Vector3(-0.296007, 0.611485, -0.584031)},
	"DEF-f_ring.01.L": {"rot": Quaternion(0.526094, -0.542284, 0.603923, 0.253831), "pos": Vector3(0.033300, 0.502345, -0.610308)},
	"DEF-f_ring.01.R": {"rot": Quaternion(0.412151, 0.842314, 0.339166, 0.074863), "pos": Vector3(-0.272266, 0.569329, -0.535521)},
	"DEF-f_ring.02.L": {"rot": Quaternion(0.583177, -0.473420, 0.573115, 0.327594), "pos": Vector3(-0.024177, 0.485684, -0.630351)},
	"DEF-f_ring.02.R": {"rot": Quaternion(0.513411, 0.784945, 0.344554, 0.039395), "pos": Vector3(-0.282701, 0.619972, -0.579635)},
	"DEF-f_ring.03.L": {"rot": Quaternion(0.681827, -0.289733, 0.525027, 0.418943), "pos": Vector3(-0.048543, 0.481285, -0.632970)},
	"DEF-f_ring.03.R": {"rot": Quaternion(0.523968, 0.752581, 0.392736, 0.069554), "pos": Vector3(-0.290535, 0.642301, -0.592223)},
	"DEF-foot.L": {"rot": Quaternion(0.361908, -0.931840, -0.025803, -0.005515), "pos": Vector3(0.341632, 0.142945, -0.088410)},
	"DEF-foot.R": {"rot": Quaternion(0.293232, -0.956024, 0.000941, 0.005687), "pos": Vector3(-0.231809, 0.129565, -0.064783)},
	"DEF-forearm.L": {"rot": Quaternion(0.328248, -0.342459, 0.877076, 0.075581), "pos": Vector3(0.218521, 0.580110, -0.444560)},
	"DEF-forearm.L.001": {"rot": Quaternion(0.337000, -0.157737, 0.928165, 0.007744), "pos": Vector3(0.164482, 0.572233, -0.510979)},
	"DEF-forearm.R": {"rot": Quaternion(0.233983, -0.234883, -0.938291, 0.098444), "pos": Vector3(-0.284909, 0.553563, -0.315646)},
	"DEF-forearm.R.001": {"rot": Quaternion(0.241947, -0.315957, -0.914120, 0.077573), "pos": Vector3(-0.251045, 0.528345, -0.390108)},
	"DEF-forehead.L": {"rot": Quaternion(0.633721, -0.331277, -0.304481, 0.629242), "pos": Vector3(-0.016664, 0.801523, -0.716690)},
	"DEF-forehead.L.001": {"rot": Quaternion(0.653563, -0.437560, -0.273047, 0.553934), "pos": Vector3(0.027043, 0.816424, -0.708224)},
	"DEF-forehead.L.002": {"rot": Quaternion(0.854811, -0.396907, -0.128816, 0.308495), "pos": Vector3(0.077853, 0.852890, -0.664558)},
	"DEF-forehead.R": {"rot": Quaternion(0.593566, -0.375459, 0.255801, -0.664286), "pos": Vector3(-0.084143, 0.796305, -0.714333)},
	"DEF-forehead.R.001": {"rot": Quaternion(0.618045, -0.476318, 0.215601, -0.587076), "pos": Vector3(-0.128925, 0.804363, -0.702775)},
	"DEF-forehead.R.002": {"rot": Quaternion(0.832464, -0.416150, 0.068011, -0.359439), "pos": Vector3(-0.181578, 0.832828, -0.655493)},
	"DEF-hand.L": {"rot": Quaternion(0.507653, -0.013356, 0.827792, -0.238474), "pos": Vector3(0.110443, 0.564355, -0.577398)},
	"DEF-hand.R": {"rot": Quaternion(0.313159, 0.330286, 0.835594, 0.307613), "pos": Vector3(-0.217182, 0.503128, -0.464569)},
	"DEF-jaw": {"rot": Quaternion(0.389906, -0.919882, -0.042305, 0.000993), "pos": Vector3(-0.031878, 0.664064, -0.483758)},
	"DEF-jaw.L": {"rot": Quaternion(0.893496, -0.430335, 0.118783, 0.048655), "pos": Vector3(0.086379, 0.799818, -0.544196)},
	"DEF-jaw.L.001": {"rot": Quaternion(0.691426, -0.665424, 0.269738, 0.079886), "pos": Vector3(0.069774, 0.750325, -0.504899)},
	"DEF-jaw.R": {"rot": Quaternion(0.882412, -0.421335, -0.182623, -0.102347), "pos": Vector3(-0.173482, 0.779722, -0.535116)},
	"DEF-jaw.R.001": {"rot": Quaternion(0.673404, -0.645038, -0.344118, -0.109711), "pos": Vector3(-0.146788, 0.733578, -0.497333)},
	"DEF-jaw_master": {"rot": Quaternion(0.738734, -0.672665, -0.038696, -0.017216), "pos": Vector3(-0.043552, 0.789770, -0.539656)},
	"DEF-lid.B.L": {"rot": Quaternion(0.786483, -0.302148, -0.534259, -0.068690), "pos": Vector3(-0.005891, 0.744622, -0.630927)},
	"DEF-lid.B.L.001": {"rot": Quaternion(0.737287, -0.214236, -0.615617, -0.177556), "pos": Vector3(0.002437, 0.740827, -0.628599)},
	"DEF-lid.B.L.002": {"rot": Quaternion(0.659787, -0.013510, -0.652896, -0.371786), "pos": Vector3(0.014619, 0.739622, -0.626738)},
	"DEF-lid.B.L.003": {"rot": Quaternion(0.402347, 0.115402, -0.825287, -0.379078), "pos": Vector3(0.027018, 0.746275, -0.624646)},
	"DEF-lid.B.R": {"rot": Quaternion(0.807556, -0.339845, 0.481686, 0.018360), "pos": Vector3(-0.080074, 0.738885, -0.628335)},
	"DEF-lid.B.R.001": {"rot": Quaternion(0.769763, -0.254724, 0.571232, 0.127568), "pos": Vector3(-0.087538, 0.733869, -0.625455)},
	"DEF-lid.B.R.002": {"rot": Quaternion(0.708799, -0.050827, 0.626551, 0.320083), "pos": Vector3(-0.099232, 0.730818, -0.622760)},
	"DEF-lid.B.R.003": {"rot": Quaternion(0.458852, 0.064591, 0.817214, 0.342701), "pos": Vector3(-0.112330, 0.735499, -0.619777)},
	"DEF-lid.T.L": {"rot": Quaternion(0.123436, -0.390434, 0.856593, 0.313964), "pos": Vector3(0.033731, 0.754641, -0.629173)},
	"DEF-lid.T.L.001": {"rot": Quaternion(0.466686, -0.484716, 0.686236, 0.276286), "pos": Vector3(0.028667, 0.759537, -0.637738)},
	"DEF-lid.T.L.002": {"rot": Quaternion(0.659887, -0.466237, 0.505644, 0.302485), "pos": Vector3(0.014025, 0.758356, -0.644375)},
	"DEF-lid.T.L.003": {"rot": Quaternion(0.879203, -0.360780, 0.179896, 0.253925), "pos": Vector3(0.003626, 0.754967, -0.643785)},
	"DEF-lid.T.R": {"rot": Quaternion(0.068977, -0.333960, -0.887907, -0.308762), "pos": Vector3(-0.120545, 0.742710, -0.623782)},
	"DEF-lid.T.R.001": {"rot": Quaternion(0.419836, -0.439725, -0.737373, -0.294381), "pos": Vector3(-0.116900, 0.748280, -0.632652)},
	"DEF-lid.T.R.002": {"rot": Quaternion(0.616602, -0.436135, -0.562742, -0.336021), "pos": Vector3(-0.102747, 0.749326, -0.640295)},
	"DEF-lid.T.R.003": {"rot": Quaternion(0.850223, -0.354465, -0.237664, -0.308207), "pos": Vector3(-0.091935, 0.747577, -0.640446)},
	"DEF-lip.B.L": {"rot": Quaternion(0.696163, 0.404546, -0.570400, 0.162303), "pos": Vector3(-0.033579, 0.638236, -0.589617)},
	"DEF-lip.B.L.001": {"rot": Quaternion(0.735812, 0.500244, -0.451549, 0.066637), "pos": Vector3(-0.017078, 0.644977, -0.589226)},
	"DEF-lip.B.R": {"rot": Quaternion(0.701021, 0.353493, 0.575295, -0.229451), "pos": Vector3(-0.033579, 0.638236, -0.589617)},
	"DEF-lip.B.R.001": {"rot": Quaternion(0.743764, 0.461341, 0.462857, -0.140508), "pos": Vector3(-0.050852, 0.642366, -0.588046)},
	"DEF-lip.T.L": {"rot": Quaternion(0.798174, 0.247025, -0.519497, 0.178944), "pos": Vector3(-0.034823, 0.646526, -0.606884)},
	"DEF-lip.T.L.001": {"rot": Quaternion(0.895850, 0.234219, -0.372600, 0.061343), "pos": Vector3(-0.017311, 0.650503, -0.600430)},
	"DEF-lip.T.R": {"rot": Quaternion(0.799613, 0.199884, 0.508881, -0.248404), "pos": Vector3(-0.034823, 0.646526, -0.606884)},
	"DEF-lip.T.R.001": {"rot": Quaternion(0.900887, 0.202532, 0.358127, -0.138307), "pos": Vector3(-0.052248, 0.647801, -0.599209)},
	"DEF-nose": {"rot": Quaternion(0.797347, -0.602036, -0.037141, -0.020276), "pos": Vector3(-0.042785, 0.727722, -0.655047)},
	"DEF-nose.001": {"rot": Quaternion(0.702605, -0.710321, -0.039669, -0.014731), "pos": Vector3(-0.040509, 0.701642, -0.647638)},
	"DEF-nose.002": {"rot": Quaternion(0.983043, -0.178428, -0.024029, -0.034831), "pos": Vector3(-0.037714, 0.665289, -0.648085)},
	"DEF-nose.003": {"rot": Quaternion(0.995828, 0.080841, -0.014246, -0.039845), "pos": Vector3(-0.036581, 0.658660, -0.630328)},
	"DEF-nose.004": {"rot": Quaternion(0.868021, -0.494721, -0.034231, -0.024875), "pos": Vector3(-0.036256, 0.661059, -0.615729)},
	"DEF-nose.L": {"rot": Quaternion(0.227554, -0.125840, 0.489603, -0.832269), "pos": Vector3(-0.015767, 0.713739, -0.634665)},
	"DEF-nose.L.001": {"rot": Quaternion(0.242447, 0.143055, 0.950879, -0.128780), "pos": Vector3(-0.016394, 0.672805, -0.611720)},
	"DEF-nose.R": {"rot": Quaternion(0.273824, -0.058688, -0.505469, 0.816136), "pos": Vector3(-0.065856, 0.709866, -0.632914)},
	"DEF-nose.R.001": {"rot": Quaternion(0.218397, 0.220296, -0.944891, 0.104657), "pos": Vector3(-0.057360, 0.669637, -0.610289)},
	"DEF-palm.01.L": {"rot": Quaternion(0.456296, -0.629117, 0.588023, 0.224130), "pos": Vector3(0.087927, 0.566505, -0.593852)},
	"DEF-palm.01.R": {"rot": Quaternion(0.494679, 0.818198, 0.292764, 0.011608), "pos": Vector3(-0.215747, 0.531572, -0.473719)},
	"DEF-palm.02.L": {"rot": Quaternion(0.525035, -0.621310, 0.541430, 0.212520), "pos": Vector3(0.090512, 0.552169, -0.592710)},
	"DEF-palm.02.R": {"rot": Quaternion(0.432032, 0.842196, 0.321113, -0.030670), "pos": Vector3(-0.230051, 0.526661, -0.477736)},
	"DEF-palm.03.L": {"rot": Quaternion(0.569495, -0.594264, 0.542932, 0.166584), "pos": Vector3(0.094802, 0.540541, -0.587991)},
	"DEF-palm.03.R": {"rot": Quaternion(0.403693, 0.830159, 0.382144, -0.042829), "pos": Vector3(-0.240810, 0.518072, -0.481204)},
	"DEF-palm.04.L": {"rot": Quaternion(0.579946, -0.621354, 0.492381, 0.187464), "pos": Vector3(0.099836, 0.530257, -0.581550)},
	"DEF-palm.04.R": {"rot": Quaternion(0.381665, 0.852664, 0.347013, -0.082935), "pos": Vector3(-0.249806, 0.507768, -0.484456)},
	"DEF-pelvis.L": {"rot": Quaternion(0.155750, 0.296503, -0.912073, 0.236539), "pos": Vector3(0.000884, 0.453391, 0.029927)},
	"DEF-pelvis.R": {"rot": Quaternion(0.160603, 0.210614, 0.927345, -0.264349), "pos": Vector3(0.000884, 0.453391, 0.029927)},
	"DEF-shin.L": {"rot": Quaternion(0.928806, -0.164591, 0.152554, -0.294885), "pos": Vector3(0.416678, 0.302502, -0.451331)},
	"DEF-shin.L.001": {"rot": Quaternion(0.965127, -0.187882, 0.122777, -0.134744), "pos": Vector3(0.379155, 0.222723, -0.269870)},
	"DEF-shin.R": {"rot": Quaternion(0.925899, -0.163991, -0.270625, 0.206350), "pos": Vector3(-0.415429, 0.305641, -0.404250)},
	"DEF-shin.R.001": {"rot": Quaternion(0.948611, -0.218751, -0.228660, 0.000773), "pos": Vector3(-0.323619, 0.217603, -0.234517)},
	"DEF-shoulder.L": {"rot": Quaternion(0.658320, 0.291148, -0.655371, 0.228772), "pos": Vector3(-0.001502, 0.739062, -0.385082)},
	"DEF-shoulder.R": {"rot": Quaternion(0.655371, 0.228772, 0.658320, -0.291148), "pos": Vector3(-0.066579, 0.733605, -0.383190)},
	"DEF-spine": {"rot": Quaternion(0.023013, -0.998761, -0.042202, 0.012907), "pos": Vector3(0.000884, 0.453391, 0.029927)},
	"DEF-spine.001": {"rot": Quaternion(0.268635, 0.962388, 0.035576, -0.019491), "pos": Vector3(-0.003051, 0.445560, -0.136282)},
	"DEF-spine.002": {"rot": Quaternion(0.470719, 0.881039, 0.029690, -0.036230), "pos": Vector3(-0.010802, 0.515997, -0.251019)},
	"DEF-spine.003": {"rot": Quaternion(0.526939, 0.848765, 0.027841, -0.034018), "pos": Vector3(-0.023456, 0.629232, -0.327633)},
	"DEF-spine.004": {"rot": Quaternion(0.336848, 0.940551, 0.032613, -0.028864), "pos": Vector3(-0.033098, 0.728339, -0.376745)},
	"DEF-spine.005": {"rot": Quaternion(0.365323, 0.929880, 0.031579, -0.029423), "pos": Vector3(-0.038504, 0.773164, -0.431484)},
	"DEF-spine.006": {"rot": Quaternion(0.413170, 0.909670, 0.027905, -0.031810), "pos": Vector3(-0.044008, 0.821146, -0.483282)},
	"DEF-teeth.B": {"rot": Quaternion(0.942838, 0.330554, -0.003651, -0.042163), "pos": Vector3(-0.033909, 0.646137, -0.581567)},
	"DEF-teeth.T": {"rot": Quaternion(0.942838, 0.330554, -0.003651, -0.042163), "pos": Vector3(-0.036150, 0.664751, -0.604525)},
	"DEF-temple.L": {"rot": Quaternion(0.922335, -0.382694, 0.049636, 0.019484), "pos": Vector3(0.093912, 0.849627, -0.593874)},
	"DEF-temple.R": {"rot": Quaternion(0.915803, -0.378177, -0.111057, -0.077161), "pos": Vector3(-0.192003, 0.827516, -0.583884)},
	"DEF-thigh.L": {"rot": Quaternion(0.270143, -0.687652, -0.665159, -0.108265), "pos": Vector3(0.175004, 0.409856, -0.062354)},
	"DEF-thigh.L.001": {"rot": Quaternion(0.237975, -0.822951, -0.487266, -0.169385), "pos": Vector3(0.295841, 0.356179, -0.256842)},
	"DEF-thigh.R": {"rot": Quaternion(0.288891, -0.659237, 0.679327, 0.143049), "pos": Vector3(-0.144555, 0.393298, -0.040745)},
	"DEF-thigh.R.001": {"rot": Quaternion(0.242769, -0.812381, 0.484702, 0.214858), "pos": Vector3(-0.279992, 0.349469, -0.222498)},
	"DEF-thumb.01.L": {"rot": Quaternion(0.010509, -0.836344, 0.048514, 0.545953), "pos": Vector3(0.082182, 0.568664, -0.580436)},
	"DEF-thumb.01.R": {"rot": Quaternion(0.448921, 0.731094, -0.464008, -0.220608), "pos": Vector3(-0.207550, 0.524067, -0.484934)},
	"DEF-thumb.02.L": {"rot": Quaternion(0.039895, -0.850366, 0.015248, 0.524456), "pos": Vector3(0.001102, 0.571803, -0.616235)},
	"DEF-thumb.02.R": {"rot": Quaternion(0.427975, 0.737062, -0.450871, -0.265127), "pos": Vector3(-0.198537, 0.606318, -0.532659)},
	"DEF-thumb.03.L": {"rot": Quaternion(0.035458, 0.861227, -0.079251, -0.500750), "pos": Vector3(-0.027594, 0.570137, -0.630586)},
	"DEF-thumb.03.R": {"rot": Quaternion(0.512440, 0.692279, -0.453571, -0.228972), "pos": Vector3(-0.198702, 0.636419, -0.549722)},
	"DEF-toe.L": {"rot": Quaternion(0.007132, -0.005534, 0.997539, 0.069533), "pos": Vector3(0.345650, 0.049380, -0.190827)},
	"DEF-toe.R": {"rot": Quaternion(0.005251, 0.002021, 0.993919, -0.109966), "pos": Vector3(-0.233328, 0.055038, -0.174842)},
	"DEF-tongue": {"rot": Quaternion(0.902532, 0.428539, 0.000801, -0.042308), "pos": Vector3(-0.034593, 0.658411, -0.573984)},
	"DEF-tongue.001": {"rot": Quaternion(0.964722, 0.259847, -0.006794, -0.041766), "pos": Vector3(-0.035501, 0.677045, -0.558741)},
	"DEF-tongue.002": {"rot": Quaternion(0.994084, -0.100033, -0.021196, -0.036624), "pos": Vector3(-0.035776, 0.693099, -0.531079)},
	"DEF-upper_arm.L": {"rot": Quaternion(0.015131, -0.481742, 0.687662, -0.542970), "pos": Vector3(0.121867, 0.726013, -0.365535)},
	"DEF-upper_arm.L.001": {"rot": Quaternion(0.014066, -0.480269, 0.688687, -0.543005), "pos": Vector3(0.170194, 0.653062, -0.405048)},
	"DEF-upper_arm.R": {"rot": Quaternion(0.064713, 0.307454, 0.539511, -0.781161), "pos": Vector3(-0.184752, 0.700300, -0.356622)},
	"DEF-upper_arm.R.001": {"rot": Quaternion(0.048600, 0.317436, 0.533657, -0.782357), "pos": Vector3(-0.234830, 0.626932, -0.336134)},
}

## Postura base da pose: {osso: {"rot": Quaternion, "pos": Vector3}} em
## espaco do esqueleto. O palco converte para pose local (via matriz de
## mundo -> pose local, usando a hierarquia do Godot) e aplica com
## set_bone_pose_rotation/position.
func base_pose() -> Dictionary:
	return BASE_POSE
func spec() -> Dictionary:
	return {
		"id": POSE_ID,
		"name": POSE_NAME,
		"character": CHARACTER,
		"primary": PRIMARY_ZONE,
		"anchor": ANCHOR_KIND,
		"framing": FRAMING,
		"penis": PENIS_PATH,
		"lineart": LINEART_PATH,
		"focus_frames": Vector2i(FOCUS_START, FOCUS_END),
		"cycle_hz": CYCLE_HZ,
		"cycle_period": CYCLE_PERIOD,
		"bones": bone_names(),
	}
