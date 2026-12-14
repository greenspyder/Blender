# Infra 3r — guarda snapshot + adoção delta vs 3q

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados. ROSE/Hibana 0.0.10, Fidelidade V30,
baixa prioridade, não é 0.2. Nasceu pelo gerador kit v3 (`gerar_frente/3`),
`--validar . --estrito` ok, checkpoint só via PYTHONPATH (sem copiar/forkar
biblioteca). Etapa manual/sem julgamento visual quando offline. Peito H16
perfeito não iterado; cap/bico tL rejeitado fora; vestido ok.

## O que tem

- `out/snapshot_guarda.json` — snapshot único desta frente (2026-12-14
  16:54:42 BRT, dois eixos no mesmo instante): 3 Godot vivos (os mesmos da
  3q: boca-blow-v19, nadegas-domo-entradas-v1, peca-pelve-v16), loadavg
  14,71/10,41/12,11 em 4 CPUs, janela **não** livre pelo critério congelado
  (0 Godot e load1 ≤ ncpu) — fecham os dois eixos, load1 rebotou de 1,40
  (3q, 2 min 24 s antes) para 14,71; 180 jobs C2 e passe de ID **não
  executados**, sem polling.
- `out/fontes.json` — base 3q conferida por sha256 integral, manifesto 3q
  íntegro 21/21, scripts herdados conferidos por hash e não executados,
  reutilização registrada.
- `out/auditoria_adocao_delta.json` — adoção do manifesto vs base 3q,
  somente leitura; prioritárias 0.
- `resultados/testes.json` — 16/16 (guarda por injeção do snapshot real +
  recusa C2 e passe de ID só-por-Godot e só-por-load isoladas, stub isolado
  sem evidência).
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
cd ~/workspace/scratch/infra-folha-veredito-id-3r-2026-12-14
python3 -m checkpoint_frentes plan . && python3 -m checkpoint_frentes run .
```

Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*`.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
