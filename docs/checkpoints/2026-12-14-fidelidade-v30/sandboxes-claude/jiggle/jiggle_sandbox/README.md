# Jiggle Sandbox — massas macias pareadas + roupa justa (Godot 4.7.2, GodotPhysics)

Sandbox genérico e procedural (sem assets externos): um tronco de caixas com
esqueleto `Skeleton3D`, **quatro massas macias** (duas no peito, duas na pelve)
movidas por *spring bones* com frequência natural de 1,75 Hz, e uma **camada de
roupa** sobre a massa `chest.L` que acompanha a deformação sem lag próprio. Só
a franja (elementos soltos) balança sozinha.

```
scripts/
  jiggle/   spring_point.gd      solver de mola/amortecedor (1 ponta, mundo, Euler semi-implícito)
            jiggle_limits.gd     limites: deslocamento, cone, comprimento (+ projeção de velocidade)
            jiggle_params.gd     Resource com k (N/m), zeta, m, ... e fn/fd derivados
            jiggle_bone_driver.gd liga SpringPoints a ossos do Skeleton3D (sub-passos, interpolação)
  cloth/    skin_mesh_builder.gd malhas skinnadas procedurais: massa, roupa (mesma topologia), tronco
            loose_strands.gd     franja solta: Verlet + PBD + "max distance" + colisores proxy
            cpu_skinning.gd      réplica CPU do skinning + testes de interpenetração
            clip_probe.gd        contagens de clipping por quadro (modo de medição)
  sandbox/  sandbox.gd           cena, UI, executor de testes, relatório
            body_rig.gd          esqueleto e formas
            body_motion.gd       movimentos roteirizados (iguais ao modelo de referência)
            jiggle_metrics.gd    frequência, zeta, assentamento, lag, overshoot, custo
tests/test_spring.gd             teste headless do solver isolado
tools/refsim/                    modelo de referência em Python (mesma matemática) + resultados
```

## Como rodar

| O quê | Comando |
|---|---|
| Editor / jogar | abrir a pasta no Godot 4.7.2 e apertar F5 |
| 1ª vez em headless (gera o cache de `class_name`) | `godot --headless --path . --import` |
| Todos os testes + relatório (e sai) | `godot --headless --path . --fixed-fps 60 -- --run-tests` |
| Teste do solver isolado | `godot --headless --path . -s res://tests/test_spring.gd` (código de saída = nº de falhas) |
| Modelo de referência | `cd tools/refsim && python3 refsim.py` (numpy + scipy) |

O relatório vai para `user://jiggle_report.md` e `.json` (o caminho é impresso no fim).

**Controles ao vivo:** sliders de rigidez, amortecimento (ζ), massa, rotação do
balanço e gravidade; botão "ajustar rigidez para 1,75 Hz"; botões de impulso,
paradas, giros, pulos, ressonância e "rodar todos"; setas movem o tronco a
1 m/s (para instantaneamente ao soltar), Q/E giram, Espaço dá impulso. O
painel mostra o custo de CPU (janela de 2 s), os ângulos e as contagens de
clipping ao vivo.

---

## Fontes pesquisadas

Spring bones / jiggle em outros softwares
- Godot — `SpringBoneSimulator3D` (4.5+): https://docs.godotengine.org/en/latest/classes/class_springbonesimulator3d.html
- Godot — IK/modificadores 4.4→4.6 (histórico do SkeletonModifier3D): https://godotengine.org/article/inverse-kinematics-returns-to-godot-4-6/
- Godot — `SkeletonModification2DJiggle`: https://docs.godotengine.org/en/4.0/classes/class_skeletonmodification2djiggle.html
- Valve Source — `$jigglebone` (is_rigid / is_flexible / has_base_spring, limites por eixo): https://developer.valvesoftware.com/wiki/$jigglebone
- naelstrof — JigglePhysics para Unity (Verlet, parâmetros 0–1, colisores "pessoais"): https://github.com/naelstrof/JigglePhysics
- Guia de implementação (mola-massa-amortecedor): https://wayline.io/blog/jiggle-physics-implementation-guide

Molas, amortecimento e integração
- Allen Chou — controle preciso de springs (ω, ζ): https://allenchou.net/2015/04/game-math-precise-control-over-numeric-springing
- Daniel Holden — *Spring-It-On* (dependência do framerate): https://theorangeduck.com/page/spring-roll-call
- Ryan Juckett — Damped Springs: https://www.ryanjuckett.com/damped-springs/
- Glenn Fiedler — Integration Basics (Euler semi-implícito): https://www.gafferongames.com/post/integration_basics/
- GameDev.net — mola mais estável: https://gamedev.net/tutorials/programming/math-and-physics/towards-a-simpler-stiffer-and-more-stable-spring-r3227
- GameDev.net — Verlet vs Euler simplético em molas: https://gamedev.net/forums/topic/691116-velocity-verlet-worse-than-sympletic-euler-for-simple-spring-what-gives/5351224/

Roupa justa / clipping
- Unreal forum — roupa justa sem penetração = mesma topologia empurrada pela normal: https://forums.unrealengine.com/t/set-master-pose-meshes-clipping/358067
- Roblox — Layered Clothing (cages, pele como camada base): https://create.roblox.com/docs/resources/beyond-the-dark/layered-clothing
- ClipFix / ClipGuard (Blender) — "cloth in" vs "skin out", empurrar para fora em repouso e verificar em poses: https://superhivemarket.com/products/clipfix/docs , https://superhivemarket.com/products/clipguard/docs
- Cyberpunk 2077 — Garment Support (achatamento de camadas): https://www.nexusmods.com/cyberpunk2077/articles/2216

Godot 4.6/4.7
- Jolt é o padrão em projetos novos desde 4.6: https://godotengine.org/releases/4.6/ , https://docs.godotengine.org/en/4.6/tutorials/physics/using_jolt_physics.html
- Godot 4.7 / 4.7.2: https://godotengine.org/releases/4.7/ , https://godotengine.org/article/maintenance-release-godot-4-7-2/

## Desenho escolhido e por quê

1. **Spring bone pós-animação, não RigidBody + Joint.** É o padrão das
   referências (Valve, JigglePhysics, `SpringBoneSimulator3D`): o osso tenta
   voltar à pose animada, o resultado é determinístico e barato, e não brigamos
   com a ordem de solver/juntas do motor. O GodotPhysics continua sendo o motor
   da cena (chão, colisores `AnimatableBody3D` que seguem o tronco), fixado
   explicitamente em `project.godot`.
2. **Solver próprio em vez do `SpringBoneSimulator3D`.** O nativo trabalha com
   cadeias raiz→fim e parâmetros adimensionais (stiffness/drag); aqui o alvo é
   numérico (Hz, ζ, mm). O solver próprio tem ~100 linhas, usa unidades físicas
   (k em N/m, m em kg, ζ) e é portável para fora do Godot.
3. **ζ em vez de coeficiente bruto.** `c = 2ζ√(km)`; ζ separa "quanto oscila"
   de "quão rápido" (Chou, Holden). O painel mostra `fn = √(k/m)/2π` e `fd`.
4. **Estado em mundo, mola relativa.** A inércia surge sozinha quando o tronco
   acelera. Mola e amortecedor agem sobre deslocamento/velocidade relativos ao
   alvo — amortecer a velocidade absoluta deixaria um "arrasto" permanente
   andando em velocidade constante (o teste unitário cobre isso: < 1 mm).
5. **Euler semi-implícito a 240 Hz fixos, com âncora interpolada** (lerp +
   slerp) dentro do quadro. Resultado independente do tick (tabela abaixo).
6. **Eixo do osso 3× mais rígido** que o tangencial: a massa balança, mas pouco estica.
7. **Gravidade compensada:** a pose de bind é o equilíbrio em pé; inclinar o
   tronco gera a diferença. Sem isso, 1,75 Hz com 0,5 kg cederia 8 cm.
8. **Limites rígidos na ordem esfera → cone → comprimento**, com remoção só da
   velocidade que continua saindo do limite. Garantem zero inversão por construção.
9. **Pose = rotação parcial + cisalhamento + escala que preserva volume.** A
   ponta simulada vira 40% rotação em torno do pivô e o resto translação do
   osso (como o `has_base_spring` da Valve). Rotação pura afundava a lateral da
   massa no tronco (ver armadilhas).
10. **Malhas skinnadas na GPU** com pesos 0 na base → 1 da metade para cima: a
    base fica colada no tronco, o ápice segue o osso. Custo de CPU zero para deformar.
11. **Roupa justa = cópia da massa empurrada 3 mm pela normal, com os mesmos
    pesos** (conselho do fórum da Unreal; mesma ideia das cages da Roblox). Ela
    deforma com as mesmas matrizes, então não tem lag próprio. Uma faixa continua
    sobre o tronco (peso 0).
12. **Só os elementos soltos são simulados:** 5 fios de franja com Verlet, PBD,
    restrição de "distância máxima" até a pose skinnada (3 cm) e colisores proxy
    (elipsoide da massa no espaço do osso + plano do tronco), no espírito dos
    colisores próprios do `SpringBoneSimulator3D`/VRM.
13. **Medição na CPU, fora do orçamento:** `ClipProbe` recria o skinning e
    testa nos dois sentidos — roupa dentro da massa ("cloth in") e massa furando
    a roupa ("skin out", como no ClipFix) —, mais massa↔tronco, pares L/R e franja.

## Números medidos

> **Origem dos números.** Esta máquina de build não tem binário do Godot, então
> os números abaixo vêm do **modelo de referência** `tools/refsim/refsim.py`, que
> reproduz passo a passo o solver, os limites, o skinning (LBS, como na GPU), a
> franja e os mesmos roteiros de teste (60 Hz × 4 sub-passos). O executor no
> Godot (`--run-tests`) calcula as mesmas métricas; rode-o para confirmar no
> motor e preencher o custo de CPU real. Brutos: `tools/refsim/results_reference.json`.

Parâmetros: m = 0,5 kg, k = 60,45 N/m (fn = 1,75 Hz), ζ = 0,18, eixo ×3,
gravidade 1 (compensada), rotação do balanço 0,4, desloc. máx. 35 mm, cone 32°,
comprimento 0,85–1,15, roupa 3 mm.

### Frequência e assentamento (impulso +0,35 m/s vertical, tronco parado)

| massa | f medida | ζ estimado | pico | assenta < 1 mm | assenta < 5% |
|---|---|---|---|---|---|
| todas as 4 | **1,728 Hz** (fd teórica 1,722) | 0,181 | 24,3 mm | **1,62 s** | 1,60 s |

Varredura de ζ (chest.L): ζ = 0,10 → 1,745 Hz, assenta em 3,02 s · ζ = 0,30 → 1,680 Hz, 1,02 s.

Independência do tick: 30 Hz × 8 → 1,729 Hz · 60 Hz × 4 → 1,728 Hz · 144 Hz × 2 → 1,727 Hz ·
60 Hz sem sub-passos → 1,752 Hz (desvio de 1,4%, cresce com a rigidez).

### Atraso (lag) e overshoot — ângulo = desvio da ponta simulada; a malha gira 40% disso

| teste | massa | lag na aceleração | overshoot após parar |
|---|---|---|---|
| parada lateral 0,25 m/s | peito | 7,9 mm / 6,7° | **16,0 mm / 13,3°** |
| | pelve | 7,9 mm / 7,2° | 16,0 mm / 14,3° |
| parada frontal 0,25 m/s | peito | 2,1 mm | 10,1 mm (axial, 0°) |
| giro 1,5 rad/s + parada | peito L/R | 9,5 / 10,5 mm | 15,5 / 14,9 mm (13,2° / 11,9°) |
| | pelve L/R | 10,9 / 9,8 mm | 15,4 / 16,1 mm (13,1° / 14,9°) |
| pulos 6 cm, 2,2 Hz | todas | — | 34,9 mm / 27–29° (no limite) |
| ressonância 3 cm, 1,75 Hz | todas | — | 35,0 mm / 27–29° (no limite) |
| parada lateral FORTE 1,5 m/s | todas | 34,9 mm | 35,0 mm / 27–29° (no limite) |
| giro FORTE 4 rad/s | todas | 31–35 mm | 35,0 mm / até 31,2° (cone 32°) |

### Inversões, penetração e clipping (somas em todos os quadros de todos os 8 testes)

| contagem | resultado | alvo |
|---|---|---|
| inversões (ponta atrás do pivô ou > 90°) | **0** | 0 |
| vértices da massa afundando no tronco | **0** | 0 |
| sobreposição massa L ↔ massa R | **0** | 0 |
| vértices da roupa dentro da massa (vizinhança 5×5 e busca completa) | **0** | 0 |
| vértices da massa furando a roupa | **0** | 0 |
| faixa da roupa abaixo do tronco | **0** | 0 |
| franja dentro da massa / do tronco | **0 / 0** | 0 |
| menor folga roupa→massa (3 mm nominal) | **1,88 mm** (giro forte) | > 0 |
| menor folga franja→massa | 2,18 mm (parada forte) | > 0 |

A folga mínima de 1,88 mm é bem maior que a flecha das cordas da malha
(0,64 mm nos segmentos, 0,31 mm nos anéis), então também não há penetração
entre vértices (no meio de triângulos).

### Custo de CPU (4 massas + franja)

- Deformação das massas, da roupa e do tronco: **GPU** (skinning), ~0 ms de CPU.
- Solver + franja em GDScript: **medido pelo executor** (`cost_solver_plus_strands`:
  média/p95/máx por teste, no relatório). Não foi possível medir aqui.
  Estimativa por contagem de operações: 16 passos de mola + 2 interpolações por
  quadro, mais 25 partículas × 4 sub-passos × 3 iterações → **ordem de 0,3–1 ms**.
  Se passar do seu orçamento: reduza `STRAND_SUBSTEPS`/`iterations` da franja
  (é o maior custo) ou porte `SpringPoint` para C++/GDExtension (é RefCounted puro).
- Medição de clipping (só quando ligada) é contada à parte (`cost_measurement_only`).

## Armadilhas encontradas

1. **Rotação pura afunda a massa no tronco.** Com `swing_rotation = 1` (osso só
   gira em torno do pivô), o giro forte produziu **73 vértice-quadros** da massa
   abaixo da superfície do tronco e a folga da roupa caiu para **0,43 mm**. Com
   0,4 de rotação + cisalhamento: 0 e 1,88 mm.
2. **Normais nulas nos polos** de uma grade UV (vértices coincidentes, triângulos
   degenerados) faziam o teste de clipping marcar folga 0 falsa. Solução: soldar
   normais dos polos e da costura (Python e GDScript).
3. **Parada brusca em velocidade de caminhada sempre bate no limite** a 1,75 Hz:
   a amplitude livre é v/ω = 1,5/11 ≈ 136 mm contra 35 mm de limite. Os limites
   fazem parte do desenho, não são falta de ajuste; por isso há testes "suaves"
   (0,25 m/s, sem saturar) e "fortes" (saturando, sem inversão).
4. **Amortecer a velocidade absoluta** cria arrasto permanente em movimento
   uniforme → amortecimento relativo ao alvo.
5. **Projetar a posição sem tirar a velocidade** faz a ponta grudar e depois
   disparar → só a componente que continua saindo do limite é removida.
6. **Sem sub-passos/interpolação** o alvo teleporta no 1º sub-passo; a
   frequência desviou 1,4% e o desvio cresce com k.
7. **Jolt é o padrão em projetos novos desde o 4.6** → `3d/physics_engine="GodotPhysics3D"`
   fixado em `project.godot` e impresso no relatório.
8. **Winding do Godot é horário** para faces frontais; com `CULL_DISABLED` a
   face "de trás" recebe a normal invertida e escurece. As grades são geradas
   (a,b,c)/(b,d,c) e a normal de CPU usa `(p2−p0)×(p1−p0)`.
9. **Quando o Skeleton3D recalcula poses globais** varia entre versões; o driver
   compõe `get_bone_pose` pela cadeia, sem depender disso.
10. **Esqueleto escalado** quebra spring bones (aviso também na doc do
    `SpringBoneSimulator3D`): mantenha `Skeleton3D` e ossos sem escala; a única
    escala é a de squash-and-stretch que o próprio driver escreve no osso de jiggle.
11. **`-s` em headless precisa do cache de `class_name`** → rode `--import` uma vez.
12. **Perder a gravidade compensada:** sem ela, 0,5 kg a 1,75 Hz cede 8 cm em repouso.

## Portar para outro rig

- Osso de jiggle com +Z apontando para fora da superfície (como aqui), sem escala.
- Pesos da massa: 0 na base → 1 a partir de ~metade da altura (`mass_weight`).
- Roupa justa: mesma topologia/pesos da pele, deslocada ≥ 2–3 mm; verifique com `ClipProbe`.
- Use `SpringPoint` + `JiggleLimits` + `JiggleParams` isoladamente; o driver só
  traduz âncora (pai × repouso) e escreve posição/rotação/escala do osso.

## Limitações conhecidas

- Os números deste README vêm do modelo de referência (ver aviso acima); o
  executor do Godot ainda precisa rodar uma vez para confirmar no motor e medir a CPU.
- No Godot, a sobreposição L↔R usa um elipsoide proxy; o modelo de referência usa a malha deformada completa.
- As massas não colidem com corpos do GodotPhysics (como todo spring bone); para
  isso, adicione colisores proxy no solver, como na franja.
