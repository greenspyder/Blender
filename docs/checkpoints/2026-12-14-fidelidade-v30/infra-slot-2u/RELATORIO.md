# Infraestrutura 2u — UTF-32, binario/symlink, variante/zumbi/aninhado, consistencia (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2t conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`a0d5283a1771cebfddc01d810736547dd306301fecdffcdd52542fc02d0a5d00`,
PACOTE_RODADA_ACK
`c338dab1a05c1f667439950455409b360d2e90087f936c6ab72de04cff004dfa`,
MANIFESTO `c487e20fd65d8a40269d94d287bc718337e35fea9f4acb2ac3f578fda16e81c0`
(22 arquivos), checkpoint
`f809c02ca1e6672a4a38b7edbe73097b493e32bc174f63a746870438411627f3`, DONE
`258c212437462b8d9d9a0f7dee445c0594b52b7e4346a3f63f1463bc66cb4566`.
Herdado da 2t: codigo/config e UTF-16, prefixo no roster, recencia
raiz, listas de topo, shebang/oculto/scan/symlink/JSON estrito, dono
capaz obrigatorio, identidade canonica, schema/tetos/janela/tipos
exatos, testes 120/120, deriva 111, estresse 5000 zero violacoes, fuzz
20k; auditoria 17 vivas capacidade 14+3 adocao 0/17, identidade
titjob-protoW divergente, 2 scan_incompleto, cordao NO-GO, ack/fila nao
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
- `auditoria_capacidade.py`: **quatro vias invisiveis restantes na 2t** —
  provado em probe somente leitura em arvore simulada: spawn de Godot em
  `.ps1` UTF-32 sem BOM (LE/BE; a 2t dizia UTF-16/32 com/sem BOM, mas
  sem BOM so UTF-16 era decodificado), fonte `.py` dentro de
  `__pycache__` (poda cega), bytecode sourceless `.pyc` e extensao
  `.so` fora de `__pycache__` (importaveis), symlink de arquivo p/ fora
  da frente (`link.txt`) e `.html`/`.xml`/`package.json` (scripts npm)
  lia `sem_evidencia`/`possivel` limpo; frente com `CHECKPOINT.json`
  (variante de caixa) ou `checkpoint.json` symlink quebrado, frente
  `done` com codigo editado depois do checkpoint (zumbi) e checkpoint
  `running` aninhado recente (`grupo/frente`) eram invisiveis no roster
  E nas indeterminadas; `comparar_snapshot` aceitava snapshot
  internamente inconsistente (resumos/status/adocao nao fechando com
  vivas/total_dirs), flags somente-leitura violadas
  (`enviou_steer`/`ligou_cordao=True`, `somente_leitura=False`) e era
  cego a `scratch` e `scan_entradas_examinadas` (`deriva=False`).
  Agora decode UTF-32 sem BOM (heuristica mod-4); fonte em
  `__pycache__` examinada (so `.pyc`/`.pyo` de la seguem fora);
  binario importavel fora de `__pycache__`
  (`.pyc/.pyo/.so/.dll/.dylib/.wasm/.egg/.whl/.jar/.class`) e symlink
  de arquivo p/ fora = `scan_incompleto` sinalizado, nunca seguido p/
  evidencia emprestada; `.html/.htm/.xml/.bzl/.star/.ninja/.sbt/.sc` e
  `package.json`/`composer.json` examinados, spawn
  `system(`/`exec(`/`Deno.Command`/`Bun.spawn`/`os.spawn`/`getoutput`
  no regex; checkpoint variante de caixa/quebrado/nao-arquivo = status
  desconhecido + indeterminada (recencia por lstat), `done` com
  atividade posterior recente (>checkpoint+120s, <2h, fora docs do
  ckpt/`__pycache__`) e checkpoint aninhado running recente entram nas
  indeterminadas com motivo proprio, alias symlink da propria frente
  sai do roster; `comparar_snapshot` valida consistencia interna
  (resumos somando vivas, status somando total_dirs, adocao_gate,
  totais x listas truncadas, scan/divergentes x vivas) e flags
  somente-leitura (inconsistente = malformado/deriva) e inclui
  `scratch`/`adocao_gate_2g_evidencia`/`scan_entradas_examinadas`.
  Bases sinteticas 2t de snapshot ajustadas p/ consistentes.
- `ack_gate.py`: avaliador **inalterado** (so cabecalho 2u); ensaio 14
  cenarios com o mesmo sha canonico da 2o-2t prova que nenhuma
  decisao valida mudou.
- `ensaio_deriva.py`: +4 casos (UTF-32/binario/symlink-fora,
  variante/zumbi/aninhado, consistencia interna, alias propria) sobre
  os 111 da 2t.
- `PACOTE_RODADA_ACK.md` atualizado: roster nominal pelo
  `front_id_canonico` do snapshot 2u, regras de scan/deriva 2u,
  avaliador/auditoria 2u.

## Numeros medidos (offline)
- Testes `testes_ack.py` **127/127 PASS** (120 da 2t + 7 checks novos
  2u; check de total de deriva atualizado p/ 115).
- Ensaio 14 cenarios repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisoes e mesmo sha256 canonico da 2o-2t
  `aea83f4b9af13a0eb22bc3dfcd7b65f1898bca5c4c0f09a5e5153c3e8eb81032`).
- Ensaio de deriva **115 casos** (23 parser + 84 quorum/janela/tipos/
  dono/schema/tetos/identidade-capacidade/eco/snapshot/status/tetos-
  reais/JSON-estrito/scan-incompleto/scan-oculto/roster-invisivel/
  codigo-config-utf16/prefixo/listas-topo/utf32-binario/variante-
  zumbi-aninhado/consistencia/alias + 8 rollback), steers reais 0,
  cordao nunca ligado, store real intocado, mortos 0; sha256 canonico
  `535bc00e9195cd23e3c729798a5617f7770866879b97844afa66b36c6e568849`
  (deterministico, conferido no teste).
- Estresse semeado (seed 20261214, invariantes da 2t + consistencia
  interna/flag/scratch = deriva): 5000 rodadas (2057 GO/condicional,
  2943 NO-GO — mesmos da 2t), **0 violacoes**; fuzz do parser 20000
  entradas sem excecao e sem ack-gate espurio; flood condicional steer
  7712 chars / JSON 16062 bytes (igual 2t).
- Auditoria real somente leitura (snapshot UTC
  2026-12-14T19:00:51.556583+00:00, `resultados/auditoria.json`): 886
  dirs (so a propria fora); **17 vivas declaradas** (15 running, 2
  aguardando_manual), 109 done, 760 sem checkpoint (8 indeterminadas
  mtime<2h: 5 sem_checkpoint + 3 done_com_atividade_posterior —
  pacote-decisao-v16/v17, titjob-bracos-v6, sinal novo do instrumento
  2u no mundo real); capacidade **17 provavel + 0 possivel + 0
  sem_evidencia** (decisoes-lucas-v19 e pacote-decisao-v19 subiram
  possivel->provavel pelo instrumento 2u); adocao gate 2g **0/17**
  (nenhuma generica/2e tambem); **1 identidade divergente**
  (titjob-protoW dir x titjob-protow front_id/BRIEF), 0 duplicadas, 0
  status desconhecidos, nenhuma viva com scan_truncado, **2 vivas com
  scan_incompleto** (cabelo-depois17: 2 symlinks de diretorio;
  pelve-v15: 40, `data/dump_*.json` acima do teto); store real
  inexistente; 6 processos Godot via /proc (nao tocados). **Deriva vs
  2t em ~7,5min: 17->17 vivas** (entradas: infra-checkpoint-
  auditoria-1ag, infra-folha-veredito-id-3g, perna-titjob-v3; saidas:
  checkpoints-graduais-rodada6, nadegas-costura-v15, peca-pelve-v15;
  indeterminadas 5->8 com membros trocados e done-zumbi novos;
  capacidade/resumos/total_dirs/status mudam, parte instrumento 2u; 15
  mudancas, snapshot_malformado vazio) — roster de pacote anterior nao
  vale; congelar na hora e NO-GO se divergir na coleta. Roster nominal
  no pacote. **Cordao real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- Bytecode sourceless e importavel sem fonte (`.pyc` fora de
  `__pycache__` executa no import): https://docs.python.org/3/library/importlib.html
- Scripts do `package.json` executam comandos via npm:
  https://docs.npmjs.com/cli/v10/using-npm/scripts
- Fontes 2d-2t (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliacao, membership/
  quorum, parser/identidade differential, tipo exato, janela limitada,
  fail-closed por omissao, schema fechado, estado desconhecido, eco
  limitado CWE-400, identidade canonica, tetos CWE-770, unhashable,
  JSON estrito/chave duplicada, symlink nao descido, extensao
  case-insensitive, shebang/execve, child_process, Start-Process/
  UTF-16, execute_process/CMake) herdadas.

## Limites / nao provado
Ensaio com frentes simuladas e store temporario: nao prova ack real,
obediencia real ao gate/steer/sem-render, drenagem com renders vivos
nem partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria e snapshot e evidencia textual
(falso-positivo/negativo de capacidade possiveis; silencio=NO-GO
mitiga o negativo); scan_truncado/incompleto sinaliza frente cuja
evidencia pode estar incompleta (conferir antes da rodada;
cabelo-depois17/pelve-v15 no snapshot 2u); roster final e do
coordenador, conferido contra agentes steeraveis, re-auditado na hora
— a deriva medida (entradas/saidas em ~7,5min) mostra que snapshot
anterior nao serve como roster. Bytecode em `__pycache__` (`.pyc`
normal), doc `.md`/`.json` profundo/em poda (exceto package/composer)
e binario executavel sem shebang seguem fora do recorte por desenho
(auto-evidencia/custo; binario importavel fora de `__pycache__` agora
sinaliza incompleto); evidencia de adocao atras de doc profundo pode
ficar invisivel (adocao subestimada = fail-closed, nunca fabricada).
Recencia de indeterminada usa docs de identidade + entradas da raiz
(lstat), nao todo arquivo profundo; done-zumbi olha so entradas da
raiz apos o checkpoint (editar so `a/b/render.py` apos done ainda pode
passar despercebido) e atividade posterior benigna (relatorio final
pos-done) entra nas indeterminadas p/ confirmacao — ruido fail-closed,
nunca GO espurio. Checkpoint aninhado so 1 nivel e recente (<2h);
aninhado antigo ou mais profundo segue fora. Config `.yml`/`.toml`/
`.html`/`.xml`/`package.json` em poda tambem e examinada: mencao
textual fabrica no maximo capacidade/adocao generica, nunca ack.
Symlink de arquivo p/ dentro da frente e lido pelo alvo; p/ fora
sinaliza incompleto; symlink de diretorio e sinalizado, nao seguido.
Identidade divergente sinalizada nao e resolvida aqui: quem confirma o
mapeamento dir<->front_id/BRIEF e o coordenador (ack sempre pelo
front_id_canonico). Ack declara o sha adotado, nao prova uso em
runtime (so o primeiro cordao prova). Residual TOCTOU do 2g herdado
sem mudanca. Checkpoint kit v3 do nascimento (gerador
`gerar_frente_v3.py`, validacao estrita ok, plan/run; etapas manuais
02/06 declaradas); biblioteca unica, PYTHONPATH sem fork. Hashes em
MANIFESTO.json.
