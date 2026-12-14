# Rodada R7 — contato por pé, âncora de atrito estático auditada, dose-resposta do solver

**Não executado aqui.** Este ambiente não tem o executável do Godot. Nenhum número desta rodada
foi medido ainda. As tabelas saem do runner. Os números citados como "R6" vêm da sua rodada
anterior (240 Hz, load_k = 3118 N/m).

## Comando

```bash
godot --headless --fixed-fps 240 --path . res://bench/r7.tscn -- --load_k=3118
```

Saídas: `results/r7_240hz.md` (4 tabelas, resumo e checagens automáticas) e
`results/r7_240hz.csv` (todas as colunas).

## Desenho da rodada

São 14 casos, todos executados, sem portão guloso. Critério intacto: deslocamento ≥ 0,030 m,
v_rms ≤ 0,010 m/s, ω_max ≤ 3,0 rad/s e deslizamento ≤ 5,0 mm.

| Grupo | Casos | O que mede |
|---|---|---|
| Referências | X1, Z4 | Iguais ao R6, agora com força normal e tangencial por pé |
| Âncora | A1–A3 (Z4, k = 5000 / 20000 / 60000), A4 (X1, k = 20000) | Hipótese declarada: força externa do chão limitada a μ·Fn |
| Solver | Z4 e X1 × {32, 64, 128} | Dose-resposta, com custo de CPU por frame em cada nível |
| Combinação | AS | Z4 + âncora 20000 + solver 32 |
| Controle | K0 | Baseline padrão depois dos casos de solver: confere a restauração |

Os casos de solver rodam depois dos de âncora. O sandbox também restaura o valor do espaço ao fim
de cada trial (`_exit_tree`), e cada linha registra o valor lido.

### Medição de contato por pé

Os pés têm `contact_monitor = true` e `max_contacts_reported = 16`. A cada passo, o sandbox lê os
impulsos dos contatos pé-chão do passo anterior. Daí: Fn = |impulso_y| / dt e Ft = |(impulso_x,
impulso_z)| / dt, somados por pé. util = |Ft| / (μ·Fn). O μ efetivo segue a regra de combinação do
GodotPhysics: o atrito do pé, se ele for rough; senão, o menor entre pé e chão.

**Checagem de validade do relato tangencial:** pela estática, a força horizontal total do chão
≈ |F_carga − F_cpl|. Se o Σ|Ft_x| relatado ficar abaixo de 50% disso, com a força necessária
acima de 20 N, o relatório marca o relato como INCONSISTENTE. Isso indica que o motor relata só a
componente normal, e aí a util por pé não é auditável.

### Âncora de atrito estático (hipótese separada e declarada)

A âncora é uma força **externa** do chão sobre cada pé: mola + amortecedor puxando o pé para a
posição XZ que ele tinha no início do empurrão. Ela é limitada a:

`|F_âncora| ≤ 0,9 · (μ·Fn_medido − |Ft_motor|)`, calculado por pé com os valores do último passo.

Assim, o total tangencial (motor + âncora) não pode passar de μ·Fn. É a versão em força do atrito
estático posicional.

**Auditoria registrada no relatório (tabela 3):**

- **Por pé e por passo:** razão = (|Ft_motor| + |F_âncora|) / (μ·Fn), pareando a âncora aplicada
  num passo com os impulsos medidos **nesse mesmo passo**. A tabela traz a razão máxima por pé, o
  número de violações (razão > 1) e a fração de passos em que a âncora bateu no limite.
- **Independente do relato tangencial:** |F_carga − F_cpl| / (μ·ΣFn), média e máxima (tabela 2).
- **Uma linha com âncora só é aprovada se** tiver zero violações, razão máxima ≤ 1,0 nos dois pés e
  auditoria total ≤ 1,0. Senão, ela aparece como "inválido (âncora excedeu Coulomb)", mesmo com
  deslocamento e deslizamento dentro do critério.

### Custo de CPU (tabela 4)

Para cada nível de solver são registrados três números:

- tempo do passo de física pelo monitor `TIME_PHYSICS_PROCESS` (ms/frame);
- tempo do controle em script (ms/frame);
- **tempo de parede por passo** (ms): duração do trial ÷ número de passos, com `--fixed-fps 240`
  (1 passo por frame);
- e o multiplicador contra o mesmo caso com solver 16.

Se mais de um caso passar, a vencedora é **a mais barata** em tempo de parede.

## Regras de decisão (escritas antes de rodar)

1. **Deriva numérica × atrito de Coulomb** (X1 e Z4, se o relato tangencial for consistente):
   - deriva numérica confirmada se a util média do pé que mais desliza for **< 0,5** enquanto ele
     desliza (o atrito não está saturado, e mesmo assim o pé anda);
   - limite de Coulomb se essa util for **≥ 0,9**. Nesse caso, a alavanca é a carga normal por pé,
     não o solver;
   - entre 0,5 e 0,9: inconclusivo, e fica registrado assim.
2. **Solver:**
   - informar o menor nível que faz Z4 ou X1 passar, com o custo de CPU desse nível;
   - **solver esgotado** se a passagem de 64 para 128 reduzir o deslizamento em menos de 15%.
3. **Âncora:**
   - viva se algum caso de âncora **válido** passar;
   - se a âncora for válida, não passar e ficar no limite em mais de 80% dos passos, o
     orçamento de atrito acabou. Isso aponta para limite de Coulomb, coerente ou não com a regra 1
     (o relatório mostra os dois);
   - se ficar no limite em menos de 20% dos passos e mesmo assim não segurar o pé, a hipótese
     está morta.
4. **Assimetria** (pé esquerdo pior no R6):
   - distribuição de carga se Fn_E for mais de 15% menor que Fn_D nos casos em que E desliza mais;
   - rotação do corpo se a guinada máxima da pelve passar de 2°;
   - senão, segue aberta.
5. **Controle K0** precisa reproduzir solver 16, 0,0132 m e 24,5 mm. Se não reproduzir, os casos
   rodados depois do solver alterado ficam invalidados.

## Armadilhas (pesquisa)

1. **Ler impulsos exige `contact_monitor`.** A documentação do `PhysicsDirectBodyState3D` avisa que
   os dados de contato vêm zerados se o corpo não estiver monitorando contatos.
2. **Impulso zero em contato recém-criado.** Há relato no fórum de `get_contact_impulse` devolvendo
   zero para contatos criados no mesmo frame. Para pé apoiado em regime isso não pesa: a janela é a
   final, com contato estável. Ainda assim, a cada passo a âncora usa o Fn medido, e um zero
   espúrio só reduz o limite (lado seguro).
3. **O motor pode relatar só a normal.** Por isso existe a auditoria total independente (estática)
   e a checagem de consistência do relato tangencial.
4. **Atraso de um passo no limite da âncora.** O limite usa os valores medidos no passo anterior.
   Daí o fator de segurança 0,9, e a auditoria pareia valores do mesmo passo para pegar qualquer
   excesso.
5. **Atrito sequencial gera deriva.** O autor do Jolt explica, num caso de caixa com 4 contatos, que
   as fricções aplicadas em sequência não se cancelam 100% e geram deriva. É o mecanismo suspeito
   aqui.
6. **Âncora de posição é prática conhecida.** No fórum do Unreal, um desenvolvedor descreve criar uma
   restrição de posição fixa quando a velocidade é quase zero e quebrá-la quando a força passa do
   atrito estático disponível. A versão daqui é em força e com limite auditado.
7. **O tempo de parede inclui overhead do motor** (renderer dummy no headless). Compare os níveis
   pelo multiplicador, não pelo valor absoluto.

## Fontes

- Godot — `PhysicsDirectBodyState3D` (`get_contact_impulse`, `get_contact_collider_object`, exige
  `contact_monitor`). https://docs.godotengine.org/de/4.x/classes/class_physicsdirectbodystate3d.html
- Fórum Godot — `get_contact_impulse` devolvendo zero em contatos novos.
  https://forum.godotengine.org/t/not-getting-expected-results-from-state-get-contact-impulse-function/71673
- Godot — `PhysicsServer3D.SpaceParameter` (`SOLVER_ITERATIONS`).
  https://straydragon.github.io/godot-csharp-api-doc/4.3-stable/main/Godot.PhysicsServer3D.SpaceParameter.html
- Godot — `PhysicsMaterial` (regra de combinação do atrito, rough).
  https://docs.godotengine.org/en/4.0/classes/class_physicsmaterial.html
- Erin Catto — *Fast and Simple Physics using Sequential Impulses* (GDC 2006).
  https://box2d.org/files/ErinCatto_SequentialImpulses_GDC2006.pdf
- Box2D — *Solver2D* (impulso acumulado e clamp do total no atrito).
  https://box2d.org/posts/2024/02/solver2d/
- Jolt Physics — discussão #981 (fricção sequencial em 4 contatos causa deriva).
  https://www.github.com/jrouwe/JoltPhysics/discussions/981
- Fórum Unreal — restrição de posição fixa quebrada acima do atrito estático.
  https://forums.unrealengine.com/t/friction-force-to-counteract-gravity-and-velocity-causes-object-to-slide-down-or-jiggle/2681944?page=2
- Blender/Bullet issue #35076 — objeto desliza devagar na rampa com qualquer atrito.
  https://projects.blender.org/blender/blender/issues/35076
- Survey de XPBD — atrito estático como restrição posicional.
  https://arxiv.org/pdf/2311.09327
- Poulsen & Niebe — convergência do PGS com atrito.
  https://dspace5old.zcu.cz/bitstream/11025/10868/1/Poulsen.pdf
