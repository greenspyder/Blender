# Implementação 3q — preparo offline (sem janela, sem julgamento visual)

Etapa manual, sem julgamento visual: nada foi renderizado nem olhado nesta
frente; nenhum julgamento visual é marcado.

Snapshot único da 01 (`out/snapshot_guarda.json`, 2026-12-14 16:52:18 BRT,
unix 1797277938): 3 Godot vivos (3 cwds únicos na amostra: boca-blow-v19,
nadegas-domo-entradas-v1, peca-pelve-v16), loadavg 1,40/9,30/12,23 em
4 CPUs, dois eixos lidos no mesmo instante. Critério congelado exige
**0 Godot e** load1 ≤ ncpu → janela exclusiva **não livre**: fecha só o
eixo Godot (3 vivos); o eixo load liberou (load1 1,40 ≤ 4). Vs 3p
(16:48:49 BRT, 4 Godot, loadavg 20,72/17,09/14,86): em ~3,5 min o load1
despencou (20,72→1,40) e o Godot caiu 4→3 (saiu perna-titjob-aplicacao-v5),
mas 3 renders prioritários seguem vivos — load baixo não anuncia janela,
espelho do aprendizado da 3p (queda de um eixo não libera). Sétima
configuração seguida sem janela (3k: os dois fechando; 3l: só Godot;
3m: os dois; 3n: os dois mais fechados; 3o: os dois, load aliviando;
3p: os dois, Godot caindo e load subindo; 3q: só Godot, load liberado).
Decisão executada: não rodar os 180 jobs C2 nem o passe de ID, sem polling
esperando janela, sem competir com as prioritárias (perna bugada titjob,
braços, mãos, rosto, círculo preto barriga titjob, boca, nádegas). Peito
H16 perfeito/fechado (Lucas 2026-12-14 13:08) não iterado; cap/bico tL
rejeitado (13:29) fora — voltar ao anterior; vestido ok. Não é 0.2; sem
integração/commit/push/fetch/clone; protegidos, frentes vivas e
`proj-hibana` intocados.

Nenhum executor novo e nenhum fork/cópia de biblioteca: o executor guardado
da 3d (`../infra-folha-veredito-id-3d-2026-12-14/executor/executar_c2_guardado.py`,
sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`
conferido na 01) é reusado como está; biblioteca checkpoint única via
PYTHONPATH, kit v3 plan/run. Scripts herdados da 3p foram conferidos por
hash integral na 01 e **não executados** — o método foi adaptado em scripts
próprios da 3q (reutilização registrada em `out/fontes.json`). Desenho C2
pré-registrado 3c e critérios (larguras 2/2,828/4 × categoria × d_vis,
n=30/estrato, herdado ≥29/30, forte90 30/30, top-5 peak `max_local`>0,04,
bbox ±2px) intocados; nenhum critério mudou nesta frente. A matriz de
recusa já estava completa na 3n (C2 e passe de ID, só-por-Godot e
só-por-load, exit 3 sem criar saída) — a 3q não inventa eixo novo; o ganho
possível era a janela, e sem ela resta auditoria delta + re-prova
determinística da guarda com os valores reais do snapshot do dia. Nota:
com load1 liberado e Godot fechando, o snapshot real desta rodada prova
naturalmente o ramo só-por-Godot; o ramo só-por-load segue provado por
injeção.

Trabalho offline desta frente: base 3p conferida por hash integral +
manifesto íntegro arquivo a arquivo 21/21 (01), auditoria de adoção delta
vs 3p somente leitura (03), testes determinísticos de recusa/liberação por
injeção + stub isolado sem evidência (04). A recusa é provada por injeção,
nunca por invocação desguardada — se a janela abrisse entre snapshot e
teste, a invocação real rodaria o confirmatório competindo com as
prioritárias. Liberação simulada só libera o checklist do passe de ID (não
renderiza, não é passe feito). Nenhuma evidência confirmatória foi criada;
trabalho offline não é evolução visual.
