# Implementacao 2w (etapa manual 02, declarada)

Base 2v relida e conferida por sha256 integral (etapa 01_fontes).
Deriva provada em probe somente leitura em arvore simulada contra o
codigo 2v: sufixo duplo (render.py.txt, render.sh.bak, render.py.orig),
binario fora da lista (.bin/.pkl/.so.1), doc/config (.txt/.ini/.env/
.command/.scpt/Tiltfile) e shebang apos BOM/linha em branco lia
sem_evidencia limpo, FIFO sem extensao idem; spawn indireto (os.popen,
from subprocess import run, execFile/spawn soltos, io.popen, backtick,
Invoke-Expression, OS.execute_with_pipe) e comando godot direto em
shell/Makefile sem --headless lia so possivel, codigo ofuscado
exec+base64 sem literal godot lia sem_evidencia; comparar_snapshot
aceitava snapshot vazio, viva pelada e duplicada canonica sem campos
obrigatorios com deriva=False consigo mesmo; done zumbi e
sem-checkpoint com atividade profunda (scripts/render.py ha 1min,
raiz antiga), checkpoint running aninhado 2 niveis, DONE variante de
caixa, store .SLOT-EXCLUSIVO variante e doc de identidade
symlink/hardlink eram invisiveis.

Correcao em auditoria_capacidade.py (ack_gate.py inalterado, so
cabecalho): qualquer sufixo da cadeia decide codigo/projeto/binario/
doc, sufixos/nomes novos examinados/sinalizados, shebang apos
BOM/espaco decide, nao-regular qualquer sinalizado; spawn indireto e
comando godot direto = forte, ofuscado exec/eval+decode sem literal
godot = scan_incompleto; comparar_snapshot exige campos obrigatorios
de topo e por viva (ausente = malformado/deriva; bases sinteticas
completadas p/ consistentes via _snap_completo); recencia/zumbi olha
1 nivel dentro dos subdirs da raiz (teto 2000 entradas/frente,
truncado nao sinaliza sozinho), aninhado ate 2 niveis incl. variante,
DONE variante conta done_presente, store variante sai do roster e
sinaliza store_variante_presente, doc de identidade alias diverge.
ensaio_deriva.py +4 casos (123 total); testes_ack.py +4 checks novos
2w (138; check binario 2s atualizado p/ incompleto 2w). Nenhuma
decisao valida afrouxa: evidencia so aparece, adocao so deixa de ser
fabricada, roster/indeterminadas so crescem, deriva so sinaliza
mais. Sem Godot/cordao/steer/medicao/toque em viva/integracao/
commit/push/fetch/clone; fila e ack real nao declarados; sem
render/julgamento visual nesta frente infra.

Refino apos primeira auditoria real (ruido): cauda de metadado
Godot (.gd.uid/.png.import) nao conta na cadeia de sufixos
(fraca 352->599 na fluido-v26) e .bin de dados/cache sem +x
(uid_cache.bin/morphs) nao sinaliza scan_incompleto; .bin
executavel sinaliza.
