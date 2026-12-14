# Resultados medidos (gerado por bench/bench.gd)

- Data: 2026-12-12T10:03:05
- Godot 4.7.2-stable (official), motor 3D `GodotPhysics3D`, 240 ticks/s, solver_iterations=16
- load_k calibrado = 3118 N/m (baseline = 0.0132 m, alvo 0.0136 m)
- Critério: deslocamento útil ≥ 0.030 m, sem explosão, sem jitter (v_rms carga ≤ 0.010 m/s e ω_max ≤ 3.0 rad/s na janela final), deslizamento dos pés ≤ 5.0 mm
- Tempo total do benchmark: 73.4 s

| id | hipótese | mudança | desloc. útil (m) | Δ vs base (m) | desliz. pés (mm) | erro pelve (mm) | erro juntas (°) | sat. torque (%) | estado |
|---|---|---|---|---|---|---|---|---|---|
| B0 | base | baseline | 0.0132 | +0.0000 | 24.5 | 64.5 | 18.21 | 0 | jitter |
| K0.5 | H0 rigidez angular | k_ang ×0.5 | 0.0104 | -0.0028 | 25.6 | 62.2 | 18.51 | 0 | jitter |
| K2.0 | H0 rigidez angular | k_ang ×2.0 | 0.0148 | +0.0016 | 74.1 | 67.3 | 17.19 | 0 | jitter |
| K4.0 | H0 rigidez angular | k_ang ×4.0 | 0.0131 | -0.0001 | 95.5 | 65.5 | 17.04 | 0 | jitter |
| K8.0 | H0 rigidez angular | k_ang ×8.0 | 0.0133 | +0.0001 | 81.0 | 65.1 | 17.04 | 0 | jitter |
| H1a | H1 distribuição | pernas mais macias (w_leg 0.3) | 0.0123 | -0.0009 | 36.7 | 72.4 | 19.65 | 0 | jitter |
| H1b | H1 distribuição | braços mais rígidos (w_arm 1.0, tl_arm 1.0) | 0.0131 | -0.0001 | 23.4 | 64.2 | 18.18 | 0 | jitter |
| H1c | H1 distribuição | coluna mais rígida (w_spine 3) | 0.0137 | +0.0005 | 24.3 | 65.6 | 18.14 | 0 | jitter |
| H1d | H1 distribuição | pernas macias + braços rígidos | 0.0114 | -0.0018 | 36.2 | 71.1 | 19.43 | 0 | jitter |
| H2a | H2 CoM | CoM PD 800, offset 5 cm | 0.0160 | +0.0028 | 36.2 | 62.6 | 18.83 | 0 | jitter |
| H2b | H2 CoM | CoM PD 1500, offset 8 cm | 0.0152 | +0.0020 | 14.3 | 26.4 | 3.94 | 0 | deslizou |
| H3a | H3 acoplamento linear | k_lin ×4 | 0.0228 | +0.0096 | 24.7 | 49.9 | 18.13 | 0 | deslizou |
| H3b | H3 acoplamento linear | k_lin ×4 + SPD linear | 0.0226 | +0.0095 | 24.7 | 50.2 | 18.15 | 0 | deslizou |
| H3c | H3 acoplamento linear | c_lin ×4 (mais amortecido) | 0.0139 | +0.0007 | 26.0 | 65.4 | 18.74 | 0 | jitter |
| H3d | H3 acoplamento linear | c_lin ×0.25 (menos amortecido) | 0.0129 | -0.0002 | 25.1 | 64.3 | 18.05 | 0 | jitter |
| H3e | H3 acoplamento linear | 50% do acoplamento no tronco | 0.0160 | +0.0028 | 24.3 | 65.3 | 18.20 | 0 | jitter |
| H4a | H4 feedforward | ff 0.5×F_req (JT pernas+braços) | 0.0240 | +0.0108 | 12.4 | 60.7 | 18.17 | 0 | jitter |
| H4b | H4 feedforward | ff 1.0×F_req | 0.0391 | +0.0259 | 85.7 | 42.4 | 11.40 | 4 | jitter |
| H4c | H4 feedforward | ff 1.5×F_req | 0.0489 | +0.0357 | 380.4 | 78.3 | 12.67 | 17 | jitter |
| H4d | H4 feedforward | ff 1.0×F_req só pernas | 0.0396 | +0.0264 | 85.2 | 42.3 | 11.43 | 4 | jitter |
| H5a | H5 limite de torque | limite 75 Nm | 0.0132 | +0.0000 | 24.5 | 64.5 | 18.21 | 0 | jitter |
| H5b | H5 limite de torque | limite 300 Nm | 0.0132 | +0.0000 | 24.5 | 64.5 | 18.21 | 0 | jitter |
| H5c | H5 limite de torque | limite 1000 Nm | 0.0132 | +0.0000 | 24.5 | 64.5 | 18.21 | 0 | jitter |
| H5d | H5 limite de torque | sem limite | 0.0132 | +0.0000 | 24.5 | 64.5 | 18.21 | 0 | jitter |
| H6a | H6 postura pernas | alvo das pernas por IK (coerente) | 0.0121 | -0.0011 | 24.0 | 54.6 | 18.15 | 0 | jitter |
| H6b | H6 postura pernas | escora 10° (sem IK) | 0.0029 | -0.0103 | 21.4 | 44.7 | 17.78 | 0 | jitter |
| H6c | H6 postura pernas | escora 10° + IK | 0.0113 | -0.0019 | 20.9 | 53.3 | 18.13 | 0 | jitter |
| H6d | H6 postura pernas | tesoura 20 cm + IK + agachar 8 cm | 0.0000 | -0.0132 | 323.3 | 36.2 | 15.17 | 17 | jitter |
| H6e | H6 postura pernas | escora 15° + tesoura + IK | 0.0201 | +0.0069 | 61.1 | 38.2 | 20.64 | 6 | jitter |
| H7a | H7 atrito dos pés | atrito 0.4 | 0.0136 | +0.0004 | 28.5 | 66.2 | 18.25 | 0 | deslizou |
| H7b | H7 atrito dos pés | atrito 1.0 | 0.0124 | -0.0008 | 22.8 | 63.1 | 18.05 | 0 | jitter |
| H7c | H7 atrito dos pés | atrito 1.0 rough | 0.0124 | -0.0008 | 22.8 | 63.1 | 18.05 | 0 | jitter |
| H7d | H7 atrito dos pés | atrito 1.5 rough | 0.0114 | -0.0018 | 19.5 | 61.6 | 17.93 | 0 | jitter |
| P1 | P armadilha | molas nativas 6DOF (GodotPhysics) | 0.0000 | -0.0132 | 54.4 | 111.1 | 111.05 | 0 | jitter |
| P2 | P armadilha | molas nativas 6DOF, k_ang ×4 | 0.0000 | -0.0132 | 54.4 | 111.1 | 111.05 | 0 | jitter |
| P3 | P armadilha | PD explícito (sem SPD), k_ang ×4 | 0.0000 | -0.0132 | 1145.9 | 238.6 | 38.30 | 73 | jitter |

## Nenhuma configuração atingiu o critério

