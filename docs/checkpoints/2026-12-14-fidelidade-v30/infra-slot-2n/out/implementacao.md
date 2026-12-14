# Implementacao 2n (manual, offline)

Base 2m conferida por sha256 integral (01_fontes). Achados provados na
copia 2m / roster real antes do patch:
- Identidade: dir `titjob-protoW-2026-12-14` x front_id declarado
  `titjob-protow-2026-12-14` (checkpoint+front.json) — o roster 2m pelo
  nome do dir e nao-canonico (maiuscula); ack canonico viraria
  desconhecido e roster pelo dir seria rejeitado pelo avaliador.
  Auditoria nao conferia identidade declarada vs dir.
- Status desconhecido/ilegivel recente sumia do roster E das
  indeterminadas (so status=None entrava) — denominador menor.
- Dono capaz_render=False + ack-gate = GO na 2m (slot p/ quem declarou
  nao renderizar). Ack-gate de incapaz nao-dono segue contando
  (adocao > sem-render; ensaio herdado prova a semantica).
- Chave de dict subclasse de str passava no schema fechado;
  excecoes=None era omissao silenciosa.
- Saida floodava dentro dos tetos: 4094 desconhecidos canonicos
  ~491KB JSON, 4096 rejeitados ~210KB, steer 512 faltantes ~61KB;
  motivos duplicados.

Correcoes: auditoria com front_id_canonico/identidade_divergente/
identidades_duplicadas/status_desconhecidos + indeterminada por status
desconhecido recente; avaliador dono incapaz=NO-GO, chaves tipo str
exato, container None malformado, eco ECO_MAX=64 com *_total, steer
limitado, motivos dedup, steer GO sem afirmar gate em todas.
Sem afrouxar: nenhuma decisao valida herdada muda (ensaio 14 mesmas
decisoes; sha muda pelo texto do steer GO).
