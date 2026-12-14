# Pacote do coordenador — rodada de ack do gate 2g (2s, NAO executado aqui)

ROSE/Hibana 0.0.10, Fidelidade V30. Atualiza o pacote 2r
(`PACOTE_RODADA_ACK.md` 2r, sha256
`d9dfe14b12ec09e9074747467c0752f18b877cf6792880075e382756265844e3`) com
roster/capacidade/adocao/identidade re-auditados somente leitura e
auditoria 2s endurecida (executavel com shebang qualquer sufixo e
extensoes/nomes de codigo comuns examinados, .tscn/.tres evidencia
fraca, frente em dir oculto entra exceto store declarado, recencia de
indeterminada pelos docs, comparar_snapshot ve topo e campos por
viva; scan oculto/symlink/JSON estrito 2q/2r e avaliador inalterado
da 2o-2r: dono capaz obrigatorio, identidade pelo front_id_canonico,
schema/tetos/janela/tipos exatos/eco limitado 2l-2r). **Nenhum steer
foi enviado, nenhum ack real foi coletado e nenhum cordao foi ligado
por esta frente**; executar a rodada e decisao do coordenador, quando
ele decidir. **Fila NAO declarada unico caminho** — o contrato e o
gate (`pode_iniciar_godot` antes de cada spawn; fila/ponte sao uma
forma de pedir).

## Estado medido (auditoria somente leitura, resultados/auditoria.json)
Snapshot UTC 2026-12-14T18:47:37.243025+00:00: 855 diretorios em scratch (excl.
kit/ensaio `infra-render-slot-*`); checkpoint 19 running + 0
aguardando_manual = **19 frentes vivas declaradas**, 78 done, 758 sem
checkpoint (6 com mtime <2h, indeterminadas, listadas no JSON).
Capacidade de render por evidencia textual: **16 provavel + 3 possivel
+ 0 sem_evidencia**. Evidencia de adocao do gate 2g: **0/19**
(nenhuma generica/2e tambem). **Identidade divergente: 1** — dir
`titjob-protoW-2026-12-14` x front_id/BRIEF declarado
`titjob-protow-2026-12-14`; 0 duplicadas, 0 status desconhecidos,
nenhuma viva com scan_truncado, **3 vivas com scan_incompleto**
(`boca-blow-v17-2026-12-14`, 1 arquivo acima do teto;
`cabelo-depois17-2026-12-14`, 2 symlinks de diretorio nao seguidos
`proj/dicts931/`, `proj/dicts_reparent_ISO/`;
`pelve-v15-2026-12-14`, 36 arquivos acima do teto, ex.:
`data/dump_*.json` — evidencia pode estar incompleta, conferir
antes da rodada). Store real `.slot-exclusivo`: **inexistente**.
Processos Godot via /proc: 6 no snapshot (contagem de comm, inclui
wrappers; nao tocados). **Deriva vs snapshot 2r (18:39:49Z) em
~7,8min**: 19 -> 19 vivas; entrada `nadegas-costura-v15-2026-12-14`;
saida `infra-folha-veredito-id-3c-2026-12-14`; indeterminadas 9 -> 6;
`pelve-v15` scan_nao_examinados_total 34 -> 36; evidencia_fraca_total
sobe em 5 vivas pelo scan 2s de .tscn/.tres (instrumento novo).
Leitura: **cordao real continua NO-GO** — ack quorum primeiro; roster
de pacote anterior **nao vale**: re-auditar e congelar roster novo na
hora, conferir contra os agentes steeraveis; divergencia roster x
agentes, identidade divergente/duplicada nao confirmada, status
nao-texto/desconhecido recente, scan_truncado/incompleto em viva do
roster, ou frente entrando/saindo durante a janela, = NO-GO ate
reconciliar e recoleta em ciclo novo. Indeterminadas nao sao
steeraveis por esta auditoria: o coordenador confirma que nenhuma e
agente vivo capaz de render, ou ela entra no roster.

## Roster do snapshot 2s (front_id_canonico; resposta esperada por frente)
| front_id_canonico | status | capacidade | adocao | resposta esperada |
|---|---|---|---|---|
| barriga-umbigo-v9-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| boca-blow-v17-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso); scan_incompleto (1 nao examinados): confirmar evidencia antes |
| cabelo-depois17-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso); scan_incompleto (2 nao examinados): confirmar evidencia antes |
| checkpoints-graduais-rodada6-fidelidade-v30-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| corpo-unificado-v11-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| decisoes-lucas-v19-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| fluido-v26-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| infra-render-medicao-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| nadegas-costura-v15-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| panties-pele-v12-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| peca-pelve-v15-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| pelve-v15-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso); scan_incompleto (36 nao examinados): confirmar evidencia antes |
| perna-titjob-aplicacao-v3-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| perna-titjob-v2-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| rosto-prioridade-v3-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| saia-v6-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-bracos-v7-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-protow-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso); dir titjob-protoW-2026-12-14, identidade divergente: confirmar mapeamento antes |
| titjob-squeeze-v35-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |

## Rodada de ack (passo a passo do coordenador, quando decidir)
1. Re-auditar (`scripts/passo_auditoria.py`, que ja emite
   `deriva_vs_2r`; entre duas auditorias novas,
   `comparar_snapshot(anterior, atual)` de `auditoria_capacidade.py`
   — 2s: shebang/extensoes/Makefile/.tscn examinados, dir oculto no
   roster, recencia de indeterminada pelos docs e deriva de topo/
   campos (indeterminadas/desconhecidos/duplicadas/store/declaradas,
   identidade/tipo/resposta/exemplos); 2r: codigo oculto examinado,
   symlink de diretorio = scan_incompleto e mudanca de
   scan_nao_examinados_total = deriva;
   2q: flip de scan_truncado/scan_incompleto = deriva e docs
   checkpoint/front/BRIEF com JSON estrito (chave duplicada/UTF-8
   invalido/NaN/Infinity = ilegivel); 2p: vivas acima de
   VIVAS_MAX=4096 ou snapshot nao-dict-exato = deriva malformada) e **congelar o roster final** = vivas
   declaradas conferidas contra os agentes steeraveis, **pelo
   front_id_canonico** (nunca pelo nome do dir quando divergente;
   BRIEF nome divergente idem). Identidade divergente/duplicada,
   status desconhecido/nao-texto recente ou scan_truncado/incompleto
   sem confirmacao = NO-GO. Nomear o dono do slot
   (classe/prioridade humano100>corpo80>infra60+aging, proposito
   curto, duracao <=300s); **o dono e obrigatorio, tem de estar no
   roster congelado e ser capaz de render** (`capaz_render=False` do
   dono = NO-GO mesmo com ack-gate; dono omitido/None/fora do roster
   ou front_id nao-canonico = NO-GO) e precisa ack-gate (sem-render
   do dono = NO-GO). Roster congelado e a epoca da rodada: quem
   entra/sai depois nao muda o denominador — muda a decisao para
   NO-GO e exige ciclo novo com roster recongelado.
2. Distribuir o kit adotado (gate 2g + slot 2d, biblioteca unica) e o
   caminho do store a criar (`~/workspace/scratch/.slot-exclusivo/`).
   Gate pinado por digest, nao por rotulo: sha256 do
   `gate_cliente.py` 2g =
   `3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`.
3. Enviar o AVISO (texto gerado por `ack_gate.texto_aviso()` **desta
   frente 2r**, sem crases — copiavel sem contaminar a resposta):
   `SLOT: em ~2min possivel cordao de render
   (drenagem<=180s+slot<=300s). Responder ack-gate 2g
   3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9
   (sha256 do gate_cliente.py adotado) ou sem-render em <=120s;
   silencio = NO-GO. Ack com gate 2e exige atualizacao ou obediencia
   ao ROLLBACK confirmada e registrada.` Formato canonico
   **byte-exato**: minusculas, um unico espaco entre campos, sem
   prefixo/sufixo/espaco extra/tab/newline/crase/NBSP/zero-width/
   homoglyph — variante quase-canonica e rejeitada, nao interpretada
   nem normalizada. Identidade idem: front_id so canonico
   `^[a-z0-9]+(-[a-z0-9]+)*$` em roster/ack/dono/excecoes, igual ao
   front_id declarado da frente. Janela/tipos: `janela_s` valida so
   0<janela<=120; tipos exatos na fronteira incl. chaves de dict.
   Schema/tetos: ack exatamente `{"front_id","texto","t_s"}`,
   roster subset `{"front_id","capaz_render"}` (capaz bool/None),
   chave extra = NO-GO; roster<=512, acks<=4096, excecoes<=512;
   container None = malformado; excecao p/ frente fora do roster =
   NO-GO; dono omitido ou incapaz = NO-GO.
4. Coletar respostas por 120s no formato
   `[{"front_id": "...", "texto": "ack-gate 2g <sha>|sem-render", "t_s": <s desde o AVISO>}]`
   (`t_s` finito, medido pelo relogio do coordenador — nunca
   declarado pela frente) e avaliar com `ack_gate.avaliar(roster,
   acks, dono_id=..., excecoes_obediencia=[...])` **desta frente 2s**
   (avaliador inalterado da 2o-2r; retorno sempre JSON-seguro e limitado
   p/ registrar, listas de eco e steer <=64 com
   `*_total`/`(total=N)`). O avaliador gera o texto da DECISAO; nao
   envia nada.
5. Anunciar a DECISAO gerada e so prosseguir ao cordao (pacote 2g) se
   GO ou GO_CONDICIONAL registrado. NO-GO: cordao nao liga, trabalho
   segue normal, cobrar adocao das faltantes e remarcar — sem espera
   passiva.

## Regras de decisao (ensaiadas: 14 cenarios + 107 casos de deriva 2s)
- GO: toda frente do roster congelado contou dentro da janela —
  `ack-gate 2g` byte-exato com sha pinado, ou `sem-render`
  (compromisso de nao spawnar Godot na janela; vale tambem p/ capaz
  e p/ incapaz nao-dono via ack-gate, registrado em `sem_render`);
  dono nomeado, capaz, no roster, com ack-gate valido.
- GO_CONDICIONAL: idem, mas alguma frente contou via gate 2e com
  excecao de obediencia ao steer ROLLBACK **registrada pelo
  coordenador para aquela frente do roster**; excecao de outra
  frente/fora do roster nao cobre; nunca GO limpo.
- NO-GO (qualquer um): silencio/faltante; dono omitido, incapaz, fora
  do roster, sem ack-gate valido, sem-render ou trocado sem ack-gate
  do novo; identidade divergente/duplicada nao confirmada (dir x
  front_id x BRIEF nome); status desconhecido/nao-texto recente ou
  scan_truncado/incompleto sem confirmacao; snapshot malformado/duplicado/acima
  do teto; sha divergente mesmo com rotulo 2g; ack quase-canonico;
  gate 2e sem excecao registrada; ack duplicado conflitante
  (identico e idempotente); remetente fora do roster — inclusive
  frente que nasceu ou saiu durante a janela; roster/acks/excecoes
  malformados, None ou acima do teto; chave extra ou nao-exata em
  ack/roster; `capaz_render` nao-bool; roster vazio/duplicado/
  invalido; front_id nao-canonico/unhashable/subclasse; `t_s`
  negativo/NaN/inf/bool/texto/subclasse; janela invalida ou >120s.
- Ack apos 120s nao retroage: listado em `tardios`, vale proximo
  ciclo. Limite exato 120,0s conta.

## Depois do GO (fora desta frente, pacote 2g manda)
Store criado pelo coordenador; steers na ordem do pacote 2g
(AVISO/DECISAO/CORDAO_LIGADO/SLOT_EXCLUSIVO/ROLLBACK/CORDAO_CAIU);
drenagem<=180s, slot<=300s, abort/backoff e pos-slot com folha V30
lado a lado (sem roupa, mesma pose/enquadramento ou declarar sem
equivalente direto; print isolado nao basta; portao `max_local`;
Lucas/PC/S25 portao final) como no 2f/2g. Rollback do coordenador
via `acionar_rollback(store)` do kit 2g (fenceia o dono no store;
token velho nunca ressuscita — remover ROLLBACK nao ressuscita, ciclo
novo recebe token maior; ensaiado em store temporario na 2j-2s).
Residual herdado: TOCTOU entre `autorizar_medicao` ok e o efeito fora
da transacao — autorizar imediatamente antes, nunca cachear. Ninguem
e morto em nenhum caminho; so com o relatorio do primeiro cordao
decidir se a fila vira unico caminho (decisao separada, nao presumida
aqui).
