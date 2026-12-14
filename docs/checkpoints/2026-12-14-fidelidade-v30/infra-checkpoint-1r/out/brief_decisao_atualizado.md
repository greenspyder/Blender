# Brief de decisão atualizado — destino do checkpoint (1r, sem integrar)

Estado: **destino `tools/checkpoint_frentes/` pendente, nada
integrado** (sem commit/push/fetch/clone no repo real; frentes
vivas/`proj-hibana`/protegidos intocados; biblioteca/verificador não
copiados/forkados nem montados na 1r). Atualiza o brief 1q (sha256
`c98f768e9aa3b7a6a017367568f4e69f4d9edfc7d610e8a591c6b9444eb58297`)
com a auditoria desde a 1q e o ensaio leve de deriva. **A folha
simulada do ensaio não é decisão** (`SIMULADA_NAO_DECISAO`,
decidido_por = ninguém). Sem folha real preenchida, a receita
**não roda** e nenhum export é presumido.

## O que mudou desde a 1q (medido na 1r, somente leitura)

- Baseline 1q: dirs **814**, adoção **58**, sem checkpoint 756,
  validador v3 **58/58** (legado 8, schema 46, ausente 4; geradores
  v3 34, v2 4, sem campo 20), marcador nas adoções novas desde a 1p
  **5/5** (28/28 janelas), saúde 36 DONE / 22 em andamento / 40
  manuais, ensaio descartável leve de deriva 10/10 (fontes 13/13,
  nascimento atual, `plan` determinístico; 22/22 da 1m herdado),
  rollback `revert`.
- Medido na 1r: dirs 814→**816** (+2), adoção 58→**60** (+2), sem
  checkpoint 756→**756**, nenhuma sumida; validador v3 **60/60**
  (legado 8, schema 46→**48**, ausente 4; geradores v3 34→**36**,
  v2 4, sem campo 20); marcador nas adoções novas nominais desde a
  1q **2/2 v3** (esta frente +
  `infra-render-slot-ack-2k-2026-12-14`) — **30/30** somando as janelas
  medidas anteriores (28/28 até a 1q); saúde no instante da
  varredura 39 DONE / 21 em andamento (incl. esta frente, ainda sem
  DONE na leitura) / 38 manuais pendentes;
  colisões/órfãos/brief sem checkpoint/IDs duplicados/forks no topo
  **0**; aviso BRIEF≠params da perna **persiste** nas mesmas 13
  frentes com avisos (dono corrige). Janela da varredura **limpa**:
  snapshot de 210 arquivos de estado, nenhum mudado/novo durante a
  leitura — como na 1q, saúde é retrato do instante da leitura
  de cada frente sem deriva detectada no snapshot.
- **Ensaio descartável leve de deriva: 10/10** (folha simulada =
  recomendados da 1q; tmp removido e conferido ausente; sem
  Godot/render; biblioteca/verificador **não** copiados/forkados/
  montados): inventário sha sem deriva, fontes reais **13/13**,
  nascimento atual com `PYTHONPATH` scratch (marcador
  `gerar_frente/3`, sem fork, `--validar --estrito` ok sem avisos),
  `plan` exit 0 determinístico 2x, origem importada = scratch
  atual. Não repete o 22/22 da 1m nem os 10/10 da 1n/1o/1p/1q —
  pós-troca/sombreamento/fnmatch/commit/rollback ficam herdados,
  sem deriva nas fontes que os sustentam.
- Não provado: export/PCK real do Godot e `.gdignore` no editor
  (D6 — modelo fnmatch da 1m não substitui; interação
  `.gdignore` × `include_filter` amplo só se prova exportando/listando
  o PCK no repo real), repo/branch/push reais (D1/D2/D4), troca do
  texto do kit que o coordenador cola (D5 — mecanismo provado, texto
  não), varredura pós-integração.

## Riscos export / PYTHONPATH (inalterados desde a 1q, sem deriva)

- **`PYTHONPATH` (D5):** o risco não é falhar alto — é **vencer
  silencioso o caminho velho**. Com os dois caminhos vivos,
  `python -m checkpoint_frentes` importa o primeiro do
  `PYTHONPATH` sem aviso (provado na 1m, exit 0 nos dois sentidos).
  Mitigação ensaiada: nunca os dois vivos; conferência de origem
  (`find_spec('checkpoint_frentes').origin` / `ckpt.__file__`
  começando pelo destino esperado) na primeira frente pós-troca e
  em qualquer dúvida — a 1r reconferiu a origem atual = scratch;
  chamar o gerador pelo caminho direto
  (`<repo>/tools/gerar_frente.py`) ancora `sys.path[0]` em `tools/`
  e protege o nascimento mesmo com `PYTHONPATH` velho — mas `-m`
  continua dependente da ordem.
- **Export (D6):** `.gdignore` vazio cobre só
  `tools/checkpoint_frentes/` (12 arquivos); os 2 `.py` soltos do D7
  ficam fora dele. No modelo fnmatch da 1m (fontes sem deriva na
  1n/1o/1p/1q/1r), um preset com `include_filter="*.json"` alcançaria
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
| D4 | Push | (a) commit local, push após varredura pós-integração ≥ baseline 1q (auditoria 1r ao lado) | Push torna rollback público (`revert`). |
| D5 | `PYTHONPATH` | (a) `<repo>/tools` no texto do kit, mesmo movimento, nunca os dois vivos + conferência de origem | Sombreamento silencioso provado (1m); nascimento pós-troca ensaiado, texto do kit não. |
| D6 | `.gdignore`/export | (a) `.gdignore` vazio (já no inventário) + conferir export/PCK; (c) `exclude_filter="tools/*"` só se vazar | **Não provado em descartável** — conferência obrigatória no repo real, incl. `.py` soltos e `include_filter` amplo. |
| D7 | Gerador v3 + verificador | (a) `tools/gerar_frente.py` + `tools/verificar_inventario.py`, fora do pacote de 13 itens | Ensaiado (1m): staged exato de 15 arquivos, nascimento pelo gerador do destino. |

## Folha de decisão real (preencher e colar na receita antes de executar)

```
D1 repo: ____  D2 branch: ____  D3 executor: ____  D4 push: ____
D5 PYTHONPATH: ____  D6 .gdignore/export: ____  D7 gerador/verificador: ____
Decidido por: ____  Data: ____  Baseline varredura pré: 1q (dirs 814, adoção 58, marcador v3 5/5 desde 1p); auditoria 1r: dirs 816, adoção 60, marcador 2/2 desde 1q
```

Inventário fechado inalterado: 12 arquivos (66.631 B) + snippet
(327 B) = 13 itens, `PACOTE_DESTINO.json` sha256
`b66a8b67ae089ccb0dd6d920142c33e60d05bd09eb9f04fc0ce2293ad41d46c2`
(conferir antes de copiar: verificador prova disco=inventário, não
autenticidade). Corpo, quando aplicável: validar sem roupa escondendo
`dress_001*`+`panties_001*`, nunca `body_010*`; portão
`max_local`/Lucas final. H16 perfeito, tL rejeitado, vestido ok —
infra não compete render com as prioridades.
