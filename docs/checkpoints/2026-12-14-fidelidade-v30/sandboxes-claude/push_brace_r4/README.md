# Push Brace Sandbox — empurrão com pernas escoradas (Godot 4.7.2, GodotPhysics)

Sandbox genérico para reproduzir e resolver o sintoma: um personagem físico que persegue poses-alvo,
empurrando uma carga com os pés plantados, desloca a carga ~2,2× menos que o mínimo (0,0136 m vs
0,03 m), e aumentar a rigidez angular quase não muda nada.

Só física genérica e geometria procedural (caixas, cápsulas e uma esfera). Nenhum asset.

## ⚠️ Estado dos números

**Os números ainda não foram medidos.** Este projeto foi escrito num ambiente sem o executável do
Godot e sem acesso à rede para baixá-lo. Por isso não há números inventados neste README.
A tabela completa (deslocamento por hipótese, deslizamento dos pés, erro de perseguição, 60 s de
estabilidade e CPU por frame) é gerada automaticamente em `results/results.md` quando você roda:

```bash
godot --headless --path . --import          # 1ª vez (cria .godot/)
godot --headless --fixed-fps 120 --path . res://bench/bench.tscn
# opções depois de "--":  --quick  --no-calibrate  --load_k=4500  --symptom=0.0136
```

`--fixed-fps 120` desliga a sincronização com o relógio: 1 passo de física por frame, roda o mais
rápido possível e é determinístico. Saídas: `results/results.md`, `results/results.csv` e
`results/winner.json` (que o botão "Vencedora" da cena interativa carrega).

O código também **não foi executado**, então pode haver erro de sintaxe ou de API que o editor vai
apontar no primeiro carregamento. O ideal é rodar o benchmark uma vez e revisar antes de portar.

Cena interativa: `godot --path .` (abre `main.tscn`). Sliders ao vivo para os parâmetros, leituras de
deslocamento, deslizamento, erros, saturação de torque e CPU. **R** reinicia, **S** zera a
referência de deslizamento.

## Arquitetura

| Arquivo | Papel |
|---|---|
| `sandbox/sandbox.gd` | Mundo, personagem (13 corpos + `Generic6DOFJoint3D`), carga, controle e métricas |
| `main.gd` / `main.tscn` | Interface ao vivo |
| `bench/bench.gd` / `bench.tscn` | Calibração, hipóteses, combinação gulosa, 60 s de estabilidade, relatório |

- **Personagem**: pelve, tronco, cabeça, 2×(braço, antebraço, coxa, canela, pé). Juntas 6DOF com o
  linear travado e o angular livre (limites opcionais). Sem autocolisão (camadas separadas).
- **Tarefa**: o personagem se acomoda por 1,5 s. Depois o alvo da pelve avança `push_dist` (8 cm)
  com rampa *smoothstep* de 1 s, e é mantido até t = 6 s. As mãos começam a 1 cm da carga.
- **Carga**: corpo de 20 kg travado em todos os eixos menos X, com mola e amortecedor em script
  (`load_k`, `load_c`). **Deslocamento útil** = posição X da carga − posição de repouso da mola,
  média no último 1 s.
- **Controle** (tudo em script, a cada passo):
  - PD angular por junta, aplicado como **par interno** (+τ no filho, −τ no pai). Ganho
    `k_ang × peso do grupo`, kd = 2ζ√(kp·I). Por padrão usa a forma **stable PD** de 1 DOF
    (Tan, Liu & Turk): τ = [kp(e − Δt·ω) − kd·ω] / (1 + kd·Δt/I).
  - **Acoplamento linear externo** na pelve (opcionalmente dividido com o tronco), mais um torque
    de raiz externo para manter a orientação. É a "mão de Deus" típica de *active ragdolls*.
  - **Forças virtuais por Jacobiana transposta** (τ_j = (p − a_j) × F), aplicadas como pares
    internos ao longo das cadeias pé→pelve(→tronco) e tronco→mão. Quem dá a reação é o atrito do
    chão. São usadas para a compensação de gravidade das pernas, o controle de CoM e o feedforward.
  - **Limite de torque por junta em script**, porque o limite nativo do 6DOF é só do Jolt (ver
    armadilhas).

## Análise do mecanismo (por que a rigidez angular não ajuda)

Em regime estático, ao longo de X, o modelo é de molas em série e em paralelo:

```
F_acoplamento = k_lin·(d_alvo − x_pelve)
             = F_pernas + F_carga
F_pernas ≈ k_pernas(k_ang)·x_pelve      ← pernas perseguindo a pose ORIGINAL (pés plantados)
F_carga  = k_carga·x_carga,   x_carga ≈ x_pelve − compressão_braços(k_ang)
⇒ x_carga ≈ k_lin·d_alvo / (k_lin + k_pernas + k_carga)   (braços rígidos)
```

Se os alvos das pernas continuam sendo a pose de pé original enquanto o alvo da pelve avança,
**as pernas viram uma mola ancorada no chão que puxa a pelve para trás**. Aumentar `k_ang` deixa
os braços mais rígidos (ajuda), mas deixa `k_pernas` mais rígido na mesma proporção (atrapalha).
Os dois efeitos se cancelam, e daí a insensibilidade. Com um limite de torque ativo, o `k_ang`
mais alto ainda satura, o que achata a curva de vez. A previsão é que ajudem mais: alvos de perna
coerentes (H6a), feedforward de força (H4) e, de forma linear mas com risco de jitter, `k_lin`
maior (H3a). O atrito (H7) só deve importar se os pés deslizarem.

## Hipóteses testadas (uma de cada vez, sobre o mesmo baseline calibrado)

0. **Calibração**: `load_k` é ajustado por iteração secante até o baseline dar 0,0136 m (±3%). É o
   sintoma reportado. Todas as hipóteses são comparadas contra essa mesma resistência.
1. **H0** — varredura de `k_ang` ×0,5…×8 (confirma ou não a insensibilidade).
2. **H1 distribuição de força entre juntas** — pernas mais macias, braços mais rígidos, coluna mais
   rígida e combinação.
3. **H2 controle de CoM** — PD do CoM horizontal para um ponto à frente dos pés, como força virtual
   pelas pernas.
4. **H3 acoplamento linear** — `k_lin`×4 (explícito e SPD), mais e menos amortecido, 50% no tronco.
5. **H4 feedforward de força** — força virtual = `ff_frac × 0,03 m × load_k` pela cadeia
   pé→pelve→tronco e tronco→mãos (só pernas, em uma variante). *Atenção*: é feedforward baseado em
   modelo, porque usa a rigidez conhecida da carga. No produto, troque pela força de contato medida
   ou estimada.
6. **H5 limites de torque** — 75 / 300 / 1000 Nm / sem limite (baseline 150 Nm, braços ×0,5).
7. **H6 postura das pernas** — alvos das pernas por IK de 2 elos coerente com o alvo da pelve,
   inclinação de escora de 10° e 15° (ombros fixos, pelve recua), base em tesoura de 20 cm com
   agachamento.
8. **H7 atrito dos pés** — 0,4 / 1,0 / 1,0 rough / 1,5 rough.
9. **P (armadilhas)** — molas nativas do 6DOF no GodotPhysics em vez do PD em script, e PD explícito
   com ganho alto.

Depois disso, uma **combinação gulosa** acumula, por ordem de ganho, a melhor variante estável de
cada grupo e mantém cada uma só se melhorar sem quebrar os critérios. A **vencedora** é escolhida
entre as que passam, preferindo menos deslizamento e menor erro de pelve. Ela roda **60 s
contínuos** com medição de CPU.

## Critérios (todos no `DEFAULTS` do `sandbox.gd`, nenhum afrouxado)

- Deslocamento útil ≥ **0,03 m** (média do último 1 s).
- Sem explosão: nenhum corpo acima de 15 m/s, nenhum NaN, separação de junta ≤ 50 mm.
- Sem jitter: v_rms da carga ≤ 0,01 m/s e ω_max dos corpos ≤ 3 rad/s na janela final.
- Deslizamento dos pés ≤ **5 mm** (deslocamento horizontal máximo da origem do pé após t = 1,5 s).
- Também registrados: erro da pelve (mm), erro angular médio das juntas (°), % de juntas saturadas,
  CPU do controle em script e do passo de física (`Performance.TIME_PHYSICS_PROCESS`).

## Se nada passar

O relatório registra o **teto estável medido** e a configuração dele. Para diagnosticar o porquê,
veja as colunas dessa linha:

- **sat. torque alta** → o limite de torque é o gargalo (o tornozelo é o caso típico: empurrar na
  altura dos ombros exige um torque de tornozelo ≈ altura × força).
- **deslizamento alto** → o atrito é o gargalo (o empurrão precisa de μ·N ≥ F; inclinar ajuda
  porque aumenta a carga vertical sobre os pés da frente).
- **erro de pelve alto com sat. baixa** → o acoplamento linear está brigando com as pernas.

## Armadilhas encontradas na pesquisa (e como o sandbox lida com elas)

1. **Limite de torque nativo do 6DOF é só do Jolt.** A documentação de `Generic6DOFJoint3D` marca
   `PARAM_ANGULAR_DRIVE_TORQUE_LIMIT` como "Only for Jolt backend", e outros backends podem
   ignorá-lo. O limite aqui é feito em script.
2. **As molas angulares nativas do 6DOF no GodotPhysics** são suspeitas: o próprio fórum relata
   ragdolls "moles" no motor padrão. A linha **P1/P2** mede isso diretamente. Se a carga não se
   mexer ou o boneco desabar em P1, é o mesmo mecanismo que pode explicar uma "rigidez que não
   muda nada" num sistema que dependa delas.
3. **Projetos novos usam Jolt por padrão** nas versões recentes. O `project.godot` fixa
   `physics/3d/physics_engine="GodotPhysics3D"`, e o benchmark imprime o motor ativo no relatório.
   Confira essa linha.
4. **Atrito combinado = o menor dos dois**, a menos que um material seja `rough`. Subir só o atrito
   do pé não adianta se o chão tiver atrito menor. H7c/H7d usam `rough`.
5. **PD explícito com ganho alto** instabiliza com Δt fixo. O SPD resolve. Para as pernas em apoio,
   a inércia efetiva usada é a média geométrica entre a subárvore distal e o resto do corpo (o pé
   está no chão). É um meio-termo, documentado no código.
6. **Força externa na pelve ("mão de Deus") não precisa de chão**, mas força virtual por JT precisa.
   Ao portar, verifique qual das duas o seu sistema usa: o diagnóstico muda.
7. **Escala de corpos/shapes não é suportada** pela física do Godot. Por isso tudo é construído com
   dimensões reais, sem `scale`.

## Portando para outro projeto

- O ponto central é **coerência de alvos**: se a pelve tem alvo à frente, os alvos das pernas
  precisam vir de IK até os pés plantados (`leg_ik`). Senão as pernas absorvem a força.
- Feedforward por JT (`_jt`) é independente de motor e barato: são 3 produtos vetoriais por junta.
- Os pesos e limites por grupo ficam em `DEFAULTS`. O preset vencedor fica em
  `results/winner.json`, como overrides sobre os defaults.

## Fontes pesquisadas

- Coros, Beaudoin, van de Panne — *Generalized Biped Walking Control* (SIGGRAPH 2010). Usa JT para
  compensação de gravidade e força virtual no CoM. Inclui empurrar caixas.
  https://www.cs.ubc.ca/~van/papers/2010-TOG-gbwc/paper.pdf
- Tan, Liu, Turk — *Stable Proportional-Derivative Controllers* (IEEE CG&A 2011).
  https://www.cc.gatech.edu/~turk/my_papers/stable_pd.pdf
- Yin & Yin — *Linear Time Stable PD Controllers for Physics-based Character Animation* (CGF 2020).
  https://diglib.eg.org/handle/10.1111/cgf14113
- Wrotek, Jenkins, McGuire — *Dynamo* (controle de PD em referencial do mundo, motores de jogo
  padrão). https://cs.brown.edu/research/pubs/theses/masters/2006/pwrotek.pdf
- Force/Torque-Based Kinematic Adaptation — seção sobre *Jacobian transpose control*.
  https://arxiv.org/pdf/2608.21592
- Dynamic Balance Force Control for compliant humanoids (equilíbrio via força de contato e
  JT/VMC). https://typeset.io/pdf/dynamic-balance-force-control-for-compliant-humanoid-robots-3t6w5itrr2.pdf
- Godot — `Generic6DOFJoint3D` (drive torque limit só no Jolt).
  https://docs.godotengine.org/es/stable/classes/class_generic6dofjoint3d.html
- Godot — `PhysicsMaterial` (`rough` e regra do menor atrito).
  https://docs.godotengine.org/de/stable/classes/class_physicsmaterial.html
- Godot — Troubleshooting physics issues (ticks por segundo, sem escala).
  https://docs.godotengine.org/en/4.0/tutorials/physics/troubleshooting_physics_issues.html
- Godot — Using Jolt Physics (padrão em projetos novos, diferenças de juntas).
  https://docs.godotengine.org/uk/4.x/tutorials/physics/using_jolt_physics.html
- R3X-G1L6AME5H/Godot-Active-Ragdolls (RigidBody + Generic6DOF em vez de PhysicalBone).
  https://github.com/R3X-G1L6AME5H/Godot-Active-Ragdolls
- Fórum Godot — *Making firmer ragdolls*. https://forum.godotengine.org/t/making-firmer-ragdolls/59387
- Unity — Configurable Joint (drives com Position Spring/Damper e Maximum Force, o análogo dos
  limites por junta). https://docs.unity3d.com/Manual/class-ConfigurableJoint.html
