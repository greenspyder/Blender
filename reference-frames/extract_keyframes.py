#!/usr/bin/env python3
"""Extrai os frames-chave de V1-V28 (momentos medidos no spec) em PNG nativo.
Uso: python3 extract_keyframes.py
V19-V22: conjunto representativo básico (análise do spec concluída; frames a refinar para os momentos medidos). V23-V25: momentos medidos (§2.23–§2.25)."""
import os
import subprocess
import sys

BASE = os.path.expanduser("~/workspace/user/media_library/video")
OUT = os.path.expanduser("~/workspace/rose-1.4.10/phase-2-2/reference-frames")

# (video, arquivo, tempo_s, slug)
FRAMES = [
    # V01 — 49/49887cf4… (136,94 s, 546x720 @ 60)
    ("v01", "49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4", 9.2, "09-2s_corte-frontal-traseira"),
    ("v01", "49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4", 17.0, "17s_r1-ciclo-traseiro-meio"),
    ("v01", "49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4", 50.0, "50s_r2-insercao-profunda-meio"),
    ("v01", "49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4", 58.2, "58-2s_fade-t5-out"),
    ("v01", "49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4", 59.9, "59-9s_fade-t5-in-abraco-frontal"),
    ("v01", "49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4", 94.0, "94s_e1-mamilo-coracao-i-love"),
    ("v01", "49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4", 107.6, "107-6s_fade-t6-preto"),
    ("v01", "49/49887cf45c8ef4008f5e19f7881938a4e79c25bafc367d2888bf6508caf98145.mp4", 109.2, "109-2s_close-reclinado-pos-fade"),
    # V02 — 77/774866cc… (28,82 s, 868x720 @ 30)
    ("v02", "77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4", 0.0, "00s_inicio-filete-fluido-suor"),
    ("v02", "77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4", 2.0, "02s_mao-agarra-encosto"),
    ("v02", "77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4", 8.0, "08s_pegada-encosto"),
    ("v02", "77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4", 13.0, "13s_boca-abre-mais"),
    ("v02", "77/774866cc4fae9580da945c58bb6b8ec251ebb758709fc59103c3779a3b6f3577.mp4", 22.0, "22s_olhos-abrem"),
    # V03 — c0/c0f9e693… (93,59 s, 720x720 @ 30)
    ("v03", "c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4", 7.0, "07s_corte-o1-o1b"),
    ("v03", "c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4", 18.0, "18s_corte-b1-close-tronco"),
    ("v03", "c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4", 37.0, "37s_filetes-saliva-comecam"),
    ("v03", "c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4", 61.1, "61-1s_corte-b3-close-tronco"),
    ("v03", "c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4", 74.8, "74-8s_p1-primeiro-pulso-jato"),
    ("v03", "c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4", 76.67, "76-67s_p2-segundo-pulso-jato"),
    ("v03", "c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4", 79.03, "79-03s_p3-terceiro-pulso-jato"),
    ("v03", "c0/c0f9e693a16ce4f53f71ebc9983fe37bd33760404ab478ff8eb3653b048dcb62.mp4", 80.8, "80-8s_p4-quarto-pulso-jato"),
    # V04 — 9d/9ded1a3e… (27,40 s, 800x590 @ 20)
    ("v04", "9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4", 1.0, "01s_e1-inicio-maos-quadril"),
    ("v04", "9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4", 16.0, "16s_fase-final-olhos-semicerrados"),
    ("v04", "9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4", 20.05, "20-05s_flash-branco"),
    ("v04", "9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4", 20.5, "20-5s_fluido-no-contato"),
    ("v04", "9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4", 22.95, "22-95s_retirada-completa-peca"),
    ("v04", "9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4", 23.8, "23-8s_peca-retirada-maos-saem"),
    ("v04", "9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4", 24.5, "24-5s_poca-no-lencol"),
    ("v04", "9d/9ded1a3eaf75ed1b656bd3530f2de8a6834d9b1d3dd75969ffde9e0d0f9b8381.mp4", 27.15, "27-15s_fade-escurecendo"),
    # V05 — e6/e62c0179… (100,31 s, 2200x2200 @ 30)
    ("v05", "e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4", 1.5, "01-5s_r0-insert-regua-40porcento"),
    ("v05", "e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4", 18.7, "18-7s_fluido-aparece-primeira-vez"),
    ("v05", "e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4", 30.0, "30s_r1-insert-regua-65porcento"),
    ("v05", "e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4", 33.0, "33s_coracoes-rosa-cabeca"),
    ("v05", "e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4", 65.5, "65-5s_r2-insert-regua-100porcento"),
    ("v05", "e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4", 78.0, "78s_fundo-muda-rosa-magenta"),
    ("v05", "e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4", 84.0, "84s_nadegas-limpas-inicio"),
    ("v05", "e6/e62c0179b3ee47633f89db006b79a996f7eb5691be89e5268e774aeb86b5aed4.mp4", 87.6, "87-6s_fluido-volta-abrupto"),
    # V06 — 69/69fe9da0… (457,54 s, 360x360 @ 50)
    ("v06", "69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4", 14.17, "14-17s_close-rosto-surpresa"),
    ("v06", "69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4", 154.7, "154-7s_fade-a-para-b"),
    ("v06", "69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4", 208.1, "208-1s_onset-fluido-b2"),
    ("v06", "69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4", 225.0, "225s_tela-dividida-b3"),
    ("v06", "69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4", 272.0, "272s_onset-fluido-c1"),
    ("v06", "69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4", 358.6, "358-6s_onset-fluido-d2"),
    ("v06", "69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4", 387.5, "387-5s_onset-fluido-d4"),
    ("v06", "69/69fe9da0c6d11855bd77ae2b1dc9bb9a574c230282d5c94bc4962dc1b78c628f.mp4", 440.2, "440-2s_onset-fluido-facial-e2"),
    # V07 — 23/23f83cc6… (66,90 s, 720x720 @ 30)
    ("v07", "23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4", 0.0, "00s_abertura-sob-a-mesa"),
    ("v07", "23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4", 6.0, "06s_aproximacao-profunda"),
    ("v07", "23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4", 13.0, "13s_entrada-da-mao-segura-haste"),
    ("v07", "23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4", 24.0, "24s_close-tronco-1"),
    ("v07", "23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4", 53.2, "53-2s_batida-pre-climax"),
    ("v07", "23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4", 55.07, "55-07s_primeiro-quadro-fluido"),
    ("v07", "23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4", 61.0, "61s_abertura-ampla-boca"),
    ("v07", "23/23f83cc6cee0d46e42bef4c3eb5d5b558bdca6ec5c6661074dd5715ff519f242.mp4", 66.83, "66-83s_ultimo-quadro"),
    # V08 — 25/255c1051… (52,50 s, 732x720 @ 24)
    ("v08", "25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4", 6.92, "06-92s_dissolve-celular-traseira-espelho"),
    ("v08", "25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4", 18.25, "18-25s_tapa-1-contato"),
    ("v08", "25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4", 19.0, "19s_impacto-tapa-1-blur-coracoes"),
    ("v08", "25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4", 19.04, "19-04s_marca-mao-vermelha"),
    ("v08", "25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4", 19.71, "19-71s_tapa-2-contato"),
    ("v08", "25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4", 33.75, "33-75s_flash-branco"),
    ("v08", "25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4", 41.67, "41-67s_inicio-fluido-gota-fenda"),
    ("v08", "25/255c1051f8b85108350b266733f1db6d36dbf8f6cddae8450749141e88744ba4.mp4", 43.17, "43-17s_rosto-estado-g-boca-aberta"),
    # V09 — c8/c88ef4af… (49,70 s, 720x720 @ 25)
    ("v09", "c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4", 0.0, "00s_perfil-dedo-levantado"),
    ("v09", "c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4", 9.4, "09-4s_flash-preto"),
    ("v09", "c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4", 18.0, "18s_cabeca-recuada-saliva"),
    ("v09", "c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4", 30.0, "30s_batida-pre-climax"),
    ("v09", "c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4", 34.08, "34-08s_primeiro-quadro-fluido"),
    ("v09", "c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4", 38.0, "38s_dissolve-perfil-frontal"),
    ("v09", "c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4", 39.0, "39s_close-frontal"),
    ("v09", "c8/c88ef4afce3b7f6903172117039f3a01ca7a60f3cfc4b32a9771d4203bbd8777.mp4", 49.0, "49s_reinicio-loop"),
    # V10 — e7/e718d4de… (128,73 s, 1280x720 @ 24)
    ("v10", "e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4", 1.5, "01-5s_cartao-hey-hurry-up"),
    ("v10", "e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4", 7.0, "07s_entrada-da-peca"),
    ("v10", "e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4", 45.83, "45-83s_flash-brilho-mudanca-tamanho"),
    ("v10", "e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4", 52.08, "52-08s_blink-preto"),
    ("v10", "e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4", 78.0, "78s_lagrima-aparece"),
    ("v10", "e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4", 96.42, "96-42s_flash-branco-transicao-fluido"),
    ("v10", "e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4", 96.92, "96-92s_primeiro-quadro-fluido"),
    ("v10", "e7/e718d4de75c400393b3f88de6d984e5e331f1c4a28b00043c12bd7b440281aa1.mp4", 106.0, "106s_loop-pos-fluido-escuro"),
    # V11 — bc/bc45a88b… (41,62 s, 518x720 @ 60)
    ("v11", "bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4", 0.58, "00-58s_desabotoar-primeiro-tempo"),
    ("v11", "bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4", 1.3, "01-3s_desabotoar-segundo-tempo"),
    ("v11", "bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4", 4.3, "04-3s_sutia-sai"),
    ("v11", "bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4", 6.0, "06s_peca-entra"),
    ("v11", "bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4", 12.4, "12-4s_titjob-com-maos"),
    ("v11", "bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4", 27.8, "27-8s_flash-branco-1"),
    ("v11", "bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4", 28.5, "28-5s_inicio-fluido"),
    ("v11", "bc/bc45a88b68d177c2d90cceb7bb249d7d68d17267762e34427feb6d7ed0712183.mp4", 31.75, "31-75s_saida-por-corte"),
    # V12 — 7f/7ffa81e4… (3,99 s, 1080x1424 @ 30)
    ("v12", "7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4", 0.0, "00s_onesie-fechado"),
    ("v12", "7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4", 0.33, "00-33s_primeira-pele-visivel"),
    ("v12", "7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4", 0.67, "00-67s_descida-rapida-cursor"),
    ("v12", "7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4", 1.0, "01s_cursor-chega-embaixo"),
    ("v12", "7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4", 1.5, "01-5s_pop-seios-saltam"),
    ("v12", "7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4", 1.6, "01-6s_squash-seios-comprimem"),
    ("v12", "7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4", 1.67, "01-67s_snap-rosto-olhos-abrem"),
    ("v12", "7f/7ffa81e48956a0bc6dd1ea37661679f82e33304e524948229134c985de72cbed.mp4", 1.83, "01-83s_maxima-abertura"),
    # V13 — da/dae4cade… (23,85 s, 720x1028 @ 30)
    ("v13", "da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4", 0.0, "00s_peca-engajada-simbolo-rosa"),
    ("v13", "da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4", 10.0, "10s_trecho-vigoroso-inicio"),
    ("v13", "da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4", 18.0, "18s_haste-curta-simbolo-cresce"),
    ("v13", "da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4", 20.0, "20s_haste-retirada-longa-limpa"),
    ("v13", "da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4", 20.5, "20-5s_onset-fluido-filetes-haste"),
    ("v13", "da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4", 22.0, "22s_filetes-ramificados-simbolo-maior"),
    ("v13", "da/dae4cadec37465dd5976b785249c5e3c2659f8b612a9e1d60fb88263e229a23d.mp4", 23.85, "23-85s_fim-parado-filetes-simbolo"),
    # V14 — 32/32e249d9… (42,19 s, 1920x1080 @ 60)
    ("v14", "32/32e249d9af3b0af8847dc42a0e73f05991355393df3f1a9512274ea60579b872.mp4", 0.0, "00s_inicio-estado-estacionario"),
    ("v14", "32/32e249d9af3b0af8847dc42a0e73f05991355393df3f1a9512274ea60579b872.mp4", 20.0, "20s_meio-do-clipe"),
    ("v14", "32/32e249d9af3b0af8847dc42a0e73f05991355393df3f1a9512274ea60579b872.mp4", 42.0, "42s_fim-do-clipe"),
    ("v14", "32/32e249d9af3b0af8847dc42a0e73f05991355393df3f1a9512274ea60579b872.mp4", 42.19, "42-19s_ultimo-quadro-loop"),
    # V15 — a9/a9d06e11… (57,68 s, 1280x720 @ 30)
    ("v15", "a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4", 2.0, "02s_olhar-para-tras-frontal"),
    ("v15", "a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4", 10.0, "10s_de-costas-nuca"),
    ("v15", "a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4", 20.0, "20s_olhar-para-tras-inicio"),
    ("v15", "a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4", 40.0, "40s_olhar-para-tras-inicio"),
    ("v15", "a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4", 52.0, "52s_onset-fluido"),
    ("v15", "a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4", 55.0, "55s_olhar-final-fluido"),
    ("v15", "a9/a9d06e11cf7b0ba4a9443e1c2787530f792c2cf7ff1b20dfb8bb7c45c915c37d.mp4", 57.68, "57-68s_fim-olhando-para-tras"),
    # V16 — f2/f22f815f… (6,95 s, 360x640 @ 60)
    ("v16", "f2/f22f815fe134305d8c140cd3bfb22a0d6260da4d16986775b365cb45cd323d74.mp4", 0.0, "00s_janela-raio-x-sentada-ereta"),
    ("v16", "f2/f22f815fe134305d8c140cd3bfb22a0d6260da4d16986775b365cb45cd323d74.mp4", 1.75, "01-75s_recline-inicio"),
    ("v16", "f2/f22f815fe134305d8c140cd3bfb22a0d6260da4d16986775b365cb45cd323d74.mp4", 2.0, "02s_recline-meio"),
    ("v16", "f2/f22f815fe134305d8c140cd3bfb22a0d6260da4d16986775b365cb45cd323d74.mp4", 2.5, "02-5s_recline-fim-deitada"),
    ("v16", "f2/f22f815fe134305d8c140cd3bfb22a0d6260da4d16986775b365cb45cd323d74.mp4", 5.0, "05s_olhos-abertos-boca-aberta"),
    ("v16", "f2/f22f815fe134305d8c140cd3bfb22a0d6260da4d16986775b365cb45cd323d74.mp4", 6.95, "06-95s_fim-deitada-engajada"),
    # V17 — ab/ab4ac452… (7,02 s, 360x640 @ 60)
    ("v17", "ab/ab4ac45288cbdcaedd2d21541602aa9e186905dd72b1ca32d15adcce8e1a146b.mp4", 0.0, "00s_vaivem-rapido-3hz-inicio"),
    ("v17", "ab/ab4ac45288cbdcaedd2d21541602aa9e186905dd72b1ca32d15adcce8e1a146b.mp4", 2.5, "02-5s_janela-raio-x-ausente"),
    ("v17", "ab/ab4ac45288cbdcaedd2d21541602aa9e186905dd72b1ca32d15adcce8e1a146b.mp4", 3.25, "03-25s_janela-raio-x-surgindo"),
    ("v17", "ab/ab4ac45288cbdcaedd2d21541602aa9e186905dd72b1ca32d15adcce8e1a146b.mp4", 3.75, "03-75s_janela-raio-x-presente"),
    ("v17", "ab/ab4ac45288cbdcaedd2d21541602aa9e186905dd72b1ca32d15adcce8e1a146b.mp4", 5.0, "05s_sorriso-janela-presente"),
    ("v17", "ab/ab4ac45288cbdcaedd2d21541602aa9e186905dd72b1ca32d15adcce8e1a146b.mp4", 6.75, "06-75s_olhos-abertos-fim"),
    ("v17", "ab/ab4ac45288cbdcaedd2d21541602aa9e186905dd72b1ca32d15adcce8e1a146b.mp4", 7.02, "07-02s_fim-com-janela"),
    # V18 — c5/c59fa3e4… (6,97 s, 640x438 @ 30)
    ("v18", "c5/c59fa3e49cabe2855c5a87000c986512fd55cf9cc5f2a64e55f12f4e982c039b.mp4", 0.0, "00s_janela-raio-x-oval-de-quatro"),
    ("v18", "c5/c59fa3e49cabe2855c5a87000c986512fd55cf9cc5f2a64e55f12f4e982c039b.mp4", 1.0, "01s_olhos-meio-abertos"),
    ("v18", "c5/c59fa3e49cabe2855c5a87000c986512fd55cf9cc5f2a64e55f12f4e982c039b.mp4", 2.0, "02s_meio-sem-fluido"),
    ("v18", "c5/c59fa3e49cabe2855c5a87000c986512fd55cf9cc5f2a64e55f12f4e982c039b.mp4", 4.0, "04s_sem-fluido-ciclo-estavel"),
    ("v18", "c5/c59fa3e49cabe2855c5a87000c986512fd55cf9cc5f2a64e55f12f4e982c039b.mp4", 6.5, "06-5s_olhos-fechados-rubor-forte"),
    ("v18", "c5/c59fa3e49cabe2855c5a87000c986512fd55cf9cc5f2a64e55f12f4e982c039b.mp4", 6.97, "06-97s_fim-engajada-janela"),
    # V19 — 82/822b637c… (6,89 s, 640x362 @ 60) — conjunto representativo; spec §2.19 pendente
    ("v19", "82/822b637c237706bf2bd1d3068917ba193d85eae1cea85b858b944e799eca5be4.mp4", 0.5, "00-5s_inicio-representativo"),
    ("v19", "82/822b637c237706bf2bd1d3068917ba193d85eae1cea85b858b944e799eca5be4.mp4", 1.75, "01-75s_representativo"),
    ("v19", "82/822b637c237706bf2bd1d3068917ba193d85eae1cea85b858b944e799eca5be4.mp4", 3.45, "03-45s_meio-representativo"),
    ("v19", "82/822b637c237706bf2bd1d3068917ba193d85eae1cea85b858b944e799eca5be4.mp4", 5.2, "05-2s_representativo"),
    ("v19", "82/822b637c237706bf2bd1d3068917ba193d85eae1cea85b858b944e799eca5be4.mp4", 6.5, "06-5s_fim-representativo"),
    # V20 — d8/d8854c0d… (6,92 s, 640x362 @ 60) — conjunto representativo; spec §2.20 pendente
    ("v20", "d8/d8854c0de73461b6733749cea27d24cd9f45d90728242af6b84c97f37641c9b3.mp4", 0.5, "00-5s_inicio-representativo"),
    ("v20", "d8/d8854c0de73461b6733749cea27d24cd9f45d90728242af6b84c97f37641c9b3.mp4", 1.75, "01-75s_representativo"),
    ("v20", "d8/d8854c0de73461b6733749cea27d24cd9f45d90728242af6b84c97f37641c9b3.mp4", 3.45, "03-45s_meio-representativo"),
    ("v20", "d8/d8854c0de73461b6733749cea27d24cd9f45d90728242af6b84c97f37641c9b3.mp4", 5.2, "05-2s_representativo"),
    ("v20", "d8/d8854c0de73461b6733749cea27d24cd9f45d90728242af6b84c97f37641c9b3.mp4", 6.5, "06-5s_fim-representativo"),
    # V21 — a5/a55bebcc… (6,88 s, 640x362 @ 60) — conjunto representativo; spec §2.21 pendente
    ("v21", "a5/a55bebcc26beef9d3096c0683774c6a2f653163176e6f562300b26ed9045c8d6.mp4", 0.5, "00-5s_inicio-representativo"),
    ("v21", "a5/a55bebcc26beef9d3096c0683774c6a2f653163176e6f562300b26ed9045c8d6.mp4", 1.75, "01-75s_representativo"),
    ("v21", "a5/a55bebcc26beef9d3096c0683774c6a2f653163176e6f562300b26ed9045c8d6.mp4", 3.45, "03-45s_meio-representativo"),
    ("v21", "a5/a55bebcc26beef9d3096c0683774c6a2f653163176e6f562300b26ed9045c8d6.mp4", 5.2, "05-2s_representativo"),
    ("v21", "a5/a55bebcc26beef9d3096c0683774c6a2f653163176e6f562300b26ed9045c8d6.mp4", 6.5, "06-5s_fim-representativo"),
    # V22 — 7f/7fa6cd85… (6,93 s, 640x362 @ 60) — conjunto representativo; spec §2.22 pendente
    ("v22", "7f/7fa6cd858f7932d28a64b64f8a56396aded324888de411e5e159647b08360629.mp4", 0.5, "00-5s_inicio-representativo"),
    ("v22", "7f/7fa6cd858f7932d28a64b64f8a56396aded324888de411e5e159647b08360629.mp4", 1.75, "01-75s_representativo"),
    ("v22", "7f/7fa6cd858f7932d28a64b64f8a56396aded324888de411e5e159647b08360629.mp4", 3.45, "03-45s_meio-representativo"),
    ("v22", "7f/7fa6cd858f7932d28a64b64f8a56396aded324888de411e5e159647b08360629.mp4", 5.2, "05-2s_representativo"),
    ("v22", "7f/7fa6cd858f7932d28a64b64f8a56396aded324888de411e5e159647b08360629.mp4", 6.5, "06-5s_fim-representativo"),
    # V23 — d7/d760879a… (6,96 s, 640x362 @ 24) — conjunto representativo; spec §2.23 pendente
    ("v23", "d7/d760879a9c28a52227b8dc95f10659ac1dab0f0d0e63440148324ee2fab532cd.mp4", 0.0, "00s_inicio-olhos-abertos"),
    ("v23", "d7/d760879a9c28a52227b8dc95f10659ac1dab0f0d0e63440148324ee2fab532cd.mp4", 0.33, "00-33s_olhos-abertos"),
    ("v23", "d7/d760879a9c28a52227b8dc95f10659ac1dab0f0d0e63440148324ee2fab532cd.mp4", 0.63, "00-63s_olhos-abertos"),
    ("v23", "d7/d760879a9c28a52227b8dc95f10659ac1dab0f0d0e63440148324ee2fab532cd.mp4", 0.92, "00-92s_olhos-fechados-sorriso"),
    ("v23", "d7/d760879a9c28a52227b8dc95f10659ac1dab0f0d0e63440148324ee2fab532cd.mp4", 1.25, "01-25s_loop-olhos-fechados"),
    # V24 — 93/93a0c5cd… (6,77 s, 640x360 @ 30) — conjunto representativo; spec §2.24 pendente
    ("v24", "93/93a0c5cd9d5f694535405e73fde6a33e0fe46b5f9c694e57c294533cb3b7e884.mp4", 0.5, "00-5s_bochecha-cheia-funda"),
    ("v24", "93/93a0c5cd9d5f694535405e73fde6a33e0fe46b5f9c694e57c294533cb3b7e884.mp4", 1.0, "01s_bochecha-cheia-funda"),
    ("v24", "93/93a0c5cd9d5f694535405e73fde6a33e0fe46b5f9c694e57c294533cb3b7e884.mp4", 1.5, "01-5s_bochecha-afundada-recuada"),
    ("v24", "93/93a0c5cd9d5f694535405e73fde6a33e0fe46b5f9c694e57c294533cb3b7e884.mp4", 4.07, "04-07s_bochecha-afundada-recuada"),
    ("v24", "93/93a0c5cd9d5f694535405e73fde6a33e0fe46b5f9c694e57c294533cb3b7e884.mp4", 6.13, "06-13s_bochecha-cheia-funda"),
    # V25 — 81/81209057… (6,83 s, 640x362 @ 24) — conjunto representativo; spec §2.25 pendente
    ("v25", "81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4", 4.17, "04-17s_abertura-fenda"),
    ("v25", "81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4", 4.58, "04-58s_abertura-oval"),
    ("v25", "81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4", 5.0, "05s_abertura-glande"),
    ("v25", "81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4", 5.42, "05-42s_abertura-haste"),
    ("v25", "81/81209057e077068ae3efc141d7a7d7fcad4a9838c7549b1e1840678c2fc602c7.mp4", 5.83, "05-83s_plano-aberto-peca-engajada"),
    # V26 — 63/63a5bad3… (6,92 s, 640x360 @ 24) — momentos medidos §2.26
    ("v26", "63/63a5bad3fe1853cb265c3c2f106d49f5ed8dd93d0e8ca2272b35d6b9c167f558.mp4", 0.04, "00s_inicio"),
    ("v26", "63/63a5bad3fe1853cb265c3c2f106d49f5ed8dd93d0e8ca2272b35d6b9c167f558.mp4", 1.88, "01-88s_ciclo-desacelerando"),
    ("v26", "63/63a5bad3fe1853cb265c3c2f106d49f5ed8dd93d0e8ca2272b35d6b9c167f558.mp4", 4.0, "04s_cabeca-para-antes-fluido"),
    ("v26", "63/63a5bad3fe1853cb265c3c2f106d49f5ed8dd93d0e8ca2272b35d6b9c167f558.mp4", 5.42, "05-42s_filete-fino"),
    ("v26", "63/63a5bad3fe1853cb265c3c2f106d49f5ed8dd93d0e8ca2272b35d6b9c167f558.mp4", 6.67, "06-67s_jorro-grosso"),
    # V27 — b7/b7a7b188… (6,75 s, 640x360 @ 24) — momentos medidos §2.27 (inserções totais do ciclo 0,6 Hz)
    ("v27", "b7/b7a7b1889d03faae955132aacdc2fb3d60fc00914b937979da319f6501bff083.mp4", 0.04, "00s_insercao-total-1"),
    ("v27", "b7/b7a7b1889d03faae955132aacdc2fb3d60fc00914b937979da319f6501bff083.mp4", 1.71, "01-71s_insercao-total-2"),
    ("v27", "b7/b7a7b1889d03faae955132aacdc2fb3d60fc00914b937979da319f6501bff083.mp4", 3.38, "03-38s_insercao-total-3"),
    ("v27", "b7/b7a7b1889d03faae955132aacdc2fb3d60fc00914b937979da319f6501bff083.mp4", 5.04, "05-04s_insercao-total-4"),
    ("v27", "b7/b7a7b1889d03faae955132aacdc2fb3d60fc00914b937979da319f6501bff083.mp4", 6.67, "06-71s_insercao-total-5"),
    # V28 — ad/ade0d95f… (6,83 s, 368x368 @ 24) — momentos medidos §2.28 (três ondas de fluido)
    ("v28", "ad/ade0d95f8b864e620059f82d94eb33dffe106797ab78ae273aed28da4cc8cad6.mp4", 0.04, "00s_inicio"),
    ("v28", "ad/ade0d95f8b864e620059f82d94eb33dffe106797ab78ae273aed28da4cc8cad6.mp4", 2.38, "02-38s_onda-1-onset"),
    ("v28", "ad/ade0d95f8b864e620059f82d94eb33dffe106797ab78ae273aed28da4cc8cad6.mp4", 3.33, "03-33s_onda-1-recesso"),
    ("v28", "ad/ade0d95f8b864e620059f82d94eb33dffe106797ab78ae273aed28da4cc8cad6.mp4", 4.33, "04-33s_onda-2-pico"),
    ("v28", "ad/ade0d95f8b864e620059f82d94eb33dffe106797ab78ae273aed28da4cc8cad6.mp4", 6.13, "06-13s_onda-3-pico"),
]

def main():
    ok, fail = 0, 0
    failed = []
    for v, rel, t, slug in FRAMES:
        src = os.path.join(BASE, rel)
        d = os.path.join(OUT, v)
        os.makedirs(d, exist_ok=True)
        out = os.path.join(d, f"{v}_{slug}.png")
        cmd = ["ffmpeg", "-v", "error", "-y", "-ss", str(t), "-i", src,
               "-frames:v", "1", out]
        r = subprocess.run(cmd)
        if r.returncode == 0 and os.path.isfile(out) and os.path.getsize(out) > 0:
            ok += 1
        else:
            fail += 1
            failed.append((v, t, slug))
            print(f"FALHOU: {v} {t}s {slug}", file=sys.stderr)
    print(f"total={len(FRAMES)} ok={ok} fail={fail}")
    if failed:
        print("falhas:", failed, file=sys.stderr)

if __name__ == "__main__":
    main()
