# v26 squeeze feathering tanh + cap oval spot (scratch, sem commit/integração, dose/Q18 NÃO decididos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Checkpoint desde o nascimento (`front.json`/`BRIEF.json`, biblioteca
infra-checkpoint-frentes); reinício da VM durante o render iter2 foi
recuperado pelo plano (só etapa 04 refeita, hashes conferidos).
Base v25 lida (RELATORIO sha256
`e9101d1dfe392ba5bd6f90943503635ea4e3aa7e9c7eea2fce4df1862c770713`,
folha parte1 `025b4dc472913340f01145ed746049dc7098bc442e014c475d818aa0aacbe17b`,
grade `0b7886fb028e77bb3543e3e028c53ad415b1b3e5a9b134e14509da55016cddaa`)
e olhada. H16 perfeito/fechado (Lucas 13:08) não iterado; squeeze
estático dose-guiado, maciez dinâmica 0.2 não avançada. Hide somente
`dress_001*`+`panties_001*` (11 ocultos, applied 931); `body_010*`
nunca escondido (visible=true no log), perfil DIAG rotulado.
44 renders err=0, SHADER/SCRIPT ERROR 0, reimport conferido
(.scn cage 16:30Z > GLB 13:04Z, renders 16:5x-17:01Z posteriores).
Um Godot neste projeto via /proc, sem pkill; render após janela de
load baixo no guard.

## Limite de rebase (declarado, sem fingir)
Não há GLB coordenado H16+titjob V+unificado fechado no disco:
corpo-unificado v10 fechado (GLB `02e17fb2…`, sem squeeze, aréola
0,70 pálida), titjob V fechado durante esta frente (spot t06/t10/t14
tdose não decidida, cage_V20 próprio), mãos v15 fechado durante
(punho/palma sem loops, dedo/manga doses abertas), braços v6 sem
relatório final ao fechar (só ref v5). Empilhar seria às cegas.
Entrega: melhor variante segura sobre base explícita cage
`5d7bb3dd6a8bc3b2be8039f0752f485b3040c244ad47f5b708a1528229a41e62`
(v25) + `receita_campo_v26.json` re-medível (campo em coords posadas,
re-medir ápice/centros no GLB coordenado; amount/dose 0 = disp0 na
fundação).

## Referências (pesquisa aplicada)
- Contato regional feathered + preservação de volume, não correção
  por vértice: https://frostpunchgames.itch.io/flesh-dynamics/devlog/1681308/self-collision-in-flesh-dynamics
- Bulge lateral Poisson sob compressão: https://gamecrew.ai/techniques/godot/xpbd-softbody-elasticity
- Decal conformado: projeção casa forma/topologia, offset pequeno
  sobre a superfície, normais transferidas:
  https://machin3.io/DECALmachine/docs279/main_tools/ e
  https://documentation.chaos.com/space/LAV/124719067/Decal
- Spot desenhado em bandas alinhado à geometria (titjob V,
  REFERENCIAS.md da frente): q≈r/21mm, contorno q0,42.

## Causa-raiz nova (diag_v26.py)
Pico f0 v25 (9,99, margem 0,01) é a aresta longa de 69,9mm cruzando o
centro (33/680/178 ↔ −8/624/188): flip tanh dos termos close/udx/
indent. Feathering tanh 60→80mm (close/udx), indent tanh 40→55 +
gate z 150–200→120–210 recupera a margem e financia amplitude.
Gate z mais largo que 120–210 com axshift piora (sweep: 10,0–12,5).

## O que mudou
- Canal superior: dz 13,5→16mm, udx 5,8→7,0mm, dy 5,5→6,0mm
  dose-guiados, gates v25 mantidos (ugate z120–210/ax30–55, pillow
  z140–220). Canal sup (y760–820, z>150) min|x| OFF 59,2→D1 13,8mm.
- Indent/AO: centros palma (100/640/195) e dedos (68/660/210)
  mantidos (laterais, sem sobrepor dedos dela centrais ax<15mm dos
  nós médio braços v5ref L 6/690/184 R −14/630/177); strip medial
  sigma 17→14mm e início y580→620 (acima dos dedos dela, interface
  braços v6/mãos v15); AO centro 0,15/bordas 0,55/0,42 mantidos.
- Cap: forma oval vertical Rx19/Ry21,5mm Rd70 nr20/nseg48 (V30
  f080/f083 aréola oval), bandas spot titjob V suavizadas entre
  t06/t10 (centro 230/150/165, contorno 203/113/131, aréola
  232/160/170, fade pele 0,82–1,0), bico r6,4/h5,4. Posição segue
  campo: OFF (82/718/206) → D1 (74/723/234). Iter1 z226 enterrou
  (só crescente+bico na folha, corrigido); v25 z239 flutuava como
  disco. Superfície do render (subdiv+morph) fica ~8mm à frente do
  LBS offline — cap se calibra no render, não só no CPU.
- Mãos dela NÃO tocadas. Caroço residual declarado: pose/interface
  braços v6 (sem relatório final) + punho/palma mãos v15 (sem loops,
  ratio titjob 2,931) — re-julgar na integração, sem mudar o campo.

## Métricas (medir_v26.py/out/estados_v26.json, sweep_v26.py)
- max_local ≤10 TODOS: OFF 9,41, CONTACT 9,08, D0/D0,75 7,93,
  D1 9,41, ciclo f0 9,67 (margem 0,33, era 0,01), f025/f075 8,44,
  f05 5,31. Folga ≥1,0mm (D1 1,2; f05 1,0), clipping 0 em todos.
- Pixdiff close v25→v26 D1 mean 1,70, 5,83% >10; aréola mean 4,70,
  16,88% >10; D0→D0,75 22,03%, D0→D1 24,09% >10 (dose legível).

## Leitura visual (folha 20 painéis partes 1–5 olhadas)
Avanço: peito superior mais cheio encostando nas laterais da haste,
sombra medial contínua, cap oval com contorno/bico definidos sem
disco pálido. NÃO fecha: topo do canal ainda em V vs V30 f080/f083
(peitos grandes encostando — limite de fundação, rebase acima);
cap ainda alvo concêntrico de borda definida (tdose aberta);
caroço das mãos dela; casaco domina perfil DIAG. Dose/Q18 abertos.

## Veredito
Melhor variante segura dentro do portão sobre base explícita:
margem f0 recuperada (0,01→0,33), canal superior mais fechado,
cap forma/posição/textura alinhados, sem clipping e sem regredir o
peito grande H16. Fechamento total e rebase aguardam GLB coordenado.
Sem commit/push/integração; checkpoint commitável em scratch.

## Aprendizado
1. Pico era flip tanh na aresta longa do centro: feathering de
   tanh compra margem que gate z largo não compra (piora).
2. Cap se calibra na superfície renderizada (subdiv+morph ~8mm à
   frente do LBS): seguir o campo CPU enterra o cap.
3. Banda spot definida sem fade largo vira alvo: tdose suave (t06)
   é o eixo de decisão, não mais geometria de cap.
