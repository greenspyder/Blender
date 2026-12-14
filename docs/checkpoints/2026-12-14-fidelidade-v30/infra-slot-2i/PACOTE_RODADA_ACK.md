# Pacote do coordenador — rodada de ack do gate 2g (2i, NAO executado aqui)

ROSE/Hibana 0.0.10, Fidelidade V30. Atualiza o pacote 2h
(`PACOTE_RODADA_ACK.md` 2h, sha256
`951009933ac304f910bae971134cf15c1a44930d8583dea2539edb8872f2821b`) com
roster/capacidade/adocao re-auditados somente leitura e regras anti-deriva
ensaiadas. **Nenhum steer foi enviado, nenhum ack real foi coletado e
nenhum cordao foi ligado por esta frente**; executar a rodada e decisao do
coordenador, quando ele decidir. **Fila NAO declarada unico caminho** — o
contrato e o gate (`pode_iniciar_godot` antes de cada spawn; fila/ponte
sao uma forma de pedir).

## Estado medido (auditoria somente leitura, resultados/auditoria.json)
Snapshot UTC 2026-12-14T17:33:42Z: 803 diretorios em scratch (excl.
kit/ensaio `infra-render-slot-*`); checkpoint 15 running +
1 aguardando_manual = **16 frentes vivas declaradas**, 26 done, 761 sem
checkpoint (30 com mtime <2h, indeterminadas, listadas no JSON).
Capacidade de render por evidencia textual: **11 provavel + 5 possivel +
0 sem_evidencia**. Evidencia de adocao do gate 2g: **0/16** (nenhuma
generica/2e tambem — adocao segue zero, como na 2f/2h). Store real
`.slot-exclusivo`: **inexistente**. Processos Godot via /proc: 12 no
snapshot (contagem de comm, inclui wrappers; nao tocados).
**Deriva vs snapshot 2h (17:23:25Z) detectada em ~10min**: 19 -> 16 vivas;
saidas `infra-checkpoint-auditoria-1n-2026-12-14`,
`panties-pele-v11-2026-12-14`, `rosto-prioridade-2026-12-14`;
`titjob-bracos-v6-2026-12-14` running -> aguardando_manual. Leitura:
**cordao real continua NO-GO** — ack quorum primeiro; e o roster de um
pacote anterior **nao vale** para a rodada: re-auditar e congelar roster
novo na hora, conferir contra os agentes steeraveis; divergencia
roster x agentes, ou frente entrando/saindo durante a janela de coleta,
= NO-GO ate reconciliar e recoleta em ciclo novo. Indeterminadas nao sao
steeraveis por esta auditoria: o coordenador confirma que nenhuma e
agente vivo capaz de render, ou ela entra no roster.

## Roster do snapshot 2i (resposta esperada por frente)
| frente | status | capacidade | adocao | resposta esperada |
|---|---|---|---|---|
| barriga-umbigo-v9-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| cabelo-depois17-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| circulo-preto-barriga-titjob-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| corpo-unificado-v11-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| fluido-v26-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| infra-folha-veredito-id-3c-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| infra-render-medicao-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| pacote-decisao-v16-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| peca-pelve-v13-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| pelve-v14-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| perna-titjob-aplicacao-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| perna-titjob-prioridade-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| saia-v6-2026-12-14 | running | possivel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-bracos-v6-2026-12-14 | aguardando_manual | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-protoW-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |
| titjob-squeeze-v27-2026-12-14 | running | provavel | nenhuma | ack-gate 2g <sha> ou sem-render (compromisso) |

## Rodada de ack (passo a passo do coordenador, quando decidir)
1. Re-auditar (`scripts/passo_auditoria.py`, que ja emite `deriva_vs_2h`;
   para deriva entre duas auditorias novas, `comparar_snapshot(anterior,
   atual)` de `auditoria_capacidade.py`) e **congelar o roster final** =
   vivas declaradas conferidas contra os agentes steeraveis. Nomear o
   dono do slot (classe/prioridade humano100>corpo80>infra60+aging,
   proposito curto, duracao <=300s); o dono entra no roster e **precisa
   ack-gate** (sem-render do dono = NO-GO). Roster congelado e a epoca da
   rodada: quem entra/sai depois nao muda o denominador — muda a decisao
   para NO-GO e exige ciclo novo com roster recongelado.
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
   confirmada e registrada.` Formato canonico unico: ASCII, sem crases/
   prefixo/sufixo — variante quase-canonica e rejeitada, nao interpretada.
4. Coletar respostas por 120s no formato
   `[{"front_id": "...", "texto": "ack-gate 2g <sha>|sem-render", "t_s": <s desde o AVISO>}]`
   (`t_s` finito, medido pelo relogio do coordenador — nunca declarado
   pela frente) e avaliar com `ack_gate.avaliar(roster, acks,
   dono_id=..., excecoes_obediencia=[...])` **desta frente 2i** (copia
   endurecida: NaN/inf/malformado = NO-GO). O avaliador gera o texto da
   DECISAO; ele nao envia nada.
5. Anunciar a DECISAO gerada e so prosseguir ao cordao (pacote 2g) se
   GO ou GO_CONDICIONAL registrado. NO-GO: cordao nao liga, trabalho segue
   normal, cobrar adocao das faltantes e remarcar — sem espera passiva.

## Regras de decisao (ensaiadas: 14 cenarios 2h + 43 casos de deriva 2i)
- GO: toda frente do roster congelado contou dentro da janela —
  `ack-gate 2g` com sha exato pinado, ou `sem-render` (compromisso de nao
  spawnar Godot na janela; vale tambem p/ capaz, registrado em
  `sem_render`).
- GO_CONDICIONAL: idem, mas alguma frente contou via gate 2e com excecao
  de obediencia ao steer ROLLBACK **registrada pelo coordenador para
  aquela frente** (`excecoes_obediencia`); excecao de outra frente nao
  cobre; nunca GO limpo, atualizar p/ 2g em seguida.
- NO-GO (qualquer um): silencio/faltante; sha divergente mesmo com rotulo
  2g; ack sem versao/sha, malformado ou quase-canonico (crase, NBSP,
  zero-width, homoglyph, prefixo/sufixo, comando em maiusculas); gate 2e
  sem excecao registrada; dono sem ack-gate valido, dono sem-render ou
  dono trocado no meio sem ack-gate do novo; ack duplicado conflitante
  (identico e idempotente); remetente fora do roster — inclusive frente
  que nasceu ou saiu durante a janela (re-auditar, ciclo novo); roster
  vazio/duplicado/invalido; `t_s` negativo/NaN/inf/bool/texto; janela
  invalida.
- Ack apos 120s nao retroage: listado em `tardios`, vale proximo ciclo.
  Limite exato 120,0s conta.

## Depois do GO (fora desta frente, pacote 2g manda)
Store criado pelo coordenador; steers na ordem do pacote 2g
(AVISO/DECISAO/CORDAO_LIGADO/SLOT_EXCLUSIVO/ROLLBACK/CORDAO_CAIU);
drenagem<=180s, slot<=300s, abort/backoff e pos-slot com folha V30 lado a
lado como no 2f/2g. Rollback do coordenador via `acionar_rollback(store)`
do kit 2g (fenceia o dono no store; token velho nunca ressuscita — remover
ROLLBACK nao ressuscita, ciclo novo recebe token maior; ensaiado em store
temporario na 2i). Residual herdado: TOCTOU entre `autorizar_medicao` ok
e o efeito fora da transacao — autorizar imediatamente antes, nunca
cachear. Ninguem e morto em nenhum caminho; so com o relatorio do primeiro
cordao decidir se a fila vira unico caminho (decisao separada, nao
presumida aqui).
