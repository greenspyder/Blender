# Correções mínimas para rodar (2026-12-12, verificação local com Godot 4.7.2)

O sandbox foi entregue sem execução prévia. Na primeira rodada headless, o benchmark
ficou 1800 s sem produzir resultados (timeout, exit=124), só com o cabeçalho no log.

## 1. `sandbox/sandbox.gd` — faltava o `_physics_process` (arquivo terminava em `summary()`)

Nada avançava `t`, chamava `_update_targets()` / `_control()` / `_apply_load_force()` /
`_metrics()`, nem emitia `trial_finished`. O benchmark travava para sempre no primeiro
trial de calibração (`await sb.trial_finished`), com a física simulando corpos parados.

Correção: acrescentado ao fim do arquivo o passo que o desenho pressupõe:

```gdscript
func _physics_process(_delta: float) -> void:
	if finished:
		return
	t += dt
	_update_targets()
	var t0 := Time.get_ticks_usec()
	_control()
	_apply_load_force()
	var ctrl_us := float(Time.get_ticks_usec() - t0)
	_metrics(ctrl_us)
	if t >= float(cfg.t_total):
		finished = true
		trial_finished.emit(summary())
```

Nenhuma hipótese, ganho ou critério foi alterado (critério de 0,03 m intacto).

## 2. `sandbox/sandbox.gd` — PD instável por inércia superestimada (explosão em todos os trials)

Com o passo restaurado, todos os trials explodiam (deslizamento de centenas de metros,
saturação de torque 100%). Isolamento por overrides mostrou: gravidade+chão+juntas
sozinhos são estáveis; `k_lin` sozinho é estável; **torque de raiz sozinho explode** e
gravity_comp sozinho também.

Causa: ganhos de amortecimento calculados com inércia muito maior que a do corpo que
recebe o torque, a dt=1/120:
- Tornozelo: I estimado por média geométrica com o resto do corpo ≈ 0,65 kg·m², mas o
  pé tem I ≈ 0,011. No SPD, o Δω por passo amplifica ~I_est/I_real ≈ 60×.
- Torque de raiz: PD explícito com c_root=60 sobre a pelve (I ≈ 0,055):
  kd·dt/I ≈ 9, muito acima do limite de estabilidade ~2 do amortecimento explícito.

Correções (preservando ganhos, limites, hipóteses e critério):
- Inércia do SPD das juntas = inércia efetiva do par ação/reação,
  `1/I = 1/I_subárvore_filho + 1/I_complemento`, para todos os grupos
  (remove a média geométrica das pernas).
- Torque de raiz na mesma forma SPD das juntas, com a inércia real da caixa da
  pelve (10 kg, 0,2×0,16 m → I ≈ 0,0547 kg·m²).

## 3. `sandbox/sandbox.gd` — ganhos do PD por eixo com teto por inércia

Mesmo com a inércia harmônica, os membros explodiam: kp escalar fixo (300 Nm/rad)
sobre a inércia axial minúscula das cápsulas (braço I_axial ≈ 0,0025 kg·m²) dá
ω_n > 200 rad/s. Correção fiel ao SPD citado (Tan et al. formulam com inércia):
inércia diagonal analítica por corpo (caixa/cápsula/esfera), diagonal no frame do
mundo, e por eixo `kp_eixo = min(kp, I_eixo·ω_cap²)`, `kd_eixo = 2ζ√(kp_eixo·I_eixo)`,
ω_cap = 120 rad/s. Ganhos sagitais onde a inércia basta ficam intactos.

## 4. `project.godot` — física a 240 ticks/s (era 120)

A 120 Hz o personagem não sustenta a postura em nenhuma configuração testada
(baseline: jerr ~76–105°, separação de junta ~380 mm, explosão; nem só ficar de
pé funciona). A 240 Hz o baseline se comporta como desenhado (jerr 18,2°,
separação máx. 3,9 mm, saturação 0%, disp 0,0106 m com load_k padrão — perto do
sintoma 0,0136 m). O sistema é limitado por dt com esses ganhos/massas.
Benchmark rodado com `--fixed-fps 240`. **Revisar**: se o sistema de origem roda
a outra taxa, os ganhos precisam ser re-derivados para ela.

Nota: uma correção intermediária (remover o tornozelo da cadeia JT) foi revertida —
a 240 Hz o torque JT no tornozelo é necessário para a postura (perr 65 mm com,
341 mm sem).

## Execução do benchmark (2026-12-12)

Comando: `godot --headless --fixed-fps 240 --path . res://bench/bench.tscn`
(Godot 4.7.2, GodotPhysics3D confirmado no relatório, solver_iterations=16).
Saídas em `results/results.md`, `results/results.csv`, `results/winner.json`;
log em `bench_run.log`. `diag.gd`/`diag.tscn` são diagnósticos locais desta
verificação (não fazem parte da entrega original).

## Verificação posterior pedida pelo autor (2026-12-12)

Relatório completo em `VERIFICATION.md`; logs em `verify_cap.log` e
`verify_hz120.log`; runner em `verify.gd`/`verify.tscn`.

- Instrumentação somente de leitura do teto de ganho no eixo sagital (Z):
  fração de passos-junta limitados, juntas distintas limitadas e razão média
  `kp_efetivo/kp_pedido`, sem alterar o controle.
- Resultado: o teto limita 91,67% dos passos-junta sagitais em `k_ang ×4`
  (11/12 juntas) e 100% em `×8` (12/12). A insensibilidade do H0, portanto,
  está contaminada pelo teto e não deve ser aceita como evidência física limpa.
- Massa do pé virou configuração (`foot_mass`, padrão 1,2 kg) para testar
  120 Hz com razão de massa menor. A 120 ticks/s, `solver_iterations` 32/64 e
  pé de 2,4/4,8 kg não resgataram a postura: todas as configurações testadas
  explodiram pelo critério do sandbox.

## R3 (2026-12-12) — erro de parse no patch

O `sandbox.gd` do patch R3 não compilava: `var key := "ref0_" + side`
(linha 744) — `side` vem de iteração sobre array não tipado e o Godot
não infere o tipo, então a compilação do sandbox falhava e todos os
trials do `bench/r3.gd` quebravam em `Sandbox.new()`. Correção mínima:
`var key: String = "ref0_" + side`. Nenhuma matemática alterada.

## R4 (2026-12-12)

Patch aplicado sobre cópia do estado R3 (`push_brace_r4/`). Uma correção mínima,
a mesma do R3: `sandbox/sandbox.gd:775` trazia de volta `var key := "ref0_" + side`
(tipo não inferível); trocado para `var key: String = ...`. Nenhuma matemática alterada.
Import exit=0, bench exit=0, zero erros de script. Contenção: havia outro Godot em
projeto separado; com `--fixed-fps 240` a física é determinística e o T0 reproduziu
o baseline do R3 exatamente (disp 0,0132, slip 24,5, ω_max 16,18 em `foot_r`).
Resultados em `results/r4_240hz.md`, log em `r4_240_run.log`.

## R5 (2026-12-12) — correções de parse mínimas

Patch aplicado sobre cópia do R4 (`push_brace_r5/`). Três correções de tipo,
nenhuma matemática alterada:

1. `sandbox/sandbox.gd:824` — `var key := "ref0_" + side` (tipo não inferível,
   mesmo erro dos patches R3/R4) → `var key: String = "ref0_" + side`.
2. `bench/r5.gd:144` e `:165` — `var clean := not r.exploded ...` (valor sem
   tipo definido) → `var clean: bool = ...`. Sem isso a cena carregava sem
   script e o processo ficava pendurado (primeira tentativa encerrada à mão).

Execução: import exit=0; bench exit=0, 26 casos, zero erros de script na
rodada final. Contenção: havia outro Godot (import de outro projeto) rodando;
após espera de ~4 min sem janela exclusiva, rodei no projeto separado do
sandbox. Determinismo provado pelas referências: B1/P0 reproduziram T1/T2 do
R4 exatamente (disp 0,0147/0,0326 m, slip 25,8/43,3 mm, ω 0,51/0,22).

## R6 (2026-12-12) — correções de parse e contenção

Patch `r6_patch_18_ckdi.zip` aplicado sobre cópia do estado R5
(`push_brace_r6/`), sem conflito. Três correções de parse, nenhuma
matemática alterada:

- `sandbox/sandbox.gd:840` — `var key := "ref0_" + side` →
  `var key: String = "ref0_" + side` (mesmo erro de inferência dos
  patches R3/R4/R5).
- `bench/r6.gd:169` e `bench/r6.gd:190` — `var clean := not r.exploded ...`
  → `var clean: bool = not r.exploded ...` (mesmo erro do R5).

Contenção: outro Godot estava importando outro projeto
(reconstrucao-malha) durante a rodada; esperei ~4 min por janela
exclusiva e ela não abriu, então rodei no projeto separado do sandbox.
Com `--fixed-fps 240` a física é determinística, e a prova está nas
referências: P2 reproduziu o R5 exatamente (disp 0,0290 m, slip
15,5/15,5 mm, ω 0,12) e G4 também (0,0281 m, 11,9/2,2 mm). Import e
bench exit=0, zero erros de script na rodada final.

## R7 (2026-12-12)
Patch aplicado sobre cópia do R6 (`push_brace_r7/`). Duas correções de parse, nenhuma matemática alterada:
- `sandbox/sandbox.gd:859` `var key := "ref0_" + side` → `var key: String = ...` (mesmo erro dos patches R3–R6).
- `bench/r7.gd:180` `var clean := not r.exploded ...` → `var clean: bool = ...` (mesmo erro do R5/R6).
Contenção declarada: outro Godot do projeto principal rodando durante a rodada (janela exclusiva não abriu em ~4 min de espera); rodado no projeto separado do sandbox com `--fixed-fps 240`. Determinismo provado: X1, Z4 e K0 reproduziram o R6/R4 exatamente. Tempos de CPU (parede/monitor) contaminados pela contenção — não usar como custo absoluto nem relativo fino.
Resultado: S64z, S128z, S64x, S128x PASSA; vencedora mais barata S64z (Z4 + solver 64). Âncora violou a auditoria de Coulomb em todos os casos (A1–A4, AS). Util média 0,12–0,19 nas referências → deriva numérica confirmada pela regra pré-escrita (<50%).

## R8 (2026-12-12)

Patch `r8_patch_20_96sv.zip` aplicado sobre cópia do estado R7 (`push_brace_r8/`).
O `sandbox/sandbox.gd` do autor é substituição integral e reverteu a correção de
parse do R7; reaplicada:

- `sandbox/sandbox.gd:863`: `var key := "ref0_" + side` → `var key: String = "ref0_" + side`
  (mesmo erro de inferência de tipo das rodadas anteriores; nenhuma matemática alterada).

## R9 (2026-12-12)

Patch `r9_patch.zip` aplicado sobre cópia do estado R8 (`push_brace_r9/`), sem
conflito. Duas correções de parse, nenhuma matemática alterada:

- `sandbox/sandbox.gd:868` — `var key := "ref0_" + side` →
  `var key: String = "ref0_" + side` (mesmo erro de inferência dos patches
  R3–R8; o `sandbox.gd` do autor é substituição integral e reverte o fix).
- `bench/r9.gd:363` — `var frag := float(lo.disp) < 0.03 or ...` →
  `var frag: bool = ...` (mesmo padrão do `var clean` do R5–R7). Sem isso a
  cena carregava sem script e ficava pendurada (primeira tentativa encerrada
  à mão).

Import exit=0. Contenção declarada: esperei ~20 min por janela exclusiva
(frentes de render encadeando Godot); no lançamento válido outro Godot
(render `palco`) estava aberto — contador do runner: início 2, fim 1, CPU
marcada CONTAMINADA. Como nenhuma linha foi aprovada, as etapas de CPU e
sensibilidade não rodaram (por desenho do README_R9), então a contaminação
não afeta nenhum veredito; com `--fixed-fps 240` a física é determinística e
o K0 reproduziu exatamente (solver 16; 0,0132 m; 24,5 mm). Bench exit=0,
zero erros de script na rodada final. Resultados em `results/r9_240hz.md`,
log em `r9_240_run.log`.

Resultado: sondagem de sinal concordou (ft_sign = 1, soma vetorial usada).
Nenhuma linha aprovada em 60 s. V1/V2/V4 (k20000) seguram os pés perto do
apoio após o transitório (desliz. no fim ~3–6 mm, creep tardio ≤1,3 mm), mas
são inválidas (57–264 violações da auditoria), com desliz. máx 6,4–6,8 mm,
jitter-ω (3,23–3,24) e deslocamento decaindo a ~0,0179 m mesmo com os pés
segurados. V3/V6 válidas (zero violações) mas com desliz. 32,5/43,8 mm e
âncora no limite em 96%/80% dos passos (orçamento de atrito esgotado, regra 6).

## R10 (2026-12-12)

Patch `r10_patch.zip` aplicado sobre cópia do estado R9
(`push_brace_r10/`), sem conflito. Uma correção de parse, nenhuma
matemática alterada:

- `sandbox/sandbox.gd:892` — `var key := "ref0_" + side` →
  `var key: String = "ref0_" + side` (mesmo erro de inferência dos
  patches R3–R9; o `sandbox.gd` do autor é substituição integral e
  reverte o fix). Checagem de sintaxe (`--check-only`) limpa nos dois
  scripts após o fix; import exit=0.

Contenção declarada: outro Godot (render `palco-val`, outro projeto)
rodava durante import e bench. Rodada só de diagnóstico, sem medição
de CPU; com `--fixed-fps 240` a física é determinística e as
referências provam: P_Z4 reproduziu o R9 exatamente (disp 0,0180395 m,
slip 29,30 mm) e S64 reproduziu o L64 do R8 exatamente (0,0140904 m,
46,43 mm); K0 exato (16; 0,0132 m; 24,5 mm). V1 divergiu levemente do
R9 (disp 0,0179476 vs 0,0179352 m; slip 6,72 vs 6,76 mm) — diferença
de ~0,01 mm, sem efeito no veredito. Bench exit=0, zero erros de
script. Resultados em `results/r10_240hz.md` +
`results/r10_240hz_series.json`, log em `r10_240_run.log`.

Resultado: causa principal identificada pelas regras pré-escritas —
**as mãos escorregam na face da carga**. Decomposição 5→60 s: braços
113% da queda no P_Z4 (−13,79 de −12,25 mm), 95% no V1, 159% no S64
(>100% porque os pés avançam e compensam parte). Escorregamento da
mão na face: 147,7 mm (P_Z4), 108,9 mm (V1), 207,2 mm (S64), com util
do atrito mão-carga saturando (0,99 no P_Z4, 1,00 no S64; no S64 a mão
direita perde contato, Fn=0 aos 60 s). Contrafactual H_PIN: queda de
0,09 mm = 1% da do P_Z4 (< 20% → confirma), mãos fixas na face
(Δy/Δz ≈ 0, pino pegou) e deslocamento sustentado em ~0,042 m.
Deriva de restrição descartada: eixos travados variam ≤0,23° (regra:
≥2°); o erro sagital de ombro/cotovelo cresce (−9,66° shoulder_l no
P_Z4) como consequência do escorregamento, não como deriva de junta.

## R11 (2026-12-12)

Patch `r11_patch.zip` aplicado sobre cópia do estado R10
(`push_brace_r11/`), sem conflito. Uma correção de parse, nenhuma
matemática alterada:

- `sandbox/sandbox.gd:956` — `var key := "ref0_" + side` →
  `var key: String = "ref0_" + side` (mesmo erro de inferência dos
  patches R3–R10; o `sandbox.gd` do autor é substituição integral e
  reverte o fix). Checagem de sintaxe (`--check-only`) limpa nos dois
  scripts após o fix; import exit=0.

Contenção declarada: outro Godot (render `palco-campop`, outro projeto)
rodava durante import e parte do bench. Sem medição de CPU nesta
rodada; com `--fixed-fps 240` a física é determinística e a referência
prova: R0 reproduziu o P_Z4 do R10 exatamente (disp últimos 10 s
0,0180395 m, queda 12,25 mm, slip 29,30 mm); K0 exato (16; 0,0132 m;
24,5 mm). Bench exit=0, zero erros de script. Resultados em
`results/r11_240hz.md` + `results/r11_240hz_series.json`, log em
`r11_240_run.log`.

Resultado: nenhuma hipótese fechou o mecanismo das mãos. A morto
(redução da queda 10%); B parcial pela regra (queda −64%, 4,38 mm),
mas nunca atingiu o alvo (0,01671 m aos 5 s, 0,0123246 m nos últimos
10 s), escorregamento da mão ainda 45,9 mm e util 0,90; C1/C2
pioraram monotonicamente com o ganho (queda 15,48/17,08 mm vs
12,25 mm do R0; escorregamento 166,4/192,1 mm) — pela regra
pré-escrita do README_R11 isso é o sinal de convenção de sinal
invertida, hipótese (c) inconclusiva por convenção, não morta (a
tabela do runner a rotula "morto" pela redução, sem aplicar essa
ressalva); D morto e pior (−49%, escorregamento 248,5 mm, util
1,25); E morto (−2%) mesmo com a premissa de atrito 1,5. Todas as
linhas reprovam no critério completo pelos pés (24,2–47,3 mm), sem
jitter e com as duas mãos em contato aos 60 s. Pela regra 5, o grip
auditável entra no R12.

## R12 (2026-12-12)

Patch `r12_patch.zip` aplicado sobre cópia do estado R11
(`push_brace_r12/`). Duas correções de parse, nenhuma matemática,
limite ou critério alterado:

1. `sandbox/sandbox.gd:968` — `var key := "ref0_" + side` →
   `var key: String = "ref0_" + side` (mesmo erro de inferência de
   tipo dos patches R3–R11, revertido pela substituição integral do
   arquivo).
2. `bench/r12.gd:445` — `var drop0 := ...` dentro do laço dos casos
   C_rev colidia com o `var drop0` de escopo da função (linha 414):
   "There is already a variable named drop0 declared in this scope".
   Corrigido para atribuição simples `drop0 = ...`, reusando a
   variável existente (o valor é recalculado do R0, idêntico).

`--check-only` limpo nos dois scripts após as correções; import
exit=0. Contenção declarada: outro Godot (render `render_cadeia.gd`,
outro projeto) rodava durante import e bench — física determinística
com `--fixed-fps 240`; CPU só rodaria se algum caso passasse no
critério completo com grip válido.

Resultado R12: G2 (grip fixo 150 N) sustentou o deslocamento
(0,0343500 m nos últimos 10 s, queda 5→60 s de só 0,36 mm,
escorregamento da mão 1,0 mm, zero violações, sem ruptura), mas não
é "FECHADO" pela regra pré-escrita porque a util do atrito de
contato da mão ficou em 0,99 (≥ 0,8) — o grip segura além do atrito,
que continua saturado; veredito do runner: parcial (queda −97%).
G1 rompeu a mão esquerda aos 1,29 s (força exigida 50,1 N) e morreu.
G3 (1,0×Fn) INVÁLIDO: 1 violação na esquerda (razão 1e9, Fn medido
~0 num passo) e 5 na direita (razão máx. 1,011), que rompeu aos
6,97 s (40,9 N exigidos); disp 0,0303632 m, escorregamento 70,4 mm.
C_rev1/C_rev05: sondagem deu +1, mesmo sinal do R11 → convenção
inconclusiva por sondagem, hipótese (c) fora do projeto pela regra;
ambos piores que o R0. Todas as linhas reprovam no critério completo
pelos pés (14,5–38,2 mm); sensibilidade/CPU não rodaram. R0 e H_PIN
reproduziram R11/R10 exatamente; K0 exato.

## R13 (2026-12-12) — duas correções de parse, nenhuma física/limite/critério alterado

1. `sandbox/sandbox.gd:977` — `var key := "ref0_" + side` → `var key: String = "ref0_" + side`
   (mesmo erro de inferência de tipo dos patches R3–R12, revertido pela substituição
   integral do arquivo).
2. `bench/r13.gd:486` — `var r0 := _row("R0")` duplicado no mesmo escopo (já declarado
   na linha 460) → atribuição simples `r0 = _row("R0")`, reusando a variável.

`--check-only` limpo nos dois scripts após as correções.

## R14 (2026-12-12) — uma correção de parse, nenhuma física/limite/critério alterado

1. `sandbox/sandbox.gd:979` — `var key := "ref0_" + side` → `var key: String = "ref0_" + side`
   (mesmo erro de inferência de tipo dos patches R3–R13, revertido pela substituição
   integral do arquivo).

## Fechamento (2026-12-12) — uma correção de parse, nenhuma física/limite/critério alterado

1. `sandbox/sandbox.gd:979` — `var key := "ref0_" + side` → `var key: String = "ref0_" + side`
   (mesmo erro de inferência de tipo dos patches R3–R14, revertido pela substituição
   integral do arquivo).
2. `bench/final.gd:40` — contagem de processos: `pgrep -i godot` →
   `pgrep -i ^godot_v`. O padrão original conta também os shells
   `run_godot*.sh` de outros projetos esperando na fila (o nome do
   processo é o do script), então a CPU sairia marcada como
   contaminada mesmo com um único binário Godot rodando — e nenhuma
   janela limpa abriria enquanto houvesse wrapper enfileirado. A
   intenção declarada do autor é "sem outra instância do Godot";
   a correção conta só o binário. Nenhuma física/limite/critério
   alterado. Contagens brutas (com e sem wrappers) registradas no
   log da fila para conferência.
