# Implementacao 2p (manual, offline)

Base 2o conferida por sha256 integral (01_fontes, hashes do coordenador:
RELATORIO c4264d0a..., PACOTE 7108cbe1..., MANIFESTO 23dbb25e... 22 arquivos,
checkpoint ffd47ea5..., DONE dc09dd8c...).
Achados provados na copia 2o antes do patch (probe somente leitura,
arvore simulada em /tmp, nenhuma frente viva tocada):
- status nao-texto crashava a auditoria inteira: checkpoint.json
  {"status": []} ou {"status": {}} = TypeError unhashable em
  `status in _STATUS_CONHECIDOS` (set membership). Uma frente com
  checkpoint malformado derrubava o roster de todas: sem auditoria,
  sem denominador, quorum sem base (fail-open por crash).
- gate_cliente.py hasheado sem teto de bytes: arquivo de 20MB lido
  inteiro em fluxo (gate real 2g = 10675 bytes, 2e = 6533).
- scan rglob sem teto de itens: 3000 arquivos .md numa frente =
  4,37s de auditoria so nela (evidencia_fraca_total=3000).
- comparar_snapshot sem teto de vivas: 200k vivas = 8,07s.
- leitura de doc/scan era stat+teto+read_text: arquivo que cresce
  entre stat e read fura o teto (TOCTOU de tamanho).

Correcoes sem afrouxar (nenhuma decisao/classificacao valida muda;
avaliador ack_gate inalterado, ensaio 14 cenarios com o mesmo sha
canonico da 2o aea83f4b...):
- auditoria: status so conhecido se tipo str exato; nao-texto =
  desconhecido + indeterminada se recente, eco placeholder de tipo.
- GATE_MAX=1_000_000 bytes: acima = gate_copia_divergente sem
  hashear (hit tamanho_acima_do_teto); hash em fluxo com contagem
  e corte no teto.
- SCAN_MAX=2000 entradas examinadas/frente: acima, scan_truncado=
  True sinalizado + scan_entradas_examinadas (nunca silencioso);
  capacidade classifica pelo examinado e o truncamento fica visivel
  p/ o coordenador (frente truncada = conferir antes da rodada).
- VIVAS_MAX=4096 em comparar_snapshot: acima = malformado
  vivas_acima_do_teto/deriva, processa ate o teto, vivas_antes/
  agora brutos; snapshot/item tipo dict exato (subclasse = deriva).
- _ler_limitado: read(teto+1) de verdade p/ doc JSON e scan.
Dono incapaz/schema fechado/tetos/eco/BRIEF/snapshot 2o intactos.
