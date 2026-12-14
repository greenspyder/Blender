# Infraestrutura 2m — roster/capacidade/adoção atualizados + deriva dono/schema/tetos/saída (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2l conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`bb0e80311bd21b56bceef50c2d2319fd2497dbc4fa9f4f0fe7088dbb6f0b6012`,
PACOTE_RODADA_ACK
`4b4125ca6327583a80ff6e582958fb9307a97f2770143439cec2b19be0997463`,
MANIFESTO `5677355c2c33426c83b074ce13d33e2680156502de29b8b4a72155c0199873b6`
(22 arquivos), checkpoint
`8092d79be3e462d47db359754ca41df7d678130d4b8e7a5326383683d0509961`, DONE
`30227324464e17480e88ab1de3f14acc9b45dacc9fe535aba4ddf36e0546c797`.
Herdado da 2l: janela só 0<janela<=120, tipos exatos na fronteira,
testes 64/64, deriva 66, estresse 5000 0 violações, fuzz 20k; auditoria
17 vivas capacidade 11+6 adoção 0/17 cordão NO-GO. **Não executado:**
Godot, cordão real, steers reais, medição/partida, espera passiva, toque
em frente viva/processo, integração/commit/push/fetch/clone. Bases
anteriores fechadas não editadas. **Fila NÃO declarada único caminho** —
gate é o contrato. **Ack real NÃO declarado** — pacote pronto para o
coordenador executar quando decidir. Prioridades Lucas registradas (não
executadas aqui): perna/braços/mãos/rosto e círculo preto identificado;
H16 perfeito estacionado (não iterar no peito), bico novo rejeitado
(preferir o anterior), commits pequenos/frequentes verificados sem
commit feio — esta frente não commita.

## O que foi construído (cópia scratch própria, biblioteca checkpoint única)
- `ack_gate.py` endurecido anti-deriva de dono/schema/tetos/saída.
  Achados provados na cópia 2l antes do patch: **`dono_id=None` (default)
  virava GO mesmo com todos `sem-render`** (esquecer de nomear o dono
  apagava a exigência de ack-gate do dono — fail-open por omissão);
  **eco cru de `dono_id`/`janela_s` quebrava o registro JSON da decisão**
  (`object()` não serializa; `10**5000` estoura o limite de dígitos);
  **front_id desconhecido gigante ecoado inteiro** (1M chars medido) e
  **roster/acks/exceções sem teto** (flood de 200000 acks = 200000
  rejeitados); **chaves extras em roster/ack e `capaz_render` de tipo
  errado ignorados** (outro leitor pode dar significado à chave que este
  ignora — parser differential); **exceção de obediência para frente fora
  do roster ignorada** (exceção velha = deriva não sinalizada).
  Correções: dono obrigatório no roster com ack-gate (`None` =
  `dono_nao_nomeado` NO-GO); retorno sempre JSON-seguro e limitado (eco
  só canônico/validado, desconhecido não-canônico vira placeholder
  `<front_id_invalido>`); tetos roster<=512, acks<=4096, exceções<=512
  (acima = NO-GO, processa só até o teto); schema fechado
  (ack = exatamente `{front_id,texto,t_s}`; roster subset
  `{front_id,capaz_render}`, capaz bool exato ou None); exceção fora do
  roster = NO-GO. Ambiguidade rejeitada, nunca normalizada.
- `auditoria_capacidade.py`/`ensaio_ack.py` idênticos à 2l (comparável);
  auditoria com `deriva_vs_2l`, somente leitura.
- `ensaio_deriva.py`: +8 casos dono/schema/tetos/eco no quorum (dono
  omitido todos sem-render, chave extra ack/roster, capaz tipo errado,
  exceção fora do roster, acks acima do teto, desconhecido gigante,
  dono objeto com retorno JSON-seguro) sobre parser 23 + quorum 35 +
  rollback 8 da 2l; todo caso de quorum agora exige `json.dumps(decisão)`.
- `PACOTE_RODADA_ACK.md` atualizado: roster nominal do snapshot 2m,
  dono obrigatório/schema fechado/tetos como regra, formato byte-exato,
  avaliador/aviso 2m.

## Números medidos (offline)
- Testes `testes_ack.py` **70/70 PASS** (64 da 2l + 6 novos 2m).
- Ensaio 14 cenários repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisões da 2l; sha256 canônico muda para
  `bc77f6c337536f2fc0b1dd7b9474ec7dabd1de7162ace798fe2819a124d52ed4`
  porque o cenário roster-vazio sem dono agora também registra
  `dono_nao_nomeado`; nenhum cenário válido mudou de decisão).
- Ensaio de deriva **74 casos** (23 parser + 43 quorum/janela/tipos/
  dono/schema/tetos + 8 rollback), steers reais 0, cordão nunca ligado,
  store real intocado, mortos 0; sha256 canônico
  `9724c4ef9b898849fb6225634cc6749095442edcc78c97ff45f9d7ffb92e2726`
  (determinístico, conferido no teste).
- Estresse semeado (seed 20261214, agora com `janela_s=object()` no
  sorteio e invariante reforçado: GO só com `dono_ok` verdadeiro e
  decisão serializável em JSON): 5000 rodadas (2014 GO/condicional,
  2986 NO-GO — 1 GO a menos que a 2l: o dono-omitido que virava GO),
  **0 violações**; fuzz do parser 20000 entradas sem exceção e sem
  ack-gate espúrio.
- Auditoria real somente leitura (snapshot UTC 2026-12-14T17:58:45.338015+00:00,
  `resultados/auditoria.json`): 819 dirs (excl.
  kit/ensaio); **15 vivas declaradas** (15 running), 41 done, 763 sem
  checkpoint (24 indeterminadas mtime<2h); capacidade **8 provável + 7
  possível + 0 sem_evidência**; adoção gate 2g **0/15** (nenhuma
  evidência genérica/2e também); store real inexistente; 10 processos
  Godot via /proc (não tocados). **Deriva vs 2l em ~10,7min: 17→15
  vivas** (entradas: checkpoints-graduais-fidelidade-v30,
  pacote-decisao-v17; saídas: circulo-preto-barriga-titjob,
  perna-titjob-aplicacao, perna-titjob-prioridade, titjob-squeeze-v28)
  — roster de pacote anterior não vale; congelar na hora e NO-GO se
  divergir na coleta. Roster nominal no pacote. **Cordão real segue
  NO-GO.**

## Fontes (pesquisadas nesta frente)
- Fail-closed por omissão: sujeito/dono ausente = negação, nunca
  permissão; autorização é concessão positiva, default é deny:
  https://doc.laravel-iam-node.padosoft.com/concepts/fail-closed/ e
  https://nhimg.org/faq/how-should-teams-design-authorization-checks-so-they-fail-closed-instead-of-open/
- Tetos explícitos de recurso (array/string/JSON) contra consumo sem
  limite (CWE-400/API4): limitar antes de processar:
  https://soundscode.com/api-security/api-sec-resource-exhaustion e
  https://programming.tamnd.com/uncontrolled-resource-consumption/
- Schema fechado (`additionalProperties: false`): campo desconhecido
  rejeitado, não ignorado — ignorar é onde o differential/mass-assignment
  mora: https://www.compilenrun.com/docs/fundamental/security/sec-api-security/sec-api-input-validation/
  e https://www.schemavalidation.org/mongodb-json-schema-validation-architecture/security-boundaries-in-schema-design/preventing-injection-with-additionalproperties-false/
- Fontes 2d–2l (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliação, membership/quorum,
  parser/identidade differential, tipo exato CWE-1287, janela limitada)
  herdadas.

## Limites / não provado
Ensaio com frentes simuladas e store temporário: não prova ack real,
obediência real ao gate/steer/sem-render, drenagem com renders vivos nem
partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria é snapshot e evidência textual (falso-
positivo/negativo de capacidade possíveis; silêncio=NO-GO mitiga o
negativo); roster final é do coordenador, conferido contra agentes
steeráveis, re-auditado na hora — a deriva medida (17→15 em ~10,7min)
mostra que snapshot anterior não serve como roster. Ack declara o sha
adotado, não prova uso em runtime (só o primeiro cordão prova). Residual
TOCTOU do 2g herdado sem mudança. Checkpoint kit v3 do nascimento
(gerador `gerar_frente_v3.py`, validação estrita ok, plan/run);
biblioteca única. Hashes em MANIFESTO.json.
