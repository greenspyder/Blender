# Brief de decisão atualizado — destino do checkpoint (1w, sem integrar)

Estado: **destino `tools/checkpoint_frentes/` pendente, nada
integrado** (sem commit/push/fetch/clone no repo real; frentes
vivas/`proj-hibana`/protegidos intocados; biblioteca/verificador não
copiados/forkados nem montados na 1w). Atualiza o brief 1v (sha256
`aa8b058ba411b5e41cb8de3b3587612d86f61d5a4746e99cc9c1d43b86e540cb`)
com a auditoria desde a 1v e o ensaio leve de deriva. **A folha
simulada do ensaio não é decisão** (`SIMULADA_NAO_DECISAO`,
decidido_por = ninguém). Sem folha real preenchida, a receita
**não roda** e nenhum export/PCK/repo/push é presumido. Registro
Lucas: H16 perfeito, bico tL rejeitado/vestido ok, prioridades
perna/braços/mãos/rosto/círculo, commits pequenos graduais
só verificados autorizados, sem commit feio — ritmo
autorizado no jogo, **não** folha D1–D7 preenchida.

## O que mudou desde a 1v (medido na 1w, somente leitura)

- Baseline 1v: dirs **835**, adoção **78**, sem checkpoint 757,
  validador v3 **77/78** (legado 8, schema 66, ausente 4; geradores
  v3 54, v2 4, sem campo 20), marcador nas adoções novas desde a 1u
  **3/3** (48/48 janelas), saúde 53 DONE / 25 em andamento / 45
  manuais, ensaio descartável leve de deriva 10/10 (fontes 13/13,
  nascimento atual, `plan` determinístico; 22/22 da 1m herdado),
  rollback `revert`, janela **limpa** (snapshot 277, 0 mudanças
  alheias), único problema `titjob-squeeze-v28-2026-12-14` DONE sem
  etapa manual, v30 fechou DONE declarando sem render/sem julgamento
  na rodada, v31 etapa manual declarada viva na leitura.
- Medido na 1w: dirs 835→**838** (+3), adoção 78→**81** (+3), sem
  checkpoint 757→**757** (0), nenhuma sumida; validador v3 **80/81**
  (legado 8, schema 66→**69**, ausente 4; geradores v3 54→**57**,
  v2 4, sem campo 20) — único problema segue
  `titjob-squeeze-v28-2026-12-14` sem etapa manual de julgamento
  visual, **fechada (DONE)** sem correção nela mesma; a
  `titjob-squeeze-v31-2026-12-14` **fechou DONE** com
  `04_julgamento_visual` manual marcada, declarando sem render/sem
  julgamento visual na rodada — sem presumir olhar feito, mesmo
  padrão da v29/v30; a nova `titjob-squeeze-v32-2026-12-14` nasceu
  com etapa manual de julgamento declarada, validador ok (viva no
  instante da leitura); marcador nas adoções novas nominais desde a
  1v **3/3 v3** (esta frente +
  `checkpoints-graduais-rodada3-fidelidade-v30-2026-12-14` +
  `titjob-squeeze-v32-2026-12-14`) — **51/51** somando as janelas
  medidas anteriores (48/48 até a 1v); saúde no instante da
  varredura 57 DONE / 24 em andamento (incl. esta frente, ainda sem
  DONE na leitura) / 43 manuais pendentes;
  colisões/órfãos/brief sem checkpoint/IDs duplicados/forks no topo
  **0**; aviso BRIEF≠params da perna **persiste** nas mesmas 13
  frentes com avisos (frente DONE; não reabrir só pelo aviso).
  Janela da varredura **não limpa** desta vez: snapshot de 291
  arquivos de estado, 1 mudança alheia durante a leitura
  (`titjob-squeeze-v32-2026-12-14/checkpoint.json`, frente viva).
- **Ensaio descartável leve de deriva: 10/10** (folha simulada =
  recomendados da 1v; tmp removido e conferido ausente; sem
  Godot/render; biblioteca/verificador **não** copiados/forkados/
  montados): inventário sha sem deriva, fontes reais **13/13**,
  nascimento atual com `PYTHONPATH` scratch (marcador
  `gerar_frente/3`, sem fork, `--validar --estrito` ok sem avisos),
  `plan` exit 0 determinístico 2x, origem importada = scratch
  atual. Não repete o 22/22 da 1m nem os 10/10 da 1n/1o/1p/1q/1r/1s/1t/1u/1v —
  pós-troca/sombreamento/fnmatch/commit/rollback ficam herdados,
  sem deriva nas fontes que os sustentam.
- Não provado: export/PCK real do Godot e `.gdignore` no editor
  (D6 — modelo fnmatch da 1m não substitui; interação
  `.gdignore` × `include_filter` amplo só se prova exportando/listando
  o PCK no repo real), repo/branch/push reais (D1/D2/D4), troca do
  texto do kit que o coordenador cola (D5 — mecanismo provado, texto
  não), varredura pós-integração.

## Riscos export / PYTHONPATH (inalterados desde a 1v, sem deriva)

- **`PYTHONPATH` (D5):** o risco não é falhar alto — é **vencer
  silencioso o caminho velho**. Com os dois caminhos vivos,
  `python -m checkpoint_frentes` importa o primeiro do
  `PYTHONPATH` sem aviso (provado na 1m, exit 0 nos dois sentidos).
  Mitigação ensaiada: nunca os dois vivos; conferência de origem
  (`find_spec('checkpoint_frentes').origin` / `ckpt.__file__`
  começando pelo destino esperado) na primeira frente pós-troca e
  em qualquer dúvida — a 1w reconferiu a origem atual = scratch;
  chamar o gerador pelo caminho direto
  (`<repo>/tools/gerar_frente.py`) ancora `sys.path[0]` em `tools/`
  e protege o nascimento mesmo com `PYTHONPATH` velho — mas `-m`
  continua dependente da ordem.
- **Export (D6):** `.gdignore` vazio cobre só
  `tools/checkpoint_frentes/` (12 arquivos); os 2 `.py` soltos do D7
  ficam fora dele. No modelo fnmatch da 1m (fontes sem deriva na
  1n/1o/1p/1q/1r/1s/1t/1u/1v/1w), um preset com `include_filter="*.json"` alcançaria
  `ORIGEM.json` + 2 templates sob o `.gdignore`, e `"*.py"`
  alcançaria 9 arquivos — se o Godot real honra o `.gdignore` contra
  o include, só o PCK listado prova. `exclude_filter="tools/*"`
  cobre 14/14 no modelo e é a mitigação barata se qualquer arquivo
  vazar (decisão D6c, não ajuste silencioso). Arquivos começando com
  ponto nunca entram no export (o próprio `.gdignore` não vaza).
  Nenhuma decisão/export é presumido nesta frente.

## Decisões a preencher (inalteradas; recomendado = ensaiado)

| # | Decisão | Recomendado (ensaiado em descartável) | Risco residual |
|---|---|---|---|
| D1 | Repo de destino | (a) repo do jogo, se `tools/` ficar fora do export (D6); senão (b) repo separado | Ensaio não prova o repo real nem o export. |
| D2 | Branch | (b) branch nova só p/ infra, merge depois | Merge segue decisão separada. |
| D3 | Quem executa | (b) agente infra dedicado, janela exclusiva, coordenador conferindo `git status --porcelain` | Corrida com frente viva no mesmo repo. |
| D4 | Push | (a) commit local, push após varredura pós-integração ≥ baseline 1v (auditoria 1w ao lado) | Push torna rollback público (`revert`). |
| D5 | `PYTHONPATH` | (a) `<repo>/tools` no texto do kit, mesmo movimento, nunca os dois vivos + conferência de origem | Sombreamento silencioso provado (1m); nascimento pós-troca ensaiado, texto do kit não. |
| D6 | `.gdignore`/export | (a) `.gdignore` vazio (já no inventário) + conferir export/PCK; (c) `exclude_filter="tools/*"` só se vazar | **Não provado em descartável** — conferência obrigatória no repo real, incl. `.py` soltos e `include_filter` amplo. |
| D7 | Gerador v3 + verificador | (a) `tools/gerar_frente.py` + `tools/verificar_inventario.py`, fora do pacote de 13 itens | Ensaiado (1m): staged exato de 15 arquivos, nascimento pelo gerador do destino. |

## Folha de decisão real (preencher e colar na receita antes de executar)

```
D1 repo: ____  D2 branch: ____  D3 executor: ____  D4 push: ____
D5 PYTHONPATH: ____  D6 .gdignore/export: ____  D7 gerador/verificador: ____
Decidido por: ____  Data: ____  Baseline varredura pré: 1v (dirs 835, adoção 78, validador 77/78, marcador v3 3/3 desde 1u); auditoria 1w: dirs 838, adoção 81, validador 80/81, marcador 3/3 desde 1v
```

Inventário fechado inalterado: 12 arquivos (66.631 B) + snippet
(327 B) = 13 itens, `PACOTE_DESTINO.json` sha256
`b66a8b67ae089ccb0dd6d920142c33e60d05bd09eb9f04fc0ce2293ad41d46c2`
(conferir antes de copiar: verificador prova disco=inventário, não
autenticidade). Corpo, quando aplicável: validar SEM ROUPA escondendo
`dress_001*`+`panties_001*`, nunca `body_010*`; V30 lado a lado com
o jogo na mesma pose/enquadramento do vídeo ou declarar sem
equivalente direto; print isolado não basta; portão `max_local`;
Lucas/PC/S25 portão final. H16 perfeito, bico tL rejeitado, vestido ok,
prioridades perna/braços/mãos/rosto/círculo — infra não compete
render com as prioridades. Commits graduais só verificados, sem
commit feio, não preenchem esta folha; não 0.2.
