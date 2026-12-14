# Implementacao 2s (etapa manual 02, declarada)

Base 2r relida e conferida por sha256 (etapa 01_fontes). Deriva provada
em probe somente leitura em arvore simulada contra o codigo 2r: spawn de
Godot em executavel com shebang e sufixo qualquer (render.txt/
render.py.bak chmod +x), render.pyw, render.js (child_process),
Makefile e main.tscn lia sem_evidencia limpo; frente running em dir
oculto (.oculta) era excluida do roster; indeterminada julgada so pelo
mtime do dir (checkpoint de status desconhecido recente com dir antigo
sumia das indeterminadas); comparar_snapshot cego a
indeterminadas_total/status_desconhecidos_total/
identidades_duplicadas_total/store_real_existe/
frentes_vivas_declaradas divergente da lista e, por viva, a
identidade/tipo_brief/resposta_esperada/scan_nao_examinados/gate_hits/
evidencia (deriva=False com o mundo mudado).

Correcao em auditoria_capacidade.py (ack_gate.py inalterado, so
cabecalho): executavel com shebang (qualquer sufixo; binario sem
shebang nao e lido inteiro) e extensoes/nomes de codigo comuns
(.pyw/.js/.mjs/.cjs/.ts/.cs/.lua/.rb/.pl/.php/.ps1/.bat/.cmd/.bash/
.zsh/.fish, Makefile/justfile) examinados em qualquer
profundidade/poda exceto __pycache__, dentro de SCAN_MAX/DOC_MAX
(acima = nao_examinado sinalizado); spawn JS/Python-exec no regex
(child_process/execSync/spawnSync/os.exec/os.posix_spawn/
create_subprocess/pty.spawn); .tscn/.tres = evidencia fraca de
projeto Godot; dir oculto entra no roster (exceto .slot-exclusivo, o
store declarado); recencia da indeterminada = max mtime de
dir/checkpoint/front/BRIEF/DONE; comparar_snapshot inclui campos de
topo (indeterminadas/desconhecidos/duplicadas/divergentes/scan
totais/store/declaradas) e por viva (tipo/resposta/exemplos de
scan/gate_hits/evidencia/identidade), declaradas != lista e lista de
exemplos acima do teto/tipo errado = snapshot malformado, eco
limitado.

ensaio_deriva.py +4 casos (107 total); testes_ack.py +8 checks novos
2s + total de deriva atualizado. Nenhuma decisao valida afrouxa:
evidencia so aparece, roster so cresce, deriva so sinaliza mais. Sem
Godot/cordao/steer/medicao/toque em viva/integracao/commit/push/
fetch/clone; fila e ack real nao declarados.
