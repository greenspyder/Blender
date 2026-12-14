# Sandbox de cabelo em mechas — Godot 4.7.2

Sandbox genérico e executável que mede abordagens para mechas de cabelo com física, sem explosão em poses inclinadas. A geometria é toda procedural (cabeça, pescoço, tronco, ombros e mechas): nenhum asset externo.

> **Status da execução:** o Godot **não** estava disponível no ambiente onde este pacote foi montado. **Nada foi executado no Godot.**
> Os números abaixo vêm de uma **porta de referência em C** (`ref_port/hairref.c`). Ela espelha linha a linha `scripts/hair_sim.gd` + `scripts/body_rig.gd`, usa o mesmo cenário de 60 s e passa pelo **mesmo analisador**.
> Eles medem o **algoritmo**, não o Godot. O C7 (CPU no Godot) não foi avaliado, e o float32 do Godot pode diferir um pouco do double da porta.
> O veredito Godot só existe depois de rodar o comando da seção "Como rodar".

## Como rodar (comando exato)

```bash
unzip hair_strand_sandbox_godot472.zip -d hair_sandbox && cd hair_sandbox
GODOT=/caminho/Godot_v4.7.2-stable_linux.x86_64 ./tools/run_all.sh
# Windows:
# powershell -ExecutionPolicy Bypass -File tools\run_all.ps1 -Godot "C:\...\Godot_v4.7.2-stable_win64_console.exe"
```

- O script roda cada configuração em `--headless --fixed-fps {30,60,120}` com física fixa de 60 Hz. Depois roda a escala de custo (1×, 2×, 4× e 8× mechas).
- Saídas: `results/godot/*.csv`, `*.meta.json`, `summary.json` e `summary.md`.
- Subconjunto rápido: `CONFIGS="C_F2_v2 C_F2_v3" ./tools/run_all.sh`.
- Modo visual: abra o projeto e rode `main.tscn` sem argumentos. As teclas 1..9 trocam a configuração e R reinicia.
- Para reproduzir a porta (precisa só de gcc e Python 3): `python3 ref_port/run_reference_port.py results/reference_port && python3 tools/analyze.py results/reference_port`.
- Requisito do analisador: Python 3, só biblioteca padrão.

## Critérios (escritos antes de rodar)

Estão em `THRESHOLDS.md` e `config/thresholds.json` (v1). Os hashes pré-execução ficam em `config/PRE_RUN_HASHES.txt`. `THRESHOLDS.md`, `thresholds.json` e `scenario.json` **conferem** com o hash pré-execução.
`configs.json` difere porque recebeu as iterações v2–v4 **anexadas**. As entradas v1 ficaram intactas: nas 3 configurações conferidas (A_vrm_naive, C_F2 e D_F2_process), a regressão reproduz byte a byte os CSVs v1, exceto a coluna de tempo de CPU.

Resumo: penetração ≤ 3 mm; dobra ≤ 60°; farpa (ponta livre vs vertical) ≤ 35°; settle ≤ 1,5 s; overshoot ≤ 0,25; jitter ≤ 0,1 mm/tick; invariância ao render ≤ 1 mm; olhos 0 amostras quando assentado e ≤ 5 % no total; franja com ≥ 10 mm de movimento; CPU no Godot ≤ 1,0 ms (média) e ≤ 2,0 ms (p99).
São 60 s contínuos desde t = 0, com pose ereta → de quatro → ereta → agachada → ereta → cabeça baixa → ereta → balanço → de quatro → ereta.

## Pesquisa: como outros sistemas fazem e o que foi aproveitado

| Prática observada | Onde | Uso aqui |
|---|---|---|
| Spring bone em cadeia com colisores próprios (esfera/cápsula/plano), fora do servidor de física | Godot `SpringBoneSimulator3D` / `SpringBoneCollision3D`; VRM; KawaiiPhysics | O corpo usa colisores analíticos de esfera e cápsula, sem PhysicsServer |
| Colisão e deslize feitos **em ordem**, dentro do passo do modificador | Godot `SpringBoneCollision3D` | Projeção raiz→ponta: cone → comprimento → colisão (v2+: deslize com re-comprimento) |
| Parâmetros sem unidade (stiffness, dragForce, gravityPower, hitRadius) que mudam com a escala do modelo | VRM 0.x / three-vrm | Linha de base `A_vrm_naive`. As abordagens novas usam unidades SI (Hz, ζ, 1/s, m) |
| Limite de ângulo por osso relativo ao pai ("menor valor = mais errático") | KawaiiPhysics `LimitAngle`; SPCRJointDynamics | Cone relativo ao repouso local (v1) + limite de dobra relativo ao pai (v2+) |
| Só esferas e cápsulas, "para desempenho"; tethers contra esticar | Unity Cloth | Colisores mínimos (5 fixos, custo por mecha constante) |
| Restrições de forma global/local + comprimento + colisão de cápsula para manter o penteado | TressFX / Tomb Raider; Han & Harada 2012 | Alvo de repouso local (forma local) com mola SI |
| Follow-The-Leader para inextensibilidade barata, raiz→ponta | Müller et al. 2012 (FTL) | Comprimento projetado raiz→ponta |
| Muitos subpassos pequenos com 1 iteração em vez de 1 passo grande com várias | Macklin et al. 2019 "Small Steps"; XPBD | 4 subpassos de 1/240 s |
| Física em tick fixo; render interpolado; nunca mover objetos físicos em `_process` | Godot: interpolação de física; jitter/stutter | Solver em `_physics_process`; controles `*_process` medem a armadilha |

## Medições (porta de referência C; pior caso entre 30, 60 e 120 Hz)

| config | pen mm | dobra ° | farpa ° | settle s | overshoot | jitter mm | olhos % | franja mm | invar. mm | reprova |
|---|---|---|---|---|---|---|---|---|---|---|
| A_vrm_naive (VRM ingênuo) | **133,9** | 53,6 | 19,1 | 0,72 | 0,57 | 0,000 | 57,2 | 40,4 | 0 | C1 C4 C6a C6b |
| B_spring_si (mola SI, sem limite) | 0 | 180 | **165** | não assenta | 2,96 | 1,11 | 56,8 | 68,0 | 0 | 7 critérios |
| C_spring_cone (mola SI + cone 25°) | 0 | 118,9 | 3,1 | 2,05 | 7,61 | 0,057 | 56,6 | 61,1 | 0 | C2a C3 C4 C6a C6b |
| D_cone_weak (só cone, mola fraca na raiz) | 0,14 | 119,2 | 46,0 | 5,17 | 1,48 | 0,52 | 61,1 | 64,3 | 0 | 7 critérios |
| C_F1 (franja: cone rígido 8°) | 0 | 118,9 | 3,1 | 2,05 | 7,61 | 0,057 | **56,2** | **26,0** | 0 | C2a C3 C4 C6a C6b |
| C_F2 (franja: rigidez assimétrica + guarda de rosto) | 0 | 118,9 | 3,1 | 2,05 | 7,61 | 0,057 | **0,9** | **68,3** | 0 | C2a C3 C4 |
| C_F2_v2 (+deslize, dobra 40°, amortecimento na raiz) | 0 | 113,7 | 2,9 | 1,98 | 1,92 | 0,004 | 0,8 | 67,6 | 0 | **C2a C3 C4** |
| C_F2_v3 (+contato inelástico) | 0 | 114,6 | 2,9 | 1,98 | 1,98 | 0,004 | 0,9 | 68,2 | 0 | C2a C3 C4 |
| C_F2_v4 (+dobra no deslize, ζ = 1) | 0 | 108,1 | 2,9 | **1,23** | 3,82 | 0,194 | 0,1 | 68,2 | 0 | C2a C4 C5a |
| D_F2_v4 | 0 | 122,3 | 161,8 | não assenta | 1,08 | 29,6 | 17,4 | 68,2 | 0 | 7 critérios |
| C_F2_process (controle: solver em `_process`) | 0 | 122,4 | 3,4 | 3,23 | 7,89 | 0,057 | 1,0 | 64,0 | **384,9** | inclui C5b |
| C_F2_v4_process (controle) | 0 | 117,4 | 3,2 | 2,00 | 3,82 | 0,194 | 0,3 | 61,0 | **126,4** | inclui C5b |

A tabela completa, com as 33 execuções × 3 taxas, está em `results/reference_port/summary.md`. A rodada v1 original, feita com o binário pré-registrado, está em `results/reference_port_v1/summary.md`.

**Custo (porta C, double; não representa o GDScript):** é linear, cerca de 0,005–0,006 ms por mecha por tick. C_F2_v2 com 31 mechas dá ≈ 0,15 ms e com 248 mechas ≈ 1,2 ms. Cada mecha tem 10 partículas, 4 subpassos e 5 colisores.
**O teto no Godot (C7) não foi medido.** Por experiência, GDScript costuma ser uma a duas ordens de grandeza mais lento que C. Isso é **estimativa, não medição**. O `run_all.sh` mede o teto real e interpola o número de mechas viável a 1,0 ms.

## Veredito (pela letra, porta de referência)

**Nenhuma configuração passa.** Pela regra 3, a **mais próxima é C_F2_v2**. Ela reprova C2a (dobra 113,7° > 60°), C3 (settle 1,98 s > 1,5 s) e C4 (overshoot 1,92 > 0,25) e passa em todo o resto.
Ela **não** está aprovada. Também não há veredito Godot.

### O que as medições mostram
1. **A explosão em farpas tem causa identificada.** O repouso autorado das mechas laterais atravessa a cápsula do ombro. No 1º subpasso, a correção de colisão (~4 cm em 1/240 s) vira cerca de 10 m/s de velocidade PBD, e a mecha enrola para cima em 2 ticks.
   Com a mola em frame local (estilo VRM/cadeia), a deflexão se propaga para todos os filhos, e a mecha inteira fica espetada (farpa de até 165° em B).
2. **O cone limita a farpa, mas não a dobra.** Com cone de 25° (C), a farpa cai de 165° para 3° e o jitter de 1,1 para 0,06 mm. As dobras de 108–119° continuam: aparecem em vincos côncavos (nuca/tronco, topo do ombro), onde a colisão final vence o limite.
3. **Só limites, sem mola (D), não basta.** A configuração nunca assenta (> 5 s) e deixa a ponta solta (farpa 46–162°).
4. **Franja: rigidez assimétrica + plano de guarda resolve sem congelar.** A cobertura dos olhos cai de ~57 % para 0,1–0,9 %, e a franja ainda se move 68 mm no balanço.
   O cone rígido de 8° (F1) **congela** (26 mm) e **ainda cobre** os olhos (56 %), porque o cone é relativo ao repouso local, que gira junto quando a raiz cede.
5. **Física fixa é obrigatória.** Rodar o solver em `_process` muda o resultado assentado em 126–385 mm entre 30 e 120 Hz. Em `_physics_process`, a diferença é 0,00 mm.
6. **O VRM ingênuo não explode, mas atravessa o corpo** (134 mm de penetração) e segura o penteado rígido.

### Recomendação técnica (para validar no Godot)
- Base: **C_F2_v2**. Mola SI de 3 → 1 Hz com ζ 0,7 e amortecimento relativo à raiz; cone de 25° em relação ao repouso local; dobra máxima de 40° em relação ao pai; colisão com 2 iterações de deslize; franja com rigidez assimétrica ×5 e plano de guarda acima da caixa dos olhos.
- **Não deixe o repouso autorado cruzar colisores** (refaça a pose da mecha ou adicione um passo de pré-resolução no spawn/teleporte). Foi a maior fonte de explosão medida.
- Os bloqueios que restam são (a) vincos côncavos, que pedem mais segmentos, colisão por segmento ou colisor de nuca arredondado, e (b) acomodação. O ζ = 1 (v4) leva o settle para 1,23 s, mas sobe o jitter para 0,19 mm.
  O critério C4, como escrito, também conta o balanço natural da transição de 0,5 s contra o deslocamento final: mechas com 4–9 cm de deslocamento final balançam 2–4× isso.
  Qualquer mudança de limiar precisa ser uma decisão explícita (v2 dos limiares), não um ajuste silencioso.
- Para produção, porte o laço para C++ (GDExtension) ou avalie o `SpringBoneSimulator3D` nativo: em GDScript, o C7 deve ser o gargalo.

## Iterações (todas com os limiares v1, sem alteração)
- **v1:** pré-registrada.
- **v2:** deslize na colisão + dobra 40° + amortecimento na raiz. Motivo: o diagnóstico da v1 mostrou esticamento de 90 % e mechas dobradas no ombro.
- **v3:** contato inelástico. Motivo: injeção de velocidade pela correção de colisão.
- **v4:** dobra dentro do deslize + amortecimento crítico. Motivo: vincos e settle. Melhorou o settle e piorou o jitter.
- Parei na v4 de propósito: continuar ajustando contra os mesmos limiares vira overfitting.

## Arquivos
- `scripts/body_rig.gd`: corpo cinemático e colisores.
- `scripts/hair_sim.gd`: solver.
- `scripts/main.gd`: cenário, log CSV e visual.
- `ref_port/hairref.c` e `ref_port/run_reference_port.py`: porta de referência.
- `tools/analyze.py`: analisador comum.
- `tools/run_all.sh` / `tools/run_all.ps1`: execução no Godot.
- `results/reference_port/metrics/*.metrics.csv.gz`: métricas por tick de cada execução.
- Os CSVs completos (pontas por mecha) não vão no zip por tamanho; são regenerados de forma determinística pelo comando da porta.

## Fontes
- Godot — SpringBoneSimulator3D: https://docs.godotengine.org/en/4.5/classes/class_springbonesimulator3d.html
- Godot — SpringBoneCollision3D (colisão e deslize em ordem; aviso sobre escala): https://docs.godotengine.org/pt-br/4.x/classes/class_springbonecollision3d.html
- Godot — JointLimitationCone3D (ChainIK3D): https://docs.godotengine.org/de/4.x/classes/class_jointlimitationcone3d.html
- Godot — Interpolação de física: https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html
- Godot — Jitter, stutter e input lag: https://docs.godotengine.org/en/stable/tutorials/rendering/jitter_stutter.html
- three-vrm — parâmetros do spring bone VRM 0.0: https://pixiv.github.io/three-vrm/docs/interfaces/types-vrm-0.0.SecondaryAnimationSpring.html
- three-vrm — spring bones em modelos escalados: https://pixiv.github.io/three-vrm/docs/documents/spring-bones-on-scaled-models.html
- KawaiiPhysics — LimitAngle: https://pafuhana1213.github.io/KawaiiPhysics-Portal/en/docs/parameters/limits
- KawaiiPhysics — colisões: https://pafuhana1213.github.io/KawaiiPhysics-Portal/en/docs/features/collision-setup
- SPCRJointDynamics (limite de ângulo, colisores esfera/cápsula): https://github.com/SPARK-inc/SPCRJointDynamicsUE4
- Unity Cloth (só esfera/cápsula por desempenho; tethers): https://docs.unity.com/en-us/engine/current/manual/physics-section/physics-overview/class-cloth
- TressFX / Tomb Raider (forma global/local, comprimento, cápsulas): https://www.slideshare.net/slideshow/hair-intombraider-final/20208628
- Han & Harada 2012, Real-time Hair Simulation with Efficient Hair Style Preservation: https://giordi91.github.io/papers/Real-timeHairSimulationwithEf%EF%AC%81cientHairStylePreservation.pdf
- Müller et al. 2012, Fast Simulation of Inextensible Hair and Fur (FTL): https://matthias-research.github.io/pages/publications/FTLHairFur.pdf
- Macklin et al. 2016, XPBD: https://matthias-research.github.io/pages/publications/XPBD.pdf
- Macklin et al. 2019, Small Steps in Physics Simulation: https://diglib.eg.org/handle/10.1145/3309486-3340247
- Hällman 2011, Simulation and Visualization of Hair for Real-Time Games (Chalmers): https://www.cse.chalmers.se/~uffe/xjobb/Simulation%20and%20Visualization%20of%20hair%20for%20Real-Time%20Games.pdf
