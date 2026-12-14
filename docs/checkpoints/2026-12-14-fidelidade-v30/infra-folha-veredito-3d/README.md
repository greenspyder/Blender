# Infra 3d — executor C2 guardado + auditoria de adoção delta

Scratch, sem integração/commit/push/fetch/clone, protegidos e frentes
prioritárias intocados. ROSE/Hibana 0.0.10, Fidelidade V30, baixa
prioridade, não é 0.2. Nasceu pelo gerador kit v3 (`gerar_frente/3`),
`--validar . --estrito` ok, checkpoint só via PYTHONPATH (sem fork).
Peito H16 perfeito não tocado; bico tL rejeitado não reaberto.

## O que tem

- `executor/executar_c2_guardado.py` — executa os 180 jobs do C2
  pré-registrado 3c **somente** em janela exclusiva livre (snapshot único
  sem polling: 0 Godot + load1 ≤ ncpu, ou ordem registrada do
  coordenador); sem janela recusa (exit 3) e declara pendente. Cache
  atômico por job, sem olhar intermediário, análise só com 180/180.
  `--stub` testa a mecânica sem evidência; `--passe-id-checklist` só
  libera o checklist do passe de ID em janela livre.
- `out/snapshot_guarda.json` — snapshot desta frente: janela **não**
  livre, 180 jobs e passe de ID **não executados**.
- `out/auditoria_adocao_delta.json` — adoção do manifesto vs base 3c,
  somente leitura.
- `resultados/testes.json` — 19/19 (guarda/mecânica, stub).
- `RECEITA_JANELA_EXCLUSIVA.md`, `RELATORIO.md`, `MANIFESTO.json`.

## Uso (só em janela exclusiva)

```bash
cd ~/workspace/scratch/infra-folha-veredito-id-3d-2026-12-14
python3 executor/executar_c2_guardado.py            # recusa se ocupado
python3 executor/executar_c2_guardado.py --passe-id-checklist
# retomar a frente:
export PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14
python3 -m checkpoint_frentes plan . && python3 -m checkpoint_frentes run .
```

Normativo herdado: validação sem roupa, hide exatamente
`dress_001*`+`panties_001*`, nunca `body_010*`, V30 lado a lado na mesma
pose/enquadramento ou sem-equivalente declarado com motivo, gate
`max_local` tau 0,04, Lucas/PC/S25 portão final.
