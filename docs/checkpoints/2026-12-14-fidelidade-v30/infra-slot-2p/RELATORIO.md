# Infraestrutura 2p — status nao-texto nao crasha auditoria + tetos reais (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2o conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`c4264d0a2648c2677064fb71651fd50630896f20ebe70607e7be7f80f8c38771`,
PACOTE_RODADA_ACK
`7108cbe17495033f7ef0c55405e6a44e7292209a023b4c84846082e07c0195c0`,
MANIFESTO `23dbb25ee9695cc3402d03324db58cd18c2fde5928d46380dd0a7e23c3c8f59e`
(22 arquivos), checkpoint
`ffd47ea558f1255adc015c078e0f8437cdf2b1ea90b5bcce577a335f25ff6949`, DONE
`dc09dd8c72488e1a5fd1695a1e9514e4ffac8ab1a9ba12ce5d5f22d02167fa15`.
Herdado da 2o: dono capaz obrigatorio, identidade canonica dir x
front_id x BRIEF, status desconhecido indeterminada, schema fechado,
tetos/eco limitado com total, janela<=120, tipos exatos, testes 86/86,
deriva 89, estresse 5000 zero violacoes, fuzz 20k; auditoria 15 vivas
capacidade 8+7 adocao 0/15, identidade titjob-protoW divergente,
cordao NO-GO, ack/fila nao declarados.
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
- `auditoria_capacidade.py`: **status nao-texto crashava a auditoria
  2o inteira** — checkpoint.json com `{"status": []}` ou
  `{"status": {}}` levantava TypeError unhashable em
  `status in _STATUS_CONHECIDOS` (set membership), provado em probe
  somente leitura em arvore simulada: uma frente malformada derrubava
  o roster de todas (sem auditoria, sem denominador p/ o quorum).
  Agora status so e conhecido com tipo str exato; nao-texto =
  desconhecido + indeterminada se recente, eco placeholder de tipo.
- **Tetos que nao existiam / nao eram reais:** gate_cliente.py era
  hasheado sem teto (20MB lidos inteiros no probe; gate 2g real tem
  10675 bytes) — `GATE_MAX=1_000_000`, acima =
  `gate_copia_divergente` sem hashear, hash em fluxo com corte;
  scan rglob sem teto de itens (3000 arquivos = 4,37s numa frente) —
  `SCAN_MAX=2000` entradas/frente com `scan_truncado` sinalizado e
  `scan_entradas_examinadas` (truncamento nunca silencioso; na
  auditoria real nenhuma viva truncou, maximo 1693 entradas);
  `comparar_snapshot` sem teto de vivas (200k = 8,07s) —
  `VIVAS_MAX=4096`, acima = malformado `vivas_acima_do_teto`/deriva
  com vivas_antes/agora brutos, snapshot/item tipo dict exato;
  leitura doc/scan era stat+teto+read_text (crescer entre stat e
  read furava o teto) — `_ler_limitado` le teto+1 de verdade.
- `ack_gate.py`: avaliador **inalterado** (so cabecalho 2p); ensaio
  14 cenarios com o mesmo sha canonico da 2o prova que nenhuma
  decisao valida mudou.
- `ensaio_deriva.py`: +5 casos (status lista/dict sem crash, snapshot
  acima do teto, gate gigante divergente, scan truncado sinalizado)
  sobre os 89 da 2o.
- `PACOTE_RODADA_ACK.md` atualizado: roster nominal pelo
  `front_id_canonico` do snapshot 2p, regras status-nao-texto/tetos
  reais/scan_truncado, avaliador/auditoria 2p.

## Numeros medidos (offline)
- Testes `testes_ack.py` **94/94 PASS** (86 da 2o + 8 novos 2p).
- Ensaio 14 cenarios repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisoes e mesmo sha256 canonico da 2o
  `aea83f4b9af13a0eb22bc3dfcd7b65f1898bca5c4c0f09a5e5153c3e8eb81032`).
- Ensaio de deriva **94 casos** (23 parser + 63 quorum/janela/tipos/
  dono/schema/tetos/identidade-capacidade/eco/snapshot/status/tetos-
  reais + 8 rollback), steers reais 0, cordao nunca ligado, store real
  intocado, mortos 0; sha256 canonico
  `7b1c2a9ea826f40acf80715a837edf0446d8a48d09cf32de2efaacf10e20b541`
  (deterministico, conferido no teste).
- Estresse semeado (seed 20261214, invariantes da 2o + snapshot acima
  do teto = deriva): 5000 rodadas (2057 GO/condicional, 2943 NO-GO —
  mesmos da 2o), **0 violacoes**; fuzz do parser 20000 entradas sem
  excecao e sem ack-gate espurio; flood condicional steer 7712 chars /
  JSON 16062 bytes (igual 2o).
- Auditoria real somente leitura (snapshot UTC 2026-12-14T18:22:13.336309+00:00,
  `resultados/auditoria.json`): 836 dirs (excl.
  kit/ensaio); **17 vivas declaradas** (17 running), 57 done, 762 sem
  checkpoint (13 indeterminadas mtime<2h); capacidade **10 provavel +
  7 possivel + 0 sem_evidencia**; adocao gate 2g **0/17** (nenhuma
  generica/2e tambem); **1 identidade divergente** (titjob-protoW dir
  x titjob-protow front_id/BRIEF), 0 duplicadas, 0 status
  desconhecidos, nenhuma viva com scan_truncado; store real
  inexistente; 10 processos Godot via /proc (nao tocados). **Deriva
  vs 2o em ~6,8min: 15->17 vivas** (entradas:
  checkpoints-graduais-rodada5-fidelidade-v30, infra-checkpoint-
  auditoria-1y, nadegas-costura-v14; saida: titjob-squeeze-v33; sem
  mudancas de capacidade/adocao nas comuns) — roster de pacote
  anterior nao vale; congelar na hora e NO-GO se divergir na coleta.
  Roster nominal no pacote. **Cordao real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Tetos de tamanho/quantidade como controle (CWE-770, alocacao sem
  limites): especificar min/max e o comportamento ao atingir o
  limite; validar tipo/tamanho da entrada:
  https://cwe.mitre.org/data/definitions/770.html e
  https://safeguard.sh/resources/blog/cwe-770-allocation-of-resources-without-limits
- Unhashable em set/dict: lista/dict nao tem hash estavel; membership
  em set levanta TypeError — conferir o tipo antes da operacao que
  exige hash, nao converter/normalizar o valor declarado:
  https://nrtechstudio.com/tools/python-typeerror-unhashable-type-list/
- Fontes 2d-2o (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliacao, membership/
  quorum, parser/identidade differential, tipo exato, janela
  limitada, fail-closed por omissao, schema fechado, estado
  desconhecido, eco limitado CWE-400, identidade canonica) herdadas.

## Limites / nao provado
Ensaio com frentes simuladas e store temporario: nao prova ack real,
obediencia real ao gate/steer/sem-render, drenagem com renders vivos
nem partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria e snapshot e evidencia textual
(falso-positivo/negativo de capacidade possiveis; silencio=NO-GO
mitiga o negativo); scan_truncado sinaliza frente cuja evidencia pode
estar incompleta (conferir antes da rodada; nenhuma no snapshot 2p);
roster final e do coordenador, conferido contra agentes steeraveis,
re-auditado na hora — a deriva medida (15->17 em ~6,8min) mostra que
snapshot anterior nao serve como roster. Identidade divergente
sinalizada nao e resolvida aqui: quem confirma o mapeamento
dir<->front_id/BRIEF e o coordenador (ack sempre pelo
front_id_canonico). Ack declara o sha adotado, nao prova uso em
runtime (so o primeiro cordao prova). Residual TOCTOU do 2g herdado
sem mudanca. Checkpoint kit v3 do nascimento (gerador
`gerar_frente_v3.py`, validacao estrita ok, plan/run; etapas manuais
02/06 declaradas); biblioteca unica, PYTHONPATH sem fork. Hashes em
MANIFESTO.json.
