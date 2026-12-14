# Pacote do coordenador — rodada de ack do gate 2g (2l, NAO executado aqui)

ROSE/Hibana 0.0.10, Fidelidade V30. Atualiza o pacote 2k
(`PACOTE_RODADA_ACK.md` 2k, sha256
`88507d67e8152c5b3c6af43ae56c0d78ef068b868ff68b42dc728dccad4e6497`) com
roster/capacidade/adocao re-auditados somente leitura e avaliador 2l
endurecido (teto de janela <=120s no avaliador, tipos exatos na
fronteira — subclasse = NO-GO sem crash; identidade canonica 2k). **Nenhum steer foi enviado, nenhum ack real foi coletado e
nenhum cordao foi ligado por esta frente**; executar a rodada e decisao do
coordenador, quando ele decidir. **Fila NAO declarada unico caminho** — o
contrato e o gate (`pode_iniciar_godot` antes de cada spawn; fila/ponte
sao uma forma de pedir).

## Estado medido (auditoria somente leitura, resultados/auditoria.json)
Snapshot UTC 2026-12-14T17:48:04.275817+00:00: 811 diretorios em scratch (excl.
kit/ensaio `infra-render-slot-*`); checkpoint 15 running + 2
aguardando_manual = **17 frentes vivas declaradas**, 34 done, 760 sem
checkpoint (22 com mtime <2h, indeterminadas, listadas no JSON).
Capacidade de render por evidencia textual: **11 provavel + 6 possivel
+ 0 sem_evidencia**. Evidencia de adocao do gate 2g: **0/17** (nenhuma
generica/2e tambem). Store real `.slot-exclusivo`: **inexistente**.
Processos Godot via /proc: 15 no snapshot (contagem de comm, inclui
wrappers; nao tocados).
**Deriva vs snapshot 2k (17:43:28Z) em ~4,6min**: 14 -> 17 vivas;
entradas `panties-pele-v12-2026-12-14`, `peca-pelve-v14-2026-12-14`,
`titjob-bracos-v7-2026-12-14`, `titjob-squeeze-v28-2026-12-14`; saida
`decisoes-lucas-v17-2026-12-14`; mudanca de status
`perna-titjob-prioridade-2026-12-14` running->aguardando_manual.
Leitura: **cordao real continua NO-GO** — ack quorum
primeiro; roster de pacote anterior **nao vale**: re-auditar e congelar
roster novo na hora, conferir contra os agentes steeraveis; divergencia
roster x agentes, ou frente entrando/saindo durante a janela, = NO-GO ate
reconciliar e recoleta em ciclo novo. Indeterminadas nao sao steeraveis
por esta auditoria: o coordenador confirma que nenhuma e agente vivo
capaz de render, ou ela entra no roster.

## Roster do snapshot 2l (resposta esperada por frente)
| frente | status | capacidade | adocao | resposta esperada |
|---|---|---|---|---|
| barriga-umbigo-v9-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| cabelo-depois17-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| circulo-preto-barriga-titjob-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| corpo-unificado-v11-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| fluido-v26-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| infra-folha-veredito-id-3c-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| infra-render-medicao-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| panties-pele-v12-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| peca-pelve-v14-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| pelve-v14-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| perna-titjob-aplicacao-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| perna-titjob-prioridade-2026-12-14 | aguardando_manual | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| rosto-prioridade-v2-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| saia-v6-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-bracos-v7-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-protoW-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-squeeze-v28-2026-12-14 | aguardando_manual | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |

## Rodada de ack (passo a passo do coordenador, quando decidir)
1. Re-auditar (`scripts/passo_auditoria.py`, que ja emite `deriva_vs_2k`;
   entre duas auditorias novas, `comparar_snapshot(anterior, atual)` de
   `auditoria_capacidade.py`) e **congelar o roster final** = vivas
   declaradas conferidas contra os agentes steeraveis. Nomear o dono do
   slot (classe/prioridade humano100>corpo80>infra60+aging, proposito
   curto, duracao <=300s); **o dono tem de estar no roster congelado**
   (2j/2k: dono fora do roster ou com front_id nao-canonico = NO-GO, mesmo com ack-gate dele) e precisa
   ack-gate (sem-render do dono = NO-GO). Roster congelado e a epoca da
   rodada: quem entra/sai depois nao muda o denominador — muda a decisao
   para NO-GO e exige ciclo novo com roster recongelado.
2. Distribuir o kit adotado (gate 2g + slot 2d, biblioteca unica) e o
   caminho do store a criar (`~/workspace/scratch/.slot-exclusivo/`).
   Gate pinado por digest, nao por rotulo: sha256 do `gate_cliente.py` 2g =
   `3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`.
3. Enviar o AVISO (texto gerado por `ack_gate.texto_aviso()` **desta
   frente 2l**, sem crases — copiavel sem contaminar a resposta):
   `SLOT: em ~2min possivel cordao de render
   (drenagem<=180s+slot<=300s). Responder ack-gate 2g
   3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9
   (sha256 do gate_cliente.py adotado) ou sem-render em <=120s; silencio =
   NO-GO. Ack com gate 2e exige atualizacao ou obediencia ao ROLLBACK
   confirmada e registrada.` Formato canonico **byte-exato**: minusculas,
   um unico espaco entre campos, sem prefixo/sufixo/espaco extra/tab/
   newline/crase/NBSP/zero-width/homoglyph — variante quase-canonica e
   rejeitada, nao interpretada nem normalizada (2j). Identidade idem (2k): front_id so canonico `^[a-z0-9]+(-[a-z0-9]+)*$` em roster/ack/dono/excecoes — espaco/newline/maiuscula/unicode/unhashable = NO-GO sem excecao. Janela/tipos (2l): `janela_s` valida so 0<janela<=120 (acima = NO-GO, ack tardio nao vira GO alargando a janela); tipos exatos na fronteira (subclasse de str/dict/list/float = NO-GO sem crash; entrada legitima e JSON puro).
4. Coletar respostas por 120s no formato
   `[{"front_id": "...", "texto": "ack-gate 2g <sha>|sem-render", "t_s": <s desde o AVISO>}]`
   (`t_s` finito, medido pelo relogio do coordenador — nunca declarado
   pela frente) e avaliar com `ack_gate.avaliar(roster, acks,
   dono_id=..., excecoes_obediencia=[...])` **desta frente 2l** (copia
   endurecida: NaN/inf/malformado/container errado/dono fora do roster/
   front_id nao-canonico/unhashable/numero gigante/janela>120/subclasse
   = NO-GO sem excecao). O avaliador gera o texto da DECISAO; nao envia nada.
5. Anunciar a DECISAO gerada e so prosseguir ao cordao (pacote 2g) se
   GO ou GO_CONDICIONAL registrado. NO-GO: cordao nao liga, trabalho segue
   normal, cobrar adocao das faltantes e remarcar — sem espera passiva.

## Regras de decisao (ensaiadas: 14 cenarios + 66 casos de deriva 2l)
- GO: toda frente do roster congelado contou dentro da janela —
  `ack-gate 2g` byte-exato com sha pinado, ou `sem-render` (compromisso
  de nao spawnar Godot na janela; vale tambem p/ capaz, registrado em
  `sem_render`); dono no roster com ack-gate valido.
- GO_CONDICIONAL: idem, mas alguma frente contou via gate 2e com excecao
  de obediencia ao steer ROLLBACK **registrada pelo coordenador para
  aquela frente**; excecao de outra frente nao cobre; nunca GO limpo.
- NO-GO (qualquer um): silencio/faltante; sha divergente mesmo com rotulo
  2g; ack quase-canonico (maiusculas, espacos extras, tab, newline,
  crase, NBSP, zero-width, homoglyph, prefixo/sufixo, texto longo);
  gate 2e sem excecao registrada; dono fora do roster, dono sem ack-gate
  valido, dono sem-render ou dono trocado sem ack-gate do novo; ack
  duplicado conflitante (identico e idempotente); remetente fora do
  roster — inclusive frente que nasceu ou saiu durante a janela;
  roster/acks/excecoes malformados; roster vazio/duplicado/invalido;
  front_id nao-canonico/unhashable/subclasse em roster/ack/dono/excecoes;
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
temporario na 2j/2k/2l). Residual herdado: TOCTOU entre `autorizar_medicao` ok
e o efeito fora da transacao — autorizar imediatamente antes, nunca
cachear. Ninguem e morto em nenhum caminho; so com o relatorio do primeiro
cordao decidir se a fila vira unico caminho (decisao separada, nao
presumida aqui).
