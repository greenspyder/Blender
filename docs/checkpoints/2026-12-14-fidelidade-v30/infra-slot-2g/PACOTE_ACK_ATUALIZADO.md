# Pacote ack atualizado — primeiro cordao real curto (2g, NAO executado aqui)

ROSE/Hibana 0.0.10, Fidelidade V30. Atualiza o pacote 2f
(`bc408d94ac5c404eeabcd3ab3bd161d0894fded390abed6c95aeb3f5ae0d09c1`) num
ponto so: o achado ROLLBACK. Todo o resto do 2f segue valendo (ack quorum
120s, silencio = NO-GO, drenagem<=180s, slot<=300s, abort/backoff, pos-slot
com folha V30). **Fila NAO declarada unico caminho** — gate e o contrato.
Adocao medida na 2f: 0/20; **cordao real continua NO-GO ate a rodada de ack**.

## O que muda com o patch 2g
- Pre-condicao 4 do 2f ("ack de obediencia do dono OU patch futuro") tem
  agora o patch prototipado e testado offline nesta frente (copia scratch,
  `PATCH_2G.diff`, testes 27/27 + estresse): `autorizar_medicao` e todo
  caminho de efeito do dono consultam ROLLBACK dentro da transacao do
  store; rollback fenceia o dono no store (geracao avanca, token velho
  nunca ressuscita, mesmo zumbi/instancia nova/apos remover o arquivo).
- Para valer no cordao real, o ack de cada frente capaz de render passa a
  declarar TAMBEM a versao do gate: `ack-gate 2g <sha256 do gate_cliente.py
  adotado>` ou `sem-render`. Ack com gate 2e (sem patch) = dono potencial
  sem fencing de rollback: ou a frente atualiza antes do GO, ou o dono
  nomeado confirma obediencia ao steer ROLLBACK (regra 2f) — registrar qual.
- Rollback do coordenador passa a ser `acionar_rollback(store_dir)` do kit
  adotado (cria ROLLBACK sob o flock + avanca geracao atomicos), nao so
  criar o arquivo. Arquivo cru continua funcionando como emergencia
  (abre gate; dono fenceado na 1a consulta), mas o helper e o caminho.

## Steers (so o ROLLBACK muda; demais iguais ao 2f)
1. AVISO: `SLOT: em ~2min possivel cordao de render (drenagem<=180s+slot<=300s). Responder ack-gate 2g <sha> ou sem-render em <=120s; silencio = NO-GO.`
2. DECISAO: `GO ack N/N (gate 2g em todas as capazes de render)` ou `NO-GO ack X/N faltantes=[...]: cordao nao liga, trabalho segue normal.`
3. CORDAO_LIGADO: igual ao 2f.
4. SLOT_EXCLUSIVO: igual ao 2f.
5. ROLLBACK: `ROLLBACK: gate aberto p/ todos; dono fenceado no store (token velho nao autoriza medicao, mesmo apos remover ROLLBACK) e aborta seguro ja; voltar ao comportamento anterior.`
6. CORDAO_CAIU: igual ao 2f, motivo `rollback` quando for o caso.

## Criterios de abort (2f + 1 linha)
- Todos os do 2f, mais: qualquer `autorizar_medicao` negado por
  `rollback_fenceia_dono` fora de rollback anunciado = tratar como rollback
  (abortar, diagnosticar depois); nunca re-pedir token no mesmo ciclo sem
  decisao nova do coordenador.

## Rollback reversivel (atualizado)
`acionar_rollback(store)` -> steer ROLLBACK -> dono `abortar_seguro` ->
steer CORDAO_CAIU (rollback) -> remover ROLLBACK e/ou ignorar
`.slot-exclusivo/` e voltar ao comportamento anterior. Token nao reusa se
o store voltar (testado: proximo ciclo token maior). Nao toca arquivo de
frente viva/proj-hibana/protegidos; ninguem e morto em nenhum caminho.
