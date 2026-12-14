## Simulação de dois corpos com eixo de balanço de controle (quem-move-quem).
## Sem nós: roda igual no sandbox interativo e no bench headless.
## Espelhada 1:1 em tools/reference_sim.py (classe Sim).
extends RefCounted

const SpringF = preload("res://scripts/core/spring_f.gd")
const SpringV2 = preload("res://scripts/core/spring_v2.gd")
const OneEuro2D = preload("res://scripts/core/one_euro_2d.gd")
const TierSchmitt = preload("res://scripts/core/tier_schmitt.gd")
const ValueRange = preload("res://scripts/core/value_range.gd")
const Chain = preload("res://scripts/core/chain.gd")

# --- parâmetros de desenho (fixados antes das medições) ---
const HL_ALPHA := 0.12          # meia-vida da troca de balanço (s)
const HL_POS := 0.04            # meia-vida do seguimento de posição (s)
const SPEED_TAU := 0.25         # constante de tempo da intensidade de arraste (s)
const TIER_UP := [140.0, 360.0]     # px/s para subir de nível
const TIER_DOWN := [100.0, 300.0]   # px/s para descer de nível
const TIER_NAIVE := [120.0, 330.0]  # limiar único (comparação sem histerese)
const TIER_D := [-0.7, 0.0, 0.8]    # desvio automático por nível (calmo, ativo, intenso)
const BREATH_AMP := 0.15        # variação própria lenta do corpo ("caráter")
const BREATH_HZ := 0.23
const D_HL := 0.5
const GRAVITY := Vector2(0.0, 400.0)
const A_START := Vector2(400.0, 260.0)
const B_START := Vector2(640.0, 260.0)
const CHAIN_N := 6
const CHAIN_SEG := 26.0
const A_FIRMNESS := 10.0
const A_CURL := 0.08
const WAVE_K := 0.9

## config 1 = rodada 1 (velocidade por |dx_hat| do 1€, min_cutoff 1 Hz);
## config 2 = rodada 2 / padrão (velocidade por |Δx_hat|/dt, min_cutoff 0,5 Hz).
## Ver results/criteria_predeclared.md (adendo).
var config: int = 2
var naive: bool = false
var dt: float = 1.0 / 60.0
var pf_prev: Vector2 = Vector2.ZERO
var time: float = 0.0

var a: SpringV2
var b: SpringV2
var alpha: SpringF
var alpha_cmd: float = 0.0
var alpha_eff: float = 0.0

var euro: OneEuro2D
var dragging: bool = false
var p0: Vector2 = Vector2.ZERO
var p0_clean: Vector2 = Vector2.ZERO
var r0: Vector2 = Vector2.ZERO
var r_target: Vector2 = Vector2.ZERO
var r_target_clean: Vector2 = Vector2.ZERO
var err_clean: float = 0.0

var speed: float = 0.0
var schmitt: TierSchmitt
var schmitt_naive: TierSchmitt
var d_spring: SpringF
var breath_phase: float = 0.0
var rhythm_phase: float = 0.0

var params: Dictionary = {}
var f_out: float = 1.0
var amp_out: float = 0.35
var firm_out: float = 12.0
var env_violations_tick: int = 0

var chain_a: Chain
var chain_b: Chain


func _init(p_naive: bool = false, p_dt: float = 1.0 / 60.0, p_config: int = 2) -> void:
	naive = p_naive
	dt = p_dt
	config = p_config
	a = SpringV2.new(A_START)
	b = SpringV2.new(B_START)
	alpha = SpringF.new(0.0)
	euro = OneEuro2D.new(1.0 if config == 1 else 0.5, 0.05, 1.0)
	schmitt = TierSchmitt.new(TIER_UP, TIER_DOWN)
	schmitt_naive = TierSchmitt.new(TIER_NAIVE, TIER_NAIVE)
	d_spring = SpringF.new(TIER_D[0])
	params["freq"] = ValueRange.new("freq", 0.4, 1.0, 2.2)
	params["amp"] = ValueRange.new("amp", 0.10, 0.35, 0.70)
	params["firm"] = ValueRange.new("firm", 4.0, 12.0, 30.0)
	chain_a = Chain.new(A_START, CHAIN_N, CHAIN_SEG, Vector2.DOWN)
	chain_b = Chain.new(B_START, CHAIN_N, CHAIN_SEG, Vector2.DOWN)
	r_target = B_START - A_START
	r_target_clean = r_target


## inp: {dragging: bool, grab: bool, pointer: Vector2, pointer_clean: Vector2, alpha_cmd: float}
func step(inp: Dictionary) -> void:
	var drag: bool = inp["dragging"]
	var ptr: Vector2 = inp["pointer"]
	var ptr_clean: Vector2 = inp["pointer_clean"]
	if inp["grab"]:
		euro.reset(ptr)
		pf_prev = ptr
		p0 = ptr
		p0_clean = ptr_clean
		r0 = b.x - a.x
		r_target = r0
		r_target_clean = r0
	dragging = drag

	# 1) intenção do jogador: posição relativa alvo
	var raw_speed: float = 0.0
	if dragging:
		var pf: Vector2 = euro.filter(ptr, dt)
		if config == 1:
			raw_speed = euro.dx_hat.length()
		else:
			raw_speed = (pf - pf_prev).length() / dt
		pf_prev = pf
		if naive:
			r_target = r0 + (ptr - p0)
		else:
			r_target = r0 + (pf - p0)
		r_target_clean = r0 + (ptr_clean - p0_clean)

	# 2) intensidade do arraste -> nível de ritmo (com histerese)
	speed += (raw_speed - speed) * (1.0 - exp(-dt / SPEED_TAU))
	var tier: int = schmitt.update(speed)
	schmitt_naive.update(speed)
	var breath: float = BREATH_AMP * sin(breath_phase)
	breath_phase = fposmod(breath_phase + TAU * BREATH_HZ * dt, TAU)
	d_spring.step(float(TIER_D[tier]) + breath, D_HL, dt)

	# 3) automático do corpo dentro do envelope de cada controle valor+faixa
	f_out = params["freq"].step(d_spring.x, dt)
	amp_out = params["amp"].step(d_spring.x, dt)
	firm_out = params["firm"].step(d_spring.x, dt)
	env_violations_tick = 0
	for key in params:
		var p: ValueRange = params[key]
		if p.out.x < p.lo - 1e-9 or p.out.x > p.hi + 1e-9:
			env_violations_tick += 1
	rhythm_phase = fposmod(rhythm_phase + TAU * f_out * dt, TAU)

	# 4) balanço de controle: o ponto pesado por alpha fica parado, o erro se divide
	alpha_cmd = float(inp["alpha_cmd"])
	var e: Vector2 = r_target - (b.x - a.x)
	if naive:
		alpha.x = alpha_cmd
		alpha_eff = alpha_cmd
		a.x = a.x - e * (1.0 - alpha_eff)
		b.x = b.x + e * alpha_eff
	else:
		alpha.step(alpha_cmd, HL_ALPHA, dt)
		alpha_eff = clampf(alpha.x, 0.0, 1.0)
		var goal_a: Vector2 = a.x - e * (1.0 - alpha_eff)
		var goal_b: Vector2 = b.x + e * alpha_eff
		a.step(goal_a, HL_POS, dt)
		b.step(goal_b, HL_POS, dt)
	err_clean = (r_target_clean - (b.x - a.x)).length()

	# 5) corpos: A passivo, B com ritmo próprio (ações do corpo sobre si mesmo)
	var angles_a: Array = []
	var angles_b: Array = []
	for i in range(CHAIN_N):
		angles_a.append(A_CURL)
		angles_b.append(amp_out * sin(rhythm_phase - WAVE_K * float(i)))
	chain_a.step(a.x, dt, angles_a, A_FIRMNESS, GRAVITY, chain_b)
	chain_b.step(b.x, dt, angles_b, firm_out, GRAVITY, chain_a)
	time += dt
