# Relatório — infra 3d: guarda snapshot, executor pronto, adoção delta

Scratch, sem integração/commit/push/fetch/clone, protegidos e frentes
prioritárias intocados, não é 0.2. Baixa prioridade: nenhum render
executado nem travado, nenhum polling esperando janela. Peito H16
perfeito não tocado, bico tL rejeitado não reaberto. Nasceu pelo gerador
kit v3 (`gerar_frente/3`), `--validar . --estrito` ok, checkpoint único
via PYTHONPATH sem fork. Lucas/PC/S25 segue portão final.

## Base 3c conferida (01_fontes)

Sha256 integral dos 8 arquivos da tarefa confere (RELATORIO `9fa434e6…`,
desenho `8be8f59c…`, receita `4c6da285…`, biblioteca `182a99b2…`, plano
`4562e3b2…`, MANIFESTO `41219fa5…`, checkpoint `d7c0e147…`, DONE
`cf98655e…`) e o manifesto 3c está íntegro arquivo a arquivo.
Herdado sem mudança: larguras 2/2,828/4 × categoria × d_vis, n=30 por
estrato, 180 jobs, critérios herdado (≥29/30) e forte90 (30/30), plano
180/180, testes 3c 35/35, adoção 0 prioritárias, passe de ID e C2
pendentes de janela exclusiva.

## Guarda snapshot — decisão desta frente

Snapshot único sem polling (`out/snapshot_guarda.json`): **1 Godot vivo**
(cwd `nadegas-costura-v15-2026-12-14`), loadavg 2,72/0,80/0,27 em 4 CPUs.
Critério congelado de janela livre = 0 Godot e load1 ≤ ncpu → **não
livre**. Decisão executada: não rodar os 180 jobs nem o passe de ID;
fazer preparo offline + auditoria. (No início da frente o load estava
~16 com dezenas de Godot prioritários; a guarda não espera nem disputa —
quem chama decide a hora, o executor confere uma vez.)

## Executor guardado (02, novo)

`executor/executar_c2_guardado.py` importa `kit_folha_id` (3c) e
`comparador_id` (infra3), sem forkar código. Sem janela: exit 3, nada
criado. Com janela (ou `--ordem-coordenador` registrado): hashes do
plano/biblioteca e estrutura 180 (6 estratos ×30, 18 células ×10)
conferidos antes de qualquer job; job regenerado == plano; desfecho
congelado 3c (top-5, peak `max_local`>0,04, bbox ±2px); cache atômico
por job (morte perde ≤1 job, retomada pula prontos); progresso só
contagem, sem olhar intermediário; análise só com 180/180; `--limite`
recusado no confirmatório; inválido por crash/divergência (nunca por
desfecho) substitui pelo próximo slot da stream do estrato, contado e
reportado. `--stub` roda a mecânica com comparador falso em
namespace/diretório separados e recusa o diretório confirmatório.
`--passe-id-checklist` só libera o checklist da receita 3c B em janela
livre; não renderiza.

## Auditoria de adoção delta (03, somente leitura)

Mesmo método limitado da 3c (dirs de topo, nomes conhecidos de manifesto,
marcadores em docs recentes), nice 19, nada tocado: **871 dirs** (+16 vs
3c), 113 com `front.json` (+16), 52 manifestos encontrados (+4), folhas
estrito-ok **1** (o mesmo demo da infra3, delta 0), recusas 0,
prioritárias por nome (perna/braço/mão/rosto/círculo/titjob) com folha
ok **0** e com marcador **0**. Marcadores em dirs recentes: 0 vs 1 na 3c
— o 1 da 3c era a própria 3b; a 3d exclui as dirs `infra-folha-…-3*` da
contagem de marcadores, então o delta −1 é artefato do método, não perda
de adoção. Leitura: **adoção continua 0 nas prioritárias** dentro do
método; os +4 manifestos são de outro tipo (sem vistas/variantes).
Limite declarado: manifesto com outro nome/caminho não é visto;
prioridade por nome é heurística.

## Testes (04): 19/19

Guarda livre/recusa por Godot/recusa por load (injeção determinística),
sem `sleep(` no executor, plano 180/estrutura/hashes, CLI recusa sem
janela com exit 3 sem criar saída confirmatória, passe de ID recusa sem
janela e libera checklist com janela, stub recusa diretório
confirmatório, confirmatório recusa `--limite`, stub com limite 5 +
retomada completa 12 sem duplicar e repetição no-op, nenhuma chave
confirmatória no stub, inválido simulado substitui e conta, análise sem
dados não declara limiar, exemplo 3b estrito ok. Primeira rodada deu
18/19 por bug do próprio check (procurava "sleep" e achava a docstring);
corrigido para `sleep(`, retomada pelo checkpoint refez só a etapa 04.
Nenhum job confirmatório, comparador real ou Godot foi executado — o
pipeline real segue provado pelo piloto 3c (18 jobs excluídos).

## Limites honestos e aprendizado

- C2 continua aberto: limiar nenhum declarado; falta a janela exclusiva.
  O ganho da 3d é a execução virar um comando guardado e retomável, sem
  decisão nova na hora da janela.
- Passe de ID real continua não executado; checklist liberável ≠ passe
  feito. Validação do corpo segue sem roupa, V30 lado a lado na mesma
  pose/enquadramento ou sem-equivalente declarado, gate `max_local`.
- Adoção 0 não é falha das prioritárias: elas estão em render; adoção é
  copiar o snippet quando montarem a folha. Cobrar adoção agora
  competiria com perna/braços/mãos/rosto/círculo.
- Armadilha registrada: check de código por substring pega docstring;
  testar comportamento (exit code, ausência de saída) vale mais que grep.
