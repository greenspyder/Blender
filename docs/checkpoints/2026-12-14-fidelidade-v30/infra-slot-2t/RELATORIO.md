# Infraestrutura 2t — codigo/config, UTF-16, prefixo e listas de topo (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30. Base 2s conferida por sha256 integral
(etapa 01_fontes, `out/fontes.json`): RELATORIO
`35747f395ed08059697a79a90bd445dd339da311021439ad6289afcee6fca128`,
PACOTE_RODADA_ACK
`e7efdc35c570f98f35685087541532cbd981e2ce46a7da708c7e270d27394248`,
MANIFESTO `b940dd413110b89fddfa37d80b112e378ecd99884ae77de91387f80a6accba2d`
(22 arquivos), checkpoint
`2372e0b273817c8ac31fdfbb920e7cd2947098166d68b1b37d5659fd13e08a91`, DONE
`87845bb2e043c95462efcbf612813bd17149a3018ace0146effeca5e51138439`.
Herdado da 2s: shebang qualquer sufixo, dir oculto no roster, recencia
pelos docs, deriva de topo/campos, scan oculto/symlink, JSON estrito,
dono capaz obrigatorio, identidade canonica, schema/tetos/janela/tipos
exatos, testes 114/114, deriva 107, estresse 5000 zero violacoes, fuzz
20k; auditoria 19 vivas capacidade 16+3 adocao 0/19, identidade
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
- `auditoria_capacidade.py`: **quatro vias invisiveis restantes na 2s** —
  provado em probe somente leitura em arvore simulada: spawn de Godot em
  codigo/config fora da lista (`.go` exec.Command, `.rs` Command::new,
  `.ipynb`, `.yml` de workflow, `Dockerfile`, `CMakeLists.txt`
  execute_process, `.toml` de task, `.pyz`) e em `.ps1` UTF-16 (decode
  utf-8/ignore quebrava "godot" com NULs) lia `sem_evidencia` limpo;
  frente `running` com prefixo `infra-render-slot-` (nao a propria) era
  excluida do roster em silencio; indeterminada com `render.py` editado
  ha 1min na raiz mas dir/docs antigos sumia das indeterminadas;
  `comparar_snapshot` era cego a listas de topo com o mesmo total e
  membros trocados (indeterminadas/desconhecidos/duplicadas/divergentes)
  e a `capacidade_resumo`/`adocao_resumo`/`status_checkpoint`/
  `total_dirs` (`deriva=False` com o mundo mudado). Agora extensoes/
  nomes de codigo e config executavel comuns sao examinados em qualquer
  profundidade/poda (exceto `__pycache__`), dentro de SCAN_MAX/DOC_MAX
  (acima = nao_examinado sinalizado); decode UTF-16/32 com/sem BOM
  (heuristica de NUL); spawn Go/Rust/PowerShell/CMake/Java no regex
  (`exec.Command`/`Command::new`/`Start-Process`/`execute_process`/
  `ProcessBuilder`/`os/exec`); so a propria frente sai do roster;
  recencia da indeterminada inclui mtime das entradas da raiz;
  `comparar_snapshot` inclui listas/resumos de topo (lista acima do
  teto/tipo errado = malformado, eco limitado; contagem /proc fora por
  volatil, nao e roster).
- `ack_gate.py`: avaliador **inalterado** (so cabecalho 2t); ensaio 14
  cenarios com o mesmo sha canonico da 2o-2s prova que nenhuma
  decisao valida mudou.
- `ensaio_deriva.py`: +4 casos (codigo/config/UTF-16, prefixo, recencia
  raiz, listas de topo) sobre os 107 da 2s.
- `PACOTE_RODADA_ACK.md` atualizado: roster nominal pelo
  `front_id_canonico` do snapshot 2t, regras de scan/deriva 2t,
  avaliador/auditoria 2t.

## Numeros medidos (offline)
- Testes `testes_ack.py` **120/120 PASS** (114 da 2s + 6 checks novos
  2t; check de total de deriva atualizado p/ 111).
- Ensaio 14 cenarios repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO — mesmas
  decisoes e mesmo sha256 canonico da 2o-2s
  `aea83f4b9af13a0eb22bc3dfcd7b65f1898bca5c4c0f09a5e5153c3e8eb81032`).
- Ensaio de deriva **111 casos** (23 parser + 80 quorum/janela/tipos/
  dono/schema/tetos/identidade-capacidade/eco/snapshot/status/tetos-
  reais/JSON-estrito/scan-incompleto/scan-oculto/roster-invisivel/
  codigo-config-utf16/prefixo/listas-topo + 8 rollback), steers reais
  0, cordao nunca ligado, store real intocado, mortos 0; sha256
  canonico `9647e2fc3c41f08806eef560d977062b38f5dbbdec9d03f80fcd608e6fabd88f`
  (deterministico, conferido no teste).
- Estresse semeado (seed 20261214, invariantes da 2s + listas de topo
  mesmo total = deriva): 5000 rodadas (2057 GO/condicional, 2943 NO-GO
  — mesmos da 2s), **0 violacoes**; fuzz do parser 20000 entradas sem
  excecao e sem ack-gate espurio; flood condicional steer 7712 chars /
  JSON 16062 bytes (igual 2s).
- Auditoria real somente leitura (snapshot UTC
  2026-12-14T18:53:23.539301+00:00, `resultados/auditoria.json`): 876
  dirs (so a propria fora; prefixo infra-render-slot- entra desde a 2t,
  total_dirs/done sobem tambem por instrumento novo); **17 vivas
  declaradas** (17 running, 0 aguardando_manual), 100 done, 759 sem
  checkpoint (5 indeterminadas mtime<2h); capacidade **14 provavel + 3
  possivel + 0 sem_evidencia**; adocao gate 2g **0/17** (nenhuma
  generica/2e tambem); **1 identidade divergente** (titjob-protoW dir x
  titjob-protow front_id/BRIEF), 0 duplicadas, 0 status desconhecidos,
  nenhuma viva com scan_truncado, **2 vivas com scan_incompleto**
  (cabelo-depois17: 2 symlinks de diretorio; pelve-v15: 40,
  `data/dump_*.json` acima do teto); store real inexistente; 4
  processos Godot via /proc (nao tocados). **Deriva vs 2s em ~5,8min:
  19->17 vivas** (entrada: pacote-decisao-v19; saidas: boca-blow-v17,
  perna-titjob-v2, titjob-squeeze-v35; indeterminadas 6->5 com membros
  trocados; pelve-v15 scan_nao_examinados_total 36->40; resumos/
  total_dirs/status_checkpoint mudam, parte instrumento 2t) — roster de
  pacote anterior nao vale; congelar na hora e NO-GO se divergir na
  coleta. Roster nominal no pacote. **Cordao real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- `Start-Process` e a API de spawn do PowerShell (arquivos .ps1 sao
  comumente salvos em UTF-16): https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/start-process
- `execute_process` e a API de spawn do CMake (CMakeLists.txt executa
  comandos no configure): https://cmake.org/cmake/help/latest/command/execute_process.html
- Fontes 2d-2s (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliacao, membership/
  quorum, parser/identidade differential, tipo exato, janela limitada,
  fail-closed por omissao, schema fechado, estado desconhecido, eco
  limitado CWE-400, identidade canonica, tetos CWE-770, unhashable,
  JSON estrito/chave duplicada, symlink nao descido, extensao
  case-insensitive, shebang/execve, child_process) herdadas.

## Limites / nao provado
Ensaio com frentes simuladas e store temporario: nao prova ack real,
obediencia real ao gate/steer/sem-render, drenagem com renders vivos
nem partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria e snapshot e evidencia textual
(falso-positivo/negativo de capacidade possiveis; silencio=NO-GO
mitiga o negativo); scan_truncado/incompleto sinaliza frente cuja
evidencia pode estar incompleta (conferir antes da rodada;
cabelo-depois17/pelve-v15 no snapshot 2t); roster final e do
coordenador, conferido contra agentes steeraveis, re-auditado na hora
— a deriva medida (entrada/saidas em ~5,8min) mostra que snapshot
anterior nao serve como roster. Codigo em `__pycache__` (incl.
`.pyc`), doc `.md`/`.json` profundo/em poda e binario executavel sem
shebang seguem fora do recorte por desenho (auto-evidencia/custo);
evidencia de adocao atras de doc profundo pode ficar invisivel
(adocao subestimada = fail-closed, nunca fabricada). Recencia de
indeterminada usa docs de identidade + entradas da raiz, nao todo
arquivo profundo (editar so `a/b/render.py` com raiz antiga ainda pode
passar despercebido). Config `.yml`/`.toml` em poda tambem e examinada
(como codigo desde a 2r): mencao textual fabrica no maximo capacidade/
adocao generica, nunca ack. Symlink de arquivo elegivel e lido pelo
alvo (evidencia emprestada possivel; symlink de diretorio e
sinalizado, nao seguido). Identidade divergente sinalizada nao e
resolvida aqui: quem confirma o mapeamento dir<->front_id/BRIEF e o
coordenador (ack sempre pelo front_id_canonico). Ack declara o sha
adotado, nao prova uso em runtime (so o primeiro cordao prova).
Residual TOCTOU do 2g herdado sem mudanca. Checkpoint kit v3 do
nascimento (gerador `gerar_frente_v3.py`, validacao estrita ok,
plan/run; etapas manuais 02/06 declaradas); biblioteca unica,
PYTHONPATH sem fork. Hashes em MANIFESTO.json.
