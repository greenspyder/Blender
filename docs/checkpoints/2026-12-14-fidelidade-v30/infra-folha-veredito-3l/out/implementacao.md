# Implementação 3l — preparo offline (sem janela, sem julgamento visual)

Etapa manual, sem julgamento visual: nada foi renderizado nem olhado nesta
frente; nenhum julgamento visual é marcado.

Snapshot único da 01 (`out/snapshot_guarda.json`, 2026-12-14 16:26:55 BRT,
unix 1797276415): 7 Godot vivos (6 cwds únicos na amostra: boca-blow-v18,
peca-pelve-v16, pelve-v15, perna-titjob-v4, rosto-prioridade-v4, saia-v7),
loadavg 2,99/10,88/11,06 em 4 CPUs, dois eixos lidos no mesmo instante.
Critério congelado exige **0 Godot e** load1 ≤ ncpu → janela exclusiva
**não livre**: o eixo load1 agora passa (2,99 ≤ 4), mas o eixo Godot fecha
(7 vivos). Vs 3k (16:20:20 BRT, 5 Godot, loadavg 6,85/7,87/9,09): em
~6,6 min os eixos trocaram de papel — o load1 caiu abaixo de ncpu
(6,85→2,99) enquanto o nº de Godot subiu 5→7 e o conjunto trocou (saiu
perna-titjob-aplicacao-v4; entraram boca-blow-v18 e saia-v7; ficaram
peca-pelve-v16, pelve-v15, perna-titjob-v4 e rosto-prioridade-v4). Load
baixo com Godot vivo não libera nada: quem olhasse só o load leria "livre"
justamente com mais frentes prioritárias em render. Liberação exige os
dois eixos no mesmo instante, nunca um eixo só nem tendência.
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
PYTHONPATH, kit v3 plan/run. Scripts herdados da 3k foram conferidos por
hash integral na 01 e **não executados** — o método foi adaptado em scripts
próprios da 3l (reutilização registrada em `out/fontes.json`). Desenho C2
pré-registrado 3c e critérios (larguras 2/2,828/4 × categoria × d_vis,
n=30/estrato, herdado ≥29/30, forte90 30/30, top-5 peak `max_local`>0,04,
bbox ±2px) intocados; nenhum critério mudou nesta frente.

Trabalho offline desta frente: base 3k conferida por hash integral +
manifesto íntegro arquivo a arquivo 21/21 (01), auditoria de adoção delta
vs 3k somente leitura (03), testes determinísticos de recusa/liberação por
injeção + stub isolado sem evidência (04). A recusa é provada por injeção,
nunca por invocação desguardada — se a janela abrisse entre snapshot e
teste, a invocação real rodaria o confirmatório competindo com as
prioritárias. Liberação simulada só libera o checklist do passe de ID
(não renderiza, não é passe feito). Nenhuma evidência confirmatória foi
criada; trabalho offline não é evolução visual.
