# Implementacao 2q (manual, offline)

Base 2p conferida por sha256 integral (01_fontes, hashes do coordenador:
RELATORIO dd9ab4ab..., PACOTE 7a853f41..., MANIFESTO 67a6c3f9... 22 arquivos,
checkpoint 2f193792..., DONE 8b654ce0...).
Achados provados na copia 2p antes do patch (probe somente leitura,
arvore simulada em /tmp, nenhuma frente viva tocada):
- JSON nao-estrito fabricava status/identidade: chave duplicada
  last-wins ({"status":"running","status":"done"} sumia do roster sem
  sinal; ordem inversa inventava viva); byte UTF-8 invalido apagado
  por decode(errors="ignore") virava "running"/"a" limpos com
  identidade nao-divergente; NaN/Infinity/1e999 aceitos como numero.
- Arquivo elegivel acima de DOC_MAX (ou erro de leitura) sumia do scan
  em silencio: spawn de Godot atras de render.py >300KB classificava
  sem_evidencia + "sem-render esperado", sem nenhum sinal (idem sha
  do gate em .md grande: adocao nenhuma silenciosa).
- Flip de scan_truncado entre snapshots nao era deriva em
  comparar_snapshot (evidencia que deixa de ser completa invisivel).
- Surrogate solto no front_id ou nome de dir com bytes invalidos
  crashava a escrita do JSON da auditoria (UnicodeEncodeError).

Correcoes sem afrouxar (nenhuma decisao/classificacao valida muda;
avaliador ack_gate inalterado, ensaio 14 cenarios com o mesmo sha
canonico da 2o/2p aea83f4b...):
- auditoria _ler_json estrito: UTF-8 estrito, chave duplicada em
  qualquer nivel = ilegivel (object_pairs_hook), NaN/Infinity
  rejeitados (parse_constant), float nao-finito rejeitado
  (parse_float, 1e999), surrogate solto = ilegivel. Doc bem-formado
  do kit classifica igual a 2p (teste com unicode/float validos).
- scan: scan_incompleto + scan_nao_examinados_total/exemplos (<=5)
  sinalizados, nunca silenciosos; capacidade classifica pelo
  examinado e o incompleto fica visivel p/ o coordenador (NO-GO ate
  confirmar, igual scan_truncado); totais
  vivas_scan_truncado_total/vivas_scan_incompleto_total na auditoria.
- comparar_snapshot: scan_truncado/scan_incompleto nas mudancas
  (campo ausente no snapshot velho segue = instrumento novo).
- eco/nomes de saida sem surrogate (_seguro): JSON sempre registravel.
Status nao-texto/tetos reais/schema/eco/BRIEF/snapshot 2p intactos.
