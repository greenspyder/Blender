# Sandbox de pipeline de iteração visual (checkpoint · fila de render · pacote de comparação)

Sandbox genérico e sintético para acelerar muitas frentes paralelas iterando sobre um personagem 3D.
Nenhum dado de projeto real: o personagem é um manequim procedural de cápsulas (`scene/mannequin.py`).

> **Leia antes dos números.** Este container não tem Godot (nem rede para instalá-lo). Tudo foi medido
> com um **motor sintético** que renderiza de verdade em CPU (~0,45 s por imagem 256 px), fala o mesmo
> protocolo que o servidor Godot incluído e segura o mesmo tipo de lock de projeto. A **partida a frio
> do motor é simulada** (1,5 s; 0,3 s como sensibilidade). O **comparador validado não foi fornecido**:
> o pacote roda com um *stub* que segue a interface e as regras descritas. Os números de C são do
> pacote com o stub e precisam ser refeitos com o comparador real (é trocar uma linha do manifesto).

## Arquitetura

```
              ┌──────────────── formatos em docs/FORMATS.md (único acoplamento) ────────────────┐
 frentes ──►  checkpoint/ckpt.py          renderq/queue.py (daemon)          compare/package.py
 (agentes)    front.json + checkpoint     spool em disco: requests/ cancel/  manifesto → folha.png
              atômico, DONE, flock        results/ cas/ metrics.jsonl        relatorio.json/.md
              scan() → plano de retomada  1 motor vivo, lock do projeto      veredito.json (rascunho)
              run_front() idempotente     prioridade+aging+justiça, dedup    verdict.to_review()
                                                 │ JSON por linha (stdin/stdout)
                                     engine/engine_sim.py  |  engine/godot_bridge.py → render_server.gd
```

- **`checkpoint/`** (só stdlib). Frente = diretório com `front.json` (etapas declaradas com entradas,
  saídas, params). Cada etapa tem uma chave sha256(nome, versão, params, hashes das entradas), como a
  *action key* do Bazel. Depois de cada etapa: saídas gravadas (temp + fsync + rename + fsync do diretório),
  depois o `checkpoint.json`, e `DONE` por último. Ao subir, `scan()` acha frentes sem `DONE` e gera
  um plano determinístico (pula ⇔ chave igual **e** sha256 de cada saída confere; senão refaz). Cada
  frente é executada só por quem segura seu `flock` — o kernel solta o lock quando o processo morre,
  então não existe lock órfão para limpar à mão. `python -m checkpoint scan <raiz>` mostra o plano.
- **`renderq/`** (só stdlib). Um daemon por projeto. Pedidos chegam como arquivos no spool (sobrevivem
  a reinício do daemon/máquina). Um único processo do motor fica vivo entre pedidos (import/cache quente)
  e é reiniciado quando os assets observados mudam ou após N renders. Escore =
  `prioridade + 100·[aguardando humano] + 5·espera_s − 15·renders_da_frente_nos_últimos_30 s`.
  Dedup em dois níveis: CAS por chave de conteúdo (render já feito volta na hora) e coalescência
  de pedidos idênticos pendentes. Cancelamento por marcador e `supersede_key` (só o pedido mais
  novo de um slot sobrevive), verificados de novo logo antes de escolher, sem travar a fila.
- **`compare/`**. `adapter.py` carrega qualquer comparador `modulo:funcao` com a interface documentada.
  `package.py` monta a grade vista × (referência, variantes) com escala inteira única, caixas numeradas
  por severidade, células "SEM EQUIVALENTE NA REFERÊNCIA" explícitas, **recortes ×4 (ref | variante | |Δ|)
  das 5 piores discrepâncias de cada par**, regressões entre a primeira e a última variante e um
  relatório ordenado. `verdict.py` valida o veredito e diz à próxima frente o que precisa revisar.
- **`engine/`**. `engine_sim.py` (executável aqui) e `godot_bridge.py` + `godot/render_server.gd`
  (para o Godot real, **não testados**).

Exemplo de folha: `results/demo_pacote/folha.png` (defeito de 6 px no braço em "antes", corrigido em
"depois", com regressão nova na coxa; "costas" sem referência).

## Como rodar

```
python3 tests/chaos_test.py        # A: caos 60 s contínuos  → results/chaos_report.json
python3 tests/bench_queue.py       # B: 20 frentes, fila vs. informal → results/queue_report.json
python3 tests/demo_package.py      # C: pacote de demonstração → results/demo_pacote/
python3 tests/calibrate_compare.py # C: calibração → results/calibration_report.json
```
Critérios escritos antes de rodar, com veredito por critério: **`ACCEPTANCE.md`**.

## Números medidos

Ambiente: 2 vCPU, sem GPU. Testes rodados um de cada vez, sem outro trabalho na máquina; o loadavg
de 0,7–1,2 registrado nos relatórios é dos próprios testes. **Contaminação declarada:** no modo informal
as 20 frentes iniciam 20 interpretadores ao mesmo tempo em 2 núcleos — essa disputa é inerente ao modo
informal e está incluída. A calibração usou 2 processos em paralelo e não é medida de desempenho.

**A. Reinício (6 frentes × 8 etapas, SIGKILL a cada 0,3–2,5 s durante 60 s; 47 mortes)**

| Métrica | Valor |
|---|---|
| Trabalho perdido por morte | média 0,25 s · p95 0,49 s · máx. 0,52 s (etapa mais longa = 0,60 s) |
| Varredura + plano de retomada | p50 1,8 ms · p95 3,2 ms |
| Da morte até a 1ª etapa retomada (inclui subir o Python) | p50 0,18 s · p95 0,62 s |
| Tempo para voltar ao ponto em que estava | p50 0,44 s · p95 0,93 s · máx. 2,09 s (mortes seguidas) |
| Saídas vs. referência sem mortes | 2/2 ciclos idênticos byte a byte |
| Retomada repetida / corrupção / 2 retomadas concorrentes | 0 etapas · 3/3 refeitas · 0 sobreposições |

Com o caos extremo (1 morte a cada ~1,3 s) refez-se 11,5 s para 44,3 s de trabalho útil. Com reinícios
de hora em hora, o custo esperado é ≤ 1 etapa + ~0,2 s por reinício.

**B. Fila (20 frentes × 4 pedidos, 20 % de pedidos idênticos, 3 frentes aguardando humano)**

| | Fila | Informal (1 processo por frente + lock) |
|---|---|---|
| Makespan (partida a frio 1,5 s) | **30,9 s** | 69,6 s → razão **0,44** |
| Vazão | 2,59 pedidos/s | 1,15 pedidos/s |
| Renders reais / partidas a frio | 64 / 1 | 80 / 20 |
| Onde o tempo vai | 1,7 s partida · 28,9 s render · 0,4 s fila/PNG | 30,0 s partidas · 38,2 s render · 1,4 s resto |
| Espera p95: humano / normal | 6,3 s / 30,9 s | 13,9 s / 67,6 s |
| Makespan com partida a frio de 0,3 s (informativo) | 31,9 s | 48,4 s → razão 0,66 |

O ganho tem duas fontes que somam: motor reaproveitado (~28 s, depende do custo real de partida do
Godot no projeto — meça-o) e dedup (16 renders evitados, ~7 s). Inundação: 40 pedidos de prioridade
alta de uma frente não seguraram 19 pedidos de prioridade baixa (último concluído aos 14,4 s; a
inundadora chegou a 60 % aos 24,9 s). Cancelamento: 0 de 12 cancelados/obsoletos renderizados.

**C. Pacote de comparação (com o STUB; 24 tentativas por tamanho e categoria)**

| Diâmetro nominal (px) | 1 | 2 | 3 | 4 | 5 | 6 | 8 | 10 | 12 | 16 |
|---|---|---|---|---|---|---|---|---|---|---|
| Borda de silhueta | 0/22 | 0/24 | 5/24 | 23/24 | 23/24 | 24/24 | 24/24 | 22/24 | 24/24 | 24/24 |
| Pele sobre pele | 0/24 | 0/24 | 12/24 | 23/24 | 24/24 | 24/24 | 23/24 | 23/24 | 21/24 | 23/23 |

- **Falso positivo em pares idênticos: 0 em 40 pares** (5 poses × 4 vistas × 2 elevações).
- **Menor defeito confiável (≥ 95 %), pela regra escrita: 12 px na borda e 16 px na pele → meta de 6 px
  REPROVADA.** As falhas ≥ 8 px são todas defeitos quase todo ocultos ou enterrados (pegada visível de
  1–16 px), ou seja, o critério mede tamanho nominal e não visível (registrado em ACCEPTANCE.md).
  Informativo: considerando só defeitos com ≥ 25 % (borda) / 50 % (pele) da área visível, o pacote
  entrega a partir de **4 px** nas duas categorias. Com 1–2 px nada passa da regra de visibilidade
  (pico < 0,05), que é o comportamento pré-registrado; 3 px fica na zona de transição (21–50 %).
- Zero regiões espúrias fora do defeito em 477 tentativas válidas.
- Informativo (jitter de câmera, não é par idêntico): deslocamento de 0,25 px gera discrepância visível
  em 4/20 pares com alinhamento (14/20 sem); 0,5 px gera em 20/20 mesmo alinhando — a interpolação
  linear do stub borra bordas. A fila garante câmera idêntica, mas um motor com TAA/jitter quebraria isso.

## Fontes pesquisadas (e o que usei de cada uma)

Checkpoint e retomada
- [Never Lose a Training Run Again — checkpoint & resume playbook](https://dev.to/tanay_joshi_04/never-lose-a-training-run-again-a-checkpoint-and-resume-playbook-for-ephemeral-gpus-2m1j): temp + rename atômico, marcador de conclusão por último, retomar = continuar.
- [open-multi-agent: Checkpoint & Resume](https://raw.githubusercontent.com/JackChen-me/open-multi-agent/master/docs/checkpoint.md): temp → fsync → rename para não ler arquivo pela metade nem após queda de energia.
- [Crash-Consistent Checkpointing (arXiv 2511.18323)](https://arxiv.org/html/2511.18323v1): rename sozinho não garante durabilidade; fsync do arquivo **e do diretório** (adotado).
- [Google Cloud Run — job retries](https://docs.cloud.google.com/run/docs/jobs-retries): jobs idempotentes + checkpoint para retomar de onde parou.
- [Bazel remote caching](https://bazel.build/remote/caching), [jmmv: Bazel remote caching](https://jmmv.dev/2025/09/bazel-remote-caching.html): action cache por hash das entradas + CAS de saídas; staleness por conteúdo, não por timestamp (base da chave de etapa e do dedup da fila).

Fila de render
- [Deadline 10.4 — Job Scheduling](https://docs.thinkboxsoftware.com/products/deadline/10.4/1_User%20Manual/manual/job-scheduling.html): escore ponderado (prioridade, tempo de submissão, tarefas em render) → modelo do escore.
- [NERSC — scheduling, priority and aging](https://docs.nersc.gov/jobs/scheduling/) e [Aging (Wikipedia)](https://en.wikipedia.org/wiki/Aging_(scheduling)): aging contra inanição.
- [AWS Deadline Cloud — scheduling modes](https://aws.amazon.com/about-aws/whats-new/2026/04/deadline-cloud-job-scheduling): armadilha de "maior prioridade e mais antigo primeiro" atrasar feedback dos outros → termo de justiça por frente.
- [Thinkbox forum — rare resources](https://forums.thinkboxsoftware.com/t/job-scheduling-of-rare-resources/10056): jobs de alta prioridade monopolizando a fazenda.

Godot headless
- [Godot 4 --headless usa servidor de render Dummy](https://ask.godotengine.org/150510/godot-headless-not-same-godot-window-cant-render-the-backend): **armadilha principal** — `--headless` não gera imagem; o servidor Godot precisa de display (Xvfb) e renderer real.
- [Godot command line](https://docs.godotengine.org/zh_CN/stable/tutorials/editor/command_line_tutorial.html), [Creating movies](https://docs.godotengine.org/en/4.7/tutorials/animation/creating_movies.html).
- [Parallel AI agents on one Godot project](https://ziva.sh/blogs/parallel-ai-agents-godot): cada cópia reimporta (.godot não versionado); copiar cache de import.
- [Godot 4.7 crashes when reimporting a lot of files](https://forum.godotengine.org/t/godot-4-7-crashes-when-its-reimporting-a-lot-of-files/141845): `import/use_multiple_threads=false` como contorno.

Comparação visual
- [pixelmatch](https://GitHub.com/mapbox/pixelmatch) e [algoritmo](https://camoa.github.io/dev-guides/testing/visual-regression/pixelmatch/pixelmatch-algorithm/): detecção de anti-aliasing; ruído espalhado não se concentra numa janela local, defeito real sim (coerente com `max_local`).
- [Pixelmatch tuning recipes](https://camoa.github.io/dev-guides/testing/visual-regression/pixelmatch/pixelmatch-tuning-recipes/), [Your Visual Regression Suite Is Mostly Testing Anti-Aliasing](https://dzone.com/articles/visual-regression-anti-aliasing), [Delta-QA: false positives](https://dev.to/delta-qa/reduce-false-positives-in-visual-testing-the-problem-nobody-really-solves-1958): falso positivo é o problema dominante → exigência de ambiente/câmera idênticos e teste de pares idênticos.

## Limites conhecidos

- **Godot não testado.** `render_server.gd`/`godot_bridge.py` foram escritos contra a API 4.x mas nunca
  executados. Em Linux sem monitor precisam de `xvfb-run` (ou Vulkan via lavapipe); `--headless` não serve.
  A ponte reenvia a cena como primitivas; num projeto real o servidor carregaria a `.tscn` e a pose.
- **Partida a frio simulada.** A razão 0,44 vale para 1,5 s de partida; meça a partida real do motor no projeto.
- **Comparador é stub.** Os limites conhecidos do comparador real (espinho pele-sobre-pele < ~8 px rotulado
  "outros", direção vazia perto de −6 % de volume, volume interno lido como "sombreamento" sem passe de ID)
  **não foram medidos** contra ele. A calibração está pronta para isso: troque `comparator` no manifesto.
- **Melhoria proposta (passe de ID) sem evidência válida:** a fila já devolve `.id.png` de graça e o adaptador
  o repassa; mas no manequim cada defeito é uma primitiva com ID próprio, então a "melhora" medida é trivial
  e foi descartada. Medir de verdade exige defeitos na mesma malha.
- **Watchdog do motor:** se o motor travar sem morrer, `readline()` bloqueia a fila. Falta timeout por pedido
  (thread leitora ou `select`) com kill + retry.
- **Daemon da fila sem teste de caos próprio.** O spool é persistente e o resultado é atômico, então um
  daemon morto e reiniciado re-renderiza só o pedido em curso; isso não foi medido.
- Spool por varredura de diretório a cada 10 ms (sem inotify): ok para centenas de pedidos, não para dezenas de milhares.
- O lock do projeto é `flock` local; não protege disco de rede (NFS) nem máquinas diferentes.

## O que NÃO foi resolvido

- Validação no Godot 4.7.2 real (render, lock de import, tempo de partida, determinismo de bytes do PNG).
- Calibração com o comparador validado e com defeitos do tipo "espinho" na mesma malha.
- A meta C2 (≤ 6 px de diâmetro nominal na borda) — reprovada como escrita.
- Integração automática: hoje as frentes chamam `renderq.client` e `compare.package` explicitamente; não há
  um orquestrador que encadeie "etapa do checkpoint → pedido na fila → pacote → veredito".
- Interface humana para preencher o veredito (hoje é JSON editado; `verdict.validate` impede veredito incoerente).

## Portar para outro projeto

Copie a pasta do módulo que quiser; cada uma é independente. `checkpoint/` e `renderq/` usam só a biblioteca
padrão do Python; `compare/` precisa de numpy, OpenCV e Pillow. O acoplamento é só `docs/FORMATS.md`.
A função de escrita atômica está duplicada de propósito em cada módulo (10 linhas) para não criar dependência.
