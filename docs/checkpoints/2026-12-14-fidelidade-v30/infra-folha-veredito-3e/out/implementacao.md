# Implementação 3e — preparo offline (sem janela)

Snapshot único da 01: 5 Godot vivos (boca-blow-v17, nadegas-costura-v15,
peca-pelve-v15, perna-titjob-aplicacao-v3, saia-v6), loadavg
13,91/11,32/5,14 em 4 CPUs → janela exclusiva **não livre** pelo critério
congelado (0 Godot e load1 ≤ ncpu). Decisão: não executar os 180 jobs nem
o passe de ID, sem polling esperando janela, sem competir com render
prioritário (perna/braços/mãos/rosto/círculo).

Nenhum executor novo e nenhum fork: o executor guardado da 3d
(`../infra-folha-veredito-id-3d-2026-12-14/executor/executar_c2_guardado.py`,
sha256 em `out/fontes.json`) é reusado como está; biblioteca checkpoint
única via PYTHONPATH. Desenho C2 pré-registrado 3c e critérios
(larguras 2/2,828/4 × categoria × d_vis, n=30/estrato, herdado ≥29/30,
forte90 30/30, top-5 peak `max_local`>0,04, bbox ±2px) intocados.

Trabalho offline desta frente: base 3d conferida por hash integral +
manifesto íntegro arquivo a arquivo (01), auditoria de adoção delta vs 3d
somente leitura (03), testes da guarda por injeção determinística dos
valores do snapshot real + stub isolado sem evidência (04). A recusa é
provada por injeção, nunca por invocação desguardada — se a janela
abrisse entre snapshot e teste, a invocação real rodaria o confirmatório
competindo com as prioritárias.
