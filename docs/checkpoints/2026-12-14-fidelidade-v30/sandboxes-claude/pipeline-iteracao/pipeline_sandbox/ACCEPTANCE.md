# Critérios de aceite — escritos ANTES de rodar qualquer teste

Data de escrita: 2026-12-14 (antes da primeira execução de `tests/`).
Regra: nenhum critério é afrouxado depois de rodar. Se um critério se revelar mal
especificado, isso é registrado na seção "Registro de problemas de especificação"
no fim deste arquivo e no README — o critério original continua valendo para o veredito.

Ambiente declarado: container Linux, 2 vCPU, sem GPU, **sem Godot instalado** e sem rede
para instalá-lo. Todas as medições usam o motor sintético (`engine/engine_sim.py`), que
renderiza de verdade em CPU mas tem custo de partida a frio **simulado** (parâmetro
`--cold-start`, padrão 1,5 s, representando abertura do projeto + verificação de import/cache).
Os números de vazão dependem desse parâmetro; por isso a fila é medida também com 0,3 s
(informativo, sem critério).

## A. Checkpoint e recuperação (teste de caos, 60 s contínuos desde o início)

Carga: 6 frentes × 8 etapas determinísticas (cada etapa renderiza/processa de verdade,
~0,3–0,8 s). Supervisor mata o processo trabalhador com SIGKILL em instantes aleatórios
(intervalo uniforme 0,3–2,5 s após cada (re)início) durante 60 s contínuos e reinicia na hora.
Depois dos 60 s, o trabalhador roda sem mortes até concluir.

| ID | Critério | Limite |
|----|----------|--------|
| A1 | Trabalho perdido por morte (tempo de etapa em andamento descartado) | máx ≤ duração da etapa mais longa medida × 1,10 (≤ 1 etapa) |
| A2a | Tempo de varredura + plano de retomada ao subir (6 frentes) | p95 ≤ 0,5 s |
| A2b | Tempo para voltar ao ponto em que estava (nº de etapas concluídas antes da morte) | p95 ≤ (etapa mais longa + 1,0 s) |
| A3 | Saídas finais idênticas (sha256) a uma execução de referência sem mortes | 100 % das frentes, 100 % dos arquivos |
| A4 | Retomada executada de novo sobre frentes concluídas | 0 etapas executadas |
| A5 | Arquivo de saída corrompido/truncado após o registro | 100 % detectado e refeito |
| A6 | Mortes que caíram durante a própria retomada (varredura/plano/1ª etapa) | ≥ 1 ocorrência e todas recuperadas |
| A7 | Duas retomadas concorrentes sobre a mesma frente | nunca executam a mesma etapa ao mesmo tempo (0 sobreposições) |

## B. Fila de render

Carga sintética: 20 frentes simultâneas, 4 pedidos cada (80 pedidos), ~20 % dos pedidos
idênticos entre frentes (renders de referência compartilhados), 3 frentes marcadas
"aguardando julgamento humano". Comparação: fila informal = cada frente abre seu próprio
processo do motor e disputa o lock do projeto (flock), renderiza seus pedidos e sai.

| ID | Critério | Limite |
|----|----------|--------|
| B1 | Processos do motor segurando o lock do projeto ao mesmo tempo | 0 sobreposições |
| B2 | Espera em fila p95 dos pedidos "aguardando humano" | ≤ 25 % da espera p95 dos pedidos normais |
| B3 | Anti-inanição: cenário de inundação (1 frente com 40 pedidos de prioridade alta + 19 frentes com 1 pedido de prioridade baixa) | todo pedido de prioridade baixa concluído antes de a frente inundadora concluir 60 % dos seus |
| B4 | Cancelamento: pedidos cancelados antes de serem escolhidos | 0 renderizados; todos os demais concluídos; fila não para |
| B5 | Deduplicação: pedidos idênticos | renderizados exatamente 1 vez; mesmo hash devolvido a todos |
| B6 | Makespan fila / makespan informal (cold start 1,5 s, janela exclusiva) | ≤ 0,60 |
| B7 | Métricas por pedido (tempo de fila, de render, hash) e relatório de onde o tempo vai | presentes para 100 % dos pedidos |

## C. Pacote de comparação visual

Comparador: o comparador real NÃO foi fornecido; o pacote usa `compare/comparator_stub.py`,
que implementa a interface descrita e as regras declaradas (max_local 5×5, visibilidade
≥0,05 / limiar 0,04–0,05, silhueta/volume, alinhamento subpixel, supressão de secundário
sem apagar defeito). Todos os números de C são do pacote com o STUB.

| ID | Critério | Limite |
|----|----------|--------|
| C1 | Falso positivo em pares idênticos (todas vistas × poses, ≥ 40 pares) | 0 discrepâncias "visível" ou "limiar" |
| C2 | Menor defeito entregue de forma confiável (detecção ≥ 95 % em ≥ 20 tentativas por tamanho), relatado separado para borda de silhueta e pele-sobre-pele | relatar; meta declarada: ≤ 6 px de diâmetro em render 256 px na borda de silhueta |
| C3 | "Entregue" = comparador marca região sobreposta ao defeito com rótulo visível, ela está entre as 5 primeiras do relatório da vista E há recorte ampliado dela na folha | definição usada em C2 |
| C4 | Vistas sem equivalente direto na referência | 100 % declaradas explicitamente na folha e no relatório |
| C5 | Escala consistente: todas as células da grade com o mesmo fator inteiro | 100 % |
| C6 | Veredito: valida contra o esquema; a frente seguinte lê e pula vistas aprovadas cujos hashes não mudaram | teste passa |

## Registro de problemas de especificação
(preenchido durante/depois dos testes, sem alterar os critérios acima)

1. **A6 — métrica do teste divergia do texto do critério (corrigido no código do teste, não no critério).**
   Na 1ª execução o script contava só mortes *antes* da 1ª etapa; o critério escrito diz
   "varredura/plano/1ª etapa". O cálculo foi alinhado ao texto antes da 2ª execução.
   Observação: com o intervalo de morte fixado em 0,3–2,5 s e subida de ~0,18 s, mortes
   durante a varredura em si (≈2 ms) são raríssimas; as 12 ocorrências caíram na 1ª etapa retomada.
2. **C2 — "tamanho do defeito" mal especificado.** O critério usa o diâmetro NOMINAL da esfera
   injetada. Em ~2 % das tentativas o defeito ficou quase todo oculto por outro membro ou enterrado
   em outra cápsula (pegada visível de 1–16 px para um defeito nominal de 10–12 px), e o pacote
   corretamente não viu nada visível. Isso faz o d_min oficial subir para 12 px (borda) e 16 px (pele)
   e reprova a meta de ≤ 6 px. O veredito oficial de C2 continua REPROVADO. Uma análise
   suplementar por pegada visível (≥ 25 %/50 % do disco nominal) está no relatório, marcada como
   informativa; ela não substitui o critério. Próxima rodada deveria definir o tamanho pelo que é
   visível na vista (passe de ID), escrito antes de rodar.
3. **C — melhoria "passe de ID" não foi medida de forma válida.** No manequim sintético o defeito é
   uma primitiva separada com ID próprio, então o ID resolve o rótulo trivialmente (100 % "volume_interno").
   Num personagem real o calombo está na mesma malha e teria o mesmo ID. Resultado descartado como evidência.

## Veredito por critério (execução final; execuções anteriores que falharam estão em results/*_execucao1_*.json)

| ID | Resultado | Medido | Limite |
|----|-----------|--------|--------|
| A1 | APROVADO | perda máx. 0,516 s/morte | ≤ 0,664 s (1,1 × etapa máx. 0,604 s) |
| A2a | APROVADO | varredura+plano p95 3,2 ms | ≤ 0,5 s |
| A2b | APROVADO | volta ao ponto p95 0,93 s (máx. 2,09 s com mortes seguidas) | p95 ≤ 1,60 s |
| A3 | APROVADO (2ª exec.) | 2/2 ciclos idênticos à referência | 100 % |
| A4 | APROVADO | 0 etapas | 0 |
| A5 | APROVADO | 3/3 corrompidos refeitos, saída idêntica | 100 % |
| A6 | APROVADO | 12 mortes na retomada, todas recuperadas | ≥ 1 |
| A7 | APROVADO | 0 sobreposições, 0 duplicatas | 0 |
| B1 | APROVADO | 0 sobreposições de lock (fila e informal) | 0 |
| B2 | APROVADO | humano p95 6,3 s vs normal 30,9 s (20 %) | ≤ 25 % |
| B3 | APROVADO | último pedido baixo aos 14,4 s; inundadora a 60 % aos 24,9 s | antes dos 60 % |
| B4 | APROVADO (2ª exec.) | 0 de 12 cancelados/obsoletos renderizados; 12/12 demais concluídos | 0 / 100 % |
| B5 | APROVADO | 4 chaves, 20 pedidos, 1 render por chave, hash único; ressubmissão = cache | 1 render/chave |
| B6 | APROVADO | 0,444 (30,9 s vs 69,6 s) | ≤ 0,60 |
| B7 | APROVADO | 80/80 com fila, render, hash | 100 % |
| C1 | APROVADO | 40 pares, 0 discrepâncias | 0 |
| C2 | REPROVADO (meta) | d_min nominal: borda 12 px, pele 16 px | meta borda ≤ 6 px |
| C4 | APROVADO | 2/2 vistas sem referência declaradas | 100 % |
| C5 | APROVADO | escala única ×1 | 1 fator |
| C6 | APROVADO | 2 vistas herdadas sem reauditar; mudança de hash força revisão | teste passa |
