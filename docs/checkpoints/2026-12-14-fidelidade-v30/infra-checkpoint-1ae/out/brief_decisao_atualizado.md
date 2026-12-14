# Brief de decisão atualizado — destino do checkpoint (1ae, sem integrar)

Estado: **destino `tools/checkpoint_frentes/` pendente, nada
integrado** (sem commit/push/fetch/clone no repo real; frentes
vivas/`proj-hibana`/protegidos intocados; biblioteca/verificador não
copiados/forkados nem montados na 1ae). Atualiza o brief 1ad (sha256
`e7ab5b63fbe4f218ea6bea7b66be6f6573c705f580e5d1697f9e60931ba49cb7`)
com a auditoria desde a 1ad e o ensaio leve de deriva. **A folha
simulada do ensaio não é decisão** (`SIMULADA_NAO_DECISAO`,
decidido_por = ninguém). Sem folha real preenchida, a receita
**não roda** e nenhum export/PCK/repo/push é presumido. Registro
Lucas: H16 perfeito, bico tL rejeitado/vestido ok, prioridades
perna/braços/mãos/rosto/círculo, commits pequenos graduais
só verificados autorizados, sem commit feio — ritmo
autorizado no jogo, **não** folha D1–D7 preenchida.

## O que mudou desde a 1ad (medido na 1ae, somente leitura)

- Baseline 1ad: dirs **871**, adoção **114**, sem checkpoint 757,
  validador v3 **113/114** (legado 8, schema 102, ausente 4; geradores
  v3 90, v2 4, sem campo 20), marcador nas adoções novas desde a 1ac
  **4/4** (84/84 janelas), saúde 90 DONE / 24 em andamento / 43
  manuais, ensaio descartável leve de deriva 10/10 (fontes 13/13,
  nascimento atual, `plan` determinístico; 22/22 da 1m herdado),
  rollback `revert`, janela **não limpa** (snapshot 426, 3 mudados/0
  novos), único problema histórico `titjob-squeeze-v28-2026-12-14`
  DONE sem etapa manual, v35 viva com etapa manual declarada.
- Medido na 1ae: dirs 871→**874** (+3), adoção 114→**117** (+3), sem
  checkpoint 757→**757** (0), nenhuma sumida; validador v3 **116/117**
  (legado 8, schema 102→**105**, ausente 4; geradores v3 90→**93**,
  v2 4, sem campo 20) — único problema segue o histórico
  `titjob-squeeze-v28-2026-12-14` sem etapa manual de julgamento
  visual, **fechada (DONE)** sem correção nela mesma; a sucessora
  `titjob-squeeze-v35-2026-12-14` **fechou DONE durante a leitura**
  com `04_julgamento_visual` manual marcada, validador ok — sem
  presumir olhar feito; marcador nas adoções novas
  nominais desde a 1ad **3/3 v3** (esta frente +
  `circulo-preto-barriga-titjob-v10-2026-12-14` viva +
  `infra-folha-veredito-id-3e-2026-12-14`, esta declarada ainda sem
  `checkpoint.json` na leitura) —
  **87/87** somando as janelas medidas anteriores (84/84 até a 1ad);
  saúde no instante da varredura 94 DONE / 23 em andamento (incl.
  esta frente, ainda sem DONE na leitura) / 40 manuais pendentes;
  colisões/órfãos/brief sem checkpoint/IDs duplicados/forks no topo
  **0**; aviso BRIEF≠params da perna **persiste** nas mesmas 13
  frentes com avisos (frente DONE; não reabrir só pelo aviso).
  Janela da varredura **não limpa**: snapshot de 438
  arquivos de estado, 2 mudados/1 novo alheio durante a leitura
  (perna-titjob-v2 e squeeze-v35 escrevendo `checkpoint.json`;
  `DONE` da squeeze-v35 nascendo)
  — retrato do instante, não certidão.
- **Ensaio descartável leve de deriva: 10/10** (folha simulada =
  recomendados da 1ad; tmp removido e conferido ausente; sem
  Godot/render; biblioteca/verificador **não** copiados/forkados/
  montados): inventário sha sem deriva, fontes reais **13/13**,
  nascimento atual com `PYTHONPATH` scratch (marcador
  `gerar_frente/3`, sem fork, `--validar --estrito` ok sem avisos),
  `plan` exit 0 determinístico 2x, origem importada = scratch
  atual. Não repete o 22/22 da 1m nem os 10/10 da
  1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x/1y/1z/1aa/1ab/1ac/1ad — pós-troca/sombreamento/fnmatch/
  commit/rollback ficam herdados, sem deriva nas fontes que os
  sustentam.
- Não provado: export/PCK real do Godot e `.gdignore` no editor
  (D6 — modelo fnmatch da 1m não substitui; interação
  `.gdignore` × `include_filter` amplo só se prova exportando/listando
  o PCK no repo real), repo/branch/push reais (D1/D2/D4), troca do
  texto do kit que o coordenador cola (D5 — mecanismo provado, texto
  não), varredura pós-integração.

## Riscos export / PYTHONPATH (inalterados desde a 1ad, sem deriva)

- **`PYTHONPATH` (D5):** o risco não é falhar alto — é **vencer
  silencioso o caminho velho**. Com os dois caminhos vivos,
  `python -m checkpoint_frentes` importa o primeiro do
  `PYTHONPATH` sem aviso (provado na 1m, exit 0 nos dois sentidos).
  Mitigação ensaiada: nunca os dois vivos; conferência de origem
  (`find_spec('checkpoint_frentes').origin` / `ckpt.__file__`
  começando pelo destino esperado) na primeira frente pós-troca e
  em qualquer dúvida — a 1ae reconferiu a origem atual = scratch;
  chamar o gerador pelo caminho direto
  (`<repo>/tools/gerar_frente.py`) ancora `sys.path[0]` em `tools/`
  e protege o nascimento mesmo com `PYTHONPATH` velho — mas `-m`
  continua dependente da ordem.
- **Export (D6):** `.gdignore` vazio cobre só
  `tools/checkpoint_frentes/` (12 arquivos); os 2 `.py` soltos do D7
  ficam fora dele. No modelo fnmatch da 1m (fontes sem deriva na
  1n/1o/1p/1q/1r/1s/1t/1u/1v/1w/1x/1y/1z/1aa/1ab/1ac/1ad/1ae), um preset com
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
| D4 | Push | (a) commit local, push após varredura pós-integração ≥ baseline 1ad (auditoria 1ae ao lado) | Push torna rollback público (`revert`). |
| D5 | `PYTHONPATH` | (a) `<repo>/tools` no texto do kit, mesmo movimento, nunca os dois vivos + conferência de origem | Sombreamento silencioso provado (1m); nascimento pós-troca ensaiado, texto do kit não. |
| D6 | `.gdignore`/export | (a) `.gdignore` vazio (já no inventário) + conferir export/PCK; (c) `exclude_filter="tools/*"` só se vazar | **Não provado em descartável** — conferência obrigatória no repo real, incl. `.py` soltos e `include_filter` amplo. |
| D7 | Gerador v3 + verificador | (a) `tools/gerar_frente.py` + `tools/verificar_inventario.py`, fora do pacote de 13 itens | Ensaiado (1m): staged exato de 15 arquivos, nascimento pelo gerador do destino. |

## Folha de decisão real (preencher e colar na receita antes de executar)

```
D1 repo: ____  D2 branch: ____  D3 executor: ____  D4 push: ____
D5 PYTHONPATH: ____  D6 .gdignore/export: ____  D7 gerador/verificador: ____
Decidido por: ____  Data: ____  Baseline varredura pré: 1ad (dirs 871, adoção 114, validador 113/114, marcador v3 4/4 desde 1ac); auditoria 1ae: dirs 874, adoção 117, validador 116/117, marcador 3/3 desde 1ad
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
