# Rodada R8 — validação final de S64z / S128z

**Não executado aqui.** Este ambiente não tem o executável do Godot. Nenhum número desta rodada
foi medido ainda. As tabelas saem do runner.

## Comando

**Feche o editor e qualquer outra instância do Godot antes de rodar.** O editor também conta como
instância.

```bash
godot --headless --fixed-fps 240 --path . res://bench/r8.tscn -- --load_k=3118
```

Saídas: `results/r8_240hz.md` e `results/r8_240hz.csv`.

## Configuração validada (Z4)

Esferas de 25 mm na sola (4 proxies), tornozelo travado pelo solver, dobradiças em joelho e
cotovelo, ff 1,0, k_lin ×2, a 240 Hz, com solver 64 (S64z) ou 128 (S128z).

**Premissa do sandbox:** o feedforward usa a rigidez conhecida da carga. No produto, ele deve vir da
força de contato medida. A seção de sensibilidade mede o que acontece quando essa premissa erra em
±10%.

## Desenho

1. **CPU:** Z4 com solver 16, 64 e 128, em 3 repetições **intercaladas** (16, 64, 128, 16, 64,
   128…), trial de 6 s. Por nível: mediana e mínimo do tempo de parede por passo (com
   `--fixed-fps 240`, 1 passo por frame), as três repetições, a dispersão (máx − mín) / mediana, o
   tempo de física pelo monitor, o tempo do controle em script e o multiplicador contra o solver 16.
   O runner conta os processos do Godot no início e no fim e marca a tabela como contaminada se
   houver mais de um.
2. **60 s contínuos** para S64z e S128z. São registrados:
   - deslocamento médio nos últimos 10 s (7 casas);
   - deslizamento máximo e **deslizamento acumulado no fim**, por pé;
   - **creep tardio**: deslizamento no fim menos o deslizamento 30 s antes, por pé;
   - série temporal a cada 5 s (deslizamento E/D e deslocamento);
   - erro de perseguição da pelve (mm) e das juntas (°);
   - v_rms, ω_max e o corpo que o atinge, separação máxima de junta, explosão e ms por passo.
3. **Sensibilidade a load_k ±10%,** com deslocamento em 7 casas e margem contra 0,030 m em mm. Duas
   variantes para cada sinal:
   - **erro de modelo:** a carga real muda, mas o ff continua assumindo a nominal. É o caso
     realista;
   - **modelo perfeito:** o ff acompanha a carga real.

   O critério continua avaliado só no valor nominal. A sensibilidade é informativa.
4. **K0:** controle de restauração do solver.

## Regras de decisão (escritas antes de rodar)

1. **Aprovação final:** um nível de solver é aprovado se o seu trial de 60 s cumprir o critério.
   Isso significa deslizamento máximo ≤ 5,0 mm ao longo dos 60 s (não só no fim), deslocamento
   médio nos últimos 10 s ≥ 0,030 m, sem explosão e sem jitter nos últimos 10 s.
   - Se o S64z passar, ele é a recomendação, e o S128z vira margem de segurança com o custo dele.
   - Se só o S128z passar, a recomendação é o S128z, com o custo dele.
   - Se nenhum passar, vale o teto medido nos 60 s, com o motivo.
2. **Creep tardio presente** se, em qualquer pé, o deslizamento crescer ≥ 1,0 mm nos últimos 30 s.
   Nesse caso, o relatório dá a taxa e a extrapolação linear do tempo até cruzar 5 mm. Um nível
   aprovado com creep tardio fica aprovado **com ressalva de duração**.
3. **CPU válida** só se a contagem de processos for 1 no início e no fim. Uma linha com dispersão
   acima de 20% é marcada como ruidosa e não sustenta comparação.
4. **Fragilidade:** um nível é "frágil" se, com erro de modelo de ±10%, o deslocamento cair abaixo
   de 0,030 m.
5. **K0** precisa reproduzir solver 16, 0,0132 m e 24,5 mm.

## Armadilhas

- **Contenção de CPU invalidou o custo no R7.** Daí a contagem de processos, as repetições
  intercaladas e a mediana com o mínimo ao lado. Rodar níveis intercalados distribui uma eventual
  perturbação entre eles, em vez de concentrá-la num nível só.
- **Três repetições é pouco** para medição de desempenho. As práticas citadas abaixo pedem mais.
  Foi o combinado para esta rodada. Se a dispersão passar de 20%, aumente as repetições antes de
  concluir.
- **O tempo de parede inclui overhead do motor.** O multiplicador contra o solver 16 é a medida
  comparável. O valor absoluto depende da máquina.
- **A margem de deslocamento é de décimos de mm.** Daí as 7 casas na tabela.

## Fontes

- MIT (Chen, Revels, Edelman) — *Robust benchmarking in noisy environments* (distribuições de
  tempo com cauda pesada; média e mediana distorcidas).
  https://math.mit.edu/~edelman/publications/robust_benchmarking.pdf
- zenbench — metodologia (execução intercalada por rodada, mínimo como observação menos
  contaminada). https://docs.rs/crate/zenbench/0.1.0/source/METHODOLOGY.md
- FOSDEM 2026 — *How to reliably measure software performance* (rodar mais tempo, várias amostras,
  repetir execuções).
  https://fosdem.org/2026/events/attachments/8AS3XD-how-to-reliably-measure-software-performance/slides/267404/presentat_rtufkjn.pdf
- ZeroPyBench — *Reliable Benchmarking* (repetições com mediana, frequência de CPU).
  https://zeropybench.readthedocs.io/en/latest/user-guide/reliable-benchmarking.html
- Fontes de física das rodadas R1–R7: ver `README_R7.md` e anteriores.
