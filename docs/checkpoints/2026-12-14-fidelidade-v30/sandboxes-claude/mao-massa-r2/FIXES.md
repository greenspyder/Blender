# FIXES / desvios operacionais — mão massa r2 (2026-12-13/14)

- Nenhum script alterado; só `--import` inicial. Nenhum erro de parse/API.
- Contenção severa: load 16–40, dezenas de Godots de outras frentes. CPU/step NÃO válidos como custo.
- Primeira tentativa de ablação morreu em restart da VM; relançada.
- Ablação rápida pedida (r1,r2,r1+contact_sign,r2-sem-thumb): após ~18 min de parede na variante r1 sem fechar, cortei para só `r2` (r1 já conhecida da rodada anterior). r2 sessão A 60 s completou em ~26 min de parede, EXIT=0.
- Sessões `--preset=r2 --trace` (3 sessões) NÃO executadas nesta janela — parcial declarado. Ablação de causa (r1+contact_sign, r2-sem-thumb) também não executada; causa individual não isolada nesta corrida.
- Warning NaN→null no JSON (jiggle sem medição), como na rodada 1.
