# Brief de decisão atualizado — destino do checkpoint (1af, sem integrar)

Estado: **destino `tools/checkpoint_frentes/` pendente, nada
integrado** (sem commit/push/fetch/clone no repo real; frentes
vivas/`proj-hibana`/protegidos intocados; biblioteca/verificador não
copiados/forkados nem montados na 1af). Atualiza o brief 1ae (sha256
`3a890fd6a59e8c9494883b828fd84a74fdc737f2c7b5ee5a3c6d5cd3aa46f4fd`)
com a auditoria desde a 1ae e o ensaio leve de deriva. **A folha
simulada do ensaio não é decisão** (`SIMULADA_NAO_DECISAO`,
decidido_por = ninguém). Sem folha real preenchida, a receita
**não roda** e nenhum export/PCK/repo/push é presumido. Registro
Lucas: H16 perfeito, bico tL rejeitado/vestido ok, prioridades
perna/braços/mãos/rosto/círculo, commits pequenos graduais
só verificados autorizados, sem commit feio — ritmo
autorizado no jogo, **não** folha D1–D7 preenchida.

## O que mudou desde a 1ae (medido na 1af, somente leitura)

- Baseline 1ae: dirs **874**, adoção **117**, sem checkpoint 757,
  validador v3 **116/117** (legado 8, schema 105, ausente 4; geradores
  v3 93, v2 4, sem campo 20), marcador nas adoções novas desde a 1ad
  **3/3** (87/87 janelas), saúde 94 DONE / 23 em andamento / 40
  manuais, ensaio descartável leve de deriva 10/10 (fontes 13/13,
  nascimento atual, `plan` determinístico; 22/22 da 1m herdado),
  rollback `revert`, janela **não limpa** (snapshot 438, 2 mudados/1
  novo), único problema histórico `titjob-squeeze-v28-2026-12-14`
  DONE sem etapa manual, v35 fechou DONE com etapa manual marcada
  durante a leitura 1ae.
- Medido na 1af: dirs 874→**882** (+8), adoção 117→**125** (+8), sem
  checkpoint 757→**757** (0), nenhuma sumida; validador v3 **124/125**
  (legado 8, schema 105→**113**, ausente 4; geradores v3 93→**100**,
  v2 4, sem campo 20→**21**) — único problema segue o histórico
  `titjob-squeeze-v28-2026-12-14` sem etapa manual de julgamento
  visual, **fechada (DONE)** sem correção nela mesma, sem presumir
  olhar feito nas sucessoras; marcador nas adoções novas
  nominais desde a 1ae **7/8 v3** — **deriva nomeada**:
  `titjob-squeeze-v36-2026-12-14` nasceu sem campo gerador (schema
  presente, validador ok, em andamento na leitura; terceiro não
  reescreve BRIEF alheio — dono corrige se quiser proveniência);
  as outras 7 (esta frente, circulo-v11, decisoes-v20, folha-3f,
  render-slot-ack-2t, pacote-decisao-v19, perna-titjob-v3) com
  `gerar_frente/3` — **94/95** somando as janelas medidas anteriores
  (87/87 até a 1ae + 7/8); saúde no instante da varredura 101 DONE /
  24 em andamento (incl. esta frente, ainda sem DONE na leitura) /
  41 manuais pendentes; colisões/órfãos/brief sem checkpoint/IDs
  duplicados/forks no topo **0**; avisos nomeados 13→**14** (novo:
  BRIEF≠params em `perna-titjob-v3-2026-12-14` viva; o da perna
  prioridade **persiste**, frente DONE, não reabrir só pelo aviso).
  Janela da varredura **não limpa**: snapshot de 468
  arquivos de estado, 0 mudados/2 novos alheios durante a leitura
  (`checkpoint.json` de folha-3f e squeeze-v36 nascendo)
  — retrato do instante, não certidão.
- **Ensaio descartável leve de deriva: 10/10** (folha simulada =
  recomendados da 1ae (folha da 1ae); tmp removido e conferido ausente; sem
  Godot/render; biblioteca/verificador **não** copiados/forkados/
  montados): inventário sha sem deriva, fontes reais **13/13**,
  nascimento atual com `PYTHONPATH` scratch (marcador
  `gerar_frente/3`, sem fork, `--validar --estrito` ok sem avisos),
  `plan` exit 0 determinístico 2x, origem importada = scratch
  atual. Não repete o 22/22 da 1m nem os 10/10 da
  1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x/1y/1z/1aa/1ab/1ac/1ad/1ae — pós-troca/sombreamento/fnmatch/
  commit/rollback ficam herdados, sem deriva nas fontes que os
  sustentam.
- Não provado: export/PCK real do Godot e `.gdignore` no editor
  (D6 — modelo fnmatch da 1m não substitui; interação
  `.gdignore` × `include_filter` amplo só se prova exportando/listando
  o PCK no repo real), repo/branch/push reais (D1/D2/D4), troca do
  texto do kit que o coordenador cola (D5 — mecanismo provado, texto
  não), varredura pós-integração.

## Riscos export / PYTHONPATH (inalterados desde a 1ae, sem deriva)

- **`PYTHONPATH` (D5):** o risco não é falhar alto — é **vencer
  silencioso o caminho velho**. Com os dois caminhos vivos,
  `python -m checkpoint_frentes` importa o primeiro do
  `PYTHONPATH` sem aviso (provado na 1m, exit 0 nos dois sentidos).
  Mitigação ensaiada: nunca os dois vivos; conferência de origem
  (`find_spec('checkpoint_frentes').origin` / `ckpt.__file__`
  começando pelo destino esperado) na primeira frente pós-troca e
  em qualquer dúvida — a 1af reconferiu a origem atual = scratch;
  chamar o gerador pelo caminho direto
  (`<repo>/tools/gerar_frente.py`) ancora `sys.path[0]` em `tools/`
  e protege o nascimento mesmo com `PYTHONPATH` velho — mas `-m`
  continua dependente da ordem.
- **Export (D6):** `.gdignore` vazio cobre só
  `tools/checkpoint_frentes/` (12 arquivos); os 2 `.py` soltos do D7
  ficam fora dele. No modelo fnmatch da 1m (fontes sem deriva na
  1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x/1y/1z/1aa/1ab/1ac/1ad/1ae/1af), um preset com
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
| D4 | Push | (a) commit local, push após varredura pós-integração ≥ baseline 1ae (auditoria 1af ao lado) | Push torna rollback público (`revert`). |
| D5 | `PYTHONPATH` | (a) `<repo>/tools` no texto do kit, mesmo movimento, nunca os dois vivos + conferência de origem | Sombreamento silencioso provado (1m); nascimento pós-troca ensaiado, texto do kit não. |
| D6 | `.gdignore`/export | (a) `.gdignore` vazio (já no inventário) + conferir export/PCK; (c) `exclude_filter="tools/*"` só se vazar | **Não provado em descartável** — conferência obrigatória no repo real, incl. `.py` soltos e `include_filter` amplo. |
| D7 | Gerador v3 + verificador | (a) `tools/gerar_frente.py` + `tools/verificar_inventario.py`, fora do pacote de 13 itens | Ensaiado (1m): staged exato de 15 arquivos, nascimento pelo gerador do destino. |

## Folha de decisão real (preencher e colar na receita antes de executar)

```
D1 repo: ____  D2 branch: ____  D3 executor: ____  D4 push: ____
D5 PYTHONPATH: ____  D6 .gdignore/export: ____  D7 gerador/verificador: ____
Decidido por: ____  Data: ____  Baseline varredura pré: 1ae (dirs 874, adoção 117, validador 116/117, marcador v3 3/3 desde 1ad); auditoria 1af: dirs 882, adoção 125, validador 124/125, marcador 7/8 desde 1ae (squeeze-v36 sem campo)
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
