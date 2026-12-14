# Verificação local no Godot 4.7.2 (2026-12-12)

**Nenhuma correção de código foi necessária.** O sandbox rodou como entregue:
`--import` exit=0 e `tools/bench.gd` exit=0, zero erros de parse/API nos logs
(`import.log`, `bench_run.log`). Nenhum arquivo do autor foi modificado.

Notas de execução:

- A primeira tentativa do bench foi interrompida por um reinício da máquina
  (sem saída produzida); a segunda rodou completa em ~7min49s
  (11:44:03→11:51:52 UTC), após esperar janela sem outro processo Godot.
- O bench rodou no modo padrão (métricas de clipping a cada 4 frames); o
  espelho Python mediu em todo frame. Isso explica as diferenças de
  centésimos de mm nas folgas mínimas de alguns cenários.
- CPU medida sob contenção (load average 2,88→1,53, VM compartilhada):
  `core_ms_mean` 15,14 ms, `core_ms_max` 65,11 ms, `mesh_commit_ms_mean`
  1,85 ms. O valor absoluto está inflado pela contenção, mas a ordem de
  grandeza indica que o passo do núcleo em GDScript (molas + contenção +
  LBS + avaliação do tecido, 8.924 vértices) é caro para 60 fps sem
  otimização (shader de vértice ou atualização parcial).

Divergência encontrada vs o espelho Python: pico de desvio normal no
impulso com roupa aberta — Godot 19,04 mm vs espelho 21,09 mm (fórmula da
métrica idêntica nos dois; provável float32 vs float64 amplificado pelo
evento de limite tangencial). Todos os demais números conferem
(clipping 0/0, folgas, 1,721 Hz, overshoot ~4,52 mm, contenção fechada
4,64 mm, reversibilidade exata).
