# Sandbox: mão que agarra massa macia — rodada 2: contato que segura (Godot 4.7.2)

Sandbox genérico com mão procedural articulada e esferas/cápsula macias em XPBD. Toda a geometria é procedural; não há nenhum asset externo.

> **Status da rodada 2: NÃO EXECUTADA.** Não há Godot neste ambiente e, por instrução, ele não foi baixado. Não há **nenhuma** medição Godot da rodada 2; `results/` está vazio e o veredito de todos os critérios é **NÃO EXECUTADO**. O código foi revisado à mão, mas não foi compilado.
> Os números da rodada 1 citados abaixo são os que vocês mediram no engine. O que foi verificado aqui (cinemática, sinal de distância, topologia, análise de jiggle) roda em **portas Python** das funções, ficam em `tools/offline_check_*.py` e estão rotulados como tal.

## Comando exato

```sh
unzip hand_softmass_sandbox_r2_patch.zip -d ~/sandbox
cd ~/sandbox/hand_softmass_sandbox
godot --headless --path . --import
# 1) diagnóstico + ablação (sessão A, 60 s contínuos por variante; 14 variantes)
godot --headless --path . -s res://tools/run_ablation.gd -- --session=A --seconds=60 --out="$PWD/results"
# 2) validação oficial (r2): sessões A, B, C, 60 s contínuos cada, com rastro do 1º agarre
godot --headless --path . -s res://tools/run_sessions.gd -- --preset=r2 --trace --out="$PWD/results"
# (opcional) reproduzir a rodada 1 exata: --preset=r1
# atalho: GODOT=/caminho/do/godot ./run.sh   [tudo | ablacao | valida]
```

Saídas em `results/`:

| Arquivo | Conteúdo |
|---|---|
| `ablation.md`, `ablation.csv`, `ablation_<variante>.json` | Tabela de ablação |
| `trace_ablation_r1.csv`, `trace_ablation_r2.csv` | Rastro por subpasso do 1º agarre |
| `session_<X>_r2.json`, `cycles_r2.csv`, `verdict_r2.md`, `trace_<X>_r2.csv` | Validação r2 |

A ablação completa são 14 × 60 s em script. Para uma passada rápida de diagnóstico, use `--only=r1,r2,r1+contact_sign,r2-sem-thumb`.

## 1. Diagnóstico antes de corrigir

### 1a. O que a leitura do código e as conferências offline já estabelecem

| # | Achado | Evidência | Explica |
|---|---|---|---|
| D1 | **A resposta "atrás da face" da r1 atravessa a superfície.** Quando o eixo cai atrás do plano de uma face, a r1 empurra o triângulo por `r + dist` (até **2r**) num único subpasso, sem limite. | Código (`_collide_r1`). Conta em `offline_check_thumb_r1.py`: palma r = 12 mm → até **24,0 mm** por subpasso (5,8 m/s injetados); polegar → 20 mm. O **máximo medido na r1 foi 24,0 mm**, e a mediana de 22,7 mm fica na faixa r…2r da palma e do polegar. | Penetração; volume (até 610 %) e strain (12×) pela energia injetada; overshoot de força, porque a estimativa `m·pen/h²` inclui esses empurrões. |
| D2 | **Realimentação positiva depois que o eixo entra.** Na r1, um eixo atrás de face com `dist ≥ r` é **ignorado**: sem empurrão, `gap` lido como 1e9 e força ≈ 0. O controlador então fecha em velocidade máxima até o limite articular. | Código (`_collide_r1` + `control`). | "Dedos fecham até perto do centro". Também significa que a métrica r1 **pulava** esses casos: os 22,7 mm medidos são **cota inferior**. |
| D3 | **O polegar da r1 não se opõe aos dedos.** Ele fecha na mesma direção (+Z) que os dedos, então o aperto empurra a massa para trás, sem nada que a segure. | `offline_check_thumb_r1.py`: direção de fechamento do polegar (0,81, −0,05, **0,58**) e do dedo médio (0,0, 0,38, **0,93**), sem oposição em Z. | Slip mediano de 109 mm e massa perdida após o 1º agarre. Pega estável exige forças opostas dentro dos cones de atrito (force closure; [ver base](https://doi.org/10.1371/journal.pcbi.1000538.g001)). |
| D4 | O teste de sinal por plano de face é local e falha em regiões côncavas (amassadas). | `offline_check_sign.py`: na esfera amassada, o teste r1 erra 2 pontos perto da superfície. O teste r2 acerta 1500/1500 nas duas malhas (verdade por paridade de raio). | Classificação errada → empurrão no sentido errado (agrava D1). |

### 1b. O que só o rastro e a ablação no engine decidem

`trace_ablation_r1.csv` traz **uma linha por subpasso** do primeiro agarre de cada mão (aproximar → fechar → segurar → 1 s de transporte). Cada linha tem:

- deslocamento máximo e erro de volume **depois de cada estágio**: `pred`, `edges`, `strain`, `vol`, `ground`, `coll`;
- para cada dígito e para a palma: força bruta e filtrada, flexão, folga com sinal eixo→superfície (`*_clear_mm`, negativa = penetração), eixo dentro do corpo, maior empurrão e contagem de empurrões "atrás da face" da r1.

Hipóteses, com a assinatura que as confirma ou derruba:

| Hipótese | Assinatura no rastro r1 | Variante que isola |
|---|---|---|
| H1 Penetração nasce no **contato** (D1) | No subpasso em que `*_clear_mm` cai abaixo de −r: `*_behind_r1 > 0`, `dx_coll_mm` próximo de 2r, salto de `volerr_coll` | `r1+contact_sign` resolve? `r2-sem-contact_sign` volta a falhar? |
| H2 Penetração nasce no **fechamento** (D2) | Depois de `*_inside`/clear < −r: `*_theta` sobe a cada subpasso com `*_F_ctrl` ≈ 0 | `r2-sem-inside_backoff` |
| H3 Explosão nasce na **restrição de volume** | Saltos em `volerr_vol`/`dx_vol_mm` **antes** de qualquer anomalia em `coll` | `r2-sem-vol_max_dx`, `r2-sem-volume_K` |
| H4 **Tunelamento por subpasso grande** | `clear_mm` passa de > 0 a < −r num subpasso **sem** `behind_r1` antes | `r2-sem-adaptive_substeps` |
| H5 Perda de massa por **geometria do polegar** (D3) | Penetração já sob controle (`r1+contact_sign`) e slip/retenção ainda falham | `r2-sem-thumb`, `r1+thumb` |
| H6 Overshoot por **estimativa de força** | Picos de `*_F_raw` coincidem com `behind_r1`/`dx_coll` | `r2-sem-force_est` |

As previsões P1–P6 da ablação foram registradas **antes** de rodar, no adendo do `CRITERIA.md`.

## 2. Correções (cada uma é uma flag; `r1` = todas desligadas)

| Flag (r1 → r2) | O quê | De onde vem |
|---|---|---|
| `contact_sign`: `face_plane` → `pseudonormal` | Dentro/fora decidido pela **feição globalmente mais próxima** do eixo (face, aresta ou vértice), com a **pseudonormal ponderada por ângulo**. Fora: empurra a superfície para longe do eixo, triângulo a triângulo. Dentro: **não empurra através**; marca o dígito e ele recua. | Bærentzen e Aanæs mostraram que a pseudonormal ponderada por ângulo permite discriminar pontos dentro e fora da malha, inclusive quando a feição mais próxima é aresta ou vértice, onde a normal não está definida porque a superfície não é C1 contínua. Há também um análogo em haptics: ao pressionar um obstáculo, o usuário pode ficar mais perto de outra superfície que não a da penetração original, e nesse "pop-through" a direção de penetração deixa de ser única. |
| `max_corr_frac`: 0 → 0,5 | Correção de contato por subpasso limitada a 0,5·r. O restante fica para o próximo subpasso. | No algoritmo de [regiões livres de colisão convexas](https://arxiv.org/pdf/2607.26901), todo vértice que excede o passo máximo permitido a partir da posição inicial é projetado de volta ao limite. |
| `vol_max_dx`: 0 → 2 mm; `volume_K`: 0 → 5·10⁵ Pa | A restrição global de volume ganha compliance (V0/K) e deslocamento máximo por subpasso. | XPBD com compliance ([Macklin 2016](https://arxiv.org/pdf/2610.09822)); limitação de deslocamento, como acima. |
| `strain_limit`: 0 → 0,30 | Projeção dura só acima de 1,3·L0. | Na técnica de strain limiting, um modelo elástico padrão cuida das deformações pequenas e um limite duro, imposto por projeção, cuida das grandes ([Provot 1995](https://graphicsinterface.org/wp-content/uploads/gi1995-17.pdf)). **Aviso:** 0,30 < 0,35 (limiar do 3c). O 3c passa em parte por construção; ver `r2-sem-strain_limit`. |
| `adaptive_substeps`: 4 → 4…12 | Subpassos suficientes para que nenhuma cápsula ande mais que 0,25·r_min por subpasso. | Macklin et al. observam que n passos pequenos com uma iteração cada são mais eficazes que um passo grande com n iterações; na documentação do XPBD do Cinema 4D, com mais subpassos a colisão entre dois frames é detectada e calculada corretamente. |
| `thumb`: `r1` → `opposed` (+ apoio passivo da palma) | Polegar com base atrás que fecha contra os dedos, mais uma cápsula de apoio na base da palma. Geometria escolhida por varredura em `offline_check_reach.py`: toca S/M/L só depois de 15 % do fechamento (S em 87 %, M em 61 %, L em 39 %) e pelo lado de trás. | Force closure: pela lei de Coulomb, dois contatos produzem force closure quando a componente normal das forças excede μ vezes a tangencial. |
| `force_est`: `substep` → `frame` | O controlador usa a força média do frame anterior, em vez do pico do subpasso. | Reduz o ruído que gerava overshoot (H6). |
| `inside_backoff`: off → on | Eixo dentro do corpo → o dígito **abre** em vez de seguir fechando. O dedo visível fica na superfície, como um proxy. | No god-object, fora do objeto o proxy e o ponto da interface coincidem; quando o ponto penetra, o god-object fica restrito à superfície ([Zilles e Salisbury 1995](https://cs277.stanford.edu/resources/papers/Zilles1995.pdf)). |

Robustez de contato em cloth segue a mesma linha: alguns métodos resolvem colisões iterativamente e acionam um fail-safe quando estoura um limite de iterações. Aqui o equivalente é o recuo do dígito. Do lado dos jogos, um projeto inspirado no Hand Physics Lab relata que era difícil pegar objetos sem atravessá-los, objetos escorregavam das mãos ao menor ângulo e objetos pequenos passavam entre as caixas de colisão dos dedos, que é a mesma família de falhas da rodada 1.

**Critérios:** inalterados (`src/criteria.gd` não foi tocado).

**Mudança de procedimento de medida:** a penetração agora é medida com sinal correto. É igual ou mais estrita que a r1, porque a r1 pulava eixos fundos. A métrica r1 continua no CSV (`*_r1metric_mm`). Tudo isso está no adendo do `CRITERIA.md`.

## 3. Medições

**Rodada 2: nenhuma.** O veredito sai de `results/verdict_r2.md`, aplicando `src/criteria.gd` pela letra (100 % dos ciclos, ciclo sem medição = falha).

Rodada 1 (medido por vocês, para referência):

| Métrica | Mediana | Máximo | Limiar |
|---|---|---|---|
| Penetração ao fechar/segurar | 22,7 mm | 24,0 mm | 0,5 mm |
| Overshoot de força | 5,0× | | 1,5× |
| Erro de volume ao segurar | 47 % | 610 % | 2 % |
| Slip | 109 mm | | 10 mm |
| Strain de aresta | 12,4× | | 0,35 |
| Jiggle | 3,58 Hz | | 4–11 Hz |

## 4. Veredito

**NÃO EXECUTADO** para todos os critérios da rodada 2.

## 5. Custo: teto e porta nativa

- **Teto medido:** só o da rodada 1, por vocês: "ordens de grandeza acima de 1 ms" em script. O valor exato está no `session_*.json` de vocês, e eu não tenho esse arquivo.
- **Sem número prometido para a rodada 2.** Por desenho, ela custa **mais** por frame em script: pelo menos 5 subpassos (até 12 no transporte rápido), busca da feição global com pseudonormal e duas métricas de penetração por frame (cronometradas à parte, fora de `step`). Espero que 5b/5c **falhem** em GDScript.
- **Desenho da porta nativa (GDExtension, C++):**
  - **Migra para C++:** o `GraspWorld.step` inteiro como **uma** chamada por frame. Isso inclui `SoftMass.predict/solve_edges/solve_strain_limit/solve_volume/solve_ground/gather_candidates/_collide_r2/end_substep/update_shape_match`, mais `ProcHand.compute_capsules/begin_substep/control` (rodam por subpasso e cruzar a fronteira script↔C++ por subpasso anularia o ganho). A medição (`measure_contacts_signed`) migra junto, mas com timer próprio.
  - **Fica em GDScript:** o roteiro (`lane.gd`), critérios, sessões, runners, análise de jiggle e a demo.
  - **Dados:** SoA em `PackedFloat32Array`, adjacência CSR (já é assim), candidatos por cápsula por frame (já é assim). A API mantém as mesmas propriedades lidas pelo script.
  - **Render:** atualização de região do vertex buffer no RenderingServer, em vez de `clear_surfaces`.
  - **Validação da porta:** o mesmo runner, rodando lado a lado `r2-script` e `r2-nativo` com a mesma semente. Exige igualdade das métricas dentro de tolerância antes de aceitar qualquer número de custo.

## 6. Tetos honestos

- **Nada da rodada 2 rodou.** Erros de sintaxe ou API do GDScript 4.7 só aparecem ao abrir o projeto.
- **Polegar oposto:** a geometria vem de cinemática offline com esferas rígidas. Na massa macia, os pontos de contato mudam. Para a S, o polegar só toca em 87 % do curso, uma margem pequena até o limite articular.
- **Esfera L (r 65 mm):** a pega por cima pode continuar falhando em 3a/3b. Se falhar, é limite da pega, e é reportado assim.
- **Jiggle (3,58 Hz na r1):** não recebeu correção dedicada. A hipótese é que a explosão contaminou a medida. Se continuar fora de 4–11 Hz com a r2 estável, a causa provável é o modo local acoplado ao volume global. Nesse caso fica como limite medido; o desenho de 7 Hz não foi reajustado para caber no critério.
- **Força medida** é impulso de contato por subpasso: aproximação de PBD.
- **Métricas de bojo e cratera:** dependem dos vértices marcados como contato. A marcação agora vem da métrica com sinal, então esses números não são comparáveis um a um com os da r1.

## Estrutura

```
CRITERIA.md (r1 + adendo r2 com previsões)   README.md   run.sh   project.godot
src/criteria.gd        limiares (inalterados)
src/soft_mass.gd       massa macia; _collide_r1 (mantido p/ ablação) e _collide_r2; métricas r1 e com sinal
src/proc_hand.gd       mão; polegar r1/oposto + apoio; força por frame; recuo
src/grasp_world.gd     subpassos (fixos/adaptativos) + rastro por estágio
src/lane.gd            roteiro contínuo + métricas por ciclo
src/session.gd         presets r1/r2, sessões A/B/C
src/jiggle_analysis.gd
tools/run_sessions.gd  validação (--preset, --trace)
tools/run_ablation.gd  ablação + rastro r1/r2
tools/offline_check_*.py  conferências fora do Godot (rotuladas)
scenes/demo.tscn|gd    demo visual (preset r2)
```

## Fontes

- Bærentzen e Aanæs, pseudonormal ponderada por ângulo: https://orbit.dtu.dk/en/publications/pseudo-normals-for-signed-distance-computation/ · https://backend.orbit.dtu.dk/ws/portalfiles/portal/3977815/B_rentzen.pdf
- Bridson, Fedkiw e Anderson, colisões robustas em cloth: https://www.cs.ubc.ca/~rbridson/docs/cloth2002.pdf
- Harmon et al., colisões simultâneas (fail-safe): https://dx.doi.org/10.1145/1360612.1360622
- Provot 1995: https://graphicsinterface.org/wp-content/uploads/gi1995-17.pdf · Wang et al., strain limiting: https://escholarship.org/content/qt2qf676hh/qt2qf676hh.pdf?t=rbq03s
- Zilles e Salisbury, god-object: https://cs277.stanford.edu/resources/papers/Zilles1995.pdf · Ruspini 2001: https://ai.stanford.edu/manips/publications/pdfs/Ruspini_2001_JRS.pdf · proxy/HIP: https://arxiv.org/pdf/2010.03169
- Macklin et al., Small Steps: https://diglib.eg.org/items/322424d5-a24f-490a-a6bb-542233852032/full · XPBD (equação com compliance): https://arxiv.org/pdf/2610.09822
- Limite de passo por vértice (Convex Collision-Free Regions): https://arxiv.org/pdf/2607.26901
- Cinema 4D, XPBD (subpassos, clamps): https://help.maxon.net/c4d/2023/en-us/Content/html/OPBDSCENE-PBDSCENE_GROUP_XPBDPROPERTIES.html
- Force closure com atrito: https://doi.org/10.1371/journal.pcbi.1000538.g001
- Mãos físicas em VR, inspirado no Hand Physics Lab: https://courses.cs.washington.edu/courses/cse493v/25wi/public/report_11.pdf
- Rodada 1 (mantidas): Müller 2005 (shape matching), Macklin 2014 (atrito/FleX), Catto GDC 2011, Meta Touch Hand Grab, Ericson (ponto mais próximo em triângulo). URLs no histórico do projeto e nos comentários do código.
