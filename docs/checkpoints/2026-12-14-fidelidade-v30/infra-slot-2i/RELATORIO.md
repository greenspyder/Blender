# Infraestrutura 2i — roster/capacidade/adoção atualizados + deriva parser/quorum/rollback (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2h conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`216b8ec2ea887bb3d7284dd46238a235a2724860a8dd30016d680aaccfb8432c`,
PACOTE_RODADA_ACK
`951009933ac304f910bae971134cf15c1a44930d8583dea2539edb8872f2821b`,
MANIFESTO `b21cfd9db7d6156ec16ae2382f0a4c2acb5b17b1b87d58863396977e17f18ffa`,
auditoria 2h `6f602fafdd806445c650868ceff0d9cd7f301885ed6052d19546b7161b7d54d9`,
gate 2g `3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`,
gate 2e `13238b4c8dd59f3fb32d82f95f61826a730e89191b0ab968cade96580cd93858`.
Herdado da 2h: testes 33/33, ensaio 14 cenários, estresse 5000/fuzz 20k,
auditoria 19 vivas capacidade 13 provável+6 possível adoção 0/19 store
inexistente cordão NO-GO. **Não executado:** Godot, cordão real, steers
reais, medição/partida, espera passiva, toque em frente viva/processo,
integração/commit/push/fetch/clone. Bases 2d/2e/2f/2g/2h fechadas não
editadas. **Fila NÃO declarada único caminho** — gate é o contrato. **Ack
real NÃO declarado** — pacote pronto para o coordenador executar quando
decidir. H16 perfeito/tL rejeitado/vestido ok herdados, não reabertos.

## O que foi construído (cópia scratch própria, biblioteca checkpoint única)
- `ack_gate.py` endurecido anti-deriva. Achados provados na cópia 2h
  antes do patch: `t_s=NaN` passava nas comparações e virava **GO
  espúrio**; entrada de ack não-objeto quebrava o avaliador
  (`AttributeError`). Correções: `t_s`/janela finitos obrigatórios,
  ack/roster malformado = rejeitado/NO-GO sem exceção, texto não-ASCII ou
  de controle (NBSP, zero-width, homoglyph) inválido — um significado
  canônico só, ambiguidade rejeitada em vez de resolvida por leniência.
- `auditoria_capacidade.py` + `comparar_snapshot()`: deriva entre
  snapshots (entradas/saídas/mudanças de status/capacidade/adoção),
  somente leitura.
- `ensaio_deriva.py`: deriva de parser (19 variantes quase-canônicas),
  quorum (frente entra/sai na janela, dono trocado, exceção 2e de outra
  frente, tempo malformado, tardio+recoleta) e rollback do kit 2g em
  store temporário (acionar 2× idempotente, dono zumbi negado, não-dono
  com gate aberto, remover ROLLBACK não ressuscita token, ciclo novo com
  token maior, reacionar fenceia o dono novo).
- `PACOTE_RODADA_ACK.md` atualizado: roster do snapshot 2i, regra do
  roster congelado como época da rodada, formato canônico, avaliador 2i.

## Números medidos (offline)
- Testes `testes_ack.py` **44/44 PASS** (33 herdados 2h + 11 novos de
  deriva: NaN/inf, malformado sem crash, janela NaN, NBSP/zero-width/
  crase, ensaio de deriva determinístico, comparar_snapshot).
- Ensaio 2h repetido **14 cenários** (4 GO, 1 GO_CONDICIONAL, 9 NO-GO),
  sha256 canônico idêntico ao da 2h
  `d1a63d8bbd4ed5bf51e30a59927325db991d2d8abea683cbc0d0bb7e850e6bd0`
  (endurecimento não mudou nenhum cenário válido).
- Ensaio de deriva **43 casos** (19 parser + 16 quorum + 8 rollback),
  steers reais 0, cordão nunca ligado, store real intocado, mortos 0;
  sha256 canônico
  `230a324873544bc43504d553e6d4c484dba9c09778ace3cde0f3f0232d76a6d9`
  (idêntico em 2 rodadas).
- Estresse semeado (seed 20261214, agora com NaN/inf e variantes
  derivadas no sorteio): 5000 rodadas (2241 GO/condicional, 2759 NO-GO),
  **0 violações** do invariante "GO só com roster inteiro contado e sem
  motivos"; fuzz do parser 20000 entradas sem exceção e sem ack-gate
  espúrio.
- Auditoria real somente leitura (snapshot UTC 2026-12-14T17:33:42Z,
  `resultados/auditoria.json`): 803 dirs (excl. kit/ensaio); **16 vivas
  declaradas** (15 running + 1 aguardando_manual), 26 done, 761 sem
  checkpoint (30 indeterminadas mtime<2h); capacidade **11 provável +
  5 possível + 0 sem_evidência**; adoção gate 2g **0/16** (nenhuma
  evidência genérica/2e também); store real inexistente; 12 processos
  Godot via /proc (não tocados). **Deriva vs 2h em ~10min: 19→16 vivas**
  (saídas: infra-checkpoint-auditoria-1n, panties-pele-v11,
  rosto-prioridade; titjob-bracos-v6 running→aguardando_manual) — o
  roster envelhece rápido, daí congelar na hora e NO-GO se divergir na
  coleta. Roster nominal no pacote. **Cordão real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Deriva: diferença nomeável entre estado declarado e real, detectada em
  modo somente leitura e reconciliada por decisão (adotar/reverter), não
  por botão; convergência sobre arquivo velho é o risco:
  https://www.engineer-atlas.dev/cloud/learn/infrastructure-drift e
  https://www.plaintextsecurity.org/10-automation/modules/04-configuration-management/
- Parser differential: dois leitores do mesmo texto com significados
  diferentes é a vulnerabilidade; defesa = um parser canônico estrito,
  ambiguidade rejeitada:
  https://academy.redvolt.ai/learn/api-security/api-data-formats-and-parsing-attacks
  e https://www.codereviewlab.com/learning/parser-differentials
- Quorum/membership/fencing: quem pode votar muda o denominador; mudança
  de membership precisa ser decisão registrada (aqui: roster congelado =
  época, divergência = NO-GO/ciclo novo) e fencing token/época faz o
  recurso rejeitar quem não é mais corrente:
  https://learn.programmingline.com/learn/system-design/system-design-consensus-membership-and-split-brain-prevention
  e https://contentintech.com/learn/system-design/consensus-coordination
- Fontes 2d/2e/2f/2g/2h (lease/fencing, cordon/drain, canary/rollback,
  kill switch, 2PC, pin por digest) herdadas.

## Limites / não provado
Ensaio com frentes simuladas e store temporário: não prova ack real,
obediência real ao gate/steer/sem-render, drenagem com renders vivos nem
partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria é snapshot e evidência textual (falso-
positivo/negativo de capacidade possíveis; silêncio=NO-GO mitiga o
negativo); roster final é do coordenador, conferido contra agentes
steeráveis, re-auditado na hora — a deriva medida (19→16 em ~10min)
mostra que snapshot de pacote anterior não serve como roster. Ack declara
o sha adotado, não prova uso em runtime (só o primeiro cordão prova).
Residual TOCTOU do 2g herdado sem mudança. Checkpoint kit v3 do
nascimento (gerador `gerar_frente_v3.py`, validação estrita ok, plan/run);
biblioteca única. Hashes em MANIFESTO.json.
