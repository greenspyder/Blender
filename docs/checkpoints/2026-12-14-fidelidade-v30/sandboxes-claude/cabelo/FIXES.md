# FIXES — execução Godot 2026-12-13

1. **Import antes de rodar:** a primeira execução falhou com parse errors (`BodyRig`/`HairSim` não declarados) porque o cache de classes globais não existia. Correção: `godot --headless --path . --import` uma vez. Nenhum script alterado.
2. **Suíte completa inviável sob contenção:** 33 configs × 3 taxas + escala ≈ 123 corridas de 60 s simulados; com load 15–22 e 8–9 Godots de outras frentes na máquina compartilhada (1,5 CPU), cada corrida levou 5–14 min de parede. Executado: A_vrm_naive (30/60/120), B_spring_si (30/60), C_F2_v2 (60, sem `--fixed-fps` — física fixa 60 Hz idêntica, só o pacing de parede muda; declarado).
3. **CPU contaminada:** `solve_us` é tempo de parede dentro do tick; com preempção sob contenção, os valores (A 5,77 ms, B 112,65 ms, C_F2_v2 203,95 ms) são teto inflado, não custo real. C7 e teto de mechas NÃO valem desta execução; precisam janela exclusiva.
