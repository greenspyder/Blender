# Implementacao 2i — registro

- `ack_gate.py`: copia 2h endurecida anti-deriva — `t_s` nao-finito
  (NaN/inf) rejeitado (na 2h NaN virava GO espurio, provado antes do
  patch), entrada ack/roster malformada vira NO-GO sem excecao (na 2h
  quebrava com AttributeError), texto nao-ASCII/controle (NBSP,
  zero-width, homoglyph) invalido: um significado canonico so.
- `auditoria_capacidade.py`: copia 2h + `comparar_snapshot()` (deriva
  entradas/saidas/mudancas de status/capacidade/adocao vs snapshot 2h).
- `ensaio_deriva.py`: 43 casos deterministicos — parser (19 variantes),
  quorum (roster entra/sai, dono trocado, excecao 2e de outra frente,
  tempo malformado, recoleta), rollback do kit 2g em store temporario
  (acionar 2x, dono zumbi, remover nao ressuscita, ciclo novo token
  maior, reacionar fenceia). Store real nunca tocado.
- `testes_ack.py`: 33 herdados 2h + 11 novos de deriva = 44.
Bases 2d/2e/2f/2g/2h fechadas nao editadas; sem Godot/cordao/steer real;
fila NAO declarada unico caminho — gate e o contrato. Ack real NAO
declarado: pacote pronto para o coordenador executar quando decidir.
