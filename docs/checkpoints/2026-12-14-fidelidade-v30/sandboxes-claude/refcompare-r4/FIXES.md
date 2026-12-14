# FIXES — verificação rodada 4 (2026-12-13)

- Nenhum script do pacote alterado. Algoritmo e limiares intactos.
- Ambiente sem `cv2` (pip bloqueado por PEP 668). `cv2` só é usado para painéis PNG
  (selftest.py linhas 343–350); usado stub mínimo em `/tmp/cv2stub/cv2.py` via PYTHONPATH.
  Painéis não foram gerados; nenhum número afetado.
- Rodada: `python3 selftest.py teste4 /tmp/refcompare-r4-out` — 14m14s de parede sob
  contenção (load até 41, 6–7 Godots de outras frentes); tempo de CPU do processo ~47 s.
- Autoteste Godot `--conjunto=teste4` NÃO executado: contenção conhecida (casos Godot
  371–620 s na rodada anterior) e decisão do dono de usar Python como motor do loop,
  com validação visual dele substituindo o Godot. Paridade GDScript da v4 fica não provada.
