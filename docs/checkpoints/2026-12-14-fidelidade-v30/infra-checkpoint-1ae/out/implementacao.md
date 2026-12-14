# Implementação 1ae

Scripts adaptados da auditoria 1ad para baseline 1ad, relidos e com
parse Python conferido sem gerar `__pycache__` na frente:
`passo_fontes.py` (fontes fechadas 1ad por sha256 integral — RELATORIO
`e184bddf…`, brief `e7ab5b63…`, receita `43d3b9af…`, MANIFESTO
`6f437d36…` 15/15 entrada a entrada, checkpoint `451d383e…`/DONE
`9bb90147…` 1ad conferidos), `passo_varredura.py` (somente leitura,
validador v3 importado por spec, saúde stat/parse, snapshot de estado;
adoções novas nominais contra o conjunto de adoção da 1ad — não contra
`ok_dirs`, para a v28, adoção com problema na 1ad, não ser recontada
como nova), `passo_ensaio_descartavel.py` (deriva leve, folha
simulada não-decisão, tmp removido) e `passo_manifesto.py`.
Biblioteca `checkpoint_frentes` e verificador não copiados, não
forkados e não montados; biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
Frentes vivas intocadas; sem integração/commit/push/fetch/clone/render/Godot.
