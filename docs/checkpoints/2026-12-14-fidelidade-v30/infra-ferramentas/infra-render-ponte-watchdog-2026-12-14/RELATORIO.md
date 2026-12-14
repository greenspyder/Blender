# Infraestrutura 2 — ponte corrigida + watchdog + instrumento de partida (2026-12-14)

Decisão Lucas 2026-12-14 12:51, ROSE/Hibana 0.0.10. Base:
`claude-sandbox/pipeline-iteracao/RELATORIO_VERIFICACAO.md`
(sha256 `a5bd2c0345902c472313355b16b3781805aea81fa08a2a317053556a2305d70b`),
ponte corrigida de referência `godot_bridge_fix.py`
(sha256 `2905994eee3385b5f80d94aa381cc8d406390673d189596b7b316dc86d2dbce9`),
original intocado `pipeline_sandbox/engine/godot_bridge.py`
(sha256 `66e300275fde6da06f85bd2fc0646881a5e6c3309ead3f70ab0d01c6238a4bf6`).

**Estado: protótipo/checkpoint. A fila NÃO é declarada único caminho de render.**
Falta a medição real em janela exclusiva (não houve janela — ver abaixo) e o
runtime do servidor de cena real. Sem commit/push/integração; `proj-hibana`
não tocada.

## O que foi construído (scratch novo, checkpoint desde o nascimento)

`front.json` + `checkpoint.json` criados antes de qualquer código; etapas
executadas/retomáveis por `executar_etapas.py` (checkpoint verificado do
pipeline_sandbox: hash confere ou refaz; `DONE` por último).

- **`ponte.py`** — ponte adotável. Correções da verificação generalizadas:
  stdout/stderr do motor nunca herdados (arquivo de log, superconjunto do
  DEVNULL — banner não polui o JSON e continua depurável);
  `sock.settimeout(io_timeout=120)` após conectar (o timeout de conexão de 1 s
  não mata mais leitura lenta); Xvfb obrigatório, `--headless` impossível por
  construção; um Godot/projeto via flock fora do projeto (não suja a árvore) +
  varredura `/proc` que recusa subir se já houver Godot estrangeiro no mesmo
  `--path` (nunca mata o estrangeiro); identidade própria
  (pid+pgid+start_ticks+marker único na cmdline) conferida antes de qualquer
  sinal; kill só no próprio grupo (`start_new_session`), sem pkill amplo.
  Achado dos testes: processo morto vira zumbi e `/proc/<pid>` persiste —
  a espera de morte trata estado `Z` como morto (SIGTERM resolveu em 0,089 s
  depois disso; antes escalava a SIGKILL esperando um cadáver).
- **`watchdog.py`** — timeout por render → kill do próprio grupo → restart →
  retry do mesmo pedido (idempotente: PNG via tmp+rename), backoff, heartbeat
  ping após ociosidade, circuit breaker após falhas seguidas, eventos JSON.
  Fecha o buraco "motor travado sem morrer bloqueia a fila" (modo --headless).
- **`fila.py`** — dedup/prioridade humana preservados do `renderq` verificado
  (score = prioridade + 100·aguardando-humano + 5·espera − 15·recentes).
  Mudanças declaradas: executor é o watchdog; chave de dedup inclui sha256 do
  GLB real (cacheado por mtime+tamanho) + pose + câmera + resolução + hide;
  coalescência/cache só em sucesso. Hide normativo validado no cliente e no
  servidor: só `dress_001*`/`panties_001*`, `body_010*` recusado.
- **`servidor/`** — projeto Godot mínimo + `render_server.gd` de cena real
  (não primitivas): carrega GLB por caminho absoluto via `GLTFDocument`
  (fora de `res://`, sem copiar asset nem tocar `proj-hibana`), cache
  PackedScene por (caminho, mtime, tamanho), instância nova por render,
  pose por animação+tempo ou `bone_rotations`, hide normativo com trava dura
  em `body_010*`, câmera perspectiva (posição/alvo/fov) ou órbita
  (yaw/elev/dist, ortho opcional), 2 quadros (assenta + captura), PNG atômico,
  resposta com `hidden_nodes`/`mesh_count`/`load_s`/`render_s` p/ auditoria.
- **`medir_partida.py`** — instrumento da partida real com trava de
  exclusividade: qualquer Godot estrangeiro em `/proc` ou load1 ≥ 2 ⇒ não
  mede, grava `medido:false` com evidência e sai rc=3; `--force` rotula
  `contaminado:true`; projeto fora de `~/workspace/scratch/` é recusado
  (cópia/clone, nunca a árvore protegida). Mede spawn→ready, 1º render e
  renders quentes, mediana/mín/máx, quit e resíduo de processo próprio.

## Validação (sem Godot — não competir com as frentes de corpo)

`testes.py`: **12/12 OK** com motor falso de mesmo protocolo
(`resultados/testes_unitarios.json`): banner não polui + leitura lenta de
2,5 s sobrevive (o bug de 1 s); travamento sem morrer → timeout 2 s, kill
SIGTERM do próprio grupo, restart, retry acerta na 2ª tentativa; processo
alheio com identidade errada recusado e vivo depois; prioridade humana
primeiro; dedup coalesceu 1 de 2 idênticos; cache hit sem render;
hide `body_010` proibido; servidor de cena real conferido estaticamente;
varredura `/proc` só leitura (12 Godot estrangeiros vivos durante os testes).

**Não provado aqui, declarado:** runtime do `render_server.gd` com GLB/pose
reais, partida do projeto real, e qualquer validação visual. Nenhum print foi
produzido nesta frente — logo, sem validação sem roupa, sem V30 lado a lado,
sem portão `max_local` a aplicar; Lucas/PC/S25 seguem portão final quando
houver print. Print isolado não bastaria de qualquer forma.

## Partida real: NÃO MEDIDA (sem janela exclusiva)

Durante toda a frente havia 12–13 Godot de frentes de corpo renderizando
(barriga, boca, cabelo, titjob, peça-pelve, corpo-unificado, saia/panties,
braços, fluido, pelve…) com loadavg até 38 em 4 núcleos. Medir competiria
com entregas aguardadas e o número não valeria — o instrumento recusou
(rc=3, evidência em `resultados/partida.json`). Único número existente
continua o da verificação: projeto mínimo Xvfb ready 15,4/28,7 s sob
contenção; projeto real segue sem número. Não inventado.

## Próximo passo (janela exclusiva, ~minutos)

1. Copiar o projeto real p/ scratch (ou apontar p/ cópia já existente).
2. `python3 medir_partida.py --project ~/workspace/scratch/<copia> --render-json pedido_exemplo.json --repeticoes 3`
   (ajustar `glb_path`/pose/câmera do pedido; hide padrão já é o normativo).
3. Com partida + 1º render + quente medidos e um render real sem roupa
   conferido (V30 lado a lado na mesma pose ou "sem equivalente direto"
   declarado), aí sim decidir ligar a fila como caminho único.

## Retomada

`python3 executar_etapas.py` — pula etapas com hash íntegro, refaz o resto.
Hashes de tudo em `manifesto.json`; estado em `checkpoint.json`/`DONE`.
