# Implementacao 2t (etapa manual 02, declarada)

Base 2s relida e conferida por sha256 (etapa 01_fontes). Deriva provada
em probe somente leitura em arvore simulada contra o codigo 2s: spawn de
Godot em .go (exec.Command), .rs (Command::new), .ipynb, .yml de
workflow, Dockerfile, CMakeLists.txt (execute_process), .toml de task,
.pyz e .ps1 UTF-16 lia sem_evidencia limpo; frente running com prefixo
infra-render-slot- (nao a propria) era excluida do roster;
indeterminada com render.py editado ha 1min na raiz mas dir/docs
antigos sumia das indeterminadas; comparar_snapshot cego a listas de
topo com mesmo total e membros trocados (indeterminadas/
desconhecidos/duplicadas/divergentes) e a capacidade_resumo/
adocao_resumo/status_checkpoint/total_dirs (deriva=False).

Correcao em auditoria_capacidade.py (ack_gate.py inalterado, so
cabecalho): extensoes/nomes de codigo e config executavel comuns
examinados em qualquer profundidade/poda exceto __pycache__, dentro de
SCAN_MAX/DOC_MAX; decode UTF-16/32 com/sem BOM (heuristica de NUL);
spawn Go/Rust/PowerShell/CMake/Java no regex; so a propria frente sai
do roster; recencia da indeterminada inclui mtime das entradas da
raiz; comparar_snapshot inclui listas/resumos de topo (lista acima do
teto/tipo errado = malformado, eco limitado; contagem /proc fora por
volatil). ensaio_deriva.py +4 casos (111 total); testes_ack.py +6
checks novos 2t + total de deriva atualizado. Nenhuma decisao valida
afrouxa: evidencia so aparece, roster so cresce, deriva so sinaliza
mais. Sem Godot/cordao/steer/medicao/toque em viva/integracao/commit/
push/fetch/clone; fila e ack real nao declarados.
