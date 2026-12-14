# Brief de decisão atualizado — destino do checkpoint (1v, sem integrar)

Estado: **destino `tools/checkpoint_frentes/` pendente, nada
integrado** (sem commit/push/fetch/clone no repo real; frentes
vivas/`proj-hibana`/protegidos intocados; biblioteca/verificador não
copiados/forkados nem montados na 1v). Atualiza o brief 1u (sha256
`39dcc9c6a18075052efa568e931df2849d81d67121fdb82b679cefd70b098cae`)
com a auditoria desde a 1u e o ensaio leve de deriva. **A folha
simulada do ensaio não é decisão** (`SIMULADA_NAO_DECISAO`,
decidido_por = ninguém). Sem folha real preenchida, a receita
**não roda** e nenhum export/PCK/repo/push é presumido. Registro
Lucas: H16 perfeito, bico tL rejeitado/vestido ok, prioridades
perna/braços/mãos/rosto/círculo, commits pequenos graduais
verificados autorizados 2026-12-14 14:50 BRT sem commit feio — ritmo
autorizado no jogo, **não** folha D1–D7 preenchida.

## O que mudou desde a 1u (medido na 1v, somente leitura)

- Baseline 1u: dirs **831**, adoção **75**, sem checkpoint 756,
  validador v3 **74/75** (legado 8, schema 63, ausente 4; geradores
  v3 51, v2 4, sem campo 20), marcador nas adoções novas desde a 1t
  **4/4** (45/45 janelas), saúde 51 DONE / 24 em andamento / 44
  manuais, ensaio descartável leve de deriva 10/10 (fontes 13/13,
  nascimento atual, `plan` determinístico; 22/22 da 1m herdado),
  rollback `revert`, janela **não limpa** (snapshot 265, 1 mudança
  alheia), v28 fechou DONE sem corrigir, v29 corrigiu a declaração e
  fechou DONE sem render/sem julgamento na rodada, v30 etapa manual
  pendente.
- Medido na 1v: dirs 831→**835** (+4), adoção 75→**78** (+3), sem
  checkpoint 756→**757** (+1), nenhuma sumida; validador v3 **77/78**
  (legado 8, schema 63→**66**, ausente 4; geradores v3 51→**54**,
  v2 4, sem campo 20) — único problema: `titjob-squeeze-v28-2026-12-14`
  sem etapa manual de julgamento visual, segue **fechada (DONE)**
  sem correção nela mesma; a `titjob-squeeze-v30-2026-12-14`
  **fechou DONE** com `04_julgamento_visual` manual marcada,
  declarando sem render/sem julgamento visual na rodada — sem
  presumir olhar feito, mesmo padrão da v29; a nova
  `titjob-squeeze-v31-2026-12-14` nasceu com etapa manual de
  julgamento declarada, validador ok (viva no instante da leitura);
  marcador nas adoções novas nominais desde a 1u
  **3/3 v3** (esta frente + `infra-render-slot-ack-2n-2026-12-14` +
  `titjob-squeeze-v31-2026-12-14`)
  — **48/48** somando as janelas medidas anteriores (45/45 até a 1u);
  saúde no instante da varredura 53 DONE / 25 em andamento (incl.
  esta frente, ainda sem DONE na leitura) / 45 manuais pendentes;
  colisões/órfãos/brief sem checkpoint/IDs duplicados/forks no topo
  **0**; aviso BRIEF≠params da perna **persiste** nas mesmas 13
  frentes com avisos (frente DONE; não reabrir só pelo aviso).
  Janela da varredura **limpa** desta vez: snapshot de 277
  arquivos de estado, 0 mudanças alheias durante a leitura.
- **Ensaio descartável leve de deriva: 10/10** (folha simulada =
  recomendados da 1u; tmp removido e conferido ausente; sem
  Godot/render; biblioteca/verificador **não** copiados/forkados/
  montados): inventário sha sem deriva, fontes reais **13/13**,
  nascimento atual com `PYTHONPATH` scratch (marcador
  `gerar_frente/3`, sem fork, `--validar --estrito` ok sem avisos),
  `plan` exit 0 determinístico 2x, origem importada = scratch
  atual. Não repete o 22/22 da 1m nem os 10/10 da 1n/1o/1p/1q/1r/1s/1t/1u —
  pós-troca/sombreamento/fnmatch/commit/rollback ficam herdados,
  sem deriva nas fontes que os sustentam.
- Não provado: export/PCK real do Godot e `.gdignore` no editor
  (D6 — modelo fnmatch da 1m não substitui; interação
  `.gdignore` × `include_filter` amplo só se prova exportando/listando
  o PCK no repo real), repo/branch/push reais (D1/D2/D4), troca do
  texto do kit que o coordenador cola (D5 — mecanismo provado, texto
  não), varredura pós-integração.

## Riscos export / PYTHONPATH (inalterados desde a 1u, sem deriva)

- **`PYTHONPATH` (D5):** o risco não é falhar alto — é **vencer
  silencioso o caminho velho**. Com os dois caminhos vivos,
  `python -m checkpoint_frentes` importa o primeiro do
  `PYTHONPATH` sem aviso (provado na 1m, exit 0 nos dois sentidos).
  Mitigação ensaiada: nunca os dois vivos; conferência de origem
  (`find_spec('checkpoint_frentes').origin` / `ckpt.__file__`
  começando pelo destino esperado) na primeira frente pós-troca e
  em qualquer dúvida — a 1v reconferiu a origem atual = scratch;
  chamar o gerador pelo caminho direto
  (`<repo>/tools/gerar_frente.py`) ancora `sys.path[0]` em `tools/`
  e protege o nascimento mesmo com `PYTHONPATH` velho — mas `-m`
  continua dependente da ordem.
- **Export (D6):** `.gdignore` vazio cobre só
  `tools/checkpoint_frentes/` (12 arquivos); os 2 `.py` soltos do D7
  ficam fora dele. No modelo fnmatch da 1m (fontes sem deriva na
  1n/1o/1p/1q/1r/1s/1t/1u/1v), um preset com `include_filter="*.json"` alcançaria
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
| D4 | Push | (a) commit local, push após varredura pós-integração ≥ baseline 1u (auditoria 1v ao lado) | Push torna rollback público (`revert`). |
| D5 | `PYTHONPATH` | (a) `<repo>/tools` no texto do kit, mesmo movimento, nunca os dois vivos + conferência de origem | Sombreamento silencioso provado (1m); nascimento pós-troca ensaiado, texto do kit não. |
| D6 | `.gdignore`/export | (a) `.gdignore` vazio (já no inventário) + conferir export/PCK; (c) `exclude_filter="tools/*"` só se vazar | **Não provado em descartável** — conferência obrigatória no repo real, incl. `.py` soltos e `include_filter` amplo. |
| D7 | Gerador v3 + verificador | (a) `tools/gerar_frente.py` + `tools/verificar_inventario.py`, fora do pacote de 13 itens | Ensaiado (1m): staged exato de 15 arquivos, nascimento pelo gerador do destino. |

## Folha de decisão real (preencher e colar na receita antes de executar)

```
D1 repo: ____  D2 branch: ____  D3 executor: ____  D4 push: ____
D5 PYTHONPATH: ____  D6 .gdignore/export: ____  D7 gerador/verificador: ____
Decidido por: ____  Data: ____  Baseline varredura pré: 1u (dirs 831, adoção 75, validador 74/75, marcador v3 4/4 desde 1t); auditoria 1v: dirs 835, adoção 78, validador 77/78, marcador 3/3 desde 1u
```

Inventário fechado inalterado: 12 arquivos (66.631 B) + snippet
(327 B) = 13 itens, `PACOTE_DESTINO.json` sha256
`b66a8b67ae089ccb0dd6d920142c33e60d05bd09eb9f04fc0ce2293ad41d46c2`
(conferir antes de copiar: verificador prova disco=inventário, não
autenticidade). Corpo, quando aplicável: validar sem roupa escondendo
`dress_001*`+`panties_001*`, nunca `body_010*`; portão
`max_local`/Lucas final. H16 perfeito, bico tL rejeitado, vestido ok,
prioridades perna/braços/mãos/rosto/círculo — infra não compete
render com as prioridades. Commits graduais verificados (Lucas
14:50) sem commit feio não preenchem esta folha.
