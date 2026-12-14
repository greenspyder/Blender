# Implementacao 2h — registro

- `ack_gate.py`: parser estrito `ack-gate 2g <sha256 pinado>` / `sem-render`
  e avaliador de quorum puro (janela 120s, silencio/conflito/sha errado/
  desconhecido/roster vazio = NO-GO; 2e so com excecao de obediencia
  registrada = GO_CONDICIONAL; dono exige ack-gate). Gera textos de
  AVISO/DECISAO; nao envia steer, nao liga cordao.
- `auditoria_capacidade.py`: auditoria somente leitura das vivas declaradas
  (capacidade de render provavel/possivel/sem_evidencia + adocao gate 2g/
  2e/generica/nenhuma), store real, /proc, indeterminadas mtime<2h.
- `ensaio_ack.py`: 14 cenarios deterministicos de rodada de ack simulada.
- `testes_ack.py`: testes parser/quorum/auditoria read-only (hash de arvore
  falsa) + sha pinado conferido contra a base 2g fechada.
Bases 2d/2e/2f/2g fechadas nao editadas; sem Godot/cordao/steer real;
fila NAO declarada unico caminho — gate e o contrato.
