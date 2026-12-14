# Implementação 1af

Scripts adaptados da auditoria 1ae para baseline 1ae, relidos e com
parse Python conferido sem gerar `__pycache__` na frente:
`passo_fontes.py` (fontes fechadas 1ae por sha256 integral — RELATORIO
`4bdf3873…`, brief `3a890fd6…`, receita `b728ce95…`, MANIFESTO
`3243ab08…` 15/15 entrada a entrada, checkpoint `efcb0ebe…`/DONE
`22c2a310…` 1ae conferidos), `passo_varredura.py` (somente leitura,
validador v3 importado por spec, saúde stat/parse, snapshot de estado;
adoções novas nominais contra o conjunto de adoção da 1ae — não contra
`ok_dirs`, para a v28, adoção com problema na 1ae, não ser recontada
como nova), `passo_ensaio_descartavel.py` (deriva leve, folha
simulada não-decisão, tmp removido) e `passo_manifesto.py`.
Biblioteca `checkpoint_frentes` e verificador não copiados, não
forkados e não montados; biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
Frentes vivas intocadas; sem integração/commit/push/fetch/clone/render/Godot.
