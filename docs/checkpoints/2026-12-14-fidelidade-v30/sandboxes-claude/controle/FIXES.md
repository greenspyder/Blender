# FIXES — bench controle dois-corpos no Godot (2026-12-13)

- Nenhum script alterado; nenhum erro de parse/API. Só `--import` inicial (gerou .import/.translation dos CSVs em results/, artefato do importador).
- Contenção severa durante import e bench: load average 34,3/21,0/16,0 no início; bench de 60 s simulados levou 71,5 s de parede com só 1,67 s de CPU user. CPU medida (média 150,7 µs, p99 1549 µs) está contaminada — p99 acima do limiar de 1000 µs não vale como custo; precisa janela exclusiva.
- Paridade: compare_runs.py = CONCORDÂNCIA OK, diferenças 0,0% nas métricas comparadas.
