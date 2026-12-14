# Relatório — infraestrutura 1p: auditoria desde 1o + pacote D1–D7 (deriva)

Frente scratch `infra-checkpoint-auditoria-1p-2026-12-14`,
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
`491baae53b6deb5d4df78fd8c9bd67e3b00fbb877a746b4948dada681390f435`)

Originais 1o por sha256 integral: RELATORIO
`0fe7da1ba1f8ef5f0b7ca3b61454903be88d72fb149f4b0c3c66be330fbecc7f`,
MANIFESTO
`53d9a62b41dd097f38cab87b31ed99f707620db8845da9c3e3d6938546180bf2`
(**15/15** entradas conferindo contra o disco), brief de decisão
`4eaced86e8098fd5876dedbe7218ac68823d1c950ca6e2cf344558db2109b413`,
RECEITA
`412b2227ee882d4c35d8cf633ab9b8392b6d0be4baf58a1bb34895d9bb736a10`,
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
Baseline herdada 1o: dirs 806, adoção 50, sem checkpoint 756,
validador v3 50/50 (legado 8/schema 38/ausente 4; geradores v3 26/
v2 4/sem campo 20), marcador v3 1/1 nas adoções novas desde 1n→1o
(20/20 nas janelas), saúde 28 DONE/22 em andamento/39 manuais,
ensaio leve de deriva 10/10 (fontes 13/13, nascimento atual, `plan`
determinístico; 22/22 da 1m herdado), rollback `revert`, aviso
BRIEF≠params na perna persistindo.

## Medido nesta frente

- **Varredura somente leitura comparável à 1o, validador v3**
  (`out/varredura.json` sha256
  `d2289270cca17ee94154a680f19a1e91a70daa092539590304be77c5b81c0ec9`,
  `.md` `e0efca65026d1fae21385b1e59857220384fb49546a216efac04a9514c6585bf`,
  `out/saude.json`
  `d4bdfd1e59e5e25dc7a07d46271fb3f559c4fd78fc2a3be5c166e75e9f89afeb`;
  snapshot 181 arquivos de estado; **janela não limpa**: 3 frentes
  vivas fecharam durante a leitura — `checkpoint.json` mudou e
  `DONE` surgiu em `infra-render-slot-ack-2i-2026-12-14`,
  `peca-pelve-v13-2026-12-14` e `titjob-bracos-v6-2026-12-14`):
  dirs 806→**809** (+3), adoção válida 50→**53** (+3), sem
  checkpoint 756→**756** (0), brief sem
  checkpoint/colisões/órfãos/forks no topo/IDs duplicados **0**.
  Nenhuma adoção sumiu (`sumidas_vs_1o` []).
- **Validador v3 (auditoria) 53/53 ok**; formatos legado **8**,
  schema **41** (1o: 38), ausente **4**; geradores: v3 **29**
  (1o: 26), v2 4, sem campo 20; biblioteca-origem reconhecida sem
  falso positivo, nenhum `ORIGEM.json` solto. Avisos nomeados nas
  mesmas 13 frentes da 1o, incl. objetivo BRIEF≠params em
  `perna-titjob-prioridade-2026-12-14` (**persiste**; dono corrige
  pela receita, frente viva não tocada).
- **Marcador de nascimento:** adoções novas nominais desde a 1o =
  **3** (esta frente, `infra-render-slot-ack-2i-2026-12-14`,
  `rosto-prioridade-v2-2026-12-14`), todas com `gerar_frente/3` —
  **marcador v3 3/3**; somando as janelas medidas (20/20 até a 1o +
  3/3), **23/23**. Leitura por mtime de `front.json` pós-1o: 4
  frentes, 4 v3 / 0 v2 / 0 sem marcador (inclui edição de etapas de
  `circulo-preto-barriga-titjob-2026-12-14`, já adotada — por isso a
  contagem nominal é a leitura principal). Pós-1g por mtime: 34
  (29 v3 / 2 v2 / 3 sem).
- **Saúde resumida** (stat/parse, nenhuma saída hasheada; saídas
  declaradas 673.385.464 B por stat): 53 frentes, **32 concluídas
  (DONE)** (1o: 28), 21 em andamento (incl. esta frente, ainda sem
  DONE no instante da leitura), 0 checkpoint ilegível, 0 saída de
  etapa concluída ausente, 35 manuais pendentes (1o: 39). Como 3
  frentes fecharam durante a varredura, a saúde é mistura do
  instante da leitura de cada frente, não um retrato simultâneo.
- **Ensaio descartável leve de deriva: 10/10**
  (`resultados/ensaio_descartavel.json` sha256
  `1e79b885a6d3f16c3e2f883c4e9e2cdb8ca30718f2fafe6ee03c6f8907c9e233`,
  tmp removido e conferido ausente; sem Godot/render; biblioteca/
  verificador **não** copiados/forkados/montados — verificador
  importado por spec somente leitura). Folha simulada = recomendados
  da 1o, marcada `SIMULADA_NAO_DECISAO`, decidido_por = ninguém.
  Casos: folha simulada completa não-decisão; inventário sha sem
  deriva; fontes reais **13/13** sem deriva; nascimento atual com
  `PYTHONPATH` scratch exit 0; marcador `gerar_frente/3`; sem fork
  de biblioteca na frente nascida; `--validar --estrito` ok sem
  avisos; `plan` exit 0 determinístico 2x; origem importada =
  scratch atual; tmp removido. Não repete o 22/22 da 1m nem os
  10/10 da 1n/1o (pós-troca/sombreamento/fnmatch/commit/`revert`
  herdados, com as fontes que os sustentam conferidas sem deriva).
- **Brief de decisão atualizado + receita 1p, sem integrar**
  (`out/brief_decisao_atualizado.md` sha256
  `19562c364692bd8f893ddff1fb4d28520b2d335c17154078bca3feb689287399`,
  `RECEITA_COMMIT_FUTURO.md`
  `4d5e8d242bcaba40f51b84133c09b845026fc86af23f2a48c3fd3cc0a03a5f7a`):
  D1–D7 inalteradas, baseline pré = 1o com auditoria 1p ao lado,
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
- Godot, processo de import: pasta ignorada também não é exportada
  com o projeto (reduz o PCK) — mas isso é a pasta do `.gdignore`,
  não prova a interação com `include_filter` amplo nem cobre os
  `.py` soltos:
  https://docs.godotengine.org/en/latest/tutorials/assets_pipeline/import_process.html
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
  de nascimento: 3/3 é leitura do marcador nas adoções novas
  **nominais** vs `ok_dirs` da 1o, não certidão. Diferente da 1o, a
  janela **não foi limpa** (3 frentes fecharam durante a leitura),
  então saúde/DONE são mistura de instantes; adoção/marcador não
  dependem disso (front.json/BRIEF lidos). Saúde por stat/parse não
  prova hash de saída — isso é o `plan` da própria frente.
- O ensaio leve prova **ausência de deriva** nas fontes e no
  nascimento atual, não o destino real: export/PCK do Godot e
  `.gdignore` no editor (D6 — modelo fnmatch da 1m **não**
  substitui a listagem do PCK), repo/branch/push reais (D1/D2/D4)
  e a troca do texto do kit que o coordenador cola (D5) continuam
  conferências obrigatórias da execução real. Folha simulada não é
  decisão — tratar o ensaio como aprovação seria o erro a evitar.
- Marcador 23/23 nas janelas não garante a próxima: o gargalo segue
  o texto que o coordenador cola; é o marcador no artefato que mede.
  A troca de `PYTHONPATH` segue o momento de maior risco de
  regressão **silenciosa** (D5): caminho velho primeiro não falha,
  só importa a biblioteca errada — daí a conferência de origem na
  receita (reconferida na 1p para o estado atual).
- O aviso BRIEF≠params da perna persiste e só o dono corrige (mudar
  `params` refaz a chave de todas as etapas; alinhar o BRIEF ao
  params não refaz — ver receita). Nada foi corrigido por terceiros.

## Aprendizado

- Nada derivou desde a 1o: fontes do pacote 13/13, inventário sha
  idêntico, adoção/marcador subindo limpos (53/53, 3/3 — desta vez
  com nascimento alheio de verdade na janela, não só a própria
  frente —, schema 38→41, nenhuma sumida). O ensaio leve de deriva
  segue substituindo repetir o 22/22 inteiro a cada auditoria —
  mecanismo herdado + fontes conferidas bastam enquanto o destino
  espera a folha. A janela não-limpa (3 DONE surgindo durante a
  leitura) não invalida adoção/marcador, mas obriga declarar a
  saúde como mistura de instantes.
- O que falta para integrar continua não sendo mecanismo nem
  adoção — é a folha D1–D7 real e a conferência de export/PCK (D6)
  no repo escolhido. A baseline 1o (e a auditoria 1p ao lado) é o
  número contra o qual a varredura pós-integração prova que a troca
  de `PYTHONPATH` não regrediu nada.
