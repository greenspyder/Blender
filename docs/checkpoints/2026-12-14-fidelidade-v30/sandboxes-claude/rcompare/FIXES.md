# Verificação local do rcompare (2026-12-12)

**Nenhuma correção de código foi necessária.** O harness rodou como entregue.

## Ambiente

- Extraído de `~/workspace/user/files/rcompare_9_ubsa.zip` para
  `~/workspace/claude-sandbox/rcompare/rcompare/` (raiz do projeto).
- Sistema tinha numpy 1.26.4, matplotlib 3.6.3 e PIL, mas faltavam `cv2` e
  `skimage`. Criado venv local em `~/workspace/claude-sandbox/rcompare/.venv`
  (`--system-site-packages`) e instalados `opencv-python-headless`,
  `scikit-image` e `matplotlib>=3.7`. Versões efetivas no venv:
  numpy 2.5.5, cv2 5.1.0, scikit-image 0.26.0, matplotlib 3.11.2,
  Python 3.12.3 — todas acima dos mínimos do `requirements.txt`.
- FLIP oficial (`flip-evaluator`) e LPIPS não instalados: rodou a
  reimplementação numpy/OpenCV e SSIM como segunda opinião, como o README
  prevê.

## Reprodução dos critérios

`python tests/criteria.py` (exit 0). Confronto automático do
`work/results.json` gerado com o `examples/results.json` do autor:
**zero divergências** em todas as chaves não-temporais (tolerância 1e-9).
Inclui: idêntica (0 / IoU 1), vinco 15–240 px (p95 = 0,000 até 120 px;
`max_local` 0,5785–0,6147; reprova por `flip_max_local`), sub-pixel
0,25/0,5 PASS e 1,0 FAIL, ruído ±2/255 PASS, IoU retângulo exato e círculo
com erro 8,98×10⁻⁵ / 2,84×10⁻⁴, xadrez vs invertido FLIP médio 0,001679,
sequência reprovando exatamente os frames 0040–0044 (pior 0043; rosto e
quadril PASS) e exit codes 0/1/2/2/1.

## Custo medido aqui (não comparável ao do autor)

A VM tem 1,5 CPU compartilhada e outras frentes rodando em paralelo
(load chegou a ~8 durante os critérios; 18m37s de parede para o
`criteria.py` inteiro, 7m10s de CPU de usuário). Números sob contenção:
par 1080p total 3233,8 ms (FLIP 1899,9; SSIM 583,6; load 573,5; stats 98,3),
só FLIP 2506,5 ms, com relatório+PNGs 4084,6 ms; sequência 100 frames
280,6 s (1 job) / 208,4 s (2 jobs) / 187,0 s (2 jobs FLIP+SSIM).
CLI `pair` 1080p isolada (startup + relatório + PNGs): 5,32–6,30 s por
execução, ainda com load ~4,6. O autor mediu ~1,16 s/par e 51 s/sequência
em 2 núcleos dedicados — a ordem de grandeza é compatível com a fração de
CPU disponível aqui, mas o custo real nesta máquina só se mede sem
contenção.

## Pares reais (antes `a1a5178` vs depois `919403e`, 960×720 RGBA)

Renders do validador persistente, só leitura, limiar padrão
`flip_max_local ≤ 0,5` (sem arquivo de config):

- `base_off_torso_front` (corretivo de peito visível): **FAIL** —
  FLIP média 0,0060, p95 0,0090, `max_local` 0,7700, IoU 1,0000.
  A média quase não se move; o `max_local` pega a mudança localizada de
  sombreamento. Silhueta idêntica, como esperado.
- `base_front` ON (quase idêntico): **PASS** — média 0,0009, p95 0,0000,
  `max_local` 0,4170, IoU 1,0000. Mesmo o par "quase idêntico" tem
  `max_local` 0,42: há diferença localizada real (frac>τ = 0,0004).

Relatórios em `../real_pair_base_torso_off/` e `../real_pair_base_front_on/`
(report.md/json, errmaps, tríptico, silhueta). Log dos critérios em
`../criteria_run.log`.
