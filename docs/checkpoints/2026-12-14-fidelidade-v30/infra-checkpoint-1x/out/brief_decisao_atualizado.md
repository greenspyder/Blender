# Brief de decisão atualizado — destino do checkpoint (1x, sem integrar)

Estado: **destino `tools/checkpoint_frentes/` pendente, nada
integrado** (sem commit/push/fetch/clone no repo real; frentes
vivas/`proj-hibana`/protegidos intocados; biblioteca/verificador não
copiados/forkados nem montados na 1x). Atualiza o brief 1w (sha256
`542570fe7327592bfbc4f79b565db76d56f4d687c90530ccf381adc11bff0bc2`)
com a auditoria desde a 1w e o ensaio leve de deriva. **A folha
simulada do ensaio não é decisão** (`SIMULADA_NAO_DECISAO`,
decidido_por = ninguém). Sem folha real preenchida, a receita
**não roda** e nenhum export/PCK/repo/push é presumido. Registro
Lucas: H16 perfeito, bico tL rejeitado/vestido ok, prioridades
perna/braços/mãos/rosto/círculo, commits pequenos graduais
só verificados autorizados, sem commit feio — ritmo
autorizado no jogo, **não** folha D1–D7 preenchida.

## O que mudou desde a 1w (medido na 1x, somente leitura)

- Baseline 1w: dirs **838**, adoção **81**, sem checkpoint 757,
  validador v3 **80/81** (legado 8, schema 69, ausente 4; geradores
  v3 57, v2 4, sem campo 20), marcador nas adoções novas desde a 1v
  **3/3** (51/51 janelas), saúde 57 DONE / 24 em andamento / 43
  manuais, ensaio descartável leve de deriva 10/10 (fontes 13/13,
  nascimento atual, `plan` determinístico; 22/22 da 1m herdado),
  rollback `revert`, janela **não limpa** (snapshot 291, 1 mudança
  alheia na v32), único problema `titjob-squeeze-v28-2026-12-14`
  DONE sem etapa manual, v31 fechou DONE declarando sem render/sem
  julgamento na rodada, v32 etapa manual declarada viva na leitura.
- Medido na 1x: dirs 838→**845** (+7), adoção 81→**88** (+7), sem
  checkpoint 757→**757** (0), nenhuma sumida; validador v3 **87/88**
  (legado 8, schema 69→**76**, ausente 4; geradores v3 57→**64**,
  v2 4, sem campo 20) — único problema segue
  `titjob-squeeze-v28-2026-12-14` sem etapa manual de julgamento
  visual, **fechada (DONE)** sem correção nela mesma; a
  `titjob-squeeze-v32-2026-12-14` **fechou DONE** com etapa manual
  marcada, declarando sem render/sem compilação/sem julgamento
  visual na rodada — sem presumir olhar feito, mesmo padrão da
  v29/v30/v31; a nova `titjob-squeeze-v33-2026-12-14` nasceu com
  `04_julgamento_visual` manual declarada, validador ok (viva no
  instante da leitura); marcador nas adoções novas nominais desde a
  1w **7/7 v3** (esta frente +
  `checkpoints-graduais-rodada4-fidelidade-v30-2026-12-14` +
  `checkpoints-graduais-rodada5-fidelidade-v30-2026-12-14` +
  `circulo-preto-barriga-titjob-v3-2026-12-14` +
  `infra-render-slot-ack-2o-2026-12-14` +
  `peca-pelve-v15-2026-12-14` + `titjob-squeeze-v33-2026-12-14`) —
  **58/58** somando as janelas medidas anteriores (51/51 até a 1w);
  saúde no instante da varredura 64 DONE / 24 em andamento (incl.
  esta frente, ainda sem DONE na leitura) / 44 manuais pendentes;
  colisões/órfãos/brief sem checkpoint/IDs duplicados/forks no topo
  **0**; aviso BRIEF≠params da perna **persiste** nas mesmas 13
  frentes com avisos (frente DONE; não reabrir só pelo aviso).
  Janela da varredura **limpa** desta vez: snapshot de 318 arquivos
  de estado, 0 mudanças alheias durante a leitura.
- **Ensaio descartável leve de deriva: 10/10** (folha simulada =
  recomendados da 1w; tmp removido e conferido ausente; sem
  Godot/render; biblioteca/verificador **não** copiados/forkados/
  montados): inventário sha sem deriva, fontes reais **13/13**,
  nascimento atual com `PYTHONPATH` scratch (marcador
  `gerar_frente/3`, sem fork, `--validar --estrito` ok sem avisos),
  `plan` exit 0 determinístico 2x, origem importada = scratch
  atual. Não repete o 22/22 da 1m nem os 10/10 da
  1n/1o/1p/1q/1r/1s/1t/1u/1v/1w — pós-troca/sombreamento/fnmatch/
  commit/rollback ficam herdados, sem deriva nas fontes que os
  sustentam.
- Não provado: export/PCK real do Godot e `.gdignore` no editor
  (D6 — modelo fnmatch da 1m não substitui; interação
  `.gdignore` × `include_filter` amplo só se prova exportando/listando
  o PCK no repo real), repo/branch/push reais (D1/D2/D4), troca do
  texto do kit que o coordenador cola (D5 — mecanismo provado, texto
  não), varredura pós-integração.

## Riscos export / PYTHONPATH (inalterados desde a 1w, sem deriva)

- **`PYTHONPATH` (D5):** o risco não é falhar alto — é **vencer
  silencioso o caminho velho**. Com os dois caminhos vivos,
  `python -m checkpoint_frentes` importa o primeiro do
  `PYTHONPATH` sem aviso (provado na 1m, exit 0 nos dois sentidos).
  Mitigação ensaiada: nunca os dois vivos; conferência de origem
  (`find_spec('checkpoint_frentes').origin` / `ckpt.__file__`
  começando pelo destino esperado) na primeira frente pós-troca e
  em qualquer dúvida — a 1x reconferiu a origem atual = scratch;
  chamar o gerador pelo caminho direto
  (`<repo>/tools/gerar_frente.py`) ancora `sys.path[0]` em `tools/`
  e protege o nascimento mesmo com `PYTHONPATH` velho — mas `-m`
  continua dependente da ordem.
- **Export (D6):** `.gdignore` vazio cobre só
  `tools/checkpoint_frentes/` (12 arquivos); os 2 `.py` soltos do D7
  ficam fora dele. No modelo fnmatch da 1m (fontes sem deriva na
  1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x), um preset com
  `include_filter="*.json"` alcançaria `ORIGEM.json` + 2 templates
  sob o `.gdignore`, e `"*.py"` alcançaria 9 arquivos — se o Godot
  real honra o `.gdignore` contra o include, só o PCK listado prova.
  `exclude_filter="tools/*"` cobre 14/14 no modelo e é a mitigação
  barata se qualquer arquivo vazar (decisão D6c, não ajuste
  silencioso). Arquivos começando com ponto nunca entram no export
  (o próprio `.gdignore` não vaza). Nenhuma decisão/export é
  presumido nesta frente.

## Decisões a preencher (inalteradas; recomendado = ensaiado)

| # | Decisão | Recomendado (ensaiado em descartável) | Risco residual |
|---|---|---|---|
| D1 | Repo de destino | (a) repo do jogo, se `tools/` ficar fora do export (D6); senão (b) repo separado | Ensaio não prova o repo real nem o export. |
| D2 | Branch | (b) branch nova só p/ infra, merge depois | Merge segue decisão separada. |
| D3 | Quem executa | (b) agente infra dedicado, janela exclusiva, coordenador conferindo `git status --porcelain` | Corrida com frente viva no mesmo repo. |
| D4 | Push | (a) commit local, push após varredura pós-integração ≥ baseline 1w (auditoria 1x ao lado) | Push torna rollback público (`revert`). |
| D5 | `PYTHONPATH` | (a) `<repo>/tools` no texto do kit, mesmo movimento, nunca os dois vivos + conferência de origem | Sombreamento silencioso provado (1m); nascimento pós-troca ensaiado, texto do kit não. |
| D6 | `.gdignore`/export | (a) `.gdignore` vazio (já no inventário) + conferir export/PCK; (c) `exclude_filter="tools/*"` só se vazar | **Não provado em descartável** — conferência obrigatória no repo real, incl. `.py` soltos e `include_filter` amplo. |
| D7 | Gerador v3 + verificador | (a) `tools/gerar_frente.py` + `tools/verificar_inventario.py`, fora do pacote de 13 itens | Ensaiado (1m): staged exato de 15 arquivos, nascimento pelo gerador do destino. |

## Folha de decisão real (preencher e colar na receita antes de executar)

```
D1 repo: ____  D2 branch: ____  D3 executor: ____  D4 push: ____
D5 PYTHONPATH: ____  D6 .gdignore/export: ____  D7 gerador/verificador: ____
Decidido por: ____  Data: ____  Baseline varredura pré: 1w (dirs 838, adoção 81, validador 80/81, marcador v3 3/3 desde 1v); auditoria 1x: dirs 845, adoção 88, validador 87/88, marcador 7/7 desde 1w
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
