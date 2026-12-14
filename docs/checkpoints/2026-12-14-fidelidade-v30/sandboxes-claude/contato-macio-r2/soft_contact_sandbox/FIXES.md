# FIXES — contato macio rodada 2 (execução Godot 2026-12-13)

Nenhum script do pacote alterado; nenhum erro de parse/API no GDScript novo.

Desvios operacionais, declarados:
- Rodada completa padrão = 40 casos (8 métodos × 5 diâmetros). Sob contenção severa (load até ~12, outros Godots), cada caso levou ~100–180 s de parede; a rodada completa foi interrompida após 7 casos e substituída pelo subconjunto essencial: R2A_Le2.00 (5 diâmetros), R2A_Le1.75 D=0.02, R2C (5 diâmetros), R2C_noact D=0.09/0.12. Varredura completa de alcance (Le 1.50–0.75) e nível 4 não rodaram no Godot.
- Um caso completo (R2A_Le1.75 D=0.04) foi apagado por engano ao limpar o caso parcial seguinte; não rerodado (não é essencial ao R2C).
- Bench GPU (`scenes/bench_gpu.tscn`) pulado: precisa janela/GPU.
- Analisador rodado com `PYTHONPATH=/tmp/cv2pkg` (cv2 instalado isolado em rodada anterior; ambiente sem cv2).
- CPU/step contaminados por contenção: não reportar como custo válido.
