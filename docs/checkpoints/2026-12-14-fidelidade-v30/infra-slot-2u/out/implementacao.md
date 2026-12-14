# Implementacao 2u (etapa manual 02, declarada)

Base 2t relida e conferida por sha256 (etapa 01_fontes). Deriva provada
em probe somente leitura em arvore simulada contra o codigo 2t: spawn
de Godot em .ps1 UTF-32 sem BOM (LE/BE), fonte .py em __pycache__,
bytecode sourceless .pyc e extensao .so fora de __pycache__, symlink
de arquivo p/ fora da frente (link.txt) e .html/.xml/package.json lia
sem_evidencia/possivel limpo; frente com CHECKPOINT.json (variante de
caixa) ou checkpoint.json symlink quebrado, done com codigo editado
depois do checkpoint (zumbi) e checkpoint running aninhado recente
(grupo/frente) invisiveis no roster E nas indeterminadas;
comparar_snapshot aceitava snapshot internamente inconsistente
(resumos/status/adocao nao fechando), flags somente-leitura violadas
(enviou_steer/ligou_cordao=True) e era cego a scratch e
scan_entradas_examinadas (deriva=False).

Correcao em auditoria_capacidade.py (ack_gate.py inalterado, so
cabecalho): decode UTF-32 sem BOM (heuristica mod-4); fonte em
__pycache__ examinada (so .pyc/.pyo de la fora); binario importavel
fora de __pycache__ e symlink de arquivo p/ fora = scan_incompleto
sinalizado, nunca seguido p/ evidencia emprestada;
.html/.xml/.bzl/.star/.ninja/package.json/composer.json examinados,
spawn system/exec/Deno/Bun/os.spawn/getoutput no regex; checkpoint
variante de caixa/quebrado/nao-arquivo = status desconhecido +
indeterminada (recencia lstat), done com atividade posterior recente
e checkpoint aninhado running recente nas indeterminadas, alias
symlink da propria fora do roster; comparar_snapshot valida
consistencia interna/flags (inconsistente = malformado) e inclui
scratch/adocao_gate/scan_entradas. Bases sinteticas 2t de snapshot
ajustadas p/ consistentes (status somando total_dirs).
ensaio_deriva.py +4 casos (115 total); testes_ack.py +7 checks novos
2u + total de deriva atualizado. Nenhuma decisao valida afrouxa:
evidencia so aparece, roster/indeterminadas so crescem, deriva so
sinaliza mais. Sem Godot/cordao/steer/medicao/toque em viva/
integracao/commit/push/fetch/clone; fila e ack real nao declarados.
