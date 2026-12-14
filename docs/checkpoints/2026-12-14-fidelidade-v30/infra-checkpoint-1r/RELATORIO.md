# Relatório — infraestrutura 1r: auditoria desde 1q + pacote D1–D7 (deriva)

Frente scratch `infra-checkpoint-auditoria-1r-2026-12-14`,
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
`3e3fb5aff84e8cceea15a9e90ae40239574e9efd22570c4724419dca8459b4f6`)

Originais 1q por sha256 integral: RELATORIO
`b1e791db313048579ec12d298fc6d360c83e5cd7c1ab6be6a47c9529583e6687`,
MANIFESTO
`9307c78a4a2664c076ef6d32b5a680cad316a5bad0bdfbaa15a43d5f2a350dcf`
(**15/15** entradas conferindo contra o disco), brief de decisão
`c98f768e9aa3b7a6a017367568f4e69f4d9edfc7d610e8a591c6b9444eb58297`,
RECEITA
`ac93ab61fa01404f98407676b7cde49b6951c7108297bf462c889633de3e23f0`,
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
Baseline herdada 1q: dirs 814, adoção 58, sem checkpoint 756,
validador v3 58/58 (legado 8/schema 46/ausente 4; geradores v3 34/
v2 4/sem campo 20), marcador v3 5/5 nas adoções novas desde 1p→1q
(28/28 nas janelas), saúde 36 DONE/22 em andamento/40 manuais,
ensaio leve de deriva 10/10 (fontes 13/13, nascimento atual, `plan`
determinístico; 22/22 da 1m herdado), rollback `revert`, aviso
BRIEF≠params na perna persistindo.

## Medido nesta frente

- **Varredura somente leitura comparável à 1q, validador v3**
  (`out/varredura.json` sha256
  `e1fa2831e37732f8e22072fe5ca36b1fbacb00188c7b88ac44243d2f2aee83b0`,
  `.md` `271d13dc829657e6632e37cfeed84cb00e67cf59470c3012de8f90b979e125f1`,
  `out/saude.json`
  `bd8ab0d398b18685e21ec73008ae237807aa64d5b804ba5ce041deeb8459f043`;
  snapshot 210 arquivos de estado; **janela limpa**: nenhum arquivo
  de estado mudado/novo durante a leitura — como na 1q):
  dirs 814→**816** (+2), adoção válida 58→**60** (+2), sem
  checkpoint 756→**756** (0), brief sem
  checkpoint/colisões/órfãos/forks no topo/IDs duplicados **0**.
  Nenhuma adoção sumiu (`sumidas_vs_1q` []).
- **Validador v3 (auditoria) 60/60 ok**; formatos legado **8**,
  schema **48** (1q: 46), ausente **4**; geradores: v3 **36**
  (1q: 34), v2 4, sem campo 20; biblioteca-origem reconhecida sem
  falso positivo, nenhum `ORIGEM.json` solto. Avisos nomeados nas
  mesmas 13 frentes da 1q, incl. objetivo BRIEF≠params em
  `perna-titjob-prioridade-2026-12-14` (**persiste**; dono corrige
  pela receita, frente viva não tocada).
- **Marcador de nascimento:** adoções novas nominais desde a 1q =
  **2** (esta frente, `infra-render-slot-ack-2k-2026-12-14`), todas
  com `gerar_frente/3` — **marcador v3 2/2**; somando as janelas
  medidas (28/28 até a 1q + 2/2), **30/30**. Leitura por mtime de
  `front.json` pós-1q: 4 frentes, 4 v3 / 0 v2 / 0 sem marcador
  (inclui edições de `circulo-preto-barriga-titjob-2026-12-14` e
  `panties-pele-v12-2026-12-14`, já adotadas — por isso a contagem
  nominal é a leitura principal). Pós-1g por mtime: 41 (36 v3 / 2
  v2 / 3 sem).
- **Saúde resumida** (stat/parse, nenhuma saída hasheada; saídas
  declaradas 805.000.596 B por stat): 60 frentes, **39 concluídas
  (DONE)** (1q: 36), 21 em andamento (incl. esta frente, ainda sem
  DONE no instante da leitura), 0 checkpoint ilegível, 0 saída de
  etapa concluída ausente, 38 manuais pendentes (1q: 40).
- **Ensaio descartável leve de deriva: 10/10**
  (`resultados/ensaio_descartavel.json` sha256
  `85fe419ee3eb401a665fe7c6bc9557e1817efb3a003cf879cfc17ab52c728bf0`,
  tmp removido e conferido ausente; sem Godot/render; biblioteca/
  verificador **não** copiados/forkados/montados — verificador
  importado por spec somente leitura). Folha simulada = recomendados
  da 1q, marcada `SIMULADA_NAO_DECISAO`, decidido_por = ninguém.
  Casos: folha simulada completa não-decisão; inventário sha sem
  deriva; fontes reais **13/13** sem deriva; nascimento atual com
  `PYTHONPATH` scratch exit 0; marcador `gerar_frente/3`; sem fork
  de biblioteca na frente nascida; `--validar --estrito` ok sem
  avisos; `plan` exit 0 determinístico 2x; origem importada =
  scratch atual; tmp removido. Não repete o 22/22 da 1m nem os
  10/10 da 1n/1o/1p/1q (pós-troca/sombreamento/fnmatch/commit/`revert`
  herdados, com as fontes que os sustentam conferidas sem deriva).
- **Brief de decisão atualizado + receita 1r, sem integrar**
  (`out/brief_decisao_atualizado.md` sha256
  `3d4875817efe412cc7dd8ec017276f24badc579ee5a0515cdbe628d89476100e`,
  `RECEITA_COMMIT_FUTURO.md`
  `7cbc1002643ac8c58b5146ca01ec9c9cb0eaf75606d48a74b0751c5b081684d4`):
  D1–D7 inalteradas, baseline pré = 1q com auditoria 1r ao lado,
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
  de nascimento: 2/2 é leitura do marcador nas adoções novas
  **nominais** vs `ok_dirs` da 1q, não certidão. Desta vez a janela
  foi **limpa** (snapshot 210, sem mudança durante a leitura), mas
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
- Marcador 30/30 nas janelas não garante a próxima: o gargalo segue
  o texto que o coordenador cola; é o marcador no artefato que mede.
  A troca de `PYTHONPATH` segue o momento de maior risco de
  regressão **silenciosa** (D5): caminho velho primeiro não falha,
  só importa a biblioteca errada — daí a conferência de origem na
  receita (reconferida na 1r para o estado atual).
- O aviso BRIEF≠params da perna persiste e só o dono corrige (mudar
  `params` refaz a chave de todas as etapas; alinhar o BRIEF ao
  params não refaz — ver receita). Nada foi corrigido por terceiros.

## Aprendizado

- Nada derivou desde a 1q: fontes do pacote 13/13, inventário sha
  idêntico, adoção/marcador subindo limpos (60/60, 2/2 com um
  nascimento alheio na janela além desta frente, schema 46→48,
  nenhuma sumida). O ensaio leve de deriva segue substituindo
  repetir o 22/22 inteiro a cada auditoria — mecanismo herdado +
  fontes conferidas bastam enquanto o destino espera a folha.
  Manuais pendentes 40→38 acompanham frentes fechando (DONE
  36→39); não confundir com regressão.
- O que falta para integrar continua não sendo mecanismo nem
  adoção — é a folha D1–D7 real e a conferência de export/PCK (D6)
  no repo escolhido. A baseline 1q (e a auditoria 1r ao lado) é o
  número contra o qual a varredura pós-integração prova que a troca
  de `PYTHONPATH` não regrediu nada.
