# Verificação do sandbox de infraestrutura de iteração visual (aqui, 2026-12-14)

Upload: `~/workspace/user/files/pipeline_sandbox_23_2c59.zip` → extraído em
`~/workspace/claude-sandbox/pipeline-iteracao/pipeline_sandbox/` (upload intacto).
README, ACCEPTANCE.md e results/ do autor lidos antes de concluir.
Sem commit/push/integração.

## Ambiente e contaminação (declarada)

- A VM **reiniciou no meio da verificação** (o gargalo nº 1, ao vivo): perdi o venv em /tmp
  e o teste de caos em andamento; recriei em disco persistente e retomei.
- Contenção extrema das outras frentes durante toda a janela: loadavg oscilando 3–38
  (início do caos 14,6; fim 3,4/15,4/14,5). Etapa do caos: mediana **10,2 s** aqui contra
  0,50 s no autor (~20×); render sintético da fila: mediana **14,6 s** contra ~0,45 s (~30×).
  **Nenhum número de tempo daqui é comparável ao do autor**; o que se verifica aqui é
  correção funcional e veredito por critério sob contenção.
- OpenCV não existia no sistema; venv local com numpy 1.26.4 + opencv-headless 4.10
  (scipy 1.11.4 do sistema). Uma instalação anterior subiu o numpy do usuário e foi revertida.

## A. Checkpoint/recuperação — teste de caos rodado aqui

44 mortes SIGKILL, 1 ciclo completo (o autor fez 2; aqui o ciclo levou 747 s sob contenção).

| ID | Aqui | Autor | Nota |
|----|------|-------|------|
| A1 perda ≤1 etapa | APROVADO (perda máx. medida 0,0 s) | APROVADO 0,52 s | com etapas de ~10 s e mortes a cada 0,3–2,5 s, quase toda morte caiu antes de concluir etapa |
| A2a varredura+plano p95 ≤0,5 s | APROVADO 14,6 ms | APROVADO 3,2 ms | |
| A2b voltar ao ponto p95 ≤ etapa máx+1 s | **REPROVADO** p95 59,2 s (limite 21,4 s) | APROVADO 0,93 s | reprovação por contenção: voltar exige reexecutar etapa de ~10–20 s disputando CPU; não é defeito do mecanismo, é o critério medindo a máquina |
| A3 saídas idênticas à referência | APROVADO 1/1 ciclo byte a byte | APROVADO 2/2 | o resultado que importa |
| A4 retomada repetida | APROVADO 0 etapas | APROVADO | |
| A5 corrupção detectada/refeita | APROVADO 3/3 | APROVADO | |
| A6 mortes durante retomada | APROVADO 44 ocorrências, todas recuperadas | APROVADO 12 | |
| A7 retomadas concorrentes | APROVADO 0 sobreposições | APROVADO | |

Veredito A: mecanismo **correto e transferível**. O único reprovação é A2b sob contenção
extrema; em janela exclusiva o autor mediu 0,93 s. Checkpoint atômico + chave por hash +
flock é exatamente o que falta às frentes quando a VM reinicia.

## B. Fila de render — sintético parcial + Godot real

Bench completo (20×4 + informal + inundação + cancelamento) **não terminou aqui**: a 30×
de lentidão levaria horas; interrompi após 52/80 resultados da primeira carga e analisei as
métricas parciais: 52 ok, **16 coalescidos** (dedup funcionando), 36 chaves únicas com
**hash único por chave** (B5 parcial), métricas presentes (B7 parcial), pedidos
"aguardando humano" atendidos primeiro (esperas 8–181 s crescentes na ordem). B2/B3/B4/B6
**não verificados aqui** — valem os números do autor (razão 0,44 com partida simulada de
1,5 s; 0,66 com 0,3 s) até uma janela exclusiva.

### Godot real 4.7.2 — o servidor nunca tinha rodado; rodou aqui

- **Armadilha `--headless` confirmada**: o servidor sobe e escuta em 2,3 s, mas o pedido de
  render **nunca responde** (timeout de 60 s, nenhum PNG) — frame_post_draw não dispara no
  render Dummy. Xvfb é obrigatório, como o autor avisou.
- **Bug real na ponte** (`godot_bridge.py` como entregue): o stdout do Godot é herdado e
  polui o protocolo JSON da fila (a linha "ready" lida é o banner do motor), e o timeout de
  1 s do socket de conexão persiste e mata a primeira leitura lenta. Correção de 2 linhas
  (DEVNULL no stdout/stderr do Godot + `sock.settimeout(120)`), aplicada numa cópia
  (`godot_bridge_fix.py`), sem tocar o original.
- Com a correção: ready + 3 renders reais (frente/3-4/lado, 256 px, manequim de cápsulas
  legível no PNG), quit limpo, exit 0. `render_s` interno do servidor: 1,80 / 0,50 / 0,45 s.
- **Partida real medida** (projeto mínimo, sem assets): Xvfb ready em **15,4 s** e **28,7 s**
  em duas subidas sob contenção pesada; headless (inútil p/ render) 2,3 s. Ou seja: mesmo
  sem contenção, a partida real com Xvfb+llvmpipe é da ordem de segundos — **maior** que os
  1,5 s simulados. Isso joga a favor da fila (motor quente vale mais), mas o número do
  projeto real (com import/cache e GLBs) ainda precisa ser medido em janela exclusiva.
- Falta o watchdog: motor travado sem morrer bloqueia a fila (o autor declarou; o timeout
  do headless acima é exatamente esse modo de falha).

## C. Pacote de comparação com o comparador REAL

Liguei o refcompare-r4 (python_mirror) no lugar do stub via embrulho
(`comparador_real.py`): alfa derivado do fundo, rótulo único "outros" (sem passe de ID
semântico — o limite declarado). Duas fricções reais de interface: colisão de nome do
módulo `compare` com o pacote `compare/` do sandbox, e a chave `volume_delta_pct`
exigida pela folha que a interface documentada não listava. "Trocar uma linha do
manifesto" é otimista; são ~40 linhas de embrulho.

Calibração completa (480 tentativas × 2 pacotes) inviável aqui: cada comparação real leva
**6–14 s de parede** sob contenção. Subconjunto mínimo rodado:

- Pares idênticos frente/lado: **0 discrepâncias** (C1 parcial, 2/40 pares).
- Defeito 6 px borda: detectado, peak 0,091, tipo **"sombreamento"**.
- Defeito 6 px pele: detectado, peak 0,070, tipo "sombreamento".
- Defeito 12 px borda: **não detectado** neste caso (provável oclusão, o mesmo fenômeno
  que reprovou o C2 do autor).
- Defeito 12 px pele: detectado, peak 0,225, tipo "sombreamento".

Leitura: o comparador real detecta no tamanho da meta (6 px) nos dois casos testados, mas
**sem passe de ID tudo lê "sombreamento"** — confirma o limite conhecido. C2 continua
**reprovado como escrito** (diâmetro nominal); a correção é definir tamanho pela pegada
visível, como o próprio autor registrou. C4/C5/C6 (folha/veredito) não re-verificados aqui;
a folha do autor é legível e declara "sem equivalente" corretamente.

## O que transfere / o que não transfere

Transfere, em ordem de ganho:
1. **Checkpoint/recuperação** — ganho certo e imediato contra o reinício recorrente;
   stdlib puro, módulos independentes, verificado aqui sob caos real.
2. **Fila com motor quente + dedup + prioridade humana** — ganho provável e grande
   (partida real é cara), mas exige a correção da ponte, watchdog com timeout/kill/retry,
   e o servidor carregar cena/pose reais em vez de primitivas.
3. **Folha padronizada + veredito estruturado** — ganho incremental de padronização;
   o comparador já existia. Exige passe de ID semântico nos renders para o rótulo valer.

Não transfere / não provado:
- Tempos absolutos do autor (motor sintético, partida simulada) e qualquer tempo daqui
  (contenção 20–30×). B6 e A2b precisam de janela exclusiva.
- C2 como escrito (reprovado nos dois ambientes).
- Passe de ID do manequim (defeito é primitiva separada; na malha real é o mesmo ID).
- Orquestrador checkpoint→fila→pacote→veredito: não existe; adoção é por módulo.

## Plano de adoção (ordem de ganho)

1. Adotar `checkpoint/` já: frentes declaram etapas com hash; retomada automática pós-reinício.
2. Corrigir a ponte (2 linhas) + watchdog; medir partida do Godot no projeto real em
   janela exclusiva; só então ligar a fila como único caminho de render.
3. Padronizar a folha/veredito sobre o comparador real, com passe de ID nos renders;
   redefinir C2 por pegada visível antes de recalibrar.
4. Orquestrador por último, encadeando os três.
