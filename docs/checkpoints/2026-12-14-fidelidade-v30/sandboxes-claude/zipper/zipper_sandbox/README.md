# Sandbox de painéis com costura de abertura sobre massas macias (Godot 4.7.2)

Uma peça justa feita de dois painéis cobre duas massas macias pareadas no tronco. Um zíper central abre a peça de cima para baixo ou de baixo para cima. As bordas deslizam sobre os domos, e cada massa é um osso com mola que balança quando é liberada. Tudo é geometria procedural e não há assets externos. O motor está fixado em **GodotPhysics3D** no `project.godot`.

> **Estado da verificação — leia primeiro.** O ambiente onde isto foi construído não tinha o binário do Godot, e a rede para instalá-lo estava fechada. Por isso **nada aqui foi executado dentro do Godot**. Todos os números da seção "Números medidos" vêm de `mirror/sim_mirror.py`, um espelho em numpy com as mesmas fórmulas, os mesmos parâmetros e a mesma ordem de operações dos módulos GDScript. O `tools/bench.gd` roda os mesmos cenários dentro do Godot e imprime os mesmos campos. Rode-o para confirmar os números e para obter o custo de CPU real, que o espelho não mede (ver "Como rodar").

## Como rodar

```bash
godot --path .                                           # abre a cena interativa
godot --headless --path . --import                       # 1ª vez: importa / gera cache
godot --headless --path . -s res://tools/bench.gd        # benchmark (métricas a cada 4 frames)
godot --headless --path . -s res://tools/bench.gd -- --full   # métricas em todo frame (lento)
python3 mirror/sim_mirror.py                             # espelho numpy -> mirror/results.json
```

Controles da cena:

- slider de abertura de 0 a 1
- animação automática de abrir e fechar (1,6 s por trecho, 2,5 s parada nos extremos)
- sentido do zíper
- impulso no tronco
- balanço contínuo
- métricas de clipping ao vivo, recalculadas a cada 6 frames na janela frontal |θ|<1,9 rad

## Estrutura (módulos reutilizáveis)

| Arquivo | Papel | Portável para |
|---|---|---|
| `scripts/core/torso_surface.gd` | Superfície do tronco + 2 domos, pesos, LBS só de translação, normais esparsas | qualquer malha com grade (u,v) e pesos |
| `scripts/core/panel_opening.gd` | Perfil do zíper, remapeamento θ′ dos painéis, avaliação do tecido sobre o corpo deformado | roupas com abertura ao longo de uma costura |
| `scripts/core/soft_mass_spring.gd` | Osso de massa: mola 3D analítica (Juckett), forçante inercial, limites | qualquer *jiggle bone* |
| `scripts/core/containment.gd` | Cobertura do domo → contenção c ∈ [0,1] | qualquer "peça segura a massa" |
| `scripts/core/clip_metrics.gd` | Distância com sinal tecido→malha triangulada (Ericson) | testes de clipping de roupa |
| `scripts/core/zipper_rig.gd` | Junta os módulos; usado igualmente pela cena e pelo bench | — |
| `scripts/main.gd`, `main.tscn` | Cena, UI, tronco com mola, montagem das malhas | — |
| `tools/bench.gd` | Cenários de medição headless | — |
| `mirror/sim_mirror.py` | Espelho numérico usado para os números abaixo | — |

## Desenho escolhido e por quê

### 1. O tecido não tem posição própria: ele é avaliado sobre a pele deformada

Cada vértice do painel guarda (u, linha). A cada frame ele vai para

```
p = S_deformada(θ′(u, g), y_linha) + n · 3 mm
```

As linhas do tecido coincidem com as linhas da grade do corpo. Assim, θ′ cai numa aresta horizontal da malha do corpo, e o ponto sai de uma interpolação linear 1D entre dois vértices já deformados. A posição fica **exatamente** sobre a malha renderizada, com os mesmos pesos e sem atraso próprio, como o enunciado pede.

Isso é a versão em tempo de execução de duas técnicas comuns de pipeline: o *shrinkwrap* com folga fixa e a roupa feita a partir de uma cópia empurrada da pele. Na pesquisa, o shrinkwrap aparece como forma de manter a roupa por fora do corpo, com folga padrão de 5 mm no importador Daz/Diffeomorphic [5]. Uma ferramenta de verificação de clipping usa exatamente um "tecido = pele empurrada 4 mm com os mesmos pesos" como caso de teste [6].

Consequências:

- **Sem clipping por construção.** Ainda assim, o clipping é *medido* de forma independente contra a malha triangulada.
- **A borda desliza sobre o domo sem prender nem saltar.** θ′ é contínuo e monotônico em `g`, e não há estado nem colisão.
- **Reversibilidade exata.** O tecido é uma função pura de (progresso, pose do corpo). Fechar volta ao mesmo lugar, com erro medido de 0,0 m.

### 2. Abertura por remapeamento de coordenada, não por simulação de tecido

Remapeamento do painel esquerdo (o direito é o espelho):

```
θ′(u) = −π + u·π − g·u^k     u: 0 = costura traseira, 1 = borda frontal
g(y)  = g_max · smoothstep((p·(1+σ) − t(y)) / σ)     t = posição ao longo do zíper
```

- `k = 1,5` concentra o franzido perto da borda, e as costas quase não se mexem.
- O mapa é monotônico se e só se `g_max·k < π` (há um `assert`). Com `g_max = 1,25` rad, a razão mínima de compressão na borda é 0,40.
- `σ = 0,6` dá o formato em "V" do zíper.
- `g_max = 1,25` rad passa da borda externa dos domos (cerca de 1,09 rad) com folga.

**Por que não simulação de tecido completa:**

- o enunciado proíbe;
- uma simulação introduz estado, colisão e atraso, que são justamente as fontes de clipping, de prender e de pular;
- o custo é muito maior.

**Por que não morphs puros:** um morph é calculado sobre o domo em repouso. Quando a massa balança, o deslocamento do morph não acompanha a curvatura nova, e a borda afunda na massa. O remapeamento resolve isso: a "morph" é recalculada contra a pose atual.

**Por que não ossos de painel:** a borda precisaria de muitos ossos ao longo da altura, com pesos que mudam conforme o painel abre. O remapeamento é o caso-limite disso, com "um osso por vértice" e pesos lidos da pele.

As referências de zíper em DCC usam ossos para o tecido e um osso para o cursor, ou blend shapes, com a pose de bind fechada [10]. Um tutorial de zíper em Blender aponta como limitação a trajetória reta [11]. Aqui a costura segue a superfície curva, então essa limitação não se aplica.

### 3. Massa = osso de translação com mola analítica

```
d'' + 2ζω d' + ω² d = ω²·alvo(c) − a_tronco
```

A integração usa a solução exata por passo de Ryan Juckett [3], com a forçante tratada como constante no passo. O resultado independe do dt: não há ganho nem perda de energia numérica, então frequência e overshoot medidos batem com o analítico. A parametrização por frequência e amortecimento em vez de k/c segue a recomendação de [2] e [8]: ela torna a afinação previsível sem rodar o jogo.

- Livre: f = 1,75 Hz e ζ = 0,18. A frequência amortecida analítica é 1,721 Hz, e o overshoot de degrau é 56,3%.
- Contido (c = 1): ω×2,5 e ζ+0,4, porque o tecido acrescenta rigidez e atrito. O alvo é o domo achatado 8 mm para dentro e 4 mm para baixo.
- Limites no referencial da massa:
  - normal entre −0,45·H (−24,8 mm) e +15 mm: nunca entra no tronco e nunca inverte o domo;
  - tangenciais ±20 mm.
- Ao atingir um limite, a componente de velocidade para fora do intervalo é zerada.

**Por que não `SpringBoneSimulator3D`:** o nó nativo existe desde o 4.4 e é a escolha certa para cadeias de ossos [1][12]. Aqui há três motivos para não usá-lo:

- os parâmetros da mola mudam a cada frame com a contenção;
- o alvo (o achatamento) muda com a cobertura;
- a resposta precisa ser analítica para que a medição seja limpa.

O módulo é pequeno e pode ser trocado pelo nó nativo depois, mantendo `containment.gd`. O addon JiggleBones [13] usa a mesma ideia de mola por osso, com colisores para impedir penetração. Aqui os limites fazem esse papel de forma mais barata.

### 4. Contenção contínua

Para cada massa, `containment.gd` calcula a fração do vão angular do domo que ainda está por baixo do painel, ponderada pelo perfil da massa. Depois aplica `c = 1 − smoothstep(0,35, 0,65, liberado)`.

O tecido justo segura o domo até a borda passar do ápice e então solta. Como c varia continuamente com o progresso, a massa não salta. O lag e o overshoot vêm da mola: o equilíbrio anda de −8 mm até 0 e a mola o persegue.

### 5. Ossos como dados + LBS na CPU (em vez de `Skeleton3D` com skinning na GPU)

Os ossos das massas são `Vector3` aplicados por LBS de translação na CPU, só nos vértices com peso > 0 (e as normais só na vizinhança).

Motivo: o tecido e as métricas precisam da posição **deformada exata** da pele. Com skinning na GPU, seria preciso replicar o skinning na CPU de qualquer forma, e haveria risco de divergência. Para portar para um personagem com `Skeleton3D`, mantenha esta avaliação na CPU para a região do tecido, ou passe os mesmos pesos e ossos para um shader de vértice do tecido.

## Números medidos

Os números saem de `mirror/sim_mirror.py` a 60 Hz. Em cada cenário as massas começam fechadas e assentadas por 10 s. O ciclo é: abrir de 0,5 a 2,1 s, segurar, fechar de 6,0 a 7,6 s, segurar até 10 s. O clipping foi medido **em todo frame**, em todos os vértices do tecido e nos centros de todos os triângulos do tecido, contra a malha triangulada do corpo deformado.

### Clipping tecido↔massa (alvo: 0)

| Cenário | Vértices dentro (máx/frame) | Centros de triângulo dentro | Folga mín. vértice | Folga mín. **borda**→massa | Folga mín. centro de triângulo |
|---|---|---|---|---|---|
| Zíper cima→baixo, abre+fecha | **0** | **0** | 2,857 mm | **2,877 mm** | 2,088 mm |
| Zíper baixo→cima, abre+fecha | **0** | **0** | 2,853 mm | **2,871 mm** | 1,928 mm |
| Esfrega do slider 3 Hz, amplitude total, 4 s | **0** | — | 2,860 mm | 2,885 mm | — |
| Impulso com roupa fechada | **0** | — | 2,836 mm | — | — |
| Impulso com roupa aberta | **0** | — | 2,999 mm | — | — |

A folga nominal é 3 mm. A perda de até cerca de 1,1 mm nos centros de triângulo é o afundamento de corda do tecido sobre o domo curvo. Ela ainda deixa cerca de 2 mm de folga.

### Jiggle na emergência (alvo de frequência: 1,5 a 2,0 Hz)

| Cenário | Liberação (c<0,5) | Frequência medida | Overshoot máx. | Assentamento (±0,5 mm) | Maior passo da massa por frame |
|---|---|---|---|---|---|
| Cima→baixo | t = 1,117 s | **1,721 Hz** | **4,52 mm** | 1,20 s | 1,74 mm |
| Baixo→cima | t = 1,450 s | **1,721 Hz** | **4,53 mm** | 1,18 s | 1,71 mm |
| Impulso, aberta | — | 1,714 Hz | — | 1,87 s | — |

- A frequência bate com a analítica (1,721 Hz).
- O overshoot é 56% do degrau de 8 mm, igual ao analítico (56,3%).
- O maior passo por frame na liberação (1,74 mm, ou 104 mm/s) é da mesma ordem da velocidade de pico do próprio balanço livre (cerca de 1,3 mm/frame). Não há salto de posição: posição e velocidade são estado contínuo do integrador.

### Contenção

Impulso de aceleração no tronco de (0, 12, 6) m/s² durante 50 ms, cerca de 0,6 m/s:

| | Pico de desvio normal | Limites atingidos |
|---|---|---|
| Roupa fechada | **4,64 mm** | 0 |
| Roupa aberta | 21,09 mm | 1 por massa (tangencial ±20 mm) |

Com a roupa fechada, a massa fica contida: o desvio cai a cerca de 1/4.5. Ela não atravessa o tecido em nenhum dos dois casos, porque o tecido acompanha a pele.

### Reversibilidade

- Tecido em p = 0 depois de um ciclo completo comparado com p = 0 inicial: **erro máximo 0,0 m**. O tecido é função pura do progresso e da pose.
- Folga na costura com a peça fechada: **0,0 m**.
- Fim do ciclo de abrir e fechar: a massa volta a −8,00 mm, o mesmo valor contido inicial.
- Depois de 4 s de esfrega a 3 Hz e 2 s parada: diferença de −0,13 mm do estado contido. É o resto do assentamento. Nenhum limite foi atingido.

### Custo de CPU por frame

| Medida | Valor |
|---|---|
| Espelho numpy (molas + contenção + LBS + tecido) | cerca de 3,1 ms/frame. Não representa o Godot. |
| **Godot (GDScript)** | **não medido aqui.** `tools/bench.gd` imprime `core_ms_mean`, `core_ms_max` e `mesh_commit_ms_mean`. A cena também mostra o valor ao vivo. |

Tamanhos: corpo com 128×48 = 6.144 vértices, dos quais só 633 são deformados por frame. Tecido com 2×46×97 = 8.924 vértices.

## Armadilhas encontradas

1. **Morph calculado no repouso afunda quando a massa se move.** É por isso que o tecido é reavaliado sobre a pele deformada.
2. **Remapeamento não monotônico dobra o tecido sobre si mesmo.** Com `θ′ = θ − g·u^k`, a condição é `g·k < π`. Há um `assert` em `PanelOpening.build`.
3. **Afundamento de corda.** Triângulos do tecido sobre um domo curvo afundam cerca de L²/8R. Medir só vértices esconde isso. As métricas também testam os centros dos triângulos, onde a perda medida chegou a cerca de 1,1 mm dos 3 mm.
4. **Métrica de overshoot errada.** A primeira versão media o máximo |x − final| desde a liberação, o que incluía o próprio degrau de −8 mm e dava 7,1 mm. O certo é medir só o excesso no sentido do movimento (4,5 mm). Corrigido no espelho e no bench.
5. **Liberação em degrau causa "pop".** Se a contenção caísse de 1 para 0 de uma vez, a massa ainda seria contínua, mas o alvo saltaria. O smoothstep sobre a fração liberada espalha a liberação pelo tempo em que a borda cruza o ápice.
6. **Limite duro dá "batida" visível.** Com impulsos fortes (roupa aberta, 0,6 m/s), o limite tangencial de ±20 mm é atingido e a velocidade é zerada. Se isso incomodar, troque por um limite macio (mola extra perto da borda do intervalo).
7. **Godot 4.7 cria projetos novos com Jolt.** A documentação do 4.7 diz que projetos novos usam Jolt por padrão [14]. Por isso o `project.godot` fixa `3d/physics_engine="GodotPhysics3D"` explicitamente.
8. **`class_name` em `-s` headless.** Sem o cache de classes importado, nomes globais podem não resolver. Os módulos se referenciam por `preload` (constantes `*Script`) e mantêm `class_name` só para reuso no editor.
9. **Reconstruir o `ArrayMesh` a cada frame** é simples, mas não é o mais barato. Se o bench mostrar custo alto em `mesh_commit_ms_mean`, troque por `RenderingServer.mesh_surface_update_vertex_region` ou passe a deformação para um shader de vértice.
10. **Esconder a pele sob a roupa**, a solução clássica para clipping [7][9], não serve aqui, porque a pele é revelada. A garantia tem que vir da folga geométrica.

## Limitações conhecidas

- Não executado no Godot neste ambiente (ver aviso no topo).
- Ossos das massas só com translação: sem rotação nem escala do domo, e o tronco também não rotaciona na forçante inercial.
- O franzido é só geométrico: não há rugas nem dobras fora da superfície. O tecido segue o vale entre as massas, como pedido, em vez de fazer "ponte".

## Fontes pesquisadas

1. Godot Docs — `SpringBoneSimulator3D` (4.4–4.6): https://docs.godotengine.org/en/4.6/classes/class_springbonesimulator3d.html
2. Daniel Holden — *Spring-It-On: The Game Developer's Spring-Roll-Call*: https://theorangeduck.com/page/spring-roll-call
3. Ryan Juckett — *Damped Springs* (solução analítica por passo): https://www.ryanjuckett.com/damped-springs/
4. Michael Schmidt Nissen — *Stable springs* (por que molas explodem e como afinar): https://h4tt3n.github.io/the-goblin-smithy/pages/blog/stable-springs/stable-springs.html
5. Diffeomorphic import_daz — *Add Shrinkwrap* (roupa fora do corpo, folga de 5 mm): https://bitbucket.org/Diffeomorphic/import_daz/wiki/Setup/Visibility/Add%20Shrinkwrap
6. ClipGuard docs (medição de clipping por frame em mm; tecido = pele empurrada 4 mm): https://superhivemarket.com/products/clipguard/docs
7. SS3D Art Guide — *Body Clipping* (esconder corpo sob a roupa): https://ss3d.gitbook.io/art-guide/3d/rigging/rig-formatting/body-clipping
8. Fraktality `spr` (parametrizar por frequência e amortecimento): https://www.github.com/Fraktality/spr
9. Blender Artists — opções contra clipping (máscara, mesmos pesos, shrinkwrap): https://blenderartists.org/t/is-there-anyway-to-stop-clothes-from-going-through-models-body/563260
10. Polycount — zíper de bolsa com ossos de tecido + osso do cursor, bind pose fechada: https://polycount.com/discussion/comment/2788000
11. Lester Banks / Ray Mairlot — rig de zíper em Blender e a limitação da trajetória reta: https://lesterbanks.com/?p=19496
12. GameFromScratch — *Godot 4.4 Gets Jiggle Physics*: https://gamefromscratch.com/godot-4-4-gets-jiggle-physics/
13. `godot-jigglebones` (Godot 4.x): https://github.com/yaelatletl/godot-jigglebones
14. Godot Docs 4.7 — *Using Jolt Physics* (padrão em projetos novos): https://docs.godotengine.org/en/4.7/tutorials/physics/using_jolt_physics.html
15. Polycount — malha com várias roupas sem clipping (transferir pesos do corpo): https://polycount.com/discussion/231774/can-a-model-have-multiple-clothing-without-clipping
16. C. Ericson, *Real-Time Collision Detection* (2005), §5.1.5: ponto mais próximo num triângulo (usado em `clip_metrics.gd`).
