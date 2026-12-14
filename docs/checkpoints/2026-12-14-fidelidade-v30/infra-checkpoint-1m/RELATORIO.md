# Relatório — infraestrutura 1m: auditoria desde 1l + pacote D1–D7 (export/PYTHONPATH)

Frente scratch `infra-checkpoint-auditoria-1m-2026-12-14`,
ROSE/Hibana 0.0.10 rumo 0.1 (não 0.2; infra offline/baixa prioridade,
sem competir render com perna/braços/mãos/rosto/círculo; H16 perfeito,
tL rejeitado, vestido ok — nada disso tocado). Nasceu pelo gerador v3
da 1g (marcador `gerar_frente/3`), validada `--estrito` ok/schema sem
avisos, 6 etapas com checkpoint, biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
**Sem integração/commit/push/fetch/clone, frentes vivas intocadas,
biblioteca/verificador não copiados/forkados** (montagem só em
descartável removido e conferido ausente). Destino
`tools/checkpoint_frentes/` continua **pendente** da folha D1–D7 real
— o ensaio usou folha **simulada**, que não é decisão nem autoriza
executar.

## Fontes conferidas (etapa 01, `out/fontes.json` sha256
`5502b141a5b9eb71eba133ee2a3be84fadee777dd9be17c378d569a781d06513`)

Originais 1l por sha256 integral: RELATORIO
`f5a14fd5a00276e24be2c61eb5ac91b4657c44d7bb19296e023bdd1b48c2a0a1`,
MANIFESTO
`35b2a6f8cc589bddfb4996e073cd30f2c3acefd4ba70e51b7456fbeaa6980110`
(**15/15** entradas conferindo contra o disco), brief de decisão
`2ae824b9dbf53efaff18dfff0b08394e72956e3671e663697693bb8330d276c9`,
RECEITA
`9061535286285bc26559f6627949369231fa1e2f25efdd98bd5328960930985c`,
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
Baseline herdada 1l: dirs 799, adoção 43, sem checkpoint 756,
validador v3 43/43 (legado 8/schema 31/ausente 4; geradores v3 19/
v2 4/sem campo 20), marcador v3 2/2 nas adoções novas desde 1j→1k
(13/13 nas janelas), saúde 19 DONE/24 em andamento/43 manuais,
ensaio descartável 19/19, unittest 19/19, rollback `revert`, aviso
BRIEF≠params na perna persistindo.

## Medido nesta frente

- **Varredura somente leitura comparável à 1l, validador v3**
  (`out/varredura.json` sha256
  `ddec48724215f409df17c59b5d88271602d8ec07bd57b5bf812fc33d817482c4`,
  `.md` `87bb7a7ae015744d07adafac80e828ee41d605871a731fc9aa6cb7da59b7af1e`,
  `out/saude.json`
  `fc31c69980944c7366196759268a49bd9c563f0ee530298795c3ee88a2ad6a53`;
  snapshot 152 arquivos de estado; **janela não limpa**: 1 arquivo
  alheio mudou durante — `infra-render-slot-rollback-fencing-2g/
  checkpoint.json`, frente viva trabalhando; nomeado, não escondido,
  nada tocado por esta frente): dirs 799→**801** (+2), adoção válida
  43→**45** (+2), sem checkpoint 756→**756** (0), brief sem
  checkpoint/colisões/órfãos/forks no topo/IDs duplicados **0**.
  Nenhuma adoção sumiu (`sumidas_vs_1l` []).
- **Validador v3 (auditoria) 45/45 ok**; formatos legado **8**,
  schema **33** (1l: 31), ausente **4**; geradores: v3 **21**
  (1l: 19), v2 4, sem campo 20; biblioteca-origem reconhecida sem
  falso positivo, nenhum `ORIGEM.json` solto. Avisos nomeados nas
  mesmas 13 frentes da 1l, incl. objetivo BRIEF≠params em
  `perna-titjob-prioridade-2026-12-14` (**persiste**; dono corrige
  pela receita, frente viva não tocada).
- **Marcador de nascimento:** adoções novas nominais desde a 1l =
  **2**, **ambas com `gerar_frente/3` — marcador v3 2/2** (esta frente
  e `infra-render-slot-rollback-fencing-2g`); somando as janelas
  medidas (13/13 até a 1l + 2/2), **15/15**. Leitura por mtime de
  `front.json` pós-1l: 5 frentes, 3 v3 / 1 v2 / 1 sem marcador
  (inclui edições de etapas de frentes já adotadas — por isso a
  contagem nominal é a leitura principal). Pós-1g por mtime: 26
  (21 v3 / 2 v2 / 3 sem).
- **Saúde resumida** (stat/parse, nenhuma saída hasheada; saídas
  declaradas 645.023.876 B por stat): 45 frentes, **23 concluídas
  (DONE)** (1l: 19), 22 em andamento, 0 checkpoint ilegível, 0 saída
  de etapa concluída ausente, 40 manuais pendentes (1l: 43 — caem
  porque frentes fecharam, não é regressão).
- **Ensaio descartável focado nos não-provados da 1l: 22/22**
  (`resultados/ensaio_descartavel.json` sha256
  `faf5a63696981406aff6bc1afa99b55999d805bd56189de52c8cbc953e36a670`,
  tmp removido e conferido ausente; sem Godot/render; verificador/
  gerador montados só no descartável). Folha simulada = recomendados
  da 1l, marcada `SIMULADA_NAO_DECISAO`, decidido_por = ninguém.
  Repo git local em tmp (sem remote): autenticidade do inventário;
  fontes reais **13/13**; montagem 12 + snippet + D7;
  inventário×disco ok; **nascimento da primeira frente pós-troca**
  com `PYTHONPATH=<repo>/tools` chamando o gerador do destino —
  exit 0, marcador `gerar_frente/3`, `--validar --estrito` ok sem
  avisos, `plan` exit 0; **sombreamento `PYTHONPATH`** em `-m`:
  scratch primeiro importa a biblioteca velha **silencioso** (exit
  0), destino primeiro importa a nova, e a origem
  (`find_spec`/`__file__`) detecta a ordem errada; **script direto**
  `tools/<script>.py` ancora `sys.path[0]=tools/` e importa o destino
  mesmo com `PYTHONPATH` velho na frente; **modelo fnmatch de
  export**: include `*.json` alcança 3 arquivos sob o `.gdignore`
  (`ORIGEM.json` + 2 templates), include `*.py` alcança 9 (incl. os
  2 soltos do D7 fora do `.gdignore`), include `*.txt` alcança 0,
  exclude `tools/*` cobre 14/14, sob `.gdignore` = 12, soltos = 2;
  `.gdignore` vazio; status/staged exatos (15 arquivos); commit
  único limpo; **rollback `git revert`** removendo destino+D7,
  histórico preservado (3 commits); `plan` de volta com `PYTHONPATH`
  scratch exit 0.
- **Brief de decisão atualizado + receita 1m, sem integrar**
  (`out/brief_decisao_atualizado.md` sha256
  `521b86e4774711efc06fb6f1aa303132854f1bd412577e64acd993f1ade2261c`,
  `RECEITA_COMMIT_FUTURO.md`
  `4c7f18c826d6dd3a178da06f4ceea72be7b8626e20e449e2b46834c6d419fc9c`):
  D1–D7 inalteradas, baseline pré = 1l com auditoria 1m ao lado,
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
  sombreamento silencioso provado no ensaio e da âncora do script
  direto; a doc alerta que `PYTHONPATH` afeta todas as versões/
  ambientes instalados:
  https://docs.python.org/3.13/library/sys_path_init.html

## Riscos e limites

- Varredura é snapshot de frentes vivas e `front.json` mtime é proxy
  de nascimento: 2/2 é leitura do marcador nas adoções novas
  **nominais** vs `ok_dirs` da 1l, não certidão. A janela teve 1
  mudança alheia (checkpoint da 2g) — os números são do instante da
  leitura, com a mudança nomeada. Saúde por stat/parse não prova
  hash de saída — isso é o `plan` da própria frente.
- O ensaio prova o **mecanismo** do nascimento pós-troca e do
  sombreamento, não o destino real: export/PCK do Godot e
  `.gdignore` no editor (D6 — modelo fnmatch **não** substitui a
  listagem do PCK), repo/branch/push reais (D1/D2/D4) e a troca do
  texto do kit que o coordenador cola (D5) continuam conferências
  obrigatórias da execução real. Folha simulada não é decisão —
  tratar o ensaio como aprovação seria o erro a evitar.
- Marcador 15/15 nas janelas não garante a próxima: o gargalo segue
  o texto que o coordenador cola; é o marcador no artefato que mede.
  A troca de `PYTHONPATH` segue o momento de maior risco de
  regressão **silenciosa** (D5): caminho velho primeiro não falha,
  só importa a biblioteca errada — daí a conferência de origem na
  receita.
- O aviso BRIEF≠params da perna persiste e só o dono corrige (mudar
  `params` refaz a chave de todas as etapas; alinhar o BRIEF ao
  params não refaz — ver receita). Nada foi corrigido por terceiros.

## Aprendizado

- Os dois não-provados que sobravam da 1l encolheram: nascimento
  pós-troca deixou de ser hipótese (gerador do destino +
  `PYTHONPATH` do destino nascem frente v3/`--estrito`/`plan` ok em
  descartável) e o risco de `PYTHONPATH` ganhou forma mensurável —
  não é erro alto, é sombreamento silencioso com exit 0, detectável
  por origem e contornável no nascimento chamando o gerador pelo
  caminho direto. O que falta para integrar não é mais mecanismo —
  é a folha D1–D7 real e a conferência de export/PCK (D6) no repo
  escolhido, para a qual o modelo fnmatch já diz onde olhar
  (`*.json`/`*.py` amplos e os 2 soltos fora do `.gdignore`).
- Adoção/proveniência seguem totais (45/45, 2/2, schema 31→33,
  nenhuma sumida): a baseline 1l (e a auditoria 1m ao lado) é o
  número contra o qual a varredura pós-integração prova que a troca
  de `PYTHONPATH` não regrediu nada.
