# Relatório — infraestrutura 1t: auditoria desde 1s + pacote D1–D7 (deriva)

Frente scratch `infra-checkpoint-auditoria-1t-2026-12-14`,
ROSE/Hibana 0.0.10 rumo 0.1 (não 0.2; infra offline/baixa prioridade,
sem competir render com as prioridades). Registro Lucas: **H16
perfeito** (não iterar no peito), **bico tL rejeitado** (voltar ao
anterior), **vestido ok**, prioridades **perna/braços/mãos/rosto/
círculo preto na barriga da titjob**, e **commits pequenos graduais
verificados autorizados (2026-12-14 14:50 BRT), sem commit feio**
(renderizar/olhar antes de empurrar) — nada disso tocado e esta
frente não commita. Nasceu pelo gerador v3 da 1g
(`~/workspace/scratch/infra-checkpoint-identidade-origem-2026-12-14/scripts/gerar_frente_v3.py`,
marcador `gerar_frente/3`), validada `--validar --estrito` ok/schema
sem avisos, 6 etapas com checkpoint, biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
**Sem integração/commit/push/fetch/clone, frentes vivas intocadas,
biblioteca/verificador não copiados/forkados nem montados** (ensaio
leve sem montagem; tmp removido e conferido ausente). Destino
`tools/checkpoint_frentes/` continua **pendente** da folha D1–D7 real
— o ensaio usou folha **simulada**, que não é decisão nem autoriza
executar/exportar/PCK/repo/push. Nenhuma decisão/export presumido.

## Fontes conferidas (etapa 01, `out/fontes.json` sha256
`cb01ac36db3a8671b57abc67f0989cc118a32ef2f9a4dd3bbb8bbd0066b300ad`)

Originais 1s por sha256 integral: RELATORIO
`93edf620591225462fe155fb65653b96a84797e60447e161a070bf050a44f185`,
MANIFESTO
`e6aac37124e213fe4265165ad32029c8efdad55c15115e87b7f44ab915b2e4e1`
(**15/15** entradas conferindo contra o disco), brief de decisão
`97b383560bb94560d585b9589f4af7e7bb0a43a33f9a1fee55c6b8abccef9578`,
RECEITA
`c162ba70ec8f1e2f6fe12e4d306c241aa0c490111a97ee230f941912d068eff4`,
checkpoint 1s
`40134d2c791000350de1efc51d5b9ecaad514188f3ce5abc94f39d6255b74e90`,
DONE 1s
`09d8f5f9c5563370309c12fe0936195d75f48bb4c3fa8f32872b5b9367279862`,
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
Baseline herdada 1s: dirs 820, adoção 64, sem checkpoint 756,
validador v3 63/64 (legado 8/schema 52/ausente 4; geradores v3 40/
v2 4/sem campo 20), marcador v3 4/4 nas adoções novas desde 1r→1s
(34/34 nas janelas), saúde 41 DONE/23 em andamento/41 manuais,
ensaio leve de deriva 10/10 (fontes 13/13, nascimento atual, `plan`
determinístico; 22/22 da 1m herdado), rollback `revert`, problema
novo `titjob-squeeze-v28` sem julgamento visual manual, aviso
BRIEF≠params na perna persistindo, janela da 1s **não limpa**
(snapshot 226, 1 checkpoint alheio mudado durante a leitura).

## Medido nesta frente

- **Varredura somente leitura comparável à 1s, validador v3**
  (`out/varredura.json` sha256
  `dc972a1fab69345bfaf1f47464d497d454bc4c4577cca7e2ba98203e18c91df6`,
  `.md` `f7112c58266a798f54dcf582eefcf84944285a9baab9273e28e6c5740de50de5`,
  `out/saude.json`
  `fb20cb3cab63a7e28f87e1132481f3e84a16f218764a10782c017ccc366a2f07`;
  snapshot 249 arquivos de estado; **janela limpa desta vez**:
  nenhum arquivo de estado alheio mudou/nasceu durante a leitura —
  contraste com a janela não limpa da 1s; saúde continua retrato do
  instante de cada frente): dirs 820→**827** (+7), adoção válida
  64→**71** (+7), sem checkpoint 756→**756** (0), brief sem
  checkpoint/colisões/órfãos/forks no topo/IDs duplicados **0**.
  Nenhuma adoção sumiu (`sumidas_vs_1s` []).
- **Validador v3 (auditoria) 70/71 ok** — o único problema continua
  sendo `titjob-squeeze-v28-2026-12-14`, "frente de corpo sem etapa
  manual de julgamento visual (risco de anunciar sem olhar)".
  Medido sem presumir: a v28 **fechou (DONE)** com as mesmas 3
  etapas (`01_rebase_offline` cmd, `02_receita_interface` manual,
  `03_relatorio` manual) — não foi corrigida nela mesma, e terceiro
  não reescreve frente fechada. A sucessora
  `titjob-squeeze-v29-2026-12-14`, que recebeu o steer, **corrigiu
  a declaração**: 5 etapas incluindo `04_julgamento_visual`
  **manual** (pendente na leitura; instrução declara sem
  render/sem julgamento visual nesta rodada, julgamento futuro sem
  roupa/V30 lado a lado/perfil/`max_local`/Lucas final), validador
  **ok, sem problemas nem avisos**, schema, marcador v3. Ou seja: o
  steer funcionou na declaração da v29; o olhar de verdade continua
  sendo a etapa manual pendente dela — marcador/validador provam
  declaração, não provam que alguém olhou. Formatos legado **8**,
  schema **59** (1s: 52), ausente **4**; geradores: v3 **47**
  (1s: 40), v2 4, sem campo 20; biblioteca-origem reconhecida sem
  falso positivo, nenhum `ORIGEM.json` solto. Avisos nomeados nas
  mesmas 13 frentes da 1s, incl. objetivo BRIEF≠params em
  `perna-titjob-prioridade-2026-12-14` (**persiste**; frente agora
  DONE — não reabrir só pelo aviso, anotar e deixar; dono corrige
  se um dia reabrir).
- **Marcador de nascimento:** adoções novas nominais desde a 1s =
  **7** (esta frente, `checkpoints-graduais-fidelidade-v30-2026-12-14`,
  `circulo-preto-barriga-titjob-v2-2026-12-14`,
  `decisoes-lucas-v18-2026-12-14`,
  `infra-render-slot-ack-2m-2026-12-14`,
  `pacote-decisao-v17-2026-12-14`,
  `titjob-squeeze-v29-2026-12-14`), todas com `gerar_frente/3` —
  **marcador v3 7/7**; somando as janelas medidas (34/34 até a 1s
  + 7/7), **41/41**. Leitura por mtime de `front.json` pós-1s: as
  mesmas 7, 7 v3 / 0 v2 / 0 sem marcador. Pós-1g por mtime: 52
  (47 v3 / 2 v2 / 3 sem). Contagem nominal contra o conjunto de
  adoção da 1s (não contra `ok_dirs`, para a v28 não ser recontada
  como nova).
- **Saúde resumida** (stat/parse, nenhuma saída hasheada; saídas
  declaradas 905.071.421 B por stat): 71 frentes, **47 concluídas
  (DONE)** (1s: 41), 24 em andamento (incl. esta frente, ainda sem
  DONE no instante da leitura), 0 checkpoint ilegível, 0 saída de
  etapa concluída ausente, 45 manuais pendentes (1s: 41 — sobe com
  frentes novas em andamento, não é regressão por si só).
- **Ensaio descartável leve de deriva: 10/10**
  (`resultados/ensaio_descartavel.json` sha256
  `232006c2d2d4c395eaba8b3c2388e561343e6b2906434be115ce6fa9f49b01d2`,
  tmp removido e conferido ausente; sem Godot/render; biblioteca/
  verificador **não** copiados/forkados/montados — verificador
  importado por spec somente leitura). Folha simulada = recomendados
  da 1s, marcada `SIMULADA_NAO_DECISAO`, decidido_por = ninguém.
  Casos: folha simulada completa não-decisão; inventário sha sem
  deriva; fontes reais **13/13** sem deriva; nascimento atual com
  `PYTHONPATH` scratch exit 0; marcador `gerar_frente/3`; sem fork
  de biblioteca na frente nascida; `--validar --estrito` ok sem
  avisos; `plan` exit 0 determinístico 2x; origem importada =
  scratch atual; tmp removido. Não repete o 22/22 da 1m nem os
  10/10 da 1n/1o/1p/1q/1r/1s (pós-troca/sombreamento/fnmatch/commit/
  `revert` herdados, com as fontes que os sustentam conferidas sem
  deriva).
- **Brief de decisão atualizado + receita 1t, sem integrar**
  (`out/brief_decisao_atualizado.md`, `RECEITA_COMMIT_FUTURO.md`;
  hashes no `MANIFESTO.json`): D1–D7 inalteradas, baseline pré = 1s
  com auditoria 1t ao lado, riscos export/`PYTHONPATH` nomeados com
  mitigação ensaiada (nunca os dois caminhos vivos + conferência de
  origem; gerador pelo caminho direto; `exclude_filter="tools/*"`
  como D6c se vazar) e o não-provado por decisão. Sem folha real, a
  receita não roda. Commits graduais verificados do Lucas não mudam
  D1–D7: são autorização de ritmo no repo do jogo, não decisão de
  destino do checkpoint nem folha preenchida.

## Referências profissionais (pesquisa 2026-12-14)

- Godot, organização do projeto: `.gdignore` **vazio** numa pasta
  impede importar o conteúdo dela, esconde do FileSystem dock e
  bloqueia `load()`/`preload()` dali; conteúdo é ignorado, sem
  patterns tipo `.gitignore` — cobre só a subpasta, não os `.py`
  soltos em `tools/`:
  https://docs.godotengine.org/en/4.2/tutorials/best_practices/project_organization.html
- Godot, processo de importação (latest): ignorar uma pasta também
  faz o conteúdo não ser exportado com o projeto, reduzindo o PCK —
  reforça o D6a, mas não dispensa listar o PCK real nem cobre os
  `.py` soltos fora da subpasta ignorada:
  https://docs.godotengine.org/en/latest/tutorials/assets_pipeline/import_process.html
- Godot, export: dois filtros no preset — o primeiro inclui arquivos
  não-recurso (`.txt`, `.json`, `.csv`) no export, o segundo exclui
  por tipo; arquivos/pastas começando com ponto nunca entram no PCK.
  É esse `include_filter` amplo que o modelo fnmatch da 1m mede
  contra os 14 arquivos de `tools/`; a interação real com
  `.gdignore` só a listagem do PCK prova:
  https://docs.godotengine.org/pl/4.x/_sources/tutorials/export/exporting_projects.rst.txt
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
  de nascimento: 7/7 é leitura do marcador nas adoções novas
  **nominais** vs o conjunto de adoção da 1s, não certidão. Desta
  vez a janela foi limpa (snapshot 249, 0 mudanças alheias durante
  a leitura), ao contrário da 1s — mesmo assim saúde é o instante
  da leitura de cada frente. Saúde por stat/parse não prova hash de
  saída — isso é o `plan` da própria frente.
- **Problema do validador (70/71) fechou sem correção na v28:** ela
  terminou DONE sem julgamento visual declarado; a correção veio na
  sucessora v29 (etapa manual presente, pendente, sem render nesta
  rodada por instrução declarada). Não confundir declaração
  corrigida com julgamento feito, nem reabrir/reescrever a v28 por
  terceiros. Não é deriva do pacote: fontes 13/13 e nascimento
  atual seguem sem deriva.
- O ensaio leve prova **ausência de deriva** nas fontes e no
  nascimento atual, não o destino real: export/PCK do Godot e
  `.gdignore` no editor (D6 — modelo fnmatch da 1m **não**
  substitui a listagem do PCK), repo/branch/push reais (D1/D2/D4)
  e a troca do texto do kit que o coordenador cola (D5) continuam
  conferências obrigatórias da execução real. Folha simulada não é
  decisão — tratar o ensaio como aprovação seria o erro a evitar.
  A autorização de commits graduais verificados (Lucas 14:50) não
  preenche D1–D7 nem autoriza esta frente a commitar o pacote.
- Marcador 41/41 nas janelas não garante a próxima: o gargalo segue
  o texto que o coordenador cola; é o marcador no artefato que mede.
  A troca de `PYTHONPATH` segue o momento de maior risco de
  regressão **silenciosa** (D5): caminho velho primeiro não falha,
  só importa a biblioteca errada — daí a conferência de origem na
  receita (reconferida na 1t para o estado atual).
- O aviso BRIEF≠params da perna persiste com a frente DONE; só o
  dono corrige se reabrir (mudar `params` refaz a chave de todas as
  etapas; alinhar o BRIEF ao params não refaz — ver receita). Nada
  foi corrigido por terceiros.

## Aprendizado

- Pacote sem deriva desde a 1s (fontes 13/13, inventário sha
  idêntico, adoção/marcador subindo: 71 adoções, 7/7 v3, schema
  52→59, nenhuma sumida, janela limpa) e o steer da v29 funcionou
  onde importa: a sucessora nasceu com julgamento visual manual
  declarado e validador ok. O custo ficou registrado na v28, que
  fechou DONE sem a etapa — a auditoria pegou antes do anúncio da
  sucessora, mas não reescreve história fechada. Marcador de
  nascimento ≠ frente bem declarada; etapa declarada ≠ olhar feito.
- O que falta para integrar continua não sendo mecanismo nem
  adoção — é a folha D1–D7 real e a conferência de export/PCK (D6)
  no repo escolhido. A baseline 1s (e a auditoria 1t ao lado) é o
  número contra o qual a varredura pós-integração prova que a troca
  de `PYTHONPATH` não regrediu nada — com a ressalva nomeada do
  problema 70/71, que é histórico da v28, não da troca.
