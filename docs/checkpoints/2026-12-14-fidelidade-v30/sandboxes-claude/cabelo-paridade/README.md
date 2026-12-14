# Sandbox de cabelo em mechas — Godot 4.7.2

Sandbox genérico e executável que mede abordagens para mechas de cabelo com física, sem explosão em poses inclinadas. A geometria é toda procedural (cabeça, pescoço, tronco, ombros e mechas): nenhum asset externo.

> **Status da execução:** o Godot **não** estava disponível (nem na rodada de paridade) no ambiente onde este pacote foi montado. **Nada foi executado no Godot.**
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
- Modo visual: abra o projeto e rode `main.tscn` sem argumentos (padrão: C_F2_v5). As teclas 1..9 trocam a configuração e R reinicia.
- Para reproduzir a porta (precisa só de gcc e Python 3): `python3 ref_port/run_reference_port.py results/reference_port && python3 tools/analyze.py results/reference_port`. Desde a rodada de paridade, ela usa o gatilho inelástico corrigido. As tabelas das seções v1–v5 abaixo foram medidas com o gatilho antigo. Diferenças: `parity/out/legacy_vs_fixed_quality.md` (nenhum veredito muda). Para reproduzir os números antigos: `HAIRREF_LEGACY_INELASTIC=1`.
- Requisito do analisador: Python 3, só biblioteca padrão.

## Critérios (escritos antes de rodar)

Estão em `THRESHOLDS.md` e `config/thresholds.json` (v1). Os hashes pré-execução ficam em `config/PRE_RUN_HASHES.txt`. `THRESHOLDS.md`, `thresholds.json` e `scenario.json` **conferem** com o hash pré-execução.
`configs.json` difere porque recebeu as iterações v2–v4 **anexadas**. As entradas v1 ficaram intactas: nas 3 configurações conferidas (A_vrm_naive, C_F2 e D_F2_process), a regressão reproduz byte a byte os CSVs v1, exceto a coluna de tempo de CPU.

Resumo: penetração ≤ 3 mm; dobra ≤ 60°; farpa (ponta livre vs vertical) ≤ 35°; settle ≤ 1,5 s; overshoot ≤ 0,25; jitter ≤ 0,1 mm/tick; invariância ao render ≤ 1 mm; olhos 0 amostras quando assentado e ≤ 5 % no total; franja com ≥ 10 mm de movimento; CPU no Godot ≤ 1,0 ms (média) e ≤ 2,0 ms (p99).
São 60 s contínuos desde t = 0, com pose ereta → de quatro → ereta → agachada → ereta → cabeça baixa → ereta → balanço → de quatro → ereta.

## Rodada de paridade — réplica × engine (C_F2_v3)

**Não havia Godot neste ambiente: a engine não foi executada aqui.** Os CSVs de engine da sua rodada também não estavam disponíveis.
Esta rodada entrega:
- o rastro por passo idêntico nas duas implementações (`scripts/main.gd --trace=…` e `ref_port/hairref.c`);
- a escada de isolamento;
- o comparador e o relatório;
- um experimento possível sem engine: a **réplica em float32**, emulando o `real_t` do Godot. Vector3, Basis e os Packed*Arrays são float32; os escalares do GDScript são double. A divisão é por componente e o `normalize` segue a fórmula do Godot.

Tolerâncias e escada foram pré-registradas antes de rodar (`parity/tolerances.json`, `parity/PARITY_TOLERANCES.md`, hash em `parity/PRE_RUN_HASHES.txt`, conferido: OK). Nenhum limiar de qualidade mudou.

### Desenho (práticas pesquisadas)
- **Rastro por passo para achar *onde* diverge, não só *se* diverge.** É o que fazem os testes de determinismo do Box2D/box3d (hash por passo) e o `JPH_ENABLE_DETERMINISM_LOG` do Jolt.
- **Mesmo binário e plataforma antes de comparar plataformas.** Determinismo double × double foi verificado: rastro idêntico bit a bit.
- **Ordem de contato e restrições fixa.** O solver Gauss-Seidel depende da ordem (Box2D). As duas implementações visitam mecha → raiz→ponta → subpasso → colisores 0..8 na mesma ordem; auditado linha a linha.
- **Precisão:** no Godot, o float do GDScript é 64-bit, mas Vector3 e Basis são 32-bit (documentação de *large world coordinates*). Daí a réplica float32.
- **Isolamento do contato:** voo livre, um colisor por vez, sem inelástico, completo.
- **Teste de sensibilidade (Lyapunov):** perturbação de 1 nm numa partícula, e de 1e-7 m (cerca de 1 ULP) em todas.

### Achado principal: o gatilho do contato inelástico dependia da precisão
- `cn = p − p_livre` incluía a **deriva de arredondamento da re-projeção de comprimento**, mesmo sem nenhum colisor empurrar.
- Em double essa deriva é cerca de 1e-17 m, abaixo do gatilho de 1e-9 m, e nada acontecia. Em float32 é de 7e-9 a 4e-8 m, acima do gatilho: a remoção de velocidade "para fora" disparava **sem contato e numa direção de ruído**.
- Rastro, L6, tick 1, mecha 1 k7, colisor −1 nas duas: velocidade de 0,200 m/s em double contra 0,665 m/s em float32. A divergência passa de 1 mm já no **tick 1**.
- Com o gatilho antigo, a réplica float32 reproduz o padrão que você mediu na engine. Dobra, settle, overshoot e balanço sobem sistematicamente (114,6 → 136,3°; 1,98 → 3,32 s; 1,99 → 7,02; 408 → 734 mm). Penetração e olhos cobertos assentados ficam iguais. **Isto é evidência por emulação, não prova na engine.**
- Na escada (gatilho antigo), L0 voo livre e L5 (todos os colisores **sem** inelástico) têm paridade de métricas. Qualquer degrau **com** inelástico (L1–L4, L6) diverge.

**Correção (nas duas implementações):**
- a remoção de velocidade só dispara quando um colisor ou a guarda **de fato empurrou** (soma de normal × profundidade dos empurrões);
- a direção usada é a **normal do contato**, não o deslocamento total;
- o modo antigo continua acessível (`HAIRREF_LEGACY_INELASTIC=1` na réplica, `--legacy_inelastic=1` na engine) para reproduzir os números históricos.

A correção também muda a **direção** da velocidade removida, de deslocamento para normal. Em double, isso altera números das configurações com inelástico (v3–v5) além da tolerância em várias delas, mas **nenhum veredito de qualidade muda**: ver `parity/out/legacy_vs_fixed_quality.md`. Na configuração de referência C_F2_v3, a mudança fica dentro da tolerância.

### Resultado (réplica double × réplica float32)
| degrau | gatilho antigo: métricas finais | corrigido: 1º passo > 1e-5 m | corrigido: > 1 mm | corrigido: métricas finais |
|---|---|---|---|---|
| L0 voo livre | PARIDADE | tick 14 | — | PARIDADE |
| L1 só cabeça | DIVERGE | tick 21 | — | PARIDADE |
| L2 só pescoço | DIVERGE | tick 12 | — | PARIDADE |
| L3 só tronco | DIVERGE | tick 12 | tick 25 | PARIDADE |
| L4 só ombros | DIVERGE | tick 5 | tick 28 | PARIDADE |
| L5 todos, sem inelástico | PARIDADE | tick 4 | tick 30 | PARIDADE |
| L6 referência | DIVERGE (8 de 10 métricas) | tick 5 | tick 30 | **PARIDADE** (dobra 114,3 × 114,3°, settle 1,983 × 1,983 s, overshoot 1,997 × 1,997, balanço 413,8 × 413,8 mm) |

**Veredito pela letra:**
- **Métricas finais: paridade** em todos os degraus, corrigido.
- **Paridade por passo (≤ 1e-5 m): NÃO**, em nenhum degrau, nem no voo livre (tick 14). O arredondamento float32 sozinho passa de 80 ULP em cerca de 14 ticks.
- O resíduo é **limitado e dissipativo**: volta a cerca de 1e-5 m nas poses paradas e só sobe a 1–4 mm nas transições rápidas.

**Resíduo isolado (L6, corrigido):**
- A primeira divergência > 1 mm (tick 30, mecha 13 k9) **não** tem troca de contato nessa mecha. É a ponta em chicote livre (cerca de 0,6 m/s): a diferença cresce continuamente de 6e-6 m (tick 19) para 1e-3 m (tick 31) e **reconverge para 1e-6 m em 3 ticks** quando a ponta assenta no tronco.
- Por subpasso (ticks 1–36) há 4 contatos rasantes que existem só num lado, com profundidade de 1,1e-7 m (1 ULP float32) ou de 5e-9 a 4e-6 m.
- É sensibilidade física limitada, sem gatilho espúrio.

**Todas as configurações (60 Hz, `parity/out/all_configs_parity.md`):**
- Corrigido: **todas as da família C** (com cone), inclusive as v5, ficam em paridade.
- Gatilho antigo: **todas** as configurações com inelástico divergem.
- Divergência residual (pela letra) em B e D: B_spring_si, D_cone_weak, D_F1, D_F2, D_F2_process, D_cone_weak_v2, D_F1_v2, D_F2_v2, D_F2_v2_process, B_spring_si_v3, D_cone_weak_v3, D_F1_v3, D_F2_v3, D_F2_v3_process e D_F2_v4.
  - Todas reprovam jitter com folga: de 0,38 a 30 mm, de 4× a 300× o limite. A maioria nunca assenta.
  - O que difere:
    - `settle` ∞ × finito (ou o contrário) em B_spring_si e na família D v1;
    - jitter com 1–5 % de diferença;
    - dobra, overshoot e penetração em B_spring_si_v3, D_*_v3 e D_F2_v4: até 18° e 0,74 mm.
  - **O conjunto de critérios reprovados é idêntico** entre double e float32 em todas as configurações, na mesma taxa.
- **Hipótese restante:** métricas mal condicionadas em sistemas que não assentam (pontas soltas batendo continuamente). Ela **não** se explica por ramos geométricos degenerados (antiparalelo e cone degenerado: 0 ocorrências) nem pelo atalho de identidade do `arc_rotate` (removê-lo não muda nada: `parity/out/arc_exact_experiment.md`).
- **Passo que separa:** o rastro por passo do D_F2 corrigido (réplica float32 × engine) para ver se a engine cai no mesmo lado.

### Auditoria de ordem e arredondamento (GDScript × C)
- **Mesma ordem de visita:** mechas em ordem de layout; subpassos; integração de todas as partículas; projeção raiz→ponta (cone → dobra → comprimento → deslize/colisão → guarda); velocidade PBD; VRM depois das molas; colisores 0..8.
- **Mesmos clamps e limiares:** `1e-9`, `1e-7`, `0,9999999`, cone, dobra, guarda. O único limiar abaixo da resolução float32 **com efeito discreto** era o gatilho inelástico, agora corrigido.
- **Diferenças de arredondamento que permanecem (documentadas, não corrigíveis por código):**
  - posições, normais e parâmetros armazenados em float32 na engine;
  - `sin`/`cos` do Godot (`Math::cos` em float) × libm;
  - essas diferenças são de 1 ULP por operação.

### Configuração que faltou na engine
**Não executada**: não havia engine aqui. O número dela continua **não confirmado**.
O script só roda as pendentes **depois** que o gate de paridade passar: `MISSING_CONFIGS="…"`.

### Comando
```bash
GODOT=/caminho/Godot_v4.7.2-stable_linux.x86_64 MISSING_CONFIGS="<a que deu timeout>" ./tools/run_parity_godot.sh
# relatório: parity/out/PARITY_REPORT.md   (gate: engine L6 × réplica double e float32)
# só a réplica (sem engine, precisa gcc):
python3 parity/run_parity_replica.py && python3 parity/report.py
```
- Uma engine por vez: o script é sequencial, e CPU só vale assim.
- A contenção invalida o tempo de CPU, não a paridade.

## Rodada v5 — dobra, settle e overshoot (pré-registrada)

**Godot não estava disponível neste ambiente: nada foi executado no Godot.** Os números vêm da porta de referência em C, com o mesmo analisador.
Pré-registro em `config/v5_prereg.json`, com hashes em `config/V5_PRE_RUN_HASHES.txt`, conferidos depois da rodada: todos OK. Os limiares v1 ficaram **inalterados**.
O pré-registro adicionou um critério aditivo, **C8 (balanço natural preservado)**: a mediana, entre as mechas longas, da extensão da ponta durante o balanço de cabeça precisa ser ≥ 50 % do valor de C_F2_v3 (407,7 mm), ou seja, ≥ 203,9 mm. O C8 só pode reprovar mais.

### O que mudou (técnicas de referência)
- **Colisores de preenchimento de vinco** (`crease_fillers`): esfera na nuca, esfera no alto das costas e duas cápsulas de trapézio. Transformam os vincos côncavos nuca/tronco e pescoço/ombro em declives. É prática comum adicionar colisores mínimos de esfera e cápsula (VRM, KawaiiPhysics, PhysBones). Eles também entram na medição de penetração, o que só endurece o C1.
- **Repouso pré-assentado** (`rest_predrape`): no spawn, cada segmento é empurrado para fora dos colisores e re-projetado no comprimento; a direção resultante vira o repouso. Ataca a causa medida na v1 (repouso atravessando o ombro).
- **Escala de inércia** (`inertia_alpha`): por subpasso, as partículas herdam a fração α do movimento rígido da cabeça sem que isso vire velocidade. O amortecimento passa a ser relativo a (1 − α)·v_raiz. Equivale ao *Inert* do Dynamic Bone, ao *Immobile* do PhysBones, ao *WorldDamping* do KawaiiPhysics, ao *World Velocity/Acceleration Scale* do Unity Cloth e ao *Linear/Angular Velocity Scale* do Chaos Cloth.
- **Amortecimento crítico** (ζ = 1, arrasto 2) **sem** reaplicar a dobra dentro do deslize. Na v4, essa reaplicação foi o que subiu o jitter.
- Armadilha documentada: o PhysBones registra jitter com *Immobile* alto no modo World, por isso α foi testado em 0,25, 0,5 e 0,75.

### Medições v5 (pior caso entre 30, 60 e 120 Hz)
| config | pen mm | dobra ° | farpa ° | settle s | overshoot | jitter mm | olhos % | franja mm | balanço mm (C8 ≥ 204) | reprova |
|---|---|---|---|---|---|---|---|---|---|---|
| C_F2_v3 (referência) | 0,00 | 114,6 | 2,9 | 1,98 | 1,98 | 0,004 | 0,9 | 68,2 | 408 | C2a C3 C4 |
| C_F2_v5_geom (preenchimento + repouso) | 0,07 | 90,2 | 26,6 | 2,12 | 2,25 | 0,005 | 0,8 | 68,2 | **512** | C2a C3 C4 |
| C_F2_v5 (α 0,5, ζ 1) | 0,06 | 81,5 | 26,6 | 1,85 | 2,17 | 0,008 | 0,0 | 35,8 | 86 | C2a C3 C4 C8 |
| C_F2_v5_a25 (α 0,25) | 0,08 | 74,6 | 26,6 | 2,38 | 2,21 | 0,013 | 0,1 | 49,6 | 167 | C2a C3 C4 C8 |
| C_F2_v5_a75 (α 0,75) | 0,05 | **69,5** | 26,6 | **1,22** ✓ | **0,79** | 0,008 | 0,0 | 18,5 | 61 | C2a C4 C8 |
| C_F2_v5_z07 (α 0,5, ζ 0,7) | 0,08 | 103,3 | 26,6 | 1,88 | 2,28 | 0,004 | 0,7 | 40,0 | 256 | C2a C3 C4 |
| C_F2_v5_process (controle) | 0,09 | 107,7 | 26,6 | 1,93 | 2,17 | 0,011 | 0,1 | 30,1 | 77 | inclui C5b (95,6 mm) |

### Veredito v5 (pela letra)
**Nenhuma configuração passa.** Pela regra 3, a mais próxima é **C_F2_v5_a75**: reprova C2a (69,5°), C4 (0,79) e C8 (61 mm). Ela **não** está aprovada.

### Teto honesto (melhor valor medido em v1–v5 e causa)
| critério | limite | melhor medido | config | causa |
|---|---|---|---|---|
| C2a dobra | ≤ 60° | **69,5°** | v5_a75 | Os vincos **persistentes** (60 ticks/s nos holds agachada e cabeça baixa na v3) sumiram com o preenchimento. Sobram **picos transitórios** no início das transições de 5, 30 e 48 s: 12–14 ticks por transição na v5_geom (mais 2–3 ticks/s no balanço) e 1–4 ticks na v5_a75. Ficam na lateral da nuca (espaço da cabeça y ≈ −0,10, z ≈ −0,11) e na frente do ombro, onde a cabeça gira rápido contra os colisores de preenchimento. |
| C3 settle | ≤ 1,5 s | **1,22 s ✓** | v5_a75 | **Fecha**, mas só com α = 0,75, que mata o balanço (C8 61 mm). Com α = 0,5 só reprovam as janelas de quatro (1,85 s). |
| C4 overshoot | ≤ 0,25 | **0,79** | v5_a75 | Em 0,5 s, a gravidade gira 60–80° no frame da cabeça (ereta ↔ de quatro ↔ agachada). A mecha precisa viajar fisicamente até o novo caimento, e o C4 conta esse balanço. Ele só cai quando a mecha é levada junto com a cabeça (α alto). |
| C8 balanço | ≥ 204 mm | 512 mm ✓ | v5_geom | Passa sem α. Qualquer α ≥ 0,25 aplicado à rotação da cabeça derruba o balanço para 61–167 mm. |

**Conflito medido (fronteira):** subindo α de 0 para 0,75, o balanço cai de 512 para 61 mm e o overshoot de 2,25 para 0,79. **Nenhuma combinação satisfaz C4 e C8 ao mesmo tempo.** C4 (como escrito) e C8 puxam em direções opostas. Resolver isso é decisão de critério (por exemplo, medir o overshoot contra a amplitude física da viagem, ou excluir as transições de reorientação da gravidade), não de ajuste. Fica para você decidir.

**Regressões da v5:**
- Farpa de 2,9° para 26,6°: ainda passa (≤ 35°), com margem menor. O repouso pré-assentado sobre o trapézio aponta mais para fora.
- CPU da porta cerca de +50 % (9 colisores em vez de 5).
- Franja de 68 para 18,5–49,6 mm com α: ainda passa (≥ 10 mm).

**Hipótese para uma v6 (não rodada; vedada pela regra "sem retune nesta rodada"):** escala de inércia separada por eixo, linear vs angular, como o vetor de escala do Chaos e a inércia linear/angular do Flax. O risco é afinar por eixo para este cenário específico (overfitting). Deve ser pré-registrada com um cenário de validação diferente.

### Comando (só a v5, mais rápido)
```bash
GODOT=/caminho/Godot_v4.7.2-stable_linux.x86_64 CONFIGS="C_F2_v3 C_F2_v5_geom C_F2_v5 C_F2_v5_a25 C_F2_v5_a75 C_F2_v5_z07 C_F2_v5_process" ./tools/run_all.sh
```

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

## Veredito v1–v4 (pela letra, porta de referência)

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
- Unity Dynamic Bone — ReadMe (Damping, Elasticity, Stiffness, Inert, curvas Distrib): https://g.freya.cat/unityprojects/plain/VRCSDK3AvatarsLegacy/Assets/Resources/DynamicBone/ReadMe.txt
- VRChat PhysBones (Immobile, Limit Type Angle/Hinge/Polar, Max Stretch): https://wiki.vrchat.com/wiki/Physbones
- VRChat PhysBones — documentação de criadores: https://creators.vrchat.com/common-components/physbones
- VRChat — relato de jitter com Immobile World alto: https://feedback.vrchat.com/bug-reports/p/physbones-jitter-with-imobile-type-world
- KawaiiPhysics — parâmetros físicos (Damping, Stiffness, WorldDampingLocation/Rotation): https://pafuhana1213.github.io/KawaiiPhysics-Portal/en/docs/parameters/physics
- KawaiiPhysics — curvas raiz→ponta (rigidez por segmento): https://pafuhana1213.github.io/KawaiiPhysics-Portal/en/docs/features/curve-editor
- Unity Cloth — World Velocity/Acceleration Scale: https://docs.unity3d.com/6000.4/Documentation/Manual/class-Cloth.html
- Unreal Chaos Cloth — Velocity Scale (linear/angular, fictitious angular): https://dev.epicgames.com/documentation/unreal-engine/node-reference/Dataflow/SimulationVelocityScaleConfig
- Unreal Chaos Cloth — amortecimento local vs global: https://dev.epicgames.com/documentation/unreal-engine/node-reference/Dataflow/SimulationDampingConfig
- Flax Engine — Cloth (Linear/Angular/Centrifugal Inertia, colisores esfera/cápsula): https://docs.flaxengine.com/manual/physics/cloth.html
- Godot — SpringBoneSimulator3D 4.6 (centro da simulação: mundo/nó/osso; curvas de rigidez/arrasto): https://docs.godotengine.org/en/4.6/classes/class_springbonesimulator3d.html
- Box2D — determinismo (ordem de contatos, multithread, multiplataforma): https://box2d.org/posts/2024/08/determinism/
- box3d-unity — teste de determinismo com hash por passo: https://raw.githubusercontent.com/Suvitruf/box3d-unity/dev/Documentation~/determinism-testing.md
- Jolt Physics — build e opções de determinismo (JPH_CROSS_PLATFORM_DETERMINISTIC, JPH_ENABLE_DETERMINISM_LOG): https://raw.githubusercontent.com/jrouwe/JoltPhysics/master/Build/README.md
- Gaffer On Games — Floating Point Determinism: https://gafferongames.com/post/floating_point_determinism
- Godot — Large world coordinates (float do GDScript 64-bit; Vector3 32-bit): https://docs.godotengine.org/en/4.2/tutorials/physics/large_world_coordinates.html
- Godot — float (Vector3 usa 32 bits por padrão): https://docs.godotengine.org/en/4.4/classes/class_float.html
- avian3d — teste de determinismo multiplataforma (cena caótica com solver de contato): https://docs.rs/crate/avian3d/0.6.0/source/src/tests/determinism_2d.rs
- GDQuest — simulação determinística (Godot não é determinístico entre plataformas): https://www.gdquest.com/library/glossary/deterministic_simulation
