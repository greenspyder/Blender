# Infraestrutura 2w — sufixo duplo/binario/doc, spawn indireto/ofuscado, campos obrigatorios, atividade profunda/variantes (2026-12-14)

ROSE/Hibana 0.0.10, Fidelidade V30, nao passar ao 0.2. Base 2v
conferida por sha256 integral (etapa 01_fontes, `out/fontes.json`):
RELATORIO
`57015590d9a2e254276ab551a3f3e4b3699214832a667c42fc9f871ef266d84a`,
PACOTE_RODADA_ACK
`76181ed74efb5b9edade5212991d3c321c5b4ec77d2a49b6a5471a1a50b0a4bf`,
MANIFESTO `11fcc31429b45d90431a226b127c89bd8b14aeed3ba9c00c12fd105a14ed5387`
(22 arquivos), checkpoint
`f95433ad8624d019784aa72d6960f7feb7b7ac66f6cf01605ed6d6d8a91ceeb3`, DONE
`0cca7ee7cbbca4e546c6f18ae0593a43bf73aec787e73216d836c4a6a9abde03`.
Herdado da 2v: alias/hardlink nao fabrica adocao, poda
case-insensitive, executavel/config/binario examinados/sinalizados,
shebang sem +x, script embutido .tscn forte, snapshot fecha com as
vivas e forte/gate com total, done_presente/identidade variante/
store lexists, UTF-32/binario/symlink/variante/zumbi/aninhado,
codigo/config/UTF-16/prefixo/listas, shebang/oculto/scan/symlink/
JSON estrito, dono capaz obrigatorio, identidade canonica,
schema/tetos/janela/tipos exatos, testes 134/134, deriva 119,
estresse 5000 zero violacoes, fuzz 20k; auditoria 898 dirs, 15 vivas
capacidade 15 provavel + 0 possivel, adocao gate 2g 0/15, identidade
titjob-protoW divergente, 4 scan_incompleto, 9 indeterminadas, store
inexistente, 7 Godot via /proc, cordao NO-GO, ack/fila nao
declarados.
**Nao executado:** Godot, cordao real, steers reais, medicao/partida,
espera passiva, toque em frente viva/processo, integracao/commit/
push/fetch/clone. Bases anteriores fechadas nao editadas. **Fila NAO
declarada unico caminho** — gate e o contrato. **Ack real NAO
declarado** — pacote pronto para o coordenador executar quando
decidir, e o cordao segue NO-GO ate a rodada do coordenador + o
primeiro cordao provarem runtime. Sem entrega visual nesta frente
infra: nenhuma validacao de corpo/print aqui. Se citar validacao de
corpo, hide normativo somente `dress_001*` + `panties_001*`, e vale a
clausula unica: “Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.”
Prioridades Lucas registradas (nao executadas aqui): perna bugada da
titjob, bracos, maos, rosto e circulo preto na barriga da titjob so
registrado; peito H16 perfeito/fechado em 2026-12-14 13:08 (nao
iterar), cap/bico novo rejeitado as 13:29 (preferir o anterior),
vestido ok, commits pequenos/frequentes so verificado sem commit
feio — esta frente nao commita, nao 0.2.

## O que foi construido (copia scratch propria, biblioteca checkpoint unica)
- `auditoria_capacidade.py`: **quatro vias restantes na 2v** —
  provado em probe somente leitura em arvore simulada: sufixo duplo
  (`render.py.txt`, `render.sh.bak`, `render.py.orig`), binario fora
  da lista (`.bin`/`.pkl`/`.so.1`), doc/config
  (`.txt`/`.ini`/`.env`/`.command`/`.scpt`/`Tiltfile`) e shebang apos
  BOM/linha em branco lia `sem_evidencia` limpo, FIFO sem extensao
  idem; spawn indireto (`os.popen`, `from subprocess import run`,
  `execFile`/`spawn` soltos, `io.popen`, backtick,
  `Invoke-Expression`, `OS.execute_with_pipe`) e comando godot direto
  em shell/Makefile sem `--headless` lia so `possivel`, e codigo
  ofuscado (`exec`+base64 sem literal godot) lia `sem_evidencia`;
  `comparar_snapshot` aceitava snapshot **vazio**, viva pelada e
  duplicada canonica sem campos obrigatorios com `deriva=False`
  consigo mesmo; done zumbi e sem-checkpoint com **atividade
  profunda** (`scripts/render.py` ha 1min, raiz antiga), checkpoint
  running aninhado **2 niveis**, DONE variante de caixa, store
  `.SLOT-EXCLUSIVO` variante e doc de identidade symlink/hardlink
  eram invisiveis. Agora qualquer sufixo da cadeia decide
  codigo/projeto/binario/doc (cauda de metadado Godot
  `.gd.uid`/`.png.import` fora — refino apos a primeira auditoria
  real explodir a fraca 352->599 na fluido-v26), sufixos/nomes novos
  examinados/sinalizados (`.bin` de dados/cache sem +x nao sinaliza
  — `uid_cache.bin`/morphs na auditoria real; `.bin` executavel
  sinaliza), shebang apos BOM/espaco decide, nao-regular qualquer
  sinalizado; spawn indireto e comando godot direto = forte,
  ofuscado exec/eval+decode sem literal = `scan_incompleto`;
  `comparar_snapshot` exige campos obrigatorios de topo e por viva
  (ausente = malformado/deriva; bases sinteticas completadas p/
  consistentes via `_snap_completo`); recencia/zumbi olha 1 nivel
  dentro dos subdirs da raiz (teto 2000 entradas/frente, truncado
  nao sinaliza sozinho), aninhado ate 2 niveis incl. variante, DONE
  variante conta `done_presente`, store variante sai do roster e
  sinaliza `store_variante_presente`, doc de identidade alias
  diverge.
- `ack_gate.py`: avaliador **inalterado** (so cabecalho 2w); ensaio
  14 cenarios com o mesmo sha canonico da 2o-2v prova que nenhuma
  decisao valida mudou.
- `ensaio_deriva.py`: +4 casos (sufixo-duplo/binario/doc,
  spawn-indireto/ofuscado, campos-obrigatorios,
  profundo/variante/alias) sobre os 119 da 2v.
- `PACOTE_RODADA_ACK.md` atualizado: roster nominal pelo
  `front_id_canonico` do snapshot 2w, regras de scan/deriva 2w,
  avaliador/auditoria 2w.

## Numeros medidos (offline)
- Testes `testes_ack.py` **138/138 PASS** (134 da 2v + 4 checks
  novos 2w; check binario 2s atualizado p/ incompleto 2w e total de
  deriva atualizado p/ 123).
- Ensaio 14 cenarios repetido (4 GO, 1 GO_CONDICIONAL, 9 NO-GO —
  mesmas decisoes e mesmo sha256 canonico da 2o-2v
  `aea83f4b9af13a0eb22bc3dfcd7b65f1898bca5c4c0f09a5e5153c3e8eb81032`).
- Ensaio de deriva **123 casos** (23 parser + 92 quorum/janela/
  tipos/dono/schema/tetos/identidade-capacidade/eco/snapshot/
  status/tetos-reais/JSON-estrito/scan-incompleto/scan-oculto/
  roster-invisivel/codigo-config-utf16/prefixo/listas-topo/
  utf32-binario/variante-zumbi-aninhado/consistencia/alias/
  alias-poda/executavel-config-binario/fecha-com-vivas/done-brief-
  store/sufixo-duplo/spawn-indireto/campos-obrigatorios/profundo-
  variante-alias + 8 rollback), steers reais 0, cordao nunca ligado,
  store real intocado, mortos 0; sha256 canonico
  `fe6e224e3fc2cbe9a273cd5a00a4d981127917b2fa4291085f15bb02672ad4a5`
  (deterministico, conferido no teste).
- Estresse semeado (seed 20261214, invariantes da 2v + campos
  obrigatorios = deriva): 5000 rodadas (2057 GO/condicional, 2943
  NO-GO — mesmos da 2v), **0 violacoes**; fuzz do parser 20000
  entradas sem excecao e sem ack-gate espurio; flood condicional
  steer 7712 chars / JSON 16062 bytes (igual 2v).
- Auditoria real somente leitura (snapshot UTC
  2026-12-14T19:22:15.258768+00:00, `resultados/auditoria.json`):
  920 dirs (so a propria fora); **16 vivas declaradas** (16 running,
  0 aguardando_manual), 144 done, 760 sem checkpoint (11
  indeterminadas mtime<2h: 5 sem_checkpoint —
  checkpoints-graduais-rodada2, maos-v16, nadegas-costura-v13/v17,
  peca-pelve-v16; 6 done_com_atividade_posterior —
  pacote-decisao-v16/v17/v18/v19/v20, titjob-bracos-v6; atividade
  profunda nivel2 incluida); capacidade **16 provavel + 0 possivel
  + 0 sem_evidencia**; adocao gate 2g **0/16** (nenhuma generica/2e
  tambem); **1 identidade divergente** (titjob-protoW dir x
  titjob-protow front_id/BRIEF), 0 duplicadas, 0 status
  desconhecidos, nenhuma viva com scan_truncado nem done_presente,
  **4 vivas com scan_incompleto** (boca-blow-v18 e fluido-v26: 1
  `capturas_godot.zip` cada; cabelo-depois17: 2 symlinks de
  diretorio; pelve-v15: 41 acima do teto, ex. `data/dump_*.json`);
  store real inexistente (`existe=False`, `eh_dir=False`,
  `variante_presente=False`); 7 processos Godot via /proc (nao
  tocados). **Deriva vs 2v em ~12,1min: 15->16 vivas** (entradas:
  boca-blow-v18, decisoes-lucas-v21, infra-folha-veredito-id-3k,
  perna-titjob-v4, rosto-prioridade-v4, saia-v7; saidas:
  barriga-umbigo-v9, decisoes-lucas-v20, nadegas-costura-v16,
  rosto-prioridade-v3, saia-v6; indeterminadas 9->11 com membros
  trocados; scan_incompleto 4->4 com membros trocados; 24 mudancas,
  snapshot_malformado vazio) — roster de pacote anterior nao vale;
  congelar na hora e NO-GO se divergir na coleta. Roster nominal no
  pacote. **Cordao real segue NO-GO.**

## Fontes (pesquisadas nesta frente)
- `subprocess` (spawn/import solto): https://docs.python.org/3/library/subprocess.html
- `pickle` executa ao carregar: https://docs.python.org/3/library/pickle.html
- `base64` (payload codificado): https://docs.python.org/3/library/base64.html
- Desktop Entry `Exec=`, unit systemd `ExecStart=`, zipapp,
  `os.walk` `onerror`/`os.link`, importlib, scripts npm (2u/2v):
  https://specifications.freedesktop.org/desktop-entry-spec/latest/
  https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html
  https://docs.python.org/3/library/zipapp.html
  https://docs.python.org/3/library/os.html
- Fontes 2d-2v (lease/fencing, cordon/drain, canary/rollback, kill
  switch, 2PC, pin por digest, deriva/reconciliacao, membership/
  quorum, parser/identidade differential, tipo exato, janela
  limitada, fail-closed por omissao, schema fechado, estado
  desconhecido, eco limitado CWE-400, identidade canonica, tetos
  CWE-770, unhashable, JSON estrito/chave duplicada, symlink nao
  descido, extensao case-insensitive, shebang/execve,
  child_process, Start-Process/UTF-16/32, execute_process/CMake,
  bytecode sourceless, scripts npm, alias/hardlink por origem,
  fechamento com as vivas) herdadas.

## Aprendizado
Sufixo final nao e o tipo do arquivo: cadeia (`render.py.txt`),
cauda de metadado (`.gd.uid`) e bit executavel (`.bin` dados x
programa) decidem — e cada regra nova tem de ser medida na auditoria
real antes de fechar, senao o fail-closed vira ruido que esconde o
sinal (fraca 352->599, scan_incompleto 4->8 na primeira passada).
Snapshot sem campos nao e snapshot velho, e snapshot pelado:
ausencia de campo obrigatorio e malformado, nao instrumento novo.
Atividade mora um nivel abaixo da raiz; recencia so da raiz e
cegueira por construcao.

## Limites / nao provado
Ensaio com frentes simuladas e store temporario: nao prova ack real,
obediencia real ao gate/steer/sem-render, drenagem com renders vivos
nem partida medida — pendente da rodada do coordenador com
`PACOTE_RODADA_ACK.md`. Auditoria e snapshot e evidencia textual
(falso-positivo/negativo de capacidade possiveis; silencio=NO-GO
mitiga o negativo); scan_truncado/incompleto sinaliza frente cuja
evidencia pode estar incompleta (conferir antes da rodada;
boca-blow-v18/cabelo-depois17/fluido-v26/pelve-v15 no snapshot 2w);
roster final e do coordenador, conferido contra agentes
steeraveis, re-auditado na hora — a deriva medida (entradas/saidas
em ~12,1min) mostra que snapshot anterior nao serve como roster.
Bytecode em `__pycache__` (`.pyc` normal), doc profundo/em poda
(exceto codigo/config executavel) e `.bin` de dados sem +x seguem
fora do recorte por desenho (auto-evidencia/custo/ruido); evidencia
de adocao atras de doc profundo pode ficar invisivel (adocao
subestimada = fail-closed, nunca fabricada). Alias/hardlink sem
marca de gate conta capacidade/fraca emprestada (sobe p/
provavel/possivel, nunca fabrica adocao nem GO); archive sinalizado
nao e aberto (codigo dentro de zip segue nao examinado, coordenador
confirma). Ofuscado so sinaliza exec/eval+decode sem literal godot;
ofuscacao sem decode (variavel de ambiente, nome montado) segue
possivel falso-negativo textual — silencio=NO-GO mitiga. Recencia
profunda olha 1 nivel dentro dos subdirs da raiz com teto de 2000
entradas/frente e truncado nao sinaliza sozinho; aninhado ate 2
niveis. Done-zumbi olha raiz+nivel2 apos o checkpoint e atividade
posterior benigna entra nas indeterminadas p/ confirmacao — ruido
fail-closed, nunca GO espurio. Dir ilegivel: processo roda como
root aqui (chmod 000 nao bloqueia), caminho `onerror`/iterdir
provado por simulacao no teste, nao por permissao real. Identidade
divergente sinalizada nao e resolvida aqui: quem confirma o
mapeamento dir<->front_id/BRIEF e o coordenador (ack sempre pelo
front_id_canonico). Ack declara o sha adotado, nao prova uso em
runtime (so o primeiro cordao prova). Residual TOCTOU do 2g herdado
sem mudanca. Checkpoint kit v3 do nascimento (gerador
`gerar_frente_v3.py`, validacao estrita ok, plan/run; etapas manuais
02/06 declaradas, sem render/julgamento visual); biblioteca unica,
PYTHONPATH sem fork. Hashes em MANIFESTO.json.
