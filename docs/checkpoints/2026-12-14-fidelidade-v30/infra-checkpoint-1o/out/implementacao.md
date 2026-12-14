# Implementação 1o

- `scripts/passo_fontes.py`: fontes fechadas da 1n por sha256 integral
  (RELATORIO/MANIFESTO/brief/receita da 1n + verificador/inventário/
  ORIGEM/snippet/gerador v3) e manifesto 1n entrada a entrada.
- `scripts/passo_varredura.py`: varredura somente leitura comparável à
  1n (mesma classificação presença/parse teto 256 KiB, snapshot
  mtime+size nomeando mudança alheia, validador v3 importado por spec,
  saúde stat/parse sem hashear saída alheia); baseline/corte = 1n,
  adoções novas nominais vs `ok_dirs` da 1n, marcador nas novas.
- `scripts/passo_ensaio_descartavel.py`: ensaio leve de deriva —
  folha SIMULADA (não decisão), inventário sha, fontes reais 13/13 via
  verificador importado por spec (sem copiar/forkar/montar biblioteca
  ou verificador), nascimento descartável com PYTHONPATH scratch
  atual (marcador v3, sem fork, `--estrito`), `plan` determinístico
  2x, origem importada = scratch, tmp removido conferido. Não repete
  o 22/22 da 1m nem o 10/10 da 1n (mecanismos herdados, fontes sem
  deriva).
- `scripts/passo_manifesto.py`: MANIFESTO.json sha256 integral, estado
  vivo fora.
Sem integração/commit/push/fetch/clone, frentes vivas intocadas, sem
competir render; H16 perfeito/tL rejeitado/vestido ok.
