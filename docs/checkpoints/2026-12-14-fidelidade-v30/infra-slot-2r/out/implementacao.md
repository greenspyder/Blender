# Implementacao 2r (etapa manual 02, declarada)

Base 2q relida e conferida por sha256 (etapa 01_fontes). Deriva provada
em probe somente leitura em arvore simulada contra o codigo 2q: spawn de
Godot em a/b/c/render.py (profundidade>3), out/render.py (poda),
render.PY (sufixo case-sensitive), executavel sem extensao, main.gd e
atras de symlink de diretorio lia sem_evidencia limpo, sem
scan_incompleto; mudanca scan_nao_examinados_total 33->34 entre
snapshots nao era deriva.

Correcao em auditoria_capacidade.py (ack_gate.py inalterado, so
cabecalho): codigo .py/.sh/.gd (sufixo case-insensitive) e executavel
sem extensao examinados em qualquer profundidade/poda exceto
__pycache__, dentro de SCAN_MAX/DOC_MAX (acima = nao_examinado
sinalizado); .gd/.godot = evidencia fraca de projeto Godot,
OS.create_process/OS.execute em .gd = forte; symlink de diretorio ou
quebrado = scan_incompleto sinalizado, nunca seguido; docs .md/.json
mantem profundidade/poda contra auto-evidencia (resultados/out contem
a propria auditoria com sha do gate) com sufixo case-insensitive;
comparar_snapshot inclui scan_nao_examinados_total.

ensaio_deriva.py +3 casos (103 total); testes_ack.py +5 checks novos
2r (scan oculto, auto-evidencia, projeto Godot, symlink, total) +
total de deriva atualizado. Nenhuma decisao valida afrouxa: evidencia
so aparece ou incompleto e sinalizado. Sem Godot/cordao/steer/medicao/
toque em viva/integracao/commit/push/fetch/clone; fila e ack real nao
declarados.
