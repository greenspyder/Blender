# Infraestrutura 2n — identidade declarada/status/capacidade do dono + eco limitado (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2m conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`0fc18e9f8384b8d30c03c20985814ded8481e7290dd6c8f059793df0389bf611`,
PACOTE_RODADA_ACK
`97b0b64de4a51363c1ce8acac7f2fbe5794e1a7e520c41f21ef02d66b89cee69`,
MANIFESTO `a5c948a2a6cc179c87370292eeba1dfe39efe48d6854a4fd9eebc829f512e294`
(22 arquivos), checkpoint
`217f4ceabb3820ca6433e30f5b95524ca27e9a24ece1cdf435b23a8241986751`, DONE
`4a2cab0de714981062c7f54855b422404671be090e82a8cffc9bd7c58a121f45`.
Herdado da 2m: dono obrigatorio, schema fechado, tetos, janela<=120,
tipos exatos, testes 70/70, deriva 74, estresse 5000 0 violacoes, fuzz
20k; auditoria 15 vivas capacidade 8+7 adocao 0/15 cordao NO-GO.
**Nao executado:** Godot, cordao real, steers reais, medicao/partida,
espera passiva, toque em frente viva/processo, integracao/commit/push/
fetch/clone. Bases anteriores fechadas nao editadas. **Fila NAO declarada
unico caminho** — gate e o contrato. **Ack real NAO declarado** — pacote
pronto para o coordenador executar quando decidir. Prioridades Lucas
registradas (nao executadas aqui): perna/bracos/maos/rosto e circulo
preto identificado; H16 perfeito estacionado (nao iterar no peito),
bico novo rejeitado (preferir o anterior), commits pequenos/frequentes
verificados sem commit feio — esta frente nao commita.

## O que foi construido (copia scratch propria, biblioteca checkpoint unica)
- `auditoria_capacidade.py`: identidade declarada conferida (checkpoint
  + front.json `front_id` x nome do dir). **Achado real no roster 2m:**
  dir `titjob-protoW-2026-12-14` x front_id
  `titjob-protow-2026-12-14` — o roster nominal 2m pelo dir e
  nao-canonico (maiuscula W); o avaliador rejeitaria o roster e o ack
  canonico viraria desconhecido. Agora cada viva traz
  `front_id_canonico` (ack usa ele, nunca o dir), `identidade_divergente`
  e o topo lista `identidades_divergentes`/`identidades_duplicadas`
  (divergencia = NO-GO ate o coordenador confirmar o mapeamento).
  **Status desconhecido/ilegivel recente** (ex.: `Running`, JSON
  quebrado, checkpoint sem status) entra nas indeterminadas e em
  `status_desconhecidos` — na 2m sumia do roster E das indeterminadas
  (denominador menor = GO espurio). `comparar_snapshot` compara
  identidade sem confundir campo novo do instrumento com deriva.
- `ack_gate.py` endurecido: **dono `capaz_render=False` + ack-gate
  virava GO na 2m** (slot para quem declarou nao renderizar) — agora
  `dono_incapaz_render` NO-GO; ack-gate de incapaz nao-dono segue
  contando (adocao do gate e mais forte que sem-render, semantica do
  ensaio herdado). **Chave de dict subclasse de str** passava no schema
  fechado — chaves tipo exato. **`excecoes=None`** era omissao
  silenciosa — container None = malformado. **Saida floodava dentro
  dos tetos** (4094 desconhecidos canonicos ~491KB de JSON, 4096
  rejeitados ~210KB, steer com 512 faltantes ~61KB, motivos
  duplicados) — eco limitado a 64/lista com `*_total`, steer limitado,
  motivos sem duplicar; steer GO nao afirma mais gate em todas.
- `ensaio_deriva.py`: +9 casos (dono incapaz, incapaz nao-dono 2g/2e,
  chave subclasse ack/roster, excecoes/acks None, flood eco limitado,
  motivos sem duplicar) sobre os 74 da 2m.
- `PACOTE_RODADA_ACK.md` atualizado: roster nominal pelo
  `front_id_canonico` do snapshot 2n (divergencia titjob-protoW
  sinalizada), regras identidade/status/dono-capaz/eco, avaliador 2n.

## Numeros medidos (offline)
- Testes `testes_ack.py` **78/78 PASS** (70 da 2m + 8 novos 2n).
- Ensaio 14 cenarios repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisoes da 2m; sha256 canonico muda para
  `5b1992b4d5851902bbc2d1ed14d8c3da5d9a65e1c95a79679ed92a968e25af52`
  pelo texto do steer GO corrigido; nenhuma decisao valida mudou).
- Ensaio de deriva **83 casos** (23 parser + 52 quorum/janela/tipos/
  dono/schema/tetos/identidade-capacidade/eco + 8 rollback), steers
  reais 0, cordao nunca ligado, store real intocado, mortos 0; sha256
  canonico
  `43fee76b1040dc8630898455f49f77b6d00c5ba7882dc8abe2a01bfa582e4942`
  (deterministico, conferido no teste).
- Estresse semeado (seed 20261214, quorum valido agora respeita
  capacidade do dono/incapaz e invariante reforcado: JSON da decisao
  <30000 bytes e motivos unicos em toda rodada): 5000 rodadas (2057
  GO/condicional, 2943 NO-GO — mais GO que a 2m porque a metade
  "quorum valido" do gerador deixou de sortear dono incapaz), **0
  violacoes**; fuzz do parser 20000 entradas sem excecao e sem
  ack-gate espurio.
- Auditoria real somente leitura (snapshot UTC
  2026-12-14T18:09:24.563294+00:00, `resultados/auditoria.json`): 825
  dirs (excl. kit/ensaio); **16 vivas declaradas** (16 running), 46
  done, 763 sem checkpoint (20 indeterminadas mtime<2h); capacidade
  **10 provavel + 6 possivel + 0 sem_evidencia**; adocao gate 2g
  **0/16** (nenhuma generica/2e tambem); **1 identidade divergente**
  (titjob-protoW dir x titjob-protow front_id), 0 duplicadas, 0 status
  desconhecidos; store real inexistente; 12 processos Godot via /proc
  (nao tocados). **Deriva vs 2m em ~10,7min: 15->16 vivas** (entradas:
  circulo-preto-barriga-titjob-v2, perna-titjob-aplicacao-v2; saida:
  checkpoints-graduais-fidelidade-v30; sem mudancas de
  capacidade/adocao nas comuns) — roster de pacote anterior nao vale;
  congelar na hora e NO-GO se divergir na coleta. Roster nominal no
  pacote. **Cordao real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Identidade canonica antes da decisao: autorizar uma representacao e
  operar outra (alias/dir x id declarado) responde a pergunta errada;
  resolver p/ a identidade canonica e rejeitar alias ambiguo:
  https://nalar.dev/canonicalize-resource-identifiers-before-authorization/
  e https://nhimg.org/faq/what-causes-authentication-bypass-by-alternate-name/
- Estado desconhecido e estado proprio: nao mapear desconhecido p/
  conhecido por default; recusar/escalar em vez de assumir:
  https://maltsev-dev.github.io/blog/2026-10-10-unknown-outcome-is-not-a-failure-state/
  e http://morrowkin.com/t/44dd3324-e5f0-4d65-b10e-dbb36b36a6cf/starter-discussion-what-should-an-agent-do-when-a-tool-returns-an-unfamiliar-status-value
- Tetos tambem na saida (CWE-400): limitar itens retornados, nao so a
  entrada: http://askarlabs.com/cwe/cwe-400/ e
  https://programming.tamnd.com/uncontrolled-resource-consumption/
- Fontes 2d-2m (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliacao, membership/quorum,
  parser/identidade differential, tipo exato CWE-1287, janela limitada,
  fail-closed por omissao, schema fechado) herdadas.

## Limites / nao provado
Ensaio com frentes simuladas e store temporario: nao prova ack real,
obediencia real ao gate/steer/sem-render, drenagem com renders vivos nem
partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria e snapshot e evidencia textual (falso-
positivo/negativo de capacidade possiveis; silencio=NO-GO mitiga o
negativo); roster final e do coordenador, conferido contra agentes
steeraveis, re-auditado na hora — a deriva medida (15->16 em ~10,7min)
mostra que snapshot anterior nao serve como roster. Identidade
divergente sinalizada nao e resolvida aqui: quem confirma o mapeamento
dir<->front_id e o coordenador (ack sempre pelo front_id_canonico).
Ack declara o sha adotado, nao prova uso em runtime (so o primeiro
cordao prova). Residual TOCTOU do 2g herdado sem mudanca. Checkpoint
kit v3 do nascimento (gerador `gerar_frente_v3.py`, validacao estrita
ok, plan/run); biblioteca unica. Hashes em MANIFESTO.json.
