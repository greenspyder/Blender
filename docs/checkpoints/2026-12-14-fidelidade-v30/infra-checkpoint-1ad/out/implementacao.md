# Implementação 1ad

Scripts adaptados da auditoria 1ac para baseline 1ac, relidos e com
parse Python conferido sem gerar `__pycache__` na frente:
`passo_fontes.py` (fontes fechadas 1ac por sha256 integral — RELATORIO
`c6e18f8d…`, brief `ae184254…`, receita `a53861b9…`, MANIFESTO
`45704711…` 15/15 entrada a entrada, checkpoint `9901772e…`/DONE
`f080f253…` 1ac conferidos), `passo_varredura.py` (somente leitura,
validador v3 importado por spec, saúde stat/parse, snapshot de estado;
adoções novas nominais contra o conjunto de adoção da 1ac — não contra
`ok_dirs`, para a v28, adoção com problema na 1ac, não ser recontada
como nova), `passo_ensaio_descartavel.py` (deriva leve, folha
simulada não-decisão, tmp removido) e `passo_manifesto.py`.
Biblioteca `checkpoint_frentes` e verificador não copiados, não
forkados e não montados; biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
Frentes vivas intocadas; sem integração/commit/push/fetch/clone/render/Godot.
