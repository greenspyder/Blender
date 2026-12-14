# Implementação 1ab

Scripts adaptados da auditoria 1aa para baseline 1aa, relidos e com
parse Python conferido sem gerar `__pycache__` na frente:
`passo_fontes.py` (fontes fechadas 1aa por sha256 integral, manifesto
1aa 15/15 entrada a entrada, checkpoint/DONE 1aa conferidos),
`passo_varredura.py` (somente leitura,
validador v3 importado por spec, saúde stat/parse, snapshot de estado;
adoções novas nominais contra o conjunto de adoção da 1aa — não contra
`ok_dirs`, para a v28, adoção com problema na 1aa, não ser recontada
como nova), `passo_ensaio_descartavel.py` (deriva leve, folha
simulada não-decisão, tmp removido) e `passo_manifesto.py`.
Biblioteca `checkpoint_frentes` e verificador não copiados, não
forkados e não montados; biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
Frentes vivas intocadas; sem integração/commit/push/fetch/clone/render/Godot.
