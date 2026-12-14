# Rodada 2 — espelho Python/C (NÃO é medição do Godot)

criteria_r2.json sha256 `6264ac60aa1414acf6951c4b150254bafc4c44a66fe9d183c481dc9757bf8595` · limiares de criteria.json inalterados

| config | D | reprovações (letra) | folga mín/r | afund. máx/r | canal mín/D | volume máx | interpen./R0 | recuperação máx (s) | limite jiggle |
|---|---|---|---|---|---|---|---|---|---|
| R2A (Le=2.0w) | 0.02 | 4: C3[v0.1] lateral=0.836; C3[v0.5] lateral=0.7487; C3[v2.0] lateral=0.836; C9 clamp=10 | 0.056 | 0.066 | 1.198 | 0.0004 | 0.0000 | 0.017 | 10 |
| R2A (Le=2.0w) | 0.04 | 1: C9 clamp=10 | 0.117 | 0.087 | 1.185 | 0.0022 | 0.0000 | 0.050 | 10 |
| R2A (Le=2.0w) | 0.06 | 1: C9 clamp=10 | 0.128 | 0.114 | 1.180 | 0.0086 | 0.0000 | 0.317 | 10 |
| R2A (Le=2.0w) | 0.09 | 5: C7[v0.1] volume=0.02732; C7[v0.5] volume=0.03327; C7[v2.0] volume=0.02732; C6 recovery=0.75 | 0.138 | 0.150 | 1.176 | 0.0333 | 0.0000 | 0.750 | 10 |
| R2A (Le=2.0w) | 0.12 | 5: C7[v0.1] volume=0.06555; C7[v0.5] volume=0.07343; C7[v2.0] volume=0.06555; C6 recovery=inf | 0.144 | 0.169 | 1.174 | 0.0734 | 0.0000 | inf | 10 |
| R2C | 0.02 | 1: C3[v0.5] lateral=0.7383 | 0.050 | 0.070 | 1.196 | 0.0008 | 0.0000 | 0.000 | 0 |
| R2C | 0.04 | 0:  | 0.116 | 0.083 | 1.183 | 0.0021 | 0.0000 | 0.000 | 0 |
| R2C | 0.06 | 0:  | 0.127 | 0.098 | 1.178 | 0.0038 | 0.0000 | 0.000 | 0 |
| R2C | 0.09 | 0:  | 0.137 | 0.119 | 1.175 | 0.0063 | 0.0000 | 0.000 | 0 |
| R2C | 0.12 | 0:  | 0.143 | 0.130 | 1.174 | 0.0108 | 0.0000 | 0.000 | 0 |
| R2C_noact | 0.02 | 1: C3[v0.5] lateral=0.7383 | 0.050 | 0.070 | 1.196 | 0.0008 | 0.0000 | 0.033 | 0 |
| R2C_noact | 0.04 | 0:  | 0.116 | 0.083 | 1.183 | 0.0021 | 0.0000 | 0.050 | 0 |
| R2C_noact | 0.06 | 0:  | 0.127 | 0.098 | 1.178 | 0.0038 | 0.0000 | 0.300 | 0 |
| R2C_noact | 0.09 | 1: C6 recovery=0.7333 | 0.137 | 0.119 | 1.175 | 0.0063 | 0.0000 | 0.733 | 0 |
| R2C_noact | 0.12 | 1: C6 recovery=inf | 0.143 | 0.130 | 1.174 | 0.0108 | 0.0000 | inf | 0 |
| R2C (nível 4) | 0.02 | 1: C3[v0.5] lateral=0.7383 | 0.104 | 0.078 | 1.191 | 0.0008 | 0.0000 | 0.000 | 0 |
| R2C (nível 4) | 0.04 | 0:  | 0.116 | 0.090 | 1.179 | 0.0021 | 0.0000 | 0.000 | 0 |
| R2C (nível 4) | 0.06 | 0:  | 0.127 | 0.105 | 1.176 | 0.0037 | 0.0000 | 0.000 | 0 |
| R2C (nível 4) | 0.09 | 0:  | 0.137 | 0.122 | 1.174 | 0.0062 | 0.0000 | 0.000 | 0 |
| R2C (nível 4) | 0.12 | 0:  | 0.143 | 0.130 | 1.173 | 0.0101 | 0.0000 | 0.000 | 0 |

### C5 (proporcionalidade, avaliado entre diâmetros)

- R2A (Le=2.0w): largura = 0.947·D + 0.0341, R² = 0.9888 → C5 REPROVA (inclinação < 1.0)
- R2C: largura = 0.956·D + 0.0328, R² = 0.9894 → C5 REPROVA (inclinação < 1.0)
- R2C_noact: largura = 0.955·D + 0.0329, R² = 0.9895 → C5 REPROVA (inclinação < 1.0)
- R2C (nível 4): largura = 0.961·D + 0.0319, R² = 0.9898 → C5 REPROVA (inclinação < 1.0)

### R2S — varredura do alcance (pior caso sobre D e velocidade)

| nível | Le/w | folga mín/r | afund. máx/r | score min(m1,m2) | recuperação máx (s) |
|---|---|---|---|---|---|
| 3 | 2.00 | 0.056 | 0.169 | 0.081 | inf |
| 3 | 1.75 | -0.002 | 0.169 | 0.048 | 1.233 |
| 3 | 1.50 | -0.067 | 0.169 | -0.017 | 0.967 |
| 3 | 1.25 | -0.125 | 0.169 | -0.075 | 0.650 |
| 3 | 1.00 | -0.248 | 0.169 | -0.198 | 0.583 |
| 3 | 0.75 | -0.404 | 0.167 | -0.354 | 0.517 |
| 4 | 1.00 | 0.104 | 0.169 | 0.081 | 0.583 |
| 4 | 0.75 | 0.029 | 0.168 | 0.079 | 0.517 |

Ótimo pela regra pré-registrada (nível 3): **Le = 2.00·w**

### Diagnóstico (não é critério): maior salto por quadro do deslocamento máximo (unidades) vs passo do objeto

| config | D | v=0.1 | v=0.5 | v=2.0 |
|---|---|---|---|---|
| R2C | 0.02 | 0.0051 (obj 0.0017) | 0.0129 (obj 0.0083) | 0.0134 (obj 0.0333) |
| R2C | 0.06 | 0.0086 (obj 0.0017) | 0.0201 (obj 0.0083) | 0.0382 (obj 0.0333) |
| R2C | 0.12 | 0.0107 (obj 0.0017) | 0.0236 (obj 0.0083) | 0.0545 (obj 0.0333) |
| R2C_noact | 0.02 | 0.0039 (obj 0.0017) | 0.0072 (obj 0.0083) | 0.0112 (obj 0.0333) |
| R2C_noact | 0.06 | 0.0040 (obj 0.0017) | 0.0062 (obj 0.0083) | 0.0136 (obj 0.0333) |
| R2C_noact | 0.12 | 0.0037 (obj 0.0017) | 0.0064 (obj 0.0083) | 0.0163 (obj 0.0333) |

### Custo CPU (C escalar -O2, Xeon 2.1 GHz, mediana de 3)

| laço | medido | por quadro e região | estimativa mobile ×6 |
|---|---|---|---|
| campo completo R2C por vértice (shader-equivalente) | 27.5 ns | 17.6 µs (642 v) | 0.106 ms |
| estimativa de volume (costura, 407 v) | 16.3 ns/v | 6.7 µs | 0.040 ms |
| ativação por proximidade (costura, 407 v) | 2.6 ns/v | 1.1 µs | 0.0063 ms |
| amplitude cúbica (O(1)) | 4.4 ns/região | — | desprezível |
