# Two-Body Control Axis — sandbox genérico (Godot 4.7.2)

Sandbox que desenha e mede um esquema de controle direto de dois corpos articulados por um único ponteiro:

1. **eixo contínuo de balanço α ∈ [0,1]** (quem se move com o input), com a posição relativa B−A como alvo;
2. **controles valor+faixa** (um controle define o valor manual e o envelope [min,max] do automático);
3. **ritmo dinâmico** do corpo B modulado pela intensidade do arraste, com histerese;
4. **agência dividida** visível na UI sem tutorial;
5. **critérios declarados antes** (`results/criteria_predeclared.md`).

Corpos procedurais (cadeias Verlet), nenhum asset externo, nenhum conteúdo de produto.

> **Estado da validação:** não havia Godot neste ambiente, então **o bench Godot NÃO foi executado**. Todas as medições
> abaixo vêm de `tools/reference_sim.py`, uma porta 1:1 dos mesmos algoritmos em Python. CPU (C10) **não medido**.
> A aprovação final depende de rodar o bench no Godot (comandos no fim).

---

## Pesquisa: como outros sistemas fazem e o que isso mudou no desenho

| Tema | O que as referências fazem | Decisão aqui |
|---|---|---|
| Dividir controle entre duas "vontades" | Controle compartilhado em teleoperação é formalizado como **mistura de políticas** `(1−α)U + αP` com uma função de arbitragem α ([Dragan & Srinivasa, HRI'12](https://personalrobotics.cs.washington.edu/publications/dragan2012assistive.pdf); [IJRR 2013](https://www.ri.cmu.edu/publications/a-policy-blending-formalism-for-shared-control)). O estudo deles indica que a arbitragem deve ser contextual. Crítica conhecida: misturar dois sinais de natureza diferente ([arXiv 2307.01943](https://arxiv.org/pdf/2307.01943)). | α não mistura dois *comandos*; divide **um único erro** (posição relativa) entre os dois corpos. Os dois sinais têm a mesma natureza, o que evita a crítica. α fica exposto ao jogador (autonomia "ajustável", não adaptativa). |
| Transição sem salto | Molas criticamente amortecidas com integração exata (D. Holden, *Spring-It-On / Spring Roll Call*, referência citada na API [SpringMath do Unreal](https://dev.epicgames.com/documentation/unreal-engine/API/Runtime/Core/SpringMath)); o "smoothing time" é o atraso ao seguir alvo em velocidade constante ([doc UE](https://dev.epicgames.com/documentation/unreal-engine/API/Runtime/Core/FMath/CriticallyDampedSmoothing?lang=en-US)). Inercialização troca o estado-alvo e só decai a diferença ([Bollo, GDC 2018](https://gdcvault.com/play/1025165/Inertialization-High-Performance-Animation-Transitions)). | α e as âncoras passam por molas criticamente amortecidas. Trocar α muda **para onde vai a velocidade**, nunca a posição: posição C¹ por construção. |
| Ruído do toque vs atraso | Filtro 1€: passa-baixa de 1ª ordem com corte adaptativo pela velocidade — pouco tremor parado, pouco atraso rápido ([Casiez et al., CHI'12](https://cristal.univ-lille.fr/~casiez/1euro); [implementações](https://github.com/casiez/OneEuroFilter)). | Ponteiro passa pelo 1€ antes de virar alvo. Achado da rodada 1: a derivada interna do 1€ **não** serve como medidor de velocidade (ver Medições). |
| Ritmo sem oscilar | Gatilho de Schmitt: dois limiares, a saída só muda quando o sinal sai da zona morta ([Wikipedia](https://en.wikipedia.org/wiki/Schmitt_trigger); [Microchip](https://onlinedocs.microchip.com/oxy/GUID-B15881FD-71AE-4F5E-A5AB-AA335E7CEDF2-en-US-2/GUID-BFB575A7-1970-4319-BA27-4543416AAF4C.html)). Mudar frequência sem salto: acumulador de fase — a fase nova continua da última ([Analog Devices, DDS](https://www.analog.com/cn/resources/faqs/faq_are_frequency_changes_of_a_dds_phase_coherent.html)). | Níveis calmo/ativo/intenso com histerese multinível; frequência integrada em fase (`phase += 2π·f·dt`), nunca `sin(2π·f·t)`. |
| Controle direto de corpo físico | Em jogos de ragdoll ativo o input move membros, mas a física decide o resto; o port mobile de *Human: Fall Flat* teve de redesenhar como mirar braços no toque ([Game Developer](https://gamedeveloper.com/design/designing-touch-controls-for-human-fall-flat)). Um dev descreve mãos que recebem **impulso** do mouse em vez de copiá-lo ([itch.io](https://itch.io/post/12596618)). | O jogador move só as **raízes** (relação). As juntas são do corpo. |
| Dois personagens, um jogador | *Brothers: A Tale of Two Sons*: cada metade do controle move um irmão; críticos relatam confusão em associar stick e personagem ([GameSpot](https://gamespot.com/articles/split-attention-in-brothers-a-tale-of-two-sons/1100-6399092/); [Spokesman](https://www.spokesman.com/stories/2015/mar/23/brothers-beautiful-its-simplicity)). | Com um só ponteiro (mobile), não há dois canais: um eixo α decide a divisão. O alfinete mostra quem está parado. |
| Controles de faixa | Sliders de duas alças são mal interpretados por mais de metade dos usuários em testes; recomenda-se alças visualmente diferentes ([Baymard](https://baymard.com/blog/slider-interfaces)). Alguns design systems preferem campos numéricos pela precisão ([Maersk](https://designsystem.maersk.com/updates/articles/2026-03-19-sliders/)). | Alça de valor (disco quente) com formato diferente das de faixa (colchetes frios). Faixa colapsada = "fixo", sem modo extra. |
| UI sem tutorial | Affordances e signifiers (Norman) comunicam o que é possível sem manual ([UX Mag](https://uxmag.com/articles/understanding-don-normans-principles-of-interaction)); "tutoriais invisíveis" integrados ao jogo ([Game Developer](https://gamedeveloper.com/design/methods-of-creating-invisible-tutorials)). | Código visual fixo: **quente e sólido = seu**, **frio e contornado = do corpo**; juntas sem alça. |
| Motor | Godot 4.7.2 é manutenção da série 4.7 ([anúncio](https://godotengine.org/article/maintenance-release-godot-4-7-2/)); `--headless` e argumentos após `--` via `OS.get_cmdline_user_args()` ([doc CLI](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html)). | Bench headless com `-- --bench`. |

---

## Desenho

### 1. Eixo quem-move-quem (α)
Alvo: `r* = r0 + (ponteiro_filtrado − p0)` (posição de B relativa a A, a partir do momento da pegada).
Erro `e = r* − (b − a)`. Cada tick:

```
a_goal = a − (1−α)·e        b_goal = b + α·e
a, b  ← mola crítica(goal, meia-vida 0,04 s)      α ← mola crítica(α_cmd, 0,12 s)
```

- α = 1: A fica parado, B vai ao alvo. α = 0: B fica parado, A anda em sentido oposto ("puxar o outro").
  Entre os dois, o ponto `α·a + (1−α)·b` fica parado — é o análogo de duas massas empurrando-se (α ~ razão de massas).
- Somando as duas molas, `r'' = ω²·(r* − r) − 2ω·r'`: a posição relativa segue o alvo como **uma** mola crítica,
  qualquer que seja α. Por isso trocar α durante o arraste não muda o erro, só quem paga o movimento.

### 2. Controles valor+faixa
Um controle, três alças: **min · valor · max**. Desvio automático `d ∈ [−1,1]`:
`alvo = valor + d·(max−valor)` se d ≥ 0, senão `valor + d·(valor−min)`.
- Segurar o valor ⇒ peso manual sobe (mola 0,08 s) e a saída vai ao valor com meia-vida 0,06 s.
- Soltar ⇒ volta ao automático com meia-vida 0,4 s (sem salto).
- `min = max` ⇒ automático desligado, sem modo separado.
- Clamp final em [min,max]: o envelope é garantia, não sugestão.
Usado para três "caracteres": ritmo (Hz), amplitude (rad), firmeza (1/s, quanto o corpo segura a própria pose).

### 3. Ritmo dinâmico
`velocidade = |Δ posição filtrada| / dt` → média exponencial 0,25 s → Schmitt
(sobe >140 e >360 px/s; desce <100 e <300) → `d` por nível (−0,7 / 0 / +0,8) + "respiração" própria lenta
(±0,15 a 0,23 Hz) → mola 0,5 s → controles valor+faixa → fase integrada.

### 4. Agência dividida — desenho de UI em texto

```
┌───────────────────────────────────────────────────────────────┬──────────────────────────┐
│                                                               │ ritmo                    │
│        │(alfinete branco = parado)        ◯ ◯ ◯ (nível, frio)   │ ├──[▓▓▓●▓▓▓▓▓▲▓]──┤        │
│        ●  A                    ◌ fantasma do alvo  ●  B       │   [  ]=faixa (frio)      │
│        ┊  (cadeia cinza,                           ┊          │    ● =valor (quente)     │
│        ┊   passiva)                    (cadeia ciano, ondula) │    ▲ =o que o corpo faz  │
│        ┊                                           ┊          │ amplitude   …            │
│                                                               │ firmeza     …            │
│   A se move ───────────────●──────(◯)──────────── B se move   │                          │
│                  ● = seu comando α   ◯ = α efetivo (atrasa)   │                          │
└───────────────────────────────────────────────────────────────┴──────────────────────────┘
```

| O jogador controla (quente, preenchido, tem alça) | O corpo decide (frio, contornado, sem alça) |
|---|---|
| posição relativa (arrastar no palco) | ângulos das juntas, onda, respiração |
| α (barra inferior) | nível de ritmo (◯◯◯ acima de B) |
| valor e limites de cada caráter | onde dentro da faixa está agora (▲) |
| intensidade do arraste (indireto) | quando subir/descer de nível |

Sinais para aprender sem tutorial: o disco da raiz fica mais opaco no corpo que está se movendo; o alfinete aparece
no corpo parado; o ▲ andando dentro da faixa mostra que existe um automático e onde ele está; segurar o valor faz o ▲
grudar no disco (manual), soltar faz ele voltar a passear; arrastar rápido acende mais ◯.

---

## Medições (modelo Python, 60 s contínuos desde t=0, 3600 ticks)

Critérios, fases e regras: `results/criteria_predeclared.md` (escrito antes de rodar).
Gráfico: `results/ref_summary.png`. Séries por tick: `results/*ticks*.csv`.

### Rodada 1 — `results/run1_*`
- **C2 reprovado:** erro parado máximo de 1,16 px (limite 1,0).
- **C6 inválido como teste:** a velocidade estimada pela derivada interna do 1€ ficou em ~197 px/s com velocidade
  real de 110 px/s, porque o ruído do toque, ao virar módulo, soma em vez de cancelar. A janela de histerese nunca
  chegou ao limiar e as duas variantes tiveram 0 trocas.
- Os demais critérios passaram.

### Rodada 2 — padrão atual (`config=2`), declarada antes de rodar (adendo no arquivo de critérios)
Mudanças: velocidade por |Δx_filtrado|/dt; corte mínimo do 1€ de 1,0 para 0,5 Hz. Ressalva: ajuste feito depois de
ver dados, então vale como evidência mais fraca.

| id | métrica | resultado | limite | |
|---|---|---|---|---|
| C1 | atraso equivalente (erro RMS 14,1 px ÷ veloc. alvo RMS 248 px/s) | **0,057 s** | ≤ 0,10 | ✅ |
| C2 | erro parado máximo | **1,15 px** | ≤ 1,0 | ❌ |
| C3 | troca α 0→1 | **0,52 s** (0,5→0: 0,45 s) | ≤ 0,60 | ✅ |
| C4 | salto de pose (max Δv pós/pré) | **1,26** (15 px/s por tick; ingênuo: 251) | ≤ 2,0 | ✅ |
| C5 | jerk RMS suave ÷ ingênuo | **0,027** (15,8 k vs 576 k px/s³) | ≤ 0,25 | ✅ |
| C6 | trocas de nível em 24–34 s | **0** (limiar único: **31**) | ≤ 2 | ✅ |
| C7 | manual chega ao valor | **0,10 s** | ≤ 0,30 | ✅ |
| C8 | maior passo ao soltar | **1,1 % da faixa/tick** | ≤ 2 % | ✅ |
| C9 | ticks fora do envelope | **0** (garantido por construção) | = 0 | ✅ |
| C10 | CPU por tick | **NÃO MEDIDO** (sem Godot) | ≤ 250 / 1000 µs | — |

Informativo: na fase rápida, o automático usou 84 % da faixa de ritmo. O Python levou 0,37 s para 3600 ticks, mas
isso **não** é proxy de CPU no Godot.

### O que os números mostram além dos critérios
- **C2 continua reprovado, e a causa é outra:** dos 1,15 px, ~0,82 px é um deslocamento constante que vem da amostra
  ruidosa do toque no instante da pegada (p0); só ~0,41 px é tremor. A intenção "verdadeira" no momento da pegada não
  é observável. A mitigação candidata (não testada) é ancorar p0 na média dos primeiros ~50 ms filtrados.
- **A histerese depende do caminho:** com 110 px/s o nível é *calmo* no início (0–10 s), mas fica *ativo* em 50–59 s
  depois de um trecho rápido, porque descer exige <100 px/s. Ela não oscila, mas "lembra" demais. A correção candidata
  (não testada) é descer também por tempo de permanência abaixo do limiar de subida.
- A variante ingênua tem erro relativo zero por definição, mas transmite o ruído do toque direto para as âncoras
  (jerk 36× maior) e troca α com descontinuidade de velocidade (251 px/s em um tick).

---

## Recomendação
1. **Adotar o eixo α** como desenhado: ponto ponderado por α fixo, erro único dividido entre os corpos e molas
   críticas em α e nas âncoras. Passou C1, C3, C4 e C5 com folga no modelo.
2. **Adotar os controles valor+faixa** de três alças, com faixa colapsada = fixo. Passou C7, C8 e C9.
3. **Adotar histerese no ritmo** (0 contra 31 trocas), mas com **descida por tempo** antes de ir para produção, por
   causa da memória do caminho.
4. **Não aprovar como está o comportamento de segurar parado (C2).** Testar a âncora de pegada filtrada numa rodada 3
   declarada antes, já no Godot.
5. **Aprovação final pendente:** rodar o bench Godot (C10 e concordância de ±10 % com o modelo, regra 2).

---

## Executar

Estrutura: `scripts/core/` (molas, 1€, Schmitt, valor+faixa, cadeia, xorshift), `scripts/sim.gd`,
`scripts/scenario.gd`, `scripts/metrics.gd`, `scripts/sandbox.gd` (UI + bench), `tools/` (referência, gráfico,
comparação). Sem `class_name`: tudo via `preload`, então roda headless sem cache de classes.

```bash
unzip twobody_control_patch.zip -d <destino>
cd <destino>/twobody_control
godot --headless --path . --import                          # 1ª vez: cria .godot/
godot --headless --path . -- --bench --config=2             # 60 s em tempo real; escreve results/godot_config2_*
godot --headless --path . -- --bench --config=1             # reproduz a rodada 1
python3 tools/compare_runs.py results/ref_metrics.json results/godot_config2_metrics.json
godot --path .                                              # interativo
```
`--fast` roda os 3600 ticks num laço só (CI), e `--out=DIR` muda a pasta. `godot` é o binário 4.7.2 do seu sistema.
Modelo Python: `python3 tools/reference_sim.py --config 2 --prefix ref_` e `python3 tools/plot_results.py results/ref_`.

Limitações: 2D, sem colisão com cenário, sem multitoque, e repulsão simples entre cadeias. Vector2 do Godot é 32 bits:
pequenas diferenças na cadeia em relação ao modelo de 64 bits são esperadas; as métricas são calculadas sobre as âncoras.
