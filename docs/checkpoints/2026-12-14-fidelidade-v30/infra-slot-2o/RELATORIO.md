# Infraestrutura 2o — saída limitada completa + BRIEF na identidade + snapshot fail-closed (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2n conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`e299fc7ea3538e731121d8a6b341972ce92434dc6e87ebbfd46d51afaf4e5fdf`,
PACOTE_RODADA_ACK
`3e8df26bbdb9054795a1c006c8c4984ec7840159b34c515cf08ef2569baefdeb`,
MANIFESTO `0b2f19f882b9f56d2f2fdba2081bf8862fa6a04235848f1496ac01594336e70e`
(22 arquivos), checkpoint
`4aa69f89e3e4dcaf7631cd60e1af6a94e84f187c998255537b688a579f07ea20`, DONE
`17350778c9368ccb80a65c9c72b727149747f6861c24896192b86fcbaa50e1dc`.
Herdado da 2n: dono capaz obrigatorio, identidade declarada x dir,
status desconhecido indeterminada, schema fechado, tetos, janela<=120,
tipos exatos, testes 78/78, deriva 83, estresse 5000 0 violacoes, fuzz
20k; auditoria 16 vivas capacidade 10+6 adocao 0/16 cordao NO-GO.
**Nao executado:** Godot, cordao real, steers reais, medicao/partida,
espera passiva, toque em frente viva/processo, integracao/commit/push/
fetch/clone. Bases anteriores fechadas nao editadas. **Fila NAO declarada
unico caminho** — gate e o contrato. **Ack real NAO declarado** — pacote
pronto para o coordenador executar quando decidir. Sem entrega visual
nesta frente infra: nenhuma validacao de corpo/print aqui; quando houver
print, vale sem roupa + V30 lado a lado na mesma pose/enquadramento do
video ou declarar sem equivalente direto, portao `max_local`, e
Lucas/PC/S25 como portao final. Prioridades Lucas registradas (nao
executadas aqui): perna/bracos/maos/rosto e circulo preto identificado;
H16 perfeito estacionado (nao iterar no peito), bico novo rejeitado
(preferir o anterior), vestido ok, commits pequenos/frequentes
verificados sem commit feio — esta frente nao commita, nao 0.2.

## O que foi construido (copia scratch propria, biblioteca checkpoint unica)
- `ack_gate.py`: **steer GO_CONDICIONAL floodava na 2n** — embutia
  todas as condicionais 2e (roster 512 ids ~115 chars todos
  2e+excecao: steer 60913 chars, JSON 69263 bytes; o eco limitado da
  2n cobria as listas, nao o texto colado pelo coordenador). Agora
  limitado a 64 com `(total=N)`, mesmo formato do NO-GO: mesmo flood
  gera steer 7712 chars e JSON 16062 bytes. Nenhuma decisao valida
  muda (so o texto do steer condicional ganha o total).
- `auditoria_capacidade.py`: **eco floodava** (status/tipo_brief/
  identidade declarados de 200k chars = JSON ~1,2MB, status virava
  chave do contador) — eco limitado a 64 chars/placeholder de tipo,
  contador agrega desconhecidos; **BRIEF.json nome** (identidade do
  kit v3) nao era conferido — presente e diferente do dir E do
  canonico = `identidade_divergente` (ausente nao diverge sozinho:
  frentes antigas sem BRIEF/schema; no roster real nenhuma divergencia
  nova alem da titjob-protoW conhecida, cujo BRIEF bate com o
  canonico); **status_desconhecidos truncava em 40 sem total** (100
  estranhas = eco 40 silencioso) — agora `status_desconhecidos_total`
  e idem identidades divergentes/duplicadas; leitura de
  checkpoint/front/BRIEF com teto 300000 bytes (acima = ilegivel,
  fail-closed, sem ler inteiro) e hash do `gate_cliente.py` em fluxo;
  **`comparar_snapshot` quebrava** com snapshot malformado
  (TypeError/KeyError), colapsava frente duplicada sem sinal
  (vivas_antes=1 de 2) e floodava mudancas (1536, ~307KB) — agora
  malformado/duplicado = deriva sinalizada sem excecao, eco <=64 com
  totais, vivas_antes/agora brutos, chave de frente integral.
- `ensaio_deriva.py`: +6 casos (flood condicional, snapshot
  vivas-nao-lista/item-nao-objeto/sem-frente/duplicada, mudancas
  flood) sobre os 83 da 2n.
- `PACOTE_RODADA_ACK.md` atualizado: roster nominal pelo
  `front_id_canonico` do snapshot 2o, regras saida-limitada/BRIEF/
  snapshot, avaliador 2o.

## Numeros medidos (offline)
- Testes `testes_ack.py` **86/86 PASS** (78 da 2n + 8 novos 2o).
- Ensaio 14 cenarios repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisoes da 2n; sha256 canonico muda para
  `aea83f4b9af13a0eb22bc3dfcd7b65f1898bca5c4c0f09a5e5153c3e8eb81032`
  pelo `(total=1)` no steer condicional; nenhuma decisao valida mudou).
- Ensaio de deriva **89 casos** (23 parser + 58 quorum/janela/tipos/
  dono/schema/tetos/identidade-capacidade/eco/snapshot + 8 rollback),
  steers reais 0, cordao nunca ligado, store real intocado, mortos 0;
  sha256 canonico
  `630cc40e5df21cf83b13c3216a82422fd5957223761fe2b21dc171af33fc5bee`
  (deterministico, conferido no teste).
- Estresse semeado (seed 20261214, invariantes da 2n + flood
  condicional deterministico steer 7712/JSON 16062): 5000 rodadas
  (2057 GO/condicional, 2943 NO-GO — mesmos da 2n), **0 violacoes**;
  fuzz do parser 20000 entradas sem excecao e sem ack-gate espurio.
- Auditoria real somente leitura (snapshot UTC
  2026-12-14T18:15:27.551974+00:00, `resultados/auditoria.json`): 830
  dirs (excl. kit/ensaio); **15 vivas declaradas** (15 running), 53
  done, 762 sem checkpoint (15 indeterminadas mtime<2h); capacidade
  **8 provavel + 7 possivel + 0 sem_evidencia**; adocao gate 2g
  **0/15** (nenhuma generica/2e tambem); **1 identidade divergente**
  (titjob-protoW dir x titjob-protow front_id/BRIEF), 0 duplicadas, 0
  status desconhecidos; store real inexistente; 12 processos Godot via
  /proc (nao tocados). **Deriva vs 2n em ~6,1min: 16->15 vivas**
  (entradas: decisoes-lucas-v18, titjob-squeeze-v33; saidas:
  circulo-preto-barriga-titjob-v2, pacote-decisao-v17, peca-pelve-v14;
  sem mudancas de capacidade/adocao nas comuns) — roster de pacote
  anterior nao vale; congelar na hora e NO-GO se divergir na coleta.
  Roster nominal no pacote. **Cordao real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Tetos tambem na saida/eco (CWE-400): limitar itens e tamanho
  retornados, nao so a entrada; truncamento sempre com total:
  https://programming.tamnd.com/uncontrolled-resource-consumption/ e
  https://safeguard.sh/resources/blog/cwe-400-uncontrolled-resource-consumption
- Identidade canonica antes da decisao: autorizar uma representacao e
  operar outra (dir x front_id x BRIEF nome) responde a pergunta
  errada; resolver p/ a identidade canonica e rejeitar alias ambiguo:
  https://nalar.dev/canonicalize-resource-identifiers-before-authorization/
  e https://nhimg.org/faq/how-do-developers-prevent-authentication-bypass-by-alternate-name/
- Fontes 2d-2n (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliacao, membership/quorum,
  parser/identidade differential, tipo exato CWE-1287, janela limitada,
  fail-closed por omissao, schema fechado, estado desconhecido) herdadas.

## Limites / nao provado
Ensaio com frentes simuladas e store temporario: nao prova ack real,
obediencia real ao gate/steer/sem-render, drenagem com renders vivos nem
partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria e snapshot e evidencia textual (falso-
positivo/negativo de capacidade possiveis; silencio=NO-GO mitiga o
negativo); roster final e do coordenador, conferido contra agentes
steeraveis, re-auditado na hora — a deriva medida (16->15 em ~6,1min)
mostra que snapshot anterior nao serve como roster. Identidade
divergente sinalizada nao e resolvida aqui: quem confirma o mapeamento
dir<->front_id/BRIEF e o coordenador (ack sempre pelo
front_id_canonico). Ack declara o sha adotado, nao prova uso em runtime
(so o primeiro cordao prova). Residual TOCTOU do 2g herdado sem mudanca.
Checkpoint kit v3 do nascimento (gerador `gerar_frente_v3.py`, validacao
estrita ok, plan/run; etapas manuais 02/06 declaradas); biblioteca unica.
Hashes em MANIFESTO.json.
