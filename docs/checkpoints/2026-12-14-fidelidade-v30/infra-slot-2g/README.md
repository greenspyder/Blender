# Infra render slot 2g — patch rollback/fencing do dono (offline)

Prototipo em copia scratch do achado 2f: ROLLBACK abre o gate dos nao-donos
mas nao fenceava o dono. Aqui `autorizar_medicao` e todo caminho de efeito
do dono consultam ROLLBACK dentro da transacao do store e fenceiam o dono
(geracao monotonica; token velho nunca ressuscita). Bases 2d/2e/2f fechadas
intocadas; sem Godot/cordao real/integracao; fila NAO declarada unico caminho.

- `slot.py` — copia pristine 2d (sha256 identico ao original).
- `gate_cliente.py` — copia 2e + patch 2g; `PATCH_2G.diff` = diff integral.
- `testes_rollback_fencing.py` — 27 testes offline (relogio falso).
- `scripts/passo_estresse.py` — controle negativo na 2e original + 200 ciclos.
- `PACOTE_ACK_ATUALIZADO.md` — pacote 2f com ack-gate 2g e rollback novo.
- Uso (apos adocao pelo coordenador): `from gate_cliente import GateCliente,
  acionar_rollback`; dono chama `autorizar_medicao()` imediatamente antes do
  efeito, nunca cacheado; coordenador usa `acionar_rollback(store_dir)`.
- Checkpoint kit v3: `PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14
  python3 -m checkpoint_frentes plan . && python3 -m checkpoint_frentes run .`
