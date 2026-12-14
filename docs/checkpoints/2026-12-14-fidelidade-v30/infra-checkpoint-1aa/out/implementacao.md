# Implementação 1aa

Scripts adaptados da auditoria 1z para baseline 1z, relidos e com
parse Python conferido sem gerar `__pycache__` na frente:
`passo_fontes.py` (fontes fechadas 1z por sha256 integral, manifesto
1z 15/15 entrada a entrada, checkpoint/DONE 1z conferidos),
`passo_varredura.py` (somente leitura,
validador v3 importado por spec, saúde stat/parse, snapshot de estado;
adoções novas nominais contra o conjunto de adoção da 1z — não contra
`ok_dirs`, para a v28, adoção com problema na 1z, não ser recontada
como nova), `passo_ensaio_descartavel.py` (deriva leve, folha
simulada não-decisão, tmp removido) e `passo_manifesto.py`.
Biblioteca `checkpoint_frentes` e verificador não copiados, não
forkados e não montados; biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
Frentes vivas intocadas; sem integração/commit/push/fetch/clone/render/Godot.
