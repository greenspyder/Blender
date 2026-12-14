# Implementação — auditoria 1p (desde 1o)

Scripts adaptados da 1o com baseline 1o (dirs 806, adoção 50, sem
checkpoint 756, validador v3 50/50, schema 38, saúde 28 DONE/22 em
andamento/39 manuais, ensaio leve 10/10, fontes 13/13, destino D1–D7
pendente), relidos e `py_compile` ok:

- `scripts/passo_fontes.py` — fontes fechadas da 1o por sha256 integral
  (RELATORIO/MANIFESTO/brief/receita) + manifesto 1o entrada a entrada
  + verificador/inventário/ORIGEM/snippet/gerador v3; hash diverge = parar.
- `scripts/passo_varredura.py` — varredura somente leitura comparável à
  1o (mesma classificação presença/parse teto 256 KiB, snapshot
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
