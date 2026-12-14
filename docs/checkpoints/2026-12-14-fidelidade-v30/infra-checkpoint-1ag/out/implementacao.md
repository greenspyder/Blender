# Implementação 1ag

Scripts adaptados da auditoria 1af para baseline 1af, relidos e com
parse Python conferido sem gerar `__pycache__` na frente:
`passo_fontes.py` (fontes fechadas 1af por sha256 integral — RELATORIO
`fdd484bc…`, MANIFESTO `7afdc2b0…` 15/15 entrada a entrada, brief
`d28ca6f2…`, receita `98ea834b…`, checkpoint `b81a0d06…`/DONE
`a23f2485…` 1af conferidos), `passo_varredura.py` (somente leitura,
validador v3 importado por spec, saúde stat/parse, snapshot de estado;
adoções novas nominais contra o conjunto de adoção da 1af — não contra
`ok_dirs`, para a v28, adoção com problema na 1af, não ser recontada
como nova), `passo_ensaio_descartavel.py` (deriva leve, folha
simulada não-decisão, tmp removido) e `passo_manifesto.py`.
Etapas manuais 02/05 declaradas **sem render/sem julgamento visual**
(infra offline; nenhum olhar presumido nem marcado).
Biblioteca `checkpoint_frentes` e verificador não copiados, não
forkados e não montados; biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`.
Frentes vivas intocadas; sem integração/commit/push/fetch/clone/render/Godot/Blender.
