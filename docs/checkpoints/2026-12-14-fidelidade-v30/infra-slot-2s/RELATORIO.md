# Infraestrutura 2s — roster invisivel restante fechado (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2r conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`12f140f7abb23d537160cd5526dd346071d935a9719ca50f4cbe50bd8288b570`,
PACOTE_RODADA_ACK
`d9dfe14b12ec09e9074747467c0752f18b877cf6792880075e382756265844e3`,
MANIFESTO `c0c0e87862e38bd20f53b914eaddd73da983490832a0d337be30231a6ab9608f`
(22 arquivos), checkpoint
`68a62173f7b327731c1af7b55093572b40f388b48720355534049d3c0f5fec75`, DONE
`2e5ef8dfbb07cd563793c0da4d2bce0733c281162dd41173f1be75179ba56f60`.
Herdado da 2r: scan de codigo oculto/symlink sinalizado, JSON estrito,
dono capaz obrigatorio, identidade canonica, schema/tetos/janela/tipos
exatos, testes 106/106, deriva 103, estresse 5000 zero violacoes, fuzz
20k; auditoria 19 vivas capacidade 15+4 adocao 0/19, identidade
titjob-protoW divergente, 3 scan_incompleto, cordao NO-GO, ack/fila nao
declarados.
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
- `auditoria_capacidade.py`: **roster invisivel restante na 2r** —
  provado em probe somente leitura em arvore simulada: spawn de Godot
  em executavel com shebang e sufixo qualquer (`render.txt`,
  `render.py.bak` chmod +x), `render.pyw`, `render.js`
  (child_process), `Makefile` e `main.tscn` lia `sem_evidencia` limpo;
  frente `running` em dir oculto (`.oculta`) era excluida do roster em
  silencio; indeterminada era julgada so pelo mtime do dir (checkpoint
  de status desconhecido recente com dir antigo sumia das
  indeterminadas); `comparar_snapshot` era cego a
  `indeterminadas_total`/`status_desconhecidos_total`/
  `identidades_duplicadas_total`/`store_real_existe`/
  `frentes_vivas_declaradas` divergente da lista e, por viva, a
  `identidade`/`tipo_brief`/`resposta_esperada`/
  `scan_nao_examinados`/`gate_hits`/`evidencia` (`deriva=False` com o
  mundo mudado). Agora executavel com shebang (qualquer sufixo;
  binario sem shebang nao e lido inteiro — teste prova) e
  extensoes/nomes de codigo comuns (`.pyw/.js/.mjs/.cjs/.ts/.cs/.lua/
  .rb/.pl/.php/.ps1/.bat/.cmd/.bash/.zsh/.fish`, Makefile/justfile) sao
  examinados em qualquer profundidade/poda (exceto `__pycache__`),
  dentro de SCAN_MAX/DOC_MAX (acima = nao_examinado sinalizado);
  spawn JS/Python-exec no regex (`child_process`/`execSync`/
  `spawnSync`/`os.exec`/`os.posix_spawn`/`create_subprocess`/
  `pty.spawn`); `.tscn`/`.tres` = evidencia fraca de projeto Godot;
  dir oculto entra no roster (exceto `.slot-exclusivo`, o store
  declarado); recencia da indeterminada = max mtime de
  dir/checkpoint/front/BRIEF/DONE; `comparar_snapshot` inclui campos
  de topo e por viva, declaradas != lista e lista de exemplos acima
  do teto/tipo errado = snapshot malformado, eco limitado.
- `ack_gate.py`: avaliador **inalterado** (so cabecalho 2s); ensaio 14
  cenarios com o mesmo sha canonico da 2o-2r prova que nenhuma
  decisao valida mudou.
- `ensaio_deriva.py`: +4 casos (shebang/extensoes, oculta, recencia,
  topo/campos) sobre os 103 da 2r.
- `PACOTE_RODADA_ACK.md` atualizado: roster nominal pelo
  `front_id_canonico` do snapshot 2s, regras de scan/deriva 2s,
  avaliador/auditoria 2s.

## Numeros medidos (offline)
- Testes `testes_ack.py` **114/114 PASS** (106 da 2r + 8 checks novos
  2s; check de total de deriva atualizado p/ 107).
- Ensaio 14 cenarios repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisoes e mesmo sha256 canonico da 2o-2r
  `aea83f4b9af13a0eb22bc3dfcd7b65f1898bca5c4c0f09a5e5153c3e8eb81032`).
- Ensaio de deriva **107 casos** (23 parser + 76 quorum/janela/tipos/
  dono/schema/tetos/identidade-capacidade/eco/snapshot/status/tetos-
  reais/JSON-estrito/scan-incompleto/scan-oculto/roster-invisivel + 8
  rollback), steers reais 0, cordao nunca ligado, store real intocado,
  mortos 0; sha256 canonico
  `1f3c0e732beb8abb0bdf042db5a845e5dc28f60f2169b7d90198242cd7a1676a`
  (deterministico, conferido no teste).
- Estresse semeado (seed 20261214, invariantes da 2r + topo de
  snapshot = deriva): 5000 rodadas (2057 GO/condicional, 2943 NO-GO —
  mesmos da 2r), **0 violacoes**; fuzz do parser 20000 entradas sem
  excecao e sem ack-gate espurio; flood condicional steer 7712 chars /
  JSON 16062 bytes (igual 2r).
- Auditoria real somente leitura (snapshot UTC
  2026-12-14T18:47:37.243025+00:00, `resultados/auditoria.json`): 855
  dirs (excl. kit/ensaio); **19 vivas declaradas** (19 running, 0
  aguardando_manual), 78 done, 758 sem checkpoint (6 indeterminadas
  mtime<2h); capacidade **16 provavel + 3 possivel + 0
  sem_evidencia**; adocao gate 2g **0/19** (nenhuma generica/2e
  tambem); **1 identidade divergente** (titjob-protoW dir x
  titjob-protow front_id/BRIEF), 0 duplicadas, 0 status
  desconhecidos, nenhuma viva com scan_truncado, **3 vivas com
  scan_incompleto** (boca-blow-v17: 1; cabelo-depois17: 2 symlinks de
  diretorio; pelve-v15: 36, `data/dump_*.json` acima do teto); store
  real inexistente; 6 processos Godot via /proc (nao tocados).
  **Deriva vs 2r em ~7,8min: 19->19 vivas** (entrada:
  nadegas-costura-v15; saida: infra-folha-veredito-id-3c;
  indeterminadas 9->6; pelve-v15 scan_nao_examinados_total 34->36;
  evidencia_fraca_total sobe em 5 vivas pelo scan 2s de .tscn/.tres —
  instrumento novo sobre campo velho, nao necessariamente mundo novo)
  — roster de pacote anterior nao vale; congelar na hora e NO-GO se
  divergir na coleta. Roster nominal no pacote.
  **Cordao real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Shebang: o kernel despacha executavel pelo interpretador da linha
  `#!`, qualquer que seja o sufixo do arquivo — extensao nao decide se
  e script: https://man7.org/linux/man-pages/man2/execve.2.html
- `child_process` e a API de spawn do Node (exec/spawn e variantes
  Sync): https://nodejs.org/api/child_process.html
- Fontes 2d-2r (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliacao, membership/
  quorum, parser/identidade differential, tipo exato, janela
  limitada, fail-closed por omissao, schema fechado, estado
  desconhecido, eco limitado CWE-400, identidade canonica, tetos
  CWE-770, unhashable, JSON estrito/chave duplicada, symlink nao
  descido, extensao case-insensitive) herdadas.

## Limites / nao provado
Ensaio com frentes simuladas e store temporario: nao prova ack real,
obediencia real ao gate/steer/sem-render, drenagem com renders vivos
nem partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria e snapshot e evidencia textual
(falso-positivo/negativo de capacidade possiveis; silencio=NO-GO
mitiga o negativo); scan_truncado/incompleto sinaliza frente cuja
evidencia pode estar incompleta (conferir antes da rodada;
boca-blow-v17/cabelo-depois17/pelve-v15 no snapshot 2s); roster final
e do coordenador, conferido contra agentes steeraveis, re-auditado na
hora — a deriva medida (entrada/saida em ~7,8min) mostra que snapshot
anterior nao serve como roster. Codigo em `__pycache__`, doc
`.md`/`.json` profundo/em poda e binario executavel sem shebang
seguem fora do recorte por desenho (auto-evidencia/custo); evidencia
de adocao atras de doc profundo pode ficar invisivel (adocao
subestimada = fail-closed, nunca fabricada). Recencia de
indeterminada usa docs de identidade, nao todo arquivo da frente
(editar so `render.py` sem checkpoint/front/BRIEF recente ainda pode
passar despercebido se o dir for antigo). Symlink de arquivo elegivel
e lido pelo alvo (evidencia emprestada possivel; symlink de
diretorio e sinalizado, nao seguido). Identidade divergente
sinalizada nao e resolvida aqui: quem confirma o mapeamento
dir<->front_id/BRIEF e o coordenador (ack sempre pelo
front_id_canonico). Ack declara o sha adotado, nao prova uso em
runtime (so o primeiro cordao prova). Residual TOCTOU do 2g herdado
sem mudanca. Checkpoint kit v3 do nascimento (gerador
`gerar_frente_v3.py`, validacao estrita ok, plan/run; etapas manuais
02/06 declaradas); biblioteca unica, PYTHONPATH sem fork. Hashes em
MANIFESTO.json.
