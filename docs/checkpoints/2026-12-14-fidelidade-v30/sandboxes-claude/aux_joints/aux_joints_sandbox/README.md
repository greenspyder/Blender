# Aux Joints Sandbox — twist bones e helper bones contra a perda de volume do skinning linear

Sandbox genérico em **Godot 4.7.2** (só geometria procedural, sem assets). Um membro cilíndrico de três segmentos (braço U, antebraço D e mão E) é deformado de quatro jeitos:

| Configuração | O que é |
|---|---|
| **LBS** | Linear blend skinning puro. É o skinning nativo do Godot. |
| **DQS** | Dual quaternion skinning (Kavan 2007), feito em CPU neste projeto. |
| **Twist bones** | N ossos filhos de D. Cada um recebe a fração k/(N+1) do twist de E, obtido por decomposição swing-twist. |
| **Helper de volume** | Um osso filho de U no cotovelo. Recebe 50% do swing de D, mais um empurrão para o lado externo e uma escala radial, todos vindos de uma **curva** (ângulo → valor) ou de um **RBF** (direção do swing → valor). |

Tudo é medido na mesma varredura de ângulos: volume relativo por região, diedro máximo entre faces vizinhas, raio dos anéis, custo de CPU e custo de autoria.

> **Leia antes:** não havia binário do Godot no ambiente onde isto foi construído. Os **números deste README vêm do modelo de referência em numpy** (`tools/reference_model.py`). Ele usa a mesma malha, os mesmos pesos e a mesma matemática de solver e skinning dos scripts GDScript, linha por linha. O teste headless `tools/run_sweep.gd` roda as mesmas varreduras no Godot e **falha se divergir da referência** (tolerância de 2e-3 no volume e 0,5° no diedro). **Os scripts GDScript ainda não foram executados.** Rodar esse teste é o primeiro passo: ele valida o código e os números ao mesmo tempo. O custo de CPU em ms **só pode ser medido no Godot** e ficou pendente (ver §5).

---

## 1. Como rodar

```bash
# interativo: 3 membros lado a lado (LBS | DQS | LBS + auxiliares) na mesma pose
godot --path .

# teste headless: varreduras + comparação com a referência (sai com código 1 se divergir)
godot --headless --path . --script res://tools/run_sweep.gd

# benchmark headless: ms/frame do solver com N = 1, 4, 16, 64 auxiliares + skinning CPU
godot --headless --path . --script res://tools/run_bench.gd

# referência numpy: recalibra a tabela, regenera os CSVs e os gráficos
python3 tools/sweep.py && python3 tools/plot.py
```

**Controles ao vivo:** dobra do cotovelo (0–165°), azimute da dobra (0–360°), torção do punho (0–180°), intensidade dos auxiliares (0–1), número de twist bones (0–8), modo do driver (curve, rbf ou rot_only) e escala radial nos twist bones. Há também botões que gravam a varredura e o benchmark em `results/`.

A cor da malha mostra o raio relativo de cada anel: azul encolheu, vermelho inchou. As esferas amarelas são os ossos auxiliares.

`project.godot` fixa `3d/physics_engine="GodotPhysics3D"`.

## 2. Estrutura

```
data/aux_rig_table.json        TABELA: junta -> auxiliares -> curva/RBF (gerada pela calibração)
scripts/aux_rig_table.gd       carrega a tabela, gera as regras, resolve o RBF (Gauss) na carga
scripts/aux_rig_solver.gd      aplica as regras num Skeleton3D (lê o driver, escreve os auxiliares)
scripts/aux_rig_modifier.gd    o mesmo solver como SkeletonModifier3D (caminho de produção, GPU)
scripts/quat_util.gd           swing-twist, slerp a partir da identidade, interpolação
scripts/limb_builder.gd        cilindro fechado procedural + pesos (até 4 influências)
scripts/cpu_skinner.gd         LBS e DQS em CPU (para medir; a GPU do Godot não devolve vértices)
scripts/mesh_metrics.gd        volume total e por fatia, diedro máximo, raio dos anéis
scripts/limb_rig.gd            núcleo sem cena: esqueleto + pesos + solver + skin + métricas
scripts/limb_view.gd, main.gd  exibição e UI
scripts/sweep_runner.gd        varreduras, CSV, comparação com a referência, benchmark
tools/reference_model.py       espelho numpy (oráculo) · tools/sweep.py calibra · tools/plot.py
results/                       CSVs e PNGs (.gdignore: o Godot importaria .csv como tradução)
```

### Regras reutilizáveis (orientadas a dados)

A tabela `data/aux_rig_table.json` descreve, por junta:

- `parent_bone`, `driver_bone` e `twist_axis`.
- Uma lista `aux`. Cada item define osso, `rest_offset`, `swing_fraction`, `twist_fraction`, `push_radius`, uma `curve` (`keys`, `push`, `scale`) e um `rbf` (`dirs`, `push`, `scale_delta`, `sigma_deg`).
- Ou um bloco `twist_bones` com `count`, `distribution` e `zone`, além de uma `radial_scale_curve` opcional.

Para portar o padrão para ombro ou quadril, acrescente uma entrada com os nomes dos ossos do seu esqueleto e as curvas calibradas. **Nenhuma linha de código muda.** O solver é o mesmo no sandbox (chamado direto) e no `SkeletonModifier3D`.

## 3. Desenho escolhido e por quê (a partir da pesquisa)

- **A distribuição de twist usa a decomposição swing-twist**, e não os ângulos de Euler do driver. É o padrão das ferramentas de referência: o nó `ToSwingTwist` do Unreal, a opção "Swing and Y Twist" dos drivers do Blender, o `create_swing_twist` do cmt (Maya) e os solvers Swing/Twist da MetaHuman. O twist é extraído no eixo do osso e repartido em frações.
- **Os twist bones são irmãos (filhos de D)**, cada um com a fração k/(N+1). Os pesos de cada vértice são uma função "chapéu" entre ossos vizinhos da cadeia, sobre a **mesma** distribuição u(y) do LBS. A torção total ao longo do antebraço é idêntica; só a diferença de rotação entre influências vizinhas cai de θ para θ/(N+1). Isso torna a comparação justa: mesma malha, mesma zona, mesma distribuição.
- **O helper do cotovelo segue o padrão "meia-rotação + alargamento"** usado em rigs de jogo (partial/mid joint): ele pega 50% da rotação da junta e alarga a seção conforme a dobra. A vantagem é que funciona com LBS puro, 4 influências e exportação para qualquer motor. Os pesos passam de U↔D para U↔H↔D, então influências vizinhas diferem por φ/2.
- **O driver pode ser uma curva ou um RBF.** A curva (ângulo de swing → empurrão, escala) é o caso de "driver + curva" de Blender e Maya. O RBF gaussiano sobre a **direção** do swing é o padrão do Pose Editor da MetaHuman: poses de exemplo e interpolação. O RBF é necessário quando a resposta depende da direção da dobra (ombro e quadril). No cilindro simétrico os dois coincidem, e o RBF é medido **fora** das amostras (azimute 22,5°) para mostrar o erro entre poses.
- **DQS foi feito em CPU.** O skinning do Godot é LBS e não tem opção de DQS; a comunidade faz DQS com shader próprio. Aqui o DQS serve de comparação de referência. Inclui a checagem de antipodalidade (alinhamento de sinal dos quaternions) do código de Kavan.
- **A calibração é automática e gravada como dados.** `tools/sweep.py` busca, para cada chave de ângulo, a escala radial (bisseção) que deixa o volume da região do cotovelo em 1,0, e o empurrão que minimiza o diedro máximo. O empurrão foi restrito a ser monotônico com passo limitado (ver armadilhas). As curvas resultantes vão para o JSON.

## 4. Números medidos (modelo de referência; malha 77×32 anéis, raio 0,25, comprimento 2,4)

Tolerância registrada: **|volume relativo − 1| ≤ 2%**. O diedro de repouso é 11,25° (360°/32 segmentos). CSVs completos (passo de 5°) estão em `results/reference_*.csv`.

### 4.1 Torção (punho E girando; região = zona de torção y ∈ [0,5; 1,2])

![torção](results/twist.png)

Cada célula mostra volume relativo / diedro máximo.

| Config | 45° | 90° | 135° | 180° | Sai da tolerância em |
|---|---|---|---|---|---|
| LBS | 0,928 / 11,2° | 0,753 / 11,2° | 0,577 / 19,9° | **0,503 / 180°** (anel colapsa: r_min 0,056) | 25° |
| DQS | 1,001 / 11,2° | 1,001 / 11,2° | 1,001 / 11,2° | 1,000 / 17,9° | nunca |
| 1 twist bone | 0,980 / 11,2° | 0,922 / 12,0° | 0,834 / 30,4° | 0,730 / 49,2° | 50° |
| 3 twist bones | 0,995 / 11,2° | 0,979 / 11,2° | 0,953 / 14,8° | 0,916 / 30,4° | 90° |
| 5 twist bones | 0,998 / 11,2° | 0,992 / 11,2° | 0,979 / 13,7° | 0,962 / 25,3° | 135° |
| 8 twist bones | 1,000 / 11,2° | 0,997 / 11,2° | 0,992 / 11,2° | 0,984 / 14,1° | nunca |
| 3 twist bones + escala radial (curva por twist) | 1,001 / 11,2° | 1,000 / 11,2° | 1,001 / 18,4° | 1,000 / 37,1° | nunca |

**Teto medido dos twist bones sem escala.** Entre dois ossos com diferença Δ = θ/(N+1), o LBS encolhe o anel para √(1 − 2f(1−f)(1 − cos Δ)). A 180°, 3 twist bones param em **0,916** e 5 em **0,962**, ambos fora da tolerância. Para caber em 2% até 180° só com rotação são necessários **8**. A alternativa medida é **3 twist bones + escala radial** dirigida pelo ângulo de twist (fator 1,081 a 180°). O volume volta a 1,000, mas o raio fica ondulado entre 0,957 e 1,062 (os anéis nos ossos incham e os anéis entre eles encolhem), e o diedro sobe para 37°. Ou seja, o volume médio fecha, mas a forma não.

### 4.2 Dobra (cotovelo D; região = y ∈ [−0,55; 0,55])

![dobra](results/bend.png)

Cada célula mostra volume relativo / diedro máximo.

| Config | 45° | 90° | 105° | 120° | 150° | Sai da tolerância em |
|---|---|---|---|---|---|---|
| LBS | 0,969 / 12,2° | 0,895 / 56,6° | 0,868 / 161° | 0,842 / 164° | 0,803 / 158° | 40° |
| DQS | 1,000 / 11,6° | 0,999 / 20,5° | 0,999 / 36,2° | 0,999 / 93,7° | 0,998 / 150° | nunca |
| Helper, só rotação 50% | 0,991 / 11,8° | 0,966 / 27,6° | 0,955 / 50,5° | 0,942 / 113° | 0,914 / 172° | 70° |
| Helper, curva (rotação + empurrão + escala) | 1,000 / 11,8° | 1,000 / 29,0° | 1,000 / 57,1° | 1,000 / 130° | 1,000 / 164° | nunca |
| Helper, RBF nas amostras (az 0°) | igual à curva | | | | | nunca |
| Helper, RBF **entre amostras** (az 22,5°) | 0,999 / 11,8° | 0,985 / 28,0° | 0,983 / 53,0° | 0,987 / 176° | 0,999 / 166° | nunca (pior: 0,983) |

Como ler:

- **O volume do helper fecha por construção nas chaves de calibração.** A validação real está nos ângulos intermediários: o passo de 5° interpola chaves de 15° e todos ficaram em 1,000. O RBF fora das amostras teve desvio máximo de 1,7%.
- **O custo do volume é um inchaço local.** O raio máximo chega a 1,047 a 90° e a 1,159 a 150°.
- **O vinco não é resolvido por nenhum método acima de cerca de 115–125°.** O diedro máximo satura entre 150° e 176° em todas as configurações, inclusive no DQS a partir de 125°. É a **dobra interna em auto-contato**: o tecido do lado de dentro do cotovelo se sobrepõe. É um problema de colisão/corretivo e não de distribuição de rotação; ossos não o resolvem e este sandbox reporta isso sem mascarar.
- **Abaixo da dobra interna, os auxiliares atrasam o início do vinco.** O LBS passa de 50° de diedro em cerca de 88°; o helper em cerca de 103°; o DQS em cerca de 112°. Na faixa de 75° a 115°, a escala do helper piora levemente o diedro em relação ao "só rotação" (29,0° contra 27,6° a 90°). É a troca entre volume e vinco.

### 4.3 Pose combinada (dobra + torção)

| Dobra / torção | Config | Vol. cotovelo | Vol. torção | Vol. total | Diedro máx. |
|---|---|---|---|---|---|
| 90° / 90° | LBS | 0,894 | 0,753 | 0,877 | 56,6° |
| | DQS | 0,999 | 1,001 | 1,000 | 20,5° |
| | Auxiliares (helper curva + 3 twist bones) | 1,000 | 0,979 | 0,994 | 29,0° |
| 120° / 150° | LBS | 0,841 | 0,537 | 0,787 | 164° |
| | DQS | 0,999 | 1,001 | 1,000 | 93,7° |
| | Auxiliares | 1,000 | 0,942 | 0,982 | 126° |

### 4.4 Comparação honesta

| | LBS | DQS | Auxiliares (helper + 3 twist bones) |
|---|---|---|---|
| Volume na torção a 180° | 0,503 (colapso) | **1,000** | 0,916 (1,000 com escala radial, com ondulação) |
| Volume na dobra a 150° | 0,803 | 0,998 | **1,000** (calibrado; inchaço local de +16% no raio) |
| Diedro na dobra a 90° | 56,6° | **20,5°** | 29,0° |
| Suporte no Godot 4.7 | nativo (GPU) | **não nativo**: shader próprio ou CPU | nativo: ossos comuns + `SkeletonModifier3D` |
| Ossos extras por membro | 0 | 0 | 1 helper + N twist bones |
| Autoria | pesos | pesos (pode inchar em dobras; sem escala de osso) | 3 regras por helper (12 chaves × 2 curvas, ou 89 poses RBF) + 1 regra de distribuição para os twist bones |
| Custo de CPU por frame | — | — | **pendente de medição no Godot** (§5) |

Conclusão medida: **neste cilindro, o DQS preserva volume melhor que os auxiliares na torção e tem o menor vinco na dobra, mas o Godot não o oferece.** Os auxiliares chegam ao volume dentro da tolerância na dobra (por calibração) e na torção com 8 twist bones, ou com 3 mais a escala radial. Eles usam só o skinning LBS nativo e ossos comuns, que é o motivo de os rigs de jogo usarem esse caminho. **Nenhum método resolve a dobra interna acima de cerca de 115–125°.**

## 5. Custo de CPU (pendente)

`tools/run_bench.gd` mede a média de ms por frame em 2000 iterações:

- `solver_curve` e `solver_rbf` com N = 1, 4, 16 e 64 helpers num esqueleto.
- `skin_*`: skinning CPU de um membro de 2 466 vértices. Só serve para medir; em produção o skinning é na GPU e o custo extra de ossos auxiliares lá é desprezível.
- `metrics_*`: o custo das métricas.

**Não foi possível rodar aqui (sem Godot).** Grave a saída em `results/godot_bench.csv`, de preferência num build de release no aparelho-alvo, e preencha esta tabela:

| Medida | N=1 | N=4 | N=16 | N=64 |
|---|---|---|---|---|
| solver curve (ms/frame) | … | … | … | … |
| solver rbf, 89 poses (ms/frame) | … | … | … | … |

O que se espera pela contagem de operações, e que precisa ser confirmado pela medição:

- O modo curva é O(1) por helper: uma decomposição swing-twist, uma busca em 12 chaves e três `set_bone_pose_*`.
- O modo RBF é O(poses) por helper: 89 `acos` + `exp`. Deve ser cerca de uma ordem de grandeza mais caro que a curva.

## 6. Armadilhas encontradas

1. **Flip do twist acima de 180°.** Um único quaternion não distingue +190° de −170°. A extração de twist "vira" e os twist bones giram para o lado oposto. A doc do `BoneTwistDisperser3D` do Godot avisa o mesmo. A varredura vai até 180° por isso. Para passar disso é preciso acumular o ângulo entre frames (unwrap).
2. **Dobra perto de 180° é singular para o driver.** O RBF e a direção "externa" operam sobre a direção do swing; perto de 180° essa direção (e o eixo do swing) fica mal definida. As amostras foram limitadas a 165° e o slider também.
3. **RBF fora das amostras perde precisão.** Com 8 azimutes × 11 ângulos e σ = 20°, o erro de volume entre amostras chegou a 1,7%. Poucas poses ou σ pequeno deixam "buracos".
4. **O diedro máximo é dominado pela dobra interna** e fica ruidoso acima de cerca de 110°. A primeira calibração escolheu um empurrão serrilhado (1,0 a 120°, 0,15 a 135°). A correção foi forçar empurrão monotônico com passo máximo de 0,15 por chave.
5. **Mais twist bones sem redistribuir os pesos só movem o colapso de lugar** (relato recorrente no Polycount). Os pesos precisam ser a função chapéu entre ossos vizinhos sobre a mesma distribuição.
6. **O DQS não suporta escala de osso.** Por isso o helper com escala radial usa LBS. Misturar exigiria o DQS em duas fases do Kavan.
7. **A antipodalidade no DQS:** sem alinhar o sinal dos quaternions ao de maior peso, a mistura passa pelo caminho longo e o vértice "explode".
8. **Volume por região com fatias:** o sinal dos leques que fecham cada fatia precisa ser fixado no repouso, de modo que a soma das fatias seja igual ao volume total. Errar isso deu volumes negativos na primeira versão.
9. **CSV dentro de `res://`:** o Godot importa `.csv` como tradução e dá erro. `results/` tem `.gdignore`; `FileAccess` continua lendo.
10. **Winding:** os índices de medição são anti-horários vistos de fora (volume positivo). Para exibir, o sandbox inverte os índices (o Godot trata horário como frente) e desliga o culling por segurança.
11. **Cache de pose global do `Skeleton3D`:** as matrizes de skin são calculadas a partir das poses locais (pai antes do filho), para não depender de quando o esqueleto atualiza o cache. O mesmo vale para os modificadores.
12. **`_process_modification()` está depreciado.** O modificador usa `_process_modification_with_delta()`, que exige Godot 4.5 ou mais. O Godot 4.6+ traz o `BoneTwistDisperser3D`, que dispersa o twist para os **pais** numa cadeia. É uma topologia diferente da usada aqui (twist bones irmãos), mas é uma alternativa nativa a avaliar.

## 7. Fontes pesquisadas

- Kavan, Collins, Žára, O'Sullivan — *Skinning with Dual Quaternions* (I3D 2007) e *Geometric Skinning with Approximate Dual Quaternion Blending* (TOG 2008); código Cg com tratamento de antipodalidade: https://users.cs.utah.edu/~ladislav/dq/ · https://users.cs.utah.edu/~ladislav/kavan08geometric/kavan08geometric.pdf · https://svn.ict.usc.edu/svn_vh_public/trunk/lib/OgreSDK/media/materials/programs/Cg/DualQuaternion_Common.cg
- Kavan & Sorkine — *Elasticity-Inspired Deformers* (deformador swing/twist, LBS candy-wrapper × DQS bulge): https://www-old.cs.utah.edu/~ladislav/kavan12elasticity/kavan12elasticity.pdf
- Jacobson & Sorkine — *Stretchable and Twistable Bones*: https://www.cs.toronto.edu/~jacobson/weblog/2104.html
- Disney Research — *Skinning with Optimized Centers of Rotation* (LBS candy-wrapper, DQS bulge): https://la.disneyresearch.com/wp-content/uploads/Real-time-Skeletal-Skinning-with-Optimized-Centers-of-Rotation-Paper.pdf
- Autodesk Maya — Smooth skinning methods (candy-wrapper em punho/cotovelo): https://download.autodesk.com/us/maya/2011help/files/WS1a9193826455f5ff-72a156fc122ce7955e0-7e69.htm
- Dobrowolski — *Swing-twist decomposition in Clifford algebra*: https://arxiv.org/pdf/1506.05481
- Unreal — `FQuat::ToSwingTwist` e nó Control Rig "To Swing & Twist": https://dev.epicgames.com/documentation/unreal-engine/API/Runtime/Core/TQuat/ToSwingTwist
- Blender — swing/twist nos drivers (`quat_split_swing_and_twist`): https://projects.blender.org/archive/blender-archive/src/commit/0ac7b51dee12e5b3657a2ff0b35c1490fbf8cc6b/source/blender/blenlib/BLI_math_rotation.h
- Chad Vernon, cmt — Swing Twist Decomposition (twist joints com pesos −1,0/−0,5; flip após 180°): https://chadmv.github.io/cmt/html/rig/swingtwist.html
- Epic MetaHuman — Authoring RBF in Maya (solvers RBF, distância SwingAngle/TwistAngle, normalização) e Body Rig Changes (twist blend 0,8/0,2): https://dev.epicgames.com/documentation/metahuman/authoring-rbf-in-maya · https://dev.epicgames.com/documentation/en-us/metahuman/metahuman-asset-changes
- *A Complete Guide to Character Rigging for Games Using Blender*, cap. 27 "Correctives" (ossos corretivos por driver de ângulo): https://www.oreilly.com/library/view/a-complete-guide/9781000934786/xhtml/C_030_c27.xhtml
- Joint Fix (Blender) — helper de meia-rotação que alarga a seção; LBS, 4 influências, exportável: https://superhivemarket.com/products/joint-fix/docs
- Polycount — candy-wrapper com twist bones e "mais ossos só movem o encolhimento": https://polycount.com/discussion/comment/2562269/ · https://polycount.com/discussion/comment/2681302
- Godot — `SkeletonModifier3D` (`_process_modification_with_delta`, influência aplicada pelo esqueleto): https://docs.godotengine.org/en/latest/classes/class_skeletonmodifier3d.html · `BoneTwistDisperser3D` (flip > 180°): https://godot-pl.readthedocs.io/pl/4.x/classes/class_bonetwistdisperser3d.html · Demo de DQS via shader na Asset Library: https://godotengine.org/asset-library/asset/2062
