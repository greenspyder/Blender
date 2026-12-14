# Implementação 1ah

Scripts adaptados da auditoria 1ag para baseline 1ag, relidos e com
parse Python conferido sem gerar `__pycache__` na frente:
`passo_fontes.py` (fontes fechadas 1ag por sha256 integral — RELATORIO
`2281efd0…`, MANIFESTO `6ec000de…` 15/15 entrada a entrada, brief
`a76184fa…`, receita `70ea4eb7…`, checkpoint `0fda7f2f…`/DONE
`ac5aaed6…` 1ag conferidos), `passo_varredura.py` (somente leitura,
validador v3 importado por spec, saúde stat/parse, snapshot de estado;
adoções novas nominais contra o conjunto de adoção da 1ag — não contra
`ok_dirs`, para a v28, adoção com problema na 1ag, não ser recontada
como nova), `passo_ensaio_descartavel.py` (deriva leve, folha
simulada não-decisão, tmp removido) e `passo_manifesto.py`.
Etapas manuais 02/05 declaradas **sem render/sem julgamento visual**
(infra offline; nenhum olhar presumido nem marcado).
Biblioteca `checkpoint_frentes` e verificador não copiados, não
forkados e não montados; biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
Frentes vivas intocadas; sem integração/commit/push/fetch/clone/render/Godot/Blender.
