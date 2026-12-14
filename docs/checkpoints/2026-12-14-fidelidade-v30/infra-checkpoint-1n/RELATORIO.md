# Relatório — infraestrutura 1n: auditoria desde 1m + pacote D1–D7 (deriva)

Frente scratch `infra-checkpoint-auditoria-1n-2026-12-14`,
ROSE/Hibana 0.0.10 rumo 0.1 (não 0.2; infra offline/baixa prioridade,
sem competir render com as prioridades; H16 perfeito, tL rejeitado,
vestido ok — nada disso tocado). Nasceu pelo gerador v3 da 1g
(marcador `gerar_frente/3`), validada `--estrito` ok/schema sem
avisos, 6 etapas com checkpoint, biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
**Sem integração/commit/push/fetch/clone, frentes vivas intocadas,
biblioteca/verificador não copiados/forkados nem montados** (ensaio
leve sem montagem; tmp removido e conferido ausente). Destino
`tools/checkpoint_frentes/` continua **pendente** da folha D1–D7 real
— o ensaio usou folha **simulada**, que não é decisão nem autoriza
executar.

## Fontes conferidas (etapa 01, `out/fontes.json` sha256
`7d18c073ef19edc65554075852b9e1bec355a6f88adf2d089d9a8a48547d9f10`)

Originais 1m por sha256 integral: RELATORIO
`cbb48d342e0c9ca7723146d331912836d00c5b0b667a4c739337dcb0ce65c646`,
MANIFESTO
`6e16d8ce986f0a5d53e4e7b644f76f40094c4436d449bbe7bf48b02280131c04`
(**15/15** entradas conferindo contra o disco), brief de decisão
`521b86e4774711efc06fb6f1aa303132854f1bd412577e64acd993f1ade2261c`,
RECEITA
`4c7f18c826d6dd3a178da06f4ceea72be7b8626e20e449e2b46834c6d419fc9c`,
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
Baseline herdada 1m: dirs 801, adoção 45, sem checkpoint 756,
validador v3 45/45 (legado 8/schema 33/ausente 4; geradores v3 21/
v2 4/sem campo 20), marcador v3 2/2 nas adoções novas desde 1l→1m
(15/15 nas janelas), saúde 23 DONE/22 em andamento/40 manuais,
ensaio descartável 22/22 (nascimento pós-troca, sombreamento
`PYTHONPATH`, modelo fnmatch export), rollback `revert`, aviso
BRIEF≠params na perna persistindo.

## Medido nesta frente

- **Varredura somente leitura comparável à 1m, validador v3**
  (`out/varredura.json` sha256
  `6b5a302fdc58e66894de5eb82b68bd4c996c5262da078f74664de4b2a8af4ef6`,
  `.md` `cbe36e88ddcd22a8f732792ab7aab6f37afb379d4398fc34820ce8adb12d1807`,
  `out/saude.json`
  `a31c085caf597eae78dacd3917f35b1f95dfe5066bb322ea281a4e3169ad9352`;
  snapshot 164 arquivos de estado; **janela limpa**: 0 mudanças
  alheias durante a leitura — diferente da 1m, que nomeou 1):
  dirs 801→**805** (+4), adoção válida 45→**49** (+4), sem
  checkpoint 756→**756** (0), brief sem
  checkpoint/colisões/órfãos/forks no topo/IDs duplicados **0**.
  Nenhuma adoção sumiu (`sumidas_vs_1m` []).
- **Validador v3 (auditoria) 49/49 ok**; formatos legado **8**,
  schema **37** (1m: 33), ausente **4**; geradores: v3 **25**
  (1m: 21), v2 4, sem campo 20; biblioteca-origem reconhecida sem
  falso positivo, nenhum `ORIGEM.json` solto. Avisos nomeados nas
  mesmas 13 frentes da 1m, incl. objetivo BRIEF≠params em
  `perna-titjob-prioridade-2026-12-14` (**persiste**; dono corrige
  pela receita, frente viva não tocada).
- **Marcador de nascimento:** adoções novas nominais desde a 1m =
  **4**, **todas com `gerar_frente/3` — marcador v3 4/4** (esta
  frente, `decisoes-lucas-v17-2026-12-14`,
  `infra-render-slot-ack-2h-2026-12-14`,
  `pacote-decisao-v16-2026-12-14`); somando as janelas medidas
  (15/15 até a 1m + 4/4), **19/19**. Leitura por mtime de
  `front.json` pós-1m: 6 frentes, 5 v3 / 1 v2 / 0 sem marcador
  (inclui edições de etapas de frentes já adotadas — por isso a
  contagem nominal é a leitura principal). Pós-1g por mtime: 30
  (25 v3 / 2 v2 / 3 sem).
- **Saúde resumida** (stat/parse, nenhuma saída hasheada; saídas
  declaradas 654.723.234 B por stat): 49 frentes, **25 concluídas
  (DONE)** (1m: 23), 24 em andamento, 0 checkpoint ilegível, 0 saída
  de etapa concluída ausente, 43 manuais pendentes (1m: 40 — sobem
  porque 4 frentes novas nasceram com manuais próprios, não é
  regressão).
- **Ensaio descartável leve de deriva: 10/10**
  (`resultados/ensaio_descartavel.json` sha256
  `939f8a9db7e1326cf17e2d7e2fbda1b94bb8dbb5201358e21bc4acbcebf3755c`,
  tmp removido e conferido ausente; sem Godot/render; biblioteca/
  verificador **não** copiados/forkados/montados — verificador
  importado por spec somente leitura). Folha simulada = recomendados
  da 1m, marcada `SIMULADA_NAO_DECISAO`, decidido_por = ninguém.
  Casos: folha simulada completa não-decisão; inventário sha sem
  deriva; fontes reais **13/13** sem deriva; nascimento atual com
  `PYTHONPATH` scratch exit 0; marcador `gerar_frente/3`; sem fork
  de biblioteca na frente nascida; `--validar --estrito` ok sem
  avisos; `plan` exit 0 determinístico 2x; origem importada =
  scratch atual; tmp removido. Não repete o 22/22 da 1m
  (pós-troca/sombreamento/fnmatch/commit/`revert` herdados, com as
  fontes que os sustentam conferidas sem deriva).
- **Brief de decisão atualizado + receita 1n, sem integrar**
  (`out/brief_decisao_atualizado.md` sha256
  `b2ce65cb4c5294d3d4879aca5cf8d5bdd666aa1b05036cda120cb3ac17f6b103`,
  `RECEITA_COMMIT_FUTURO.md`
  `120d02875211e5968552f2c08ff4f2efc7dfb7f3e77566f5fac675c354c59446`):
  D1–D7 inalteradas, baseline pré = 1m com auditoria 1n ao lado,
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
  https://docs.godotengine.org/pl/4.x/_sources/tutorials/export/exporting_projects.rst.txt
- Python, inicialização do `sys.path`: primeira entrada é o diretório
  do script (ou cwd em `-c`/`-m`), depois os diretórios do
  `PYTHONPATH`, depois stdlib/site-packages — ordem é o mecanismo do
  sombreamento silencioso provado na 1m e da âncora do script
  direto; a doc alerta que `PYTHONPATH` afeta todas as versões/
  ambientes instalados:
  https://docs.python.org/3.13/library/sys_path_init.html
- Git, rollback: `git revert` cria commit novo que reverte o
  anterior preservando histórico (seguro após push); `git reset`
  move o ponteiro e reescreve histórico (só sem push) — base do
  rollback da receita:
  https://www.deployhq.com/git/reverting-commits

## Riscos e limites

- Varredura é snapshot de frentes vivas e `front.json` mtime é proxy
  de nascimento: 4/4 é leitura do marcador nas adoções novas
  **nominais** vs `ok_dirs` da 1m, não certidão. A janela foi limpa
  (0 mudanças alheias), mas os números seguem sendo do instante da
  leitura. Saúde por stat/parse não prova hash de saída — isso é o
  `plan` da própria frente.
- O ensaio leve prova **ausência de deriva** nas fontes e no
  nascimento atual, não o destino real: export/PCK do Godot e
  `.gdignore` no editor (D6 — modelo fnmatch da 1m **não**
  substitui a listagem do PCK), repo/branch/push reais (D1/D2/D4)
  e a troca do texto do kit que o coordenador cola (D5) continuam
  conferências obrigatórias da execução real. Folha simulada não é
  decisão — tratar o ensaio como aprovação seria o erro a evitar.
- Marcador 19/19 nas janelas não garante a próxima: o gargalo segue
  o texto que o coordenador cola; é o marcador no artefato que mede.
  A troca de `PYTHONPATH` segue o momento de maior risco de
  regressão **silenciosa** (D5): caminho velho primeiro não falha,
  só importa a biblioteca errada — daí a conferência de origem na
  receita (reconferida na 1n para o estado atual).
- O aviso BRIEF≠params da perna persiste e só o dono corrige (mudar
  `params` refaz a chave de todas as etapas; alinhar o BRIEF ao
  params não refaz — ver receita). Nada foi corrigido por terceiros.

## Aprendizado

- Nada derivou desde a 1m: fontes do pacote 13/13, inventário sha
  idêntico, adoção/marcador subindo limpos (49/49, 4/4, schema
  33→37, nenhuma sumida, janela de varredura limpa). O ensaio leve
  de deriva substitui repetir o 22/22 inteiro a cada auditoria —
  mecanismo herdado + fontes conferidas bastam enquanto o destino
  espera a folha.
- O que falta para integrar continua não sendo mecanismo nem
  adoção — é a folha D1–D7 real e a conferência de export/PCK (D6)
  no repo escolhido. A baseline 1m (e a auditoria 1n ao lado) é o
  número contra o qual a varredura pós-integração prova que a troca
  de `PYTHONPATH` não regrediu nada.
