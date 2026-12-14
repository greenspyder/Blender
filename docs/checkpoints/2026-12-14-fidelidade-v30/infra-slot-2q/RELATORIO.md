# Infraestrutura 2q — JSON estrito + scan incompleto sinalizado (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2p conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`dd9ab4ab3d5a5e68f4a520e5e50331fa4e90e362a5c34221efb3162fe75c2254`,
PACOTE_RODADA_ACK
`7a853f410bcd4752372d12ad4e094f7c3774a9696c66b783dacadce2ca09176f`,
MANIFESTO `67a6c3f908a367f055d4aedea4283e2633f2369926e1ed61bce41ce3964b36b7`
(22 arquivos), checkpoint
`2f1937923e2963620417ae9841f425fb20414c85cc0138308b92263eaee2560e`, DONE
`8b654ce0f0bea5b9a4f140eaa9a504e526cd755ab894dda6211d73b82558f39d`.
Herdado da 2p: dono capaz obrigatorio, identidade canonica dir x
front_id x BRIEF, status desconhecido/nao-texto indeterminada, schema
fechado, tetos/eco limitado com total, janela<=120, tipos exatos,
testes 94/94, deriva 94, estresse 5000 zero violacoes, fuzz 20k;
auditoria 17 vivas capacidade 10+7 adocao 0/17, identidade
titjob-protoW divergente, cordao NO-GO, ack/fila nao declarados.
**Nao executado:** Godot, cordao real, steers reais, medicao/partida,
espera passiva, toque em frente viva/processo, integracao/commit/push/
fetch/clone. Bases anteriores fechadas nao editadas. **Fila NAO declarada
unico caminho** — gate e o contrato. **Ack real NAO declarado** — pacote
pronto para o coordenador executar quando decidir. Sem entrega visual
nesta frente infra: nenhuma validacao de corpo/print aqui; quando houver
print, vale SEM ROUPA + V30 lado a lado com o jogo na mesma
pose/enquadramento do video ou declarar sem equivalente direto, print
isolado nao basta, portao `max_local`, e Lucas/PC/S25 como portao final.
Prioridades Lucas registradas (nao executadas aqui): perna/bracos/maos/
rosto e circulo preto identificado; H16 perfeito estacionado (nao iterar
no peito), bico novo rejeitado (preferir o anterior), vestido ok,
commits pequenos/frequentes so verificado sem commit feio — esta frente
nao commita, nao 0.2.

## O que foi construido (copia scratch propria, biblioteca checkpoint unica)
- `auditoria_capacidade.py`: **JSON nao-estrito fabricava
  status/identidade na 2p** — chave duplicada last-wins
  (`{"status":"running","status":"done"}` sumia do roster sem sinal,
  ordem inversa inventava viva), byte UTF-8 invalido apagado por
  `decode(errors="ignore")` virava `"running"`/`"a"` limpos com
  identidade nao-divergente, e NaN/Infinity/1e999 eram aceitos como
  numero; provado em probe somente leitura em arvore simulada. Agora
  `_ler_json` e estrito: UTF-8 estrito, chave duplicada em qualquer
  nivel = ilegivel (`object_pairs_hook`), NaN/Infinity rejeitados
  (`parse_constant`), float nao-finito rejeitado (`parse_float`),
  surrogate solto = ilegivel. Doc bem-formado do kit classifica igual
  a 2p (teste com unicode/float validos continua viva).
- **Scan incompleto nunca silencioso:** arquivo elegivel acima de
  DOC_MAX ou com erro de leitura sumia do scan (spawn de Godot atras
  de `render.py` >300KB = `sem_evidencia` + "sem-render esperado",
  sem sinal; idem sha do gate em `.md` grande). Agora
  `scan_incompleto` + `scan_nao_examinados_total`/exemplos (<=5) por
  viva e totais `vivas_scan_truncado_total`/
  `vivas_scan_incompleto_total` na auditoria; capacidade classifica
  pelo examinado e o incompleto fica visivel (NO-GO ate confirmar,
  igual `scan_truncado`). Na auditoria real, `pelve-v14` tem
  scan_incompleto com 33 arquivos nao examinados
  (`data/dump_*.json` acima do teto) — invisivel na 2p.
- `comparar_snapshot`: flip de `scan_truncado`/`scan_incompleto`
  entre snapshots agora e deriva (antes invisivel); campo ausente no
  snapshot velho segue = instrumento novo, nao deriva.
- Eco/nomes de saida sem surrogate (`_seguro`): surrogate solto no
  front_id ou nome de dir com bytes invalidos crashava a escrita do
  JSON da auditoria (UnicodeEncodeError); agora JSON sempre
  registravel.
- `ack_gate.py`: avaliador **inalterado** (so cabecalho 2q); ensaio
  14 cenarios com o mesmo sha canonico da 2o/2p prova que nenhuma
  decisao valida mudou.
- `ensaio_deriva.py`: +6 casos (chave duplicada, UTF-8 invalido,
  NaN/Infinity/float, scan incompleto, flip de scan, surrogate/dir
  invalido) sobre os 94 da 2p.
- `PACOTE_RODADA_ACK.md` atualizado: roster nominal pelo
  `front_id_canonico` do snapshot 2q, regras JSON-estrito/
  scan_incompleto, avaliador/auditoria 2q.

## Numeros medidos (offline)
- Testes `testes_ack.py` **101/101 PASS** (94 da 2p + 7 novos 2q).
- Ensaio 14 cenarios repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisoes e mesmo sha256 canonico da 2o/2p
  `aea83f4b9af13a0eb22bc3dfcd7b65f1898bca5c4c0f09a5e5153c3e8eb81032`).
- Ensaio de deriva **100 casos** (23 parser + 69 quorum/janela/tipos/
  dono/schema/tetos/identidade-capacidade/eco/snapshot/status/tetos-
  reais/JSON-estrito/scan-incompleto + 8 rollback), steers reais 0,
  cordao nunca ligado, store real intocado, mortos 0; sha256 canonico
  `eb927016cdb790af99fabbb45fad58c1b0ebcbb007aeeed49437e98c919ba385`
  (deterministico, conferido no teste).
- Estresse semeado (seed 20261214, invariantes da 2p + flip de scan =
  deriva): 5000 rodadas (2057 GO/condicional, 2943 NO-GO — mesmos da
  2p), **0 violacoes**; fuzz do parser 20000 entradas sem excecao e
  sem ack-gate espurio; flood condicional steer 7712 chars / JSON
  16062 bytes (igual 2p).
- Auditoria real somente leitura (snapshot UTC 2026-12-14T18:28:37.460808+00:00,
  `resultados/auditoria.json`): 841 dirs (excl.
  kit/ensaio); **14 vivas declaradas** (13 running + 1
  aguardando_manual), 65 done, 762 sem checkpoint (13 indeterminadas
  mtime<2h); capacidade **8 provavel + 6 possivel + 0 sem_evidencia**;
  adocao gate 2g **0/14** (nenhuma generica/2e tambem); **1 identidade
  divergente** (titjob-protoW dir x titjob-protow front_id/BRIEF), 0
  duplicadas, 0 status desconhecidos, nenhuma viva com scan_truncado,
  **1 viva com scan_incompleto** (pelve-v14, 33 nao examinados);
  store real inexistente; 11 processos Godot via /proc (nao tocados).
  **Deriva vs 2p em ~6,4min: 17->14 vivas** (entradas:
  pacote-decisao-v18, rosto-prioridade-v3; saidas:
  checkpoints-graduais-rodada5, decisoes-lucas-v18,
  infra-checkpoint-auditoria-1y, perna-titjob-aplicacao-v2,
  rosto-prioridade-v2; mudanca: nadegas-costura-v14 running ->
  aguardando_manual) — roster de pacote anterior nao vale; congelar
  na hora e NO-GO se divergir na coleta. Roster nominal no pacote.
  **Cordao real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Chave duplicada em JSON: RFC 8259 diz que nomes SHOULD ser unicos e
  o comportamento com repetidos e imprevisivel (last-wins, first-wins
  ou rejeitar conforme o parser = parser differential); a defesa e
  rejeitar na fronteira via `object_pairs_hook`:
  https://www.jsonprettifier.com/blog/json-duplicate-keys e
  https://www.jsonfyi.com/learn/duplicate-key-json
- Python `json` aceita NaN/Infinity/-Infinity fora da spec por
  padrao; `parse_constant` existe para rejeitar numeros JSON
  invalidos: https://docs.python.org/3.9/library/json.html#json.loads
- Fontes 2d-2p (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliacao, membership/
  quorum, parser/identidade differential, tipo exato, janela
  limitada, fail-closed por omissao, schema fechado, estado
  desconhecido, eco limitado CWE-400, identidade canonica, tetos
  CWE-770, unhashable) herdadas.

## Limites / nao provado
Ensaio com frentes simuladas e store temporario: nao prova ack real,
obediencia real ao gate/steer/sem-render, drenagem com renders vivos
nem partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria e snapshot e evidencia textual
(falso-positivo/negativo de capacidade possiveis; silencio=NO-GO
mitiga o negativo); scan_truncado/incompleto sinaliza frente cuja
evidencia pode estar incompleta (conferir antes da rodada;
pelve-v14 no snapshot 2q); roster final e do coordenador, conferido
contra agentes steeraveis, re-auditado na hora — a deriva medida
(17->14 em ~6,4min) mostra que snapshot anterior nao serve como
roster. JSON estrito pode marcar ilegivel doc legitimo com chave
duplicada/NaN escrito por ferramenta leniente — e o comportamento
fail-closed desejado (status desconhecido/indeterminada recente,
nunca viva fabricada nem sumico silencioso). Identidade divergente
sinalizada nao e resolvida aqui: quem confirma o mapeamento
dir<->front_id/BRIEF e o coordenador (ack sempre pelo
front_id_canonico). Ack declara o sha adotado, nao prova uso em
runtime (so o primeiro cordao prova). Residual TOCTOU do 2g herdado
sem mudanca. Checkpoint kit v3 do nascimento (gerador
`gerar_frente_v3.py`, validacao estrita ok, plan/run; etapas manuais
02/06 declaradas); biblioteca unica, PYTHONPATH sem fork. Hashes em
MANIFESTO.json.
