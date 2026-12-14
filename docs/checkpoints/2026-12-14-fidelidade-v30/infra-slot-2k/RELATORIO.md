# Infraestrutura 2k — roster/capacidade/adoção atualizados + deriva identidade/quorum/rollback (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2j conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`2f6a464d04ef81e398a741ea64afe07336ad813794b97fd3c91f4c0463d125fb`,
PACOTE_RODADA_ACK
`f3d50d113dc173de6c1436d696a1d7624f820659f08754dbd980d264f2a47d84`,
MANIFESTO `f51a6fc3c45db730bcfdaa7045202d26978b16922d8ae4f69f2c179193d8c3f5`,
auditoria 2j `3196beb20789cd1a248e58331469321716656b5e15c1b4c7bae9a6dbd9b7b51e`,
gate 2g `3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`,
gate 2e `13238b4c8dd59f3fb32d82f95f61826a730e89191b0ab968cade96580cd93858`.
Herdado da 2j: dono fora do roster GO espúrio corrigido, containers
malformados NO-GO, parser byte-exato, aviso sem crases; testes 50/50,
deriva 52, estresse/fuzz; auditoria 15 vivas capacidade 9+6 adoção 0/15
cordão NO-GO. **Não executado:** Godot, cordão real, steers reais,
medição/partida, espera passiva, toque em frente viva/processo,
integração/commit/push/fetch/clone. Bases anteriores fechadas não
editadas. **Fila NÃO declarada único caminho** — gate é o contrato. **Ack
real NÃO declarado** — pacote pronto para o coordenador executar quando
decidir. H16 perfeito/bico rejeitado/vestido ok herdados, não reabertos.

## O que foi construído (cópia scratch própria, biblioteca checkpoint única)
- `ack_gate.py` endurecido anti-deriva de identidade. Achados provados na
  cópia 2j antes do patch: **front_id/dono unhashable quebravam o
  avaliador** (`set`/`in` com list = TypeError — crash no meio da coleta);
  `janela_s` texto e `t_s`/janela int gigante quebravam (TypeError/
  OverflowError em `isfinite`); **front_id com espaço/newline/maiúscula/
  unicode virava GO** (identidade ambígua: dois leitores podem ler dois
  donos/roster). Correções: front_id só **canônico**
  `^[a-z0-9]+(-[a-z0-9]+)*$` (≤128) em roster/ack/dono/exceções —
  fora disso NO-GO sem exceção e sem normalização; número só finito via
  conversão protegida com teto 1e15; janela inválida = NO-GO sem crash.
- `auditoria_capacidade.py` mesma classificação da 2j (comparável) +
  `comparar_snapshot()` deriva vs 2j, somente leitura.
- `ensaio_deriva.py`: +8 casos de identidade/números no quorum (unhashable
  ×3, janela texto, t gigante, id espaço/newline, id maiúscula/unicode,
  exceção não-canônica) sobre parser 23 + quorum 21 + rollback 8 da 2j.
- `PACOTE_RODADA_ACK.md` atualizado: roster do snapshot 2k, identidade
  canônica como regra, formato byte-exato, avaliador/aviso 2k.

## Números medidos (offline)
- Testes `testes_ack.py` **58/58 PASS** (50 da 2j + 8 novos 2k).
- Ensaio 14 cenários repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisões e mesmo sha256 canônico da 2j
  `c5918efd18e2ba528108036cdd1e0fac94fcbc8e7c78ae17e4a56a0854866d25`;
  nenhum cenário válido mudou).
- Ensaio de deriva **60 casos** (23 parser + 29 quorum/identidade +
  8 rollback), steers reais 0, cordão nunca ligado, store real intocado,
  mortos 0; sha256 canônico
  `8b37d76ad03feca2c5ad38232358b9082af12a37dfcf2fa59da1ff2eb37b49aa`
  (determinístico, conferido no teste).
- Estresse semeado (seed 20261214, agora também com unhashable, id
  ambíguo, t/janela gigantes e janela texto no sorteio): 5000 rodadas
  (2014 GO/condicional, 2986 NO-GO), **0 violações** do invariante "GO só
  com roster inteiro contado, sem motivos e dono válido no roster"; fuzz
  do parser 20000 entradas sem exceção e sem ack-gate espúrio.
- Auditoria real somente leitura (snapshot UTC 2026-12-14T17:43:28.276290+00:00,
  `resultados/auditoria.json`): 807 dirs (excl. kit/ensaio);
  **14 vivas declaradas** (14 running), 32 done, 761 sem checkpoint (28
  indeterminadas mtime<2h); capacidade **8 provável + 6 possível + 0
  sem_evidência**; adoção gate 2g **0/14** (nenhuma evidência
  genérica/2e também); store real inexistente; 13 processos Godot via
  /proc (não tocados). **Deriva vs 2j em ~4,5min: 15→14 vivas** (saída:
  titjob-squeeze-v27; sem entradas/mudanças nas que ficaram) — roster de
  pacote anterior não vale; congelar na hora e NO-GO se divergir na
  coleta. Roster nominal no pacote. **Cordão real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Membership/quorum/fencing: mudança de membership muda o denominador do
  quorum e precisa ser decisão registrada/época (aqui: roster congelado,
  divergência = NO-GO/ciclo novo); consenso decide quem é corrente e
  fencing faz o recurso rejeitar quem não é mais (dono fora do
  roster/zumbi):
  https://learn.programmingline.com/learn/system-design/system-design-consensus-membership-and-split-brain-prevention
  e https://preproom.ai/guides-html/stale-leader.html
- Parser/identidade differential: um significado canônico só, decidido
  uma vez antes da decisão de segurança, ambiguidade rejeitada em vez de
  normalizada — vale p/ texto do ack e p/ identidade (front_id):
  http://topicspectrum.com/research/Articles/research-below-the-radar-attacks/read/01_parser-differentials.html
  e https://nhimg.org/faq/what-breaks-when-an-application-parses-the-same-input-differently-at-each-layer/
- Parsing defensivo: teto de tamanho antes de parsear, gramática exata,
  default reject (fail-closed), sem estado parcial em falha:
  https://cmagic.dev/lessons/safe-parsing
- Fontes 2d–2j (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliação) herdadas.

## Limites / não provado
Ensaio com frentes simuladas e store temporário: não prova ack real,
obediência real ao gate/steer/sem-render, drenagem com renders vivos nem
partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria é snapshot e evidência textual (falso-
positivo/negativo de capacidade possíveis; silêncio=NO-GO mitiga o
negativo); roster final é do coordenador, conferido contra agentes
steeráveis, re-auditado na hora — a deriva medida (15→14 em ~4,5min)
mostra que snapshot anterior não serve como roster. Ack declara o sha
adotado, não prova uso em runtime (só o primeiro cordão prova). Residual
TOCTOU do 2g herdado sem mudança. Checkpoint kit v3 do nascimento
(gerador `gerar_frente_v3.py`, validação estrita ok, plan/run);
biblioteca única. Hashes em MANIFESTO.json.
