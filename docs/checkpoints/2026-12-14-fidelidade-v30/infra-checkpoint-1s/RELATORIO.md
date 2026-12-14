# Relatório — infraestrutura 1s: auditoria desde 1r + pacote D1–D7 (deriva)

Frente scratch `infra-checkpoint-auditoria-1s-2026-12-14`,
ROSE/Hibana 0.0.10 rumo 0.1 (não 0.2; infra offline/baixa prioridade,
sem competir render com as prioridades; H16 perfeito, bico novo
rejeitado, vestido ok — nada disso tocado). Nasceu pelo gerador v3 da 1g
(`~/workspace/scratch/infra-checkpoint-identidade-origem-2026-12-14/scripts/gerar_frente_v3.py`,
marcador `gerar_frente/3`), validada `--estrito` ok/schema sem
avisos, 6 etapas com checkpoint, biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
**Sem integração/commit/push/fetch/clone, frentes vivas intocadas,
biblioteca/verificador não copiados/forkados nem montados** (ensaio
leve sem montagem; tmp removido e conferido ausente). Destino
`tools/checkpoint_frentes/` continua **pendente** da folha D1–D7 real
— o ensaio usou folha **simulada**, que não é decisão nem autoriza
executar/exportar. Nenhuma decisão/export presumido.

## Fontes conferidas (etapa 01, `out/fontes.json` sha256
`bbef6e85c3cab9e4bd013fcd5ab042bfc438af04b8faa1526fd706ed50907b7d`)

Originais 1r por sha256 integral: RELATORIO
`d051e50f1b2e898089c2ac45fcb361dd6eade641e0376eda227baa79d67d51a4`,
MANIFESTO
`57c7eb706f9ab25051bffb0d75d981ddb23e46569019f91c115084d590340d0f`
(**15/15** entradas conferindo contra o disco), brief de decisão
`3d4875817efe412cc7dd8ec017276f24badc579ee5a0515cdbe628d89476100e`,
RECEITA
`7cbc1002643ac8c58b5146ca01ec9c9cb0eaf75606d48a74b0751c5b081684d4`,
verificador
`356c423db90454eae319d6e2cc43f8c82c43a77f753f0cceaf7e89d7b25841a3`,
inventário `PACOTE_DESTINO.json`
`b66a8b67ae089ccb0dd6d920142c33e60d05bd09eb9f04fc0ce2293ad41d46c2`
(12 arquivos/66.631 B + snippet 327 B = 13 itens, incl.
`tools/checkpoint_frentes/.gdignore` vazio), ORIGEM
`8d0caa0d6dd1728a7117437c930097de4774d97af27cf0b923c4dfd77438fc9f`,
snippet
`69a3b168d9627bd2cd8633fb60e00cb7dd0d729e0a32d6efa4915932d5295c34`,
gerador v3
`36b951e9ab4d28d90ec429b7a1e674ba6bb91276906d66ee9b975228dec8ffed`.
Baseline herdada 1r: dirs 816, adoção 60, sem checkpoint 756,
validador v3 60/60 (legado 8/schema 48/ausente 4; geradores v3 36/
v2 4/sem campo 20), marcador v3 2/2 nas adoções novas desde 1q→1r
(30/30 nas janelas), saúde 39 DONE/21 em andamento/38 manuais,
ensaio leve de deriva 10/10 (fontes 13/13, nascimento atual, `plan`
determinístico; 22/22 da 1m herdado), rollback `revert`, aviso
BRIEF≠params na perna persistindo.

## Medido nesta frente

- **Varredura somente leitura comparável à 1r, validador v3**
  (`out/varredura.json` sha256
  `7c1adea9feb9c6afeb9df80abd7910a1a6124d50f07fd05898227616a2cc1d08`,
  `.md` `4409449eee4ed0463a44a091199b84856fb220f9ad1f05e8b6556a57f971611f`,
  `out/saude.json`
  `f348010c29f18be776dc1d3592a6034f5fb2beed0a947287b52b8c3b5bb7127c`;
  snapshot 226 arquivos de estado; **janela NÃO limpa**:
  `infra-render-slot-ack-2l-2026-12-14/checkpoint.json` mudou durante
  a leitura — frente viva trabalhando, saúde é retrato do instante):
  dirs 816→**820** (+4), adoção válida 60→**64** (+4), sem
  checkpoint 756→**756** (0), brief sem
  checkpoint/colisões/órfãos/forks no topo/IDs duplicados **0**.
  Nenhuma adoção sumiu (`sumidas_vs_1r` []).
- **Validador v3 (auditoria) 63/64 ok** — **não** é mais 100%: o
  problema novo é `titjob-squeeze-v28-2026-12-14`, "frente de corpo
  sem etapa manual de julgamento visual (risco de anunciar sem
  olhar)" (etapas `01_rebase_offline` cmd, `02_receita_interface`
  manual, `03_relatorio` manual — nenhuma manual de julgamento).
  Quem corrige é o dono da frente viva; terceiro não toca (receita
  traz o procedimento). Formatos legado **8**, schema **52** (1r: 48),
  ausente **4**; geradores: v3 **40** (1r: 36), v2 4, sem campo 20;
  biblioteca-origem reconhecida sem falso positivo, nenhum
  `ORIGEM.json` solto. Avisos nomeados nas mesmas 13 frentes da 1r,
  incl. objetivo BRIEF≠params em `perna-titjob-prioridade-2026-12-14`
  (**persiste**; dono corrige pela receita, frente viva não tocada).
- **Marcador de nascimento:** adoções novas nominais desde a 1r =
  **4** (esta frente, `infra-render-slot-ack-2l-2026-12-14`,
  `nadegas-costura-v14-2026-12-14`, `titjob-squeeze-v28-2026-12-14`),
  todas com `gerar_frente/3` — **marcador v3 4/4**; somando as janelas
  medidas (30/30 até a 1r + 4/4), **34/34**. Leitura por mtime de
  `front.json` pós-1r: 5 frentes, 5 v3 / 0 v2 / 0 sem marcador
  (inclui edição de `titjob-bracos-v7-2026-12-14`, já adotada — por
  isso a contagem nominal é a leitura principal). Pós-1g por mtime:
  45 (40 v3 / 2 v2 / 3 sem).
- **Saúde resumida** (stat/parse, nenhuma saída hasheada; saídas
  declaradas 826.431.394 B por stat): 64 frentes, **41 concluídas
  (DONE)** (1r: 39), 23 em andamento (incl. esta frente, ainda sem
  DONE no instante da leitura), 0 checkpoint ilegível, 0 saída de
  etapa concluída ausente, 41 manuais pendentes (1r: 38 — sobe com
  frentes novas em andamento, não é regressão por si só).
- **Ensaio descartável leve de deriva: 10/10**
  (`resultados/ensaio_descartavel.json` sha256
  `cef20ce9913a69c398802cc31e9574d07d2a8f76692651c575cfd76b56c395be`,
  tmp removido e conferido ausente; sem Godot/render; biblioteca/
  verificador **não** copiados/forkados/montados — verificador
  importado por spec somente leitura). Folha simulada = recomendados
  da 1r, marcada `SIMULADA_NAO_DECISAO`, decidido_por = ninguém.
  Casos: folha simulada completa não-decisão; inventário sha sem
  deriva; fontes reais **13/13** sem deriva; nascimento atual com
  `PYTHONPATH` scratch exit 0; marcador `gerar_frente/3`; sem fork
  de biblioteca na frente nascida; `--validar --estrito` ok sem
  avisos; `plan` exit 0 determinístico 2x; origem importada =
  scratch atual; tmp removido. Não repete o 22/22 da 1m nem os
  10/10 da 1n/1o/1p/1q/1r (pós-troca/sombreamento/fnmatch/commit/`revert`
  herdados, com as fontes que os sustentam conferidas sem deriva).
- **Brief de decisão atualizado + receita 1s, sem integrar**
  (`out/brief_decisao_atualizado.md`, `RECEITA_COMMIT_FUTURO.md`;
  hashes no `MANIFESTO.json`): D1–D7 inalteradas, baseline pré = 1r
  com auditoria 1s ao lado, riscos export/`PYTHONPATH` nomeados com
  mitigação ensaiada (nunca os dois caminhos vivos + conferência de
  origem; gerador pelo caminho direto; `exclude_filter="tools/*"`
  como D6c se vazar) e o não-provado por decisão. Sem folha real, a
  receita não roda.

## Referências profissionais (pesquisa 2026-12-14)

- Godot, organização do projeto: `.gdignore` **vazio** numa pasta
  impede importar o conteúdo dela, esconde do FileSystem dock e
  bloqueia `load()`/`preload()` dali; conteúdo é ignorado, sem
  patterns tipo `.gitignore` — cobre só a subpasta, não os `.py`
  soltos em `tools/`:
  https://docs.godotengine.org/en/4.2/tutorials/best_practices/project_organization.html
- Godot, export: dois filtros no preset — o primeiro inclui arquivos
  não-recurso (`.txt`, `.json`, `.csv`) no export, o segundo exclui
  por tipo; arquivos/pastas começando com ponto nunca entram no PCK.
  É esse `include_filter` amplo que o modelo fnmatch da 1m mede
  contra os 14 arquivos de `tools/`; a interação real com
  `.gdignore` só a listagem do PCK prova:
  https://godot-docs-cn.pages.dev/_sources/tutorials/export/exporting_projects.rst.txt
- Python, ordem de busca: pasta do script (ou cwd em `-c`/`-m`),
  depois `PYTHONPATH`, depois stdlib/site-packages; primeiro match
  vence e sombreia silenciosamente — mecanismo do sombreamento
  provado na 1m e da âncora do script direto:
  https://env.dev/variables/PYTHONPATH
- Git, rollback: `git revert` cria commit novo que reverte o
  anterior preservando histórico (seguro após push); `git reset`
  move o ponteiro e reescreve histórico (só sem push) — base do
  rollback da receita:
  https://www.deployhq.com/git/reverting-commits

## Riscos e limites

- Varredura é snapshot de frentes vivas e `front.json` mtime é proxy
  de nascimento: 4/4 é leitura do marcador nas adoções novas
  **nominais** vs `ok_dirs` da 1r, não certidão. Desta vez a janela
  **não** foi limpa (snapshot 226, 1 checkpoint alheio mudado durante
  a leitura) — saúde é o instante da leitura de cada frente. Saúde
  por stat/parse não prova hash de saída — isso é o `plan` da
  própria frente.
- **Problema novo do validador (63/64):** `titjob-squeeze-v28` nasceu
  v3/schema mas sem etapa manual de julgamento visual — o marcador
  prova proveniência, não prova que a frente declara olhar o render.
  Só o dono corrige (adicionar etapa manual de julgamento antes de
  anunciar; ver receita). Não confundir com deriva do pacote: fontes
  13/13 e nascimento atual seguem sem deriva.
- O ensaio leve prova **ausência de deriva** nas fontes e no
  nascimento atual, não o destino real: export/PCK do Godot e
  `.gdignore` no editor (D6 — modelo fnmatch da 1m **não**
  substitui a listagem do PCK), repo/branch/push reais (D1/D2/D4)
  e a troca do texto do kit que o coordenador cola (D5) continuam
  conferências obrigatórias da execução real. Folha simulada não é
  decisão — tratar o ensaio como aprovação seria o erro a evitar.
- Marcador 34/34 nas janelas não garante a próxima: o gargalo segue
  o texto que o coordenador cola; é o marcador no artefato que mede.
  A troca de `PYTHONPATH` segue o momento de maior risco de
  regressão **silenciosa** (D5): caminho velho primeiro não falha,
  só importa a biblioteca errada — daí a conferência de origem na
  receita (reconferida na 1s para o estado atual).
- O aviso BRIEF≠params da perna persiste e só o dono corrige (mudar
  `params` refaz a chave de todas as etapas; alinhar o BRIEF ao
  params não refaz — ver receita). Nada foi corrigido por terceiros.

## Aprendizado

- Pacote sem deriva desde a 1r (fontes 13/13, inventário sha
  idêntico, adoção/marcador subindo: 64 adoções, 4/4 v3, schema
  48→52, nenhuma sumida), **mas** o validador deixou de ser 100%:
  63/64 por frente de corpo nova sem julgamento visual declarado.
  É exatamente o tipo de defeito que a auditoria existe para pegar
  antes do anúncio — marcador de nascimento ≠ frente bem declarada.
- O que falta para integrar continua não sendo mecanismo nem
  adoção — é a folha D1–D7 real e a conferência de export/PCK (D6)
  no repo escolhido. A baseline 1r (e a auditoria 1s ao lado) é o
  número contra o qual a varredura pós-integração prova que a troca
  de `PYTHONPATH` não regrediu nada — com a ressalva nomeada do
  problema 63/64, que é do dono da frente, não da troca.
