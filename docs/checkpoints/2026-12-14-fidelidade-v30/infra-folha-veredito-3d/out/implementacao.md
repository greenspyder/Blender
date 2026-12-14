# Implementação 3d — executor guardado

`executor/executar_c2_guardado.py` (único código novo; importa
`kit_folha_id` da 3c e `comparador_id` da infra3, checkpoint só via
PYTHONPATH, sem fork):

- Guarda por snapshot único (`/proc/*/exe` + loadavg), sem polling/sleep:
  livre só com 0 Godot e load1 ≤ ncpu, ou `--ordem-coordenador` registrado.
  Sem janela: exit 3, nada criado, pendente declarado.
- Confirmatório: hashes do plano/biblioteca 3c e estrutura 180
  (6 estratos ×30, 18 células ×10) conferidos antes de qualquer job;
  job regenerado == plano; desfecho congelado (top-5, peak `max_local`
  >0,04, bbox ±2px); cache atômico por job retomável; progresso só
  contagem (sem olhar intermediário); análise só com 180/180;
  `--limite` recusado no confirmatório; inválido (crash/divergência,
  nunca desfecho) substitui pelo próximo slot da stream, contado.
- `--stub`: mecânica com comparador falso, namespace/diretório separados,
  recusa diretório confirmatório. Não é evidência C2.
- `--passe-id-checklist`: só libera o checklist da receita 3c B em janela
  livre; não renderiza nem toca projeto/frente viva.

Snapshot da etapa 01: janela não livre (ver `snapshot_guarda.json`) —
180 jobs e passe de ID **não executados** nesta frente.
