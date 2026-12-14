# Fechamento — CPU por frame e métricas da configuração vencedora (240 Hz, load_k=3118 N/m)

- Godot 4.7.2-stable (official), motor `GodotPhysics3D`, 240 ticks/s.
- Processos Godot no início/fim: 1 / 1 → CPU **válida**.
- Premissas: pega de mão 150 N (alça/borda), pega de pé 300 N com k = 120 000 N/m (cravos), feedforward com a rigidez conhecida da carga.

## 1. CPU por frame (5 repetições intercaladas de 60 s; --fixed-fps 240 → 1 passo por frame)

| variante | parede ms/passo (mediana) | mínimo | dispersão | reps | script de controle ms/frame | leitura de contatos ms/frame | pegas + auditoria ms/frame |
|---|---|---|---|---|---|---|---|
| FG300ss (vencedora) | 0.9828 | 0.7561 | 84% (ruidosa) | 1.3333, 0.9828, 0.9705, 0.7561, 1.5813 | 0.3004 | 0.0297 | 0.0741 |
| H2 (sem pega de pé) | 0.9827 | 0.8761 | 174% (ruidosa) | 1.5697, 0.9827, 0.9136, 0.8761, 2.5889 | 0.2793 | 0.0286 | 0.0468 |

- Custo incremental da pega de pé (parede, medianas): +0.0001 ms/passo (1.00×). Pelos mínimos: -0.1199 ms/passo. Script das pegas + auditoria: +0.0272 ms/frame.
- Orçamento de referência: a 240 Hz, cada passo tem 4,167 ms de tempo real. Mediana do FG300ss = 23.6% desse orçamento.

## 2. Determinismo entre repetições (FG300ss)

- Deslocamento: mín 0.0342820 m, máx 0.0342821 m (diferença 0.0000001 m).

## 3. Configuração vencedora FG300ss — métricas em 60 s (repetição 1)

| métrica | valor |
|---|---|
| deslocamento útil (média dos últimos 10 s) | 0.0342820 m |
| deslizamento dos pés máx E/D (= deflexão da mola da pega) | 2.37 / 1.86 mm |
| deslizamento no fim E/D | 2.36 / 1.83 mm |
| creep tardio (últimos 30 s) E/D | -0.00 / -0.02 mm |
| erro de perseguição da pelve (média dos últimos 10 s) | 48.1 mm |
| erro angular médio das juntas (últimos 10 s) | 2.22° |
| v_rms da carga / ω_max (corpo) | 0.0021 m/s / 0.67 rad/s (foot_l) |
| separação máx. de junta / explodiu | 1.49 mm / false |
| critério completo | PASSA |
| pegas válidas (auditoria por contato) | sim |

Erro de perseguição sagital por junta aos 60 s (° vs alvo; juntas rígidas não têm alvo de PD):

| junta | erro sagital (°) | deriva dos eixos travados (°) |
|---|---|---|
| spine | -1.73 | — |
| neck | +0.00 | — |
| shoulder_l | -1.30 | — |
| elbow_l | -0.82 | 0.01 |
| hip_l | +0.77 | — |
| knee_l | -7.18 | 0.08 |
| ankle_l | — | 0.46 |
| shoulder_r | -1.49 | — |
| elbow_r | -0.86 | 0.01 |
| hip_r | +0.53 | — |
| knee_r | -7.04 | 0.14 |
| ankle_r | — | 0.43 |

Pegas (60 s):

| pega | lado | F média / máx (N) | rompeu | tempo ativo | razão máx. no limite |
|---|---|---|---|---|---|
| mão (150 N) | E | 67.3 / 69.9 | não | 99% | 0.466 |
| mão (150 N) | D | 32.1 / 49.2 | não | 99% | 0.328 |
| pé (300 N) | E | 284.2 / 291.2 | não | 100% | 0.971 |
| pé (300 N) | D | 220.0 / 227.4 | não | 100% | 0.758 |

Auditoria por contato (|tangencial do motor + pega| ≤ capacidade + μ·Fn, mesmo passo):

| contato | passos | razão máx. | violações |
|---|---|---|---|
| pe_l | 14638 | 0.167 | 0 |
| pe_r | 14638 | 0.107 | 0 |
| mao_l | 14543 | 0.566 | 0 |
| mao_r | 14537 | 0.489 | 0 |

- K0: solver lido 16, desloc. 0.0132 m, desliz. 24.5 mm (esperado: 16; 0,0132 m; 24,5 mm).
