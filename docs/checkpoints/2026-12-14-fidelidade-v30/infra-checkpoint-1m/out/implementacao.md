# Implementação 1m — o que foi feito e por quê

- `scripts/passo_fontes.py` (novo, padrão 1l): fontes fechadas da 1l
  por sha256 integral (RELATORIO/MANIFESTO/brief/receita dados pelo
  coordenador conferidos no disco) + manifesto 1l entrada a entrada +
  inventário do pacote (13 itens/destinos) + baseline 1l. Hash
  diverge = exit 1.
- `scripts/passo_varredura.py`: adaptação mecânica auditável do script
  da 1l (mesma classificação presença/parse teto 256 KiB, snapshot
  mtime+size, validador v3 importado da 1g, saúde stat/parse sem
  hashear saída alheia), trocando só baseline/cortes 1k→1l. Nenhuma
  frente viva migrada/tocada; mudança alheia durante a janela é
  nomeada, não escondida.
- `scripts/passo_ensaio_descartavel.py` (novo, foco nos não-provados
  da 1l): folha **simulada** (recomendados da 1l, marcada
  `SIMULADA_NAO_DECISAO`, decidido_por = ninguém) num repo git local
  só em tmp removido — sem remote/push/fetch/clone, sem Godot/render.
  Sequência: autenticidade do inventário → fontes reais 13/13 →
  montagem 12 + snippet + D7 só no descartável → inventário×disco →
  **nascimento da primeira frente pós-troca** com
  `PYTHONPATH=<repo>/tools` (marcador `gerar_frente/3`,
  `--validar --estrito`, `plan`) → **sombreamento `PYTHONPATH`** nos
  dois sentidos em `-m` (primeiro caminho vence silencioso; detecção
  por `__file__`/`find_spec` origem) → script direto
  `tools/gerar_frente.py` ancora `sys.path[0]` no destino mesmo com
  `PYTHONPATH` velho → **modelo fnmatch de filtros de export**
  (include `*.json`/`*.py`/`*.txt`, exclude `tools/*`, sob
  `.gdignore` × soltos fora dele — simulação, não prova PCK) →
  status/staged exatos → commit único → rollback `git revert` →
  `plan` de volta com `PYTHONPATH` scratch. Biblioteca/verificador
  **não copiados/forkados** para a frente nem repo real.
- Nada integrado/commitado/pushado no repo real; destino
  `tools/checkpoint_frentes/` segue pendente da folha D1–D7 real;
  aviso BRIEF≠params da perna **não** corrigido por terceiros.
- O ensaio não prova export/PCK do Godot nem `.gdignore` no editor
  (D6 continua conferência no repo real), nem repo/branch/push reais,
  nem a troca do texto do kit que o coordenador cola (D5: prova o
  mecanismo, não o texto).
