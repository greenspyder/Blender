# Relatório — infraestrutura 1q: auditoria desde 1p + pacote D1–D7 (deriva)

Frente scratch `infra-checkpoint-auditoria-1q-2026-12-14`,
ROSE/Hibana 0.0.10 rumo 0.1 (não 0.2; infra offline/baixa prioridade,
sem competir render com as prioridades; H16 perfeito, tL rejeitado,
vestido ok — nada disso tocado). Nasceu pelo gerador v3 da 1g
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
`1ba50a6f648de86ccdd832f45893250cdf2b969957c2704e7e8d5c3994fcb1b5`)

Originais 1p por sha256 integral: RELATORIO
`dd18eee4ba8cb4dcf92d4e5082cbe5ba0e86ea8945ab6a9abd414d9dce66ed33`,
MANIFESTO
`bd11bcbd0f439bc0d5e88985cde20e03410bb562194e7e4daccf6cf3ea630036`
(**15/15** entradas conferindo contra o disco), brief de decisão
`19562c364692bd8f893ddff1fb4d28520b2d335c17154078bca3feb689287399`,
RECEITA
`4d5e8d242bcaba40f51b84133c09b845026fc86af23f2a48c3fd3cc0a03a5f7a`,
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
Baseline herdada 1p: dirs 809, adoção 53, sem checkpoint 756,
validador v3 53/53 (legado 8/schema 41/ausente 4; geradores v3 29/
v2 4/sem campo 20), marcador v3 3/3 nas adoções novas desde 1o→1p
(23/23 nas janelas), saúde 32 DONE/21 em andamento/35 manuais,
ensaio leve de deriva 10/10 (fontes 13/13, nascimento atual, `plan`
determinístico; 22/22 da 1m herdado), rollback `revert`, aviso
BRIEF≠params na perna persistindo.

## Medido nesta frente

- **Varredura somente leitura comparável à 1p, validador v3**
  (`out/varredura.json` sha256
  `32c5f53f7d2df385d71590f9e30d10da350e71383b37af02457308b584b4cf73`,
  `.md` `9f54ab42f1a8d9387c6c409d715dddb1bfcda314a1f67115f641f62fac2f80fa`,
  `out/saude.json`
  `9afa9d32bba1e12217f94ac0cc1d4e31a89ae604f540792f5fbd0173d2d7d5e2`;
  snapshot 201 arquivos de estado; **janela limpa**: nenhum arquivo
  de estado mudado/novo durante a leitura — diferente da 1p):
  dirs 809→**814** (+5), adoção válida 53→**58** (+5), sem
  checkpoint 756→**756** (0), brief sem
  checkpoint/colisões/órfãos/forks no topo/IDs duplicados **0**.
  Nenhuma adoção sumiu (`sumidas_vs_1p` []).
- **Validador v3 (auditoria) 58/58 ok**; formatos legado **8**,
  schema **46** (1p: 41), ausente **4**; geradores: v3 **34**
  (1p: 29), v2 4, sem campo 20; biblioteca-origem reconhecida sem
  falso positivo, nenhum `ORIGEM.json` solto. Avisos nomeados nas
  mesmas 13 frentes da 1p, incl. objetivo BRIEF≠params em
  `perna-titjob-prioridade-2026-12-14` (**persiste**; dono corrige
  pela receita, frente viva não tocada).
- **Marcador de nascimento:** adoções novas nominais desde a 1p =
  **5** (esta frente, `infra-render-slot-ack-2j-2026-12-14`,
  `panties-pele-v12-2026-12-14`, `peca-pelve-v14-2026-12-14`,
  `titjob-bracos-v7-2026-12-14`), todas com `gerar_frente/3` —
  **marcador v3 5/5**; somando as janelas medidas (23/23 até a 1p +
  5/5), **28/28**. Leitura por mtime de `front.json` pós-1p: 6
  frentes, 6 v3 / 0 v2 / 0 sem marcador (inclui edição de etapas de
  `maos-v16-2026-12-14`, já adotada — por isso a contagem nominal é
  a leitura principal). Pós-1g por mtime: 39 (34 v3 / 2 v2 / 3 sem).
- **Saúde resumida** (stat/parse, nenhuma saída hasheada; saídas
  declaradas 785.148.520 B por stat): 58 frentes, **36 concluídas
  (DONE)** (1p: 32), 22 em andamento (incl. esta frente, ainda sem
  DONE no instante da leitura), 0 checkpoint ilegível, 0 saída de
  etapa concluída ausente, 40 manuais pendentes (1p: 35 — sobe com
  as frentes novas em andamento, não é regressão de adoção).
- **Ensaio descartável leve de deriva: 10/10**
  (`resultados/ensaio_descartavel.json` sha256
  `13281ff8585f481dd9405558f8356f6099af9914f9e78cd31eb0750d79459209`,
  tmp removido e conferido ausente; sem Godot/render; biblioteca/
  verificador **não** copiados/forkados/montados — verificador
  importado por spec somente leitura). Folha simulada = recomendados
  da 1p, marcada `SIMULADA_NAO_DECISAO`, decidido_por = ninguém.
  Casos: folha simulada completa não-decisão; inventário sha sem
  deriva; fontes reais **13/13** sem deriva; nascimento atual com
  `PYTHONPATH` scratch exit 0; marcador `gerar_frente/3`; sem fork
  de biblioteca na frente nascida; `--validar --estrito` ok sem
  avisos; `plan` exit 0 determinístico 2x; origem importada =
  scratch atual; tmp removido. Não repete o 22/22 da 1m nem os
  10/10 da 1n/1o/1p (pós-troca/sombreamento/fnmatch/commit/`revert`
  herdados, com as fontes que os sustentam conferidas sem deriva).
- **Brief de decisão atualizado + receita 1q, sem integrar**
  (`out/brief_decisao_atualizado.md` sha256
  `c98f768e9aa3b7a6a017367568f4e69f4d9edfc7d610e8a591c6b9444eb58297`,
  `RECEITA_COMMIT_FUTURO.md`
  `ac93ab61fa01404f98407676b7cde49b6951c7108297bf462c889633de3e23f0`):
  D1–D7 inalteradas, baseline pré = 1p com auditoria 1q ao lado,
  riscos export/`PYTHONPATH` nomeados com mitigação ensaiada
  (nunca os dois caminhos vivos + conferência de origem; gerador
  pelo caminho direto; `exclude_filter="tools/*"` como D6c se vazar)
  e o não-provado por decisão. Sem folha real, a receita não roda.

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
  de nascimento: 5/5 é leitura do marcador nas adoções novas
  **nominais** vs `ok_dirs` da 1p, não certidão. Desta vez a janela
  foi **limpa** (snapshot 201, sem mudança durante a leitura), mas
  saúde continua sendo o instante da leitura de cada frente. Saúde
  por stat/parse não prova hash de saída — isso é o `plan` da
  própria frente.
- O ensaio leve prova **ausência de deriva** nas fontes e no
  nascimento atual, não o destino real: export/PCK do Godot e
  `.gdignore` no editor (D6 — modelo fnmatch da 1m **não**
  substitui a listagem do PCK), repo/branch/push reais (D1/D2/D4)
  e a troca do texto do kit que o coordenador cola (D5) continuam
  conferências obrigatórias da execução real. Folha simulada não é
  decisão — tratar o ensaio como aprovação seria o erro a evitar.
- Marcador 28/28 nas janelas não garante a próxima: o gargalo segue
  o texto que o coordenador cola; é o marcador no artefato que mede.
  A troca de `PYTHONPATH` segue o momento de maior risco de
  regressão **silenciosa** (D5): caminho velho primeiro não falha,
  só importa a biblioteca errada — daí a conferência de origem na
  receita (reconferida na 1q para o estado atual).
- O aviso BRIEF≠params da perna persiste e só o dono corrige (mudar
  `params` refaz a chave de todas as etapas; alinhar o BRIEF ao
  params não refaz — ver receita). Nada foi corrigido por terceiros.

## Aprendizado

- Nada derivou desde a 1p: fontes do pacote 13/13, inventário sha
  idêntico, adoção/marcador subindo limpos (58/58, 5/5 com quatro
  nascimentos alheios na janela além desta frente, schema 41→46,
  nenhuma sumida). O ensaio leve de deriva segue substituindo
  repetir o 22/22 inteiro a cada auditoria — mecanismo herdado +
  fontes conferidas bastam enquanto o destino espera a folha.
  Manuais pendentes 35→40 acompanham as frentes novas em andamento;
  não confundir com regressão.
- O que falta para integrar continua não sendo mecanismo nem
  adoção — é a folha D1–D7 real e a conferência de export/PCK (D6)
  no repo escolhido. A baseline 1p (e a auditoria 1q ao lado) é o
  número contra o qual a varredura pós-integração prova que a troca
  de `PYTHONPATH` não regrediu nada.
