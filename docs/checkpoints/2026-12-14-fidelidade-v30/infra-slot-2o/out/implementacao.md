# Implementacao 2o (manual, offline)

Base 2n conferida por sha256 integral (01_fontes, hashes do coordenador).
Achados provados na copia 2n antes do patch (probe somente leitura):
- Steer GO_CONDICIONAL embutia todas as condicionais: roster 512 ids
  ~115 chars todos 2e+excecao = steer 60913 chars, JSON 69263 bytes.
  O eco limitado da 2n cobria as listas, nao o texto do steer.
- Eco da auditoria floodava: status/tipo_brief/identidade de 200k
  chars = JSON ~1,2MB (status virava chave do contador).
- BRIEF.json nome (identidade kit v3) nao conferido: frente com
  checkpoint/front.json ok e BRIEF nome de outra frente passava limpa.
- status_desconhecidos truncava em 40 sem total (100 estranhas ->
  eco 40, nenhum total): truncamento silencioso.
- checkpoint/front/BRIEF lidos inteiros sem teto; gate_cliente via
  read_bytes.
- comparar_snapshot quebrava com snapshot malformado (TypeError/
  KeyError), colapsava frente duplicada sem sinal (vivas_antes=1 de
  2 entradas) e floodava mudancas (1536 mudancas, ~307KB JSON).

Correcoes sem afrouxar (nenhuma decisao valida muda; so texto do
steer condicional ganha "(total=N)" e campos novos de total/eco):
- ack_gate: steer condicional limitado a ECO_MAX=64 com total.
- auditoria: eco <=64/placeholder em status/tipo/identidade;
  BRIEF nome presente e != dir e != canonico = divergente (ausente
  nao diverge sozinho: frentes antigas sem BRIEF); totais em
  status_desconhecidos/identidades divergentes/duplicadas; leitura
  de docs com teto DOC_MAX=300000 (acima = ilegivel, fail-closed);
  hash do gate em fluxo.
- comparar_snapshot: malformado/duplicado = deriva sinalizada, nunca
  excecao; entradas/saidas/mudancas/duplicadas eco <=64 com totais;
  vivas_antes/agora = total bruto; chave de frente integral (eco
  trunca so na saida).
Dono incapaz/schema fechado/tetos/janela/tipos exatos/identidade
canonica/status desconhecido da 2n intactos.
