# FIXES — refcompare no Godot (2026-12-13)

- Patch não traz `project.godot` (é overlay para projeto existente). Criado `project.godot` mínimo na raiz de `~/workspace/claude-sandbox/refcompare/` (config_version=5, GL Compatibility) só para rodar o autoteste. Nenhum arquivo do autor alterado.
- Nenhum erro de parse/API até o momento; nenhuma correção de código necessária.
- Velocidade: D1_limpo 392,1 s e D2_vinco40_barriga 418,0 s no Godot (com contenção de outros 2 Godots na máquina), contra 1,6 s do espelho Python no D1. Conjunto `todos` (~50 casos) levaria horas nessas condições; corrida deixada em background.
- Paridade nos casos concluídos: exata nos números reportados (ew_max, alinhamento, discrepâncias, impacto).
