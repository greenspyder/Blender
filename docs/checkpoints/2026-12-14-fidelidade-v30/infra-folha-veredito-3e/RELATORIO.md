# Relatório — infra 3e: guarda snapshot, recusa provada, adoção delta vs 3d

Scratch, sem integração/commit/push/fetch/clone, protegidos e frentes
prioritárias intocados, não é 0.2. Baixa prioridade: nenhum render
executado nem travado, nenhum polling esperando janela. Peito H16
perfeito não tocado, bico tL rejeitado não reaberto. Nasceu pelo gerador
kit v3 (`gerar_frente/3`), `--validar . --estrito` ok, checkpoint único
via PYTHONPATH sem fork. Lucas/PC/S25 segue portão final.

## Base 3d conferida (01_fontes)

Sha256 integral confere: RELATORIO
`40218b6f4d41179aa0d7910b043d08e80636e209915a49b3844cce189de3fcd3`,
checkpoint
`81beaffb9d1610c068c82cfd528e2c9168b41d75ffc9f42aaf4f36c837f73ada`,
DONE `d3e7a35178d71c3281d87b2ae1e81844eb983f9046ea3ac29fe6899314a51e10`,
MANIFESTO e receita idem (`out/fontes.json`), e o manifesto 3d está
íntegro arquivo a arquivo (30/30). Herdado sem mudança: desenho C2
pré-registrado 3c (larguras 2/2,828/4 × categoria × d_vis, n=30 por
estrato, 180 jobs, herdado ≥29/30, forte90 30/30), executor guardado 3d
pronto, adoção 0 prioritárias, passe de ID e C2 pendentes de janela
exclusiva. Nenhum critério foi mudado nesta frente.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling (`out/snapshot_guarda.json`): **5 Godot
vivos** (boca-blow-v17, nadegas-costura-v15, peca-pelve-v15,
perna-titjob-aplicacao-v3, saia-v6), loadavg 13,91/11,32/5,14 em 4 CPUs.
Critério congelado de janela livre = 0 Godot e load1 ≤ ncpu → **não
livre**. Decisão executada: não rodar os 180 jobs nem o passe de ID;
auditoria/preparo offline. A guarda não espera nem disputa — quem chama
decide a hora, o executor confere uma vez.

## Preparo offline (02)

Nenhum executor novo, nenhum fork: executor guardado 3d reusado como
está (sha256 em `out/fontes.json`), biblioteca checkpoint única via
PYTHONPATH, desenho/critérios C2 intocados (`out/implementacao.md`).

## Auditoria de adoção delta vs 3d (03, somente leitura)

Mesmo método limitado da 3c/3d, nice 19, nada tocado: **877 dirs**
(+6 vs 3d), 119 com `front.json` (+6), 53 manifestos encontrados (+1),
folhas estrito-ok **1** (o mesmo demo da infra3, delta 0), recusas 0,
prioritárias por nome (perna/braço/mão/rosto/círculo/titjob) com folha
ok **0** e com marcador **0**. Leitura: **adoção continua 0 nas
prioritárias** dentro do método; o +1 manifesto é de outro tipo (sem
vistas/variantes). Limite declarado: manifesto com outro nome/caminho
não é visto; prioridade por nome é heurística.

## Testes (04): 12/12

Decisão do snapshot consistente, manifesto 3d íntegro, executor sem
`sleep(`, C2 recusa exit 3 sem criar saída e passe de ID recusa exit 3
— ambos por injeção determinística dos valores reais do snapshot
(5 Godot, load1 13,91), nunca por invocação desguardada: se a janela
abrisse entre o snapshot e o teste, a invocação real rodaria o
confirmatório competindo com as prioritárias. Checklist do passe de ID
libera com janela simulada livre (hide `dress_001*`+`panties_001*`,
nunca `body_010*` no texto). Stub isolado 3+3 jobs com retomada sem
duplicar (6 prontos, `evidencia_c2: false`), estrutura do plano
180/6 estratos×30/18 células×10 conferida, stub recusa diretório
confirmatório, nenhum diretório confirmatório criado (3e nem 3d).
Nenhum job confirmatório, comparador real ou Godot foi executado.

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  O ganho da 3e é a guarda provada nas condições reais de hoje (5 Godot
  prioritários vivos) sem risco de disparar os 180 por acidente de timing.
- Passe de ID real continua não executado; checklist liberável ≠ passe
  feito. Validação do corpo segue sem roupa, V30 lado a lado na mesma
  pose/enquadramento ou sem-equivalente declarado, gate `max_local`.
- Adoção 0 não é falha das prioritárias: elas estão em render; adoção é
  copiar o snippet quando montarem a folha. Cobrar adoção agora
  competiria com perna/braços/mãos/rosto/círculo.
- Armadilha registrada: testar recusa invocando o executor de verdade é
  uma corrida — a janela pode abrir no meio e o teste vira execução
  confirmatória competindo. Injeção dos valores do snapshot prova a
  mesma decisão sem o risco.
