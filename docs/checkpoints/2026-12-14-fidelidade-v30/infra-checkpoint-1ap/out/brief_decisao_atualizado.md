# Brief de decisão atualizado — destino do checkpoint (1ap, sem integrar)

Estado: **destino `tools/checkpoint_frentes/` pendente, nada
integrado** (sem commit/push/fetch/clone no repo real; frentes
vivas/`proj-hibana`/protegidos intocados; biblioteca/verificador não
copiados/forkados nem montados na 1ap). Atualiza o brief 1ao (sha256
`eb229ec13eecb08130797be364d474de7f5ca2bc5467e2ec264bb777ec6ee148`)
com a auditoria desde a 1ao e o ensaio leve de deriva. **A folha
simulada do ensaio não é decisão** (`SIMULADA_NAO_DECISAO`,
decidido_por = ninguém). Sem folha real preenchida, a receita
**não roda** e nenhum export/PCK/repo/push é presumido. Registro
Lucas: peito H16 perfeito/fechado 2026-12-14 13:08 (não iterar),
cap/bico tL rejeitado às 13:29 (voltar ao anterior), vestido ok,
prioridades perna bugada titjob/braços/mãos/rosto/círculo preto
barriga titjob, commits pequenos/graduais só estado verificado,
commit feio/reshape/tL fora — ritmo
autorizado no jogo, **não** folha D1–D7 preenchida.

## Baseline 1ao × auditoria 1ap lado a lado (medido, somente leitura)

- Baseline 1ao: dirs **945**, adoção **188**, sem checkpoint 757,
  validador v3 **187/188** (legado 8, schema 176, ausente 4; geradores
  v3 163, v2 4, sem campo 21), marcador nas adoções novas desde a 1an
  **7/7** (157/158 janelas; `titjob-squeeze-v36-2026-12-14` sem campo
  gerador, fechou DONE sem corrigir proveniência), saúde 162 DONE / 26
  em andamento / 45 manuais, avisos nomeados **14** (incl. BRIEF≠params
  em `perna-titjob-v3-2026-12-14` DONE sem corrigir), ensaio descartável leve de
  deriva 10/10 (fontes 13/13, nascimento atual, `plan`
  determinístico; 22/22 da 1m herdado), rollback `revert`, janela
  **não limpa** (snapshot 717, 1 mudado/0 novos, `barriga-umbigo-v15-2026-12-14/checkpoint.json`), único problema
  histórico `titjob-squeeze-v28-2026-12-14` DONE sem etapa manual.
- Medido na 1ap: dirs 945→**951** (+6), adoção 188→**194** (+6), sem
  checkpoint 757→**757** (0), nenhuma sumida; validador v3 **193/194**
  (legado 8, schema 176→**182**, ausente 4; geradores v3 163→**169**,
  v2 4, sem campo 21) — único problema segue o histórico
  `titjob-squeeze-v28-2026-12-14` sem etapa manual de julgamento
  visual, **fechada (DONE)** sem correção nela mesma, sem presumir
  olhar feito nas sucessoras; marcador nas adoções novas nominais
  desde a 1ao **6/6 v3** (esta frente, barriga-umbigo-v16,
  circulo-preto-barriga-titjob-v18, infra-folha-veredito-id-3o,
  infra-render-slot-ack-2y, rosto-prioridade-v5) — **163/164** somando as janelas
  medidas; saúde no instante da varredura 166 DONE / 28 em andamento
  (incl. esta frente, ainda sem DONE na leitura) / 50 manuais
  pendentes, sem saída de etapa concluída ausente no stat nesta
  leitura;
  colisões/órfãos/brief sem checkpoint/IDs
  duplicados/forks no topo **0**; avisos nomeados **14** (mesmos da
  1ao, conjunto idêntico; nenhum novo, nenhum corrigido).
- **Verificação dos avisos nomeados (sem tocar nelas):**
  `titjob-squeeze-v36-2026-12-14` **persiste sem campo gerador**
  (schema presente, validador ok, **DONE**) sem corrigir a
  proveniência — terceiro não reescreve BRIEF alheio nem frente
  fechada. `perna-titjob-v3-2026-12-14` segue **DONE** e o aviso
  BRIEF≠params **persiste sem correção** (gêmeo em
  `perna-titjob-prioridade-2026-12-14` DONE idem) —
  terceiro não reescreve frente fechada; anotar e deixar (ver receita).
  Janela da varredura **não limpa nesta leitura**: snapshot de 739
  arquivos de estado, 1 mudado/0 novos alheio durante a leitura
  (`boca-blow-v18-2026-12-14/checkpoint.json`;
  a da 1ao também não foi limpa: 717, 1/0) — retrato do
  instante, não certidão de depois.
- **Ensaio descartável leve de deriva: 10/10** (folha simulada =
  recomendados da 1ao; tmp removido e conferido ausente; sem
  Godot/render; biblioteca/verificador **não** copiados/forkados/
  montados): inventário sha sem deriva, fontes reais **13/13**,
  nascimento atual com `PYTHONPATH` scratch (marcador
  `gerar_frente/3`, sem fork, `--validar --estrito` ok sem avisos),
  `plan` exit 0 determinístico 2x, origem importada = scratch
  atual. Não repete o 22/22 da 1m nem os 10/10 das auditorias
  anteriores — pós-troca/sombreamento/fnmatch/commit/rollback ficam
  herdados, sem deriva nas fontes que os sustentam.
- Não provado: export/PCK real do Godot e `.gdignore` no editor
  (D6 — modelo fnmatch da 1m não substitui; interação
  `.gdignore` × `include_filter` amplo só se prova exportando/listando
  o PCK no repo real), repo/branch/push reais (D1/D2/D4), troca do
  texto do kit que o coordenador cola (D5 — mecanismo provado, texto
  não), varredura pós-integração.

## Riscos export / PYTHONPATH (inalterados desde a 1ao, sem deriva)

- **`PYTHONPATH` (D5):** o risco não é falhar alto — é **vencer
  silencioso o caminho velho**. Com os dois caminhos vivos,
  `python -m checkpoint_frentes` importa o primeiro do
  `PYTHONPATH` sem aviso (provado na 1m, exit 0 nos dois sentidos).
  Mitigação ensaiada: nunca os dois vivos; conferência de origem
  (`find_spec('checkpoint_frentes').origin` / `ckpt.__file__`
  começando pelo destino esperado) na primeira frente pós-troca e
  em qualquer dúvida — a 1ap reconferiu a origem atual = scratch;
  chamar o gerador pelo caminho direto
  (`<repo>/tools/gerar_frente.py`) ancora `sys.path[0]` em `tools/`
  e protege o nascimento mesmo com `PYTHONPATH` velho — mas `-m`
  continua dependente da ordem.
- **Export (D6):** `.gdignore` vazio cobre só
  `tools/checkpoint_frentes/` (12 arquivos); os 2 `.py` soltos do D7
  ficam fora dele. No modelo fnmatch da 1m (fontes sem deriva na
  auditorias até a 1ao), um preset com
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
| D4 | Push | (a) commit local, push após varredura pós-integração ≥ baseline 1ao (auditoria 1ap ao lado) | Push torna rollback público (`revert`). |
| D5 | `PYTHONPATH` | (a) `<repo>/tools` no texto do kit, mesmo movimento, nunca os dois vivos + conferência de origem | Sombreamento silencioso provado (1m); nascimento pós-troca ensaiado, texto do kit não. |
| D6 | `.gdignore`/export | (a) `.gdignore` vazio (já no inventário) + conferir export/PCK; (c) `exclude_filter="tools/*"` só se vazar | **Não provado em descartável** — conferência obrigatória no repo real, incl. `.py` soltos e `include_filter` amplo. |
| D7 | Gerador v3 + verificador | (a) `tools/gerar_frente.py` + `tools/verificar_inventario.py`, fora do pacote de 13 itens | Ensaiado (1m): staged exato de 15 arquivos, nascimento pelo gerador do destino. |

## Folha de decisão real (preencher e colar na receita antes de executar)

```
D1 repo: ____  D2 branch: ____  D3 executor: ____  D4 push: ____
D5 PYTHONPATH: ____  D6 .gdignore/export: ____  D7 gerador/verificador: ____
Decidido por: ____  Data: ____  Baseline varredura pré: 1ao (dirs 945, adoção 188, validador 187/188, marcador v3 7/7 desde 1an, squeeze-v36 sem campo DONE); auditoria 1ap: dirs 951, adoção 194, validador 193/194, marcador 6/6 desde 1ao (163/164 janelas)
```

Inventário fechado inalterado: 12 arquivos (66.631 B) + snippet
(327 B) = 13 itens, `PACOTE_DESTINO.json` sha256
`b66a8b67ae089ccb0dd6d920142c33e60d05bd09eb9f04fc0ce2293ad41d46c2`
(conferir antes de copiar: verificador prova disco=inventário, não
autenticidade). Corpo, quando aplicável: hide normativo somente `dress_001*` +
`panties_001*`, nunca `body_010*`; cláusula única: “Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.”
H16 perfeito/fechado 13:08 (não iterar), cap/bico tL rejeitado 13:29
(voltar ao anterior), vestido ok, prioridades perna bugada
titjob/braços/mãos/rosto/círculo preto barriga titjob — infra não
compete render com as prioridades e auditoria offline não anuncia
evolução visual. Commits pequenos/graduais só estado verificado,
commit feio/reshape/tL fora, não preenchem esta folha; não passar
ao 0.2. Nenhuma dose/destino/decisão presumido.
