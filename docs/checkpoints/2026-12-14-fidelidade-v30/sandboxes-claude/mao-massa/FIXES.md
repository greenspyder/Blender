# FIXES — mão agarra massa macia (execução Godot 4.7.2)

- Nenhum script do pacote alterado; nenhum erro de parse/API. Só `--import` inicial (class_name).
- Primeira corrida completa (A+B+C num processo) foi morta por reinício da VM durante a sessão B; sessão A já estava salva. B e C foram relançadas individualmente com `--session=B` / `--session=C` (flag do próprio runner). Por isso `results/verdict.md` e `results/cycles.csv` contêm só a sessão C (o runner sobrescreve a cada invocação); o veredito combinado A+B+C foi agregado dos três JSONs em `results/verdict_combinado.md`.
- Warning de NaN em JSON.stringify (métricas não medidas viram null) — comportamento do pacote, registrado.
- Contenção severa durante tudo (load até ~34, várias frentes/Godots em paralelo): tempos de parede e custo por step estão contaminados e NÃO valem como custo desktop/celular. Mesmo assim, p50 de 105–429 ms está ordens de grandeza acima do limiar de 1 ms — contenção não explica sozinha.
