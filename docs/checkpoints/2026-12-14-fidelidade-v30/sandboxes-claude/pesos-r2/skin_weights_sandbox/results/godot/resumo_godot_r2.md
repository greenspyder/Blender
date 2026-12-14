# Resumo rodada 2 — execução Godot 4.7.2-stable (official)

## D diagnóstico — recomendado: nenhuma
- loA euclidiano: FALHA, precisão 0.533, FP em verdade 84
- loA pose_ref: FALHA, precisão 0.727, FP em verdade 36
- loA visibilidade: FALHA, precisão 0.750, FP em verdade 32
- hiA euclidiano: FALHA, precisão 0.527, FP em verdade 522
- hiA pose_ref: FALHA, precisão 0.744, FP em verdade 200
- hiA visibilidade: FALHA, precisão 0.705, FP em verdade 248

## T transferência — recomendado: nenhum; passam: []
- projecao: pior deformação 6.682 cm, pior costura 2.725 cm, pior erro de peso médio 0.0364
- projecao_mg: pior deformação 6.683 cm, pior costura 2.725 cm, pior erro de peso médio 0.0359
- projecao_regiao: pior deformação 0.762 cm, pior costura 0.702 cm, pior erro de peso médio 0.0214
- projecao_regiao_mg: pior deformação 0.597 cm, pior costura 0.586 cm, pior erro de peso médio 0.0182
- robusta: pior deformação 2.725 cm, pior costura 2.725 cm, pior erro de peso médio 0.0244
- robusta_mg: pior deformação 2.725 cm, pior costura 2.725 cm, pior erro de peso médio 0.0239
- consistente: pior deformação 1.593 cm, pior costura 0.702 cm, pior erro de peso médio 0.0214
- consistente_mg: pior deformação 1.601 cm, pior costura 0.586 cm, pior erro de peso médio 0.0182
- robusta_consistente: pior deformação 0.762 cm, pior costura 0.702 cm, pior erro de peso médio 0.0214
- robusta_consistente_mg: pior deformação 0.597 cm, pior costura 0.586 cm, pior erro de peso médio 0.0182

## R regressão: PASSA ({ "E3": { "recomendado": "max3_min0.01" }, "E5": { "recomendado": "T2_linear", "passam_150": ["T2_linear", "T3_linear"] }, "passa": true })

## C6 corrida 60 s: PASSA (ticks 3600/3600, NaN 0, erro máx 0.3789 cm, marcados 32 ≤ 32, parede 104.7 s)
