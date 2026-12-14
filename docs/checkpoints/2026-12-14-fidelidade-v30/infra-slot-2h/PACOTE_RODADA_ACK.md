# Pacote do coordenador — rodada de ack do gate 2g (2h, NAO executado aqui)

ROSE/Hibana 0.0.10, Fidelidade V30. Este pacote prepara a rodada de ack que
o pacote 2g (`PACOTE_ACK_ATUALIZADO.md`, sha256
`058a3d6e60cd901e6afbbdcb27a40deac31027ced0050b3bb7bdfbf2b535c3f8`) exige
antes do primeiro cordao real. **Nenhum steer foi enviado e nenhum cordao
foi ligado por esta frente**; executar a rodada e decisao do coordenador.
**Fila NAO declarada unico caminho** — o contrato e o gate
(`pode_iniciar_godot` antes de cada spawn; fila/ponte sao uma forma de pedir).

## Estado medido (auditoria somente leitura, snapshot resultados/auditoria.json)
Snapshot UTC 2026-12-14T17:23:25Z: 800 diretorios em scratch (excl.
kit/ensaio); checkpoint 18 running + 1 aguardando_manual = **19 frentes
vivas declaradas**, 22 done, 759 sem checkpoint (32 com mtime <2h,
indeterminadas, listadas no JSON). Capacidade de render por evidencia
textual: **13 provavel + 6 possivel + 0 sem_evidencia**. Evidencia de
adocao do gate 2g: **0/19** (nenhuma generica/2e tambem). Store real
`.slot-exclusivo`: **inexistente**. Processos Godot via /proc: 13 no
snapshot (contagem de comm, inclui wrappers; nao tocados).
Leitura: **cordao real continua NO-GO** — ack quorum primeiro, como na
2f/2g. A auditoria e retrato: **re-auditar na hora da rodada** e conferir
o roster contra a lista de agentes vivos que o coordenador pode steer;
divergencia roster x agentes = NO-GO ate reconciliar. Indeterminadas nao
sao steeraveis por esta auditoria: o coordenador confirma que nenhuma e
agente vivo capaz de render, ou ela entra no roster.

## Roster do snapshot (resposta esperada por frente)
| frente | status | capacidade | adocao | resposta esperada |
|---|---|---|---|---|
| barriga-umbigo-v9-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| cabelo-depois17-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| circulo-preto-barriga-titjob-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| corpo-unificado-v11-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| fluido-v26-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| infra-checkpoint-auditoria-1n-2026-12-14 | aguardando_manual | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| infra-folha-veredito-id-3c-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| infra-render-medicao-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| pacote-decisao-v16-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| panties-pele-v11-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| peca-pelve-v13-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| pelve-v14-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| perna-titjob-aplicacao-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| perna-titjob-prioridade-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| rosto-prioridade-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| saia-v6-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-bracos-v6-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-protoW-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-squeeze-v27-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |

## Rodada de ack (passo a passo do coordenador)
1. Re-auditar (`scripts/passo_auditoria.py` ou `auditoria_capacidade.py
   --out <arquivo>`) e montar o roster final = vivas declaradas conferidas
   contra os agentes steeraveis. Nomear o dono do slot (classe/prioridade
   humano100>corpo80>infra60+aging, proposito curto, duracao <=300s); o
   dono entra no roster e **precisa ack-gate** (sem-render do dono = NO-GO).
2. Distribuir o kit adotado (gate 2g + slot 2d, biblioteca unica) e o
   caminho do store a criar (`~/workspace/scratch/.slot-exclusivo/`).
   Gate pinado por digest, nao por rotulo: sha256 do `gate_cliente.py` 2g =
   `3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`.
3. Enviar o AVISO (texto gerado por `ack_gate.texto_aviso()`, identico ao
   ensaiado): `SLOT: em ~2min possivel cordao de render
   (drenagem<=180s+slot<=300s). Responder ack-gate 2g
   3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9
   (sha256 do gate_cliente.py adotado) ou sem-render em <=120s; silencio =
   NO-GO. Ack com gate 2e exige atualizacao ou obediencia ao ROLLBACK
   confirmada e registrada.`
4. Coletar respostas por 120s no formato
   `[{"front_id": "...", "texto": "ack-gate 2g <sha>|sem-render", "t_s": <s desde o AVISO>}]`
   e avaliar com `ack_gate.avaliar(roster, acks, dono_id=...,
   excecoes_obediencia=[...])`. O avaliador gera o texto da DECISAO; ele
   nao envia nada.
5. Anunciar a DECISAO gerada e so prosseguir ao cordao (pacote 2g) se
   GO ou GO_CONDICIONAL registrado. NO-GO: cordao nao liga, trabalho segue
   normal, cobrar adocao das faltantes e remarcar — sem espera passiva.

## Regras de decisao (ensaiadas nesta frente, 14 cenarios)
- GO: toda frente do roster contou dentro da janela — `ack-gate 2g` com
  sha exato pinado, ou `sem-render` (compromisso de nao spawnar Godot na
  janela; vale tambem p/ capaz, registrado em `sem_render`).
- GO_CONDICIONAL: idem, mas alguma frente contou via gate 2e com excecao
  de obediencia ao steer ROLLBACK **registrada pelo coordenador**
  (`excecoes_obediencia`); nunca GO limpo, atualizar p/ 2g em seguida.
- NO-GO (qualquer um): silencio/faltante; sha divergente mesmo com rotulo
  2g; ack sem versao/sha ou malformado; gate 2e sem excecao registrada;
  dono sem ack-gate valido ou dono sem-render; ack duplicado conflitante
  (identico e idempotente); remetente fora do roster (re-auditar);
  roster vazio ou com front_id duplicado.
- Ack apos 120s nao retroage: listado em `tardios`, vale proximo ciclo.
  Limite exato 120,0s conta.

## Depois do GO (fora desta frente, pacote 2g manda)
Store criado pelo coordenador; steers na ordem do pacote 2g
(AVISO/DECISAO/CORDAO_LIGADO/SLOT_EXCLUSIVO/ROLLBACK/CORDAO_CAIU);
drenagem<=180s, slot<=300s, abort/backoff e pos-slot com folha V30 lado a
lado como no 2f/2g. Rollback do coordenador via `acionar_rollback(store)`
do kit 2g (fenceia o dono no store; token velho nunca ressuscita).
Residual herdado: TOCTOU entre `autorizar_medicao` ok e o efeito fora da
transacao — autorizar imediatamente antes, nunca cachear. Ninguem e morto
em nenhum caminho; so com o relatorio do primeiro cordao decidir se a
fila vira unico caminho (decisao separada, nao presumida aqui).
