# Relatório — infraestrutura 1ad: auditoria desde 1ac + pacote D1–D7 (deriva)

Frente scratch `infra-checkpoint-auditoria-1ad-2026-12-14`,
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
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`
(nunca fork). **Somente leitura/offline: sem integração/commit/push/
fetch/clone/render/Godot, frentes vivas intocadas, biblioteca/
verificador não copiados/forkados nem montados** (ensaio leve sem
montagem; tmp removido e conferido ausente). Destino
`tools/checkpoint_frentes/` continua **pendente** da folha D1–D7 real
— o ensaio usou folha **simulada**, que não é decisão nem autoriza
executar/exportar/PCK/repo/push. Nenhuma decisão/export presumido;
D1–D7 **não preenchidas**. Corpo, quando aplicável: validação
**SEM ROUPA**; V30 lado a lado com o jogo na mesma pose/
enquadramento do vídeo ou declarar sem equivalente direto; print
isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Fontes conferidas (etapa 01, `out/fontes.json` sha256
`423571ef3c748438725aadfb05cb267bfa36df42762da294f7ca1d0bda3aaecb`)

Originais 1ac por sha256 integral (conferem com a base verificada do
coordenador): RELATORIO
`c6e18f8dfb1afc6ef971056330b827831cfe688def3da3aaa53bc05dbdb834ce`,
brief de decisão
`ae18425442a2db51c518afe6ad6feb4b7cb38bda64511c914ae1d1e57ea5a93c`,
RECEITA
`a53861b91ae6220747bf761b21e2de207032198d86997c654c7f8976768b548f`,
MANIFESTO
`45704711a1220b454c1240f59e02f76ad28d44d78ad4512ec90fdb1ea614050f`
(**15/15** entradas conferindo contra o disco), checkpoint 1ac
`9901772ead24462c4cb0ae6b89460dec1405dcd96e8cfd9dc1ffb8773d5c63d8`,
DONE 1ac
`f080f253496ceb132043f6edc3afbd93817c7d71ac6866a09616e4c9e4e6fd15`,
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
Também relido `RELATORIO_VERIFICACAO.md` do pipeline-iteracao
(caos 44 SIGKILL, saídas byte-idênticas, plano por ganho: ponte
corrigida + watchdog → fila como único caminho de render →
folha/veredito sobre comparador real com passe de ID →
orquestrador; armadilha `--headless`, partida real 15–29 s sob
contenção). Baseline herdada 1ac: dirs 867, adoção 110, sem
checkpoint 757, validador v3 109/110 (legado 8/schema 98/ausente 4;
geradores v3 86/v2 4/sem campo 20), marcador v3 3/3 nas adoções
novas desde 1ab (80/80 nas janelas), saúde 86 DONE/24 em
andamento/42 manuais, ensaio leve de deriva 10/10 (fontes 13/13,
nascimento atual, `plan` determinístico; 22/22 da 1m herdado),
rollback `revert`, único problema histórico
`titjob-squeeze-v28-2026-12-14` DONE sem etapa manual, v35 com etapa
manual declarada e validador ok viva, aviso BRIEF≠params na perna
persistindo, janela da 1ac **não limpa** (snapshot 410, 4
mudados/2 novos).

## Medido nesta frente

- **Varredura somente leitura comparável à 1ac, validador v3**
  (`out/varredura.json` sha256
  `c39893d41fe064eab2852bd47fb8866f9f2ae5b455c740cee15966e355148eba`,
  `.md` `bde7a7fa3f777336bf1feb43b38d017e088c00712f169be13f9e6aa44741b034`,
  `out/saude.json`
  `b118210dba8f9233958f284d256bf48408e92d0cb35653c89e58ef4cc527d7ff`;
  snapshot 426 arquivos de estado; **janela não limpa**:
  3 mudados, 0 novos alheios durante a leitura — mudados
  `boca-blow-v17-2026-12-14/checkpoint.json`,
  `infra-folha-veredito-id-3d-2026-12-14/checkpoint.json` e
  `peca-pelve-v15-2026-12-14/checkpoint.json`, frentes vivas
  escrevendo durante a leitura): dirs 867→**871** (+4), adoção
  válida 110→**114** (+4), sem checkpoint 757→**757** (0),
  brief sem checkpoint/colisões/órfãos/forks no topo/IDs duplicados
  **0**. Nenhuma adoção sumiu (`sumidas_vs_1ac` []).
- **Validador v3 (auditoria) 113/114 ok** — o único problema continua
  sendo o histórico `titjob-squeeze-v28-2026-12-14`, "frente de corpo
  sem etapa manual de julgamento visual (risco de anunciar sem
  olhar)". Medido sem presumir: a v28 segue **fechada (DONE,
  3 etapas)** sem correção nela mesma, e terceiro não reescreve
  frente fechada. A sucessora `titjob-squeeze-v35-2026-12-14` segue
  viva em andamento na leitura (só `01_fontes` concluída;
  `04_julgamento_visual` manual pendente) e validador ok — etapa
  declarada ≠ olhar presumido; olhar futuro SEM ROUPA, V30 lado a
  lado na mesma pose/enquadramento ou declarar sem equivalente
  direto, print isolado não basta, `max_local`, Lucas/PC/S25 final.
  Formatos legado **8**, schema **102** (1ac: 98), ausente **4**;
  geradores: v3 **90** (1ac: 86), v2 4, sem campo 20;
  biblioteca-origem reconhecida sem falso positivo, nenhum
  `ORIGEM.json` solto. Avisos nomeados nas mesmas 13 frentes da 1ac,
  incl. objetivo BRIEF≠params em
  `perna-titjob-prioridade-2026-12-14` (**persiste**; frente DONE —
  não reabrir só pelo aviso, anotar e deixar; dono corrige se um dia
  reabrir).
- **Marcador de nascimento:** adoções novas nominais desde a 1ac =
  **4** (esta frente, `circulo-preto-barriga-titjob-v9-2026-12-14`
  — fechada DONE na leitura com `03_julgamento_visual` manual
  marcada —, `infra-folha-veredito-id-3d-2026-12-14` viva e
  `infra-render-slot-ack-2s-2026-12-14` declarada ainda sem
  `checkpoint.json` na leitura), todas com `gerar_frente/3` —
  **marcador v3 4/4**; somando as janelas medidas (80/80 até a 1ac
  + 4/4), **84/84**. Leitura por mtime de `front.json` pós-corte da
  1ac: 5 frentes, 5 v3 / 0 v2 / 0 sem marcador — a quinta é
  `nadegas-costura-v15-2026-12-14`, já adoção na 1ac, com
  `front.json` editado 18:41:50 UTC, logo após o corte (18:41:28
  UTC): mtime é proxy e edição de etapas também move, por isso a
  contagem nominal contra o conjunto de adoção da 1ac (não contra
  `ok_dirs`, para a v28 não ser recontada como nova) é a que vale,
  sem dupla contagem. Pós-1g por mtime: 95 (90 v3 / 2 v2 / 3 sem).
- **Saúde resumida** (stat/parse, nenhuma saída hasheada; saídas
  declaradas 1.230.843.270 B por stat): 114 frentes, **90 concluídas
  (DONE)** (1ac: 86), 24 em andamento (incl. esta frente, ainda sem
  DONE no instante da leitura), 0 checkpoint ilegível, 0 saída de
  etapa concluída ausente, 43 manuais pendentes (1ac: 42).
- **Ensaio descartável leve de deriva: 10/10**
  (`resultados/ensaio_descartavel.json` sha256
  `b1602e4b9ebca83e3c8cef432a9d0134f3995049aedda20f0be2ed3f664aa047`,
  tmp removido e conferido ausente; sem Godot/render; biblioteca/
  verificador **não** copiados/forkados/montados — verificador
  importado por spec somente leitura). Folha simulada = recomendados
  da 1ac, marcada `SIMULADA_NAO_DECISAO`, decidido_por = ninguém.
  Casos: folha simulada completa não-decisão; inventário sha sem
  deriva; fontes reais **13/13** sem deriva; nascimento atual com
  `PYTHONPATH` scratch exit 0; marcador `gerar_frente/3`; sem fork
  de biblioteca na frente nascida; `--validar --estrito` ok sem
  avisos; `plan` exit 0 determinístico 2x; origem importada =
  scratch atual; tmp removido. Não repete o 22/22 da 1m nem os
  10/10 da 1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x/1y/1z/1aa/1ab/1ac
  (pós-troca/sombreamento/fnmatch/commit/`revert` herdados, com as
  fontes que os sustentam conferidas sem deriva).
- **Brief de decisão atualizado + receita 1ad, sem integrar**
  (`out/brief_decisao_atualizado.md`, `RECEITA_COMMIT_FUTURO.md`;
  hashes no `MANIFESTO.json`): D1–D7 inalteradas e **não
  preenchidas**, baseline pré = 1ac com auditoria 1ad ao lado, riscos
  export/`PYTHONPATH` nomeados com mitigação ensaiada (nunca os dois
  caminhos vivos + conferência de origem; gerador pelo caminho
  direto; `exclude_filter="tools/*"` como D6c se vazar) e o
  não-provado por decisão. Sem folha real, a receita não roda.
  Julgamentos do Lucas (H16 perfeito, bico tL rejeitado/vestido ok,
  prioridades) e commits graduais só verificados não mudam D1–D7:
  são direção/ritmo no repo do jogo, não decisão de destino do
  checkpoint nem folha preenchida.

## Referências profissionais (pesquisa 2026-12-14, citadas desde a 1aa)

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
  de nascimento: 4/4 é leitura do marcador nas adoções novas
  **nominais** vs o conjunto de adoção da 1ac, não certidão (a
  nadegas-v15, já adoção na 1ac, editou o `front.json` logo após o
  corte e aparece na leitura por mtime sem ser nova). Janela **não
  limpa** nesta leitura (snapshot 426, 3 mudados/0 novos alheios —
  frentes vivas escrevendo durante a leitura) — saúde e validador
  são o instante da leitura de cada frente, e frentes vivas podem
  já ter mudado depois. Saúde por stat/parse não prova hash de
  saída — isso é o `plan` da própria frente.
- **Problema do validador (113/114) segue histórico da v28:** ela
  terminou DONE sem julgamento visual declarado; a correção veio nas
  sucessoras v29, v30, v31, v32, v33 e v34 (etapa manual presente e
  marcada; v33 declarando explicitamente sem render/sem julgamento
  visual na rodada) e se manteve na v35 (etapa manual declarada,
  frente viva em andamento, julgamento ainda pendente). Não
  confundir declaração corrigida/declarada/marcada com julgamento
  feito, nem reabrir/reescrever a v28 por terceiros. Não é deriva
  do pacote: fontes 13/13 e nascimento atual seguem sem deriva.
- O ensaio leve prova **ausência de deriva** nas fontes e no
  nascimento atual, não o destino real: export/PCK do Godot e
  `.gdignore` no editor (D6 — modelo fnmatch da 1m **não**
  substitui a listagem do PCK), repo/branch/push reais (D1/D2/D4)
  e a troca do texto do kit que o coordenador cola (D5) continuam
  conferências obrigatórias da execução real. Folha simulada não é
  decisão — tratar o ensaio como aprovação seria o erro a evitar.
  A autorização de commits graduais só verificados não preenche
  D1–D7 nem autoriza esta frente a commitar o pacote.
- Marcador 84/84 nas janelas não garante a próxima: o gargalo segue
  o texto que o coordenador cola; é o marcador no artefato que mede.
  A troca de `PYTHONPATH` segue o momento de maior risco de
  regressão **silenciosa** (D5): caminho velho primeiro não falha,
  só importa a biblioteca errada — daí a conferência de origem na
  receita (reconferida na 1ad para o estado atual).
- O aviso BRIEF≠params da perna persiste com a frente DONE; só o
  dono corrige se reabrir (mudar `params` refaz a chave de todas as
  etapas; alinhar o BRIEF ao params não refaz — ver receita). Nada
  foi corrigido por terceiros.

## Aprendizado

- Pacote sem deriva desde a 1ac (fontes 13/13, inventário sha
  idêntico, adoção/marcador subindo: 114 adoções, 4/4 v3, schema
  98→102, nenhuma sumida, sem checkpoint estável em 757) e o steer
  se manteve: circulo-v9 nasceu com julgamento visual manual
  declarado e marcado. O custo continua registrado na v28, que
  fechou DONE sem a etapa. Marcador de nascimento ≠ frente bem
  declarada; etapa declarada/marcada ≠ olhar feito — as próprias
  v29/v30/v31/v32/v33 declaram isso.
- Janela não limpa (snapshot 426, 3 mudados/0 novos alheios) nesta
  leitura, como na 1ac: registrar o estado nomeado em vez de fingir
  snapshot atômico — quando não limpa, dizer não limpa com o
  snapshot e os arquivos que provam. A nadegas-v15 mostra o outro
  lado: edição de `front.json` logo após o corte infla a leitura
  por mtime (5) sem inflar a nominal (4) — contagem contra o
  conjunto de adoção, não contra o relógio.
- O que falta para integrar continua não sendo mecanismo nem
  adoção — é a folha D1–D7 real e a conferência de export/PCK (D6)
  no repo escolhido. A baseline 1ac (e a auditoria 1ad ao lado) é o
  número contra o qual a varredura pós-integração prova que a troca
  de `PYTHONPATH` não regrediu nada — com a ressalva nomeada do
  problema 113/114, que é histórico da v28, não da troca.
