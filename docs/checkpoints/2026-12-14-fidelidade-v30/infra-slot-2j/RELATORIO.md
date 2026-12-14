# Infraestrutura 2j — roster/capacidade/adoção atualizados + deriva parser/quorum/rollback (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2i conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`a6b6916480f002148618b0279f0b6982458cb23291df9a6e2d1d218d9bd8fbba`,
PACOTE_RODADA_ACK
`68e9dc057187fa8be057d6fabd7feb9418a5ec5c5aae5c4b184bc03616e7ab4f`,
MANIFESTO `172de3a9aa74890c7652404ee40e57ace554509d46431e370f5eb41727b6ff5f`,
auditoria 2i `5bf3165aa08deb2bd277e74ebfae5d1fc6ef7877a261582a870ebdbf0655eb07`,
gate 2g `3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`,
gate 2e `13238b4c8dd59f3fb32d82f95f61826a730e89191b0ab968cade96580cd93858`.
Herdado da 2i: testes 44/44, ensaio 14 cenários, deriva 43, estresse
5000/fuzz 20k, auditoria 16 vivas capacidade 11 provável+5 possível
adoção 0/16 store inexistente cordão NO-GO; NaN GO espúrio/malformado
corrigidos na 2i. **Não executado:** Godot, cordão real, steers reais,
medição/partida, espera passiva, toque em frente viva/processo,
integração/commit/push/fetch/clone. Bases 2d/2e/2f/2g/2h/2i fechadas não
editadas. **Fila NÃO declarada único caminho** — gate é o contrato. **Ack
real NÃO declarado** — pacote pronto para o coordenador executar quando
decidir. H16 perfeito/tL rejeitado/vestido ok herdados, não reabertos.

## O que foi construído (cópia scratch própria, biblioteca checkpoint única)
- `ack_gate.py` endurecido anti-deriva. Achados provados na cópia 2i
  antes do patch: **dono fora do roster virava GO espúrio** (ack dele
  contava para `dono_ok` sem estar no denominador do quorum);
  roster/acks/exceções não-iteráveis ou com item unhashable quebravam o
  avaliador (`TypeError`); o parser **normalizava** espaços/tab/newline e
  maiúsculas de versão/sha, divergindo do formato canônico único do
  pacote (parser differential); `texto_aviso()` trazia crases em volta do
  formato — copiar/colar contaminaria a resposta, que o próprio parser
  rejeita. Correções: dono tem de estar no roster congelado
  (`dono_fora_do_roster_reauditar`); container malformado = NO-GO sem
  exceção; ack só conta **byte-exato canônico** (minúsculas, um espaço,
  sem prefixo/sufixo, teto de 128 chars antes de parsear); aviso sem
  crases, copiável. Ambiguidade rejeitada, nunca resolvida por leniência.
- `auditoria_capacidade.py` mesma classificação da 2i (comparável entre
  snapshots) + `comparar_snapshot()` deriva vs 2i, somente leitura.
- `ensaio_deriva.py`: deriva de parser (23 variantes quase-canônicas),
  quorum (21: entra/sai na janela, dono trocado, **dono fora do roster**,
  containers malformados, exceção 2e de outra frente, tempo malformado,
  tardio+recoleta) e rollback do kit 2g em store temporário (8 passos:
  acionar 2× idempotente, dono zumbi negado, não-dono com gate aberto,
  remover ROLLBACK não ressuscita token, ciclo novo com token maior,
  reacionar fenceia o dono novo).
- `PACOTE_RODADA_ACK.md` atualizado: roster do snapshot 2j, dono-no-roster
  como regra, formato byte-exato, avaliador/aviso 2j.

## Números medidos (offline)
- Testes `testes_ack.py` **50/50 PASS** (44 da 2i com 2 expectativas
  invertidas pela canonização estrita — sha maiúsculo/espaços extras agora
  inválidos — + 6 novos 2j: dono fora do roster, containers sem crash,
  tab/newline/espaços, aviso sem crases).
- Ensaio 14 cenários repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisões da 2i); sha256 canônico
  `c5918efd18e2ba528108036cdd1e0fac94fcbc8e7c78ae17e4a56a0854866d25`
  (difere do da 2i só pelo texto do aviso sem crases; nenhum cenário
  válido mudou de decisão).
- Ensaio de deriva **52 casos** (23 parser + 21 quorum + 8 rollback),
  steers reais 0, cordão nunca ligado, store real intocado, mortos 0;
  sha256 canônico
  `36b498618aa4d897cb98983d51d56ecf2fd76249ce311746d5271e3f03e0bb2a`
  (determinístico, conferido no teste).
- Estresse semeado (seed 20261214, agora com maiúsculas/tab/espaço,
  dono externo e containers malformados no sorteio): 5000 rodadas
  (2004 GO/condicional, 2996 NO-GO), **0 violações** do invariante "GO só
  com roster inteiro contado, sem motivos e dono válido no roster"; fuzz
  do parser 20000 entradas sem exceção e sem ack-gate espúrio.
- Auditoria real somente leitura (snapshot UTC 2026-12-14T17:39:01Z,
  `resultados/auditoria.json`): 805 dirs (excl. kit/ensaio); **15 vivas
  declaradas** (15 running), 30 done, 760 sem checkpoint (27
  indeterminadas mtime<2h); capacidade **9 provável + 6 possível + 0
  sem_evidência**; adoção gate 2g **0/15** (nenhuma evidência
  genérica/2e também); store real inexistente; 13 processos Godot via
  /proc (não tocados). **Deriva vs 2i em ~5min: 16→15 vivas** (entradas:
  decisoes-lucas-v17, rosto-prioridade-v2; saídas: pacote-decisao-v16,
  peca-pelve-v13, titjob-bracos-v6; sem mudanças nas que ficaram) — o
  roster envelhece em minutos, daí congelar na hora e NO-GO se divergir
  na coleta. Roster nominal no pacote. **Cordão real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Deriva: estado real diverge do declarado; detecção é reconciliação
  somente leitura (comparar desejado × observado) e quem decide
  adotar/reverter é o operador, não o detector:
  https://docs.rimedata.io/infrastructure/drift-detection/ e
  https://blog.habsi.net/infrastructure-as-code-drift-detection-explained-how-desired-state-plan-comparisons-reconciliation-and-policy-guardrails-keep-environments-consistent/
- Parser differential / parsing defensivo: um significado canônico só,
  decidido uma vez, ambiguidade rejeitada; teto de tamanho antes de
  parsear, gramática exata, default reject (fail-closed):
  https://academy.redvolt.ai/learn/api-security/api-data-formats-and-parsing-attacks
  e https://cmagic.dev/lessons/safe-parsing
- Quorum/membership/fencing: mudança de membership muda o denominador e
  precisa ser época registrada (aqui: roster congelado, divergência =
  NO-GO/ciclo novo); token/época monotônico faz o recurso rejeitar quem
  não é mais corrente (dono fora do roster/zumbi):
  https://thesystemround.com/learn/patterns/leader-election e
  https://preproom.ai/guides-html/stale-leader.html
- Fontes 2d/2e/2f/2g/2h/2i (lease/fencing, cordon/drain, canary/rollback,
  kill switch, 2PC, pin por digest) herdadas.

## Limites / não provado
Ensaio com frentes simuladas e store temporário: não prova ack real,
obediência real ao gate/steer/sem-render, drenagem com renders vivos nem
partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria é snapshot e evidência textual (falso-
positivo/negativo de capacidade possíveis; silêncio=NO-GO mitiga o
negativo); roster final é do coordenador, conferido contra agentes
steeráveis, re-auditado na hora — a deriva medida (16→15 em ~5min, com
2 entradas e 3 saídas) mostra que snapshot de pacote anterior não serve
como roster. Ack declara o sha adotado, não prova uso em runtime (só o
primeiro cordão prova). Residual TOCTOU do 2g herdado sem mudança.
Checkpoint kit v3 do nascimento (gerador `gerar_frente_v3.py`, validação
estrita ok, plan/run); biblioteca única. Hashes em MANIFESTO.json.
