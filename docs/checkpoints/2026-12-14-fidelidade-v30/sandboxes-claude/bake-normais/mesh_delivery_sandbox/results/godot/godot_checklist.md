# Checklist (Godot)

| Item | Descrição | Veredito | Regra |
|---|---|---|---|
| A1b | Costura (Godot) | **PASSA** | <= 0.01 mips 0..4 |
| A1c | Leitura do bake codificada em sRGB (autoteste) | **FALHA** | linear 0.5 -> 188±2 |
| A1d | Memória atlas 1024 RGBA8+mips | **PASSA** | <= 8 MiB |
| A1a | Render procedural (SS4) vs assado | **FALHA** | p99<=4, max_local8<=3 |
| A2a | Inventário preservado (limpo, flags=0) | **PASSA** | nada perdido |
| A2b | Recall: materiais procedurais não assados detectados | **PASSA** | recall = 1.0 (2/2) |
| A2c | Render autorado vs importado (limpo) | **FALHA** | max_local8<=3 |
| A4 | Round-trip em poses extremas + morph | **FALHA** | max_local8<=3 |
| C1-smooth | Normal 'smooth' sobrevive (Godot, flags=0) | **PASSA** | p99<=0.1°, max<=0.5°, todos os vértices casados |
| C1-flat | Normal 'flat' sobrevive (Godot, flags=0) | **PASSA** | p99<=0.1°, max<=0.5°, todos os vértices casados |
| C1-transfer_sphere | Normal 'transfer_sphere' sobrevive (Godot, flags=0) | **PASSA** | p99<=0.1°, max<=0.5°, todos os vértices casados |
| C1-transfer_capsule | Normal 'transfer_capsule' sobrevive (Godot, flags=0) | **PASSA** | p99<=0.1°, max<=0.5°, todos os vértices casados |
| C1-region_sphere | Normal 'region_sphere' sobrevive (Godot, flags=0) | **PASSA** | p99<=0.1°, max<=0.5°, todos os vértices casados |
| C1-LOD | LOD automático do importador (p95 por pixel) | **FALHA** | p95<=5° |
| C2 | Detecção de normal degradada; FP=0 (Godot) | **PASSA** | FP=0, rotação<=1° |

10/15 PASSA
