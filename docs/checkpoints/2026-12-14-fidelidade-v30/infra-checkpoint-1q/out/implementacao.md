# Implementação — auditoria 1q (desde 1p)

Scripts adaptados da 1p com baseline 1p (dirs 809, adoção 53, sem
checkpoint 756, validador v3 53/53, schema 41, saúde 32 DONE/21 em
andamento/35 manuais, ensaio leve 10/10, fontes 13/13, destino D1–D7
pendente), relidos e `py_compile` ok:

- `scripts/passo_fontes.py` — fontes fechadas da 1p por sha256 integral
  (RELATORIO/MANIFESTO/brief/receita) + manifesto 1p entrada a entrada
  + verificador/inventário/ORIGEM/snippet/gerador v3; hash diverge = parar.
- `scripts/passo_varredura.py` — varredura somente leitura comparável à
  1p (mesma classificação presença/parse teto 256 KiB, snapshot
  mtime+size, validador v3 da 1g importado por spec, saúde stat/parse
  sem hashear saída alheia, ninguém migrado/tocado).
- `scripts/passo_ensaio_descartavel.py` — ensaio leve de deriva, folha
  `SIMULADA_NAO_DECISAO` (recomendados, decidido_por = ninguém; não é
  decisão nem autoriza export/integração), sem montar/copiar/forkar
  biblioteca nem verificador (verificador importado por spec somente
  leitura, biblioteca única via `PYTHONPATH` scratch atual), tmp
  removido e conferido ausente.
- `scripts/passo_manifesto.py` — MANIFESTO.json sha256 integral
  (estado vivo checkpoint/DONE/eventos fora).

Sem integração/commit/push/fetch/clone, frentes vivas intocadas, sem
competir render. Biblioteca/verificador não copiados/forkados.
