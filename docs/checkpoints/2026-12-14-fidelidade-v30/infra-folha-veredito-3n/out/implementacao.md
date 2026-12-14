# Implementação 3n — preparo offline (sem janela, sem julgamento visual)

Etapa manual, sem julgamento visual: nada foi renderizado nem olhado nesta
frente; nenhum julgamento visual é marcado.

Snapshot único da 01 (`out/snapshot_guarda.json`, 2026-12-14 16:39:06 BRT,
unix 1797277146): 5 Godot vivos (5 cwds únicos na amostra: boca-blow-v18,
nadegas-domo-entradas-v1, peca-pelve-v16, perna-titjob-aplicacao-v5,
saia-v7), loadavg 27,34/16,76/13,77 em 4 CPUs, dois eixos lidos no mesmo
instante. Critério congelado exige **0 Godot e** load1 ≤ ncpu → janela
exclusiva **não livre**: os dois eixos fecham (5 Godot vivos; load1
27,34 > 4). Vs 3m (16:33:24 BRT, 4 Godot, loadavg 12,64/16,00/13,35): em
~5,7 min os dois eixos pioraram (Godot 4→5, load1 12,64→27,34) — quarta
configuração seguida sem janela (3k: os dois fechando; 3l: só Godot; 3m:
os dois; 3n: os dois, mais fechados), e o conjunto trocou (saíram
nadegas-costura-v17 e pelve-v15; entraram nadegas-domo-entradas-v1,
perna-titjob-aplicacao-v5 e saia-v7 de volta; ficaram boca-blow-v18 e
peca-pelve-v16). Nem tendência de um eixo nem contagem menor liberam: só
os dois eixos no mesmo instante.
Decisão executada: não rodar os 180 jobs C2 nem o passe de ID, sem polling
esperando janela, sem competir com as prioritárias (perna bugada titjob,
braços, mãos, rosto, círculo preto barriga titjob). Peito H16
perfeito/fechado (Lucas 2026-12-14 13:08) não iterado; cap/bico tL
rejeitado (13:29) fora — voltar ao anterior; vestido ok. Não é 0.2; sem
integração/commit/push/fetch/clone; protegidos, frentes vivas e
`proj-hibana` intocados.

Nenhum executor novo e nenhum fork/cópia de biblioteca: o executor guardado
da 3d (`../infra-folha-veredito-id-3d-2026-12-14/executor/executar_c2_guardado.py`,
sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`
conferido na 01) é reusado como está; biblioteca checkpoint única via
PYTHONPATH, kit v3 plan/run. Scripts herdados da 3m foram conferidos por
hash integral na 01 e **não executados** — o método foi adaptado em scripts
próprios da 3n (reutilização registrada em `out/fontes.json`). Desenho C2
pré-registrado 3c e critérios (larguras 2/2,828/4 × categoria × d_vis,
n=30/estrato, herdado ≥29/30, forte90 30/30, top-5 peak `max_local`>0,04,
bbox ±2px) intocados; nenhum critério mudou nesta frente.

Trabalho offline desta frente: base 3m conferida por hash integral +
manifesto íntegro arquivo a arquivo 21/21 (01), auditoria de adoção delta
vs 3m somente leitura (03), testes determinísticos de recusa/liberação por
injeção + stub isolado sem evidência (04). Novo na 3n: recusa do passe de
ID **só por Godot** (Godot injetado, load1 0,5) — com isso os dois
comandos (C2 e passe de ID) têm os dois eixos provados isolados por
injeção, sem depender da configuração do snapshot do dia. A recusa é
provada por injeção, nunca por invocação desguardada — se a janela abrisse
entre snapshot e teste, a invocação real rodaria o confirmatório
competindo com as prioritárias. Liberação simulada só libera o checklist
do passe de ID (não renderiza, não é passe feito). Nenhuma evidência
confirmatória foi criada; trabalho offline não é evolução visual.
