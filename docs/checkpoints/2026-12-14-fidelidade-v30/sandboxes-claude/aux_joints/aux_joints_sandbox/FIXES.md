# Correções mínimas para a varredura conferir com a réplica (2026-12-12, Godot 4.7.2)

O sandbox foi entregue sem execução prévia do GDScript. A primeira rodada de
`tools/run_sweep.gd` saiu com código 1: a **dobra conferiu** com a réplica
Python (pior diferença de volume 5,0e-5; diedro 0,0057°), mas a **torção
divergiu** (pior diferença de volume da região 0,0225; diedro 40,55°).
Diagnóstico e correções abaixo. Nenhuma matemática do solver nem parâmetro
foi alterado — são três artefatos de borda float32 vs float64.

## 1. `scripts/mesh_metrics.gd` — banda de fronteira da região excluída por 1 ulp

`region_ratio` selecionava fatias com `band_mid >= region.x and band_mid <= region.y`.
O meio da banda 47 é exatamente 0,5 no `numpy.linspace` da réplica (incluída),
mas 0,4999999999999999 na fórmula `Y0 + (Y1-Y0)*i/(RINGS-1)` do GDScript
(excluída). Como essa banda está no início da zona de torção (quase sem
colapso), excluí-la derrubava o volume relativo da região de forma crescente
com o ângulo (LBS: −0,0112 a 90°, −0,0225 a 180°), sem afetar o volume total
nem a dobra (fronteiras ±0,55 não coincidem com meios de banda).

Correção: epsilon de 1e-9 nas duas comparações, restaurando a inclusão
pretendida da banda de fronteira.

## 2. `scripts/quat_util.gd` — flip de sinal do twist em exatamente 180°

Em `twist_angle`, com torção de exatamente 180°, o `w` do quaternion em
float32 é ≈ −4e-8 (na réplica float64 é +6e-17). Isso fazia
`a = 2*atan2(...)` passar de π por ~1e-7 e o wrap devolver ≈ −π: os twist
bones giravam para o lado oposto só nesse ângulo (diedro máximo saltando
25–30° acima da réplica em todas as configs com twist bones, raio mínimo
idêntico).

Correção: se `a` excede π por menos de 1e-4 rad, clampa para π em vez de
fazer wrap. O flip genuíno acima de 180° (armadilha documentada no README)
continua existindo.

## 3. `scripts/cpu_skinner.gd` — antipodalidade do DQS em exatamente 180°

Mesma causa: `q0s[bi].dot(pivot)` ≈ −4e-8 em float32 contra +6e-17 na
réplica, então o sinal da influência do punho era invertido só a 180°
(diedro DQS 58,42° no Godot vs 17,87° na réplica; volume 0,9908 vs 1,0001).

Correção: limiar de antipodalidade em −1e-6 em vez de 0. Só afeta rotações
a menos de ~0,0001° de 180°.

## Resultado após as correções

`run_sweep.gd` sai com código 0:

- torção vs referência: ok, pior diferença volume da região 4,98e-5,
  volume total 4,99e-5, diedro 0,0049°, raio mínimo 4,98e-5.
- dobra vs referência: ok, pior diferença volume da região 4,98e-5,
  volume total 5,02e-5, diedro 0,0057°, raio mínimo 4,94e-5.

Logs: `run_sweep.log` (antes, exit 1) e `run_sweep2.log` (depois, exit 0).
Benchmark de CPU em `run_bench.log`.
