# Perna titjob aplicação v8 — refino em torno F10 hip50 tor2eq yaw20 (scratch, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

## Base e método
- Base v7 conferida por hash em `01_fontes`: REL `2f8407c1808bd816b8a5a825f5e868fc93c5a999ba050b73522bf78dbdb80ac7`, MAN `409c5c19815aec4d4b1eeab82d3b0f6fc489fa6f7c15b8a9862f560e4aeb69c7` (406), checkpoint `a3f9d8a87e1b04747930752a7360da323b3d7d9a962faddcd8f8402752ef6c1a`, decisão `fd8dbbe292167e55e1114e3e5ab749616edc8c66058f0203abda4e79b551af03`, sem-casaco `f9bbde25d6798e080fc2ce6881f07625e244aadccae09d120d6a4334fe7a21d9`, perfil `bf843c0cd29b1dec33f0f632847ea29bafabbb9ebb02978ee73639f3d3f52339`.
- Kit v3 corpo, biblioteca única `PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`, validar estrito ok, plan/run; checkpoint/DONE nunca editados à mão. Sem integração/commit/push/0.2. H16 intocado (disp peito 0,0mm em todas).
- Render: 18 tags × front/quarter/profile/groin = 72 renders + 18 probes, 0 SCRIPT ERROR; hide normativo dress_001*+panties_001* hidden_n=11; sem-casaco body_010* oculto exceção rotulada hidden_n=21 (frontal/3-4/perfil/groin afastado). Um Godot/projeto via /proc+Xvfb, OUT_DIR v8, mtime GLB<.scn<render<folha, espera nádegas22/braços21/mãos22. Quota estourou no meio: vistas regeneráveis não usadas nas folhas (face/chestprof/nipclose/gripclose/f080close) apagadas e skip por vistas essenciais — retomada sem duplicar.

## Achados (opções rotuladas, dose NÃO presumida)
- **Controles matriz quad90tor yaw20 reproduzem v7 exato:** largura F5 1,010 / F10 0,934 / F12,5 0,895 / F15 0,855; joelho 0,361/0,382/0,391/0,398.
- **Fração quadril (F10 tor2eq pitch−7,4 yaw20, largura 0,934 em todas):** hip37,5 joelho **0,339** (−43mm vs q90, −10mm vs hip50), p99 1,6091 (melhor); hip50 0,349 p99 1,6124; hip62,5 0,360 p99 1,6139; hip75 0,370 p99 1,6158. **hip25 sem solução tor2eq** (scan pitch −14,7..−40,0, tornozelo satura) — fronteira entre 25 e 37,5.
- **P3long (hip50 tor2eq yaw20):** F7,5 larg 0,972 jY0,345 p99 1,6225; F8,75 0,953/0,347/1,6161; F10 0,934/0,349/1,6124; **F11,25 0,915/0,351/1,6137** (estreita 19mm vs F10 sem subir joelho); **F12,5 hip50 sem solução** (scan −14,1..−39,2) — fronteira entre 11,25 e 12,5.
- **Yaw candidato:** yaw15 larg 0,957 yaw-fora 20,5°; yaw20 0,934/15,6°; yaw25 0,912/10,8° sem pigeon visível (teto v7 ≤25 confirmado no candidato).
- **Pitch alvo (F10 hip50 yaw20):** −12 larg 0,935 p99 1,6128; −9,7 alvo→−9,3 medido 0,934/1,6128; −7,4 0,934/1,6124; −5 alvo→−5,1 0,934/1,6123. Só ângulo do pé, joelho/largura intactos.
- **Cauda só medida sobre candidato:** cauda0,5 p99 1,6148 virilha 2,2536; cauda1 p99 1,6215 virilha 2,2281 (vs cauda0 1,6124/2,2808) — dose Lucas/Q pendente, não renderizada como candidata.
- **Centro:** fechado em todas (centro 24–25 verts), groin inteiro sem diamante; **não empilhar** pelve.
- **Portões `max_local`:** todas p99 ≤1,6343 (gate 1,65), virilha max ≤2,3819 (<3), pé y_min +0,0046 n<0=0, peito disp0.
- Pendente Lucas: P3long, yaw, fração, pitch, cauda, Q34 stack, Q35 rótula/legfix. Combinação hip37,5×F11,25 não medida (cada eixo isolado) — próximo refino natural se Lucas quiser os dois eixos.

## Folhas (hashes integrais)
- `sheets/folha_decisao_refino_v8.png` `5818fecaba73a3eab167ba04a7614c53a467688707553d7ff6e6ec3cc3f9aaf8`
- `sheets/folha_perfil_joelho_v8.png` `f824624d7e9884dd15d998634f1fcc4d7464440ebd9369a6d083eb37bbe29f50`
- `sheets/folha_p3_pitch_v8.png` `ab629002a41ff0cc2c82d9bb8c274204b73c1ccc4f8daffe0ea5c71a3296f4f2`
- `sheets/folha_groin_quarter_v8.png` `8d483e0929a1a49dedf0392d31871e3d4622fce68448f898aee9f6d1c2267790`
- `sheets/folha_sem_casaco_v8.png` `c9ae03f1c08a510158d6734bbd6d83ae337ca52c8a42f0cbc5773781608e2371` (sem roupa verdade)
- `out/metricas.json` `e9fa8b4fd991588265da12c9888b46634e5399a79fd3e32031982f64c591235d`
- `out/julgamento.md` `d3be00cf3a1ac368d172eff5eb8ef8756565befd8e9c953f92f83d3f812d9831`
- `out/fontes.json` `e9bd94e613c995c31480fc89c306f9d1f3803250ffb87cd6e5d441bd7743bcd8`
- `v30_f080.png` `d8b89d76e4b00a18963a95f2c4efeab16faa80337726de284ecf2ff2a00d211b` (sem equivalente direto perna inteira)
- `proj/cage_perna_p5.glb` `6151b5898c81626d41579e2bfaa578dcdeb8e7aebd0f8bf1ef5087ea8f0649ba`
- dict candidato hip50 `e12f54d0f7a39dbf6363b358723f907795e3af04d60e78ff149bf1ec985c9da6`; hip37,5 `3b21fd711b525151140294a9b4e824b085729291ef5ba37d7ba2aa8b357ec807`; F11,25 hip50 `da58fc04808b2f44d7a55f30f03ff07067bdd0a7272a28f56d39bed8df6e5f05`
- Checkpoint/DONE/MANIFESTO finais: hashes reportados pelo coordenador após mark/run de fechamento (não editáveis à mão).

## Aprendizado
- Tor2eq tem fronteira dura nos dois eixos: fração <37,5 e P3 >11,25 saturam o tornozelo (pitch não volta a −7,4 mantendo contato) — baixar joelho além de hip37,5 exige outra via, não mais dose.
- Largura frontal é insensível à fração quadril (0,934 em hip37,5–75): fração só se julga no perfil/joelho, P3/yaw só no frontal — folhas separadas por eixo evitam leitura cruzada.
- Quota: render 9 vistas/tag estoura; 4 vistas essenciais + apagar extras por tag mantém retomada idempotente sem perder julgamento.
