# Relatório — infraestrutura 1o: auditoria desde 1n + pacote D1–D7 (deriva)

Frente scratch `infra-checkpoint-auditoria-1o-2026-12-14`,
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
`0f3ed2b0367fc1fe5a903b1fcc1e7fda34abfb382c3c4fe032f80f698f3bdbe2`)

Originais 1n por sha256 integral: RELATORIO
`4480ad0ba46bc09aafdb6273c58d9143da6ee6e4702acb891018c95024fdd83c`,
MANIFESTO
`b42012bb5c720af2d4c2eba11ed321c86ef73cd1a0ee66ab75c9dbcc80590b55`
(**15/15** entradas conferindo contra o disco), brief de decisão
`b2ce65cb4c5294d3d4879aca5cf8d5bdd666aa1b05036cda120cb3ac17f6b103`,
RECEITA
`120d02875211e5968552f2c08ff4f2efc7dfb7f3e77566f5fac675c354c59446`,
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
Baseline herdada 1n: dirs 805, adoção 49, sem checkpoint 756,
validador v3 49/49 (legado 8/schema 37/ausente 4; geradores v3 25/
v2 4/sem campo 20), marcador v3 4/4 nas adoções novas desde 1m→1n
(19/19 nas janelas), saúde 25 DONE/24 em andamento/43 manuais,
ensaio leve de deriva 10/10 (fontes 13/13, nascimento atual, `plan`
determinístico; 22/22 da 1m herdado), rollback `revert`, aviso
BRIEF≠params na perna persistindo.

## Medido nesta frente

- **Varredura somente leitura comparável à 1n, validador v3**
  (`out/varredura.json` sha256
  `859aad7fc14d4f8297e7bc78dc48edc6451a2c3899d32c9284b3d6b4ac048b51`,
  `.md` `d1fb89fb6ff22d85960df11b580b57de2e8d61db07c161a959055318ddee8dde`,
  `out/saude.json`
  `0ee97025b82824d8245f648901bc9357100274b7f9a4bf1a374f854d057f22ae`;
  snapshot 171 arquivos de estado; **janela limpa**: 0 mudanças
  alheias durante a leitura): dirs 805→**806** (+1, só esta frente),
  adoção válida 49→**50** (+1), sem checkpoint 756→**756** (0),
  brief sem checkpoint/colisões/órfãos/forks no topo/IDs duplicados
  **0**. Nenhuma adoção sumiu (`sumidas_vs_1n` []).
- **Validador v3 (auditoria) 50/50 ok**; formatos legado **8**,
  schema **38** (1n: 37), ausente **4**; geradores: v3 **26**
  (1n: 25), v2 4, sem campo 20; biblioteca-origem reconhecida sem
  falso positivo, nenhum `ORIGEM.json` solto. Avisos nomeados nas
  mesmas 13 frentes da 1n, incl. objetivo BRIEF≠params em
  `perna-titjob-prioridade-2026-12-14` (**persiste**; dono corrige
  pela receita, frente viva não tocada).
- **Marcador de nascimento:** adoções novas nominais desde a 1n =
  **1** (esta frente), com `gerar_frente/3` — **marcador v3 1/1**;
  somando as janelas medidas (19/19 até a 1n + 1/1), **20/20**.
  Leitura por mtime de `front.json` pós-1n: 2 frentes, 2 v3 / 0 v2 /
  0 sem marcador (inclui edição de etapas de
  `infra-render-slot-ack-2h-2026-12-14`, já adotada — por isso a
  contagem nominal é a leitura principal). Pós-1g por mtime: 31
  (26 v3 / 2 v2 / 3 sem).
- **Saúde resumida** (stat/parse, nenhuma saída hasheada; saídas
  declaradas 660.649.018 B por stat): 50 frentes, **28 concluídas
  (DONE)** (1n: 25), 22 em andamento (incl. esta frente, ainda sem
  DONE no instante da leitura), 0 checkpoint ilegível, 0 saída de
  etapa concluída ausente, 39 manuais pendentes (1n: 43).
- **Ensaio descartável leve de deriva: 10/10**
  (`resultados/ensaio_descartavel.json` sha256
  `54f1cfc8770f625c093e7da5e11ba641042019e5fa3266c6a0a7e3eb94a21c30`,
  tmp removido e conferido ausente; sem Godot/render; biblioteca/
  verificador **não** copiados/forkados/montados — verificador
  importado por spec somente leitura). Folha simulada = recomendados
  da 1n, marcada `SIMULADA_NAO_DECISAO`, decidido_por = ninguém.
  Casos: folha simulada completa não-decisão; inventário sha sem
  deriva; fontes reais **13/13** sem deriva; nascimento atual com
  `PYTHONPATH` scratch exit 0; marcador `gerar_frente/3`; sem fork
  de biblioteca na frente nascida; `--validar --estrito` ok sem
  avisos; `plan` exit 0 determinístico 2x; origem importada =
  scratch atual; tmp removido. Não repete o 22/22 da 1m nem o
  10/10 da 1n (pós-troca/sombreamento/fnmatch/commit/`revert`
  herdados, com as fontes que os sustentam conferidas sem deriva).
- **Brief de decisão atualizado + receita 1o, sem integrar**
  (`out/brief_decisao_atualizado.md` sha256
  `4eaced86e8098fd5876dedbe7218ac68823d1c950ca6e2cf344558db2109b413`,
  `RECEITA_COMMIT_FUTURO.md`
  `412b2227ee882d4c35d8cf633ab9b8392b6d0be4baf58a1bb34895d9bb736a10`):
  D1–D7 inalteradas, baseline pré = 1n com auditoria 1o ao lado,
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
  de nascimento: 1/1 é leitura do marcador na adoção nova
  **nominal** vs `ok_dirs` da 1n, não certidão — e a única adoção
  nova é esta própria frente, então a janela 1n→1o não mede
  nascimento alheio. A janela foi limpa (0 mudanças alheias), mas os
  números seguem sendo do instante da leitura (esta frente ainda
  contava em andamento). Saúde por stat/parse não prova hash de
  saída — isso é o `plan` da própria frente.
- O ensaio leve prova **ausência de deriva** nas fontes e no
  nascimento atual, não o destino real: export/PCK do Godot e
  `.gdignore` no editor (D6 — modelo fnmatch da 1m **não**
  substitui a listagem do PCK), repo/branch/push reais (D1/D2/D4)
  e a troca do texto do kit que o coordenador cola (D5) continuam
  conferências obrigatórias da execução real. Folha simulada não é
  decisão — tratar o ensaio como aprovação seria o erro a evitar.
- Marcador 20/20 nas janelas não garante a próxima: o gargalo segue
  o texto que o coordenador cola; é o marcador no artefato que mede.
  A troca de `PYTHONPATH` segue o momento de maior risco de
  regressão **silenciosa** (D5): caminho velho primeiro não falha,
  só importa a biblioteca errada — daí a conferência de origem na
  receita (reconferida na 1o para o estado atual).
- O aviso BRIEF≠params da perna persiste e só o dono corrige (mudar
  `params` refaz a chave de todas as etapas; alinhar o BRIEF ao
  params não refaz — ver receita). Nada foi corrigido por terceiros.

## Aprendizado

- Nada derivou desde a 1n: fontes do pacote 13/13, inventário sha
  idêntico, adoção/marcador subindo limpos (50/50, 1/1, schema
  37→38, nenhuma sumida, janela de varredura limpa). O ensaio leve
  de deriva segue substituindo repetir o 22/22 inteiro a cada
  auditoria — mecanismo herdado + fontes conferidas bastam enquanto
  o destino espera a folha.
- O que falta para integrar continua não sendo mecanismo nem
  adoção — é a folha D1–D7 real e a conferência de export/PCK (D6)
  no repo escolhido. A baseline 1n (e a auditoria 1o ao lado) é o
  número contra o qual a varredura pós-integração prova que a troca
  de `PYTHONPATH` não regrediu nada.
