# RELATORIO v24 nádegas pose — PIVÔ representação (2026-12-15, scratch, sem integração/commit/push/0.2)
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
V30 sem equivalente direto nestas vistas (f077 ass/f020 ride aprox, folha_v30_aprox_v24). Amazon rear oclusa não conta. Hide: dress_001*+panties_001* normativo; body_010* (casaco, exceção Lucas) + body_009* (sapatos, exceção rotulada) ocultos. H16 exato b6eb53c99271dd78d9791a7fcaf265a2bd04249a57e85f045414abe928980f95. Dose PSD v7 inalterada, Q26 aberta. Produto 0.0.10.
## Base conferida
v23 REL b172b6156818e7125612ac9ffcc8d99a040fa51e73c6ec1d558ead63618f0d0b, MANIFESTO a1e8b35a5986b7d7f0c7d627b4b88f860fff10328eb1141a1085766c5e1e6a3a, pb 679cb562daad078045153624c4a4049ba5c8e9de70d067d4f9f5b6759a9a901f, manhã d2bc8d990575f0b4ee0bef902dafc85e4abce2eea77da7983dd5905e3676b9de; v22b REL fc4504278c2651c4d256ba255203c811bebc1d9ea642516608abdd4afe0c0def, modelo 8ec6387f0762a30312257f37163e1b10522b013740f7cc426a2b770525623e30 — 01_fontes confere.
## Referências (pesquisa antes de construir)
- Helper joints p/ preservar massa/volume e estabilizar skinning linear: https://sol-g-brennan.medium.com/rigging-tips-methods-for-extra-character-deformation-in-game-dev-e4c0e89e7b00
- Loops concêntricos/ao redor da forma, densidade onde dobra, poles fora da deformação: https://www.merustack.com/en/blog/game-topology e https://www.merustack.com/en/blog/edge-loops-and-poles
- Glúteo: loops horizontais/compactos baixos nas bandas p/ leg lift, testar deformando: https://polycount.com/discussion/comment/2649360#Comment_2649360
- Volume loss do blend linear e falloff de pesos: https://marrowrig.com/guides/skin-weights-explained/
## O que mudou (variantes rotuladas)
Controles v22b/v23 renders reutilizados. pa=domos; pb=domos+recolhimento folha.
Domos L/R geometria própria: cap elipsoide loops concêntricos 16×56 (952v/1792tri cada), centro rest (±92,1040,-72)mm radii (92,108,68) achatado, posterior -140mm, medial ~0 (sulco entre caps), AO medial COLOR_0, material skin.001, rim feather peso coxa até 55%.
Ossos helper novos DEF-domo.L/R (joints 939/940, IBM cópia DEF-ass) + driver rígido (proj/domo_driver.gd): delta rotação ortonormalizado pelve60/ass40, centro alvo frame pelve60/ass40. Rejeitados medidos: (1) peso direto DEF-pelvis/spine — escala SVD 1.5–2.6 achata domo em disco enorme; (2) peso DEF-ass — gira com a coxa, bola lateral em ride; (3) winding invertido = domo escuro (corrigido); (4) domo esférico radii z98 = bola destacada (achatado z68).
pb recolhimento: prim0 folha + prim1/prim2 patches nos corr ass/ride, shrink posado 82% ao centro do domo, cap 260mm, smooth12, via A^-1 (dose inalterada). Desenho externo pelve/prim3 vale e decals intocados.
## Resultado honesto (folhas inteiras olhadas, folha manhã visivelmente diferente)
- base rear: duas bandas distintas separadas pelo sulco — avanço vs v22b/v23 superfície única; costura/borda do cap ainda legível.
- base/amazon profile: sem regressão visível.
- ass rear pb: duas massas redondas + folha recolhida; esféricas/destacadas, resíduo central.
- ride rear pb: domos redondos, folha central larga/escura continua — portão primário não fechado.
- ride profile: arco redondo sem cauda, mas bola destacada c/ costura.
- ass profile: REGRESSÃO (aleta/protrusão do domo).
- max_local pb recolhimento ass 0.738/7.90 ride 0.642/6.38 (p95/max) — reprovado; diff render vs v23 pb ass_rear 4.7% ride_rear 5.2% pixels.
## Bloqueio/next
Representação domo prova divisão onde campo saturava, mas cap solto não funde: costura de interseção + orientação por pose + folha central ride são o bloqueio agora. Próximo eixo: seam blending real (retopo folha inferior loops concêntricos costurados ao rim do domo / pesos geodésicos rim↔folha) + alvo/orientação domo por flexão (ass profile), mantendo domo achatado. Não repetir dose/gather/normal.
## Hashes
- sheets/folha_manha_v22b_v23_v24.png b0d17fb19fd4d111457df52e451732e2e2a16de7e48e926c1b21cf9a3602ae5e
- sheets/folha_principal_v24_domos.png 3691ea801ecd8038aab08e517eb30a24662383345022f1bf53c3750b8e61dff9
- sheets/zoom_v24_perfil_tras.png 90b38b8806f24ba2f111e24c655a7aaae5e3978fa2a8852558d4ed91ef0cf45d
- sheets/folha_v30_aprox_v24.png de5213e8518f490e1e32c925200f669e35d374e935b4e2644c5ef7a42efcd00b
- proj/pa.glb 649eebbda65037314d2f795a67d12486e59f8f89749382159c4a8295aa0cb46b
- proj/pb.glb (=out/modelo.glb) 6b510dc1fc8845d5a602ed6a262adf67287b1a8f5954c3d9b5cf4a6cc5df4715
Estado: scratch, sem integração/commit/push/0.2. Lucas/PC/S25 portão final.
Aprendizado: neste rig pelve/spine carrega escala — helper tem de ser osso novo com transform rígido ortonormalizado; domo achatado ancorado assim cria a divisão que campo sobre folha esticada não criava, mas sem costura topológica lê como peça colada.
