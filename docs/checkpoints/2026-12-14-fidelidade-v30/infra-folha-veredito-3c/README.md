# Infra 3c — desenho C2 pré-registrado + biblioteca única folha/ID

Scratch, sem integração/commit/push/fetch/clone, `proj-hibana`/protegidos e
frentes prioritárias intocados. ROSE/Hibana 0.0.10, Fidelidade V30, baixa
prioridade: nenhum render do corpo executado nem travado; peito H16 perfeito
não tocado. Nasceu pelo gerador kit v3 (`gerar_frente/3`), validada
`--validar . --estrito` ok, biblioteca de checkpoint única (não copiada).

## O que tem

- `biblioteca/kit_folha_id.py` — **biblioteca única** (um arquivo): validar
  manifesto normativo/estrito, conferir passe de ID real, desenho C2 +
  poder/IC, gerador procedural determinístico de largura exata, análise
  confirmatória. CLI: `validar --estrito`, `conferir-id`, `desenho`, `poder`,
  `plano`, `analisar`.
- `DESENHO_C2_PREREGISTRADO.md` — desenho congelado legível, com referências:
  estratos largura exata (2,0/2,828/4,0) × categoria (borda/pele) × d_vis
  ([6,10)/[10,14)/[14,∞)), n=30/estrato primário, 180 jobs, critérios
  herdado × forte90 (a90/95), regra do limiar, poder simulado.
- `RECEITA_C2_E_PASSE_ID.md` — execução em janela exclusiva (C2 + passe de ID
  real + snippet de adoção). **Nada executado ainda**: C2 confirmatório e
  passe de ID real seguem pendentes declarados.
- `out/plano_c2.json` — plano geométrico dos 180 jobs (seed
  `c2-3c-confirmatorio-v1`); `out/plano_piloto.json` — piloto 18, excluído.
- `out/poder_ic.json`, `out/desenho_c2.json` (hash do desenho),
  `out/auditoria_adocao.json` (adoção do manifesto, somente leitura),
  `resultados/testes.json`, `RELATORIO.md`, `MANIFESTO.json`.

## Uso rápido

```bash
cd ~/workspace/scratch/infra-folha-veredito-id-3c-2026-12-14
python3 biblioteca/kit_folha_id.py validar --estrito manifesto_folha.json
python3 biblioteca/kit_folha_id.py conferir-id --cor frente.png --id frente.id.png \
    --espera-regioes 1,3,4,5,8,9,10,11
python3 biblioteca/kit_folha_id.py poder
python3 biblioteca/kit_folha_id.py analisar resultados_c2.json
# retomar a frente (checkpoint):
export PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14
python3 -m checkpoint_frentes plan . && python3 -m checkpoint_frentes run .
```

Normativo embutido: sem roupa, hide exatamente `dress_001*`+`panties_001*`,
nunca `body_010*`, DIAG fora, V30 lado a lado ou sem-equivalente com motivo,
gate `max_local` tau 0,04, veredito nasce pendente, Lucas/PC/S25 portão final.
