# Implementacao 2j (registro da etapa 02)
Copia scratch propria evoluida da 2i (biblioteca checkpoint unica, sem fork):
- ack_gate.py: canonico byte-exato (sem normalizar espacos/tab/maiusculas,
  teto 128 chars), dono fora do roster = NO-GO (GO espurio provado na 2i),
  roster/acks/excecoes malformados = NO-GO sem excecao (TypeError na 2i),
  texto_aviso sem crases (copiavel; crase seria rejeitada pelo parser).
- auditoria_capacidade.py: mesma classificacao da 2i (comparavel), deriva
  vs snapshot 2i via comparar_snapshot().
- ensaio_deriva.py: parser 23 + quorum 21 + rollback 8 casos.
- testes_ack.py: 50 checks. Nao executado: Godot/cordao/steers reais.
