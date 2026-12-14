# Implementação 3h — preparo offline (sem janela, sem julgamento visual)

Etapa manual, sem julgamento visual: nada foi renderizado nem olhado nesta
frente; nenhum julgamento visual é marcado.

Snapshot único da 01 (`out/snapshot_guarda.json`, 2026-12-14 16:04:37 BRT,
unix 1797275077): 5 Godot vivos (boca-blow-v18, peca-pelve-v16,
perna-titjob-v3, rosto-prioridade-v3, saia-v6), loadavg 16,56/10,44/8,07 em
4 CPUs. Critério congelado exige **0 Godot e** load1 ≤ ncpu → janela
exclusiva **não livre** nos dois eixos (vs 3g, onde o load1 já tinha caído
para 3,05 e só o eixo Godot segurava; agora o load1 voltou a subir acima de
ncpu — a condição oscila, o critério não). Decisão executada: não rodar os
180 jobs C2 nem o passe de ID, sem polling esperando janela, sem competir
com as prioritárias (perna bugada titjob, braços, mãos, rosto, círculo preto
barriga titjob). Peito H16 perfeito/fechado (Lucas 2026-12-14 13:08) não
iterado; cap/bico tL rejeitado (13:29) fora — voltar ao anterior; vestido
ok. Não é 0.2; sem integração/commit/push/fetch/clone; protegidos, frentes
vivas e `proj-hibana` intocados.

Nenhum executor novo e nenhum fork/cópia de biblioteca: o executor guardado
da 3d (`../infra-folha-veredito-id-3d-2026-12-14/executor/executar_c2_guardado.py`,
sha256 `3b1f72387c034c145186eff7b9cedfcbc7a0791ed61a465f102befc3295c2b2d`
conferido na 01) é reusado como está; biblioteca checkpoint única via
PYTHONPATH, kit v3 plan/run. Scripts herdados da 3g foram conferidos por
hash integral na 01 e **não executados** — o método foi adaptado em scripts
próprios da 3h (reutilização registrada em `out/fontes.json`). Desenho C2
pré-registrado 3c e critérios (larguras 2/2,828/4 × categoria × d_vis,
n=30/estrato, herdado ≥29/30, forte90 30/30, top-5 peak `max_local`>0,04,
bbox ±2px) intocados; nenhum critério mudou nesta frente.

Trabalho offline desta frente: base 3g conferida por hash integral +
manifesto íntegro arquivo a arquivo 21/21 (01), auditoria de adoção delta
vs 3g somente leitura (03), testes determinísticos de recusa/liberação por
injeção + stub isolado sem evidência (04). A recusa é provada por injeção,
nunca por invocação desguardada — se a janela abrisse entre snapshot e
teste, a invocação real rodaria o confirmatório competindo com as
prioritárias. Liberação simulada só libera o checklist do passe de ID
(não renderiza, não é passe feito). Nenhuma evidência confirmatória foi
criada; trabalho offline não é evolução visual.
