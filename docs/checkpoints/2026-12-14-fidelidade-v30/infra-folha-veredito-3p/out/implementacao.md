# Implementação 3p — preparo offline (sem janela, sem julgamento visual)

Etapa manual, sem julgamento visual: nada foi renderizado nem olhado nesta
frente; nenhum julgamento visual é marcado.

Snapshot único da 01 (`out/snapshot_guarda.json`, 2026-12-14 16:48:49 BRT,
unix 1797277729): 4 Godot vivos (4 cwds únicos na amostra: boca-blow-v19,
nadegas-domo-entradas-v1, peca-pelve-v16, perna-titjob-aplicacao-v5),
loadavg 20,72/17,09/14,86 em 4 CPUs, dois eixos lidos no mesmo instante.
Critério congelado exige **0 Godot e** load1 ≤ ncpu → janela exclusiva
**não livre**: os dois eixos fecham (4 Godot vivos; load1 20,72 > 4). Vs 3o
(16:42:40 BRT, 7 Godot, loadavg 10,67/16,53/14,54): em ~6,2 min o Godot
caiu (7→4) mas o load1 quase dobrou (10,67→20,72) — os eixos andaram em
sentidos opostos de novo, invertidos em relação à rodada anterior, e
nenhum liberou. Sexta configuração seguida sem janela (3k: os dois
fechando; 3l: só Godot; 3m: os dois; 3n: os dois mais fechados; 3o: os
dois, load aliviando e Godot subindo; 3p: os dois, Godot caindo e load
subindo), e o conjunto trocou de novo (boca-blow-v18→v19; saíram
nadegas-costura-v17, perna-titjob-v5 e saia-v7). Nem queda de Godot nem
queda de load liberam: só os dois eixos no mesmo instante.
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
PYTHONPATH, kit v3 plan/run. Scripts herdados da 3o foram conferidos por
hash integral na 01 e **não executados** — o método foi adaptado em scripts
próprios da 3p (reutilização registrada em `out/fontes.json`). Desenho C2
pré-registrado 3c e critérios (larguras 2/2,828/4 × categoria × d_vis,
n=30/estrato, herdado ≥29/30, forte90 30/30, top-5 peak `max_local`>0,04,
bbox ±2px) intocados; nenhum critério mudou nesta frente. A matriz de
recusa já estava completa na 3n (C2 e passe de ID, só-por-Godot e
só-por-load, exit 3 sem criar saída) — a 3p não inventa eixo novo; o ganho
possível era a janela, e sem ela resta auditoria delta + re-prova
determinística da guarda com os valores reais do snapshot do dia.

Trabalho offline desta frente: base 3o conferida por hash integral +
manifesto íntegro arquivo a arquivo 21/21 (01), auditoria de adoção delta
vs 3o somente leitura (03), testes determinísticos de recusa/liberação por
injeção + stub isolado sem evidência (04). A recusa é provada por injeção,
nunca por invocação desguardada — se a janela abrisse entre snapshot e
teste, a invocação real rodaria o confirmatório competindo com as
prioritárias. Liberação simulada só libera o checklist do passe de ID (não
renderiza, não é passe feito). Nenhuma evidência confirmatória foi criada;
trabalho offline não é evolução visual.
