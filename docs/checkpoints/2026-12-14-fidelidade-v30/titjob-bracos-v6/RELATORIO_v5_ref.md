# Titjob braços dela v5 — alvo de palma/dorso plano + polo/twist lado alto (2026-12-14)
Scratch `~/workspace/scratch/titjob-bracos-v5-2026-12-14/`, sem
integração/commit/push, sem decidir OH/OJ nem alta/baixa, protegidos/
proj-hibana intocados, checkpoint não commitado. Releu integralmente
`RELATORIO_v4_ref.md` (sha256
`0c5ae587f534ce1a841ce5c1a74fe739667f2143e67d473aed82d173f83901a0`) e
olhou as 3 folhas v4 antes de construir. 49 renders v5/v5b/DIAG novos
(104 no total, incl. 55 de referência v3/v4 copiados), 0 SCRIPT ERROR nos 7 logs v5.
Versão segue 0.0.10; scratch não é 0.1 nem 0.2. Peito grande/forte não
regredido (mesma cage_O20_taper/breast b2); mãos v13 o1/manga B-C abertos.
Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.
Hide normativo só `dress_001*`+`panties_001*` (hidden 11, probe
applied 931), nunca `body_010*`; DIAG com `body_010*` oculto separado/
rotulado NÃO normativo (hidden 21). Reimport conferido: `.scn` do
cage_O20_taper (15:39Z) mais novo que o GLB (10:23Z). Mão dela própria
ligada ao braço (IK dois ossos), nunca flutuante/procedural; mãos dele
POV escuras fecham ao agarrar (intactas).

## Referências profissionais (detalhe em `REFERENCIAS.md`)
Polo define o plano do cotovelo (rotação em torno do eixo ombro→punho);
pronação/twist é do antebraço, não do punho, e punho tem limite de
flexão próprio; dedos agrupados com curl escalonado e curvatura nas
juntas 1–2 leem naturais, espaçamento uniforme lê artificial; curl,
spread/fan e thumb tuck são eixos independentes.
Fontes: https://blog.littlepolygon.com/posts/twobone/ ·
https://masterallarts.com/learn/threejs-from-zero/s3-04-inverse-kinematics/ ·
https://engine.kreative-kompas.com/docs/reference/cpp/AnimRig.html ·
https://blenderartists.org/t/elbow-is-not-pointing-towards-pole-target/1452321/6 ·
https://blog.animschool.edu/2025/05/09/hand-posing-basics/ ·
https://blog.animschool.edu/2025/06/13/posing-hands-for-animation-2/ ·
https://docs.blazeanimation.com/autopose/fingers/

## Achado de medição (corrige a leitura da v4)
A palma real (`DEF-palm.*`, 126 verts/lado) estava fora de
`hand_mask`/`arm_mask`: o "palm sem contato, mín. 10,4 mm" da v4 media
só 4 verts `DEF-hand`. Com a palma incluída, a v4 alta já tinha contato
de palma 55/45 verts (L/R, 0,8–9 mm) e mín. 0,3/1,5 mm — mas também
36/40 verts dentro da elipse-proxy da haste (`palm_clip_e1`), que a v4
não media. O pior `max_local` é a aresta punho L
`DEF-forearm.L.001`–`DEF-palm.02.L`, com flexão de punho L de 98,7°
(v4) — mão dobrada de volta sobre o antebraço.

## O que a v5 tentou (`build_v5.py`, sweeps 1–6)
Alvo explícito de palma: distância mín./contato da palma real, normal
PCA da palma vs câmera (`palm_normal_absz`), centroide vs frente da
haste; dedos juntos: fan máx. entre direções 21,9°/18,2° (v4:
30,0°/25,0°) via fan índice (24° L p/ contato/12° R), anelar 3°,
mindinho −4° e curl escalonado médio (0,14/0,10/0,15/0,22); medial
0,50; polo próprio do lado alto L (1;0,2;−0,6) na v5 e intermediário
(1;0,1;−0,5) na v5b; twist de pronação L −40° compensado no punho;
polo R OH/OJ herdados, abertos. Nós do médio como v4 alta:
L (0,006;0,690;0,184) / R (−0,014;0,630;0,177). Sweeps descartados com
número: medial baixo piora flexão do punho (112°); z à frente mata
contato dos dedos; empilhamento baixo (L 0,645/R 0,590) derruba
contato dos dedos p/ ~1 e cover_hi p/ ~150 — palma visível embaixo
não mantém contato nesta geometria.
- `proj/dicts/depois_bracosOHv5.json` `443e21e61d0487fcb585a2514e267ce5b9d22f8a32658e7fcaa84715264aaf20`
- `proj/dicts/depois_bracosOJv5.json` `e6a6f8dc607ad75319fcf9605693f920216de8dd67ee0ab7d01b9b5f0aa949bb`
- `proj/dicts/depois_bracosOHv5b.json` `ad54ada5c5776e1c167600f03d648d51db0ab8ab918bdd2fd9efc2a59251f1a1`
- `proj/dicts/depois_bracosOJv5b.json` `9bccce1f490dd334d2aa5b429eceea2391ef3af662369f496229f431569c7426`
- `metrics_v5.json` `7cefcdcfceb38303254bec30c119dc4ed00a92ac96760a3834e359504bc12347`

## Medições (LBS sem AUX, mesmo método v3/v4 + palma real; `metrics_v5.json`)
| variante | clip dedos | contato | dedos c/ contato | cover frente/alta | palma contato L/R · mín mm | normalz L/R | fan máx L/R | peito_in | tronco mín mm | cotovelo fora L/R mm | flexão punho L/R | max_local global/p99 braço+mão |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| OH v3 garra | 0 | 43 | 7/10 | 399/0 | 0/0 · 19,0/11,4 | 0,652/0,596 | 21,5/40,4 | 109 | 27,6 | 129/159 | 67,9/65,9 | 7,111/2,155 |
| OH v4 alta | 0 | 63 | 10/10 | 831/458 | 55/45 · 0,3/1,5 | 0,935/0,989 | 30,0/25,0 | 256 | 16,3 | 63/134 | 98,7/84,8 | 8,316/2,451 |
| OJ v4 alta | 0 | 63 | 10/10 | 831/458 | 55/46 · 0,3/1,5 | 0,943/0,988 | 30,0/25,0 | 270 | 9,8 | 61/134 | 104,6/87,5 | 8,480/2,467 |
| **OH v5** | 0 | 60 | **10/10** | 823/**464** | 52/49 · 0,7/1,4 | 0,924/0,989 | **21,9/18,2** | **232** | **21,8** | **74/138** | **70,4/81,8** | **7,274/2,283** |
| **OJ v5** | 0 | 60 | **10/10** | 823/**464** | 52/49 · 0,7/1,4 | 0,924/0,988 | **21,9/18,2** | **232** | 18,4 | **74/138** | **70,4/84,6** | **7,274/2,279** |
| OH v5b | 0 | 60 | 10/10 | 823/464 | 53/49 · 0,8/1,4 | 0,932/0,989 | 21,9/18,2 | 231 | 21,8 | 72/138 | 76,2/81,8 | 7,496/2,325 |
| OJ v5b | 0 | 60 | 10/10 | 823/464 | 53/49 · 0,8/1,4 | 0,932/0,988 | 21,9/18,2 | 231 | 18,4 | 72/138 | 76,2/84,6 | 7,496/2,325 |
- Melhorou vs v4 alta: `max_local` global 8,316→7,274 (OH) e p99
  braço+mão 2,451→2,283; peito_in 256→232; cotovelo L fora 63→74 mm;
  tronco mín. 16,3→21,8 mm; flexão punho L 98,7°→70,4°; fan menor;
  cover_hi 458→464; contato 60 (v4: 63) com 10/10 dedos e clip de
  dedos 0 mantidos. Palma encostada nas duas (contato 52/49, mín.
  0,7/1,4 mm, normal quase p/ câmera).
- Não melhorou: `palm_clip_e1` 36/39 verts dentro da elipse-proxy
  (v4: 35/40) — proxy de elipse por faixa y superestima a haste, mas
  sem teste de dentro/fora na malha não afirmo clip de palma 0;
  declarado, sem afrouxar critério. `max_local` ainda acima da v3
  (7,111) e peito_in ainda alto vs v3 (109).

## Veredito visual (olhado: 3 folhas + gripclose/f080close/front/quarter)
NÃO fecha e **sem decidir OH/OJ nem alta/baixa** (Lucas julga no print).
Ganho real: dedos mais juntos/paralelos p/ baixo, menos entrelaçado
que a v4, braços não somem no frontal. Mas **ainda não lê palma/dorso
plano empilhado do V30**: a palma L continua escondida atrás do
peito/manga (só dedos aparecem sobre a haste), as duas mãos ainda se
misturam sem empilhamento legível, e o polo alto levanta o cotovelo L
a ponto de o braço/manga L ler horizontal sobre o peito no
gripclose/DIAG — a v5b intermediária suaviza pouco. No V30 f080/f083
o dorso plano cobre com dedos juntos abaixo dos peitos; aqui a
cobertura segue sendo por dedos, com a palma encostada mas oculta.
Equivalência V30 = **PARCIAL** declarada: mesmo close de torso; vídeo
com mangas justas, peitos/peça maiores e rosa; jogo sem roupa com
casaco residual, peça escura/estreita, mãos dele escuras sobre os
peitos. OH×OJ quase idênticos no olho.
Folhas: `sheets/folha_v30_bracos_v5.png`
`6c7e53a04c0f81c255f57762e6976a0dccd7b0cd2e8a127d019068d7cbade488`,
`sheets/folha_variantes_bracos_v5.png`
`7fed7eb43c0cd7d17f0149f1eb747f4748a2368bde92c43e0b51e9523c6ed646`,
`sheets/folha_diag_bracos_v5.png`
`1549098a0d6ae0ef812b09baccae93e5370a57687eb21d8817b2a9911e802d04`.
Manifesto integral em `MANIFESTO.sha256` (exceto `proj/.godot/` e
`__pycache__/`, caches regeneráveis).

## Aprendizado
1. Métrica de palma sem `DEF-palm.*` media 4 verts e invertia a
   conclusão: a palma já encostava na v4; o problema é ela estar
   oculta atrás do peito/manga, não distante. Visibilidade do dorso
   ≠ contato da palma — precisa de métrica de oclusão/projeção.
2. Polo do lado alto resolve número (flexão do punho 99°→70°,
   max_local 8,3→7,3, cotovelo fora) mas cobra no olho: cotovelo/
   manga L horizontais sobre o peito. Polo é troca número×leitura,
   não ganho grátis; v5b é o meio-termo julgável.
3. Empilhar baixo p/ mostrar o dorso abaixo do peito mata o contato
   dos dedos nesta haste (contato ~1, cover_hi ~150): sem mudar
   peça/peito, dorso visível + contato + clip 0 não coexistem ainda;
   a próxima alavanca é oclusão (manga/peito) ou forma da mão, não
   mais varredura de nó/polo.

## Próximo passo único
Lucas julgar na folha V30: v5 vs v5b vs v4 alta vs v3 garra
(f080close + gripclose + front); se a direção valer, v6 = métrica de
oclusão do dorso + alvo de projeção visível da palma (sem esconder
atrás do peito/manga) mantendo clip 0/contato/max_local, sem integrar
antes do julgamento. Nada anunciado como pronto, sem
commit/push/integração; continuar corpo, não 0.2.
