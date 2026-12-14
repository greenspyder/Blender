# Implementação 3v — preparo offline (sem janela, sem julgamento visual)

Etapa manual, sem julgamento visual: nada foi renderizado nem olhado nesta
frente; nenhum julgamento visual é marcado.

Snapshot único da 01 (`out/snapshot_guarda.json`, 2026-12-14 17:25:40 BRT,
unix 1797279940): 3 Godot vivos (3 cwds únicos na amostra: boca-blow-v20,
peca-pelve-v17, pelve-v16), loadavg 4,69/9,78/10,30 em 4 CPUs, dois eixos
lidos no mesmo instante. Critério congelado exige **0 Godot e** load1 ≤ ncpu
→ janela exclusiva **não livre**: fecham os dois eixos (3 Godot; load1
4,69 > 4, por margem estreita). Vs 3u (17:12:46 BRT, 3 Godot, loadavg
19,76/12,84/11,50): 12 min 54 s depois o número de Godot é o mesmo, mas o
load1 desabou (19,76→4,69) e load5/load15 também caíram — a configuração
aliviou muito no eixo load e mesmo assim não abriu, porque o eixo Godot
continua fechado com 3 renders vivos. Décima segunda configuração seguida
sem janela (3k: os dois fechando; 3l: só Godot; 3m: os dois; 3n: os dois
mais fechados; 3o: os dois, load aliviando; 3p: os dois, Godot caindo e
load subindo; 3q: só Godot, load liberado; 3r: os dois, load rebotando;
3s: os dois, mesmo platô; 3t: os dois, Godot 3→2 no mesmo platô; 3u: os
dois, Godot 2→3 e load1 rebatando; 3v: os dois, Godot estável em 3 e load1
desabando para perto do teto). Decisão executada: não rodar os 180 jobs C2
nem o passe de ID, sem polling esperando janela, sem competir com as
prioritárias — especialmente nádegas urgente do Lucas (sem roupa,
`body_010` oculto, trás afastado + perfil ass/base/ride; exceção de
julgamento declarada, não altera o hide normativo). Peito H16
perfeito/fechado (Lucas 2026-12-14 13:08) não iterado; cap/bico tL rejeitado
(13:29) fora — voltar ao anterior; vestido ok. Não é 0.2; sem
integração/commit/push/fetch/clone; protegidos, frentes vivas e
`proj-hibana` intocados.

Nenhum executor novo e nenhum fork/cópia de biblioteca: o executor guardado
da 3d (`../infra-folha-veredito-id-3d-2026-12-14/executor/executar_c2_guardado.py`,
sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`
conferido na 01) é reusado como está; biblioteca checkpoint única via
PYTHONPATH, kit v3 plan/run. Scripts herdados da 3u foram conferidos por
hash integral na 01 e **não executados** — o método foi adaptado em scripts
próprios da 3v (reutilização registrada em `out/fontes.json`). Desenho C2
pré-registrado 3c e critérios (larguras 2/2,828/4 × categoria × d_vis,
n=30/estrato, herdado ≥29/30, forte90 30/30, top-5 peak `max_local`>0,04,
bbox ±2px) intocados; nenhum critério mudou nesta frente. A matriz de
recusa já estava completa na 3n (C2 e passe de ID, só-por-Godot e
só-por-load, exit 3 sem criar saída) — a 3v não inventa eixo novo; o ganho
possível era a janela, e sem ela resta auditoria delta + re-prova
determinística da guarda com os valores reais do snapshot do dia. Margem
estreita de load1 (4,69 vs teto 4) não é quase-janela: o critério é
conjunção, e 3 Godot vivos fecham sozinhos.

Trabalho offline desta frente: base 3u conferida por hash integral +
manifesto íntegro arquivo a arquivo 21/21 (01), auditoria de adoção delta
vs 3u somente leitura (03), testes determinísticos de recusa/liberação por
injeção + stub isolado sem evidência (04). A recusa é provada por injeção,
nunca por invocação desguardada — se a janela abrisse entre snapshot e
teste, a invocação real rodaria o confirmatório competindo com as
prioritárias. Liberação simulada só libera o checklist do passe de ID (não
renderiza, não é passe feito). Nenhuma evidência confirmatória foi criada;
trabalho offline não é evolução visual. Hide normativo somente
`dress_001*` + `panties_001*`, nunca `body_010*` — a exceção nádegas é só
para o julgamento urgente declarado pelo Lucas e não vira regra.
