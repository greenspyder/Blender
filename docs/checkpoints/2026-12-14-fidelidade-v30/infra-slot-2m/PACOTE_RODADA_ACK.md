# Pacote do coordenador — rodada de ack do gate 2g (2m, NAO executado aqui)

ROSE/Hibana 0.0.10, Fidelidade V30. Atualiza o pacote 2l
(`PACOTE_RODADA_ACK.md` 2l, sha256
`4b4125ca6327583a80ff6e582958fb9307a97f2770143439cec2b19be0997463`) com
roster/capacidade/adocao re-auditados somente leitura e avaliador 2m
endurecido (dono obrigatorio — omitir = NO-GO; schema fechado ack/roster;
tetos roster<=512 acks<=4096 excecoes<=512; retorno JSON-seguro/limitado;
excecao fora do roster = NO-GO; janela<=120 e tipos exatos 2l; identidade
canonica 2k). **Nenhum steer foi enviado, nenhum ack real foi coletado e
nenhum cordao foi ligado por esta frente**; executar a rodada e decisao do
coordenador, quando ele decidir. **Fila NAO declarada unico caminho** — o
contrato e o gate (`pode_iniciar_godot` antes de cada spawn; fila/ponte
sao uma forma de pedir).

## Estado medido (auditoria somente leitura, resultados/auditoria.json)
Snapshot UTC 2026-12-14T17:58:45.338015+00:00: 819 diretorios em scratch (excl.
kit/ensaio `infra-render-slot-*`); checkpoint 15 running = **15 frentes
vivas declaradas**, 41 done, 763 sem checkpoint (24 com mtime <2h,
indeterminadas, listadas no JSON). Capacidade de render por evidencia
textual: **8 provavel + 7 possivel + 0 sem_evidencia**. Evidencia de
adocao do gate 2g: **0/15** (nenhuma generica/2e tambem). Store real
`.slot-exclusivo`: **inexistente**. Processos Godot via /proc: 10 no
snapshot (contagem de comm, inclui wrappers; nao tocados).
**Deriva vs snapshot 2l (17:48:04Z) em ~10,7min**: 17 -> 15 vivas;
entradas `checkpoints-graduais-fidelidade-v30-2026-12-14`,
`pacote-decisao-v17-2026-12-14`; saidas
`circulo-preto-barriga-titjob-2026-12-14`,
`perna-titjob-aplicacao-2026-12-14`,
`perna-titjob-prioridade-2026-12-14`, `titjob-squeeze-v28-2026-12-14`.
Leitura: **cordao real continua NO-GO** — ack quorum primeiro; roster de
pacote anterior **nao vale**: re-auditar e congelar roster novo na hora,
conferir contra os agentes steeraveis; divergencia roster x agentes, ou
frente entrando/saindo durante a janela, = NO-GO ate reconciliar e
recoleta em ciclo novo. Indeterminadas nao sao steeraveis por esta
auditoria: o coordenador confirma que nenhuma e agente vivo capaz de
render, ou ela entra no roster.

## Roster do snapshot 2m (resposta esperada por frente)
| frente | status | capacidade | adocao | resposta esperada |
|---|---|---|---|---|
| barriga-umbigo-v9-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| cabelo-depois17-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| checkpoints-graduais-fidelidade-v30-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| corpo-unificado-v11-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| fluido-v26-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| infra-folha-veredito-id-3c-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| infra-render-medicao-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| pacote-decisao-v17-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| panties-pele-v12-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| peca-pelve-v14-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| pelve-v14-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| rosto-prioridade-v2-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| saia-v6-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-bracos-v7-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-protoW-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |

## Rodada de ack (passo a passo do coordenador, quando decidir)
1. Re-auditar (`scripts/passo_auditoria.py`, que ja emite `deriva_vs_2l`;
   entre duas auditorias novas, `comparar_snapshot(anterior, atual)` de
   `auditoria_capacidade.py`) e **congelar o roster final** = vivas
   declaradas conferidas contra os agentes steeraveis. Nomear o dono do
   slot (classe/prioridade humano100>corpo80>infra60+aging, proposito
   curto, duracao <=300s); **o dono e obrigatorio e tem de estar no
   roster congelado** (2m: dono omitido/None = NO-GO mesmo com todos
   sem-render; 2j/2k: dono fora do roster ou front_id nao-canonico =
   NO-GO) e precisa ack-gate (sem-render do dono = NO-GO). Roster
   congelado e a epoca da rodada: quem entra/sai depois nao muda o
   denominador — muda a decisao para NO-GO e exige ciclo novo com roster
   recongelado.
2. Distribuir o kit adotado (gate 2g + slot 2d, biblioteca unica) e o
   caminho do store a criar (`~/workspace/scratch/.slot-exclusivo/`).
   Gate pinado por digest, nao por rotulo: sha256 do `gate_cliente.py` 2g =
   `3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`.
3. Enviar o AVISO (texto gerado por `ack_gate.texto_aviso()` **desta
   frente 2m**, sem crases — copiavel sem contaminar a resposta):
   `SLOT: em ~2min possivel cordao de render
   (drenagem<=180s+slot<=300s). Responder ack-gate 2g
   3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9
   (sha256 do gate_cliente.py adotado) ou sem-render em <=120s; silencio =
   NO-GO. Ack com gate 2e exige atualizacao ou obediencia ao ROLLBACK
   confirmada e registrada.` Formato canonico **byte-exato**: minusculas,
   um unico espaco entre campos, sem prefixo/sufixo/espaco extra/tab/
   newline/crase/NBSP/zero-width/homoglyph — variante quase-canonica e
   rejeitada, nao interpretada nem normalizada (2j). Identidade idem (2k):
   front_id so canonico `^[a-z0-9]+(-[a-z0-9]+)*$` em
   roster/ack/dono/excecoes. Janela/tipos (2l): `janela_s` valida so
   0<janela<=120; tipos exatos na fronteira (subclasse = NO-GO sem
   crash). Schema/tetos (2m): ack exatamente
   `{"front_id","texto","t_s"}`, roster subset
   `{"front_id","capaz_render"}` (capaz bool/None), chave extra =
   NO-GO; roster<=512, acks<=4096, excecoes<=512; excecao p/ frente fora
   do roster = NO-GO; dono omitido = NO-GO.
4. Coletar respostas por 120s no formato
   `[{"front_id": "...", "texto": "ack-gate 2g <sha>|sem-render", "t_s": <s desde o AVISO>}]`
   (`t_s` finito, medido pelo relogio do coordenador — nunca declarado
   pela frente) e avaliar com `ack_gate.avaliar(roster, acks,
   dono_id=..., excecoes_obediencia=[...])` **desta frente 2m** (copia
   endurecida: dono omitido/fora do roster, schema/teto/janela/tipo/
   identidade invalidos = NO-GO sem excecao e com retorno sempre
   JSON-seguro p/ registrar). O avaliador gera o texto da DECISAO; nao
   envia nada.
5. Anunciar a DECISAO gerada e so prosseguir ao cordao (pacote 2g) se
   GO ou GO_CONDICIONAL registrado. NO-GO: cordao nao liga, trabalho segue
   normal, cobrar adocao das faltantes e remarcar — sem espera passiva.

## Regras de decisao (ensaiadas: 14 cenarios + 74 casos de deriva 2m)
- GO: toda frente do roster congelado contou dentro da janela —
  `ack-gate 2g` byte-exato com sha pinado, ou `sem-render` (compromisso
  de nao spawnar Godot na janela; vale tambem p/ capaz, registrado em
  `sem_render`); dono nomeado, no roster, com ack-gate valido.
- GO_CONDICIONAL: idem, mas alguma frente contou via gate 2e com excecao
  de obediencia ao steer ROLLBACK **registrada pelo coordenador para
  aquela frente do roster**; excecao de outra frente/fora do roster nao
  cobre; nunca GO limpo.
- NO-GO (qualquer um): silencio/faltante; dono omitido, fora do roster,
  sem ack-gate valido, sem-render ou trocado sem ack-gate do novo; sha
  divergente mesmo com rotulo 2g; ack quase-canonico; gate 2e sem
  excecao registrada; ack duplicado conflitante (identico e idempotente);
  remetente fora do roster — inclusive frente que nasceu ou saiu durante
  a janela; roster/acks/excecoes malformados ou acima do teto; chave
  extra em ack/roster; `capaz_render` nao-bool; roster
  vazio/duplicado/invalido; front_id nao-canonico/unhashable/subclasse;
  `t_s` negativo/NaN/inf/bool/texto/subclasse; janela invalida ou >120s.
- Ack apos 120s nao retroage: listado em `tardios`, vale proximo ciclo.
  Limite exato 120,0s conta.

## Depois do GO (fora desta frente, pacote 2g manda)
Store criado pelo coordenador; steers na ordem do pacote 2g
(AVISO/DECISAO/CORDAO_LIGADO/SLOT_EXCLUSIVO/ROLLBACK/CORDAO_CAIU);
drenagem<=180s, slot<=300s, abort/backoff e pos-slot com folha V30 lado a
lado como no 2f/2g. Rollback do coordenador via `acionar_rollback(store)`
do kit 2g (fenceia o dono no store; token velho nunca ressuscita — remover
ROLLBACK nao ressuscita, ciclo novo recebe token maior; ensaiado em store
temporario na 2j/2k/2l/2m). Residual herdado: TOCTOU entre
`autorizar_medicao` ok e o efeito fora da transacao — autorizar
imediatamente antes, nunca cachear. Ninguem e morto em nenhum caminho; so
com o relatorio do primeiro cordao decidir se a fila vira unico caminho
(decisao separada, nao presumida aqui).
