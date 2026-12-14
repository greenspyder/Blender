# Rodada R5 — deslizamento em regime com contato por proxies

**Não executado aqui.** Este ambiente não tem o executável do Godot. Nenhum número desta rodada
foi medido ainda. A tabela completa sai do runner. Os números citados como "rodada anterior"
vêm do seu R4 (240 Hz, load_k = 3118 N/m).

Esta versão substitui o `r5_patch.zip` anterior. O conteúdo dele (dobradiças, `solver_iter`,
métrica de creep) continua aqui, como a hipótese H5.

## Comando

```bash
godot --headless --fixed-fps 240 --path . res://bench/r5.tscn -- --load_k=3118
```

Saídas: `results/r5_240hz.md` (tabela + resumo) e `results/r5_240hz.csv`.

## Desenho da rodada

São 26 casos, **todos executados**, sem portão guloso. Critério intacto: deslocamento ≥ 0,030 m,
v_rms da carga ≤ 0,010 m/s, ω_max ≤ 3,0 rad/s na janela final e deslizamento ≤ 5,0 mm.

Registrado por caso: deslocamento útil, deslizamento no empurrão e na acomodação **por pé**,
creep na sustentação, inclinação máxima do pé, v_rms da carga, ω_max e o corpo que o atinge,
balanço de forças (F_cpl, F_carga, F_abs), saturação e estado.

| Grupo | Casos | Pergunta |
|---|---|---|
| ref | B1, P0 | Reproduz T1/T2 do R4 (controle de regressão) |
| H1 proxy | P1–P6 | O tipo de proxy ou o atrito do contato muda o deslizamento? (todos com ff 0,75, para comparar com P0) |
| H2 tornozelo rígido | R1–R9 | Grade ff {0,75; 0,85; 1,0} × k_lin {×1; ×2; ×4}: algum caso chega a ≥ 0,030 m mantendo o deslizamento baixo? |
| H3 âncora | A1–A3 | Pés travados em X/Z até t_settle: quanto do deslizamento total vem da acomodação? |
| H4 CoM | C1, C2 | CoM seguidor isolado, ganho baixo (300/60), offset 0, sem ff |
| H5 dobradiças | G1–G4 | O pé está rolando no eixo de baixa inércia? |

### Por que H5 entrou

No R4, a inclinação máxima do pé foi de 60–91° com o tornozelo ativo, contra 1,2–2,7° com o
tornozelo rígido. O pé está tombando, não só deslizando. A hipótese é que o teto de ganho por eixo
(kp ≤ I·ω²) deixa o eixo de rolamento do tornozelo com ~21 Nm/rad, porque a inércia do pé nesse
eixo é ~0,0015 kg·m². As dobradiças travam esse eixo pelo solver.

### Decisão por hipótese (regras definidas antes de rodar)

- **H1 viva** se algum P1–P6 tiver deslizamento claramente menor que P0 sem jitter. Morta se todos
  ficarem dentro de ±20% de P0.
- **H2 viva** se algum R1–R9 tiver ≥ 0,030 m e deslizamento ≤ 5 mm (passa) ou menor que T11
  (14,7 mm). Se o deslocamento só passar de 0,030 m com o deslizamento crescendo, o tornozelo rígido
  troca um critério pelo outro.
- **H3:** se A1/A2 tiverem o empurrão igual ao de B1/P0, a acomodação não contamina o empurrão, e o
  problema é só do empurrão.
- **H4 abandonada com número** se C1 explodir ou tiver jitter mesmo isolado e com ganho baixo.
  Se C1 for limpo e C2 não, o rolamento do pé também explicava as explosões anteriores.
- **H5 viva** se G1 tiver inclinação do pé de poucos graus e deslizamento muito menor que P0.

## Armadilhas encontradas na pesquisa (afetam o desenho)

1. **Atrito é por corpo, não por forma.** No Godot, o `PhysicsMaterial` é atribuído ao corpo via
   `physics_material_override`. Não existe atrito por `CollisionShape3D`. Como a caixa visual do pé
   está com a colisão desativada, o atrito do pé já se aplica só aos proxies. Os casos P5/P6 testam
   exatamente o "atrito do contato".
2. **Esfera-proxy presa ao corpo não rola sozinha.** Ela é uma forma rígida do pé. Só existe
   "rolamento" se o pé inteiro girar, e é isso que a coluna de inclinação mede. O pedido de testar
   rolamento foi atendido variando o proxy (P1–P4), mas a leitura correta da hipótese é a rotação
   do pé (H5).
3. **Esfera achatada não é possível.** O Godot não suporta escala de corpos ou formas de colisão.
   As alternativas são cápsulas deitadas (P3) e caixinhas finas (P4). Cilindros ficaram de fora:
   a própria documentação os aponta como instáveis no GodotPhysics.
4. **`solver_iter` altera o espaço inteiro e persiste entre trials.** Por isso G4 é o último caso.
   Não reordene a lista.
5. **A âncora zera o deslizamento de acomodação por construção.** Ela usa `axis_lock_linear_x/z`
   nos pés até t_settle. Ela serve para separar as fases e não é solução: o critério continua valendo
   sobre o deslizamento do empurrão.
6. **Creep sob carga sustentada é esperado** em solvers iterativos com atrito aproximado. A métrica
   de creep separa o deslizamento que continua depois da rampa (força constante) do que acontece
   durante a rampa.

## Hipóteses eliminadas nas rodadas anteriores (medidas)

- Contato caixa-chão era a causa do jitter: confirmado (ω 16,18 → 0,51 rad/s com esferas).
- Inércia do pé ×4/×10: eliminada. Move a instabilidade para a canela (ω ~100 rad/s, deslizamento ~750 mm).
- Amortecimento angular dos pés: ineficaz isolado (ω continua ~16 rad/s).
- Limites de torque (H5 original): irrelevantes. Saturação de 0% em todos os casos.
- CoM com alvo fixo: era erro de desenho (alvo incoerente com o avanço da pelve).
- 120 Hz: não viável nesta formulação, mesmo com mais iterações, pé mais pesado ou teto escalado.

## Fontes

- Godot — `RigidBody3D` (`physics_material_override`, `axis_lock_*`, `center_of_mass_mode`, `inertia`).
  https://docs.godotengine.org/es/4.3/classes/class_rigidbody3d.html
- Godot — `PhysicsMaterial` (material descreve propriedades de colisão de um PhysicsBody3D; regra do rough).
  https://docs.godotengine.org/en/4.0/classes/class_physicsmaterial.html
- Godot — Troubleshooting physics issues (sem escala de shapes; cilindros instáveis).
  https://docs.godotengine.org/en/4.0/tutorials/physics/troubleshooting_physics_issues.html
- MathWorks Simscape — *Use Contact Proxies* (esferas na base dos pés para robustez de contato).
  https://www.mathworks.com/help/sm/ug/use-contact-proxies.html
- Unity — Joint and Ragdoll stability (travar eixo com limite zero em vez de ângulo pequeno).
  https://docs.unity.com/en-us/engine/6000.3/manual/physics-section/physics-overview/ragdoll/ragdoll-stability
- Fórum Unreal — active ragdoll estilo GTA4/RDR2 (dobradiça em joelhos/cotovelos, travar twist).
  https://forums.unrealengine.com/t/how-i-spent-weeks-fighting-ue5-physics-to-create-a-gta-4-rdr2-style-active-ragdoll-and-the-exact-blueprint-to-do-it/2851065
- Abe & Popović — *Simulating 2D Gaits with a Phase-Indexed Tracking Controller* (pé de apoio tratado
  como conexão fixa ao chão no controle). https://homes.cs.washington.edu/~jovan/papers/abe-2011-sg.pdf
- Nakano & Popov — *Dynamic Stiction without Static Friction* (atrito "estático" como creep lento sob
  carga tangencial). https://ynu.repo.nii.ac.jp/record/11262/files/manuscript-R1-201120.pdf
- Survey de XPBD — atrito estático como restrição posicional (por que solvers de impulso derivam).
  https://arxiv.org/pdf/2311.09327
