# Perna titjob aplicação v6 — estreitar pose/pés virados além F10 (2026-12-14)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Estado: SCRATCH, sem integração/commit/push/dose presumida; protegidos e
`proj-hibana` intocados. ROSE/Hibana 0.0.10, não 0.2. Nascimento kit v3
(gerador identidade-origem `--raiz ~/workspace/scratch`, `--validar
--estrito` ok, plan/run, manual 05 após olhar; biblioteca única via
PYTHONPATH; 1 Godot/projeto via guard /proc). H16 perfeito disp0 não
iterado; tL fora; vestido ok.
Bases relidas/conferidas: aplicação v5 RELATORIO
`61900c21c4ecc7e9472f399e25129761cfff1772ebae05c015d808905968a64b`,
MANIFESTO `f06594a0bfd46079e1c470c92e089be279b2e88456cf553edac74710febd1e3c`
(141), folha V30 `f2ef453106d9542dedd419cbef82fa19890be412e135bd6330829b88c96adc6f`;
decisão v6 RELATORIO `623786859962f19f1c2fbec731ff73e589dcd275602f8b3e53d36ca9ef29d2f9`,
folha `51f5641b9fc7b6ea6ada48175c082dc953e69b858bdd2d4df9264ae290c06c53`.
Construção P3long identificada e provada: rotação Z no espaço do pai de
DEF-thigh.L +N°/.R −N° sobre depoisO1 reproduz dicts pinados F5/F10
(max quat diff 1,1e-16/0,0) — 12,5/15 são a mesma receita, não invenção.
Receita: GLB P5 pinado `6151b589…` × P3long10/12,5/15 + comp
quad/quad75tor/quad90tor re-solvida p/ pé y_min +0,0046 + yaw tornozelo
Y mundial espelhado 10/20 (canela-yaw10 contraste); canela1 rótula1
legfix0 stack0; cauda0/0,5/1 medida, render cauda0. Externos fixos (sem
raiz), peito disp0 exigido.

## Números (gate max_local, cauda0; cauda0,5/1 em out/metricas.json)
| variante | largura | pé y_min | perna p99/max | margem | virilha max | joelho y | pitch/yaw-fora pé | peito |
|---|---|---|---|---|---|---|---|---|
| F10 quad75tor (ref v5) | 1,024 | +0,0046 | 1,6158/2,7408 | 0,0342 | 2,3127 | 0,370 | −7,4°/35,8° | 0 |
| F10 q75+yaw20 | 0,934 | +0,0046 | idem | idem | idem | 0,370 | −7,4°/15,6° | 0 |
| F12,5 sem | 0,985 | −0,0539 | 1,5962/2,5817 | 0,0538 | 2,2203 | 0,305 | −20,7°/35,2° | 0 |
| F12,5 quad −12,63° | 0,985 | +0,0046 | 1,6184/2,6807 | 0,0316 | 2,3720 | 0,400 | −10,2°/33,3° | 0 |
| F12,5 quad75tor (−9,47/−22,66) | 0,985 | +0,0046 | 1,6105/2,6567 | 0,0395 | 2,3355 | 0,376 | **+6,0°**/32,8° | 0 |
| F12,5 quad90tor (−11,37/−3,80) | 0,985 | +0,0046 | 1,6138/2,6712 | 0,0362 | 2,3576 | 0,391 | −8,3°/33,0° | 0 |
| F12,5 q90+yaw20 | 0,895 | +0,0046 | idem | idem | idem | 0,391 | −8,4°/13,2° | 0 |
| F15 sem | 0,944 | −0,0638 | 1,5944/2,4886 | 0,0556 | 2,2256 | 0,302 | −22,3°/33,3° | 0 |
| F15 quad −14,00° | 0,944 | +0,0046 | 1,6219/2,6049 | 0,0281 | 2,3982 | 0,409 | −10,2°/31,0° | 0 |
| F15 quad75tor | — NÃO fecha (tornozelo satura abaixo do alvo) | | | | | | | |
| F15 quad90tor (−12,60/−8,16) | 0,944 | +0,0046 | 1,6185/2,5879 | 0,0315 | 2,3819 | 0,398 | −4,1°/30,5° | 0 |
| F15 q90+yaw20 | 0,855 | +0,0046 | idem | idem | idem | 0,398 | −4,2°/10,2° | 0 |
| F10 q75+canela-yaw10 | 1,073 (alarga!) | +0,0046 | 1,6122/2,7408 | 0,0378 | 2,3127 | 0,370 | −7,4°/25,5° | 0 |

Portões: toda variante compensada p99≤1,65 ✓, virilha max<3 ✓, aresta
≤6 ✓, pé n<0=0 ✓, peito disp0 ✓ (só as "sem" falham contato, esperado).
Cauda0/0,5/1: pé y_min/largura invariantes, p99 sobe ≤0,021 (F12,5
q90+yaw20 1,6138→1,6343 cauda1, margem 0,0157 — ainda passa). Centro
24→25 (F12,5)→29 (F15) verts: diamante invariante à comp/yaw, é pelve.
Teto provado: não é p99 (margem ≥0,028 até F15 quad) — é (1) fração
quad75 morre além F10 (F12,5 pitch +6° ponta-pra-cima; F15 não atinge),
quad90tor é a fração que sobrevive; (2) joelho sobe 0,370→0,391→0,398
(q90) / 0,409 (F15 quad). Yaw tornozelo é ganho limpo: Y mundial
preserva y/pitch/p99 exatamente e estreita mais que P3 (F10+yaw20 0,934
< F15 sem yaw 0,944) porque o pé virado é o ponto mais largo; canela-yaw
alarga e está descartado.

## Visual (3 folhas olhadas; out/julgamento.md)
V30 f080 sem equivalente direto de perna inteira (declarado). Frontal:
estreitamento P3 sutil, F15 menos sapo mas pose ainda larga; yaw20 é a
mudança legível (sapato p/ frente, salto aparece, sem virar p/ dentro).
Perfil: q75 F12,5 ponta-pra-cima visível; q90 achata com joelho alto.
Groin: diamante persiste; painel groin/quarter da folha zoom cropado
pelo crop global (declarado, inteiro em renders/). Rosto/peito intactos;
braços/mãos-caroço persistem. Hide só dress_001*+panties_001*
(hidden_n=11 ×12, nunca body_010* — casaco visível declarado); 108
renders, 0 SCRIPT ERROR; mtime GLB 19:54 < .scn 20:03 < render 20:13 <
folha 20:16 UTC; OUT_DIR v6.

## Hashes (integral em MANIFESTO.sha256, 184 arquivos)
- MANIFESTO.sha256 `b32ddf5d4744f06b53a20cc677742fb7ad33abee17645e8dc18b689da9807ff8`
- out/metricas.json `1549a3dedc2a3472ba381f0888e873ef9eff80fc268558467e271c2ca9fa6638`
- out/julgamento.md `9a556d569faee4c8cd1cc81257be625d3485a9d35bcb07fa6b7b27b88317276b`
- sheets/folha_v30_alem_f10_v6.png `1fc6bd9a6c68f8099d04149c4b4e091b26c34518a6363c82c99e57a5ec569945`
- sheets/folha_perfil_alem_f10_v6.png `0a0a4d4cc1941662fc963fcb144ebfa62494cd31a279fb02183a42aa804f7a28`
- sheets/folha_zoom_pe_groin_v6.png `9ca34bfbe8438924acfdc7a9bc07d80eeb2da0ee8b6cae7bba6d4227d0cd2785`
- dict F12,5 q90+yaw20 `cb5e7c5582c58e84160726bb2873cdffdc8da79033fc834f781b985b9d5806da`
- dict F15 q90+yaw20 `5dff016c497c18ffbd4f750ff948a06346ee74993597891db9e116aec5ada411`
- dict F10 q75+yaw20 `eaad429a317a44d5d1260e0901dcc8b85791ab08ce657773360b8b8236d3c080`
- build.py `11a22ce03bd2c722479ad4fb4ff8eb36081fac7b664f5033fe10fb1d53573d6e`

Pendentes (Lucas, no print): dose P3long (5/10/12,5/15), yaw (0/10/20),
via/fração contato (quad×quad90tor; quad75tor só ≤F10), cauda0/0,5/1,
Q34 stack, Q35 rótula/legfix. Nada integrado.

Aprendizado: (1) P3long é Z-pai ±N na coxa — extrapolar é exato, e o
teto além-F10 é tornozelo saturando na fração 75 + joelho alto, não
p99/virilha; quad90tor é a fração sobrevivente. (2) Pé virado é o ponto
mais largo da pose: yaw Y mundial no tornozelo estreita 90 mm sem tocar
contato/pitch/p99/peito — mais que +5° de P3 — enquanto yaw na canela
alarga. (3) Largura de perna sem yaw mede pé, não pose: julgar
estreitamento com yaw separado, senão a dose P3 paga joelho pelo pé.
