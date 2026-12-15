# Pre-registro v31 (antes de gerar/renderizar)

Base v30 conferida: RELATORIO_V30 sha256 `38b2fe6f9012b09a3adb286b575f74dd33976037814748286152157da92f2c1a`, checkpoint.json sha256 `39acf20c24b7830085f09a805346678468e109a1b5c5ecb1490acbc52bcfa983` (= conteudo de DONE v30), folha principal `31495f3ac12661a7ea2216a51da77ed22728f299db607b5f76167dafd7474afc`, below `aea3efd360a734874368be1692b5d4cfdd02c9e6e29232ed5d42d1774693b7da`, zoom `3586104fa2d9b099809f6977afefcae7194408f7571b971804fe295766924437`.

Resultado v30 (k2/k1 cap17 sobre v27x): nenhuma vence v19f no conjunto (banda0 base 24,9-28,2 vs 21,9; ride 21,2-22,9 vs 16,8), nenhuma dose util (banda0 ride <=20,8 falhou nas duas), principal indistinguivel, perfil nao le, `max_local` 4,304/4,311/4,263. Eixo cap/k esgotado nos dois sentidos (subir cap v29, k menor v30). Pivot declarado na v30, executado aqui: atacar a forma do topo do leque por outro eixo, opcoes rotuladas, sem presumir Q25 cap/k/D2/dose de Lucas.

## Eixo novo: taper assimetrico so do topo (forma, nao cap/k/dessat)

`hw_out(s) = min(hw_auth,cap17) * (piso + (1-piso)*exp(-((s-2)/taper)^2))`, piso 0,30.
Hoje taper=14 dos dois lados. O topo do leque no below e o lado s>2 (hw_auth maximo em s 0-4, truncado em s~8-9 base/ride com hw_out ainda ~13,0/13,5 = topo plano/largo, banda0 larga; bandas 5-9 identicas em v19f-v30b). Novo parametro `taper_top`: so para s>2 o sigma do taper cai; s<=2 mantem taper14 exato (centro, ponta inferior, slit, nucleo intactos; em s=2 fator=1 e derivada=0 dos dois lados, sem degrau).
- CONTROLES EXATOS reutilizados hash-identicos da v30 (declarado, nao re-renderizados): v19f (melhor conjunto), v27x (melhor compromisso borda, cap17 duro), v28a (v27x+softcap cap17 k4, melhor banda0 ride entre bases com feather), v29a (v27x+softcap cap19 k4), v30b (v27x+softcap cap17 k1, vencedora diag v30).
- v31a = v27x exato (taper14, taper_floor 0,30, dessat onset v18c cart_desat 0,35 base/ride 0,25 ass onset -2,5mm, feather lon10 forca 0,70, cap17 DURO sem softcap) + `taper_top=9,0` (so s>2).
- v31b = v27x exato + `taper_top=7,0` (so s>2).
Nada mais muda. Sem cap/k novos, sem piso/dessat/feather/geometria novos; anel v16b/slit/roseta/perineo/H16 intocados, so decal de cor (a zona hw_out estreita no topo).

Justificativa medida da dose (hw_out calculado da formula, scale base 0,553/ride 0,573/ass 0,939): base s=4: 16,50 -> 16,18 (t9) / 15,82 (t7); s=6: 14,88 -> 13,77 / 12,68; s=8 (topo truncado): 12,98 -> 11,01 (-15%) / 9,35 (-28%). Ride s=8: 13,52 -> 11,47 / 9,74. Centro s=2 e lado s<2 identicos nas tres doses (wmax/rosa do nucleo preservados por construcao). Ass s=8: 15,00 -> 12,73 / 10,81 e s=10: 13,68 -> 10,50 / 8,32: ass/rear sao portao de nao-regressao (roseta/perineo nao podem regredir).
Risco registrado: banda0 nao e monotonica em largura (piso menor v23a e k2 v30a overshootaram banda0 base alem de v27x mesmo estreitando; a fatia relativa sobe quando wmax encolhe e o topo truncado pode so ficar plano mais estreito sem ler triangular). Ler pose a pose, media base+ride nao vale. Estreitar so o topo pode tambem apagar rosa do topo (padrao almond/endfade) sem ganhar banda0.

- D2: AMBIGUO no disco, declarado, NAO inventado (decisao pendente body_010 visivel no normativo, nao forma do topo); nenhuma variante D2. Cap/k/D2/dose final Q25 abertos.
- Desenho externo vagina/anus existe; canal interno ausente/futuro.

Metricas rosa/halo/sat/contraste/fill/banda0abs/rel/wmax/max_local base/ride/ass (below normativo hide so dress_001*+panties_001*, body_010 visivel; ass rear rosa/halo). Sat lido junto do contraste: contraste menor com sat menor = palidez, nao borda.
Referencias below (v30): v19f rosa 2039/2215/344 halo 273/257/220 sat 71,4/71,7/74,1 contraste 32,3/28,8/33,3 fill 0,502/0,470 banda0 21,9/0,378 e 16,8/0,300 wmax 58/56. v27x rosa 1924/1942/323 halo 262/199/189 sat 62,2/67,9/64,3 contraste 29,3/23,0/22,9 fill 0,519/0,576 banda0 25,6/0,483 e 23,5/0,588 wmax 53/40. v28a rosa 1789/1783/320 halo 250/191/189 banda0 24,8/0,496 e 18,0/0,474 wmax 50/38. v29a rosa 1844/1840/323 halo 253/192/189 banda0 26,5/0,520 e 20,0/0,500 wmax 51/40. v30b rosa 1916/1939/323 halo 263/199/189 sat 62,3/67,9/64,3 contraste 29,6/22,8/22,9 fill 0,516/0,574 banda0 24,9/0,470 e 22,9/0,573 wmax 53/40. max_local 4,304/4,311/4,263mm identico (v19f/v27x/v28a/v29a/v30b).

Hipotese: estreitar so o topo (s>2) baixa banda0abs/rel base+ride em direcao a v19f sem o custo do eixo cap/k (rosa/wmax do centro preservados, halo/sat do feather v27x mantidos), porque o gargalo e a forma plana do topo, nao a suavidade/altura do cap.

Vence v19f CONJUNTO se todos (mesma letra v27-v30): contraste <=32,3/28,8/33,3, halo <=273/257/220, banda0abs <=21,9/16,8 e banda0rel <=0,378/0,300, rosa perda <=10% vs v19f, wmax +-4 de 58/56, fill nao cair >0,03 vs v19f, max_local identico, leitura afastada sem regressao, slit/roseta legiveis.
Dose util (eixo parcial) se vs v27x E vs v28a/v30b ao mesmo tempo: banda0abs base E ride melhor que v27x (25,6/23,5) retendo ao menos metade do ganho v28a em ride (banda0abs ride <=20,8), banda0abs melhor que v30b (24,9/22,9) nas duas poses, halo nao pior que v27x+5, rosa/wmax acima de v28a (recuperacao real), sat nao cair junto do contraste, ass nao regredir (rosa/halo/sat/contraste vs v27x/v30b, rear roseta igual a olho), max_local identico.
Negativo se: banda0 nao melhora vs v27x em base ou ride, ou rosa/wmax nao ficam acima de v28a, ou ass regride, ou ganho so via palidez, ou max_local nao identico.

Principal afastada tras+perfil sem roupa de verdade body_010 oculto excecao rotulada Lucas; below/zoom normativos body_010 visivel. V30 video: base sem equivalente direto; ride f_020/ass f_077 aproximacao sem mesmo enquadramento; perfil entrada nao le (geometria), declarar. Prioridade BAIXA de render: esperar janela atras de nadegas22/bracos21/maos22, nao disputar Godot; um Godot por projeto via /proc/*/exe, Xvfb, OUT_DIR/mtime, espera limitada declarada, nunca --headless. Quota: hardlinks/caches regeneraveis. Bloqueio de seguranca do runtime = parar e esperar palavra de Lucas, nao contornar. Sem integracao/commit/push/0.2; H16 intocado.
Validacao SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do video ou declarar sem equivalente direto; print isolado nao basta; portao `max_local`; Lucas/PC/S25 portao final.
