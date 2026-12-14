# Implementação 3r — preparo offline (sem janela, sem julgamento visual)

Etapa manual, sem julgamento visual: nada foi renderizado nem olhado nesta
frente; nenhum julgamento visual é marcado.

Snapshot único da 01 (`out/snapshot_guarda.json`, 2026-12-14 16:54:42 BRT,
unix 1797278082): 3 Godot vivos (3 cwds únicos na amostra: boca-blow-v19,
nadegas-domo-entradas-v1, peca-pelve-v16 — os mesmos da 3q), loadavg
14,71/10,41/12,11 em 4 CPUs, dois eixos lidos no mesmo instante. Critério
congelado exige **0 Godot e** load1 ≤ ncpu → janela exclusiva **não livre**:
fecham os dois eixos (3 Godot; load1 14,71 > 4). Vs 3q (16:52:18 BRT,
3 Godot, loadavg 1,40/9,30/12,23): em 2 min 24 s o load1 voltou a subir
(1,40→14,71, ~10,5×) com os mesmos 3 renders prioritários vivos — o eixo
load liberado da 3q era só intervalo entre rajadas, como a 3q já declarava;
load baixo com render vivo não anuncia janela, e a leitura seguinte prova
o rebote. Oitava configuração seguida sem janela (3k: os dois fechando;
3l: só Godot; 3m: os dois; 3n: os dois mais fechados; 3o: os dois, load
aliviando; 3p: os dois, Godot caindo e load subindo; 3q: só Godot, load
liberado; 3r: os dois, load rebotando). Decisão executada: não rodar os
180 jobs C2 nem o passe de ID, sem polling esperando janela, sem competir
com as prioritárias (perna bugada titjob, braços, mãos, rosto, círculo
preto barriga titjob, boca, nádegas). Peito H16 perfeito/fechado (Lucas
2026-12-14 13:08) não iterado; cap/bico tL rejeitado (13:29) fora — voltar
ao anterior; vestido ok. Não é 0.2; sem integração/commit/push/fetch/clone;
protegidos, frentes vivas e `proj-hibana` intocados.

Nenhum executor novo e nenhum fork/cópia de biblioteca: o executor guardado
da 3d (`../infra-folha-veredito-id-3d-2026-12-14/executor/executar_c2_guardado.py`,
sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`
conferido na 01) é reusado como está; biblioteca checkpoint única via
PYTHONPATH, kit v3 plan/run. Scripts herdados da 3q foram conferidos por
hash integral na 01 e **não executados** — o método foi adaptado em scripts
próprios da 3r (reutilização registrada em `out/fontes.json`). Desenho C2
pré-registrado 3c e critérios (larguras 2/2,828/4 × categoria × d_vis,
n=30/estrato, herdado ≥29/30, forte90 30/30, top-5 peak `max_local`>0,04,
bbox ±2px) intocados; nenhum critério mudou nesta frente. A matriz de
recusa já estava completa na 3n (C2 e passe de ID, só-por-Godot e
só-por-load, exit 3 sem criar saída) — a 3r não inventa eixo novo; o ganho
possível era a janela, e sem ela resta auditoria delta + re-prova
determinística da guarda com os valores reais do snapshot do dia.

Trabalho offline desta frente: base 3q conferida por hash integral +
manifesto íntegro arquivo a arquivo 21/21 (01), auditoria de adoção delta
vs 3q somente leitura (03), testes determinísticos de recusa/liberação por
injeção + stub isolado sem evidência (04). A recusa é provada por injeção,
nunca por invocação desguardada — se a janela abrisse entre snapshot e
teste, a invocação real rodaria o confirmatório competindo com as
prioritárias. Liberação simulada só libera o checklist do passe de ID (não
renderiza, não é passe feito). Nenhuma evidência confirmatória foi criada;
trabalho offline não é evolução visual.
