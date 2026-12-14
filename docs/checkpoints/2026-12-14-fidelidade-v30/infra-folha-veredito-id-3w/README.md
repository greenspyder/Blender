# Infra 3w — guarda snapshot + adoção delta vs 3v + correção Lucas 17:25

Scratch, sem integração/commit/push/fetch/clone, protegidos, frentes
prioritárias e `proj-hibana` intocados. ROSE/Hibana 0.0.10, Fidelidade V30,
baixa prioridade, não é 0.2. Nasceu pelo gerador kit v3 (`gerar_frente/3`),
`--validar . --estrito` ok, checkpoint só via PYTHONPATH (sem copiar/forkar
biblioteca). Etapa manual/sem julgamento visual quando offline. Peito H16
perfeito não iterado; cap/bico tL rejeitado fora; vestido ok.

## Correção Lucas 2026-12-14 17:25 — vistas de julgamento legíveis

Vistas de julgamento **legíveis**, sem roupa, **casaco oculto**, **câmera
afastada mostrando a parte julgada**, **ângulos da referência** ou declarar
**sem equivalente direto**; **render que não mostra a parte não conta** como
evidência/julgamento daquela parte — vista inválida para aquele julgamento,
refazer afastada/no ângulo certo antes de qualquer veredito sobre a parte.
Hide normativo somente `dress_001*` + `panties_001*`, nunca `body_010*`;
casaco/`body_010` oculto é só a **exceção Lucas rotulada** das vistas de
julgamento, sempre rotulada na folha, sem virar regra normativa.

## O que tem

- `out/snapshot_guarda.json` — snapshot único desta frente (2026-12-14
  17:30:29 BRT, dois eixos no mesmo instante): 4 Godot vivos
  (boca-blow-v20, nadegas-domo-entradas-v3, peca-pelve-v17, pelve-v16),
  loadavg 19,46/14,66/12,02 em 4 CPUs, janela **não** livre pelo critério
  congelado (0 Godot e load1 ≤ ncpu) — fecham os dois eixos; 180 jobs C2 e
  passe de ID **não executados**, sem polling, sem competir com as
  prioritárias (nádegas urgente viva no snapshot).
- `out/fontes.json` — base 3v conferida por sha256 integral, manifesto 3v
  íntegro 21/21, scripts herdados conferidos por hash e não executados,
  reutilização registrada.
- `out/auditoria_adocao_delta.json` — adoção do manifesto vs base 3v,
  somente leitura; prioritárias 0.
- `resultados/testes.json` — 17/17 (guarda por injeção do snapshot real +
  recusa C2 e passe de ID só-por-Godot e só-por-load isoladas, stub isolado
  sem evidência, check da correção Lucas 17:25).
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
cd ~/workspace/scratch/infra-folha-veredito-id-3w-2026-12-14
python3 -m checkpoint_frentes plan . && python3 -m checkpoint_frentes run .
```

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
