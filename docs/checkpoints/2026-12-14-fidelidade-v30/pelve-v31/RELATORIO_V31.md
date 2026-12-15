# Relatório pelve v31 — novo eixo forma do topo do leque (taper_top s>2 sobre v27x)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Scratch 0.0.10 em `~/workspace/scratch/pelve-v31-2026-12-14`, sem integração/commit/push/0.2. Frente gerada pelo kit v3 (`gerar_frente_v3.py`, tipo corpo) e validada `--validar --estrito` ok; `plan .` + `run .` pela biblioteca única (`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`), sem duplicar biblioteca, checkpoint/DONE nunca editados à mão. Base v30 conferida por hash em `out/fontes.json` (sha256 `040adc4e2c8e5d3f4bd42003247004d5fc3b35af5671e32d288d0bd3703f6a2f`): REL v30 `38b2fe6f9012b09a3adb286b575f74dd33976037814748286152157da92f2c1a`, checkpoint/DONE v30 `39acf20c24b7830085f09a805346678468e109a1b5c5ecb1490acbc52bcfa983`, principal `31495f3ac12661a7ea2216a51da77ed22728f299db607b5f76167dafd7474afc`, below `aea3efd360a734874368be1692b5d4cfdd02c9e6e29232ed5d42d1774693b7da`, zoom `3586104fa2d9b099809f6977afefcae7194408f7571b971804fe295766924437`; 65 renders de controle reutilizados hash-idênticos. Render prioridade baixa atrás de nádegas22/braços21/mãos22: espera de janela ≤180s/render declarada nos scripts, um Godot no próprio projeto via /proc, Xvfb, nice -n 10, nunca --headless.

## O que foi testado (pré-registro `96cb97628eff400c28f6ef749376723376b20a4163ee2ca69fca1497c22c8e42`)

Eixo cap/k esgotado na v30 (k2/k1 cap17: nenhuma vence v19f no conjunto, banda0 base 24,9–28,2 vs 21,9 e ride 21,2–22,9 vs 16,8, nenhuma dose útil ride ≤20,8, principal indistinguível, perfil não lê). Pivot executado: forma do topo do leque por taper assimétrico só do topo — `taper_top` troca o sigma do taper só para s>2 (s≤2 taper14 exato, centro/ponta/slit/núcleo intactos), sobre v27x exato (piso 0,30, dessat onset v18c, feather lon10 f0,70, cap17 duro sem softcap); anel v16b/slit/roseta/períneo/H16 intocados, só decal de cor.
- Controles reutilizados hash-idênticos, não re-renderizados: **v19f, v27x, v28a, v29a, v30b**.
- **v31a** = v27x + taper_top **9,0** (hw_out base s=8: 12,98→11,01, −15%); **v31b** = v27x + taper_top **7,0** (s=8: →9,35, −28%). Opções rotuladas, Q25 sem presumir.

## Folhas (principal + below, V30 vídeo lado a lado)

- Principal afastada trás+perfil, **sem roupa de verdade (body_010 oculto, exceção rotulada Lucas)**: `sheets/folha_v31_principal_afastada_v19f_v27x_v28a_v29a_v30b_v31b_v30video.png` sha256 `a90bc4632900bc0b8accf9ad944938ed98e65644ef2493aefd13f878108a7f3c`
- Below normativo (body_010 visível, hide só dress_001/panties_001, exceção rotulada): `sheets/folha_v31_below_taper_top_v19f_v27x_v28a_v29a_v30b_v31a_v31b_v30video.png` sha256 `187776d11439c74df32cbf98de5b2be0369435d0e379a37e8c008a56f452d884`
- Zoom below complemento: `sheets/folha_v31_zoom_below_complemento_v30video.png` sha256 `d95617826ce74f74b990882d009d7da690efa0023b16040a1b10208773e0571f`
- V30 vídeo: base **sem equivalente direto**; ride f_020 / ass f_077 aproximação sem mesmo enquadramento; perfil entrada não lê (geometria) — declarado nas folhas.

## Números below (rosa/halo/sat/contraste/fill/banda0abs/banda0rel/wmax)

| pose | v19f | v27x | v28a | v29a | v30b | v31a t9 | v31b t7 |
|---|---|---|---|---|---|---|---|
| base rosa/halo | 2039/273 | 1924/262 | 1789/250 | 1844/253 | 1916/263 | 1924/262 | 1924/262 |
| base sat/contraste/fill | 71,4/32,3/0,502 | 62,2/29,3/0,519 | 62,8/28,0/0,519 | 62,5/28,5/0,524 | 62,3/29,6/0,516 | 62,2/29,3/0,519 | 62,2/29,3/0,519 |
| base banda0abs/rel/wmax | 21,9/0,378/58 | 25,6/0,483/53 | 24,8/0,496/50 | 26,5/0,520/51 | 24,9/0,470/53 | 25,6/0,483/53 | 25,6/0,483/53 |
| ride rosa/halo | 2215/257 | 1942/199 | 1783/191 | 1840/192 | 1939/199 | 1942/199 | 1942/199 |
| ride sat/contraste/fill | 71,7/28,8/0,470 | 67,9/23,0/0,576 | 69,2/23,0/0,557 | 68,7/22,9/0,547 | 67,9/22,8/0,574 | 67,9/23,0/0,576 | 67,9/23,0/0,576 |
| ride banda0abs/rel/wmax | 16,8/0,300/56 | 23,5/0,588/40 | 18,0/0,474/38 | 20,0/0,500/40 | 22,9/0,573/40 | 23,5/0,588/40 | 23,5/0,588/40 |
| ass rosa/halo/sat/contraste | 344/220/74,1/33,3 | 323/189/64,3/22,9 | 320/189/64,4/22,9 | 323/189/64,4/22,8 | 323/189/64,3/22,9 | 323/189/64,3/22,9 | 323/189/64,3/22,9 |

ass rear v31a=v31b=v27x: rosa 3065, halo 85, sat 80,9, contraste 22,2 — sem regressão. `max_local` idêntico em todas as tags: base 4,304 / ride 4,311 / ass 4,263 mm (portão passa). Audit completo: `data/objetivo_v31.json` sha256 `8e53ebde8471a126341a9eeb7cc14091482c3c378d13af253727e96f1f7fd883`. 17/17 logs v31 (below+rear+diag vencedora) com `loader v6 OK`, zero `SCRIPT ERROR`. Renders v31a/v31b **pixel-idênticos aos da v27x** em below base/ride/ass, ass rear e diag rearfar/sidefar/rearlow da vencedora (hashes conferidos), embora os dados diferem (células base 1969/1949 vs 1992; verts vagina.001 4727/4707 vs 4750).

## Veredito

- **Nenhuma vence v19f no conjunto** (= v27x: banda0 muito acima, perda de rosa ride 12,3% > 10%, wmax fora de ±4).
- **Nenhuma é dose útil**: banda0 não melhora vs v27x em nenhuma pose (idêntica), ride ≤20,8 falha, banda0 pior que v30b nas duas poses. Critério negativo do pré-registro disparado.
- Principal afastada: v31b indistinguível dos controles a olho e pixel-idêntica à v27x, sem regressão nem ganho — nem sem o body_010 a região s>2 aparece. Detalhe em `out/escolha.md` (`cf13cd19ad47793b45d146db8a004e185953e729c50a21fdd4faf580f5a982ab`) e `out/julgamento.md` (`04b84fb7c1eb780de7ed7ab4397601e6681892ead1a5649008e6f48000f3ea7c`).
- **D2 ambíguo declarado, não inventado** (decisão pendente body_010 visível no normativo, não forma do topo). Desenho externo vagina/ânus existe; canal interno ausente/futuro.
- **Limites Q25**: cap/k/D2/dose final abertos para Lucas — nada presumido; esta frente não escolhe dose final nem integra.
- Processo declarado: primeira rodada de render descartada (harness só reconhecia variantes até v30, v31 caía no patch embutido sem `loader v6 OK`); harness corrigido, renders errados apagados e refeitos. Um restart do runtime interrompeu o diag em 2/9 renders; retomada por checkpoint/SKIP por hash, sem duplicar.

## Pivot seguinte (declarado, NÃO executado)

A forma visível do topo do leque não mora em s>2: essa região do patch é invisível em below normativo, ass rear e principal sem roupa (ocluída/atrás da geometria do corpo nestas vistas). O topo visível (banda0) é governado pelo lado s≤2/centro, onde cap/k já esgotaram e piso/dessat/feather já foram medidos (v23–v30). Pivot candidato para Lucas decidir (Q25): taper assimétrico do lado visível (s<2, sigma menor que 14 nunca medido) ou dessat localizada no topo visível — sem executar aqui, e com o risco registrado de apagar rosa do topo (padrão almond/endfade).

## Aprendizado

Estreitar hw_out onde ninguém vê não move métrica nenhuma: antes de dosar forma, mapear qual faixa de s é visível em cada vista (s>2 = invisível em below/rear/diag; o leque visível é s≤2). Pixel-idêntico com dados diferentes é o sinal diagnóstico — e o `loader v6 OK` por log é o que separa variante carregada de patch embutido.
