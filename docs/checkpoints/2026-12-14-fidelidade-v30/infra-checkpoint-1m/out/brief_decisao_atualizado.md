# Brief de decisão atualizado — destino do checkpoint (1m, sem integrar)

Estado: **destino `tools/checkpoint_frentes/` pendente, nada
integrado** (sem commit/push/fetch/clone no repo real; frentes
vivas/`proj-hibana`/protegidos intocados; biblioteca/verificador não
copiados/forkados — montagem só em descartável removido). Atualiza o
brief 1l (sha256
`2ae824b9dbf53efaff18dfff0b08394e72956e3671e663697693bb8330d276c9`)
com a auditoria desde a 1l e o ensaio focado nos não-provados
export/`PYTHONPATH`. **A folha simulada do ensaio não é decisão**
(`SIMULADA_NAO_DECISAO`, decidido_por = ninguém). Sem folha real
preenchida, a receita **não roda**.

## O que mudou desde a 1l (medido na 1m, somente leitura)

- Baseline 1l: dirs **799**, adoção **43**, sem checkpoint 756,
  validador v3 **43/43** (legado 8, schema 31, ausente 4; geradores
  v3 19, v2 4, sem campo 20), marcador nas adoções novas desde a 1k
  **2/2**, saúde 19 DONE / 24 em andamento / 43 manuais, ensaio
  descartável 19/19, unittest 19/19, rollback `revert`.
- Medido na 1m: dirs 799→**801** (+2), adoção 43→**45** (+2), sem
  checkpoint 756→**756**, nenhuma sumida; validador v3 **45/45**
  (legado 8, schema 31→**33**, ausente 4; geradores v3 19→**21**,
  v2 4, sem campo 20); marcador nas adoções novas nominais desde a
  1l **2/2 v3** (esta frente +
  `infra-render-slot-rollback-fencing-2g`) — 15/15 somando as janelas
  medidas anteriores (13/13 até a 1l); saúde 23 DONE / 22 em
  andamento / 40 manuais pendentes (manuais caem porque frentes
  fecharam; não é regressão); colisões/órfãos/brief sem
  checkpoint/IDs duplicados/forks no topo **0**; aviso BRIEF≠params
  da perna **persiste** nas mesmas 13 frentes com avisos (dono
  corrige). Janela da varredura **não** foi limpa: 1 arquivo alheio
  mudou durante (checkpoint da 2g, frente viva trabalhando) —
  nomeado no `out/varredura.json`, nada tocado por esta frente.
- **Ensaio descartável focado nos não-provados: 22/22** (folha
  simulada = recomendados da 1l; repo git local em tmp removido, sem
  remote, sem Godot/render): fontes 13/13, inventário×disco ok,
  **nascimento da primeira frente pós-troca** com
  `PYTHONPATH=<repo>/tools` (gerador do destino, marcador
  `gerar_frente/3`, `--validar --estrito` ok sem avisos, `plan`
  exit 0), **sombreamento `PYTHONPATH`** provado nos dois sentidos
  em `-m` (scratch primeiro vence silencioso com exit 0; destino
  primeiro vence; detecção por `__file__`/`find_spec` origem),
  script direto `tools/gerar_frente.py` ancora `sys.path[0]` no
  destino mesmo com `PYTHONPATH` velho na frente, **modelo fnmatch
  de filtros de export** (include `*.json` alcança 3 arquivos sob
  `.gdignore` incl. `ORIGEM.json`; include `*.py` alcança 9 incl. os
  2 soltos fora do `.gdignore`; exclude `tools/*` cobre 14/14),
  status/staged exatos (15 arquivos), commit único, rollback
  `git revert` (3 commits) e `plan` de volta com `PYTHONPATH`
  scratch.
- Não provado: export/PCK real do Godot e `.gdignore` no editor
  (D6 — modelo fnmatch não substitui; interação
  `.gdignore` × `include_filter` amplo só se prova exportando/listando
  o PCK no repo real), repo/branch/push reais (D1/D2/D4), troca do
  texto do kit que o coordenador cola (D5 — mecanismo provado, texto
  não), varredura pós-integração.

## Riscos export / PYTHONPATH (o que a 1m acrescenta)

- **`PYTHONPATH` (D5):** o risco não é falhar alto — é **vencer
  silencioso o caminho velho**. Com os dois caminhos vivos,
  `python -m checkpoint_frentes` importa o primeiro do
  `PYTHONPATH` sem aviso (provado 22/22, exit 0 nos dois sentidos).
  Mitigação ensaiada: nunca os dois vivos; conferência de origem
  (`find_spec('checkpoint_frentes').origin` / `ckpt.__file__`
  começando pelo destino esperado) na primeira frente pós-troca e
  em qualquer dúvida; chamar o gerador pelo caminho direto
  (`<repo>/tools/gerar_frente.py`) ancora `sys.path[0]` em `tools/`
  e protege o nascimento mesmo com `PYTHONPATH` velho — mas `-m`
  continua dependente da ordem.
- **Export (D6):** `.gdignore` vazio cobre só
  `tools/checkpoint_frentes/` (12 arquivos); os 2 `.py` soltos do D7
  ficam fora dele. No modelo fnmatch, um preset com
  `include_filter="*.json"` alcançaria `ORIGEM.json` + 2 templates
  sob o `.gdignore`, e `"*.py"` alcançaria 9 arquivos — se o Godot
  real honra o `.gdignore` contra o include, só o PCK listado prova.
  `exclude_filter="tools/*"` cobre 14/14 no modelo e é a mitigação
  barata se qualquer arquivo vazar (decisão D6c, não ajuste
  silencioso). Arquivos começando com ponto nunca entram no export
  (o próprio `.gdignore` não vaza).

## Decisões a preencher (inalteradas; recomendado = ensaiado)

| # | Decisão | Recomendado (ensaiado em descartável) | Risco residual |
|---|---|---|---|
| D1 | Repo de destino | (a) repo do jogo, se `tools/` ficar fora do export (D6); senão (b) repo separado | Ensaio não prova o repo real nem o export. |
| D2 | Branch | (b) branch nova só p/ infra, merge depois | Merge segue decisão separada. |
| D3 | Quem executa | (b) agente infra dedicado, janela exclusiva, coordenador conferindo `git status --porcelain` | Corrida com frente viva no mesmo repo. |
| D4 | Push | (a) commit local, push após varredura pós-integração ≥ baseline 1l | Push torna rollback público (`revert`). |
| D5 | `PYTHONPATH` | (a) `<repo>/tools` no texto do kit, mesmo movimento, nunca os dois vivos + conferência de origem | Sombreamento silencioso provado; nascimento pós-troca ensaiado, texto do kit não. |
| D6 | `.gdignore`/export | (a) `.gdignore` vazio (já no inventário) + conferir export/PCK; (c) `exclude_filter="tools/*"` só se vazar | **Não provado em descartável** — conferência obrigatória no repo real, incl. `.py` soltos e `include_filter` amplo. |
| D7 | Gerador v3 + verificador | (a) `tools/gerar_frente.py` + `tools/verificar_inventario.py`, fora do pacote de 13 itens | Ensaiado: staged exato de 15 arquivos, nascimento pelo gerador do destino. |

## Folha de decisão real (preencher e colar na receita antes de executar)

```
D1 repo: ____  D2 branch: ____  D3 executor: ____  D4 push: ____
D5 PYTHONPATH: ____  D6 .gdignore/export: ____  D7 gerador/verificador: ____
Decidido por: ____  Data: ____  Baseline varredura pré: 1l (dirs 799, adoção 43, marcador v3 2/2 desde 1k); auditoria 1m: dirs 801, adoção 45, marcador 2/2 desde 1l
```

Inventário fechado inalterado: 12 arquivos (66.631 B) + snippet
(327 B) = 13 itens, `PACOTE_DESTINO.json` sha256
`b66a8b67ae089ccb0dd6d920142c33e60d05bd09eb9f04fc0ce2293ad41d46c2`
(conferir antes de copiar: verificador prova disco=inventário, não
autenticidade). Corpo, quando aplicável: validar sem roupa escondendo
`dress_001*`+`panties_001*`, nunca `body_010*`; portão
`max_local`/Lucas final. H16 perfeito, tL rejeitado, vestido ok —
infra não compete render com perna/braços/mãos/rosto/círculo.
