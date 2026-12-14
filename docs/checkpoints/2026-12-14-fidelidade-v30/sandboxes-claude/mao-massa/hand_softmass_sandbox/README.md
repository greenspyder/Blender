# Sandbox: mão que fecha e agarra massa macia — gesto, não âncora (Godot 4.7.2)

Sandbox genérico e executável: mão procedural articulada + esferas/cápsula macias deformáveis. Nenhum asset externo; toda a geometria é gerada em código. Mede: fechamento guiado por contato, aperto por lado, agarrar e mover, soltar e recuperar, e custo.

> **Status: NÃO EXECUTADO.** Não há binário do Godot no ambiente onde isto foi escrito, e por instrução ele não foi baixado. Não existe nenhuma medição Godot neste pacote. `results/` está vazio. Critérios e regras de decisão foram escritos **antes** de qualquer execução: `CRITERIA.md` e `src/criteria.gd`. Veredito de todos os critérios: **NÃO EXECUTADO**.

## Como rodar

```sh
unzip hand_softmass_sandbox_patch.zip -d ~/sandbox
cd ~/sandbox/hand_softmass_sandbox
godot --headless --path . --import
godot --headless --path . -s res://tools/run_sessions.gd -- --out="$PWD/results"
# ou: GODOT=/caminho/do/godot ./run.sh        (uma sessão: ./run.sh A)
```

- Saídas: `results/session_A.json`, `session_B.json`, `session_C.json`, `results/cycles.csv` (uma linha por ciclo, com os critérios que falharam) e `results/verdict.md` (veredito pela letra + custo).
- O passo `--import` é necessário porque os scripts usam `class_name`, e o cache de classes globais só existe depois da importação.
- Demo visual: abrir o projeto e apertar F5 (cena `scenes/demo.tscn`). Teclas 1/2/3 trocam a sessão, R reinicia. Roda o mesmo código e o mesmo roteiro do runner.

## Protocolo (resumo de CRITERIA.md)

- **3 sessões, cada uma com 60 s contínuos desde t = 0**, sem reset.
  - A: mão esquerda + esfera S, mão direita + esfera M
  - B: mão esquerda + esfera L, mão direita + cápsula
  - C: igual à A em resolução alta
- Cada mão tem a sua massa, separada (aperto por lado). As duas rodam ao mesmo tempo.
- 8 ciclos por mão: aproximar → fechar → segurar → mover (sobe 120 mm, leva 150 mm, desce) → pousar → soltar → recuperar.
- Matriz: força alvo por dedo {1,0 N; 2,5 N} × velocidade {0,2; 0,6 m/s}.
- Tamanhos: S r = 35 mm, M r = 50 mm, L r = 65 mm, cápsula r = 35 mm com meia-altura 50 mm.
- Veredito pela letra: um critério só passa se passar em **100 %** dos ciclos. Ciclo sem medição conta como falha.

## Desenho (e de onde veio)

### 1. Fechamento guiado por contato
- Cada dígito tem 3 articulações. As distais ao contato mais profundo continuam fechando e desaceleram ao se aproximar da superfície (gap < 12 mm). As articulações até o contato passam a controle de força (admitância): `dθ = K·(F_alvo − F_medida)·dt`, saturado.
- Isso segue o padrão da indústria. O Touch Hand Grab da Meta conforma os dedos aos colliders do objeto e expõe iterações do cálculo procedural do pose, trocando precisão por desempenho ([Meta ISDK](https://developers.meta.com/vr/documentation/unity/unity-isdk-touch-hand-grab-interaction/)). O VR Hands Procedural Grab (Unreal) combina movimento procedural de dedos com traçado de colisão adaptativo e um modo físico ([fórum Unreal](https://forums.unrealengine.com/t/vr-hands-procedural-grab-pro/2668162.md)). Kits de poses (HurricaneVR, VRTK) partem de poses autoradas por objeto e controlam quanto cada dedo dobra para não atravessar a geometria ([HurricaneVR](https://cloudwalkingames.gitbook.io/hurricanevr/hand-posing), [VRTK/Springer](https://link.springer.com/video/segment/10.1007/979-8-8688-0182-2_2)).
- Aqui não há pose autorada: a massa deforma, então uma pose fixa atravessaria ou flutuaria. O contato decide onde cada articulação para.
- **Armadilha documentada pela Meta:** com objetos grandes a mão pode ficar "presa" se os dedos não abrem o suficiente para desfazer a sobreposição. Aqui, no modo ABRIR, todas as articulações voltam ao repouso sem depender do contato.

### 2. Massa macia, sem atravessar e sem cratera
- **Elasticidade e jiggle:** mola amortecida puxando cada partícula para a meta de *shape matching*. As metas vêm de casar o estado de repouso com o estado deformado ([Müller et al. 2005](https://cg.informatik.uni-freiburg.de/publications/2005_SIGGRAPH_deformationShapeMatching.pdf)). A rotação é extraída pelo método iterativo robusto com warm start.
- A mola é parametrizada por **frequência (7 Hz) e razão de amortecimento (0,15)**, como nas *soft constraints* de Catto, em vez de rigidez e coeficiente de amortecimento ([Catto GDC 2011](https://box2d.org/files/ErinCatto_SoftConstraints_GDC2011.pdf)). Assim o jiggle medido tem um alvo de desenho para comparar.
- **Membrana:** restrições de distância XPBD com amortecimento. Espalham a indentação para os vizinhos; é isso que evita a cratera localizada.
- **Volume:** uma restrição global de volume da malha fechada (o "balão" de PBD). Quando os dedos afundam, o volume empurra o resto para fora e forma o bojo. A técnica está em [Bender et al. (survey)](https://animation.rwth-aachen.de/media/papers/2014-CGF-Position_Based_Survey.pdf) e no [phys-sim-book](https://phys-sim-book.github.io/lec32.3-pbd_volume_constraints.html).
- **Solver:** XPBD em subpassos, 4 por frame com 1 iteração cada. Macklin et al. mostram que n subpassos com uma iteração cada é mais eficaz que um passo grande com n iterações ([Small Steps, SCA 2019](https://diglib.eg.org/bitstreams/5ccd0aa4-edd9-48a1-8ed5-1c50d227a37a/download)). A atualização de λ com compliance segue o XPBD ([resumo com a equação](https://arxiv.org/pdf/2610.09822)).
- **Contato cápsula × triângulo, não só vértice.** O par mais próximo segmento-triângulo sai de projeção alternada (os dois conjuntos são convexos), com o ponto-mais-próximo-em-triângulo de Ericson. A resposta é distribuída nos 3 vértices por baricêntricas.
  - Motivo: com colisão só por vértice, a cápsula afunda entre vértices. Com aresta de ~12 mm e raio de dedo ~8,5 mm, a conta dá cerca de 2 mm de penetração visível, quatro vezes o limiar de 0,5 mm.
- **Atrito posicional** (estático/cinético pela profundidade de penetração), como no FleX ([Macklin et al. 2014](https://matthias-research.github.io/pages/publications/flex.pdf); [explicação](https://karthikriyer.github.io/blog/2024/pbd-grains)).
- **Força por dedo:** soma de `m·pen/(Σb²·h²)` por cápsula, ou seja, impulso de contato sobre o subpasso (equivale a λ/h² no XPBD), filtrada com τ = 20 ms.

### 3. Agarrar e mover
- A mão é cinemática e interpolada dentro do frame. A massa só se move por contato e atrito, sem âncora, sem junta e sem "parent".
- O escorregamento é o deslocamento do centro de massa no referencial da mão.
- O estiramento irreal é medido por deformação de aresta: máximo e fração acima de 20 %.

### 4. Soltar e recuperar
- Os dedos abrem a 6 rad/s, e a mão sobe depois de 150 ms.
- O sinal analisado é a indentação média dos vértices que estavam em contato, descontada a linha de base do repouso no chão. Dele saem:
  - f, por cruzamentos por zero;
  - ζ, por decremento logarítmico;
  - tempo de assentamento;
  - "pop": deslocamento máximo por frame dividido pelo de um oscilador ideal (δ·ω·dt).
- A análise foi conferida fora do Godot com senoides amortecidas sintéticas, numa porta Python da mesma função. Entradas 7 Hz/0,15 → 6,87 Hz/0,146; 5/0,08 → 5,00/0,084; 9/0,30 → 8,70/0,311. A frequência medida é a amortecida, por desenho.

### 5. Custo
- O runner cronometra `GraspWorld.step` (2 mãos + 2 massas), a montagem dos arrays de malha e as métricas, cada um separado.
- O critério de celular usa um fator 4× **assumido** em relação ao desktop. Isso é premissa, não medição.

## Topologia conferida (fora do Godot)

Gerador de malha portado para Python, com os mesmos perfis:

| Malha | Partículas | Triângulos | Fechada e orientada | χ | V/V_exato |
|---|---|---|---|---|---|
| Esfera S, mobile (10×16) | 146 | 288 | sim | 2 | 0,951 |
| Esfera M, high (16×24) | 362 | 720 | sim | 2 | 0,979 |
| Cápsula, mobile | 210 | 416 | sim | 2 | 0,967 |

Isto valida a geometria, não a física.

## Medições

**Nenhuma. Não executado** (sem Godot no ambiente). Depois de rodar, os números ficam em `results/verdict.md` e `results/cycles.csv`. O veredito sai do runner, aplicando `src/criteria.gd` pela letra.

## Recomendação (provisória, a confirmar pelas medições)

1. **Arquitetura:** gesto por contato + força por dígito + XPBD com shape matching, contato por triângulo e volume global. Pelas fontes, é o caminho que dá dedos parando na superfície, bojo e jiggle controlável sem âncora.
2. **Custo é o risco principal.** O solver está em GDScript para ficar legível e portátil. Espero que 5b (p95 ≤ 1 ms no desktop) **falhe** em GDScript, sobretudo na sessão C. Isso é expectativa, não medição.
   - Se falhar, o caminho é portar `SoftMass.predict/solve_*/collide_hand` para C++ (GDExtension), mantendo o resto.
   - Também dá para baixar a resolução física e manter a malha de render mais densa, deformada por interpolação no vertex shader. Nesse caso a física fica no CPU e o shader só desenha.
3. **Sustentação da L (r 65 mm) com a mão por cima:** espero que os dedos fiquem acima do equador e que a pega falhe em 3a/3b. Seria um limite honesto da pega por cima, não um bug a mascarar.

## Tetos honestos e armadilhas conhecidas

- **Nada foi rodado.** Erros de sintaxe ou de API do GDScript 4.7 só aparecem ao abrir/rodar. O código foi revisado à mão, não compilado.
- A rigidez da membrana em PBD depende da resolução. Mais partículas deixam a massa mais rígida com os mesmos parâmetros; é a limitação que o "Physically Based Shape Matching" de [Müller et al. 2022](https://matthias-research.github.io/pages/publications/Physically_Based_Shape_Matching___SCA_2022.pdf) ataca. Por isso a sessão C compara resoluções em vez de presumir equivalência.
- O amortecimento do jiggle é relativo à velocidade do centro de massa. Uma rotação rígida livre da massa também é amortecida (aceitável aqui, porque a massa nunca gira solta).
- O contato "atrás da face" só conta no interior da face e com profundidade menor que o raio. Penetração mais funda que o raio do dedo não é resolvida (os subpassos existem para isso não acontecer). Se acontecer, aparece na métrica de penetração.
- Força medida é impulso de contato por subpasso: aproximação de PBD, não força de FEM.
- Na demo, a malha é reenviada inteira a cada frame (`clear_surfaces` + `add_surface_from_arrays`). Esse custo de upload não é medido no headless. Em produção, use atualização de região do vertex buffer.
- O fator celular 4× é premissa. O 5c só vira medição rodando num aparelho intermediário.

## Estrutura

```
project.godot  run.sh  CRITERIA.md  README.md
src/criteria.gd         limiares (declarados antes de rodar) + avaliação por ciclo
src/soft_mass.gd        massa macia: malha, XPBD, shape matching, volume, contato e atrito, métricas
src/proc_hand.gd        mão procedural: 18 cápsulas, fechamento por contato, controle de força
src/grasp_world.gd      laço de subpassos, pares mão/massa
src/lane.gd             roteiro contínuo por mão + métricas por ciclo
src/jiggle_analysis.gd  f, ζ, assentamento
src/session.gd          sessões A/B/C, cronometragem
tools/run_sessions.gd   runner headless -> results/
tools/offline_check_topology_jiggle.py  conferência fora do Godot (topologia e análise de jiggle)
scenes/demo.tscn|gd     demo visual
results/                vazio (não executado)
```

## Fontes

- Meta Interaction SDK, Touch Hand Grab: https://developers.meta.com/vr/documentation/unity/unity-isdk-touch-hand-grab-interaction/
- VR Hands Procedural Grab Pro (Unreal): https://forums.unrealengine.com/t/vr-hands-procedural-grab-pro/2668162.md
- HurricaneVR, Hand Posing: https://cloudwalkingames.gitbook.io/hurricanevr/hand-posing
- VRTK hand posing (Springer): https://link.springer.com/video/segment/10.1007/979-8-8688-0182-2_2
- Pollard & Zordan, Physically Based Grasping Control from Example (SCA 2005): https://scispace.com/pdf/physically-based-grasping-control-from-example-4qo1qsr5sq.pdf
- Müller et al., Meshless Deformations Based on Shape Matching (2005): https://cg.informatik.uni-freiburg.de/publications/2005_SIGGRAPH_deformationShapeMatching.pdf
- Müller et al., Physically Based Shape Matching (SCA 2022): https://matthias-research.github.io/pages/publications/Physically_Based_Shape_Matching___SCA_2022.pdf
- Bender et al., A Survey on Position-Based Simulation Methods: https://animation.rwth-aachen.de/media/papers/2014-CGF-Position_Based_Survey.pdf
- Macklin et al., Small Steps in Physics Simulation (SCA 2019): https://diglib.eg.org/bitstreams/5ccd0aa4-edd9-48a1-8ed5-1c50d227a37a/download
- XPBD, equação de atualização de λ (resumo): https://arxiv.org/pdf/2610.09822
- Macklin et al., Unified Particle Physics for Real-Time Applications (2014): https://matthias-research.github.io/pages/publications/flex.pdf
- Atrito PBD explicado: https://karthikriyer.github.io/blog/2024/pbd-grains
- Restrição de volume global (malha fechada): https://phys-sim-book.github.io/lec32.3-pbd_volume_constraints.html
- Catto, Soft Constraints (GDC 2011): https://box2d.org/files/ErinCatto_SoftConstraints_GDC2011.pdf
- Molas amortecidas por frequência angular e razão de amortecimento: https://gist.github.com/FleshMobProductions/7b523b81d7595e685410be11b24aac3f
- Ericson, Real-Time Collision Detection, §5.1.5 (ponto mais próximo em triângulo). Referência de livro, sem link.
