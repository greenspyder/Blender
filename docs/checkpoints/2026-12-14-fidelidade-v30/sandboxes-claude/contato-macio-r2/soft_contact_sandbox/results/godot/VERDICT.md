# Veredito Godot (pela letra de criteria.json, sha256 9747dc38b0ce…)

| cenário | método | config | reprovações | step médio (ms) |
|---|---|---|---|---|
| contato | R2A_Le1.75 | D=0.02 | 4: C3[v0.1] lateral=0.836; C3[v0.5] lateral=0.7487; C3[v2.0] lateral=0.836; C9 clamp=10 | 12.77 |
| contato | R2A_Le2.00 | D=0.02 | 4: C3[v0.1] lateral=0.836; C3[v0.5] lateral=0.7487; C3[v2.0] lateral=0.836; C9 clamp=10 | 13.69 |
| contato | R2A_Le2.00 | D=0.04 | 1: C9 clamp=10 | 10.65 |
| contato | R2A_Le2.00 | D=0.06 | 1: C9 clamp=10 | 8.86 |
| contato | R2A_Le2.00 | D=0.09 | 5: C7[v0.1] volume=0.02732; C7[v0.5] volume=0.03327; C7[v2.0] volume=0.02732; C6 recovery=0.75 | 8.39 |
| contato | R2A_Le2.00 | D=0.12 | 5: C7[v0.1] volume=0.06555; C7[v0.5] volume=0.07343; C7[v2.0] volume=0.06555; C6 recovery=inf | 9.51 |
| contato | R2C | D=0.02 | 1: C3[v0.5] lateral=0.7383 | 10.82 |
| contato | R2C | D=0.04 | 0:  | 8.06 |
| contato | R2C | D=0.06 | 0:  | 9.45 |
| contato | R2C | D=0.09 | 0:  | 12.06 |
| contato | R2C | D=0.12 | 0:  | 14.27 |
| contato | R2C_noact | D=0.09 | 1: C6 recovery=0.7333 | 11.02 |
| contato | R2C_noact | D=0.12 | 1: C6 recovery=inf | 11.73 |

| nível | método | C5 inclinação | R² | C5 | folga mín/r | afundamento máx/r | score (regra R2S) |
|---|---|---|---|---|---|---|---|
| 3 | R2A_Le1.75 | nan | nan | REPROVA | -0.002 | 0.065 | 0.048 |
| 3 | R2A_Le2.00 | 0.948 | 0.9888 | REPROVA | 0.056 | 0.169 | 0.081 |
| 3 | R2C | 0.956 | 0.9895 | REPROVA | 0.050 | 0.130 | 0.100 |
| 3 | R2C_noact | nan | nan | REPROVA | 0.137 | 0.130 | 0.120 |
