# Infra 3f — guarda snapshot + adoção delta vs 3e

Scratch, sem integração/commit/push/fetch/clone, protegidos e frentes
prioritárias intocados. ROSE/Hibana 0.0.10, Fidelidade V30, baixa
prioridade, não é 0.2. Nasceu pelo gerador kit v3 (`gerar_frente/3`),
`--validar . --estrito` ok, checkpoint só via PYTHONPATH (sem fork).
Peito H16 perfeito não tocado; bico tL rejeitado não reaberto.

## O que tem

- `out/snapshot_guarda.json` — snapshot único desta frente: 6 Godot
  vivos, load1 17,84/4, janela **não** livre; 180 jobs C2 e passe de ID
  **não executados**, sem polling.
- `out/fontes.json` — base 3e conferida por sha256 integral, manifesto
  3e íntegro 21/21.
- `out/auditoria_adocao_delta.json` — adoção do manifesto vs base 3e,
  somente leitura; prioritárias 0.
- `resultados/testes.json` — 12/12 (guarda por injeção do snapshot
  real, stub isolado sem evidência).
- Executor reusado sem fork:
  `../infra-folha-veredito-id-3d-2026-12-14/executor/executar_c2_guardado.py`.
- `RECEITA_JANELA_EXCLUSIVA.md`, `RELATORIO.md`, `MANIFESTO.json`.

## Uso (só em janela exclusiva)

```bash
cd ~/workspace/scratch/infra-folha-veredito-id-3d-2026-12-14
python3 executor/executar_c2_guardado.py            # recusa exit 3 se ocupado
python3 executor/executar_c2_guardado.py --passe-id-checklist
# retomar esta frente:
export PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14
cd ~/workspace/scratch/infra-folha-veredito-id-3f-2026-12-14
python3 -m checkpoint_frentes plan . && python3 -m checkpoint_frentes run .
```

Normativo herdado: validação sem roupa, hide exatamente
`dress_001*`+`panties_001*`, nunca `body_010*`, V30 lado a lado na mesma
pose/enquadramento ou sem-equivalente declarado com motivo, gate
`max_local` tau 0,04, Lucas/PC/S25 portão final.
