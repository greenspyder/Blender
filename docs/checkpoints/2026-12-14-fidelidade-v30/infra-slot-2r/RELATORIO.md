# Infraestrutura 2r — scan de codigo oculto examinado, symlink sinalizado (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2q conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`3df5fa9f0f14545259c27f3cdf3df21a3004c7bc11758b7c323547c2ceb55ab8`,
PACOTE_RODADA_ACK
`7e9bee40901010a89c0955a305c469de8d5f0aa881fa1d49c3d91c2dbd7a11f2`,
MANIFESTO `931da4e1d30fed28a25419c73e51fa0f90430ac2ae50b4844f93402f7730556e`
(22 arquivos), checkpoint
`98b2c55c14752e1fd05b521f617d31c16cb5a860739b8f834b206ab262f9cf4f`, DONE
`29ddf22d4a2370ebe14e2a56919933ab8d2956a95286e60fc18ebbe4166e2a76`.
Herdado da 2q: JSON estrito, scan_incompleto sinalizado, flip de scan
na deriva, dono capaz obrigatorio, identidade canonica, schema/tetos/
janela/tipos exatos, testes 101/101, deriva 100, estresse 5000 zero
violacoes, fuzz 20k; auditoria 14 vivas capacidade 8+6 adocao 0/14,
identidade titjob-protoW divergente, pelve-v14 scan_incompleto,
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
- `auditoria_capacidade.py`: **scan silencioso restante na 2q** —
  provado em probe somente leitura em arvore simulada: spawn de Godot
  em `a/b/c/render.py` (profundidade>3), `out/render.py` (poda),
  `render.PY` (sufixo case-sensitive), executavel sem extensao,
  `main.gd` (GDScript fora da lista) e atras de symlink de diretorio
  (`rglob` nao desce em symlink de dir) lia `sem_evidencia` limpo,
  sem `scan_incompleto`, com "sem-render esperado". Agora codigo
  `.py`/`.sh`/`.gd` (sufixo case-insensitive) e executavel sem
  extensao sao examinados em qualquer profundidade/poda (exceto
  `__pycache__`), dentro de SCAN_MAX/DOC_MAX (acima = nao_examinado
  sinalizado); `.gd`/`.godot` = evidencia fraca de projeto Godot e
  `OS.create_process`/`OS.execute` em `.gd` = forte; symlink de
  diretorio ou quebrado = `scan_incompleto` sinalizado, nunca seguido
  (seguir escaparia da frente e arriscaria ciclo); docs `.md`/`.json`
  mantem profundidade/poda contra auto-evidencia (`resultados/`/`out/`
  contem a propria auditoria com sha do gate: escanear doc ali
  fabricaria adocao — teste prova que nao fabrica), com sufixo
  case-insensitive.
- `comparar_snapshot`: mudanca de `scan_nao_examinados_total` entre
  snapshots agora e deriva (33->34 era invisivel na 2q); eco de int
  limitado legivel (`antes: 0, agora: 2`, nao `<int>`). Campo ausente
  no snapshot velho segue = instrumento novo, nao deriva.
- `ack_gate.py`: avaliador **inalterado** (so cabecalho 2r); ensaio 14
  cenarios com o mesmo sha canonico da 2o/2p/2q prova que nenhuma
  decisao valida mudou.
- `ensaio_deriva.py`: +3 casos (codigo oculto provavel, symlink
  incompleto, total na deriva) sobre os 100 da 2q.
- `PACOTE_RODADA_ACK.md` atualizado: roster nominal pelo
  `front_id_canonico` do snapshot 2r, regras de scan 2r,
  avaliador/auditoria 2r.

## Numeros medidos (offline)
- Testes `testes_ack.py` **106/106 PASS** (101 da 2q + 5 checks novos
  2r; check de total de deriva atualizado p/ 103).
- Ensaio 14 cenarios repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisoes e mesmo sha256 canonico da 2o/2p/2q
  `aea83f4b9af13a0eb22bc3dfcd7b65f1898bca5c4c0f09a5e5153c3e8eb81032`).
- Ensaio de deriva **103 casos** (23 parser + 72 quorum/janela/tipos/
  dono/schema/tetos/identidade-capacidade/eco/snapshot/status/tetos-
  reais/JSON-estrito/scan-incompleto/scan-oculto + 8 rollback), steers
  reais 0, cordao nunca ligado, store real intocado, mortos 0; sha256
  canonico `0a1857985387006dc5c1ef557d6f2e40dea69e0381844a698effa554c9f989d5`
  (deterministico, conferido no teste).
- Estresse semeado (seed 20261214, invariantes da 2q + total de scan =
  deriva): 5000 rodadas (2057 GO/condicional, 2943 NO-GO — mesmos da
  2q), **0 violacoes**; fuzz do parser 20000 entradas sem excecao e
  sem ack-gate espurio; flood condicional steer 7712 chars / JSON
  16062 bytes (igual 2q).
- Auditoria real somente leitura (snapshot UTC 2026-12-14T18:39:49.856830+00:00,
  `resultados/auditoria.json`): 851 dirs (excl.
  kit/ensaio); **19 vivas declaradas** (18 running + 1
  aguardando_manual), 72 done, 760 sem checkpoint (9 indeterminadas
  mtime<2h); capacidade **15 provavel + 4 possivel + 0 sem_evidencia**;
  adocao gate 2g **0/19** (nenhuma generica/2e tambem); **1 identidade
  divergente** (titjob-protoW dir x titjob-protow front_id/BRIEF), 0
  duplicadas, 0 status desconhecidos, nenhuma viva com scan_truncado,
  **3 vivas com scan_incompleto** (boca-blow-v17: 1, `metricas.json`
  acima do teto; cabelo-depois17: 2 symlinks de diretorio
  `proj/dicts931/`, `proj/dicts_reparent_ISO/` — novo sinal 2r;
  pelve-v15: 34, `data/dump_*.json` acima do teto); store real
  inexistente; 11 processos Godot via /proc (nao tocados).
  **Deriva vs 2q em ~11,2min: 14->19 vivas** (entradas:
  boca-blow-v17, checkpoints-graduais-rodada6, decisoes-lucas-v19,
  peca-pelve-v15, pelve-v15, perna-titjob-aplicacao-v3,
  perna-titjob-v2, titjob-squeeze-v35; saidas: nadegas-costura-v14,
  pacote-decisao-v18, pelve-v14; mudancas: infra-folha-veredito-id-3c
  running->aguardando_manual e 4 upgrades possivel->provavel pelo
  scan 2r — cabelo-depois17/corpo-unificado-v11/rosto-prioridade-v3/
  saia-v6, evidencia `proj/render_*.gd` antes fora do recorte; cabelo
  tambem scan_incompleto false->true, total 0->2 pelos symlinks) —
  roster de pacote anterior nao vale; congelar na hora e NO-GO se
  divergir na coleta. Roster nominal no pacote.
  **Cordao real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- `pathlib.Path.glob`/`rglob` segue symlinks exceto ao expandir o
  wildcard recursivo `**` (symlink de diretorio nao e descido por
  padrao; `recurse_symlinks` so no 3.13): defesa e sinalizar o link
  como nao examinado em vez de seguir ou ignorar:
  https://docs.python.org/3/library/pathlib.html
- Manipulacao de caixa na extensao (`.pHp`) e bypass classico de
  filtro case-sensitive; validar extensao de forma case-insensitive:
  https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html
- Fontes 2d-2q (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliacao, membership/
  quorum, parser/identidade differential, tipo exato, janela
  limitada, fail-closed por omissao, schema fechado, estado
  desconhecido, eco limitado CWE-400, identidade canonica, tetos
  CWE-770, unhashable, JSON estrito/chave duplicada) herdadas.

## Limites / nao provado
Ensaio com frentes simuladas e store temporario: nao prova ack real,
obediencia real ao gate/steer/sem-render, drenagem com renders vivos
nem partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria e snapshot e evidencia textual
(falso-positivo/negativo de capacidade possiveis; silencio=NO-GO
mitiga o negativo); scan_truncado/incompleto sinaliza frente cuja
evidencia pode estar incompleta (conferir antes da rodada;
boca-blow-v17/cabelo-depois17/pelve-v15 no snapshot 2r); roster final
e do coordenador, conferido contra agentes steeraveis, re-auditado na
hora — a deriva medida (14->19 em ~11,2min) mostra que snapshot
anterior nao serve como roster. Codigo em `__pycache__` e doc
`.md`/`.json` profundo/em poda seguem fora do recorte por desenho
(auto-evidencia); evidencia de adocao atras de doc profundo pode
ficar invisivel (adocao subestimada = fail-closed, nunca fabricada).
Symlink de arquivo elegivel e lido pelo alvo (evidencia emprestada
possivel; symlink de diretorio e sinalizado, nao seguido).
Identidade divergente sinalizada nao e resolvida aqui: quem confirma
o mapeamento dir<->front_id/BRIEF e o coordenador (ack sempre pelo
front_id_canonico). Ack declara o sha adotado, nao prova uso em
runtime (so o primeiro cordao prova). Residual TOCTOU do 2g herdado
sem mudanca. Checkpoint kit v3 do nascimento (gerador
`gerar_frente_v3.py`, validacao estrita ok, plan/run; etapas manuais
02/06 declaradas); biblioteca unica, PYTHONPATH sem fork. Hashes em
MANIFESTO.json.
