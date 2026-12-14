# Infra render slot 2i — roster atualizado + deriva parser/quorum/rollback (offline)

ROSE/Hibana 0.0.10, Fidelidade V30. Atualiza somente leitura
roster/capacidade/adoção do gate 2g (snapshot 2i: 16 vivas, 11 provável +
5 possível, adoção 0/16, store inexistente, cordão NO-GO; deriva vs 2h
19→16 em ~10min), endurece o avaliador de ack contra deriva e deixa o
pacote de rodada pronto para o coordenador executar quando decidir.
**Nada aqui envia steer, coleta ack real, liga cordão, spawna Godot ou
toca frente viva/processo.** Bases 2d/2e/2f/2g/2h fechadas intocadas;
**fila NÃO declarada único caminho** — gate é o contrato.

- `ack_gate.py` — parser canônico estrito (`ack-gate 2g <sha256>` |
  `sem-render`, ASCII) + avaliador de quorum puro endurecido (NaN/inf/
  malformado = NO-GO). Sha pinado do gate 2g:
  `3a8ec17d8042a02cad6be35bd4b833f0265aee656ecffb741bf3a033b9f8c4e9`.
- `auditoria_capacidade.py` — auditoria read-only + `comparar_snapshot()`
  (deriva entre snapshots).
- `ensaio_ack.py` — 14 cenários herdados da 2h (hash canônico idêntico).
- `ensaio_deriva.py` — 43 casos de deriva parser/quorum/rollback
  (rollback em store temporário; store real nunca tocado).
- `testes_ack.py` — 44 testes (33 herdados + 11 de deriva).
- `PACOTE_RODADA_ACK.md` — pacote do coordenador: roster 2i, roster
  congelado como época, textos, formato de coleta, regras, exceções 2e,
  pós-GO por referência ao pacote 2g (não executado aqui).
- Checkpoint kit v3: `PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14
  python3 -m checkpoint_frentes plan . && python3 -m checkpoint_frentes run .`
  (re-rodar a etapa 05_auditoria muda o snapshot — frentes nascem/morrem).
