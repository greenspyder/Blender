# Checklist de entrega de malha — veredito por item

Ambiente: **SIMULAÇÃO de referência em Python/C — Godot NÃO executado**. Lock de critérios: OK (2026-12-14T20:20:09.830176+00:00). Tempo: 71 s.

**16/24 PASSA** (pela letra da regra).

| Item | Descrição | Veredito | Regra | Medido (resumo) |
|---|---|---|---|---|
| A1a | Bake: render procedural (SS4) vs assado | **FALHA** | p99<=4.0 e max_local8<=3.0 | `{"p99": 19.0, "max_local8": 18.312, "diagnostico_ss_igual": {"p99_abs": 2.0, "max_abs": 15.0, "max_local8": 2.938, "max_local8_at_px": [152, 252]}}` |
| A1b | Costura: contaminação por fundo, padding de produção, mips 0..4 | **PASSA** | <= 0.01 | `{"max_mip0_4": 1.1102230246251565e-16, "mip5": 0.03544433593750007}` |
| A1c | Espaço de cor: albedo em sRGB8 (e linear8 reprovado) | **PASSA** | sRGB8 <= 1.0/255 | `{"srgb8": 0.49991051665435293, "linear8": 6.42447, "linear8_reprovado": true}` |
| A1d | Custo: memória do conjunto assado (1024, RGBA8+mips) | **PASSA** | <= 8.0 MiB | `{"MiB": 5.333333333333333}` |
| A2a | Inventário preservado no caminho limpo | **PASSA** | fração preservada = 1.0 | `{"perdido": []}` |
| A2b | Recall de perdas injetadas (shader, slot, morph, normal) | **PASSA** | recall = 1.0 | `{"recall": 1.0}` |
| A2c | Render autorado vs exportado+importado (limpo) | **FALHA** | max_local8 <= 3.0 | `{"max_local8": 18.3125, "p99": 19.0, "diagnostico_ss_igual": {"max_local8": 2.9375, "p99": 2.0}}` |
| A3t | Detalhe pequeno em textura (1024) | **PASSA** | <= 4.0 mm | `{"min_mm": 2.0}` |
| A3g | Detalhe pequeno geométrico (grade 5 mm, pos16+oct16, LOD0) | **FALHA** | <= 8.0 mm | `{"min_mm": 16.0}` |
| A4 | Round-trip + poses extremas + morph | **PASSA** | max_local8 <= 3.0, pesos <= 0.001 | `{"pior_max_local8": 0.5625, "desvio_pesos": 3.336725740155089e-08, "iguais": [true, true, true]}` |
| B1a | Silhueta independe da normal (mesma geometria) | **PASSA** | >= 0.999 | `{"min_iou": 1.0, "iou_redonda_vs_prateleira": 0.9657557260458084}` |
| B1b | Redondeza recuperada na geometria-prateleira (técnica escolhida) | **PASSA** | >= 0.95 | `{"R": 0.9780123177583171}` |
| B1c | Fração de platô na geometria-prateleira (técnica escolhida) | **PASSA** | <= 0.05 | `{"plato": 0.02892155198750806}` |
| B2 | Transferência sob pose extrema e skinning (p95) | **PASSA** | <= 10° | `{"pior_p95": 5.659738217046576}` |
| B3 | Sulco: suavizar sem apagar (técnica escolhida, G=0.01) | **FALHA** | Cg em [0.05,0.2], grad<= 0.05, vinco inalterado | `{"contraste_sulco_Cg": 0.08989389002081534, "grad_lum_max_linha_central": 0.15488800046176743, "vinco_profundidade": 0.0010988041758537292, "vinco_igual_ao_suave": true}` |
| B4-round | Toon sobre forma redonda (técnica escolhida, geometria round) | **FALHA** | ilhas<=1, serrilhado<=1.15, rachaduras=0, bytes<=8 | `{"ilhas": 6, "serrilhado": 1.053864168618267, "rachaduras": 0, "bytes_extra": 0, "diag_ilhas_>=4px": 2}` |
| B4-shelf | Toon sobre forma redonda (técnica escolhida, geometria shelf) | **FALHA** | ilhas<=1, serrilhado<=1.15, rachaduras=0, bytes<=8 | `{"ilhas": 4, "serrilhado": 1.0317848410757946, "rachaduras": 0, "bytes_extra": 0, "diag_ilhas_>=4px": 2}` |
| C1-smooth | Normal 'smooth' sobrevive a exportação+importação (oct16) e LOD1 | **PASSA** | p99<=0.1°, max<=0.5°, lum<=1/255, LOD1 p95<=5° | `{"oct16": {"p99_deg": 0.0026174823075056667, "max_deg": 0.0033752973352260207, "lum_max_err_255": 1.0, "grad_lum_max_desvio_255_px": 0.5}, "LOD1": {"p95_deg": 3.5185399055480957, "max_deg": 22.353832244873047}}` |
| C1-flat | Normal 'flat' sobrevive a exportação+importação (oct16) e LOD1 | **FALHA** | p99<=0.1°, max<=0.5°, lum<=1/255, LOD1 p95<=5° | `{"oct16": {"p99_deg": 0.002691291446536025, "max_deg": 0.003496017415124511, "lum_max_err_255": 11.0, "grad_lum_max_desvio_255_px": 5.5}, "LOD1": {"p95_deg": 6.3897905349731445, "max_deg": 13.030888557434082}}` |
| C1-transfer_sphere | Normal 'transfer_sphere' sobrevive a exportação+importação (oct16) e LOD1 | **PASSA** | p99<=0.1°, max<=0.5°, lum<=1/255, LOD1 p95<=5° | `{"oct16": {"p99_deg": 0.002621764131749595, "max_deg": 0.003317324071750193, "lum_max_err_255": 1.0, "grad_lum_max_desvio_255_px": 0.5}, "LOD1": {"p95_deg": 0.7789505124092102, "max_deg": 50.03010940551758}}` |
| C1-transfer_capsule | Normal 'transfer_capsule' sobrevive a exportação+importação (oct16) e LOD1 | **PASSA** | p99<=0.1°, max<=0.5°, lum<=1/255, LOD1 p95<=5° | `{"oct16": {"p99_deg": 0.002621862830590228, "max_deg": 0.003317324071750193, "lum_max_err_255": 1.0, "grad_lum_max_desvio_255_px": 0.5}, "LOD1": {"p95_deg": 0.9550904631614685, "max_deg": 10.348529815673828}}` |
| C1-region_sphere | Normal 'region_sphere' sobrevive a exportação+importação (oct16) e LOD1 | **FALHA** | p99<=0.1°, max<=0.5°, lum<=1/255, LOD1 p95<=5° | `{"oct16": {"p99_deg": 0.0026328027394397152, "max_deg": 0.003367189959693441, "lum_max_err_255": 1.0, "grad_lum_max_desvio_255_px": 0.5}, "LOD1": {"p95_deg": 5.9403910636901855, "max_deg": 27.53217124938965}}` |
| C2 | Verificação detecta normal perdida/degradada; zero falso positivo | **PASSA** | FP=0, rotação<=1°, fração<=1% | `{"falsos_positivos": 0, "min_rotacao": {"qualquer": 0.5, "vertice": 0.5, "render": null}, "min_fracao_perdida": {"qualquer": 0.001, "vertice": 0.001, "render": 0.005}}` |
| C3 | Checklist único executável em um comando, com veredito por item | **PASSA** | existe e roda | `{"comando": "python3 sim/run_all.py", "itens": 24}` |
