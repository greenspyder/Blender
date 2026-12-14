# Relatório — infraestrutura 1x: auditoria desde 1w + pacote D1–D7 (deriva)

Frente scratch `infra-checkpoint-auditoria-1x-2026-12-14`,
ROSE/Hibana 0.0.10 rumo 0.1 (não 0.2; infra offline/baixa prioridade,
sem competir render com as prioridades). Registro Lucas: **H16
perfeito** (não iterar no peito), **bico tL rejeitado** (voltar ao
anterior), **vestido ok**, prioridades **perna/braços/mãos/rosto/
círculo preto na barriga da titjob**, e **commits pequenos graduais
só verificados autorizados, sem commit feio** (renderizar/olhar
antes de empurrar) — nada disso tocado e esta frente não commita.
Nasceu pelo gerador v3 da 1g
(`~/workspace/scratch/infra-checkpoint-identidade-origem-2026-12-14/scripts/gerar_frente_v3.py`,
marcador `gerar_frente/3`), validada `--validar --estrito` ok/schema
sem avisos, 6 etapas com checkpoint (02_implementacao e 05_docs
manuais declaradas), biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
**Somente leitura/offline: sem integração/commit/push/fetch/clone/
render/Godot, frentes vivas intocadas, biblioteca/verificador não
copiados/forkados nem montados** (ensaio leve sem montagem; tmp
removido e conferido ausente). Destino `tools/checkpoint_frentes/`
continua **pendente** da folha D1–D7 real — o ensaio usou folha
**simulada**, que não é decisão nem autoriza
executar/exportar/PCK/repo/push. Nenhuma decisão/export presumido.
Corpo, quando aplicável: validação **SEM ROUPA**; V30 lado a lado
com o jogo na mesma pose/enquadramento do vídeo ou declarar sem
equivalente direto; print isolado não basta; portão `max_local`;
Lucas/PC/S25 portão final.

## Fontes conferidas (etapa 01, `out/fontes.json` sha256
`d6772a90033d5de64a78f201a643de33f303c4d05c0205ce82050d8a3017abef`)

Originais 1w por sha256 integral (conferem com a base verificada do
coordenador): RELATORIO
`6cc3e27c2ed4ccccf690b54f9b622d4fd7fe375202f737f213b06731614b136a`,
MANIFESTO
`b417c3460c3e4c6552d634db6eaa829a39ffe778e1d4d3532add7a33e69494d4`
(**15/15** entradas conferindo contra o disco), brief de decisão
`542570fe7327592bfbc4f79b565db76d56f4d687c90530ccf381adc11bff0bc2`,
RECEITA
`5c90c368a8aca62c52779fb75952f177e75775f045efc5bb9c8b42643913958b`,
checkpoint 1w
`99baef3e75d2a353319cd36f464e5b08096d9819c247e93bf8e92447797dcb03`,
DONE 1w
`ee1a85a783bb5049b43a38c0031b2857a9dd174937882180b7c1107289bb06d2`,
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
Também relidos `RELATORIO_VERIFICACAO.md` do pipeline-iteracao
(caos 44 SIGKILL, saídas byte-idênticas, plano por ganho: ponte
corrigida + watchdog → fila como único caminho de render →
folha/veredito sobre comparador real com passe de ID →
orquestrador; armadilha `--headless`, partida real 15–29 s sob
contenção) e o README/RELATORIO da biblioteca única.
Baseline herdada 1w: dirs 838, adoção 81, sem checkpoint 757,
validador v3 80/81 (legado 8/schema 69/ausente 4; geradores v3 57/
v2 4/sem campo 20), marcador v3 3/3 nas adoções novas desde 1v→1w
(51/51 nas janelas), saúde 57 DONE/24 em andamento/43 manuais,
ensaio leve de deriva 10/10 (fontes 13/13, nascimento atual, `plan`
determinístico; 22/22 da 1m herdado), rollback `revert`, único
problema `titjob-squeeze-v28` DONE sem etapa manual, v31 fechou
DONE declarando sem render/sem julgamento visual na rodada, v32
nasceu com etapa manual declarada viva na leitura, aviso
BRIEF≠params na perna persistindo, janela da 1w **não limpa**
(snapshot 291, 1 mudança alheia na v32).

## Medido nesta frente

- **Varredura somente leitura comparável à 1w, validador v3**
  (`out/varredura.json` sha256
  `d555553af17e30a2108ae941a751e18312a48779645d9f1c6694acf6b4ba3433`,
  `.md` `3a0897103a3d89b33cc43cc8af9200812257f24fe3ab1ce5315789c6427a52ed`,
  `out/saude.json`
  `fd746ebd8324b1fa4f9e2669aa03a1c39138bc8711e7be623ec1d87e1990c21f`;
  snapshot 318 arquivos de estado; **janela limpa desta vez**:
  0 mudanças alheias durante a leitura — contraste com a janela
  não limpa da 1w): dirs 838→**845** (+7),
  adoção válida 81→**88** (+7), sem checkpoint 757→**757** (0),
  brief sem checkpoint/colisões/órfãos/forks no topo/IDs duplicados
  **0**. Nenhuma adoção sumiu (`sumidas_vs_1w` []).
- **Validador v3 (auditoria) 87/88 ok** — o único problema continua
  sendo `titjob-squeeze-v28-2026-12-14`, "frente de corpo sem etapa
  manual de julgamento visual (risco de anunciar sem olhar)".
  Medido sem presumir: a v28 segue **fechada (DONE, 3 etapas)** sem
  correção nela mesma, e terceiro não reescreve frente fechada. A
  `titjob-squeeze-v32-2026-12-14`, que na 1w tinha etapa manual
  declarada e estava viva, agora fechou (DONE, 5 etapas incluindo a
  manual marcada); o `out/julgamento.md` dela declara **sem
  render/sem compilação/sem julgamento visual nesta rodada**
  (equivalência/auditoria estática não é julgamento visual; olhar
  futuro SEM ROUPA, V30 lado a lado na mesma pose/enquadramento ou
  declarar sem equivalente direto, print isolado não basta,
  `max_local`, Lucas/PC/S25 final) — declaração e marcação corretas,
  olhar de verdade ainda futuro, mesmo padrão da v29/v30/v31. A nova
  `titjob-squeeze-v33-2026-12-14` nasceu com
  `04_julgamento_visual` manual declarada e validador ok (frente
  viva, ainda em andamento no instante da leitura — o retrato é do
  instante, não certidão). Formatos legado **8**, schema **76**
  (1w: 69), ausente **4**; geradores: v3 **64** (1w: 57), v2 4, sem
  campo 20; biblioteca-origem reconhecida sem falso positivo,
  nenhum `ORIGEM.json` solto. Avisos nomeados nas mesmas 13 frentes
  da 1w, incl. objetivo BRIEF≠params em
  `perna-titjob-prioridade-2026-12-14` (**persiste**; frente DONE —
  não reabrir só pelo aviso, anotar e deixar; dono corrige se um dia
  reabrir).
- **Marcador de nascimento:** adoções novas nominais desde a 1w =
  **7** (esta frente,
  `checkpoints-graduais-rodada4-fidelidade-v30-2026-12-14`,
  `checkpoints-graduais-rodada5-fidelidade-v30-2026-12-14`,
  `circulo-preto-barriga-titjob-v3-2026-12-14`,
  `infra-render-slot-ack-2o-2026-12-14`, `peca-pelve-v15-2026-12-14`,
  `titjob-squeeze-v33-2026-12-14`), todas com `gerar_frente/3` —
  **marcador v3 7/7**; somando as janelas medidas (51/51 até a 1w +
  7/7), **58/58**. Leitura por mtime de `front.json` pós-1w: 8
  frentes (as 7 novas + 1 edição de frente já adotada:
  `saia-v6-2026-12-14`, marcador v2 antigo), 7 v3 / 1 v2 / 0 sem
  marcador. Pós-1g por mtime: 69 (64 v3 / 2 v2 / 3 sem). Contagem
  nominal contra o conjunto de adoção da 1w (não contra `ok_dirs`,
  para a v28 não ser recontada como nova).
- **Saúde resumida** (stat/parse, nenhuma saída hasheada; saídas
  declaradas 1.184.985.145 B por stat): 88 frentes, **64 concluídas
  (DONE)** (1w: 57), 24 em andamento (incl. esta frente, ainda sem
  DONE no instante da leitura), 0 checkpoint ilegível, 0 saída de
  etapa concluída ausente, 44 manuais pendentes (1w: 43).
- **Ensaio descartável leve de deriva: 10/10**
  (`resultados/ensaio_descartavel.json` sha256
  `5af9e14c72bed08e51416f419119d64e92bf7e73b1996d6d5aac0ed239258003`,
  tmp removido e conferido ausente; sem Godot/render; biblioteca/
  verificador **não** copiados/forkados/montados — verificador
  importado por spec somente leitura). Folha simulada = recomendados
  da 1w, marcada `SIMULADA_NAO_DECISAO`, decidido_por = ninguém.
  Casos: folha simulada completa não-decisão; inventário sha sem
  deriva; fontes reais **13/13** sem deriva; nascimento atual com
  `PYTHONPATH` scratch exit 0; marcador `gerar_frente/3`; sem fork
  de biblioteca na frente nascida; `--validar --estrito` ok sem
  avisos; `plan` exit 0 determinístico 2x; origem importada =
  scratch atual; tmp removido. Não repete o 22/22 da 1m nem os
  10/10 da 1n/1o/1p/1q/1r/1s/1t/1u/1v/1w (pós-troca/sombreamento/
  fnmatch/commit/`revert` herdados, com as fontes que os sustentam
  conferidas sem deriva).
- **Brief de decisão atualizado + receita 1x, sem integrar**
  (`out/brief_decisao_atualizado.md`, `RECEITA_COMMIT_FUTURO.md`;
  hashes no `MANIFESTO.json`): D1–D7 inalteradas e **não
  preenchidas**, baseline pré = 1w com auditoria 1x ao lado, riscos
  export/`PYTHONPATH` nomeados com mitigação ensaiada (nunca os dois
  caminhos vivos + conferência de origem; gerador pelo caminho
  direto; `exclude_filter="tools/*"` como D6c se vazar) e o
  não-provado por decisão. Sem folha real, a receita não roda.
  Julgamentos do Lucas (H16 perfeito, bico tL rejeitado/vestido ok,
  prioridades) e commits graduais só verificados não mudam D1–D7:
  são direção/ritmo no repo do jogo, não decisão de destino do
  checkpoint nem folha preenchida.

## Referências profissionais (pesquisa 2026-12-14, citadas desde a 1w)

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
  **nominais** vs o conjunto de adoção da 1w, não certidão. Desta
  vez a janela **foi limpa** (snapshot 318, 0 mudanças alheias), ao
  contrário da 1w — saúde e validador são o instante da leitura de
  cada frente, e frentes vivas (ex. `titjob-squeeze-v33-2026-12-14`)
  podem já ter mudado depois. Saúde por stat/parse não prova hash de
  saída — isso é o `plan` da própria frente.
- **Problema do validador (87/88) segue histórico da v28:** ela
  terminou DONE sem julgamento visual declarado; a correção veio nas
  sucessoras v29, v30, v31 e v32 (etapa manual presente e marcada,
  com declaração explícita de sem render/sem julgamento visual na
  rodada) e se manteve na v33 (etapa manual declarada, frente viva).
  Não confundir declaração corrigida/marcada com julgamento feito,
  nem reabrir/reescrever a v28 por terceiros. Não é deriva do
  pacote: fontes 13/13 e nascimento atual seguem sem deriva.
- O ensaio leve prova **ausência de deriva** nas fontes e no
  nascimento atual, não o destino real: export/PCK do Godot e
  `.gdignore` no editor (D6 — modelo fnmatch da 1m **não**
  substitui a listagem do PCK), repo/branch/push reais (D1/D2/D4)
  e a troca do texto do kit que o coordenador cola (D5) continuam
  conferências obrigatórias da execução real. Folha simulada não é
  decisão — tratar o ensaio como aprovação seria o erro a evitar.
  A autorização de commits graduais só verificados não preenche
  D1–D7 nem autoriza esta frente a commitar o pacote.
- Marcador 58/58 nas janelas não garante a próxima: o gargalo segue
  o texto que o coordenador cola; é o marcador no artefato que mede.
  A troca de `PYTHONPATH` segue o momento de maior risco de
  regressão **silenciosa** (D5): caminho velho primeiro não falha,
  só importa a biblioteca errada — daí a conferência de origem na
  receita (reconferida na 1x para o estado atual).
- O aviso BRIEF≠params da perna persiste com a frente DONE; só o
  dono corrige se reabrir (mudar `params` refaz a chave de todas as
  etapas; alinhar o BRIEF ao params não refaz — ver receita). Nada
  foi corrigido por terceiros.

## Aprendizado

- Pacote sem deriva desde a 1w (fontes 13/13, inventário sha
  idêntico, adoção/marcador subindo: 88 adoções, 7/7 v3, schema
  69→76, nenhuma sumida, sem checkpoint estável em 757) e o steer se
  manteve: v32 fechou com a declaração corrigida e a v33 nasceu com
  julgamento visual manual declarado. O custo continua registrado na
  v28, que fechou DONE sem a etapa. Marcador de nascimento ≠ frente
  bem declarada; etapa declarada/marcada ≠ olhar feito — as próprias
  v29/v30/v31/v32 declaram isso.
- Janela limpa (snapshot 318, 0 mudanças) depois da janela não limpa
  da 1w confirma que os dois estados são o comportamento esperado
  com frentes vivas nascendo: registrar o estado nomeado em vez de
  fingir snapshot atômico.
- O que falta para integrar continua não sendo mecanismo nem
  adoção — é a folha D1–D7 real e a conferência de export/PCK (D6)
  no repo escolhido. A baseline 1w (e a auditoria 1x ao lado) é o
  número contra o qual a varredura pós-integração prova que a troca
  de `PYTHONPATH` não regrediu nada — com a ressalva nomeada do
  problema 87/88, que é histórico da v28, não da troca.
