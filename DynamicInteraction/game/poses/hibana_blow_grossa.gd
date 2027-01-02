extends "res://poses/blow_body.gd"
## Menu V2 — pose especifica `blow_grossa` (Lucas 2026-12-16).
##
## A `blow` herdada foi autorada para boca de ~70 mm. A haste
## renderizada no palco tem raio p50 de ~40-61 mm (diametro
## ~80-122 mm, medido nos bins de blow-rosto/selo), entao pinagem
## sozinha furava labio/bochecha/canal no pico aberto. Esta pose
## NAO encolhe a peca: ela autora cabeca/rosto/boca para a
## grossura real, sobre o mesmo corpo/mecanismo da `blow`:
## - cabeca/pescoco mais erguidos (rosto legivel em perfil, como
##   na referencia d9988248 e no V30 ato 3; garganta continua
##   dentro de cabeca/pescoco e a mira do palco re-mira o par);
## - abertura labial alvo de 112 mm (mandibula + labios + queixo
##   acompanhando), com o anel do palco selando no diametro local;
## - bochechas/mandibula afastadas lateralmente com o volume
##   (boca cheia da referencia, sem o bulge rosa gigante);
## - lingua sob a haste o ciclo inteiro, ponta junto ao labio
##   inferior na fase rasa (d9988248);
## - vaivem/succao em loop continuo de 18 frames a 19,8 fps
##   = 1,10 Hz, boca abre no mergulho e segue a peca na retirada.
##   A `blow` herdada desacelera por 3 ciclos e para em f684
##   (~2,73 s, comportamento do V30 ato 3); nesta pose especifica
##   a animacao NAO para (Lucas 2026-12-16): o relogio do corpo/
##   boca envolve no ciclo uniforme, sem a parada herdada. O
##   frame_for_time continua linear p/ o evento de fluido.
## Cabelo: corretivo proprio (copia do da blow) e o palco recolhe
## so a mecha frontal nesta pose — a cortina de tras fica, para
## nao ler calota careca. Mao dele: palco assenta uma mao na
## nuca pelo lado de tras e a outra fora do rosto (ver
## _seat_blow_hands em pose_stage.gd).

const POSE_ID := "blow_grossa"
const POSE_NAME := "Blow (grossura)"
const POSE_DESCRIPTION := "Oral autorado para a grossura real da haste (boca 112 mm)"

## Abertura alvo (mm): haste p50 40-61 mm de raio -> boca precisa
## abrir na faixa do diametro local, nao nos 70 mm herdados.
const APERTURE_OPEN_MM := 96.0 # Lucas: rosto intacto, entra ate onde der
## Drive extra sobre o herdado (62 bot + 28 top = 90 mm de osso
## para 70 mm de abertura): +42 mm de osso ~ +32 mm de abertura
## pela resposta sub-linear medida na pose mae.
const EXTRA_LIP_BOT_MM := 4.0
const EXTRA_LIP_TOP_MM := 3.0
const EXTRA_CHIN_MM := 1.0
const EXTRA_JAW_DEG := 0.0
## Cabeca erguida: pitch extra distribuido pescoco/cabeca, alem
## dos -0,50 rad herdados. Negativo levanta o rosto (medido).
## Porte sandbox v3 (Claude, 2026-12-16): pitch dividido 60%
## pescoco / 40% cabeca (pitch todo na cabeca esmagava a
## garganta e vincava sob o queixo la). Total extra mantido
## (-0,575 rad; o limite de 25 graus dele era sobre o pedido
## da cabeca procedural, aqui cortar o total baixaria o rosto
## que o Lucas mandou erguer): pescoco -0,345 (spine.004
## -0,23 + spine.005 -0,115), cabeca -0,23.
const EXTRA_PITCH_NECK := -0.34 # rosto erguido p/ olhar p/ cima (Lucas: olhando baixo quebrava)
const EXTRA_PITCH_HEAD := -0.34
## Olhar p/ cima com limite (sandbox v3): olhar limitado a
## 16 graus (o que a palpebra aguenta sem cruzar la; aqui
## eram 18,3) e a palpebra superior acompanha so o que passa
## da folga de 8 graus: clamp(olhar-8, 0, 8) = 8 graus no
## total, distribuidos pelos 4 segmentos; a inferior 35%
## disso. Sem o acompanhamento a iris some sob a palpebra
## ("olho revirado", O2 5,39 mm la).
const GAZE_UP_RAD := -0.285 # loop9: expressao olhar p/ cima # olhar p/ cima no limite v3; iris visivel pelo material sem estourar (ref 5e)
const LID_FOLLOW_TOP_RAD := 0.035 # 8 graus / 4 segmentos, abre
const LID_FOLLOW_BOT_RAD := -0.012 # 35% do superior, sinal inverso
## Bochecha/mandibula para fora com o volume (m, por lado, no
## quadro local do osso; sinal espelhado L/R no sample).
## Postura (Lucas 2026-12-16): cabeca menos inclinada p/ baixo,
## corpo um pouco mais baixo e mais reto. Tronco endireita por
## pitch negativo distribuido e a pelve desce BODY_LOWER_M; a mira
## do palco re-mira o par na garganta (selo nao regride).
const STRAIGHTEN_PITCH := -0.22 # tronco mais ereto (camera nova segura a cabeca; -0,34 empurrava p/ borda)
const BODY_LOWER_M := 0.090
const CHEEK_OUT_M := 0.008 # 2026-12-26: 18 separava cascas laterais da principal (placa perfil/hamster frente); 8 mantem redondo, CHEEK_OUT_MM=18 volta
const JAW_OUT_M := 0.010
const CHIN_OUT_M := 0.005
## Lingua: alem da retracao herdada, avanco da ponta sob a haste
## na fase rasa (pressao por baixo, d9988248).
const TONGUE_FWD_MM := 4.0 # R7 passo 3 (escada -2 mm/por passo, folha por passo; passo 2 (6) = 15,0 mm t00)
## Porte manual do sandbox generico de boca (Claude, 2026-12-16;
## tecnica provada fora do produto, numeros da cabeca procedural
## dele, nao desta malha): mandibula = rotacao + deslize do
## condilo depois de ~4 graus, f = clamp((alfa-4)/26)^1,2, com
## 26 mm no pico de 30 graus la. Aqui a mandibula abre ~14 graus
## no pico, entao o deslize entra escalado pela mesma curva
## (~8 mm no pico), para a frente no quadro do pai
## (ORG-jaw_master; sinal medido no palco: -Z local avanca o
## queixo para a frente da boca, +Z recuava ~8 mm no pico),
## aplicado em DEF-jaw e DEF-chin juntos para o queixo nao
## ficar para tras nem virar espinho. O corretivo de garganta
## dele (morph mascarado) ja tem equivalente aqui na difusao
## da cavidade do palco (_blow_cavity); a cavidade autorada
## dele confirma a rota do saco em meia ja integrada.
const JAW_GLIDE_MM := 4.0
const JAW_GLIDE_START_DEG := 4.0
const JAW_GLIDE_SPAN_DEG := 26.0

## Encenacao ref d9988248 (Lucas 2026-12-16): ela ereta de frente
## 3/4 p/ camera (peitos virados p/ camera), cabeca virada p/ ele
## cortado a esquerda, haste horizontal entrando da esquerda.
## Tronco gira TORSO_YAW por vertebra (spine.001-.003) e pescoco/
## cabeca contra-giram o mesmo total: boca/garganta/mira ficam onde
## estavam (selo nao regride), peitos encaram a camera nova do
## lado -X. Sinal medido no palco (render variante).
const TORSO_YAW := 0.20 # peitos-restaurar 2027-01-01: Lucas 'Destruiu os peitos' -- yaw 0,34/vertebra (malha41-55 'tronco mais de frente', folhas cortavam o peito) torcia tronco/peitos H16 na blow: um bico some, outro coberto pelo braco, peito achatado no rosto_funda/media. 0,20: dois bicos legiveis, peitos simetricos/redondos frente+perfil, boca centrada; 0,24/0,16/0,10/0 menores na folha tronco. TORSO_YAW=0.34 volta
const GROSSA_CAMERA_EYE := Vector3(-0.28, 1.16, -1.14) # lado alto: perna dele sai da diagonal, ela cabeca/peitos/cintura (ref 5e, variantes lidas)
const GROSSA_CAMERA_LOOK := Vector3(0.36, 0.96, -0.45)


func id() -> String:
	return POSE_ID


func display_name() -> String:
	return POSE_NAME


func camera_eye() -> Vector3:
	return GROSSA_CAMERA_EYE


func camera_look() -> Vector3:
	return GROSSA_CAMERA_LOOK


## Loop continuo (Lucas 2026-12-16): a pose mae desacelera nos
## ciclos 16/18/20 frames e congela em HEAD_STOP_FRAME (f684,
## ~2,73 s) segurando engajamento/labios em 1. Aqui a fase envolve
## sempre no ciclo uniforme de LOOP_PERIOD_FRAMES (18 frames a
## 19,8 fps = 1,10 Hz, o ritmo da referencia), sem desaceleracao
## nem parada. frame_for_time() segue linear (herdado) para o
## evento de fluido e para a derivacao de fps do fluid_renderer;
## so a fase do corpo/boca e periodica.
func _loop_phase(frame: float) -> float:
	return fposmod(frame - BODY_START_FRAME, LOOP_PERIOD_FRAMES) \
		/ LOOP_PERIOD_FRAMES


func _loop_frame(frame: float) -> float:
	return BODY_START_FRAME \
		+ fposmod(frame - BODY_START_FRAME, LOOP_PERIOD_FRAMES)


func is_frozen(_frame: float) -> bool:
	return false


func engagement_fraction(frame: float) -> float:
	return loop_fraction(frame)


func lip_fraction(frame: float) -> float:
	var phase := _loop_phase(frame)
	var l := engagement_fraction(frame)
	if phase > 0.5:
		l = clampf(l + SUCTION_HOLD * sin(TAU * (phase - 0.5)), 0.0, 1.0)
	return l


func lid_close_fraction(frame: float) -> float:
	return clampf(LID_CLOSE_MIN + 0.55 * engagement_fraction(frame), 0.0, 1.0)


func jaw_fraction(frame: float) -> float:
	var phase := fposmod(_loop_frame(frame) - 635.0, STROKE_PERIOD_FRAMES) \
		/ STROKE_PERIOD_FRAMES
	return 0.5 * (1.0 - cos(TAU * phase))


func stroke_phase(frame: float) -> float:
	return fposmod(_loop_frame(frame) - 635.0, STROKE_PERIOD_FRAMES) \
		/ STROKE_PERIOD_FRAMES


func lip_gap_mm(frame: float) -> float:
	return LIP_APERTURE_CLOSED_MM \
		+ (APERTURE_OPEN_MM - LIP_APERTURE_CLOSED_MM) * lip_fraction(frame)


func jaw_angle_deg(frame: float) -> float:
	return (JAW_OPEN_DEG + EXTRA_JAW_DEG) * jaw_fraction(frame)


func _add(out: Dictionary, bone: String, rot: Vector3, pos: Vector3) -> void:
	if out.has(bone):
		out[bone]["rot"] = (out[bone]["rot"] as Vector3) + rot
		out[bone]["pos"] = (out[bone]["pos"] as Vector3) + pos
	else:
		out[bone] = {"rot": rot, "pos": pos}


func sample(t: float) -> Dictionary:
	# Amostra a mae dentro do primeiro ciclo uniforme: sem envolver
	# o tempo, o sample() herdado congela a tabela em f684 mesmo com
	# a fase periodica acima. O wrap cai em indices identicos da
	# tabela (0/12), sem salto; a velocidade do palco (0,25-1,5x)
	# so escala o avanco de _time, o loop nao tem pausa propria.
	var loop_t := fposmod(t, LOOP_PERIOD_FRAMES / FPS)
	var out: Dictionary = super.sample(loop_t)
	var frame := _loop_frame(frame_for_time(t))
	# Motor V4 / rosto intacto: a tabela herdada balanca a cabeca
	# ~23 graus e rola o rosto no ciclo; a mira perseguia a garganta
	# e a haste subia p/ o nariz/olho. Nesta pose a cabeca fica
	# erguida e quase estavel (35% da variacao), quem faz o vaivem
	# e a peca no eixo de contato. Labio/queixo tambem nao sao
	# esticados p/ caber a grossura: abertura menor, limite barra.
	var engaged: Dictionary = super.sample(0.0)
	for bone in ["DEF-spine.002", "DEF-spine.003", "DEF-spine.004", "DEF-spine.006"]:
		if out.has(bone) and engaged.has(bone):
			out[bone]["rot"] = engaged[bone]["rot"] + (out[bone]["rot"] - engaged[bone]["rot"]) * 0.35
			out[bone]["pos"] = engaged[bone]["pos"] + (out[bone]["pos"] - engaged[bone]["pos"]) * 0.35
	for bone in LIP_BOT_BONES + LIP_TOP_BONES:
		if out.has(bone):
			out[bone]["pos"] *= 0.30
	if out.has(CHIN_BONE):
		out[CHIN_BONE]["pos"] *= 0.20
	var frac := lip_fraction(frame)
	# Cabeca/pescoco erguidos o ciclo inteiro (nao so no pico):
	# rosto legivel em perfil e garganta dobrando junto.
	var _ps_env := OS.get_environment("PITCH_SCALE")
	var _ps := float(_ps_env) if _ps_env != "" else 0.85 # mira-2026-12-24: pitch extra -15% alinha plano da boca ao eixo (axis lateral -0,45->-0,31, shaft_r 30,3->28,9, lasca/marrom mandibula menores na folha); PITCH_SCALE=1 volta
	_add(out, "DEF-spine.004", Vector3(EXTRA_PITCH_NECK * _ps, 0.0, 0.0), Vector3(0.0, 0.01, 0.025))
	_add(out, "DEF-spine.005", Vector3(EXTRA_PITCH_NECK * 0.5 * _ps, 0.0, 0.0), Vector3.ZERO)
	_add(out, "DEF-spine.006", Vector3(EXTRA_PITCH_HEAD * _ps, 0.0, 0.0), Vector3(0.0, 0.005, 0.015))
	var _str_env := OS.get_environment("V149_STRAIGHTEN")
	var _straighten := float(_str_env) if _str_env != "" else -0.18 # migra-v149 tronco menos endireitado: cintura aparece quadro inteiro, peitos H16 redondos/altos dois bicos legiveis frente media/funda/retirada e monte no perfil, circulo labial intacto (str-0,32 destroi rosto/maos, str-0,12/-0,16 boca vazia/maos-placa, pole Y/Z e thigh spread quase nao movem); V149_STRAIGHTEN=-0.22 volta a base c36dd39
	for spine_bone in ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003"]:
		_add(out, spine_bone, Vector3(_straighten, TORSO_YAW, 0.0), Vector3.ZERO)
	# Contra-giro do pescoco/cabeca: mantem rosto/boca no eixo dele.
	_add(out, "DEF-spine.004", Vector3(0.0, -TORSO_YAW, 0.0), Vector3.ZERO)
	_add(out, "DEF-spine.005", Vector3(0.0, -TORSO_YAW, 0.0), Vector3.ZERO)
	_add(out, "DEF-spine.006", Vector3(0.0, -TORSO_YAW + 0.18, 0.0), Vector3.ZERO)
	# Peitos/ombros/bracos pendem de ORG-spine.003 (nao da cadeia
	# DEF): alinhar ORG-spine.001/.002/.003 ao mesmo giro da cadeia DEF
	# evita torcao/pico no ombro/axila e mantem os peitos de frente.
	for org_sb in ["ORG-spine.001", "ORG-spine.002", "ORG-spine.003"]:
		_add(out, org_sb, Vector3(_straighten, TORSO_YAW, 0.0), Vector3.ZERO)
	_add(out, "DEF-spine", Vector3.ZERO, Vector3(0.0, 0.04, -BODY_LOWER_M))
	# Boca para a grossura: labios e queixo acompanham a abertura.
	for bone in LIP_BOT_BONES:
		_add(out, bone, Vector3.ZERO,
			Vector3(0.0, -EXTRA_LIP_BOT_MM * frac / 1000.0, 0.0))
	for bone in LIP_TOP_BONES:
		_add(out, bone, Vector3.ZERO,
			Vector3(0.0, EXTRA_LIP_TOP_MM * frac / 1000.0, 0.0))
	_add(out, CHIN_BONE, Vector3.ZERO,
		CHIN_DOWN_DIR * (EXTRA_CHIN_MM * frac / 1000.0))
	# Deslize do condilo (porte do sandbox generico, ver constantes):
	# rotacao pura puxa o queixo para tras/baixo e dobra o perfil
	# sob o queixo; o deslize para a frente depois de ~4 graus
	# mantem o queixo redondo na abertura larga. DEF-jaw e DEF-chin
	# no mesmo quadro do pai, mesmo vetor.
	var jaw_deg := jaw_angle_deg(frame)
	var glide_f := pow(clampf((jaw_deg - JAW_GLIDE_START_DEG) \
		/ JAW_GLIDE_SPAN_DEG, 0.0, 1.0), 1.2)
	var glide := Vector3(0.0, 0.0, -JAW_GLIDE_MM * glide_f / 1000.0)
	_add(out, JAW_BONE_DEF, Vector3.ZERO, glide)
	_add(out, CHIN_BONE, Vector3.ZERO, glide)
	# Fade do queixo ao longo do perfil (sandbox: nunca por altura):
	# o segmento seguinte acompanha metade da descida extra para
	# nao concentrar a dobra num osso so (espinho).
	_add(out, "DEF-chin.001", Vector3.ZERO,
		CHIN_DOWN_DIR * (EXTRA_CHIN_MM * 0.5 * frac / 1000.0) + glide * 0.5)
	# Volume lateral: bochecha e mandibula abrem caminho para os
	# lados (nunca afundar/cratera), escalado pelo engajamento.
	# Bochecha cheia tambem na fase rasa (ref): base de volume no
	# ciclo inteiro + abertura com o engajamento, so por osso.
	var cheek_f := 0.88 + 0.12 * frac
	# Cascas laterais da bochecha pesam nos ossos cheek e a casca
	# principal nao: afastar o osso separa as cascas e le placa no
	# perfil blow (medido 2026-12-26). CHEEK_OUT_MM dosa; 18 volta.
	var _co_env := OS.get_environment("CHEEK_OUT_MM")
	var cheek_out_m := (float(_co_env) / 1000.0) if _co_env != "" else CHEEK_OUT_M
	# Papada alarga acompanhando a coluna (Lucas 2026-12-24):
	# massa bochecha/mandibula/queixo abre p/ os lados com o
	# engajamento, peca contida dentro; PAPADA_BONE_MM=0 volta.
	var _pap_env := OS.get_environment("PAPADA_BONE_MM")
	var _pap_m := (float(_pap_env) / 1000.0) if _pap_env != "" else 0.004 # 2026-12-26: 10 somava na separacao das cascas; 4 mantem massa contida, PAPADA_BONE_MM=10 volta
	for side in ["L", "R"]:
		var s := 1.0 if side == "L" else -1.0
		_add(out, "DEF-cheek.B." + side, Vector3.ZERO,
			Vector3(s * (cheek_out_m * cheek_f + _pap_m * frac), 0.0, 0.0))
		_add(out, "DEF-cheek.T." + side, Vector3.ZERO,
			Vector3(s * cheek_out_m * 0.7 * cheek_f, 0.0, 0.0))
		_add(out, "DEF-jaw." + side, Vector3.ZERO,
			Vector3(s * (JAW_OUT_M * cheek_f + _pap_m * 0.8 * frac), 0.0, 0.0))
		_add(out, "DEF-chin." + side, Vector3.ZERO,
			Vector3(s * CHIN_OUT_M * frac, 0.0, 0.0))
	# Lingua sob a haste: ponta avanca na fase rasa (frac baixo) e
	# pressiona por baixo; no pico a retracao herdada domina.
	# Referencia d9988248: palpebras baixas/semicerradas o ciclo
	# inteiro (alem do fechamento herdado, sem o borrao de 0,70 rad
	# antigo: +0,10 rad por segmento no pico de fechamento).
	var lid_f := lid_close_fraction(frame)
	for bone in LID_TOP_BONES:
		_add(out, bone, Vector3(0.22 * lid_f + LID_FOLLOW_TOP_RAD, 0.0, 0.0), Vector3.ZERO) # olhos 2026-12-17: sinal invertido FECHA (o -0,22 abria a esclera triangular); +0,45 semicerra como a ref
	for bone in LID_BOT_BONES:
		_add(out, bone, Vector3(-0.07 * lid_f + LID_FOLLOW_BOT_RAD, 0.0, 0.0), Vector3.ZERO)
	# Olhar p/ cima (ref d9988248/V10): iris sobe sem girar a cabeca
	# alem do pitch; olho acompanhando ele/camera, nao o chao.
	# Limite de 16 graus + palpebra acompanhando (sandbox v3).
	for bone in ["DEF-eye.L", "DEF-eye.R", "DEF-brow.B.L", "DEF-brow.B.R"]:
		_add(out, bone, Vector3(GAZE_UP_RAD, 0.0, 0.0), Vector3.ZERO)
	# Sobrancelhas expressivas (Lucas/ref): interno sobe e arqueia
	# com o engajamento, sem deformar o rosto.
	var brow_f := engagement_fraction(frame)
	for bone in ["DEF-brow.B.L", "DEF-brow.B.R"]:
		_add(out, bone, Vector3(-0.05 - 0.04 * brow_f, 0.0, 0.0), Vector3(0.0, 0.002 + 0.002 * brow_f, 0.0))
	var shallow := clampf(1.0 - frac, 0.0, 1.0)
	shallow = shallow * shallow * (3.0 - 2.0 * shallow) # continuo, sem salto
	var tongue_fwd := TONGUE_FWD_MM * shallow / 1000.0
	_add(out, "DEF-tongue", Vector3.ZERO, Vector3(0.0, tongue_fwd, 0.0))
	var _bp_env := OS.get_environment("V141_BREAST_PITCH")
	var _bp := float(_bp_env) if _bp_env != "" else 0.3 # migra-v141 peitos H16 na blow: pitch +0,3 na cadeia breast levanta bicos caidos/alongados (quadro inteiro: base bicos na borda inferior, bp0,2 menor, bp0,4/0,5 mancha rosa grande e bico atras do braco, bp-0,3/-0,6 pior); V141_BREAST_PITCH=0 volta
	# migra-v145: pitch empilhado igual nos 3 niveis enrola o peito em cone
	# pontudo no perfil (Lucas: "Destruiu os peitos"); distribuir por nivel.
	var _bp1e := OS.get_environment("V145_BP1")
	var _bp2e := OS.get_environment("V145_BP2")
	var _bp3e := OS.get_environment("V145_BP3")
	var _bp1 := float(_bp1e) if _bp1e != "" else 0.34 # migra-v145 vencedor: pitch so na raiz 0,38, distal 0 — bico redondo pequeno frente media/funda/retirada, peito redondo no perfil sem cone/prateleira; root0,3 menor, root0,45 parecido, rootmid (0,3/0,15/0) mancha volta; gate V145_BP1=0.3 V145_BP2=0.3 V145_BP3=0.3 volta a base c64c172
	var _bp2 := float(_bp2e) if _bp2e != "" else 0.0
	var _bp3 := float(_bp3e) if _bp3e != "" else 0.0
	var _bupe := OS.get_environment("V145_BREAST_UP_MM")
	var _bup := (float(_bupe) if _bupe != "" else 0.0) / 1000.0
	var _byawe := OS.get_environment("V148_BREAST_YAW")
	var _byaw := float(_byawe) if _byawe != "" else -0.28 # migra-v148 yaw p/ fora na raiz: peito projeta redondo no perfil com bico visivel, dois bicos legiveis frente media/funda/retirada sem fundir no quadril (yaw+0,35 vesgo, -0,5 bico na borda, roll prateleira/some, pole/up/wrap/hand teto ou aranha); V148_BREAST_YAW=0 V145_BP1=0.38 volta a base cc13b27
	var _brolle := OS.get_environment("V148_BREAST_ROLL")
	var _broll := float(_brolle) if _brolle != "" else 0.0
	_add(out, "DEF-breast.L", Vector3(_bp1, _byaw, _broll), Vector3(0.0, 0.0, _bup))
	_add(out, "DEF-breast.R", Vector3(_bp1, -_byaw, -_broll), Vector3(0.0, 0.0, _bup))
	for _bb in ["breast.L.002", "breast.R.002"]:
		_add(out, _bb, Vector3(_bp2, 0.0, 0.0), Vector3.ZERO)
	for _bb in ["breast.L.004", "breast.R.004"]:
		_add(out, _bb, Vector3(_bp3, 0.0, 0.0), Vector3.ZERO)
	return out


func bone_names() -> Array:
	var out: Array = super.bone_names()
	for bone in ["DEF-spine.005", "DEF-cheek.B.L", "DEF-cheek.B.R",
			"DEF-cheek.T.L", "DEF-cheek.T.R", "DEF-jaw.L", "DEF-jaw.R",
			"DEF-chin.L", "DEF-chin.R", "DEF-chin.001", "DEF-spine",
		"DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "ORG-spine.003",
		"DEF-eye.L", "DEF-eye.R", "DEF-brow.B.L", "DEF-brow.B.R"]:
		if not out.has(bone):
			out.append(bone)
	return out


func describe() -> String:
	return "blow_grossa: oral especifico p/ haste de 80-122 mm (boca alvo 96 mm rosto intacto, cabeca erguida, bochecha/mandibula abrindo caminho, lingua sob a haste, selo/deslizamento/succao em loop continuo 1,10 Hz sem a parada herdada; peca no tamanho normal duro)"

## Reducao oral so nesta pose p/ penetracao total visual (Lucas
## 2026-12-21: insercao completa visual ainda nao). Sonda: peca
## 270,6 mm, ponta 162,9 mm alem dos labios e 107,7 mm fora na
## funda — nao some por comprimento, nao por profundidade (202 mm
## passa do limite e ainda sobram 57 mm). 0.0.5hu eixos provados
## (X diametro, Y/Z comprimento): escala autorizada x0,87/0,77,
## haste 192,8 mm, fora na funda 29,8 mm sem encolher alem do
## autorizado e sem avancar a pelve sobre o rosto (variantes
## +20/+35 mm cobriam o rosto e passavam do limite, rejeitadas).
func piece_root_scale(_time_s: float) -> Vector3:
	return Vector3(1.74264, 1.61679, 1.61711) * Vector3(0.87, 0.77, 0.77)
