# RESULTADOS — sandbox_deformacao

Oficial: **true**  ·  Godot 4.7.2-stable (official)  ·  duração 5043 s
Critérios: `criterios_usados.json` (declarados antes da execução). Veredito pela letra.

## Pré-condição — detector
Válido: **true** · menor vinco detectado: 1.00 mm · média/p95 pegariam o de 2 mm: false

## Veredito por corpo de prova (variante principal)
| corpo | variante | alvo (°) | teto geom (°) | teto render (°) | veredito | 1ª falha |
|---|---|---|---|---|---|---|
| joelho | deform_helper_psd | 160 | 9.6 | -1.0 | **FALHA** | c0:janela_vertice@10.4° |
| cotovelo | deform_helper_psd | 150 | 28.5 | -1.0 | **FALHA** | c1:janela_vertice@29.2° |
| ombro_quadril | deform_helper_psd | 120 | 10.2 | -1.0 | **FALHA** | c1:janela_vertice@10.8° |
| antebraco_torcao | deform_torcao3_psd | 160 | 20.8 | -1.0 | **FALHA** | c2:janela_vertice@21.6° |
| tronco_massas | deform_helper_psd | 100 | 5.0 | -1.0 | **FALHA** | c1:janela_vertice@5.5° |

## Todas as variantes (exceto varredura)
| corpo | variante | verts | teto geom | teto render | vol reg [min,max] | diedro exc | janela vért mm | média mm | p95 mm | IoU min | normal jan ° | prof jan mm | torção ° | sulco | massa | 1ª falha |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| antebraco_torcao | deform_LBS | 458 | 5.6 | -1.0 | [0.847, 1.000] | 145.0 | 47.74 | 10.84 | 40.36 | 0.753 | 109.2 | 158.25 | 83.2 | 1.000 | 1.000 | c0:torcao@6.4° |
| antebraco_torcao | deform_psd_semTorcao | 458 | 12.8 | -1.0 | [0.894, 1.000] | 41.3 | 21.65 | 2.34 | 12.73 | 0.934 | 90.0 | 56.23 | 0.4 | 1.000 | 1.000 | c2:volume@13.6° |
| antebraco_torcao | deform_torcao1 | 458 | 20.8 | -1.0 | [0.357, 1.000] | 44.1 | 26.39 | 8.46 | 23.98 | 0.593 | 92.1 | 194.28 | 9.6 | 1.000 | 1.000 | c2:janela_vertice@21.6° |
| antebraco_torcao | deform_torcao3 | 458 | 20.8 | -1.0 | [0.861, 1.000] | 28.5 | 22.03 | 2.90 | 13.21 | 0.899 | 90.0 | 63.77 | 0.2 | 1.000 | 1.000 | c2:janela_vertice@21.6° |
| antebraco_torcao | deform_torcao3_psd | 458 | 20.8 | -1.0 | [0.994, 1.010] | 39.2 | 21.65 | 2.09 | 12.84 | 0.934 | 90.0 | 56.23 | 0.0 | 1.000 | 1.000 | c2:janela_vertice@21.6° |
| antebraco_torcao | deform_torcao5 | 458 | 20.8 | -1.0 | [0.948, 1.000] | 34.0 | 21.85 | 2.36 | 12.84 | 0.926 | 90.0 | 58.33 | 0.1 | 1.000 | 1.000 | c2:janela_vertice@21.6° |
| antebraco_torcao | esparsa_LBS | 86 | 4.8 | -1.0 | [0.716, 1.000] | 127.5 | 30.91 | 11.45 | 38.38 | 0.700 | 126.2 | 125.11 | 121.8 | 1.000 | 1.000 | c2:torcao@5.6° |
| cotovelo | deform_LBS | 578 | 6.0 | -1.0 | [0.783, 1.000] | 100.6 | 51.37 | 5.16 | 33.01 | 0.670 | 102.7 | 57.32 | 0.0 | 1.000 | 1.000 | c1:janela_vertice@6.7° |
| cotovelo | deform_helper | 578 | 24.0 | -1.0 | [0.536, 1.000] | 177.8 | 45.31 | 5.04 | 32.18 | 0.610 | 90.0 | 66.45 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@24.7° |
| cotovelo | deform_helper_psd | 578 | 28.5 | -1.0 | [0.819, 1.152] | 81.0 | 9.20 | 1.71 | 7.50 | 0.854 | 161.6 | 30.76 | 0.0 | 1.000 | 1.000 | c1:janela_vertice@29.2° |
| cotovelo | deform_psd_semHelper | 578 | 9.0 | -1.0 | [0.744, 1.399] | 160.6 | 35.35 | 2.59 | 14.50 | 0.821 | 157.6 | 62.58 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@9.7° |
| cotovelo | esparsa_LBS | 110 | 14.2 | -1.0 | [0.927, 1.000] | 131.1 | 36.23 | 5.18 | 46.04 | 0.669 | 104.1 | 77.80 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@15.0° |
| joelho | deform_LBS | 554 | 4.0 | -1.0 | [0.554, 1.000] | 100.6 | 78.49 | 11.96 | 52.01 | 0.486 | 95.6 | 146.58 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@4.8° |
| joelho | deform_helper | 554 | 15.2 | -1.0 | [0.353, 1.000] | 179.6 | 95.66 | 11.32 | 67.20 | 0.429 | 105.2 | 146.58 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@16.0° |
| joelho | deform_helper_psd | 554 | 9.6 | -1.0 | [0.665, 1.281] | 93.7 | 22.62 | 4.44 | 17.87 | 0.747 | 179.6 | 145.54 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@10.4° |
| joelho | deform_helper_psd_espacoErrado | 554 | 12.0 | -1.0 | [0.517, 1.029] | 180.0 | 77.32 | 9.12 | 43.70 | 0.606 | 147.5 | 159.59 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@12.8° |
| joelho | deform_psd_semHelper | 554 | 4.8 | -1.0 | [0.582, 1.936] | 174.5 | 85.71 | 6.43 | 31.03 | 0.695 | 165.3 | 147.62 | 0.0 | 1.000 | 1.000 | c2:janela_vertice@5.6° |
| joelho | eixo_10graus_full | 554 | 0.0 | -1.0 | [0.666, 1.276] | 93.0 | 43.98 | 7.02 | 24.46 | 0.736 | 179.8 | 242.47 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@3.2° |
| joelho | eixo_10graus_helper | 554 | 0.0 | -1.0 | [0.354, 1.000] | 174.0 | 96.43 | 14.56 | 71.76 | 0.433 | 107.9 | 294.10 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@3.2° |
| joelho | eixo_5graus_full | 554 | 3.2 | -1.0 | [0.665, 1.279] | 93.3 | 22.64 | 5.28 | 18.00 | 0.742 | 179.7 | 185.83 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@6.4° |
| joelho | eixo_5graus_helper | 554 | 3.2 | -1.0 | [0.354, 1.000] | 174.5 | 95.90 | 12.83 | 69.39 | 0.431 | 105.8 | 230.58 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@6.4° |
| joelho | esparsa_LBS | 110 | 9.6 | -1.0 | [0.839, 1.000] | 131.1 | 63.59 | 12.07 | 76.26 | 0.485 | 97.5 | 159.94 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@10.4° |
| joelho | iso_comMascara | 554 | 9.6 | -1.0 | [0.665, 1.280] | 99.3 | 22.62 | 4.50 | 18.11 | 1.000 | 0.0 | 0.00 | 0.0 | 1.000 | 1.000 | c0:janela_vertice@12.8° |
| joelho | iso_semMascara | 554 | 0.0 | -1.0 | [0.665, 1.280] | 99.3 | 22.62 | 4.64 | 18.11 | 1.000 | 0.0 | 0.00 | 0.0 | 1.000 | 1.000 | c0:isolamento@3.2° |
| joelho | pivo_axial_full | 554 | 6.4 | -1.0 | [0.661, 1.289] | 96.5 | 22.39 | 5.98 | 23.79 | 0.881 | 128.4 | 69.49 | 0.0 | 1.000 | 1.000 | c1:janela_vertice@9.6° |
| joelho | pivo_axial_helper | 554 | 6.4 | -1.0 | [0.339, 1.000] | 176.0 | 97.42 | 13.25 | 67.88 | 0.756 | 139.0 | 129.87 | 0.0 | 1.000 | 1.000 | c1:janela_vertice@9.6° |
| joelho | pivo_dentro_full | 554 | 6.4 | -1.0 | [0.664, 1.299] | 91.2 | 23.29 | 5.88 | 25.18 | 0.885 | 126.6 | 70.55 | 0.0 | 1.000 | 1.000 | c1:janela_vertice@9.6° |
| joelho | pivo_dentro_helper | 554 | 12.8 | -1.0 | [0.382, 1.009] | 179.0 | 95.52 | 15.34 | 65.85 | 0.690 | 119.3 | 129.34 | 0.0 | 1.000 | 1.000 | c2:janela_vertice@16.0° |
| joelho | pivo_fora_full | 554 | 12.8 | -1.0 | [0.666, 1.261] | 95.3 | 22.35 | 5.87 | 24.15 | 0.887 | 132.4 | 68.90 | 0.0 | 1.000 | 1.000 | c2:janela_vertice@16.0° |
| joelho | pivo_fora_helper | 554 | 12.8 | -1.0 | [0.325, 1.000] | 175.5 | 95.81 | 18.02 | 68.73 | 0.678 | 132.0 | 131.58 | 0.0 | 1.000 | 1.000 | c2:janela_vertice@16.0° |
| ombro_quadril | deform_LBS | 434 | 5.4 | -1.0 | [0.978, 1.000] | 106.0 | 61.07 | 9.36 | 45.96 | 0.835 | 154.7 | 169.44 | 28.5 | 1.000 | 1.000 | c0:janela_vertice@6.0° |
| ombro_quadril | deform_helper | 434 | 13.8 | -1.0 | [0.770, 1.000] | 179.1 | 33.53 | 5.00 | 24.45 | 0.772 | 162.4 | 58.83 | 0.0 | 1.000 | 1.000 | c1:janela_vertice@14.4° |
| ombro_quadril | deform_helper_psd | 434 | 10.2 | -1.0 | [0.995, 1.096] | 150.7 | 7.72 | 1.41 | 7.09 | 0.960 | 155.1 | 41.82 | 0.0 | 1.000 | 1.000 | c1:janela_vertice@10.8° |
| ombro_quadril | deform_helper_psdRBF | 434 | 9.0 | -1.0 | [0.965, 1.052] | 88.3 | 32.92 | 5.13 | 26.35 | 0.916 | 161.7 | 57.98 | 0.0 | 1.000 | 1.000 | c1:janela_vertice@9.6° |
| ombro_quadril | deform_helper_psd_espacoErrado | 434 | 11.4 | -1.0 | [0.903, 1.024] | 178.6 | 24.47 | 3.61 | 19.18 | 0.936 | 157.8 | 46.51 | 0.0 | 1.000 | 1.000 | c1:janela_vertice@12.0° |
| ombro_quadril | deform_psd_semHelper | 434 | 9.0 | -1.0 | [0.999, 1.229] | 178.5 | 25.28 | 3.14 | 17.10 | 0.883 | 146.9 | 169.44 | 28.5 | 1.000 | 1.000 | c0:janela_vertice@9.6° |
| ombro_quadril | esparsa_LBS | 86 | 12.0 | -1.0 | [0.939, 1.000] | 134.3 | 39.30 | 7.65 | 61.42 | 0.809 | 158.5 | 146.59 | 19.6 | 1.000 | 1.000 | c2:janela_vertice@12.6° |
| tronco_massas | deform_LBS | 1538 | 4.0 | -1.0 | [0.968, 1.000] | 154.9 | 58.61 | 11.29 | 36.21 | 0.861 | 133.2 | 194.45 | 18.8 | 1.000 | 0.040 | c1:janela_vertice@4.5° |
| tronco_massas | deform_LBS_pesoLargo | 1538 | 4.0 | -1.0 | [0.907, 1.000] | 53.2 | 56.74 | 12.25 | 35.42 | 0.862 | 157.7 | 194.45 | 18.8 | 0.973 | 0.001 | c1:janela_vertice@4.5° |
| tronco_massas | deform_helper | 1538 | 7.0 | -1.0 | [0.874, 1.000] | 177.9 | 51.94 | 6.29 | 39.44 | 0.854 | 133.2 | 148.04 | 0.0 | 0.994 | 0.029 | c1:janela_vertice@7.5° |
| tronco_massas | deform_helper_psd | 1538 | 5.0 | -1.0 | [0.998, 1.033] | 179.9 | 28.78 | 2.35 | 12.24 | 0.978 | 173.0 | 132.67 | 0.0 | 0.994 | 0.966 | c1:janela_vertice@5.5° |
| tronco_massas | deform_helper_psdRBF | 1538 | 5.0 | -1.0 | [0.993, 1.027] | 178.5 | 33.45 | 3.67 | 20.56 | 0.945 | 153.4 | 146.78 | 0.0 | 0.994 | 0.412 | c1:janela_vertice@5.5° |
| tronco_massas | deform_helper_psd_pesoLargo | 1538 | 5.0 | -1.0 | [0.996, 1.029] | 70.0 | 38.07 | 5.44 | 23.80 | 0.958 | 168.4 | 185.68 | 2.3 | 0.991 | 0.925 | c1:janela_vertice@5.5° |
| tronco_massas | deform_psd_semHelper | 1538 | 4.0 | -1.0 | [1.000, 1.053] | 180.0 | 47.75 | 5.42 | 27.57 | 0.933 | 154.9 | 194.45 | 18.8 | 1.000 | 0.000 | c2:janela_vertice@4.5° |
| tronco_massas | esparsa_LBS | 178 | 7.5 | -1.0 | [0.954, 1.000] | 89.8 | 36.57 | 8.67 | 35.95 | 0.842 | 133.8 | 265.31 | 18.8 | 1.000 | 0.001 | c0:massa@8.0° |
| tronco_massas | iso_comMascara | 1538 | 4.0 | -1.0 | [0.998, 1.033] | 178.7 | 28.87 | 2.42 | 12.24 | 1.000 | 0.0 | 0.00 | 0.0 | 0.979 | 0.971 | c1:janela_vertice@6.0° |
| tronco_massas | iso_semMascara | 1538 | 0.0 | -1.0 | [0.998, 1.033] | 178.7 | 28.87 | 2.54 | 12.24 | 1.000 | 0.0 | 0.00 | 0.0 | 0.979 | 0.971 | c0:isolamento@2.0° |
| tronco_massas | massas_helper_psd | 1894 | 5.0 | -1.0 | [0.998, 1.033] | 179.8 | 29.46 | 2.10 | 12.08 | 0.980 | 173.0 | 137.00 | 0.1 | 0.994 | 0.954 | c1:janela_vertice@5.5° |

## Densidade mínima (varredura de loops na zona de dobra)
| corpo | variante | verts | teto geom (°) | teto render (°) | IoU min | normal jan ° |
|---|---|---|---|---|---|---|
| cotovelo | n13_a12_LBS | 338 | 6.0 | -1.0 | 0.933 | 102.6 |
| cotovelo | n13_a12_full | 338 | 24.0 | -1.0 | 0.970 | 129.0 |
| cotovelo | n13_a24_LBS | 674 | 6.0 | -1.0 | 0.933 | 101.9 |
| cotovelo | n13_a24_full | 674 | 21.0 | -1.0 | 0.970 | 132.5 |
| cotovelo | n2_a12_LBS | 206 | 126.0 | -1.0 | 0.791 | 120.2 |
| cotovelo | n2_a12_full | 206 | 108.0 | -1.0 | 0.791 | 120.2 |
| cotovelo | n2_a24_LBS | 410 | 126.0 | -1.0 | 0.791 | 120.8 |
| cotovelo | n2_a24_full | 410 | 96.0 | -1.0 | 0.791 | 120.8 |
| cotovelo | n3_a12_LBS | 218 | 12.0 | -1.0 | 0.894 | 111.4 |
| cotovelo | n3_a12_full | 218 | 81.0 | -1.0 | 0.907 | 135.3 |
| cotovelo | n3_a24_LBS | 434 | 12.0 | -1.0 | 0.894 | 108.9 |
| cotovelo | n3_a24_full | 434 | 81.0 | -1.0 | 0.907 | 151.8 |
| cotovelo | n5_a12_LBS | 242 | 6.0 | -1.0 | 0.923 | 106.5 |
| cotovelo | n5_a12_full | 242 | 75.0 | -1.0 | 0.954 | 128.4 |
| cotovelo | n5_a24_LBS | 482 | 6.0 | -1.0 | 0.923 | 105.4 |
| cotovelo | n5_a24_full | 482 | 75.0 | -1.0 | 0.954 | 154.9 |
| cotovelo | n7_a12_LBS | 266 | 6.0 | -1.0 | 0.929 | 104.4 |
| cotovelo | n7_a12_full | 266 | 75.0 | -1.0 | 0.964 | 129.6 |
| cotovelo | n7_a24_LBS | 530 | 6.0 | -1.0 | 0.929 | 103.5 |
| cotovelo | n7_a24_full | 530 | 75.0 | -1.0 | 0.964 | 136.9 |
| cotovelo | n9_a12_LBS | 290 | 6.0 | -1.0 | 0.931 | 103.5 |
| cotovelo | n9_a12_full | 290 | 75.0 | -1.0 | 0.968 | 125.9 |
| cotovelo | n9_a24_LBS | 578 | 6.0 | -1.0 | 0.931 | 102.7 |
| cotovelo | n9_a24_full | 578 | 27.0 | -1.0 | 0.968 | 130.8 |
| joelho | n13_a12_LBS | 326 | 3.2 | -1.0 | 0.858 | 95.6 |
| joelho | n13_a12_full | 326 | 9.6 | -1.0 | 0.932 | 123.5 |
| joelho | n13_a24_LBS | 650 | 3.2 | -1.0 | 0.858 | 94.8 |
| joelho | n13_a24_full | 650 | 9.6 | -1.0 | 0.932 | 127.3 |
| joelho | n2_a12_LBS | 194 | 124.8 | -1.0 | 0.720 | 117.0 |
| joelho | n2_a12_full | 194 | 86.4 | -1.0 | 0.720 | 117.0 |
| joelho | n2_a24_LBS | 386 | 124.8 | -1.0 | 0.720 | 116.6 |
| joelho | n2_a24_full | 386 | 83.2 | -1.0 | 0.720 | 116.6 |
| joelho | n3_a12_LBS | 206 | 9.6 | -1.0 | 0.819 | 100.9 |
| joelho | n3_a12_full | 206 | 80.0 | -1.0 | 0.845 | 147.7 |
| joelho | n3_a24_LBS | 410 | 6.4 | -1.0 | 0.819 | 100.3 |
| joelho | n3_a24_full | 410 | 80.0 | -1.0 | 0.845 | 162.2 |
| joelho | n5_a12_LBS | 230 | 3.2 | -1.0 | 0.848 | 99.7 |
| joelho | n5_a12_full | 230 | 12.8 | -1.0 | 0.908 | 131.5 |
| joelho | n5_a24_LBS | 458 | 3.2 | -1.0 | 0.848 | 97.7 |
| joelho | n5_a24_full | 458 | 9.6 | -1.0 | 0.908 | 150.6 |
| joelho | n7_a12_LBS | 254 | 3.2 | -1.0 | 0.854 | 97.8 |
| joelho | n7_a12_full | 254 | 9.6 | -1.0 | 0.922 | 123.5 |
| joelho | n7_a24_LBS | 506 | 3.2 | -1.0 | 0.854 | 96.3 |
| joelho | n7_a24_full | 506 | 9.6 | -1.0 | 0.922 | 132.7 |
| joelho | n9_a12_LBS | 278 | 3.2 | -1.0 | 0.857 | 96.7 |
| joelho | n9_a12_full | 278 | 9.6 | -1.0 | 0.928 | 121.5 |
| joelho | n9_a24_LBS | 554 | 3.2 | -1.0 | 0.857 | 95.6 |
| joelho | n9_a24_full | 554 | 9.6 | -1.0 | 0.928 | 128.2 |

## Bind
Escolhido pela regra: **90°**. (modelo de tubo é simétrico: a análise mede só a distância de rotação ao bind, não a anatomia axila/topo do ombro)
- bind 0°: pior 111.57 mm · média 26.53 mm · 15°→1.30mm 30°→2.90mm 60°→8.34mm 90°→17.19mm 90°→17.19mm 110°→27.17mm 170°→111.57mm
- bind 45°: pior 34.64 mm · média 8.52 mm · 30°→2.90mm 15°→1.30mm 15°→1.30mm 45°→5.12mm 45°→5.12mm 65°→9.29mm 125°→34.64mm
- bind 90°: pior 13.42 mm · média 5.47 mm · 75°→11.83mm 60°→8.34mm 30°→2.90mm 0°→0.00mm 0°→0.00mm 20°→1.80mm 80°→13.42mm

## Isolamento de corretivos (região distante)
- joelho|iso_semMascara: deslocamento máx. da região distante = 1.8823 mm (limite 0.050)
- joelho|iso_comMascara: deslocamento máx. da região distante = 0.0000 mm (limite 0.050)
- tronco_massas|iso_semMascara: deslocamento máx. da região distante = 1.7738 mm (limite 0.050)
- tronco_massas|iso_comMascara: deslocamento máx. da região distante = 0.0000 mm (limite 0.050)

## Round-trip glTF
```
{
  "blend_shapes_importado": 2,
  "blend_shapes_original": 2,
  "delta_max_mm": 0.0,
  "delta_max_mm_conv_absoluta": 0.0,
  "delta_max_mm_conv_relativa": 0.0,
  "executado": true,
  "ossos_importado": 4,
  "ossos_original": 4,
  "passa": false,
  "peso_soma_err": 0.000030517578125,
  "pos_max_mm": 0.0,
  "sem_correspondencia": 554,
  "verts_importado": 554,
  "verts_original": 554
}
```

## Detalhe pequeno (lê? por σ × aresta × pixel)
| σ mm | aresta mm | pixel mm | ret. tess | ret. q16 | ret. q8 | px contraste | lê |
|---|---|---|---|---|---|---|---|
| 1.5 | 12.0 | 0.5 | 0.00 | 0.00 | 0.00 | 0 | NÃO |
| 1.5 | 12.0 | 1.0 | 0.00 | 0.00 | 0.00 | 0 | NÃO |
| 1.5 | 12.0 | 2.0 | 0.00 | 0.00 | 0.00 | 0 | NÃO |
| 1.5 | 12.0 | 4.0 | 0.00 | 0.00 | 0.00 | 0 | NÃO |
| 1.5 | 6.0 | 0.5 | 0.02 | 0.02 | 0.00 | 0 | NÃO |
| 1.5 | 6.0 | 1.0 | 0.02 | 0.02 | 0.00 | 0 | NÃO |
| 1.5 | 6.0 | 2.0 | 0.02 | 0.02 | 0.00 | 0 | NÃO |
| 1.5 | 6.0 | 4.0 | 0.02 | 0.02 | 0.00 | 0 | NÃO |
| 1.5 | 3.0 | 0.5 | 0.37 | 0.37 | 0.00 | 161 | NÃO |
| 1.5 | 3.0 | 1.0 | 0.37 | 0.37 | 0.00 | 41 | NÃO |
| 1.5 | 3.0 | 2.0 | 0.37 | 0.37 | 0.00 | 10 | NÃO |
| 1.5 | 3.0 | 4.0 | 0.37 | 0.37 | 0.00 | 3 | NÃO |
| 1.5 | 1.5 | 0.5 | 0.78 | 0.78 | 0.00 | 194 | sim |
| 1.5 | 1.5 | 1.0 | 0.78 | 0.78 | 0.00 | 51 | sim |
| 1.5 | 1.5 | 2.0 | 0.78 | 0.78 | 0.00 | 13 | sim |
| 1.5 | 1.5 | 4.0 | 0.78 | 0.78 | 0.00 | 3 | NÃO |
| 3.0 | 12.0 | 0.5 | 0.02 | 0.02 | 0.00 | 0 | NÃO |
| 3.0 | 12.0 | 1.0 | 0.02 | 0.02 | 0.00 | 0 | NÃO |
| 3.0 | 12.0 | 2.0 | 0.02 | 0.02 | 0.00 | 0 | NÃO |
| 3.0 | 12.0 | 4.0 | 0.02 | 0.02 | 0.00 | 0 | NÃO |
| 3.0 | 6.0 | 0.5 | 0.37 | 0.37 | 0.00 | 0 | NÃO |
| 3.0 | 6.0 | 1.0 | 0.37 | 0.37 | 0.00 | 0 | NÃO |
| 3.0 | 6.0 | 2.0 | 0.37 | 0.37 | 0.00 | 0 | NÃO |
| 3.0 | 6.0 | 4.0 | 0.37 | 0.37 | 0.00 | 0 | NÃO |
| 3.0 | 3.0 | 0.5 | 0.78 | 0.78 | 0.00 | 478 | sim |
| 3.0 | 3.0 | 1.0 | 0.78 | 0.78 | 0.00 | 119 | sim |
| 3.0 | 3.0 | 2.0 | 0.78 | 0.78 | 0.00 | 30 | sim |
| 3.0 | 3.0 | 4.0 | 0.78 | 0.78 | 0.00 | 8 | NÃO |
| 3.0 | 1.5 | 0.5 | 0.94 | 0.93 | 0.00 | 498 | sim |
| 3.0 | 1.5 | 1.0 | 0.94 | 0.93 | 0.00 | 127 | sim |
| 3.0 | 1.5 | 2.0 | 0.94 | 0.93 | 0.00 | 29 | sim |
| 3.0 | 1.5 | 4.0 | 0.94 | 0.93 | 0.00 | 9 | sim |
| 6.0 | 12.0 | 0.5 | 0.37 | 0.37 | 0.00 | 0 | NÃO |
| 6.0 | 12.0 | 1.0 | 0.37 | 0.37 | 0.00 | 0 | NÃO |
| 6.0 | 12.0 | 2.0 | 0.37 | 0.37 | 0.00 | 0 | NÃO |
| 6.0 | 12.0 | 4.0 | 0.37 | 0.37 | 0.00 | 0 | NÃO |
| 6.0 | 6.0 | 0.5 | 0.78 | 0.78 | 0.00 | 711 | sim |
| 6.0 | 6.0 | 1.0 | 0.78 | 0.78 | 0.00 | 179 | sim |
| 6.0 | 6.0 | 2.0 | 0.78 | 0.78 | 0.00 | 44 | sim |
| 6.0 | 6.0 | 4.0 | 0.78 | 0.78 | 0.00 | 11 | sim |
| 6.0 | 3.0 | 0.5 | 0.94 | 0.93 | 0.00 | 1103 | sim |
| 6.0 | 3.0 | 1.0 | 0.94 | 0.93 | 0.00 | 276 | sim |
| 6.0 | 3.0 | 2.0 | 0.94 | 0.93 | 0.00 | 68 | sim |
| 6.0 | 3.0 | 4.0 | 0.94 | 0.93 | 0.00 | 18 | sim |
| 6.0 | 1.5 | 0.5 | 0.98 | 0.98 | 0.00 | 1159 | sim |
| 6.0 | 1.5 | 1.0 | 0.98 | 0.98 | 0.00 | 285 | sim |
| 6.0 | 1.5 | 2.0 | 0.98 | 0.98 | 0.00 | 76 | sim |
| 6.0 | 1.5 | 4.0 | 0.98 | 0.98 | 0.00 | 19 | sim |

LOD automático (ImporterMesh.generate_lods): ver `detalhe_lod.csv`.

## Legibilidade de partes
| gap mão mm | braço x mm | mão visível | mão borda legível | mão lê | braço visível | braço lê |
|---|---|---|---|---|---|---|
| -20 | 100 | 1.00 | 1.00 | sim | 0.40 | NÃO |
| -20 | 160 | 1.00 | 1.00 | sim | 0.89 | sim |
| -20 | 220 | 1.00 | 1.00 | sim | 1.00 | sim |
| 0 | 100 | 1.00 | 1.00 | sim | 0.40 | NÃO |
| 0 | 160 | 1.00 | 1.00 | sim | 0.89 | sim |
| 0 | 220 | 1.00 | 1.00 | sim | 1.00 | sim |
| 5 | 100 | 1.00 | 1.00 | sim | 0.40 | NÃO |
| 5 | 160 | 1.00 | 1.00 | sim | 0.89 | sim |
| 5 | 220 | 1.00 | 1.00 | sim | 1.00 | sim |
| 20 | 100 | 1.00 | 1.00 | sim | 0.40 | NÃO |
| 20 | 160 | 1.00 | 1.00 | sim | 0.89 | sim |
| 20 | 220 | 1.00 | 1.00 | sim | 1.00 | sim |