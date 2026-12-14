# Infraestrutura 2h — ensaio de adoção/ack do gate 2g offline (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2g conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`52fbbf2b21cdb32ef37c3795c572b0c4d53e5cfa1978149e69479e1494d78514`,
MANIFESTO `42f434a94a011e4553a09a81577ae6c76f14548ca76274ec0bc4b343ea983dfd`
(17/17 verificado pelo coordenador e reconferido aqui), gate 2g
`3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`, pacote
`058a3d6e60cd901e6afbbdcb27a40deac31027ced0050b3bb7bdfbf2b535c3f8`, gate 2e
`13238b4c8dd59f3fb32d82f95f61826a730e89191b0ab968cade96580cd93858`.
**Não executado:** Godot, cordão real, steers reais, medição/partida,
espera passiva, toque em frente viva/processo, integração/commit/push/
fetch/clone. Bases 2d/2e/2f/2g fechadas não editadas. **Fila NÃO declarada
único caminho** — gate é o contrato. H16 perfeito/tL rejeitado/vestido ok
herdados, não reabertos. Adoção 0/20 (2f) e cordão NO-GO herdados: ack
quorum primeiro, agora com versão/sha ensaiados e pacote pronto.

## O que foi construído (cópia scratch própria)
- `ack_gate.py`: parser estrito + avaliador de quorum puro. Conta só
  `ack-gate 2g <sha256 exato pinado>` ou `sem-render` (compromisso de não
  spawnar na janela) dentro de 120s; dono nomeado exige ack-gate. Gate 2e
  (sha exato 2e) só conta com exceção de obediência ao ROLLBACK registrada
  pelo coordenador, e a decisão vira GO_CONDICIONAL, nunca GO limpo —
  exatamente a regra do pacote 2g. NO-GO fail-closed para: silêncio,
  sha divergente com rótulo 2g, ack malformado/sem versão, 2e sem exceção,
  dono sem-render/sem ack, duplicado conflitante (idêntico é idempotente),
  remetente fora do roster (re-auditar), roster vazio/duplicado. Ack
  tardio não retroage (listado, vale próximo ciclo; 120,0s exato conta).
  Gera textos de AVISO/DECISÃO; não envia nada (`steer_enviado=False`,
  `cordao_ligado=False`, `mortos=0` em toda decisão).
- `auditoria_capacidade.py`: evolui a auditoria 2f — além de adoção,
  classifica capacidade de render por evidência textual (provável =
  código com spawn Godot/headless ou gate; possível = doc/BRIEF menciona;
  sem_evidência ainda entra no roster, silêncio = NO-GO contra
  falso-negativo) e distingue evidência gate 2g/2e/genérica/nenhuma
  (incl. hash de `gate_cliente.py` presente na frente).
- `ensaio_ack.py` + `PACOTE_RODADA_ACK.md`: rodada simulada determinística
  e pacote do coordenador (roster do snapshot, passo a passo, formato de
  coleta, regras, pós-GO referenciando o pacote 2g).

## Números medidos (offline)
- Testes `testes_ack.py` **33/33 PASS**: parser (sha errado/curto, rótulo
  2g com sha 2e, versão futura, lixo/não-texto), quorum (limite 120s,
  tardio, dono, 2e±exceção, conflito, desconhecido, roster vazio),
  determinismo byte-idêntico, sha pinado = base 2g, auditoria read-only
  provada por hash de árvore falsa + classificação em árvore falsa.
- Ensaio **14 cenários** (4 GO, 1 GO_CONDICIONAL, 9 NO-GO), steers reais
  enviados 0, cordão nunca ligado, mortos 0; sha256 canônico do ensaio
  `d1a63d8bbd4ed5bf51e30a59927325db991d2d8abea683cbc0d0bb7e850e6bd0`
  (idêntico em 2 rodadas).
- Estresse semeado (seed 20261214): 5000 rodadas do avaliador (metade com
  quorum válido p/ exercitar GO: 2281 GO/condicional, 2719 NO-GO),
  **0 violações** do invariante "GO só com roster inteiro contado e sem
  motivos"; fuzz do parser com 20000 entradas aleatórias sem exceção e
  sem ack-gate espúrio.
- Auditoria real somente leitura (snapshot UTC 2026-12-14T17:23:25Z,
  `resultados/auditoria.json`): 800 dirs (excl. kit/ensaio); **19 vivas
  declaradas** (18 running + 1 aguardando_manual), 22 done, 759 sem
  checkpoint (32 indeterminadas mtime<2h); capacidade **13 provável +
  6 possível + 0 sem_evidência**; adoção gate 2g **0/19** (nenhuma
  evidência genérica/2e também — adoção segue zero, como na 2f); store
  real inexistente; 13 processos Godot via /proc (não tocados). Roster
  nominal com resposta esperada no pacote. **Cordão real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Ack/unanimidade tipo 2PC: coordenador coleta votos de todos; qualquer
  NÃO ou timeout = abort, decisão única registrada antes de anunciar:
  https://debtman.dev/blog/how-two-phase-commit-actually-works
  e https://codeloopback.dev/articles/distributed-transactions-2pc-and-3pc
- Pin por digest, não por rótulo: aprovar artefato exato por sha256,
  verificar que os bytes rodando são os testados; digest não diz quem fez
  (aqui a origem é a base 2g fechada e conferida):
  https://opencontroller.lyzr.com/blog/verify-integrity-of-mcp-servers-and-skills
  e https://www.entigo.com/docs/infralib-agent/supply-chain-verification
  e https://attest.continuu.ms/en/academy/from-source-code-to-delivered-software/
- Rollout encenado com gate por onda: veredito confirmado de todos, quem
  não reportou na janela não é passe, hash divergente para tudo:
  https://devicenexus.ai/guides/staged-robot-rollouts
- Fontes 2d/2e/2f/2g (lease/fencing, cordon/drain, canary/rollback, kill
  switch) herdadas.

## Limites / não provado
Ensaio com frentes simuladas comportadas conforme o roteiro: não prova ack
real, obediência real ao gate/steer/sem-render, drenagem com renders
vivos nem partida medida — pendente da rodada de ack do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria é snapshot e evidência textual (pode ter
falso-positivo de capacidade, ex. script que só menciona Godot; e
falso-negativo, mitigado pelo silêncio=NO-GO p/ toda viva do roster);
roster final é do coordenador, conferido contra agentes steeráveis, com
re-auditoria na hora. Ack declara o sha adotado, não prova uso em runtime
(só o primeiro cordão prova). Residual TOCTOU do 2g herdado sem mudança
(autorizar imediatamente antes do efeito, nunca cachear). Checkpoint kit
v3 do nascimento; biblioteca única. Hashes em MANIFESTO.json.
