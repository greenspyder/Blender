# Infra render slot 2h — ensaio de adoção/ack do gate 2g (offline)

ROSE/Hibana 0.0.10, Fidelidade V30. Ensaia a rodada de ack que o pacote 2g
exige antes de qualquer cordão real: ack com versão+sha256 pinado do gate,
auditoria somente leitura das frentes vivas capazes de render e pacote
pronto para o coordenador executar a rodada. **Nada aqui envia steer, liga
cordão, spawna Godot ou toca frente viva.** Bases 2d/2e/2f/2g fechadas
intocadas; **fila NÃO declarada único caminho** — gate é o contrato.

- `ack_gate.py` — parser estrito (`ack-gate 2g <sha256>` | `sem-render`) +
  avaliador de quorum puro `avaliar(roster, acks, dono_id, ...)` e textos
  de AVISO/DECISÃO. Sha pinado do gate 2g:
  `3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`.
- `auditoria_capacidade.py` — auditoria read-only (capacidade de render +
  evidência de adoção) das vivas declaradas; `--out` só dentro desta frente.
- `ensaio_ack.py` — 14 cenários determinísticos de rodada simulada.
- `testes_ack.py` — 33 testes (parser, quorum, auditoria read-only por hash).
- `PACOTE_RODADA_ACK.md` — pacote do coordenador: roster do snapshot,
  textos, formato de coleta, regras de decisão, exceções 2e, próximos
  passos pós-GO (referência ao pacote 2g, não executados aqui).
- Checkpoint kit v3: `PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14
  python3 -m checkpoint_frentes plan . && python3 -m checkpoint_frentes run .`
  (re-rodar a etapa 05_auditoria muda o snapshot — frentes nascem/morrem).
